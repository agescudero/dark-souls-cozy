extends "res://pruebas/piloto/piloto.gd"
## El tramo 4 en greybox (tarea t4-greybox): de la salida de la cámara de la llama a la bajada, andando por el pasillo, la
## escalinata, la sala del sello, la puerta grande (cerrada: no se cruza; abierta por el atajo: sí), el mirador y la bajada,
## sin carga, fundido ni atasco y siempre con los pies en el suelo; los seis Marker3D de los beats; sin checkpoint nuevo; la
## tecla F9 (apaga los sellos de la cámara y abre la puerta); al final, «Continuará…» y la demo con la esperanza y el oro.
## Con --capturas, una foto por beat (`arte/previews/tutorial_04/greybox/`).

static var _fase := 0

const ESPERANZA := 3
const ORO := 7
## Recorrido en coordenadas locales del tramo 4 hasta la puerta; los textos son la foto del beat.
const HASTA_LA_PUERTA := [
	Vector2(20, 50), Vector2(20, 45), Vector2(20, 42), Vector2(20, 39), Vector2(21, 36.6), "B06_ante_el_relieve",
	Vector2(24, 35), Vector2(30, 35), Vector2(32, 33), Vector2(32, 27.5), "B06_el_pasillo_a_la_sala", Vector2(32, 22),
	Vector2(32, 15.5), Vector2(32, 13), "B07_la_puerta_sellada", Vector2(34, 19.5), Vector2(37.5, 19.5), "B08_pedestal_este",
	Vector2(32, 13),
]
## Con la puerta abierta, hasta la bajada.
const DESDE_LA_PUERTA := [Vector2(32, 11), "B09_la_puerta_abierta"]
## Tras la panorámica (el caballero vuelve a estar asomado, en (32, 3,6)), hasta la bajada.
const DESDE_EL_MIRADOR := ["B10_el_mirador", Vector2(27, 5.5), Vector2(22, 5.5), "B11_la_bajada", Vector2(20.5, 5.5)]

var nivel: NivelTutorial
var _andado := 0.0  ## s
var _atascos: Array[String] = []
var _caidas: Array[String] = []


func limite_s() -> float:
	return 300.0


func inicio() -> Vector3:
	return _mundo(Vector2(20, 50)) if _fase == 0 else Vector3(0, 0, 3)


