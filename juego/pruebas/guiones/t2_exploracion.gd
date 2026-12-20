extends "res://pruebas/piloto/piloto.gd"
## Santuario, desvíos (tarea t2-desvios-estatuas): «Observar» en las estatuas E1–E4 (y no en E5 ni con un enemigo en la
## plaza), la llamita del balcón D3 vista desde el pasaje, las dos llamitas y las ocho vasijas con su oro. Coloca al
## caballero junto a cada cosa (el recorrido andando lo prueba t2_recorrido). Con --capturas, fotos de cada sitio.

## Por dónde llega el caballero a cada estatua (E1–E5): la estatua lo recibe de frente.
const LLEGADA := [Vector2(12.5, 54), Vector2(33.5, 31), Vector2(51, 57), Vector2(89, 18.5), Vector2(107, 27.5)]
## Desde dónde se llega a cada llamita.
const JUNTO_LLAMITA := [Vector2(10, 21.8), Vector2(78.75, 40)]
## [nombre, sitio del caballero] de las fotos sueltas.
const FOTOS := [["atrio", Vector2(12.5, 50)], ["hornacina", Vector2(50.5, 56.5)], ["cornisa", Vector2(22, 18.5)],
		["balcon_raices", Vector2(10.5, 21.5)], ["balcon_d3", Vector2(78.75, 39.5)], ["plaza", Vector2(34, 27)],
		["e5", Vector2(111.8, 20.6)]]

var nivel: NivelTutorial
var interfaz: Interfaz
var _desvios: Node3D


func inicio() -> Vector3:
	return _en(Vector2(12.5, 50))


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.camara.apagar()
	jugador._t_gracia = 999.0
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"curar")
	_desvios = nivel.santuario.get_node(^"Desvios")
	await _esperar(0.3)
	await _fotos()
	await _estatuas()
	await _plaza_con_enemigo()
	await _promesa_del_balcon()
	await _llamitas()
	await _vasijas()
	_nada_de_copas_delante()
	_terminar()


func _fotos() -> void:
	if _capturas == "":
		return
	for foto: Array in FOTOS:
		_colocar(_en(foto[1]))
		await _esperar(0.8)
		await _foto(foto[0])


## Un sitio a 1,4 m de la estatua n, del lado por el que se llega.
func _delante(n: int) -> Vector2:
	var p: Vector2 = MapaRuinas.ESTATUAS[n][0]
	return p + (LLEGADA[n] - p).normalized() * 1.4


func _estatuas() -> void:
	var m := interfaz.mensajes()
	for n in 5:
		var estatua := _desvios.get_node("E%d" % (n + 1)) as StaticBody3D
		_comprobar(estatua.get(&"encendida") != true and estatua.find_child("Llama", true, false) == null
				and estatua.find_child("BrilloUsable*", true, false) == null,
				"t2_exploracion: E%d apagada y sin destello" % (n + 1))
		var frente := Vector2(estatua.global_basis.z.x, estatua.global_basis.z.z).normalized()
		var llega: Vector2 = (LLEGADA[n] - (MapaRuinas.ESTATUAS[n][0] as Vector2)).normalized()
		_comprobar(frente.dot(llega) > 0.95, "t2_exploracion: E%d mira hacia donde llega el caballero" % (n + 1),
				"%.0f° de desvío" % rad_to_deg(frente.angle_to(llega)))
	_comprobar(_desvios.get_node(^"E5").get_node_or_null(^"Observar") == null, "t2_exploracion: E5 no se observa")
	EstadoJuego.esperanza = 2
	jugador.vida = 1
	for n in 4:
		var estatua := _desvios.get_node("E%d" % (n + 1)) as StaticBody3D
		_colocar(_en(_delante(n)))
		await _esperar(0.3)
		await _mirar_a(estatua.global_position)
		var observar := estatua.get_node_or_null(^"Observar") as Interactuable
		_comprobar(observar != null and jugador.interaccion.elegido == observar
				and tr(&"t2_observar").get_slice("} ", 1) in m.flotante_visible(),
				"t2_exploracion: junto a E%d sale «Observar»" % (n + 1), m.flotante_visible())
		await _foto("e%d_observar" % (n + 1))
		await _boton_mando(JOY_BUTTON_Y)
		await _esperar(0.8)
		_comprobar(tr(&"t2_elanda") in m.narrativo_visible(),
				"t2_exploracion: E%d dice «Elanda, diosa de la esperanza»" % (n + 1), m.narrativo_visible())
		await _foto("e%d_mensaje" % (n + 1))
		await _esperar(4.5)  # que el mensaje se vaya
	_comprobar(EstadoJuego.esperanza == 2 and jugador.vida == 1, "t2_exploracion: junto a una estatua, Y no cura")
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar(0.8)
	_comprobar(tr(&"t2_elanda") in m.narrativo_visible(), "t2_exploracion: se puede observar otra vez")
	jugador.vida = jugador.vida_max()
	# Andando contra E1 no se atraviesa.
	var e1 := (_desvios.get_node(^"E1") as Node3D).global_position
	_colocar(_en(Vector2(12.5, 47)))
	await _esperar(0.2)
	await _ir_a(e1, 0.1, 2.0)
	var cerca := Vector2(jugador.global_position.x - e1.x, jugador.global_position.z - e1.z).length()
	_comprobar(cerca > 0.7, "t2_exploracion: la estatua es sólida", "a %.2f m de su centro" % cerca)


