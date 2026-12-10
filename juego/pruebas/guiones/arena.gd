extends "res://pruebas/piloto/piloto.gd"
## Arena: el esqueleto sin escudo nunca se cubre (un golpe de frente le entra). El esqueleto mago tiene 2 de vida
## y lanza bolas de fuego: el escudo las para sin daño; si impactan, quitan 2.


func inicio() -> Vector3:
	return Vector3(-1.6, 0, -37.6)


## Espera a que una bola de fuego hostil nazca y explote (o se agote el tiempo). Devuelve si vio alguna.
func _esperar_bola(limite := 6.0) -> bool:
	var vista := false
	var t := 0.0
	while t < limite:
		var hay := false
		for n: Node in get_parent().get_node(^"Arena").get_children():
			hay = hay or (n is BolaFuego and not n.is_queued_for_deletion())
		if hay:
			vista = true
		elif vista:
			return true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return vista


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()  # coloca enemigos a mano y no prueba la detección (ver guion sigilo)
	var arena := get_parent().get_node(^"Arena")
	var mago := arena.get_node(^"MagoIzq") as EsqueletoMago
	_apartar(arena.get_node(^"MagoDer") as Enemigo)
	var s := arena.get_node(^"SinEscudo1") as Esqueleto
	for i in range(2, 6):
		_apartar(arena.get_node(NodePath("SinEscudo%d" % i)) as Enemigo)
	mago.process_mode = Node.PROCESS_MODE_DISABLED  # de momento, quieto
	# 1. Sin escudo: en acecho, de cara, no se cubre
	s.ataca = false
	s.global_position = jugador.global_position + Vector3(1.3, 0, 0)
	s.reset_physics_interpolation()
	await _esperar(0.8)
	_comprobar(s.estado == Enemigo.Estado.ACECHO and is_zero_approx(s.anim.guardia_obj),
			"arena: el esqueleto sin escudo acecha sin alzar guardia", Enemigo.Estado.keys()[s.estado])
	var de_frente := s.global_position + s.frente_visual()
	var res := s.recibir_golpe(Golpe.new(de_frente, 1.0, 1))
	_comprobar(res == Golpe.HERIDO and s.vida == 2, "arena: un golpe de frente le entra (no tiene escudo)", str(res))
	_apartar(s)
	# 2. El mago: 2 de vida
	_comprobar(mago.vida_maxima == 2 and mago.vida == 2, "arena: el esqueleto mago tiene 2 de vida", "%d" % mago.vida)
	# 3. Bola de fuego contra el escudo: sin daño
	mago.process_mode = Node.PROCESS_MODE_INHERIT
	jugador._t_gracia = 0.0
	await _mirar_a(mago.global_position)
	Input.action_press(&"defender")
	var vida := jugador.vida
	var bloqueo := [false]
	var vigilar := func() -> void:
		while is_instance_valid(jugador) and not bloqueo[0]:
			bloqueo[0] = jugador.estado == Jugador.Estado.BLOQUEO
			await get_tree().physics_frame
	vigilar.call()
	var vio := await _esperar_bola()
	await _foto("bola_bloqueada")
	Input.action_release(&"defender")
	print("arena: bola contra el escudo: vista %s, bloqueo %s, vida %d → %d" % [vio, bloqueo[0], vida, jugador.vida])
	_comprobar(vio and bloqueo[0] and jugador.vida == vida, "arena: el escudo para la bola de fuego del mago (sin daño)",
			"vista %s, bloqueo %s, vida %d → %d" % [vio, bloqueo[0], vida, jugador.vida])
	# 4. Sin guardia: le quita 2
	await _esperar(0.4)
	jugador._t_gracia = 0.0
	vida = jugador.vida
	vio = await _esperar_bola()
	await _esperar(0.1)
	print("arena: bola sin guardia: vista %s, vida %d → %d" % [vio, vida, jugador.vida])
	_comprobar(vio and jugador.vida == vida - 2, "arena: si la bola impacta, quita 2", "vida %d → %d" % [vida, jugador.vida])
	# 5. Dos golpes y el mago cae
	mago.recibir_golpe(Golpe.new(mago.global_position + mago.frente_visual(), 1.0, 1))
	mago.recibir_golpe(Golpe.new(mago.global_position + mago.frente_visual(), 1.0, 1))
	await _esperar(0.3)
	_comprobar(mago.estado == Enemigo.Estado.MUERTO, "arena: el mago cae con dos golpes", Enemigo.Estado.keys()[mago.estado])
	_terminar()
