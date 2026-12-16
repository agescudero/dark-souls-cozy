extends "res://pruebas/piloto/piloto.gd"
## Tutorial: rendimiento (≥ 60 fps a 1080p, del campamento a ⑳). Con ventana (sin --headless) mide 5 s en cada sitio del
## tramo 1 y del santuario, y al final el combate del foso con los magos conjurando: fps medios y el fotograma más lento.
## En la batería (sin ventana, sin tarjeta gráfica) solo comprueba que el guion llega al final: el número de verdad sale
## con ventana:
##   Godot_..._console.exe --path juego --resolution 1920x1080 res://escenas/tutorial.tscn -- --piloto --guion=tutorial_rendimiento
## Con vsync, el máximo es el refresco del monitor: lo que importa es que no baje de 60.

const SEGUNDOS := 5.0
## En coordenadas del mundo.
const SITIOS := [[&"campamento", Vector2(13.2, 39.2)], [&"ruinas", Vector2(84, 24.5)], [&"costura", Vector2(86.2, 3)],
		[&"plaza", Vector2(108, -32.5)], [&"escalinata", Vector2(163, -21.5)], [&"foso", Vector2(185, -33)]]
## En coordenadas locales del santuario.
const SITIOS_SANTUARIO := [[&"atrio", Vector2(12.8, 48)], [&"hornacina", Vector2(50.5, 56.5)], [&"D2", Vector2(10.5, 21.5)],
		[&"patio_arquero", Vector2(57, 17)], [&"pasaje", Vector2(71.5, 43.5)], [&"galeria", Vector2(79, 28)],
		[&"terraza", Vector2(88, 13)], [&"antesala", Vector2(100, 20)]]
const COMBATE_MAGOS := Vector2(111.5, 25)


func inicio() -> Vector3:
	return _en(SITIOS[0][1])


func _en(p: Vector2) -> Vector3:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


func _local(p: Vector2) -> Vector3:
	return _en(p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z))


func guion() -> void:
	print("tutorial_rendimiento · arranque: %d ms desde que abre el motor" % Time.get_ticks_msec())
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	EstadoJuego.cinematica_ruinas_vista = true  # medir el sitio, no la cinemática
	nivel.santuario.foso.set_physics_process(false)
	jugador.invulnerable_guion = true
	for sitio: Array in SITIOS:
		await _medir(sitio[0], _en(sitio[1]))
	for sitio: Array in SITIOS_SANTUARIO:
		await _medir(sitio[0], _local(sitio[1]))
	var foso := nivel.santuario.foso
	_colocar(_local(COMBATE_MAGOS))
	EstadoJuego.cinematica_foso_vista = true
	foso._ya_vista()
	var cargas := [0]
	var contar := func() -> void:
		for m in foso.magos:
			if is_instance_valid(m) and m.conjurando():
				cargas[0] += 1
	get_tree().process_frame.connect(contar)
	await _esperar(2.0)
	await _medir(&"combate_magos", _local(COMBATE_MAGOS), 10.0)
	get_tree().process_frame.disconnect(contar)
	_comprobar(cargas[0] > 0, "tutorial_rendimiento: durante la medida del foso, los magos conjuran", str(cargas[0]))
	_terminar()


func _medir(nombre: StringName, sitio: Vector3, segundos := SEGUNDOS) -> void:
	_colocar(sitio)
	await _esperar(1.0)  # que se asienten la cámara y los sombreadores
	var fotogramas := 0
	var peor := 0.0
	var t0 := Time.get_ticks_usec()
	var anterior := t0
	while Time.get_ticks_usec() - t0 < int(segundos * 1e6):
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - anterior) / 1000.0)
		anterior = ahora
		fotogramas += 1
	var medios := fotogramas / ((anterior - t0) / 1e6)
	var tam := get_viewport().get_visible_rect().size
	var detalle := "%.0f fps medios, fotograma más lento %.1f ms, %dx%d" % [medios, peor, tam.x, tam.y]
	print("tutorial_rendimiento · %s: %s" % [nombre, detalle])
	if DisplayServer.get_name() != "headless":
		_comprobar(medios >= 60.0, "tutorial_rendimiento: ≥ 60 fps en %s" % nombre, detalle)
	else:
		_comprobar(fotogramas > 0, "tutorial_rendimiento: %s se recorre (sin ventana no se mide)" % nombre, detalle)
