extends SceneTree
## Vuelca cómo queda cada tramo montado (una línea por nodo) para compararlo antes y después de trocear la construcción.
## godot --headless --path juego --script <ruta de este guion> -- <archivo de salida>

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
	paused = true
	root.add_child(esc)
	var auto := RegEx.create_from_string("@[^/]*")
	var lineas := PackedStringArray()
	for t: Variant in nivel.get("tramos"):
		var suyas := PackedStringArray()
		for n: Node in (t as Node).find_children("*", "", true, false):
			var l := "%s %s %s" % [t.name, auto.sub(str(t.get_path_to(n)), "*", true), n.get_class()]
			if n is Node3D:
				var p: Vector3 = (n as Node3D).global_position
				l += " %.2f,%.2f,%.2f v%d" % [p.x, p.y, p.z, int((n as Node3D).visible)]
			if n is MultiMeshInstance3D:
				l += " x%d" % (n as MultiMeshInstance3D).multimesh.instance_count
			if n is CollisionShape3D:
				l += " d%d" % int((n as CollisionShape3D).disabled)
			if n is CollisionObject3D:
				l += " c%d" % (n as CollisionObject3D).collision_layer
			suyas.append(l)
		suyas.sort()
		print("%s: %d nodos" % [t.name, suyas.size()])
		lineas.append_array(suyas)
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("\n".join(lineas))
	f.close()
	quit()
