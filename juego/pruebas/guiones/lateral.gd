extends "res://pruebas/piloto/piloto.gd"
## Lateral: fija a un esqueleto quieto y lo rodea de lado (con y sin guardia) y luego retrocede.
## Con  --frente  el caballero queda de cara a la cámara (para grabar).


func guion() -> void:
	Controles.forzado = true
	for n: NodePath in [^"Esqueleto2", ^"Esqueleto3", ^"Arquero"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	e.ataca = false
	e.vista = 0.0  # no persigue: se queda en su puesto
	var inicio := Vector3(-1.27, 0, -1.27) if "--frente" in OS.get_cmdline_user_args() else Vector3(1.27, 0, -1.27)
	await _ir_a(e.global_position + inicio)  # --frente: el caballero queda de cara a la cámara
	await _pulsar(&"fijar")
	await _esperar(0.4)
	# Rodearle: moverse en perpendicular al vector hacia él = paso lateral
	for guardia: bool in [false, true]:
		if guardia:
			Input.action_press(&"defender")
		var t := 0.0
		while t < 2.5:
			var r := jugador.global_position - e.global_position
			r.y = 0.0
			_mover(Vector3(-r.z, 0, r.x).normalized() * (-1.0 if guardia else 1.0))  # con guardia, de vuelta
			if absf(t - 1.5) < 0.01:
				_informe("rodeo" + (" con guardia" if guardia else ""))
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		Input.action_release(&"defender")
	# Retroceder alejándose de él
	var t2 := 0.0
	while t2 < 1.5:
		var r := jugador.global_position - e.global_position
		r.y = 0.0
		_mover(r.normalized())
		await get_tree().physics_frame
		t2 += get_physics_process_delta_time()
		if absf(t2 - 1.0) < 0.01:
			_informe("atrás")
	_mover(Vector3.ZERO)
	await _esperar(0.5)
	var vc := jugador.vel_correr
	for fase: String in ["rodeo", "rodeo con guardia", "atrás"]:
		var m: Array = _medidas.get(fase, [0.0, Vector2.ZERO, Vector2.ZERO])
		var esperada := vc * (jugador.factor_guardia if fase.ends_with("guardia") else 1.0)
		_comprobar(absf(m[0] - esperada) < 0.1, "lateral: %s a la velocidad del equipo" % fase, "%.2f m/s, se esperaba %.2f" % [m[0], esperada])
		_comprobar((m[1] as Vector2).dot(m[2]) > 0.95, "lateral: %s anima en la dirección en que se mueve" % fase,
				"mueve %s, anima %s" % [m[1], m[2]])
	Controles.forzado = false
	_terminar()


var _medidas := {}  ## fase → [velocidad, dirección local, mezcla del animador]

func _informe(fase: String) -> void:
	var a: Animador = jugador.anim
	_medidas[fase] = [Vector2(jugador.velocity.x, jugador.velocity.z).length(), jugador._direccion_local(), a._dir]
	print("%s: vel %.2f m/s, dir local %s, guardia %s, mezcla %s" % [fase,
			Vector2(jugador.velocity.x, jugador.velocity.z).length(), jugador._direccion_local(), jugador.guardia_alta,
			a._dir])
