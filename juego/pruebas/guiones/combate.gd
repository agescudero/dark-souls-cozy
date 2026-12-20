extends "res://pruebas/piloto/piloto.gd"
## Combate: fija enemigo, cambia de fijado, hace parry, defensa perfecta y remata al aturdido.


func guion() -> void:
	Controles.forzado = true
	var e1 := get_parent().get_node(^"Esqueleto") as Esqueleto
	var e2 := get_parent().get_node(^"Esqueleto2") as Esqueleto
	_apartar(get_parent().get_node(^"Esqueleto3") as Enemigo)
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	e2.ataca = false
	await _esperar(0.6)
	# 1. Fijar al más cercano y cambiar de fijado (la acción; en el mando es el stick derecho)
	await _pulsar(&"fijar")
	await _esperar(0.5)
	await _foto("fijado_1")
	var f1 := jugador.fijado
	await _pulsar(&"fijar_der")
	await _esperar(0.4)
	await _foto("fijado_2")
	_comprobar(f1 != null and jugador.fijado != null and jugador.fijado != f1, "combate: fija y cambia de fijado (acción fijar_der)")
	# Con el stick derecho: un golpe a un lado cambia de fijado una sola vez, aunque se mantenga ladeado.
	# (El cambio es por pantalla: a la derecha está f2, así que el stick va primero a la izquierda.)
	var f2 := jugador.fijado
	_restaurar_eventos(&"fijar_der")
	_restaurar_eventos(&"fijar_izq")
	await _esperar(0.1)  # Godot rehace su caché de acciones al cambiar el mapa
	await _stick_derecho(-0.9)
	await _esperar(0.5)
	var con_stick := jugador.fijado
	await _stick_derecho(0.0)
	await _esperar(0.2)
	_comprobar(con_stick != f2 and con_stick != null and jugador.fijado == con_stick,
			"combate: el stick derecho a la izquierda cambia de fijado (una vez, aunque se mantenga)")
	# Los esqueletos se mueven y pueden cruzarse en pantalla: se mira en este momento quién queda a cada lado.
	var lado := 0.9
	var esperado := jugador.fijador.siguiente(1)
	if esperado == jugador.fijado:
		lado = -0.9
		esperado = jugador.fijador.siguiente(-1)
	await _stick_derecho(lado)
	await _esperar(0.2)
	await _stick_derecho(0.0)
	await _esperar(0.1)
	_comprobar(esperado != f1 and jugador.fijado == esperado, "combate: y al otro lado vuelve al otro enemigo",
			"%s" % jugador.fijado)
	jugador.fijado = e1  # el parry se prueba contra e1, pase lo que pase con los cambios de foco de antes
	await _esperar(0.3)
	# 2. Parry: guardia alzada y atacar cuando el tajo del esqueleto está en plena preparación
	Input.action_press(&"defender")
	await _esperar_ataque(e1, 4.0)
	var pos_antes := e1.global_position
	await _pulsar(&"atacar")
	await _esperar(0.12)
	await _foto("parry")
	await _esperar(0.4)
	print("parry: vida esqueleto %d, retroceso %.2f m" % [e1.vida, e1.global_position.distance_to(pos_antes)])
	_comprobar(e1.vida == 1 and e1.global_position.distance_to(pos_antes) > 0.4, "combate: el parry quita 2 y lo empuja",
			"vida %d, retroceso %.2f m" % [e1.vida, e1.global_position.distance_to(pos_antes)])
	await _foto("parry_tras")
	Input.action_release(&"defender")
	# 3. Defensa perfecta contra el otro esqueleto: alzar el escudo justo antes del impacto
	e1.ataca = false
	e2.ataca = true
	jugador.fijado = e2  # la cruceta ya se probó en el paso 1; aquí importa encararle a él
	e2._t_paciencia = 0.0  # su paciencia es aleatoria (puede pasar de 7 s): aquí se prueba la defensa, no la IA
	await _esperar_ataque(e2, 7.0)
	var pos2 := e2.global_position
	Input.action_press(&"defender")
	await _esperar(0.25)
	await _foto("defensa_perfecta")
	print("defensa perfecta: retroceso %.2f m" % e2.global_position.distance_to(pos2))
	_comprobar(e2.global_position.distance_to(pos2) > 0.3, "combate: la defensa perfecta lo hace retroceder")
	Input.action_release(&"defender")
	await _esperar(0.3)
	await _foto("aturdido")
	print("defensa perfecta: estado %s, vida %d" % [Enemigo.Estado.keys()[e2.estado], e2.vida])
	_comprobar(e2.estado == Enemigo.Estado.ATURDIDO and e2.vida == 3, "combate: la defensa perfecta aturde sin dañar")
	# 4. Rematar al aturdido con el combo (la defensa perfecta lo empujó: acercarse primero)
	await _ir_a(e2.global_position + (jugador.global_position - e2.global_position).normalized() * 0.9, 0.1, 0.5)
	await _atacar_hacia(e2.global_position, 3)
	await _esperar(0.4)
	await _foto("remate")
	_comprobar(e2.vida < 3, "combate: remata al aturdido con el combo", "vida %d" % e2.vida)
	await _esperar(2.0)
	Controles.forzado = false
	_terminar()


## Mueve el eje X del stick derecho del mando (evento real de mando, como si lo moviera el jugador).
func _stick_derecho(x: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_RIGHT_X
	e.axis_value = x
	Input.parse_input_event(e)
	await get_tree().physics_frame