func guion() -> void:
	Controles.forzado = true
	if _fase == 1:
		await _en_la_demo()
		return
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.camara.apagar_combate()  # sin jefe ni sellos: el recorrido empieza ya en la salida de la cámara
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	jugador._t_gracia = 999.0
	EstadoJuego.sumar_esperanza(ESPERANZA)
	EstadoJuego.sumar_oro(ORO)
	_vigilar_saltos()
	_colocar(_mundo(Vector2(20, 50)))
	await _esperar(0.3)
	var puerta := nivel.sello.puerta
	_comprobar(not puerta.esta_abierta, "t4_recorrido: la puerta de la sala del sello empieza cerrada")
	_marcadores()
	_noche()
	var punto_de_reaparicion := EstadoJuego.memorial_activo.duplicate()
	var escena := get_tree().current_scene
	await _recorrer(HASTA_LA_PUERTA)
	_comprobar(nivel.activacion.dormido(nivel.campamento) and not nivel.campamento.visible and not nivel.campamento.can_process(),
			"t4_recorrido: el campamento, a más de 45 m, oculto y sin procesar",
			str(get_tree().get_nodes_in_group(&"enemigos").filter(func(e: Node) -> bool: return nivel.campamento.is_ancestor_of(e)).map(
				func(e: Enemigo) -> String: return "%s est=%d combate=%s" % [e.name, e.estado, e.en_combate()])))
	# La puerta cerrada se nota: empujando hacia el norte no se cruza.
	var antes := _local(jugador)
	await _empujar_al_norte(2.0)
	_comprobar(_local(jugador).y > MapaSello.PUERTA.y + 0.5, "t4_recorrido: la puerta cerrada no se cruza", str(_local(jugador)))
	_comprobar(antes.distance_to(_local(jugador)) < 1.6, "t4_recorrido: y el caballero queda delante de ella", str(_local(jugador)))
	await _andar(_mundo(Vector2(32, 13)))
	# El atajo: la puerta se abre de golpe y deja pasar.
	puerta.abrir_ya()
	await _esperar(0.2)
	_comprobar(puerta.esta_abierta, "t4_recorrido: el atajo abre la puerta")
	await _recorrer(DESDE_LA_PUERTA)
	await _panoramica()
	await _recorrer(DESDE_EL_MIRADOR)
	_comprobar(_atascos.is_empty(), "t4_recorrido: llega andando a todos los puntos, de la cámara a la bajada",
			", ".join(_atascos.slice(0, 4)))
	_comprobar(_caidas.is_empty(), "t4_recorrido: siempre con los pies en el suelo del sitio", ", ".join(_caidas.slice(0, 4)))
	print("t4_recorrido · %.0f s andando" % _andado)
	_comprobar(get_tree().current_scene == escena and jugador.con_control() and not nivel.descenso.fin.cruzado,
			"t4_recorrido: sin carga, fundido ni «Continuará…» hasta el final del mirador")
	_comprobar(EstadoJuego.memorial_activo == punto_de_reaparicion, "t4_recorrido: ningún checkpoint nuevo")
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	# La bajada ya no es un final: se pisa la línea de antes (x = 19) y se sigue (la panorámica, apagada para no repetirla).
	EstadoJuego.panoramica_vista = true
	nivel.sello.panoramica.apagar()
	await _andar(_mundo(Vector2(18.6, 5.5)))
	await _andar(_mundo(Vector2(17.0, 5.5)))
	await _esperar(0.5)
	_comprobar(not nivel.descenso.fin.cruzado and jugador.con_control(), "t4_recorrido: la bajada del mirador sigue, sin «Continuará…»")
	_comprobar(EstadoJuego.esperanza == ESPERANZA and EstadoJuego.oro == ORO, "t4_recorrido: y conserva la esperanza y el oro")
	# El «Continuará…» está en el último recodo del tramo 5, que anda t5_recorrido: aquí, a dos pasos de la línea.
	var recodo := Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z) + Vector2(62, 4.5)
	_comprobar_sin_saltos("t4_recorrido")
	_colocar(Vector3(recodo.x, nivel.altura_pisable(recodo), recodo.y))
	await _esperar(0.4)
	nivel.descenso.remate.t_viaje = 0.05  # aquí solo se mira el «Continuará…»; el remate, en t5_recorrido
	nivel.descenso.remate.t_quieta = 0.05
	await _andar_hasta_perder_control(Vector3(recodo.x, nivel.altura_pisable(recodo), recodo.y - 3.0))
	await _esperar(0.4)
	_comprobar(nivel.descenso.fin.cruzado and tr(&"fin_seccion") in interfaz.mensajes().aviso_visible(),
			"t4_recorrido: al cruzar la línea del último recodo sale «Continuará…»", interfaz.mensajes().aviso_visible())
	if not nivel.descenso.fin.cruzado:
		_terminar()
		return
	await _foto("continuara")
	_fase = 1
	# Sin más esperas: al cambiar de escena este nodo desaparece y el guion sigue en la demo.


func _en_la_demo() -> void:
	await _esperar(0.5)
	_fase = 0
	_comprobar(get_tree().current_scene.scene_file_path == "res://escenas/demo.tscn", "t4_recorrido: se carga la demo")
	_comprobar(EstadoJuego.esperanza == ESPERANZA and EstadoJuego.oro == ORO, "t4_recorrido: con la esperanza y el oro",
			"%d y %d" % [EstadoJuego.esperanza, EstadoJuego.oro])
	_terminar()


func _recorrer(ruta: Array) -> void:
	for paso: Variant in ruta:
		if paso is Vector2:
			await _andar(_mundo(paso))
		else:
			await _esperar(0.5)  # que la cámara llegue
			await _foto(paso)


## Con la puerta cerrada: empuja hacia el norte «s» segundos.
func _empujar_al_norte(s: float) -> void:
	var t := 0.0
	while t < s:
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)