## Con un esqueleto en pie en la plaza, E2 no ofrece «Observar»; dormido o muerto, sí.
func _plaza_con_enemigo() -> void:
	var observar := _desvios.get_node(^"E2/Observar") as Interactuable
	var e := (load("res://escenas/esqueleto_sin_escudo.tscn") as PackedScene).instantiate() as Esqueleto
	e.position = _en(Vector2(29, 22.5))
	nivel.add_child(e)
	e.process_mode = Node.PROCESS_MODE_DISABLED  # que no ataque: solo cuenta que esté en pie
	_colocar(_en(_delante(1)))
	await _esperar(0.3)
	await _mirar_a(observar.global_position)
	_comprobar(e.zona == &"t2_plaza" and not observar.activo and interfaz.mensajes().flotante_visible() == "",
			"t2_exploracion: con un enemigo en pie en la plaza, E2 no ofrece «Observar»",
			"zona «%s», aviso «%s»" % [e.zona, interfaz.mensajes().flotante_visible()])
	for estado: Enemigo.Estado in [Enemigo.Estado.DORMIDO, Enemigo.Estado.MUERTO]:
		e.estado = estado
		await _esperar(0.2)
		_comprobar(observar.activo, "t2_exploracion: con el enemigo %s, E2 sí"
				% Enemigo.Estado.keys()[estado].to_lower())
	e.queue_free()
	await _esperar(0.2)


## ⑩: desde algún punto del pasaje, la llamita del balcón D3 se ve (en pantalla y sin escenario delante).
func _promesa_del_balcon() -> void:
	var llama := _desvios.get_node(^"Llamita2") as LlamaEsperanza
	var cam := jugador.camara
	var vistos: Array[Vector2] = []
	for i in MapaRuinas.PASAJE.size() - 1:
		for k in 4:
			var p := MapaRuinas.PASAJE[i].lerp(MapaRuinas.PASAJE[i + 1], k / 4.0)
			_colocar(_en(p))
			await get_tree().physics_frame
			await get_tree().process_frame
			var punto := llama.punto_llama()
			var q := PhysicsRayQueryParameters3D.create(punto, punto + cam.global_basis.z * 30.0, Capas.ESCENARIO)
			if cam.is_position_in_frustum(punto) and llama.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				vistos.append(p)
	_comprobar(not vistos.is_empty(), "t2_exploracion: la llamita del balcón D3 se ve desde el pasaje")
	if not vistos.is_empty():
		print("t2_exploracion · se ve desde %d puntos, p. ej. %s" % [vistos.size(), vistos[vistos.size() / 2]])
		_colocar(_en(vistos[vistos.size() / 2]))
		await _esperar(0.8)
		await _foto("pasaje_promesa")


