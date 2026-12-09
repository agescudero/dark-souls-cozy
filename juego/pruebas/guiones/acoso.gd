extends "res://pruebas/piloto/piloto.gd"
## Acoso: se queda quieto con el escudo alzado y deja que los dos esqueletos de la entrada le acosen.


func guion() -> void:
	Controles.forzado = true
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	Input.action_press(&"defender")
	await _pulsar(&"fijar")
	var esqueletos := [get_parent().get_node(^"Esqueleto"), get_parent().get_node(^"Esqueleto2")]
	var atacando := [false, false]
	var ataques := 0
	var golpes: Array[float] = []  ## ángulo (respecto al frente del caballero) de cada golpe que le hirió
	var t := 0.0
	while t < 6.0:
		for i in 2:
			var a: bool = esqueletos[i].estado == Enemigo.Estado.ATAQUE
			if a and not atacando[i]:
				print("acoso: esqueleto %d ataca en t=%.2f a %.2f m" % [i + 1, t,
						esqueletos[i].global_position.distance_to(jugador.global_position)])
				ataques += 1
			atacando[i] = a
		if is_equal_approx(fmod(t, 1.5), 0.0) or (t > 1.0 and t < 1.02):
			await _foto("acoso")
		var vida_antes := jugador.vida
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if jugador.vida < vida_antes:  # ¿de dónde vino? La guardia solo cubre de frente (angulo_bloqueo)
			for e: Enemigo in esqueletos:
				if e.estado == Enemigo.Estado.ATAQUE:
					var hacia := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
					var ang := rad_to_deg(acos(clampf(hacia.normalized().dot(jugador.frente_visual()), -1, 1)))
					golpes.append(ang)
	print("acoso: vida del caballero %d" % jugador.vida)
	_comprobar(ataques >= 2, "acoso: los dos esqueletos atacan", "%d ataques" % ataques)
	# Los esqueletos deciden con algo de azar: a veces el que no está fijado flanquea. Eso es correcto; lo que
	# no debe pasar es que un golpe de frente atraviese la guardia.
	var de_frente := golpes.filter(func(a: float) -> bool: return a < jugador.angulo_bloqueo - 5.0)
	_comprobar(de_frente.is_empty(), "acoso: con la guardia alzada, ningún golpe de frente hiere (solo de flanco)",
			"golpes a %s°" % [golpes])
	Input.action_release(&"defender")
	Controles.forzado = false
	_terminar()
