extends SceneTree
## Fotos repetibles de la aldea para comparar antes y después (aligerar-vecinos), con las órdenes de dibujo de cada una.
##   godot --path juego --fixed-fps 60 -s <ruta>/fotos.gd -- --demo --salida=<carpeta>
## Los vecinos, quietos donde los pone la escena y cada uno en una pose fija de un clip distinto.

var _hecho := false


func _process(_d: float) -> bool:
	if not _hecho and current_scene and current_scene.name == &"Demo":
		_hecho = true
		var gente := current_scene.get_node(^"Aldeanos")
		gente.process_mode = Node.PROCESS_MODE_DISABLED  # antes de que den un paso
		_fotos(gente)
	return false


func _frames(n: int) -> void:
	for i: int in n:
		await process_frame


func _fotos(gente: Node) -> void:
	var salida := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--salida="):
			salida = a.trim_prefix("--salida=")
	DirAccess.make_dir_recursive_absolute(salida)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_position(DisplayServer.screen_get_position())
	await _frames(5)
	var clips := ["reposo", "hablar", "reverencia", "asustarse", "saludar", "sentado", "caer_bocabajo", "recibir_dano", "comer", "caminar"]
	var vecinos := gente.get_children()
	for i: int in vecinos.size():
		var v: Node = vecinos[i]
		for t: AnimationTree in v.find_children("*", "AnimationTree", true, false):
			t.active = false
		var ap := v.get_node(^"Modelo").find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var clip: String = clips[i % clips.size()]
		ap.play(clip)
		ap.seek(ap.get_animation(clip).length * 0.6, true)
		ap.pause()
	var jugador := current_scene.get_node(^"Jugador") as Node3D
	var camara: Object = jugador.get(&"camara")
	var sitios := [["oeste", Vector3(-15, 0, -21)], ["centro", Vector3(0, 0, -21)], ["este", Vector3(13.5, 0, -22)]]
	for sitio: Array in sitios:
		for zoom: Array in [["cerca", 0], ["normal", 1], ["lejos", 2]]:
			jugador.global_position = sitio[1]
			jugador.set(&"punto_seguro", sitio[1])
			jugador.reset_physics_interpolation()
			camara.call(&"saltar_a_objetivo")
			camara.call(&"forzar_nivel", zoom[1])
			await _frames(90)
			await _foto(salida, "%s_%s" % [sitio[0], zoom[0]])
	# primeros planos: la cámara a mano sobre seis vecinos, con el caballero apartado
	var cam := camara as Camera3D
	camara.set(&"manual", true)
	cam.process_mode = Node.PROCESS_MODE_DISABLED
	for i: int in [0, 3, 5, 6, 13, 19]:
		var v := vecinos[i] as Node3D
		cam.global_position = v.global_position + Vector3.UP * 0.55 + cam.global_basis.z * 14.0
		cam.reset_physics_interpolation()
		cam.size = 1.7
		await _frames(10)
		await _foto(salida, "primer_%02d_%s" % [i, v.name])
	quit()


func _foto(salida: String, nombre: String) -> void:
	await RenderingServer.frame_post_draw
	print("DRAWS %s %d" % [nombre, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	root.get_texture().get_image().save_png("%s/%s.png" % [salida, nombre])
