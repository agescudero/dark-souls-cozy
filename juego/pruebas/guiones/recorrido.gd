extends "res://pruebas/piloto/piloto.gd"
## Recorrido: rompe vasijas con el combo, rueda, salta el foso, sube los pilares hasta la cima, defiende y baja andando.


func guion() -> void:
	Controles.forzado = true
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):  # prueba de movimiento: sin enemigos
		_apartar(e as Enemigo)
	await _esperar(1.0)
	await _foto("reposo")
	var piezas := _destructibles()
	# Combo contra la primera vasija y la caja
	await _ir_a(Vector3(1.35, 0, 1.6))
	await _atacar_hacia(Vector3(2.0, 0, 1.0), 2)
	await _esperar(0.5)
	await _ir_a(Vector3(-1.6, 0, 1.9))
	await _atacar_hacia(Vector3(-2.4, 0, 1.2), 5)
	await _esperar(0.6)
	await _foto("tras_combo")
	_comprobar(_destructibles() <= piezas - 2, "recorrido: el combo rompe vasijas y cajas",
			"quedan %d de %d" % [_destructibles(), piezas])
	# Voltereta y carrera hacia el foso
	await _ir_a(Vector3(0.0, 0, 2.5))
	await _rodar_hacia(Vector3(0, 0, -1))
	await _ir_a(Vector3(0.0, 0, 0.6))
	await _saltar_a(Vector3(0.0, 0, -5.0), 3.5)
	await _foto("foso_saltado")
	_comprobar(jugador.global_position.z < -4.4 and jugador.global_position.y > -0.2, "recorrido: salta el foso",
			"está en %s" % jugador.global_position)
	# Pilares
	await _ir_a(Vector3(-2.55, 0, -4.2))
	await _saltar_a(Vector3(-2.55, 0.45, -5.75))
	await _saltar_a(Vector3(-2.6, 0.95, -7.7))
	await _saltar_a(Vector3(-0.7, 1.5, -9.3), 1.7)
	await _foto("pilar_3")
	_comprobar(jugador.global_position.y > 1.4, "recorrido: sube al tercer pilar", "y = %.2f" % jugador.global_position.y)
	await _saltar_a(Vector3(1.3, 2.05, -10.3), 1.6)
	await _ir_a(Vector3(1.5, 2.05, -10.35))
	await _atacar_hacia(Vector3(1.5, 2.05, -11.0), 3)
	await _esperar(0.8)
	await _foto("cima")
	_comprobar(jugador.global_position.y > 2.0, "recorrido: llega a la cima", "y = %.2f" % jugador.global_position.y)
	# Defensa un momento y bajada de un salto al suelo
	Input.action_press(&"defender")
	await _esperar(0.9)
	await _foto("defensa")
	Input.action_release(&"defender")
	await _esperar(0.5)
	await _ir_a(Vector3(2.0, 0, -7.0))  # bajar andando: prueba la caída sin salto
	await _esperar(1.0)
	_comprobar(jugador.is_on_floor() and absf(jugador.global_position.y) < 0.1, "recorrido: baja de la cima andando",
			"está en %s" % jugador.global_position)
	Controles.forzado = false
	_terminar()
