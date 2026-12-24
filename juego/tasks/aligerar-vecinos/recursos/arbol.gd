extends SceneTree
func _initialize() -> void:
	var e: Node = (load("res://arte/aldeano/aldeano_%s_v1_animado.glb" % "granjero") as PackedScene).instantiate()
	_ver(e, 0)
	var ap := e.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	print("AP en ", e.get_path_to(ap), " raiz ", ap.root_node, " clips ", ap.get_animation_list())
	var a := ap.get_animation(&"caminar")
	for i in a.get_track_count():
		var p := String(a.track_get_path(i))
		if i < 200 and (i % 4 == 0 or not p.contains("Skeleton3D:")):
			print("  pista ", a.track_get_type(i), " ", p, " claves ", a.track_get_key_count(i), " interp ", a.track_get_interpolation_type(i))
	for m: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
		if m.skin != null:
			print("piel ", m.name, " mat ", m.mesh.surface_get_material(0).resource_name, " binds ", m.skin.get_bind_count(), " formato ", m.mesh.surface_get_format(0))
		elif m.name in ["pecho", "cara", "bota_L"]:
			print("rigida ", m.name, " formato ", m.mesh.surface_get_format(0), " lods ", RenderingServer.mesh_get_surface(m.mesh.get_rid(), 0).get("lods", []).size())
	e.free()
	quit()

func _ver(n: Node, d: int) -> void:
	if n is MeshInstance3D:
		return
	var mallas := n.get_children().filter(func(c: Node) -> bool: return c is MeshInstance3D).size()
	var x := ""
	if n is Node3D:
		x = " pos %s rot %s esc %s" % [(n as Node3D).position.snappedf(0.01), (n as Node3D).rotation.snappedf(0.01), (n as Node3D).scale.snappedf(0.01)]
	print("  ".repeat(d), n.name, " (", n.get_class(), ") mallas ", mallas, x)
	if n is Skeleton3D:
		var s := n as Skeleton3D
		print("  ".repeat(d), "  huesos ", s.get_bone_count(), " primeros ", range(8).map(func(i: int) -> String: return s.get_bone_name(i)))
	for c: Node in n.get_children():
		_ver(c, d + 1)
