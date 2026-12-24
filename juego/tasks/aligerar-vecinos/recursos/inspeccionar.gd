extends SceneTree
## Medida de usar y tirar (refinado de aligerar-vecinos): qué lleva dentro cada vecino. Sin ventana.

func _initialize() -> void:
	var tipos := ["granjero", "lenador", "panadera", "herrero", "pescador", "pastora", "anciana", "nino", "nina", "mercader", "tabernera", "guardia"]
	print("tipo mallas superficies materiales(res) nombres_mat tris con_piel rigidas huesos clips pistas sombra_on colgadas_de_hueso")
	for t: String in tipos:
		var e: Node = (load("res://arte/aldeano/aldeano_%s_v1_animado.glb" % t) as PackedScene).instantiate()
		var mallas := e.find_children("*", "MeshInstance3D", true, false)
		var sup := 0
		var mats := {}
		var nombres := {}
		var tris := 0
		var piel := 0
		var sombra := 0
		var por_padre := {}
		for m: MeshInstance3D in mallas:
			if m.skin != null:
				piel += 1
			if m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				sombra += 1
			por_padre[m.get_parent().name] = int(por_padre.get(m.get_parent().name, 0)) + 1
			for i in m.mesh.get_surface_count():
				sup += 1
				var mat := m.mesh.surface_get_material(i)
				mats[mat] = true
				nombres[mat.resource_name] = mat.get_class()
				var a := m.mesh.surface_get_arrays(i)
				var idx: Variant = a[Mesh.ARRAY_INDEX]
				tris += (idx.size() if idx != null else a[Mesh.ARRAY_VERTEX].size()) / 3
		var esq := e.find_children("*", "Skeleton3D", true, false)
		var ap := e.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var pistas := 0
		if ap.has_animation(&"reposo"):
			pistas = ap.get_animation(&"reposo").get_track_count()
		var huesos := 0
		for s: Skeleton3D in esq:
			huesos += s.get_bone_count()
		print(t, " ", mallas.size(), " ", sup, " ", mats.size(), " ", nombres.size(), " ", tris, " ", piel, " ", mallas.size() - piel, " ", huesos, " ", ap.get_animation_list().size(), " ", pistas, " ", sombra, " ", por_padre.size())
		if t == "granjero":
			print("  padres: ", por_padre)
			print("  materiales: ", nombres)
			for m: MeshInstance3D in mallas:
				print("  · ", m.name, " <- ", m.get_parent().name, " esc ", m.scale.snappedf(0.01), " sup ", m.mesh.get_surface_count())
		e.free()
	quit()