## La noche del tramo 4 (tarea t4-atmosfera): una sola luz con sombra, ninguna blanca, sin cajas de muro, la antorcha y sus emisores, la
## vegetación y el polvo de la puerta, y el relieve del kit con nada vegetal delante.
func _noche() -> void:
	var tramo := nivel.sello
	var con_sombra: Array[String] = []
	var blancas: Array[String] = []
	for n: Node in tramo.find_children("*", "Light3D", true, false):
		var l := n as Light3D
		if l.shadow_enabled:
			con_sombra.append(String(l.name))
		if l.light_color.r > 0.95 and l.light_color.g > 0.95 and l.light_color.b > 0.95:
			blancas.append(String(l.name))
	_comprobar(con_sombra == ["Haz2"], "t4_recorrido: una sola luz con sombra en el tramo 4: la luna de la sala", str(con_sombra))
	_comprobar(blancas.is_empty(), "t4_recorrido: ninguna luz del tramo 4 es blanca pura", str(blancas))
	var atm := tramo.atmosfera
	_comprobar(atm != null and atm.luz_antorcha != null and atm.luz_valle != null and atm.haz_sala.shadow_enabled and not atm.haz_escalinata.shadow_enabled,
			"t4_recorrido: hay antorcha, resplandor del valle y dos haces de luna (solo el de la sala con sombra)")
	_comprobar(atm.luz_valle.light_energy <= 0.6 and atm.luz_valle.light_energy > 0.0, "t4_recorrido: el resplandor del valle es muy tenue", "%.2f" % atm.luz_valle.light_energy)
	var cajas := 0
	for n: Node in tramo.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Muro"):
			cajas += 1
	_comprobar(cajas == 0, "t4_recorrido: los muros del tramo 4 no son cajas", "%d cajas" % cajas)
	_comprobar(tramo.get_node_or_null(^"Relieve") != null and tramo.get_node(^"Relieve").get_child(0).scene_file_path.contains("relieve_baston"),
			"t4_recorrido: el relieve es la pieza del bastón, no el panel liso")
	for nombre: String in ["PolvoPuerta", "ChispasAntorcha", "Luciernagas1", "Polvo1", "Polvo2"]:
		_comprobar(atm.get_node_or_null(NodePath(nombre)) != null, "t4_recorrido: hay partículas «%s»" % nombre)
	var vegetacion := tramo.get_node_or_null(^"Vegetacion")
	_comprobar(vegetacion != null and vegetacion.get_node_or_null(^"Raices") != null and vegetacion.get_node_or_null(^"Hiedra") != null,
			"t4_recorrido: raíces e hiedra en el tramo 4")
	var emisores := atm.get_node(^"Sonido")
	for e: Array in MapaSelloAtmosfera.EMISORES + MapaSelloAtmosfera.EMISORES_MUDOS:
		_comprobar(emisores.get_node_or_null(NodePath(e[0])) != null, "t4_recorrido: el emisor «%s» existe" % e[0])
	# Los emisores mudos no suenan (no tienen audio): solo marcan el sitio.
	for e: Array in MapaSelloAtmosfera.EMISORES_MUDOS:
		var p := emisores.get_node(NodePath(e[0])) as AudioStreamPlayer3D
		_comprobar(p != null and p.stream == null, "t4_recorrido: «%s» está mudo, a la espera de grabación" % e[0])
## Los seis Marker3D están donde dice el diseño, a la altura del suelo.
func _marcadores() -> void:
	var tramo := nivel.sello
	for nombre: StringName in MapaSello.BEATS:
		var m := tramo.get_node_or_null(NodePath(String(nombre))) as Marker3D
		if not m:
			_comprobar(false, "t4_recorrido: existe el marcador %s" % nombre)
			continue
		var p: Vector2 = MapaSello.BEATS[nombre]
		var w := p + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
		var bien := Vector2(m.global_position.x, m.global_position.z).distance_to(w) < 0.01 \
				and absf(m.global_position.y - nivel.altura_pisable(w)) < 0.1
		_comprobar(bien, "t4_recorrido: %s está en %s, a ras de suelo" % [nombre, p], str(m.global_position))
	_comprobar(nivel.descenso.get_node_or_null(^"FinProvisional") != null and tramo.get_node_or_null(^"FinProvisional") == null and nivel.camara.get_node_or_null(^"FinProvisional") == null,
			"t4_recorrido: el «Continuará…» está en el tramo 5, y no en el 3 ni en el 4")


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if nivel else 10.0, w.y)


