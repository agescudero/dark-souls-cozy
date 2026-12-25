extends SceneTree
## Cuenta, por personaje ya importado: mallas, superficies, materiales y partes. Solo lee.


func _init() -> void:
	var carpetas := ["aldeano", "arquero", "caballero", "capitan", "curandero", "esqueleto", "esqueleto_mago",
			"esqueleto_sin_escudo", "hechicero_oscuro", "mago_negro", "realeza", "rume", "sacerdote"]
	print("personaje | mallas | superficies | (con piel) | (solo sombra) | materiales | emisivos | sombreador | colores | texturas/metal/rugos")
	for c: String in carpetas:
		for f: String in DirAccess.get_files_at("res://arte/" + c):
			if not f.ends_with(".glb"):
				continue
			var escena := (load("res://arte/%s/%s" % [c, f]) as PackedScene).instantiate()
			var mallas := 0
			var sup := 0
			var piel := 0
			var sombra := 0
			var mats := {}
			var emis := {}
			var shad := {}
			var variantes := {}
			var nombres := {}
			for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				mallas += 1
				if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
					sombra += mi.mesh.get_surface_count()
					continue
				if mi.skin:
					piel += mi.mesh.get_surface_count()
				for i in mi.mesh.get_surface_count():
					sup += 1
					var m := mi.get_active_material(i)
					mats[m.resource_name] = true
					if m is StandardMaterial3D:
						var s := m as StandardMaterial3D
						if s.emission_enabled:
							emis[m.resource_name] = true
						variantes["m%.2f r%.2f n%.2f d%s s%d t%d c%d" % [s.metallic, s.roughness, s.normal_scale,
								s.detail_albedo.resource_path.get_file() if s.detail_albedo else "-", s.shading_mode, s.transparency, s.cull_mode]] = true
					else:
						shad[m.resource_name] = true
			print("%s | %d | %d | %d | %d | %d | %s | %s | %d" % [f.get_basename(), mallas, sup, piel, sombra, mats.size(),
					",".join(emis.keys()), ",".join(shad.keys()), variantes.size()])
			if f.begins_with("caballero_v3_animado") or f.begins_with("esqueleto_v1") or f.begins_with("aldeano_granjero") or f.begins_with("mago_negro_v1"):
				print("    materiales: ", ", ".join(mats.keys()))
				for v: String in variantes:
					print("    variante: ", v)
				_arbol(escena, escena, 0)
			escena.free()
	quit()


func _arbol(n: Node, raiz: Node, nivel: int) -> void:
	if nivel > 4:
		return
	for h: Node in n.get_children():
		if h is MeshInstance3D or h is AnimationPlayer:
			continue
		var directas := h.get_children().filter(func(x: Node) -> bool: return x is MeshInstance3D).size()
		print("    %s%s [%s] mallas directas %d" % ["  ".repeat(nivel), h.name, h.get_class(), directas])
		_arbol(h, raiz, nivel + 1)
