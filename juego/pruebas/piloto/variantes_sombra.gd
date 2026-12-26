extends RefCounted
## Ajustes de sombra que se prueban de uno en uno (tarea sombras-y-luces), aplicados en marcha sobre la escena sin tocar
## el juego. Los usan el medidor y sus fotos. Se vuelven a aplicar cada pocos fotogramas: todos son repetibles.

const NOMBRES: Array[String] = ["b1_orto", "b1_2", "b1_4", "b2_38", "b2_10", "c_focos", "c_techo", "d_luna",
		"e1_2048", "e2_suave", "e2_duro", "a1_detalle", "a_personajes",
		"x_bosque",
		"antes", "e1_medio"]
const MENUDO := 0.5  ## m: una pieza suelta que no llegue a esto en ningún eje es un detalle
const DETALLE: Array[String] = ["Orla", "Orilla"]  ## prefijos del detalle de los tramos (matas, piedras y barro)


static func aplicar(nombre: String, escena: Node, vista: Viewport) -> void:
	match nombre:
		"sin_sombras":
			for l: Light3D in _luces(escena):
				l.shadow_enabled = false
		"b1_orto":
			for l in _direccionales(escena):
				l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		"b1_2":  # el suelo visible queda entre 24 y 37 m de la cámara: el primer tramo lo cubre entero
			for l in _direccionales(escena):
				l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
				l.directional_shadow_split_1 = 0.5
		"b1_4":  # los cortes, donde está el suelo
			for l in _direccionales(escena):
				l.directional_shadow_split_1 = 0.25
				l.directional_shadow_split_2 = 0.31
				l.directional_shadow_split_3 = 0.4
		"b2_38":
			for l in _direccionales(escena):
				l.directional_shadow_max_distance = 38.0
		"b2_10":  # de control: si nada cambia, el motor no mira el alcance con cámara ortográfica
			for l in _direccionales(escena):
				l.directional_shadow_max_distance = 10.0
		"c_focos":
			var camara := vista.get_camera_3d()
			for l: Light3D in _luces(escena):
				if (l is OmniLight3D or l is SpotLight3D) and l.shadow_enabled and not _llega(l, camara):
					l.shadow_enabled = false
		"c_techo":  # lo máximo que podría dar C: ninguna sombra de foco
			for l: Light3D in _luces(escena):
				if not l is DirectionalLight3D:
					l.shadow_enabled = false
		"d_luna":
			for l: Node in escena.get_tree().get_nodes_in_group(&"luna_jugador"):
				(l as Light3D).shadow_enabled = false
		"e1_2048":
			RenderingServer.directional_shadow_atlas_set_size(2048, true)
			vista.positional_shadow_atlas_size = 2048
		"e2_suave", "e2_duro":
			var calidad := RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW if nombre == "e2_suave" \
					else RenderingServer.SHADOW_QUALITY_HARD
			RenderingServer.directional_soft_shadow_filter_set_quality(calidad)
			RenderingServer.positional_soft_shadow_filter_set_quality(calidad)
		"antes":  # como estaba el juego antes de E1 y E2: el conjunto se compara contra esto
			RenderingServer.directional_shadow_atlas_set_size(4096, true)
			vista.positional_shadow_atlas_size = 4096
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
		"e1_medio":  # mapa a 2048 con el filtro un escalón mejor que el de partida, para quitar el grano
			RenderingServer.directional_shadow_atlas_set_size(2048, true)
			vista.positional_shadow_atlas_size = 2048
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		"a1_detalle":
			for g: GeometryInstance3D in escena.find_children("*", "GeometryInstance3D", true, false):
				if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and _es_detalle(g):
					g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"x_bosque":  # solo de referencia: no está en el catálogo
			for g: GeometryInstance3D in escena.find_children("Arboles*", "GeometryInstance3D", true, false):
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"a_personajes":  # lo máximo que podría dar A2: los personajes sin ninguna sombra
			for n: Node in escena.find_children("*", "CollisionObject3D", true, false):
				if n is Personaje or n is Figurante:
					for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
						if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
							g.visible = false
						else:
							g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Aplica la variante y devuelve solo lo que ha cambiado ([objeto, propiedad, valor de antes]), para deshacerlo.