func _andar(destino: Vector3) -> void:
	var antes := Recursos.ahora_ms()
	var tramo := Vector2(destino.x - jugador.global_position.x, destino.z - jugador.global_position.z).length()
	var limite := tramo / 2.0 + 2.0
	var t := 0.0
	while t < limite:
		var d := destino - jugador.global_position
		d.y = 0.0
		if d.length() < 0.3:
			break
		_mover(d.normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var w := Vector2(jugador.global_position.x, jugador.global_position.z)
		var bajo := jugador.global_position.y - nivel.altura_pisable(w)
		if bajo < -0.3 and _caidas.size() < 8:
			_caidas.append("%.2f m bajo el suelo en %s" % [-bajo, _local_v(w)])
	_mover(Vector3.ZERO)
	_andado += t
	var falta := Vector2(destino.x - jugador.global_position.x, destino.z - jugador.global_position.z).length()
	if falta > 0.5:
		var w := Vector2(destino.x, destino.z)
		_atascos.append("no llega a %s (se queda en %s)" % [_local_v(w), _local(jugador)])
		_colocar(destino)  # para seguir probando el resto
		print("  atasco: %s tras %d ms" % [_atascos[-1], Recursos.ahora_ms() - antes])


func _local(n: Node3D) -> Vector2:
	return _local_v(Vector2(n.global_position.x, n.global_position.z))


func _local_v(w: Vector2) -> Vector2:
	return (w - Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)).snappedf(0.1)


# --- La panorámica (t4-panoramica) -------------------------------------------------------------------------

