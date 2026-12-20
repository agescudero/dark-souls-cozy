extends "res://pruebas/piloto/piloto.gd"
## Caer al foso del santuario (tarea t2-sala-foso, CA12): se vuelve al borde con un rombo menos y sin empujón; con el
## último rombo se muere y se reaparece en el inicio del tutorial; un cadáver que cae no muere dos veces, ni quien muere durante el fundido
## del rescate.

var nivel: NivelTutorial
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
var _apariciones: Array[bool] = []  ## un valor por cada «reaparecio», con su «revivido»


func inicio() -> Vector3:
	return _en(Vector2(101.2, 23))


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + _o
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _local() -> Vector2:
	return Vector2(jugador.global_position.x, jugador.global_position.z) - _o


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	if nivel.santuario.get(&"foso") != null:
		(nivel.santuario.get(&"foso") as Node).call(&"apagar")
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.camara.apagar()
	jugador.reaparecio.connect(func(revivido: bool) -> void: _apariciones.append(revivido))
	await _esperar(0.8)
	await _con_vida()
	await _con_el_ultimo_rombo()
	await _cadaver()
	await _muere_en_el_fundido()
	_terminar()


func _caer() -> void:
	_colocar(_en(Vector2(111, 22)))
	await _esperar(0.4)
	_apariciones.clear()
	var t := 0.0
	while t < 8.0 and _apariciones.is_empty():
		_mover(Vector3(0, 0, -1) if jugador.con_control() and _local().y > 19.0 else Vector3.ZERO)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


func _con_vida() -> void:
	var antes := jugador.vida
	await _caer()
	var donde := jugador.global_position
	_comprobar(_apariciones == [false], "t2_foso_caida: caer es un rescate, no una muerte", str(_apariciones))
	_comprobar(jugador.vida == antes - 1, "t2_foso_caida: se pierde 1 rombo", "%d de %d" % [jugador.vida, antes])
	_comprobar(MapaRuinas.en_foso(_local()) < -0.9, "t2_foso_caida: reaparece en el borde, sobre la plataforma",
			str(_local().snappedf(0.1)))
	await _esperar(0.6)
	var movido := ((jugador.global_position - donde) * Vector3(1, 0, 1)).length()
	_comprobar(movido < 0.1 and jugador.con_control(), "t2_foso_caida: sin empujón y con el control", "%.2f m" % movido)
	await _esperar(1.5)


func _con_el_ultimo_rombo() -> void:
	jugador.vida = 1
	await _caer()
	_comprobar(jugador.vida == 0 and jugador.estado == Jugador.Estado.MUERTO,
			"t2_foso_caida: con el último rombo, muere", "vida %d, estado %s" % [jugador.vida, Jugador.Estado.keys()[jugador.estado]])
	await _esperar(5.0)
	_comprobar(_apariciones == [false, true], "t2_foso_caida: y reaparece una vez", str(_apariciones))
	_comprobar(jugador.global_position.distance_to((get_tree().get_first_node_in_group(&"reaparicion") as Node3D).global_position) < 1.5 and jugador.vida == jugador.vida_max(),
			"t2_foso_caida: en el inicio, con la vida llena", "%s, vida %d" % [_local().snappedf(0.1), jugador.vida])
	await _esperar(1.6)


func _cadaver() -> void:
	_colocar(_en(Vector2(111, 22)))
	await _esperar(0.4)
	_apariciones.clear()
	jugador.vida = 0
	jugador.call(&"_morir")
	var w := Vector2(111, 18.3) + _o
	jugador.global_position = Vector3(w.x, 7.0, w.y)
	jugador.reset_physics_interpolation()
	await _esperar(5.5)
	_comprobar(_apariciones == [true], "t2_foso_caida: un cadáver que cae no se rescata: reaparece una sola vez",
			str(_apariciones))
	_comprobar(jugador.vida == jugador.vida_max() and jugador.con_control(),
			"t2_foso_caida: tras el cadáver, vivo y con la vida llena", "vida %d" % jugador.vida)
	await _esperar(1.6)


func _muere_en_el_fundido() -> void:
	_colocar(_en(Vector2(111, 22)))
	await _esperar(0.4)
	_apariciones.clear()
	var w := Vector2(111, 18.3) + _o
	jugador.global_position = Vector3(w.x, -6.5, w.y)
	var t := 0.0
	while t < 2.0 and jugador.estado != Jugador.Estado.BLOQUEADO:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	jugador.vida = 0
	jugador.call(&"_morir")
	await _esperar(5.5)
	_comprobar(_apariciones == [true], "t2_foso_caida: morir durante el fundido del rescate: una sola reaparición",
			str(_apariciones))
	_comprobar(jugador.vida == jugador.vida_max() and jugador.con_control(),
			"t2_foso_caida: tras morir en el fundido, vivo y con la vida llena", "vida %d" % jugador.vida)
