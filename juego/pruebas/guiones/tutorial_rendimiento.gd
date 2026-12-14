extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 6: rendimiento (CA23, ≥ 60 fps a 1080p). Con ventana (sin --headless) mide 5 s en el campamento
## (hoguera, humo, brasas, haz de ②) , 5 s en las ruinas (brasero, antorcha, niebla del arroyo detrás) y 5 s en la costura con el tramo 2: fps medios y el
## fotograma más lento. En la batería (sin ventana, sin tarjeta gráfica) solo comprueba que el guion llega al final:
## el número de verdad sale con ventana:
##   Godot_..._console.exe --path juego --resolution 1920x1080 res://escenas/tutorial.tscn -- --piloto --guion=tutorial_rendimiento
## Con vsync, el máximo es el refresco del monitor: lo que importa es que no baje de 60.

const SEGUNDOS := 5.0
const SITIOS := [[&"campamento", Vector2(13.2, 39.2)], [&"ruinas", Vector2(84, 24.5)], [&"costura", Vector2(86.2, 3)],
		[&"plaza", Vector2(108, -32.5)], [&"escalinata", Vector2(163, -21.5)], [&"foso", Vector2(185, -33)]]


func inicio() -> Vector3:
	return _en(SITIOS[0][1])


func _en(p: Vector2) -> Vector3:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


func guion() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	EstadoJuego.cinematica_ruinas_vista = true  # medir el sitio, no la cinemática
	var con_ventana := DisplayServer.get_name() != "headless"
	for sitio: Array in SITIOS:
		_colocar(_en(sitio[1]))
		await _esperar(1.0)  # que se asienten la cámara y los sombreadores
		var fotogramas := 0
		var peor := 0.0
		var t0 := Time.get_ticks_usec()
		var anterior := t0
		while Time.get_ticks_usec() - t0 < int(SEGUNDOS * 1e6):
			await get_tree().process_frame
			var ahora := Time.get_ticks_usec()
			peor = maxf(peor, (ahora - anterior) / 1000.0)
			anterior = ahora
			fotogramas += 1
		var medios := fotogramas / ((anterior - t0) / 1e6)
		var tam := get_viewport().get_visible_rect().size
		var detalle := "%.0f fps medios, fotograma más lento %.1f ms, %dx%d" % [medios, peor, tam.x, tam.y]
		print("tutorial_rendimiento · %s: %s" % [sitio[0], detalle])
		if con_ventana:
			_comprobar(medios >= 60.0, "tutorial_rendimiento: ≥ 60 fps en %s (CA23)" % sitio[0], detalle)
		else:
			_comprobar(fotogramas > 0, "tutorial_rendimiento: %s se recorre (sin ventana no se mide)" % sitio[0], detalle)
	_terminar()
