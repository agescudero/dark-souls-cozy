extends SceneTree
func _initialize() -> void:
	var vistos := {}
	for t: String in ["granjero", "lenador", "panadera", "herrero", "pescador", "pastora", "anciana", "nino", "nina", "mercader", "tabernera", "guardia"]:
		var e: Node = (load("res://arte/aldeano/aldeano_%s_v1_animado.glb" % t) as PackedScene).instantiate()
		for m: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
			var mat := m.mesh.surface_get_material(0)
			if mat is StandardMaterial3D:
				var s := mat as StandardMaterial3D
				var base := StandardMaterial3D.new()
				var dif: Array = []
				for p: Dictionary in s.get_property_list():
					var n: String = p["name"]
					if p["usage"] & PROPERTY_USAGE_STORAGE and not n.begins_with("resource_") and not n.ends_with("_texture") and not n in ["albedo_color", "roughness", "metallic", "uv2_scale", "normal_scale", "rim", "script"] and s.get(n) != base.get(n):
						dif.append("%s=%s" % [n, s.get(n)])
				var k := str(dif)
				if not vistos.has(k):
					vistos[k] = []
				if not vistos[k].has(s.resource_name):
					vistos[k].append(s.resource_name)
			elif not vistos.has("shader " + mat.resource_name):
				vistos["shader " + mat.resource_name] = []
		e.free()
	for k: String in vistos:
		print(k, " → ", vistos[k])
	quit()
