@tool
extends RefCounted
## Une las piezas sueltas de un personaje al importarlo (tarea aligerar-vecinos; lo llama importar_personaje.gd): cada
## pieza es una orden de dibujo (y otra por cada corte de sombra), y un vecino trae más de cien.
##   - Las partes animadas (nodos torso, cabeza, mano_L...) pasan a ser huesos de un esqueleto («Huesos»), con el mismo
##     reposo, y sus pistas apuntan al hueso: no cambia ninguna clave.
##   - Las piezas rígidas se unen en UNA malla por material, cada vértice con peso 1 en el hueso de su parte.
##   - Todas las sombras rígidas salen de UNA malla que solo proyecta sombra.
##   - La tela que ya iba con esqueleto no se toca; cuelga de un BoneAttachment3D con el nombre de su parte.
## Los materiales unidos leen la posición y la normal originales de cada pieza (CUSTOM0 y CUSTOM1) para que grano,
## tejido y veta queden donde estaban.

const UNIDO := preload("res://arte/shaders/personaje_unido.gdshader")
const HUESOS := "Huesos"
const SOMBRA := "sombra_unida"


static func unir(escena: Node) -> void:
	var ap := escena.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var piezas: Array[MeshInstance3D] = []
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		if (n as MeshInstance3D).skin == null:
			piezas.append(n as MeshInstance3D)

	# Huesos: cada parte (todo Node3D que no es de la tela ni una pieza), en el orden del árbol (el padre antes).
	var esq := Skeleton3D.new()
	esq.name = HUESOS
	var partes: Array[Node3D] = []
	var rigs: Array[Node3D] = []  # los «rig_*»: raíz de cada tela con esqueleto
	var por_ver: Array[Node] = escena.get_children()
	while not por_ver.is_empty():
		var n: Node = por_ver.pop_front()
		if n is MeshInstance3D or not n is Node3D:
			continue
		if not n.find_children("*", "Skeleton3D", false, false).is_empty():
			rigs.append(n as Node3D)
			continue
		partes.append(n as Node3D)
		por_ver.append_array(n.get_children())
	var hueso_de := {}  # parte → índice de hueso
	var rutas := {}  # ruta de la parte → nombre del hueso
	for parte: Node3D in partes:
		var i := esq.add_bone(parte.name)
		hueso_de[parte] = i
		rutas[String(escena.get_path_to(parte))] = String(parte.name)
		if hueso_de.has(parte.get_parent()):
			esq.set_bone_parent(i, hueso_de[parte.get_parent()])
		esq.set_bone_rest(i, parte.transform)
		esq.set_bone_pose_position(i, parte.position)
		esq.set_bone_pose_rotation(i, parte.quaternion)
		esq.set_bone_pose_scale(i, parte.scale)
	escena.add_child(esq)
	esq.owner = escena

	var piel := Skin.new()
	for i in esq.get_bone_count():
		piel.add_bind(i, Transform3D.IDENTITY)  # los vértices van en los ejes de su parte

	var grupos := {}  # material → arrays
	var sombra := _vacio()
	for mi: MeshInstance3D in piezas:
		var hueso: int = hueso_de[mi.get_parent()]
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s)
			if not grupos.has(mat):
				grupos[mat] = _vacio()
			var a := mi.mesh.surface_get_arrays(s)
			_sumar(grupos[mat], a, mi.transform, hueso)
			_sumar(sombra, a, mi.transform, hueso)

	for mat: Material in grupos:
		var mi := _malla(esq, piel, grupos[mat], _unido(mat), mat.resource_name)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# La sombra la proyecta con el primer material liso (todos van a doble cara, como las piezas): así no hay un
	# material de más sin acabado.
	var liso: Material = null
	for mat: Material in grupos:
		if liso == null and mat is StandardMaterial3D:
			liso = mat
	var proyecta := _malla(esq, piel, sombra, liso, SOMBRA)
	proyecta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

	# La tela cambia de padre: de la parte al BoneAttachment3D que sigue a su hueso.
	var agarres := {}  # parte → BoneAttachment3D
	for rig: Node3D in rigs:
		var parte := rig.get_parent() as Node3D
		if not agarres.has(parte):
			var agarre := BoneAttachment3D.new()
			agarre.name = parte.name
			esq.add_child(agarre)
			agarre.owner = escena
			agarre.bone_name = parte.name
			agarre.transform = esq.get_bone_global_rest(hueso_de[parte])
			agarres[parte] = agarre
			rutas[String(escena.get_path_to(rig))] = "%s/%s/%s" % [HUESOS, parte.name, rig.name]
		else:
			rutas[String(escena.get_path_to(rig))] = "%s/%s/%s" % [HUESOS, parte.name, rig.name]
		_cambiar_de_padre(rig, agarres[parte], escena)

	_redirigir(ap, rutas)
	for mi: MeshInstance3D in piezas:
		mi.get_parent().remove_child(mi)
		mi.free()
	partes.reverse()
	for parte: Node3D in partes:
		parte.get_parent().remove_child(parte)
		parte.free()