## Cruza la línea del trigger y mira el plano entero: quita el control, el caballero se asoma, fotos A/B/C, visibilidades,
## duración, control devuelto; no se repite sola; «Contemplar» lo repite (y no cambia el estado) y se puede cortar.
func _panoramica() -> void:
	var pan := nivel.sello.panoramica
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_comprobar(not pan.en_curso and not EstadoJuego.panoramica_vista and not pan.camara_vista, "t4_recorrido: antes del trigger no hay panorámica ni vista")
	await _andar_hasta_perder_control(_mundo(Vector2(32, 5.5)))
	await get_tree().physics_frame
	_comprobar(pan.en_curso and not jugador.con_control() and EstadoJuego.panoramica_vista and interfaz.menu_bloqueado,
			"t4_recorrido: al cruzar z = 9,5 el caballero pierde el control, el menú se bloquea y la panorámica queda vista")
	await _esperar(1.0)
	_comprobar(interfaz.cine().barras_puestas() > 0.9, "t4_recorrido: con barras de cine")
	_comprobar(pan.estado == Panoramica.Estado.PASEO, "t4_recorrido: el caballero anda hasta la balaustrada")
	# El paseo es a paso de caballero: se espera a que llegue y la cámara de vista tome el relevo.
	await _hasta(func() -> bool: return pan.estado == Panoramica.Estado.ENTRADA or pan.estado == Panoramica.Estado.PLANO, 8.0)
	var asomo := _local(jugador)
	_comprobar(asomo.distance_to(MapaSello.ASOMO) < 0.4, "t4_recorrido: se asoma en (32, 3,6)", str(asomo))
	var ticks_entrada := Recursos.ahora_ms()
	# El «saltar» no corta la primera vez.
	await _hasta(func() -> bool: return pan.estado == Panoramica.Estado.PLANO, 4.0)
	await _evento_accion(&"saltar")
	await _esperar(0.3)
	_comprobar(pan.estado == Panoramica.Estado.PLANO and pan.en_curso, "t4_recorrido: la primera vez no se puede cortar")
	_comprobar(get_viewport().get_camera_3d() == pan.camara_vista and pan.camara_vista.projection == Camera3D.PROJECTION_PERSPECTIVE,
			"t4_recorrido: la cámara activa es la de vista, en perspectiva")
	var vacios := _telones_visibles(pan)
	_comprobar(vacios == pan.telones.size() + 1 and pan.bosque.visible, "t4_recorrido: durante el plano se ven los cuatro telones, el cielo y las copas de C1")
	var sin_arte := 0
	for t: TelonPanoramica in pan.telones:
		if not t.con_arte or not (t.mesh is ArrayMesh) or t.material_override == null:
			sin_arte += 1
	_comprobar(sin_arte == 0 and pan.aullido is TelonPanoramica and (pan.aullido as TelonPanoramica).con_arte and pan.luces.multimesh.instance_count == 69,
			"t4_recorrido: los telones, el Aullido y las 69 luces usan el arte definitivo, no las siluetas", "sin arte: %d" % sin_arte)
	_comprobar(not nivel.camara.visible and not nivel.campamento.visible and not nivel.santuario.visible and nivel.sello.visible,
			"t4_recorrido: durante el plano los demás tramos están ocultos")
	await _hasta(func() -> bool: return pan.tg >= 2.4, 6.0)
	_tercera_persona(pan, "en la bahía")
	await _foto("panoramica_A_la_bahia")
	await _hasta(func() -> bool: return pan.tg >= 9.6, 12.0)
	_tercera_persona(pan, "en la Catedral")
	await _foto("panoramica_B_la_catedral")
	if _capturas != "":  # con la cámara quieta, otra foto 1,5 s después: la tormenta tiene que haberse movido
		pan.process_mode = Node.PROCESS_MODE_DISABLED
		await _foto("panoramica_B_tormenta_t0")
		await _esperar(1.5)
		await _foto("panoramica_B_tormenta_t1_5")
		pan.process_mode = Node.PROCESS_MODE_INHERIT
	await _hasta(func() -> bool: return pan.tg >= 13.0, 6.0)
	_tercera_persona(pan, "en el poblado")
	_comprobar(jugador.camara.sin_transparencias, "t4_recorrido: en la vista de la panorámica nada se vuelve transparente")
	await _foto("panoramica_C_el_poblado")
	await _hasta(func() -> bool: return not pan.en_curso, 6.0)
	var dura := (Recursos.ahora_ms() - ticks_entrada) / 1000.0
	if _capturas == "":  # con fotos (y la espera de la tormenta) el reloj de pared no sirve
		_comprobar(absf(dura - (pan.t_fin - pan.t_asomado)) < 0.5, "t4_recorrido: desde que se asoma, el plano dura 12,2 s (14,0 en el guion)", "%.2f s" % dura)
	await _esperar(0.6)
	_comprobar(_restaurado(pan, interfaz), "t4_recorrido: al terminar, control, cámara del juego, sin barras y todo oculto o a la vista")
	# No se repite sola.
	await _andar(_mundo(Vector2(32, 11)))
	await _andar(_mundo(Vector2(32, 6)))
	_comprobar(not pan.en_curso and jugador.con_control(), "t4_recorrido: volver a cruzar z = 9,5 no repite la panorámica")
	await _andar(_mundo(MapaSello.ASOMO))
	# «Contemplar»
	jugador.orientar(Vector3(0, 0, -1))
	await _esperar(0.4)
	var elegido := Interactuable.elegir(jugador.global_position, jugador.frente_visual(), get_tree().get_nodes_in_group(&"interactuables"))
	_comprobar(elegido == pan.contemplar and pan.contemplar.texto_clave == &"t4_contemplar" and tr(&"t4_contemplar") == "{interactuar} Contemplar",
			"t4_recorrido: junto a la balaustrada se elige «Contemplar»")
	var local_c := _tramo_local(pan.contemplar)
	_comprobar(local_c.distance_to(MapaSello.CONTEMPLAR) < 0.01, "t4_recorrido: está en (32, 3,3)", str(local_c))
	EstadoJuego.panoramica_vista = false  # para comprobar que contemplar no lo cambia
	await _evento_accion(&"interactuar")
	await _esperar(0.3)
	_comprobar(pan.en_curso and not EstadoJuego.panoramica_vista and pan.estado != Panoramica.Estado.PASEO and not pan.contemplar.activo,
			"t4_recorrido: «Contemplar» no repite el paseo ni cambia el estado, y se desactiva mientras dura")
	await _hasta(func() -> bool: return pan.estado == Panoramica.Estado.LIBRE, 3.0)
	_comprobar(pan.estado == Panoramica.Estado.LIBRE and get_viewport().get_camera_3d() == pan.camara_vista,
			"t4_recorrido: «Contemplar» deja la vista libre (cámara de vista), no el plano guionado")
	await _esperar(0.5)
	_comprobar("Mirar" in interfaz.aviso_visible(), "t4_recorrido: la pista «Mirar · Volver» está a la vista", interfaz.aviso_visible())
	_comprobar(_recorte_bajada(pan) > -1.0e8, "t4_recorrido: en la vista libre no se dibuja la bajada (se ve el arte entero)")
	var libre: MiradaLibre = pan._libre
	_comprobar(absf(libre.rumbo - pan.rumbo_c) < 0.5 and absf(libre.cabeceo - pan.cabeceo_c) < 0.5,
			"t4_recorrido: la vista libre arranca mirando al poblado (−5°, −14°)", "%.1f %.1f" % [libre.rumbo, libre.cabeceo])
	await _evento_accion(&"saltar")
	await _evento_accion(&"atacar")
	await _esperar(0.3)
	_comprobar(pan.estado == Panoramica.Estado.LIBRE and pan.en_curso, "t4_recorrido: saltar y atacar no sacan de la vista libre")
	# Sin entrada, no se mueve.
	var r0 := libre.rumbo
	await _esperar(0.5)
	_comprobar(absf(libre.rumbo - r0) < 0.01, "t4_recorrido: sin tocar el stick la mirada está quieta")
	# A la derecha, hasta el tope (la Catedral); la cámara de verdad apunta ahí.
	await _girar(&"mover_der", func() -> bool: return libre.rumbo >= libre.rumbo_max - 0.05, 10.0)
	_comprobar(libre.rumbo <= libre.rumbo_max + 0.0001 and libre.rumbo >= libre.rumbo_max - 0.1,
			"t4_recorrido: a la derecha se llega al tope y no se pasa", "%.2f / %.2f" % [libre.rumbo, libre.rumbo_max])
	var dir := -pan.camara_vista.global_transform.basis.z
	var rumbo_cam := rad_to_deg(atan2(dir.x, -dir.z))
	_comprobar(absf(rumbo_cam - libre.rumbo) < 0.5, "t4_recorrido: la cámara de vista apunta donde dice la mirada", "%.2f / %.2f" % [rumbo_cam, libre.rumbo])
	var semi := MiradaLibre.semicampo(pan.fov, get_viewport().get_visible_rect().size.x / get_viewport().get_visible_rect().size.y)
	_comprobar(libre.rumbo_max + semi <= MapaPanoramica.ARCO_HASTA + 0.01 and libre.rumbo_max + semi >= 59.0 + 9.0,
			"t4_recorrido: en el tope derecho entra la Catedral con su Aullido y el encuadre no sale del arte", "%.1f" % (libre.rumbo_max + semi))
	await _girar(&"mover_arriba", func() -> bool: return libre.cabeceo >= libre.cabeceo_max - 0.05, 8.0)
	_comprobar(libre.cabeceo <= libre.cabeceo_max + 0.0001 and libre.cabeceo >= libre.cabeceo_max - 0.1,
			"t4_recorrido: hacia arriba, tope del cabeceo", "%.2f" % libre.cabeceo)
	await _esperar(0.3)
	_tercera_persona(pan, "arriba a la derecha")
	await _foto("contemplar_extremo_derecho_la_catedral")
	# A la izquierda, hasta el otro tope (el pueblo pesquero).
	await _girar(&"mover_izq", func() -> bool: return libre.rumbo <= libre.rumbo_min + 0.05, 14.0)
	_comprobar(libre.rumbo >= libre.rumbo_min - 0.0001 and libre.rumbo <= libre.rumbo_min + 0.1,
			"t4_recorrido: a la izquierda se llega al otro tope y no se pasa", "%.2f / %.2f" % [libre.rumbo, libre.rumbo_min])
	_comprobar(libre.rumbo_min - semi >= MapaPanoramica.ARCO_DESDE - 0.01 and libre.rumbo_min - semi <= -108.0,
			"t4_recorrido: en el tope izquierdo entran el pueblo pesquero y el cementerio y el encuadre no sale del arte", "%.1f" % (libre.rumbo_min - semi))
	await _girar(&"mover_abajo", func() -> bool: return libre.cabeceo <= -2.0, 8.0)
	await _esperar(0.4)
	_tercera_persona(pan, "a la izquierda")
	await _foto("contemplar_extremo_izquierdo_el_pueblo_pesquero")
	await _girar(&"mover_abajo", func() -> bool: return libre.cabeceo <= libre.cabeceo_min + 0.05, 8.0)
	_comprobar(libre.cabeceo >= libre.cabeceo_min - 0.0001, "t4_recorrido: hacia abajo, tope del cabeceo", "%.2f" % libre.cabeceo)
	await _esperar(0.4)
	_tercera_persona(pan, "abajo")
	# Con la pausa abierta, B cierra la pausa y no saca de la vista.
	interfaz.pausar(true)
	await _esperar(0.2)
	await _evento_accion(&"volver")
	await _esperar(0.3)
	_comprobar(not get_tree().paused and pan.estado == Panoramica.Estado.LIBRE and pan.en_curso,
			"t4_recorrido: B con la pausa abierta cierra la pausa y no saca de la vista libre")
	# B sale.
	await _evento_accion(&"volver")
	await _esperar(0.1)
	_comprobar(pan.estado == Panoramica.Estado.SALIDA, "t4_recorrido: B sale de la vista libre")
	await _hasta(func() -> bool: return not pan.en_curso, 3.0)
	await _esperar(0.7)
	_comprobar(_restaurado(pan, interfaz) and pan.contemplar.activo and not EstadoJuego.panoramica_vista and interfaz.aviso_visible() == "",
			"t4_recorrido: al salir todo vuelve a su sitio, la pista se oculta y «Contemplar» se reactiva")
	_comprobar(_recorte_bajada(pan) < -1.0e8, "t4_recorrido: al salir vuelve a dibujarse la bajada")
	_comprobar(not jugador.camara.sin_transparencias and jugador.frente_visual().dot(Vector3(0, 0, -1)) > 0.95,
			"t4_recorrido: al salir vuelve la transparencia de la cámara del juego y el caballero mira al norte")
	EstadoJuego.panoramica_vista = true


