extends SceneTree
# Censo por tramo y coste de CPU con y sin los tramos lejanos (sin ventana).

func _init() -> void:
	_correr.call_deferred()

func _correr() -> void:
	await create_timer(1.0).timeout
	if current_scene: current_scene.free()
	var esc: Node = (load("res://escenas/tutorial.tscn") as PackedScene).instantiate()
	root.add_child(esc)
	current_scene = esc
	await create_timer(3.0).timeout
	var nivel: Node = current_scene.get_node("Nivel")
	for t: Node in nivel.tramos:
		var n := {}
		var tris_mm := 0.0
		var mayor := 0.0
		var proc := 0
		var fis := 0
		for h: Node in t.find_children("*", "", true, false):
			var c := h.get_class()
			if h is CharacterBody3D and h.has_method(&"esta_vivo"): c = "Enemigo"
			elif h is CharacterBody3D: c = "OtroPersonaje"
			n[c] = n.get(c, 0) + 1
			if h.is_processing() and h.can_process(): proc += 1
			if h.is_physics_processing() and h.can_process(): fis += 1
			if h is MultiMeshInstance3D and h.multimesh and h.multimesh.mesh:
				var m: Mesh = h.multimesh.mesh
				var v := 0
				for s: int in m.get_surface_count():
					var a: Array = m.surface_get_arrays(s)
					var idx: Variant = a[Mesh.ARRAY_INDEX]
					v += (idx.size() if idx != null and idx.size() > 0 else a[Mesh.ARRAY_VERTEX].size()) / 3
				tris_mm += v * h.multimesh.instance_count
		var interes := {}
		for k: String in ["Enemigo","OtroPersonaje","AnimationTree","CPUParticles3D","GPUParticles3D","OmniLight3D","SpotLight3D","AudioStreamPlayer3D","MultiMeshInstance3D","MeshInstance3D","Area3D","StaticBody3D"]:
			interes[k] = n.get(k, 0)
		print("TRAMO %s mapa=%s proc=%d fisica=%d tris_multimesh=%d %s" % [t.name, t.mapa().size, proc, fis, int(tris_mm), interes])
	for variante: String in ["base", "lejanos_apagados", "base2"]:
		for i: int in range(1, nivel.tramos.size()):
			var t: Node3D = nivel.tramos[i]
			var off: bool = variante == "lejanos_apagados"
			t.visible = not off
			t.process_mode = Node.PROCESS_MODE_DISABLED if off else Node.PROCESS_MODE_INHERIT
		await create_timer(2.0).timeout
		var p := 0.0
		var f := 0.0
		var k := 0
		var fin := Time.get_ticks_msec() + 8000
		while Time.get_ticks_msec() < fin:
			await process_frame
			p += Performance.get_monitor(Performance.TIME_PROCESS)
			f += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
			k += 1
		print("COSTE %s proceso=%.3f ms fisica=%.3f ms objetos_fisica_activos=%d" % [variante, p / k * 1000.0, f / k * 1000.0, int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS))])
	quit()