## El mismo cálculo que perpendicular() en el sombreador.
static func perpendicular(n: Vector3) -> Vector3:
	return n.cross(Vector3.UP if absf(n.y) < 0.99 else Vector3.RIGHT).normalized()


static func _vacio() -> Dictionary:
	return {"v": PackedVector3Array(), "n": PackedVector3Array(), "t": PackedFloat32Array(), "c0": PackedFloat32Array(),
			"c1": PackedFloat32Array(), "b": PackedInt32Array(), "w": PackedFloat32Array(), "i": PackedInt32Array()}


## Añade una superficie a un grupo, pasada a los ejes de su parte («t»), con peso 1 en «hueso».
static func _sumar(g: Dictionary, a: Array, t: Transform3D, hueso: int) -> void:
	# Los Packed*Array de un diccionario se copian al sacarlos: se sacan, se llenan y se devuelven.
	var v: PackedVector3Array = g["v"]
	var n: PackedVector3Array = g["n"]
	var tg: PackedFloat32Array = g["t"]
	var c0: PackedFloat32Array = g["c0"]
	var c1: PackedFloat32Array = g["c1"]
	var b: PackedInt32Array = g["b"]
	var w: PackedFloat32Array = g["w"]
	var ind: PackedInt32Array = g["i"]
	var base := v.size()
	var normal := t.basis.inverse().transposed()
	var espejo := t.basis.determinant() < 0.0
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for k in vs.size():
		var nk := ns[k].normalized()
		var tk := (t.basis * perpendicular(nk)).normalized()
		v.append(t * vs[k])
		n.append((normal * nk).normalized())
		tg.append_array(PackedFloat32Array([tk.x, tk.y, tk.z, -1.0 if espejo else 1.0]))
		c0.append_array(PackedFloat32Array([vs[k].x, vs[k].y, vs[k].z]))
		c1.append_array(PackedFloat32Array([nk.x, nk.y, nk.z]))
		b.append_array(PackedInt32Array([hueso, 0, 0, 0]))
		w.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for k in range(0, idx.size(), 3):
		ind.append(base + idx[k])
		ind.append(base + idx[k + (2 if espejo else 1)])
		ind.append(base + idx[k + (1 if espejo else 2)])
	g["v"] = v
	g["n"] = n
	g["t"] = tg
	g["c0"] = c0
	g["c1"] = c1
	g["b"] = b
	g["w"] = w
	g["i"] = ind