## Tercera persona (mejoras-mirador): cabeza y hombros del caballero caen dentro del encuadre (entre las barras de cine) y
## él mira hacia donde mira la cámara.
func _tercera_persona(pan: Panoramica, donde: String) -> void:
	var camara := pan.camara_vista
	var tamano := get_viewport().get_visible_rect().size
	var cabeza := camara.unproject_position(jugador.global_position + Vector3.UP * 0.9) / tamano
	_comprobar(not camara.is_position_behind(jugador.global_position + Vector3.UP * 0.9)
			and cabeza.x > 0.3 and cabeza.x < 0.7 and cabeza.y > 0.55 and cabeza.y < 0.86,
			"t4_recorrido: %s se le ve la cabeza de espaldas, en primer término" % donde, str(cabeza))
	var dir := -camara.global_transform.basis.z
	var frente := jugador.frente_visual()
	var coseno := Vector2(frente.x, frente.z).normalized().dot(Vector2(dir.x, dir.z).normalized())
	_comprobar(coseno > 0.95, "t4_recorrido: %s el caballero mira adonde mira la cámara" % donde, "%.3f" % coseno)


## Mantiene una acción de movimiento pulsada hasta que se cumpla la condición (con tope en segundos) y la suelta.
## El `recorte_oeste` del suelo del tramo (-1e9: sin recorte).
func _recorte_bajada(pan: Panoramica) -> float:
	var terreno := pan.get_parent().get_node(^"Terreno") as MeshInstance3D
	return float((terreno.material_override as ShaderMaterial).get_shader_parameter(&"recorte_oeste"))

