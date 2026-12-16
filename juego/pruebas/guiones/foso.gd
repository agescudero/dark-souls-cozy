extends "res://pruebas/piloto/piloto.gd"
## Foso: lo salta con cada combinación de equipo (cada una corre a una velocidad distinta). Y caerse en la demo no quita
## vida (el daño por caída es solo del santuario del tutorial).


func _caer() -> void:
	jugador.global_position = Vector3(0, 0, 0.6)
	jugador.velocity = Vector3.ZERO
	jugador.reset_physics_interpolation()
	await _esperar(0.6)
	var vida := jugador.vida
	var apariciones: Array[bool] = []
	var anotar := func(revivido: bool) -> void: apariciones.append(revivido)
	jugador.reaparecio.connect(anotar)
	var t := 0.0
	while t < 8.0 and apariciones.is_empty():
		_mover(Vector3(0, 0, -1) if jugador.global_position.y > -0.5 else Vector3.ZERO)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	jugador.reaparecio.disconnect(anotar)
	_comprobar(apariciones == [false], "foso: andando se cae y hay rescate", str(apariciones))
	_comprobar(jugador.vida == vida, "foso: en la demo, caer no quita vida", "%d de %d" % [jugador.vida, vida])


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
	await _caer()
	Controles.forzado = false
	_terminar()
