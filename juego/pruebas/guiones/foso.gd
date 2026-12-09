extends "res://pruebas/piloto/piloto.gd"
## Foso: lo salta con cada combinación de equipo (cada una corre a una velocidad distinta).


func guion() -> void:
	Controles.forzado = true
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		_apartar(e as Enemigo)
	for combo: Array in [[Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO], [Equipo.CORAZA, Equipo.ESPADA, Equipo.NADA],
			[Equipo.TUNICA, Equipo.BASTON, Equipo.NADA]]:
		jugador.equipar(Equipo.Ranura.VESTIMENTA, combo[0])
		jugador.equipar(Equipo.Ranura.ARMA, combo[1])
		jugador.equipar(Equipo.Ranura.DEFENSA, combo[2])
		jugador.global_position = Vector3(0, 0, 2.5)
		jugador.velocity = Vector3.ZERO
		jugador.reset_physics_interpolation()
		await _esperar(0.4)
		await _ir_a(Vector3(0.0, 0, 0.6))
		var y_min := [99.0]
		var vigila := func() -> void: y_min[0] = minf(y_min[0], jugador.global_position.y)
		get_tree().physics_frame.connect(vigila)
		await _saltar_a(Vector3(0.0, 0, -5.0), 3.5)
		get_tree().physics_frame.disconnect(vigila)
		print("foso: %s -> y mínima %.2f, final %s, vida %d" % [combo, y_min[0], jugador.global_position, jugador.vida])
		_comprobar(y_min[0] > -0.3 and jugador.global_position.z < -4.4, "foso: con %s + %s + %s salta el foso" % combo.map(func(p: StringName) -> String: return String(p) if p else "nada"),
				"y mínima %.2f, acaba en %s" % [y_min[0], jugador.global_position])
	Controles.forzado = false
	_terminar()
