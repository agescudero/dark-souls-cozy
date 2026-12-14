extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 1 (greybox): no se puede salir de lo transitable. Desde 8 puntos del borde del bosque y desde el
## puente hacia el agua, el piloto empuja hacia fuera corriendo, saltando y rodando; el caballero no debe pasar del
## borde (con su radio y un poco de margen) ni bajar al cauce.

const Ruta := preload("res://pruebas/datos/ruta_tutorial.gd")
const MARGEN := 0.4  ## m que puede «asomar» el centro del caballero más allá del borde (su radio es 0,25)


var nivel: NivelTutorial


func inicio() -> Vector3:
	return _en(Ruta.BORDES[0][0])


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	(get_parent().get_node(^"Nivel") as NivelTutorial).inicio.omitir()  # de pie y armado: aquí no se prueba el principio
	_sin_combate((get_parent().get_node(^"Nivel") as NivelTutorial).combate)
	# Ni la escena de las ruinas ni el final (lo prueba tutorial_ruinas): aquí solo se recorre el nivel.
	(get_parent().get_node(^"Nivel") as NivelTutorial).ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.5)
	var escapes: Array[String] = []
	var sin_llegar: Array[String] = []
	for par: Array in Ruta.BORDES:
		var desde: Vector2 = par[0]
		var hacia: Vector2 = par[1]
		_colocar(_en(desde))
		await _esperar(0.3)
		var dir := Vector3(hacia.x - desde.x, 0, hacia.y - desde.y).normalized()
		var peor := INF
		var y_min := INF
		var t := 0.0
		var accion := 0
		while t < 4.0:
			_mover(dir)
			# Cada 0,7 s, un salto o una voltereta contra el borde.
			if fmod(t, 0.7) < get_physics_process_delta_time():
				var a: StringName = &"saltar" if accion % 2 == 0 else &"rodar"
				Input.action_press(a)
				accion += 1
			elif fmod(t, 0.7) > 0.1:
				Input.action_release(&"saltar")
				Input.action_release(&"rodar")
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			var p := Vector2(jugador.global_position.x, jugador.global_position.z)
			peor = minf(peor, nivel.transitable(p))
			if jugador.is_on_floor():
				y_min = minf(y_min, jugador.global_position.y - nivel.altura_pisable(p))
		_mover(Vector3.ZERO)
		Input.action_release(&"saltar")
		Input.action_release(&"rodar")
		await _esperar(0.5)
		if peor < -MARGEN or y_min < -0.3:
			escapes.append("de %s hacia %s: %.2f m fuera, %.2f m bajo el suelo" % [desde, hacia, -peor, -y_min])
		if peor > 0.5 and par.size() < 3:
			sin_llegar.append("%s (se quedó a %.2f m del borde)" % [desde, peor])
		print("  borde %s → %s: asoma %.2f m" % [desde, hacia, -peor])
	_comprobar(escapes.is_empty(), "tutorial_limites: no se sale del bosque ni baja al arroyo (%d bordes)" % Ruta.BORDES.size(),
			"; ".join(escapes))
	_comprobar(sin_llegar.is_empty(), "tutorial_limites: el piloto llega de verdad a cada borde", ", ".join(sin_llegar))
	_terminar()


## Aquí no se prueba el combate (lo hace tutorial_combate1): el esqueleto del claro y las llamitas, fuera.
func _sin_combate(c: TutorialCombate) -> void:
	_apartar(c.esqueleto)
	c.process_mode = Node.PROCESS_MODE_DISABLED
