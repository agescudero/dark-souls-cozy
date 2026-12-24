extends SceneTree
## Qué nodos anima cada vecino (refinado de aligerar-vecinos) y cuántas superficies quedarían al juntar por parte.
func _initialize() -> void:
	var total_antes := 0
	var total_despues := 0
	var cuenta := {"granjero": 3, "lenador": 2, "panadera": 1}
	for t: String in ["granjero", "lenador", "panadera", "herrero", "pescador", "pastora", "anciana", "nino", "nina", "mercader", "tabernera", "guardia"]:
		var e: Node = (load("res://arte/aldeano/aldeano_%s_v1_animado.glb" % t) as PackedScene).instantiate()
		var ap := e.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var animados := {}
		var tipos := {}
		for c: StringName in ap.get_animation_list():
			var a := ap.get_animation(c)
			for i in a.get_track_count():
				var p := a.track_get_path(i)
				tipos[a.track_get_type(i)] = true
				if p.get_subname_count() == 0:
					animados[String(p)] = true
		var sueltas_animadas: Array = []
		var grupos := {}
		var n := 0
		for m: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
			n += 1
			var ruta := String(e.get_path_to(m))
			if animados.has(ruta):
				sueltas_animadas.append(ruta.get_file())
				grupos[ruta] = 1
			elif m.skin != null:
				grupos[ruta] = 1
			else:
				grupos[[m.get_parent(), m.mesh.surface_get_material(0)]] = 1
		var hijos_de_malla := 0
		for m: Node in e.find_children("*", "MeshInstance3D", true, false):
			hijos_de_malla += 1 if m.get_parent() is MeshInstance3D else 0
		var piel := e.find_children("*", "MeshInstance3D", true, false).filter(func(x: MeshInstance3D) -> bool: return x.skin != null)
		var mats_piel := {}
		for m: MeshInstance3D in piel:
			mats_piel[m.mesh.surface_get_material(0)] = true
		print(t, ": mallas ", n, " → juntas por parte ", grupos.size(), " | mallas animadas sueltas ", sueltas_animadas, " | hijas de malla ", hijos_de_malla, " | con piel ", piel.size(), " | tipos de pista ", tipos.keys())
		e.free()
	quit()
