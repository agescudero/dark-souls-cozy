extends SceneTree
## Medida de usar y tirar (refinado de aligerar-vecinos): de dónde sale el coste de los vecinos. Con ventana:
##   godot --path juego -s <ruta absoluta>/medir.gd -- --demo --salida=<carpeta>
## No cambia ningún archivo del juego: las variantes se montan en memoria.

var _salida := ""
var _escena: Node
var _vecinos: Array = []
var _sol: DirectionalLight3D
var _jugador: Node3D
var _hecho := false
var _avisadas := {}


func _process(_d: float) -> bool:
	if not _hecho and current_scene and current_scene.name == &"Demo":
		_hecho = true
		_medidas()
	return false


func _esperar(s: float) -> void:
	await create_timer(s).timeout


func _medir(s: float) -> Dictionary:
	await process_frame
	await process_frame
	var vp := root.get_viewport_rid()
	var t := PackedFloat32Array()
	var suma := {"draws": 0.0, "cpu": 0.0, "gpu": 0.0, "proc": 0.0, "fis": 0.0}
	var antes := Time.get_ticks_usec()
	var fin := antes + int(s * 1e6)
	while antes < fin:
		await process_frame
		var ahora := Time.get_ticks_usec()
		t.append((ahora - antes) / 1000.0)
		antes = ahora
		suma["draws"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		suma["cpu"] += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		suma["gpu"] += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		suma["proc"] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		suma["fis"] += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var n := t.size()
	var total := 0.0
	for x: float in t:
		total += x
	t.sort()
	for k: String in suma:
		suma[k] /= n
	suma["ms"] = total / n
	suma["p99"] = t[mini(n - 1, int(n * 0.99))]
	return suma


func _foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [_salida, nombre])


func _fila(nombre: String) -> void:
	await _esperar(0.6)
	var m := await _medir(4.0)
	print("FILA %-34s ms %6.2f p99 %6.2f draws %5d render_cpu %6.2f gpu %6.2f proceso %6.2f fisica %6.2f" % [nombre, m["ms"], m["p99"], m["draws"], m["cpu"], m["gpu"], m["proc"], m["fis"]])


func _mallas(v: Node) -> Array:
	return v.get_node(^"Modelo").find_children("*", "MeshInstance3D", true, false)


## Junta las mallas de un vecino. modo «parte»: una por parte del cuerpo y material. «material»: una por material y
## vecino (maqueta en la pose actual: solo vale para contar y medir con los vecinos quietos). «sombra»: deja las mallas
## como están pero sin sombra, y añade por parte UNA malla que solo proyecta sombra. Las de tela con piel no se tocan.
func _juntar(v: Node, modo: String, ocultas: Array, nuevas: Array) -> void:
	var modelo := v.get_node(^"Modelo") as Node3D
	var grupos := {}
	for mi: MeshInstance3D in _mallas(v):
		if not mi.visible or mi.skin != null or nuevas.has(mi):
			continue
		var padre: Node3D = modelo if modo == "material" else mi.get_parent()
		var tf := padre.global_transform.affine_inverse() * mi.global_transform
		var mat: Material = null if modo == "sombra" else mi.get_active_material(0)
		var clave := [padre, mat]
		if not grupos.has(clave):
			grupos[clave] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "i": PackedInt32Array()}
		var g: Dictionary = grupos[clave]
		var a := mi.mesh.surface_get_arrays(0)
		var base: int = g["v"].size()
		var normal := tf.basis.inverse().transposed()
		for p: Vector3 in a[Mesh.ARRAY_VERTEX]:
			g["v"].append(tf * p)
		for p: Vector3 in a[Mesh.ARRAY_NORMAL]:
			g["n"].append((normal * p).normalized())
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var espejo := tf.basis.determinant() < 0.0
		for k in range(0, idx.size(), 3):
			g["i"].append(base + idx[k])
			g["i"].append(base + idx[k + (2 if espejo else 1)])
			g["i"].append(base + idx[k + (1 if espejo else 2)])
		if modo == "sombra":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			mi.visible = false
		ocultas.append(mi)
	for clave: Array in grupos:
		var g: Dictionary = grupos[clave]
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = g["v"]
		a[Mesh.ARRAY_NORMAL] = g["n"]
		a[Mesh.ARRAY_INDEX] = g["i"]
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		if modo == "sombra":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			malla.surface_set_material(0, clave[1])
		(clave[0] as Node).add_child(mi)
		nuevas.append(mi)


