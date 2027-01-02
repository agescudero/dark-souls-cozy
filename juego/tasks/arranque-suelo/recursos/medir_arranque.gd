extends SceneTree

func _initialize() -> void:
	_medir.call_deferred()

func _t(f: Callable) -> float:
	var t0 := Time.get_ticks_usec()
	f.call()
	return (Time.get_ticks_usec() - t0) / 1000.0

func _medir() -> void:
	await process_frame
	var t0 := Time.get_ticks_usec()
	var esc: Node = load("res://escenas/tutorial.tscn").instantiate()
	print("cargar e instanciar: %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var nivel: Variant = esc if esc.has_method("separar_tramos") else null
	if nivel == null:
		for n: Node in esc.find_children("*", "Node3D", true, false):
			if n.has_method("separar_tramos"):
				nivel = n
				break
	var tramos: Array = nivel.separar_tramos()
	print("montar sin tramos: %.0f ms" % _t(func() -> void: root.add_child(esc)))
	paused = true
	var total := 0.0
	for i: int in tramos.size():
		var ms := _t(func() -> void: nivel.anadir_tramo(i))
		total += ms
		print("%s: %.0f ms" % [tramos[i].name, ms])
	print("tramos: %.0f ms; completar: %.0f ms" % [total, _t(func() -> void: nivel.completar())])
	var suma := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for tr: Variant in tramos:
		var c: Variant = load("res://scripts/escenario/constructor_terreno.gd").new(tr)
		c._vecindad = nivel.vecindad(tr)
		var hueco: Rect2 = tr.caja_hueco()
		c._junto_hueco = hueco.grow(1.0) if hueco.has_area() else Rect2()
		c._junto_paso = tr.caja_paso()
		var a := _t(c._medir)
		var b := _t(c._malla)
		var d := _t(c._limites)
		var relieve := 0.0
		if tr.has_method("campo"):
			var guion: Script = tr.campo().get_script()
			relieve = _t(func() -> void: guion.new())
		var bosque := _t(func() -> void: load("res://scripts/escenario/constructor_bosque.gd").new(tr).construir())
		var esparcido := _t(func() -> void: load("res://scripts/escenario/esparcido.gd").new(tr).free())
		print("  %s vertices=%d | medir %.0f, malla %.0f, limites %.0f | relieve %.0f, bosque %.0f, esparcido %.0f" % [tr.name, (c._nx + 1) * (c._nz + 1), a, b, d, relieve, bosque, esparcido])
		for k: int in 6:
			suma[k] += [a, b, d, relieve, bosque, esparcido][k]
	print("SUMA medir %.0f malla %.0f limites %.0f relieve %.0f bosque %.0f esparcido %.0f" % suma)
	var total_b := 0
	var t_carga := 0.0
	var n := 0
	var dir: String = OS.get_cmdline_user_args()[0]
	for tr: Variant in tramos:
		var malla: ArrayMesh = (tr.get_node("Terreno") as MeshInstance3D).mesh
		var col_orig: CollisionShape3D = tr.get_node("SueloColision").find_children("*", "CollisionShape3D", true, false)[0]
		var forma := ConcavePolygonShape3D.new()
		forma.set_faces((col_orig.shape as ConcavePolygonShape3D).get_faces())
		var ruta := "%s/suelo_%d.res" % [dir, n]
		var ruta_f := "%s/forma_%d.res" % [dir, n]
		ResourceSaver.save(malla.duplicate(), ruta, ResourceSaver.FLAG_COMPRESS)
		ResourceSaver.save(forma, ruta_f, ResourceSaver.FLAG_COMPRESS)
		total_b += FileAccess.get_file_as_bytes(ruta).size() + FileAccess.get_file_as_bytes(ruta_f).size()
		t_carga += _t(func() -> void:
			var m := ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE) as Mesh
			var f := ResourceLoader.load(ruta_f, "", ResourceLoader.CACHE_MODE_IGNORE) as Shape3D
			var cuerpo := StaticBody3D.new()
			var col := CollisionShape3D.new()
			col.shape = f
			cuerpo.add_child(col)
			root.add_child(cuerpo)
			var mi := MeshInstance3D.new()
			mi.mesh = m
			root.add_child(mi))
		n += 1
	print("HORNEADO: cargar suelo de los %d tramos %.0f ms, %.1f MB en disco" % [n, t_carga, total_b / 1048576.0])
	quit()