static func aplicar_reversible(nombre: String, escena: Node, vista: Viewport) -> Array:
	var antes: Array = []
	for l: Light3D in _luces(escena):
		antes.append([l, "shadow_enabled", l.shadow_enabled])
		if l is DirectionalLight3D:
			for p: String in ["directional_shadow_mode", "directional_shadow_split_1", "directional_shadow_split_2",
					"directional_shadow_split_3", "directional_shadow_max_distance"]:
				antes.append([l, p, l.get(p)])
	for g: GeometryInstance3D in escena.find_children("*", "GeometryInstance3D", true, false):
		antes.append([g, "cast_shadow", g.cast_shadow])
		antes.append([g, "visible", g.visible])
	aplicar(nombre, escena, vista)
	return antes.filter(func(c: Array) -> bool: return (c[0] as Object).get(c[1]) != c[2])


static func restaurar(vista: Viewport, cambios: Array) -> void:
	for c: Array in cambios:
		if is_instance_valid(c[0]):
			(c[0] as Object).set(c[1], c[2])
	var calidad: int = ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality")
	RenderingServer.directional_soft_shadow_filter_set_quality(calidad)
	calidad = ProjectSettings.get_setting("rendering/lights_and_shadows/positional_shadow/soft_shadow_filter_quality")
	RenderingServer.positional_soft_shadow_filter_set_quality(calidad)
	RenderingServer.directional_shadow_atlas_set_size(
			ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size"), true)
	vista.positional_shadow_atlas_size = ProjectSettings.get_setting("rendering/lights_and_shadows/positional_shadow/atlas_size")


## A1: hiedra, hierba, grava, raíces, losas…, las orlas de los tramos y cualquier pieza suelta menuda del escenario.
static func _es_detalle(g: GeometryInstance3D) -> bool:
	var n: Node = g
	while n:
		if n is CollisionObject3D and (n is Personaje or n is Figurante):
			return false
		if n is Vegetacion:
			return true
		n = n.get_parent()
	for prefijo in DETALLE:
		if String(g.name).begins_with(prefijo):
			return true
	if not g is MeshInstance3D:
		return false
	var t := (g.global_transform * g.get_aabb()).size
	return maxf(t.x, maxf(t.y, t.z)) < MENUDO


static func _luces(escena: Node) -> Array[Node]:
	return escena.find_children("*", "Light3D", true, false)


static func _direccionales(escena: Node) -> Array[DirectionalLight3D]:
	var r: Array[DirectionalLight3D] = []
	for l: Node in _luces(escena):
		if l is DirectionalLight3D:
			r.append(l as DirectionalLight3D)
	return r


## ¿Toca su alcance lo que ve la cámara? (una esfera contra los planos del encuadre)
static func _llega(l: Light3D, camara: Camera3D) -> bool:
	var alcance: float = (l as OmniLight3D).omni_range if l is OmniLight3D else (l as SpotLight3D).spot_range
	for plano: Plane in camara.get_frustum():
		if plano.distance_to(l.global_position) > alcance:
			return false
	return true


## Quién proyecta sombra cerca del encuadre: clave (padre y nombre sin cifras) → [nodos, triángulos].
static func inventario(escena: Node, camara: Camera3D) -> Dictionary:
	var cifras := RegEx.create_from_string("[0-9@]+")
	var r := {}
	var planos := camara.get_frustum()
	for g: GeometryInstance3D in escena.find_children("*", "GeometryInstance3D", true, false):
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or not g.is_visible_in_tree():
			continue
		var caja := g.global_transform * g.get_aabb()
		var fuera := false
		for plano: Plane in planos:
			if plano.distance_to(caja.get_center()) > caja.size.length() * 0.5 + 3.0:
				fuera = true
				break
		if fuera:
			continue
		var tris := 0
		if g is MeshInstance3D and (g as MeshInstance3D).mesh:
			tris = (g as MeshInstance3D).mesh.get_faces().size() / 3
		elif g is MultiMeshInstance3D:
			var mm := (g as MultiMeshInstance3D).multimesh
			if mm and mm.mesh:
				var copias := mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
				tris = mm.mesh.get_faces().size() / 3 * copias
		var clave := cifras.sub("%s/%s" % [g.get_parent().name, g.name], "", true)
		var v: Array = r.get(clave, [0, 0])
		r[clave] = [v[0] + 1, v[1] + tris]
	return r
