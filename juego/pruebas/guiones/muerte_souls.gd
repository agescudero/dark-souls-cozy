extends "res://pruebas/piloto/piloto.gd"
## Muerte tipo Souls en la demo (tarea muerte-souls, CA1–CA4):
##   - Morir con 3 de esperanza deja un montón grande (valor 3) donde cayó y se reaparece con 1.
##   - Morir otra vez sin recogerlo lo pierde para siempre: queda un único montón, el nuevo, con lo que se llevaba (1).
##   - Recogerlo suma su valor, suena «esperanza_recuperada» y sale «Has recuperado la esperanza»; el registro se borra.
##   - Morir con 0 de esperanza no deja montón y se reaparece con 1.
## El caballero muere con Jugador._morir(): lo que se prueba es lo que viene después.

var _reapariciones := 0


func _escena() -> String:
	return get_tree().current_scene.scene_file_path


func _montones() -> Array[Node]:
	var vivos: Array[Node] = []
	for n: Node in get_tree().get_nodes_in_group(MontonEsperanza.GRUPO):
		if not n.is_queued_for_deletion():
			vivos.append(n)
	return vivos


func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_reapariciones > antes, "muerte_souls: tras morir, reaparece", "%.1f s" % t)
	await _esperar(0.5)



## Lejos de todo punto de reaparición (más de 5 m): si no, el montón nace dentro del imán y se recoge al instante.
func _alejarse(z := -24.0) -> void:
	_colocar(Vector3(0.0, 0.1, z))
	jugador._t_gracia = 0.0
	await _esperar(0.8)

func guion() -> void:
	Controles.forzado = true
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	var sonidos: Array[StringName] = []
	Sonidos.reproducido.connect(func(evento: StringName) -> void: sonidos.append(evento))
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	await _esperar(0.5)
	_comprobar(EstadoJuego.esperanza == 0 and _montones().is_empty(), "muerte_souls: se empieza sin esperanza ni montón")

	# --- Morir con 3 ---
	await _alejarse()
	# Una vasija rota antes de morir vuelve entera con el reinicio del mundo.
	var vasija := get_tree().get_first_node_in_group(&"destructibles") as Destructible
	_comprobar(vasija != null, "muerte_souls: hay vasijas o cajas en la demo")
	if vasija:
		for i in 3:  # una vasija se rompe de un golpe, una caja de dos
			if vasija.visible:
				vasija.recibir_golpe(Golpe.new(vasija.global_position + Vector3.FORWARD, 9.0))
		_comprobar(not vasija.visible and vasija.collision_layer == 0 and not vasija.is_in_group(&"destructibles"),
				"muerte_souls: la vasija rota se oculta y deja de estorbar")
	EstadoJuego.sumar_esperanza(3)
	var cayo := jugador.global_position
	await _morir_y_reaparecer()
	_comprobar(EstadoJuego.esperanza == 1, "muerte_souls: se reaparece con 1 de esperanza", str(EstadoJuego.esperanza))
	_comprobar(vasija == null or (vasija.visible and vasija.collision_layer == Capas.DESTRUCTIBLES and vasija.is_in_group(&"destructibles")),
			"muerte_souls: la vasija rota vuelve entera con el reinicio del mundo")
	_comprobar(EstadoJuego.hay_monton_en(_escena()) and EstadoJuego.monton["valor"] == 3,
			"muerte_souls: el registro lleva todo lo que llevaba (3)", str(EstadoJuego.monton))
	var montones := _montones()
	_comprobar(montones.size() == 1, "muerte_souls: hay un montón en la escena", str(montones.size()))
	var m := montones[0] as LlamaEsperanza if not montones.is_empty() else null
	_comprobar(m != null and m.es_monton and m.valor == 3 and m.escala_base > 1.5,
			"muerte_souls: es una llamita grande de valor 3")
	_comprobar(m != null and Vector2(m.global_position.x - cayo.x, m.global_position.z - cayo.z).length() < 2.0,
			"muerte_souls: está donde cayó", "%s" % (m.global_position if m else Vector3.ZERO))

	# --- Morir otra vez sin recogerlo ---
	await _alejarse(-27.0)
	await _morir_y_reaparecer()
	await _esperar(0.3)
	montones = _montones()
	_comprobar(montones.size() == 1 and EstadoJuego.monton["valor"] == 1,
			"muerte_souls: el montón viejo se pierde y queda uno nuevo con lo llevado (1)",
			"%d montones, %s" % [montones.size(), str(EstadoJuego.monton)])
	_comprobar(EstadoJuego.esperanza == 1, "muerte_souls: y se reaparece con 1 otra vez")

	# --- Recogerlo ---
	sonidos.clear()
	var llama := montones[0] as LlamaEsperanza
	_colocar(llama.global_position + Vector3(0.0, 0.1, 0.0))
	var t := 0.0
	while is_instance_valid(llama) and not llama.esta_recogida() and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.3)
	_comprobar(EstadoJuego.esperanza == 2, "muerte_souls: recoger el montón suma su valor (1 + 1)", str(EstadoJuego.esperanza))
	_comprobar(EstadoJuego.monton.is_empty() and _montones().is_empty(), "muerte_souls: el registro y el nodo se borran")
	_comprobar(&"esperanza_recuperada" in sonidos and not &"esperanza" in sonidos,
			"muerte_souls: suena el alivio, no el tintineo", str(sonidos))
	var texto: String = interfaz._mensajes._narrativo.text
	_comprobar(texto.contains("Has recuperado la esperanza"), "muerte_souls: sale «Has recuperado la esperanza»", texto)

	# --- Morir sin nada ---
	await _alejarse()
	EstadoJuego.gastar_esperanza(EstadoJuego.esperanza)
	await _morir_y_reaparecer()
	_comprobar(EstadoJuego.monton.is_empty() and _montones().is_empty() and EstadoJuego.esperanza == 1,
			"muerte_souls: con 0 no hay montón y se reaparece con 1")
	_terminar()
