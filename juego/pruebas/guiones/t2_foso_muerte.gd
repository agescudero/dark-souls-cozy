extends "res://pruebas/piloto/piloto.gd"
## Morir a mitad de la sala del foso (tarea t2-sala-foso, CA11; muerte-souls), partiendo de la escena ya vista: se reaparece en el
## inicio del tutorial (no hay memorial de K) sin cinemática, el mundo se reinicia (el mago caído vuelve con los demás, con la
## vida llena) y no conjuran hasta cruzar otra vez.

var nivel: NivelTutorial
var foso: SecuenciaFoso
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
var _bolas := 0


func limite_s() -> float:
	return 120.0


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
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.camara.apagar()
	await _esperar(0.8)
	foso = nivel.santuario.foso
	EstadoJuego.cinematica_foso_vista = true
	foso.call(&"_ya_vista")
	await _esperar(0.5)
	var m1 := foso.magos[SecuenciaFoso.M1]
	var m2 := foso.magos[SecuenciaFoso.M2]
	var m4 := foso.magos[SecuenciaFoso.M4]
	for m: EsqueletoMago in [m1, m2, m4]:
		m.bola_lanzada.connect(func(_b: BolaFuego) -> void: _bolas += 1)
	_comprobar(foso.k.muerto and foso.magos[SecuenciaFoso.M3] == null,
			"t2_foso_muerte: con la escena vista, K yace y M3 no está")
	_comprobar(m1.esta_vivo() and m2.esta_vivo() and m4.esta_vivo(), "t2_foso_muerte: y quedan tres magos en pie")
	await _esperar(3.0)
	_comprobar(_bolas == 0 and not foso.combate.director.activo, "t2_foso_muerte: en la antesala no conjura nadie", str(_bolas))

	_colocar(_en(Vector2(108, 27.5)))
	await _esperar(3.5)
	_comprobar(_bolas > 0, "t2_foso_muerte: al cruzar la línea empiezan", str(_bolas))
	_comprobar(not foso.en_cinematica and jugador.con_control(), "t2_foso_muerte: sin cinemática")
	m1.morir_ya()
	m2.vida = 1
	await _esperar(0.3)
	jugador.vida = 0
	jugador.call(&"_morir")
	await _esperar(0.3)
	_comprobar(not foso.combate.director.activo, "t2_foso_muerte: con el caballero muerto, el director se para")
	_comprobar(get_tree().get_nodes_in_group(&"proyectiles").filter(func(n: Node) -> bool:
			return n is BolaFuego and not n.is_queued_for_deletion()).is_empty(), "t2_foso_muerte: y no quedan bolas en vuelo")
	var t := 0.0
	while t < 12.0 and not (jugador.esta_vivo() and jugador.con_control()):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.5)
	var inicio := (get_tree().get_first_node_in_group(&"reaparicion") as Node3D).global_position
	_comprobar(jugador.global_position.distance_to(inicio) < 1.5, "t2_foso_muerte: se reaparece en el inicio del tutorial", str(_local().snappedf(0.1)))
	_comprobar(not is_instance_valid(foso.sombra), "t2_foso_muerte: y la sala no vuelve a estar a oscuras")
	m1 = foso.magos[SecuenciaFoso.M1]
	_comprobar(is_instance_valid(m1) and m1.esta_vivo() and m1.vida == m1.vida_maxima, "t2_foso_muerte: el mago caído vuelve, con la vida llena")
	_comprobar(m2.esta_vivo() and m4.esta_vivo(), "t2_foso_muerte: los otros dos siguen en pie")
	_comprobar(m2.vida == m2.vida_maxima, "t2_foso_muerte: y con la vida llena", "%d de %d" % [m2.vida, m2.vida_maxima])
	_bolas = 0
	await _esperar(3.0)
	_comprobar(_bolas == 0, "t2_foso_muerte: no conjuran hasta que vuelva a cruzar", str(_bolas))

	jugador.invulnerable_guion = true
	_colocar(_en(Vector2(104.2, 27.5)))
	await _esperar(0.3)
	t = 0.0
	while t < 2.0 and _local().x < 107.0:
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(not foso.en_cinematica and jugador.con_control(), "t2_foso_muerte: cruzar otra vez no lanza la cinemática")
	await _esperar(4.0)
	_comprobar(_bolas > 0 and foso.combate.director.vivos() == 3, "t2_foso_muerte: y los tres vuelven a tirar",
			"%d bolas, %d vivos" % [_bolas, foso.combate.director.vivos()])
	await _calma_tras_rescate()
	_terminar()


## Caer al foso con magos en pie (CA12): tras volver al borde, 1,5 s sin ningún conjuro; después, siguen.
func _calma_tras_rescate() -> void:
	var rescates: Array[bool] = []
	var anotar := func(revivido: bool) -> void: rescates.append(revivido)
	jugador.reaparecio.connect(anotar)
	jugador.vida = jugador.vida_max()
	var w := Vector2(111, 18.3) + _o
	jugador.global_position = Vector3(w.x, -6.5, w.y)
	jugador.reset_physics_interpolation()
	var t := 0.0
	while t < 8.0 and rescates.is_empty():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	jugador.reaparecio.disconnect(anotar)
	_comprobar(rescates == [false], "t2_foso_muerte: caer con magos en pie es un rescate", str(rescates))
	t = 0.0
	while t < 6.0 and not _alguno_conjurando():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(t > 1.3 and t < 2.6, "t2_foso_muerte: tras el rescate callan 1,5 s y luego siguen", "%.2f s" % t)


func _alguno_conjurando() -> bool:
	for m in foso.magos:
		if is_instance_valid(m) and m.tirando():
			return true
	return false