static func _malla(esq: Skeleton3D, piel: Skin, g: Dictionary, mat: Material, nombre: String) -> MeshInstance3D:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = g["v"]
	a[Mesh.ARRAY_NORMAL] = g["n"]
	a[Mesh.ARRAY_TANGENT] = g["t"]
	a[Mesh.ARRAY_CUSTOM0] = g["c0"]
	a[Mesh.ARRAY_CUSTOM1] = g["c1"]
	a[Mesh.ARRAY_BONES] = g["b"]
	a[Mesh.ARRAY_WEIGHTS] = g["w"]
	a[Mesh.ARRAY_INDEX] = g["i"]
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {},
			(Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	malla.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "unida_" + nombre if nombre != SOMBRA else SOMBRA
	mi.mesh = malla
	esq.add_child(mi)
	mi.owner = esq.owner
	mi.skin = piel
	mi.skeleton = NodePath("..")
	return mi


## El material para la malla unida: el mismo, leyendo las coordenadas guardadas.
static func _unido(mat: Material) -> Material:
	if mat is ShaderMaterial:  # madera (madera.gdshader)
		var m := (mat as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter(&"unido", true)
		return m
	var s := mat as StandardMaterial3D
	if not (s.uv1_triplanar and s.uv2_triplanar and s.detail_enabled and s.normal_enabled and s.rim_enabled
			and s.cull_mode == BaseMaterial3D.CULL_DISABLED and not s.emission_enabled
			and s.detail_blend_mode == BaseMaterial3D.BLEND_MODE_MUL):
		push_error("unir_personaje: el material «%s» no es como los de acabar(): el sombreador unido no lo calca" % s.resource_name)
		return s
	var m := ShaderMaterial.new()
	m.resource_name = s.resource_name
	m.shader = UNIDO
	var datos := {&"albedo": s.albedo_color, &"texture_albedo": s.albedo_texture, &"roughness": s.roughness,
			&"texture_roughness": s.roughness_texture, &"metallic": s.metallic, &"specular": s.metallic_specular,
			&"normal_scale": s.normal_scale, &"texture_normal": s.normal_texture,
			&"texture_detail_albedo": s.detail_albedo, &"texture_detail_normal": s.detail_normal, &"rim": s.rim,
			&"rim_tint": s.rim_tint, &"uv1_scale": s.uv1_scale.x, &"uv2_scale": s.uv2_scale.x,
			&"nitidez_triplanar": s.uv1_triplanar_sharpness}
	for k: StringName in datos:
		m.set_shader_parameter(k, datos[k])
	return m


static func _cambiar_de_padre(nodo: Node, padre: Node, escena: Node) -> void:
	var suyos: Array[Node] = [nodo]
	suyos.append_array(nodo.find_children("*", "", true, false))
	nodo.get_parent().remove_child(nodo)
	for n: Node in suyos:
		n.owner = null
	padre.add_child(nodo)
	for n: Node in suyos:
		n.owner = escena


## Las pistas de una parte pasan a su hueso; las de la tela, a su nueva ruta.
static func _redirigir(ap: AnimationPlayer, rutas: Dictionary) -> void:
	for clip: StringName in ap.get_animation_list():
		var anim := ap.get_animation(clip)
		for i in anim.get_track_count():
			var ruta := anim.track_get_path(i)
			var nodo := String(ruta.get_concatenated_names())
			var sub := String(ruta.get_concatenated_subnames())
			if rutas.has(nodo) and sub == "":
				anim.track_set_path(i, NodePath("%s:%s" % [HUESOS, rutas[nodo]]))
				continue
			for vieja: String in rutas:
				if nodo.begins_with(vieja + "/") and String(rutas[vieja]).begins_with(HUESOS + "/"):
					var nueva: String = rutas[vieja] + nodo.substr(vieja.length())
					anim.track_set_path(i, NodePath(nueva + (":" + sub if sub != "" else "")))
					break


## Color de un material de personaje, esté unido o suelto (teñir y apagar la ropa).
static func color_de(mat: Material) -> Variant:
	if mat is StandardMaterial3D:
		return (mat as StandardMaterial3D).albedo_color
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader == UNIDO:
		return (mat as ShaderMaterial).get_shader_parameter(&"albedo")
	return null


## Copia de un material de personaje con otro color.
static func con_color(mat: Material, color: Color) -> Material:
	var copia := mat.duplicate() as Material
	if copia is StandardMaterial3D:
		(copia as StandardMaterial3D).albedo_color = color
	else:
		(copia as ShaderMaterial).set_shader_parameter(&"albedo", color)
	return copia