func _llamitas() -> void:
	var antes := EstadoJuego.esperanza
	for n in JUNTO_LLAMITA.size():
		var llama := _desvios.get_node_or_null("Llamita%d" % (n + 1)) as LlamaEsperanza
		_comprobar(llama != null, "t2_exploracion: la llamita %d sigue en su balcón" % (n + 1))
		if llama == null:
			continue
		_colocar(_en(JUNTO_LLAMITA[n]))
		await _esperar(0.4)
		await _ir_a(Vector3(llama.global_position.x, jugador.global_position.y, llama.global_position.z), 0.4, 3.0)
		await _esperar(1.5)
	_comprobar(EstadoJuego.esperanza == antes + 2, "t2_exploracion: las dos llamitas dan 2 de esperanza",
			"%d" % (EstadoJuego.esperanza - antes))


func _vasijas() -> void:
	var antes := EstadoJuego.oro
	var enteras: Array[String] = []
	for n in MapaRuinas.VASIJAS.size():
		var sitio: Vector2 = MapaRuinas.VASIJAS[n][0]
		var vasija := _desvios.get_node_or_null("Vasija%d" % (n + 1)) as Destructible
		if vasija == null:
			enteras.append("no está la %d" % (n + 1))
			continue
		var centro := MapaRuinas.ATRIO if n < 3 else (MapaRuinas.HORNACINA if n < 6 else (MapaRuinas.BALCON_D3 if n < 8 else Vector2(66, 10.5)))
		_colocar(_en(sitio + (centro - sitio).normalized() * 0.8))
		await _esperar(0.4)
		var donde := vasija.global_position
		for intento in 3:
			if not is_instance_valid(vasija) or vasija.esta_roto():
				break
			await _mirar_a(donde)
			await _atacar_hacia(donde, 1)
			await _esperar(0.4)
		if is_instance_valid(vasija) and not vasija.esta_roto():
			enteras.append("%s" % sitio)
			continue
		await _esperar(0.8)  # que las monedas se posen
		await _recoger_monedas()
	_comprobar(enteras.is_empty(), "t2_exploracion: las once vasijas se rompen", ", ".join(enteras))
	_comprobar(EstadoJuego.oro == antes + 20, "t2_exploracion: recojo las 20 monedas", "%d" % (EstadoJuego.oro - antes))


func _recoger_monedas() -> void:
	for nodo: Node in get_tree().get_nodes_in_group(&"monedas"):
		if not is_instance_valid(nodo):
			continue
		var moneda := nodo as MonedaOro
		if not moneda.esta_recogida():
			await _ir_a(moneda.global_position, 0.2, 2.0)
			await _esperar(0.2)


## Ningún árbol con copa entre la cámara (al sureste) y lo que se ha venido a ver.
func _nada_de_copas_delante() -> void:
	var sitios: Array[Vector2] = []
	for e: Array in MapaRuinas.ESTATUAS:
		sitios.append(e[0])
	for v: Array in MapaRuinas.VASIJAS:
		sitios.append(v[0])
	sitios.append_array(MapaRuinas.LLAMITAS)
	sitios.append_array(MapaRuinas.ARBUSTOS)
	var tapados: Array[Vector2] = []
	var hacia_camara := Vector2.ONE.normalized()
	for p in sitios:
		for copa: Vector2 in nivel.santuario.copas:
			if copa in MapaRuinas.SETO_REPISA:
				continue  # el seto que tapa la repisa desde la terraza tapa a propósito
			if Geometria.distancia_segmento(copa, p, p + hacia_camara * 4.5) < 1.5:
				tapados.append(p)
				break
	_comprobar(tapados.is_empty(), "t2_exploracion: el bosque no tapa nada de los desvíos", str(tapados))