func _girar(accion: StringName, condicion: Callable, limite: float) -> void:
	Input.action_press(accion)
	var t := 0.0
	while t < limite and not (condicion.call() as bool):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_release(accion)


## Espera a que una condición se cumpla (con tope en segundos).
func _hasta(condicion: Callable, limite: float) -> void:
	var t := 0.0
	while t < limite and not (condicion.call() as bool):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


func _telones_visibles(pan: Panoramica) -> int:
	var n := 0
	for t in pan.telones:
		n += 1 if t.visible else 0
	return n + (1 if pan.cielo.visible else 0)


func _restaurado(pan: Panoramica, interfaz: Interfaz) -> bool:
	return not pan.en_curso and jugador.con_control() and not interfaz.menu_bloqueado and interfaz.cine().barras_puestas() < 0.05 \
			and get_viewport().get_camera_3d() == jugador.camara and _telones_visibles(pan) == 0 and not pan.bosque.visible \
			and nivel.tramos.all(func(t: Tramo) -> bool: return t.visible != nivel.activacion.dormido(t))


func _tramo_local(n: Node3D) -> Vector2:
	var l := nivel.sello.to_local(n.global_position)
	return Vector2(l.x, l.z)


## Un evento de acción (llega a `_input`, a diferencia de Input.action_press).
func _evento_accion(accion: StringName) -> void:
	var e := InputEventAction.new()
	e.action = accion
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var s := InputEventAction.new()
	s.action = accion
	s.pressed = false
	Input.parse_input_event(s)