extends "res://pruebas/piloto/piloto.gd"
## Estrategia: ataca de frente a un esqueleto en guardia (rebota), rueda a su espalda y le golpea; prueba la pausa.


func guion() -> void:
	Controles.forzado = true
	for n: NodePath in [^"Esqueleto2", ^"Esqueleto3", ^"Arquero"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	# 1. Esperar a que se ponga en acecho (escudo alzado, rodeando)
	var t := 0.0
	while e.estado != Enemigo.Estado.ACECHO and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.6)
	await _foto("acecho")
	print("estrategia: acecho a %.2f m, guardia %.1f" % [e.global_position.distance_to(jugador.global_position), e.anim.guardia_obj])
	# 2. Golpe de frente: debe rebotar en su escudo y él contraatacar
	var vida_e := e.vida
	await _ir_a(e.global_position + (jugador.global_position - e.global_position).normalized() * 1.0, 0.1, 1.0)
	await _atacar_hacia(e.global_position, 1)
	print("estrategia: golpe de frente -> vida %d (antes %d), lo paró: %s" % [e.vida, vida_e, e._contraataque > 0.0])
	_comprobar(e.vida == vida_e and e._contraataque > 0.0, "estrategia: el golpe de frente rebota en su escudo")
	await _foto("rebote")
	t = 0.0
	var contraataco := false
	while t < 1.5:
		if e.estado == Enemigo.Estado.ATAQUE:
			contraataco = true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	print("estrategia: contraataque %s, vida caballero %d" % [contraataco, jugador.vida])
	_comprobar(contraataco, "estrategia: tras parar, contraataca")
	# 3. Cuando se compromete a atacar: rodar rodeándolo y castigarle al salir de la voltereta
	while e.estado == Enemigo.Estado.ATAQUE:  # que empiece un ataque nuevo
		await get_tree().physics_frame
	await _esperar_ataque(e, 5.5, 6.0)  # justo antes del impacto: esquivar rodando y quedar a su lado
	_estado_esq(e, "inicio rodar (fotograma %.1f)" % e.fotograma_ataque())
	var vida_j := jugador.vida
	var r := (e.global_position - jugador.global_position).normalized()
	_mover((Vector3(-r.z, 0, r.x) + r * 0.8).normalized())  # en diagonal, hacia su espalda
	await _pulsar(&"rodar")
	await _esperar(0.55)
	_mover(Vector3.ZERO)
	var ang := rad_to_deg(acos(clampf((jugador.global_position - e.global_position).normalized().dot(e.frente_visual()), -1, 1)))
	print("estrategia: ¿esquivó rodando? %s" % (jugador.vida == vida_j))
	_comprobar(jugador.vida == vida_j, "estrategia: la voltereta esquiva su tajo")
	print("estrategia: tras rodar, el caballero está a %.0f° de su frente" % ang)
	await _ir_a(e.global_position + (jugador.global_position - e.global_position).normalized() * 0.95, 0.1, 0.35)
	vida_e = e.vida
	_estado_esq(e, "antes del castigo 1")
	await _atacar_hacia(e.global_position, 2)
	print("estrategia: castigo tras su ataque -> vida %d (antes %d)" % [e.vida, vida_e])
	_comprobar(e.vida < vida_e, "estrategia: castigo por la espalda tras su ataque")
	await _foto("espalda")
	# 3b. Parar su tajo con el escudo y castigarle de frente en su recuperación
	await _esperar(1.0)
	Input.action_press(&"defender")
	await _esperar_ataque(e, 12.0, 8.0)
	Input.action_release(&"defender")
	vida_e = e.vida
	await _ir_a(e.global_position + (jugador.global_position - e.global_position).normalized() * 0.9, 0.1, 0.3)
	_estado_esq(e, "antes del castigo 2")
	await _atacar_hacia(e.global_position, 1)
	print("estrategia: castigo de frente tras parar -> vida %d (antes %d)" % [e.vida, vida_e])
	_comprobar(e.vida < vida_e, "estrategia: castigo de frente en su recuperación")
	await _foto("espalda")
	# 4. Pausa
	var interfaz := get_tree().get_first_node_in_group(&"interfaz")
	interfaz.pausar(true)
	await _esperar(0.5)
	await _foto("pausa")
	print("estrategia: pausado %s" % get_tree().paused)
	_comprobar(get_tree().paused, "estrategia: la pausa congela el juego")
	interfaz.pausar(false)
	await _esperar(0.5)
	Controles.forzado = false
	_terminar()