func _montar(modos: Array) -> Array:
	var cambios: Array = []
	for modo: String in modos:
		var ocultas: Array = []
		var nuevas: Array = []
		for v: Node in _vecinos:
			_juntar(v, modo, ocultas, nuevas)
		print("  %s: %d mallas nuevas en lugar de %d" % [modo, nuevas.size(), ocultas.size()])
		cambios.append([modo, ocultas, nuevas])
	return cambios


func _desmontar(cambios: Array) -> void:
	cambios.reverse()
	for c: Array in cambios:
		for m: Node in c[2]:
			m.free()
		for m: Variant in c[1]:
			if is_instance_valid(m):
				m.visible = true
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## Cuántos vecinos caen dentro de la pantalla en cada sitio y zoom (los demás podrían animarse a menos frecuencia).
func _en_pantalla() -> void:
	var camara: Camera3D = _jugador.get(&"camara")
	for sitio: Array in [["oeste", Vector3(-15, 0, -21)], ["centro", Vector3(0, 0, -21)], ["este", Vector3(13.5, 0, -22)]]:
		for zoom in 3:
			_jugador.global_position = sitio[1]
			_jugador.set(&"punto_seguro", sitio[1])
			_jugador.reset_physics_interpolation()
			camara.call(&"saltar_a_objetivo")
			camara.call(&"forzar_nivel", zoom)
			await _esperar(1.5)
			var marco := Rect2(Vector2.ZERO, root.get_visible_rect().size).grow(80.0)
			var dentro := 0
			for v: Node3D in _vecinos:
				dentro += 1 if marco.has_point(camara.unproject_position(v.global_position + Vector3.UP * 0.5)) else 0
			print("PANTALLA %s zoom %d: %d de %d vecinos" % [sitio[0], zoom, dentro, _vecinos.size()])


func _medidas() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--salida="):
			_salida = a.trim_prefix("--salida=")
	_escena = current_scene
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_position(DisplayServer.screen_get_position())
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	seed(1234)
	_vecinos = _escena.get_node(^"Aldeanos").get_children()
	_sol = _escena.get_node(^"Sol")
	_jugador = _escena.get_node(^"Jugador")
	_jugador.global_position = Vector3(0, 0, -21)
	_jugador.set(&"punto_seguro", _jugador.global_position)
	_jugador.reset_physics_interpolation()
	var camara: Object = _jugador.get(&"camara")
	camara.call(&"saltar_a_objetivo")
	camara.call(&"forzar_nivel", 1)
	await _esperar(5.0)
	var gente := _escena.get_node(^"Aldeanos")
	gente.process_mode = Node.PROCESS_MODE_DISABLED
	for vuelta in 2:  # dos vueltas: el ruido del PC se ve comparándolas
		await _fila("v%d quietos, como ahora" % vuelta)
		if vuelta == 0:
			await _foto("antes")
		for caso: Array in [["sombra", ["sombra"]], ["parte", ["parte"]], ["parte+sombra", ["parte", "sombra"]], ["material", ["material"]], ["material+sombra", ["material", "sombra"]]]:
			var cambios := _montar(caso[1])
			await _fila("v%d %s" % [vuelta, caso[0]])
			if vuelta == 0:
				await _foto(caso[0])
			_desmontar(cambios)
	gente.process_mode = Node.PROCESS_MODE_INHERIT
	# vivos: con las mallas juntas por parte y sombra simplificada, con y sin animación
	var cambios := _montar(["parte", "sombra"])
	await _fila("vivos parte+sombra")
	var activos: Array = []
	for v: Node in gente.get_children():
		activos.append_array(v.find_children("*", "AnimationMixer", true, false).filter(func(x: AnimationMixer) -> bool: return x.active))
	for x: AnimationMixer in activos:
		x.active = false
	await _fila("vivos parte+sombra sin animar")
	for x: AnimationMixer in activos:
		x.active = true
	_desmontar(cambios)
	await _fila("vivos como ahora")
	await _en_pantalla()
	quit()
