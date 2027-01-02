extends SceneTree
## Cuánto cuesta cada paso del montaje de cada tramo (aplazado, como en el juego) y activarlo entero después.
## godot --headless --path juego --script <ruta de este guion>

func _initialize() -> void:
	_medir.call_deferred()

func _medir() -> void:
	await process_frame
	var esc: Node = load("res://escenas/tutorial.tscn").instantiate()
	var nivel: Node = null
	for n: Node in esc.find_children("*", "Node3D", true, false):
		if n.has_method("separar_tramos"):
			nivel = n
			break
	var tramos: Array = nivel.get("tramos")
	for t: Variant in tramos:
		t.aplazado = true
		t.visible = false
		t.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(esc)
	paused = true
	for t: Variant in tramos:
		var leidos: Array = []  # como en el juego, donde se leen antes en segundo plano
		for r: String in t.recursos():
			leidos.append(load(r))
		var h: String = nivel.ruta_horneado(t)
		if h != "":
			leidos.append(load(h))
		var total := 0.0
		var i := 0
		var lineas := PackedStringArray()
		while not t.montado:
			var que := ""
			if not t._pendientes.is_empty():
				var c: Callable = t._pendientes[0]
				que = "%s %s" % [c.get_method(), c.get_bound_arguments().slice(0, 1).map(func(a: Variant) -> String: return str(a).left(30))]
			var t0 := Time.get_ticks_usec()
			t.avanzar_montaje()
			var ms := (Time.get_ticks_usec() - t0) / 1000.0
			total += ms
			if ms > 10.0:
				lineas.append("   paso %d: %.0f ms %s -> %s" % [i, ms, que, t.get_child(t.get_child_count() - 1).name if t.get_child_count() > 0 else &""])
			i += 1
		print("%s: %d pasos, %.0f ms" % [t.name, i, total])
		print("\n".join(lineas))
	paused = false
	for t: Variant in tramos:
		await process_frame
		var t0 := Time.get_ticks_usec()
		t.visible = true
		t.process_mode = Node.PROCESS_MODE_INHERIT
		print("%s: activar %.1f ms" % [t.name, (Time.get_ticks_usec() - t0) / 1000.0])
	quit()
