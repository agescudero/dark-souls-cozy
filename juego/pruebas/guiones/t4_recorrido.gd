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
	Vector2(32, 15.5), Vector2(32, 13), "B07_la_puerta_sellada", Vector2(34, 17.5), Vector2(37.5, 17.5), "B08_pedestal_este",
	Vector2(32, 13),
]
## Con la puerta abierta, hasta la bajada.
const DESDE_LA_PUERTA := [
	Vector2(32, 11), "B09_la_puerta_abierta", Vector2(32, 8), Vector2(32, 5.5), Vector2(32, 3.4), "B10_el_mirador",
	Vector2(27, 5.5), Vector2(22, 5.5), "B11_la_bajada", Vector2(20.5, 5.5),
]

var nivel: NivelTutorial
var _andado := 0.0  ## s
var _atascos: Array[String] = []
var _caidas: Array[String] = []


func limite_s() -> float:
	return 240.0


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
	_colocar(_mundo(Vector2(20, 50)))
	await _esperar(0.3)
	var puerta := nivel.sello.puerta
	_comprobar(not puerta.esta_abierta, "t4_recorrido: la puerta de la sala del sello empieza cerrada")
	_marcadores()
	var punto_de_reaparicion := EstadoJuego.memorial_activo.duplicate()
	var escena := get_tree().current_scene
	await _recorrer(HASTA_LA_PUERTA)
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
	_comprobar(_atascos.is_empty(), "t4_recorrido: llega andando a todos los puntos, de la cámara a la bajada",
			", ".join(_atascos.slice(0, 4)))
	_comprobar(_caidas.is_empty(), "t4_recorrido: siempre con los pies en el suelo del sitio", ", ".join(_caidas.slice(0, 4)))
	print("t4_recorrido · %.0f s andando" % _andado)
	_comprobar(get_tree().current_scene == escena and jugador.con_control() and not nivel.sello.fin.cruzado,
			"t4_recorrido: sin carga, fundido ni «Continuará…» hasta el final del mirador")
	_comprobar(EstadoJuego.memorial_activo == punto_de_reaparicion, "t4_recorrido: ningún checkpoint nuevo")
	# La línea de «Continuará…»: x = 19, de z = 4 a z = 7. En el tramo 3 ya no hay ninguna.
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	await _andar_hasta_perder_control(_mundo(Vector2(17.5, 5.5)))
	await _esperar(0.4)
	_comprobar(nivel.sello.fin.cruzado and tr(&"fin_seccion") in interfaz.mensajes().aviso_visible(),
			"t4_recorrido: al cruzar la línea de la bajada sale «Continuará…»", interfaz.mensajes().aviso_visible())
	if not nivel.sello.fin.cruzado:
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
	_comprobar(tramo.get_node_or_null(^"FinProvisional") != null and nivel.camara.get_node_or_null(^"FinProvisional") == null,
			"t4_recorrido: el «Continuará…» está en el tramo 4 y no en el 3")


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if nivel else 10.0, w.y)


func _andar(destino: Vector3) -> void:
	var antes := Time.get_ticks_msec()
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
		print("  atasco: %s tras %d ms" % [_atascos[-1], Time.get_ticks_msec() - antes])


func _local(n: Node3D) -> Vector2:
	return _local_v(Vector2(n.global_position.x, n.global_position.z))


func _local_v(w: Vector2) -> Vector2:
	return (w - Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)).snappedf(0.1)
