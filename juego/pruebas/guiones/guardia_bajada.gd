extends "res://pruebas/piloto/piloto.gd"
## Guardia que baja despacio (tarea parry-esqueleto): machacar defender ya no da defensas perfectas.
##   - CA1: machacando defender (8 veces/s, 3 s) con tajos de frente cada 0,5 s, ninguno es PARRY ni HERIDO;
##   - CA2: con el escudo abajo del todo, una pulsación y el tajo 0,1 s después: defensa perfecta (PARRY);
##   - CA3: al soltar, la guardia sigue alzada a los 0,2 s y baja antes de 0,3 s; un tajo a los 0,15 s se bloquea;
##   - CA4: soltar y volver a pulsar a los 0,1 s no abre la defensa perfecta (BLOQUEADO);
##   - CA5: durante la bajada, atacar ataca (no abre parry), rodar rueda y correr corre al instante;
##   - CA6: la capa de guardia del caballero baja en 0,25 s; la del esqueleto, en 0,1 s.

var _atacante: Esqueleto


func guion() -> void:
	Controles.forzado = true
	for e: Node in get_tree().get_nodes_in_group(&"enemigos").duplicate():
		_apartar(e as Enemigo)
	_atacante = get_parent().get_node(^"Esqueleto") as Esqueleto
	await _esperar(0.5)
	await _sacar_armas()
	print("guardia_bajada: bajada_guardia %.2f s" % jugador.bajada_guardia)

	# CA2. Escudo abajo del todo: una pulsación y el tajo 0,1 s después -> defensa perfecta.
	await _alzar()
	await _esperar(0.1)
	var res := _tajo()
	_comprobar(res == Golpe.PARRY, "guardia_bajada: alzar desde abajo y tajo a los 0,1 s es defensa perfecta", str(res))
	Input.action_release(&"defender")
	await _reposo()

	# CA3. Al soltar, el escudo sigue alzado un rato (y cubre); a los 0,3 s ya ha bajado.
	await _alzar()
	await _esperar(0.5)
	Input.action_release(&"defender")
	await _esperar(0.15)
	var alta_015 := jugador.guardia_alta
	res = _tajo()
	_comprobar(alta_015 and res == Golpe.BLOQUEADO, "guardia_bajada: a los 0,15 s de soltar el escudo aún cubre",
			"alta %s, tajo %s" % [alta_015, res])
	await _reposo()
	await _alzar()
	await _esperar(0.5)
	Input.action_release(&"defender")
	await _esperar(0.2)
	var alta_02 := jugador.guardia_alta
	var g_012 := 0.0
	await _esperar(0.1)
	var alta_03 := jugador.guardia_alta
	_comprobar(alta_02 and not alta_03, "guardia_bajada: la guardia sigue a los 0,2 s de soltar y no a los 0,3 s",
			"0,2 s %s, 0,3 s %s" % [alta_02, alta_03])
	await _reposo()

	# CA6. La capa de guardia del caballero baja en 0,25 s (a 0,12 s, a medias); la del esqueleto, en 0,1 s.
	await _alzar()
	await _esperar(0.4)
	Input.action_release(&"defender")
	await _esperar(0.12)
	g_012 = jugador.anim._guardia
	await _esperar(0.14)
	var g_026 := jugador.anim._guardia
	_comprobar(g_012 > 0.2 and g_012 < 0.8 and g_026 <= 0.001,
			"guardia_bajada: el escudo del caballero se ve bajar en 0,25 s",
			"a 0,12 s %.2f, a 0,26 s %.2f" % [g_012, g_026])
	_comprobar(is_equal_approx(_atacante.anim.t_bajar_guardia, 0.1),
			"guardia_bajada: el escudo del esqueleto sigue bajando en 0,1 s", str(_atacante.anim.t_bajar_guardia))
	await _reposo()

	# CA4. Soltar y volver a pulsar a los 0,1 s (aún bajando): no hay defensa perfecta.
	await _alzar()
	await _esperar(0.5)
	Input.action_release(&"defender")
	await _esperar(0.1)
	await _alzar()
	await _esperar(0.05)
	res = _tajo()
	_comprobar(res == Golpe.BLOQUEADO, "guardia_bajada: re-alzar durante la bajada no da defensa perfecta", str(res))
	Input.action_release(&"defender")
	await _reposo()

	# CA1. Machacar defender 8 veces/s durante 3 s, con un tajo de frente cada 0,5 s.
	var resultados: Array[StringName] = []
	var total := 0.0
	var siguiente_tajo := 0.25
	var dt := get_physics_process_delta_time()
	while total < 3.0:
		if fmod(total, 0.125) < 0.0625:
			Input.action_press(&"defender")
		else:
			Input.action_release(&"defender")
		if total >= siguiente_tajo:
			siguiente_tajo += 0.5
			resultados.append(_tajo())
		await get_tree().physics_frame
		total += dt
	Input.action_release(&"defender")
	print("guardia_bajada: machacando defender, tajos -> %s" % [resultados])
	_comprobar(resultados.size() >= 5 and not (Golpe.PARRY in resultados) and not (Golpe.HERIDO in resultados),
			"guardia_bajada: machacando defender, ningún tajo es defensa perfecta ni hiere", str(resultados))
	await _reposo()

	# CA5. Durante la bajada: atacar ataca, rodar rueda, correr corre.
	await _alzar()
	await _esperar(0.4)
	Input.action_release(&"defender")
	await _esperar(0.05)
	Input.action_press(&"atacar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"atacar")
	var ataca := jugador.estado == Jugador.Estado.ATAQUE
	_comprobar(ataca and jugador._t_parry <= 0.0 and not jugador.guardia_alta,
			"guardia_bajada: atacar durante la bajada ataca (sin abrir parry)",
			"estado %s, parry %.2f" % [Jugador.Estado.keys()[jugador.estado], jugador._t_parry])
	await _reposo()
	await _alzar()
	await _esperar(0.4)
	Input.action_release(&"defender")
	await _esperar(0.05)
	_mover(Vector3(1, 0, 0))
	await _pulsar(&"rodar")
	await get_tree().physics_frame
	_mover(Vector3.ZERO)
	_comprobar(jugador.estado == Jugador.Estado.RODAR, "guardia_bajada: rodar durante la bajada rueda al instante",
			Jugador.Estado.keys()[jugador.estado])
	await _reposo()
	# Correr: con la guardia alzada no se corre; manteniendo esquivar y avanzando, soltar defender corre enseguida
	# (la pulsación de esquivar solo cuenta como mantenida a los 0,25 s: correr «durante» la bajada es este caso).
	await _alzar()
	_mover(Vector3(-1, 0, 0))
	Input.action_press(&"rodar")
	await _esperar(0.4)
	var corria := jugador.carrera.corriendo
	Input.action_release(&"defender")
	var t_corre := 0.0
	while t_corre < 0.5 and not jugador.carrera.corriendo:
		await get_tree().physics_frame
		t_corre += dt
	var anim_corre := jugador.anim.t_bajar_guardia
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	_comprobar(not corria and jugador.carrera.corriendo and t_corre < 0.1,
			"guardia_bajada: al soltar defender queriendo correr, la bajada se corta y corre al instante",
			"antes corría %s; corre %s a los %.2f s" % [corria, jugador.carrera.corriendo, t_corre])
	_comprobar(is_equal_approx(anim_corre, 0.1), "guardia_bajada: al cortar la bajada corriendo, el escudo baja rápido",
			str(anim_corre))
	await _reposo()
	# Con --capturas: el escudo alzado y su bajada al soltar, cada ≈ 0,08 s (arte/previews/guardia_bajada/).
	if _capturas != "":
		await _alzar()
		await _esperar(0.5)
		await _foto("bajada_alzada")
		Input.action_release(&"defender")
		for i in 4:
			await _esperar(0.08)
			await _foto("bajada_%d" % (i + 1))
	_terminar()


## Un tajo cuerpo a cuerpo de frente, del esqueleto apartado.
func _tajo() -> StringName:
	var tajo := Golpe.new(jugador.global_position + jugador.frente_visual())
	tajo.cuerpo_a_cuerpo = true
	tajo.atacante = _atacante
	return jugador.recibir_golpe(tajo)


## Todo suelto y un segundo de espera: escudo abajo del todo y el caballero libre.
func _reposo() -> void:
	Input.action_release(&"defender")
	Input.action_release(&"atacar")
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	await _esperar(1.0)


## Pulsa defender al principio de un fotograma de física (tras un temporizador, el «recién pulsado» puede no verse).
func _alzar() -> void:
	await get_tree().physics_frame
	Input.action_press(&"defender")
