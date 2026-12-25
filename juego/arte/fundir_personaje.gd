@tool
extends RefCounted
## Funde las piezas de un personaje al importarlo (tarea fundir-personajes; lo llama importar_personaje.gd):
##   - las partes animadas (torso, cabeza, mano_L...) pasan a huesos de «Huesos», con el mismo reposo, y cada una deja un
##     BoneAttachment3D con su nombre (lo que se le cuelgue o se le pregunte en juego sigue a su hueso);
##   - la raíz del muñeco sigue siendo un nodo, con «Huesos» de hijo: en «rodar» va muy girada y aplastada a la vez, y un
##     nodo aplica esa escala en los ejes de su padre y un hueso en los suyos (se veía distinto);
##   - las piezas rígidas se unen en una malla por GRUPO (lo que se puede ocultar o buscar va aparte), con un solo
##     material (personaje_comun.tres): color y acabado viajan en cada vértice;
##   - la tela se une dentro de su propio esqueleto, con el mismo material;
##   - lo que brilla o usa otro sombreador conserva su material;
##   - las sombras de las piezas rígidas salen de una malla de solo sombra (una más por cada mano, que se puede ocultar).

const COMUN := "res://arte/personaje_comun.tres"
const MADERA := "res://arte/shaders/madera.gdshader"
## Nombres de tela que se tiñen por su nombre (Aliado, CuerpoCaido): no se mezclan con otra.
const TELA_CON_NOMBRE: Array[String] = ["capa_tela", "penacho"]
## Partes sin animación que el juego oculta por su nombre (Arquero): no son hueso; sus piezas se unen en una malla que
## se llama como ellas, va con el hueso del que colgaban y hace su propia sombra (al ocultarla, se va con ella).
const OCULTABLES: Array[String] = ["flecha_mano"]
## Subárboles que no pasan a huesos porque el juego los muestra y los mueve (las armas a la espalda): siguen siendo
## nodos, colgados de su hueso, y cada grupo suyo (funda_*) queda en una malla.
const NODOS: Array[String] = ["fundas"]
## Piezas del caballero que se quedan sueltas porque se les cuelga algo (la flecha parada, la luz del cristal).
const SUELTAS: Array[String] = ["escudo_borde", "baston_cristal"]


static func fundir(escena: Node, archivo: String) -> void:
	var ap := escena.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var comun := load(COMUN) as Material
	var es_esqueleto := archivo.get_file().begins_with("esqueleto") or archivo.get_file().begins_with("arquero")
	var piezas: Array[MeshInstance3D] = []
	var telas: Array[MeshInstance3D] = []
	var sueltas: Array[MeshInstance3D] = []
	var es_caballero := archivo.get_file().begins_with("caballero")
	var nodos: Array[Node3D] = []
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.skin != null:
			telas.append(mi)
		elif es_caballero and String(mi.name) in SUELTAS:
			sueltas.append(mi)
		elif not _bajo(mi, NODOS):
			piezas.append(mi)

	# Huesos: cada parte (todo Node3D que no es de la tela ni una pieza), en el orden del árbol (el padre antes).
	var esq := Skeleton3D.new()
	esq.name = Piezas.HUESOS
	var partes: Array[Node3D] = []
	var rigs: Array[Node3D] = []  # los «rig_*»: raíz de cada tela con esqueleto
	var raiz: Node3D = null
	for n: Node in escena.get_children():
		if n is Node3D and not n is MeshInstance3D and n.find_children("*", "Skeleton3D", false, false).is_empty():
			assert(raiz == null, "fundir_personaje: se esperaba una sola raíz en " + archivo)
			raiz = n as Node3D
	var ocultables: Array[Node3D] = []
	var por_ver: Array[Node] = raiz.get_children()
	while not por_ver.is_empty():
		var n: Node = por_ver.pop_front()
		if n is MeshInstance3D or not n is Node3D:
			continue
		if not n.find_children("*", "Skeleton3D", false, false).is_empty():
			rigs.append(n as Node3D)
			continue
		if String(n.name) in NODOS:
			nodos.append(n as Node3D)
			continue
		if String(n.name) in OCULTABLES:
			ocultables.append(n as Node3D)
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
	raiz.add_child(esq)
	esq.owner = escena
	var base := "%s/%s" % [raiz.name, Piezas.HUESOS]  # ruta de «Huesos» desde la escena

	var piel := Skin.new()
	for i in esq.get_bone_count():
		piel.add_bind(i, Transform3D.IDENTITY)  # los vértices van en los ejes de su parte

	var grupos := {}  # [grupo, material] → arrays
	var sombras := {}  # parte ocultable ("" si no) → arrays
	var parte_de := {}  # grupo → parte ocultable
	var categoria_de := {}  # grupo y clave de sombra → pieza de equipo (caballero)
	var cajas := {}  # grupo → [hueso, transformación, caja] de cada pieza
	for mi: MeshInstance3D in piezas:
		var padre := mi.get_parent() as Node3D
		var t := mi.transform
		while padre is MeshInstance3D:  # piezas colgadas de otra pieza (el carcaj del arquero)
			t = padre.transform * t
			padre = padre.get_parent() as Node3D
		var oculta := padre in ocultables
		if oculta:
			t = padre.transform * t
		var hueso: int = hueso_de[padre.get_parent() if oculta else padre]
		var donde := _grupo_caballero(mi, escena) if es_caballero else _grupo(mi, escena, es_esqueleto)
		parte_de[donde[0]] = donde[1]
		var sombra: String = donde[2] if es_caballero else donde[1]
		if es_caballero:
			categoria_de[donde[0]] = donde[2]
			categoria_de[sombra] = donde[2]
		if not cajas.has(donde[0]):
			cajas[donde[0]] = []
		(cajas[donde[0]] as Array).append([hueso, t, mi.mesh.get_aabb()])
		if not oculta and not sombras.has(sombra):
			sombras[sombra] = _vacio()
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s)
			var datos := _datos(mat)
			var clave: Array = [donde[0], comun if not datos.is_empty() else mat]
			if not grupos.has(clave):
				grupos[clave] = _vacio()
			var a := mi.mesh.surface_get_arrays(s)
			_sumar(grupos[clave], a, t, hueso, datos)
			if not oculta:
				_sumar(sombras[sombra], a, t, hueso, datos)

	var usados := {}
	for clave: Array in grupos:
		var nombre := _libre(usados, clave[0])
		var mi := _malla(esq, piel, grupos[clave], clave[1], nombre)
		if not String(clave[0]) in OCULTABLES:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if parte_de[clave[0]] != "":
			mi.set_meta(Piezas.PARTE, parte_de[clave[0]])
		mi.set_meta(Piezas.CAJAS, cajas[clave[0]])
		if es_caballero:
			mi.set_meta(Piezas.CATEGORIA, StringName(categoria_de[clave[0]]))
	for parte: String in sombras:
		var mi := _malla(esq, piel, sombras[parte], comun, Piezas.SOMBRA + ("_" + parte if parte != "" else ""))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if es_caballero:
			mi.set_meta(Piezas.CATEGORIA, StringName(categoria_de[parte]))
		elif parte != "":
			mi.set_meta(Piezas.PARTE, parte)

	_fundir_tela(telas, comun, es_caballero)

	# Un BoneAttachment3D por parte; la tela cambia de padre: de la parte al que sigue a su hueso.
	var agarres := {}
	for parte: Node3D in partes:
		var agarre := BoneAttachment3D.new()
		agarre.name = parte.name
		esq.add_child(agarre)
		agarre.owner = escena
		agarre.bone_name = parte.name
		agarre.transform = esq.get_bone_global_rest(hueso_de[parte])
		agarres[parte] = agarre
	for rig: Node3D in rigs:
		var parte := rig.get_parent() as Node3D
		rutas[String(escena.get_path_to(rig))] = "%s/%s/%s" % [base, parte.name, rig.name]
		_cambiar_de_padre(rig, agarres[parte], escena)

	for nodo: Node3D in nodos:
		var parte := nodo.get_parent() as Node3D
		rutas[String(escena.get_path_to(nodo))] = "%s/%s/%s" % [base, parte.name, nodo.name]
		for grupo: Node in nodo.get_children():
			var suyas: Array[MeshInstance3D] = []
			for n: Node in grupo.find_children("*", "MeshInstance3D", true, false):
				suyas.append(n as MeshInstance3D)
			var malla := _rigida(suyas, comun, true)
			suyas.reverse()
			for mi in suyas:
				mi.get_parent().remove_child(mi)
				mi.free()
			_colgar(grupo, malla, String(grupo.name) + "_unida", Transform3D.IDENTITY, escena)
		_cambiar_de_padre(nodo, agarres[parte], escena)
	for mi in sueltas:
		var parte := mi.get_parent() as Node3D
		var cat := _categoria(mi, escena)
		var malla := _rigida([mi] as Array[MeshInstance3D], comun, false)
		var nombre := String(mi.name)
		var donde := mi.transform
		parte.remove_child(mi)
		mi.free()
		_colgar(agarres[parte], malla, nombre, donde, escena).set_meta(Piezas.CATEGORIA, StringName(cat))

	_redirigir(ap, rutas, base)
	piezas.reverse()  # las colgadas de otra, antes que ella
	for mi: MeshInstance3D in piezas:
		mi.get_parent().remove_child(mi)
		mi.free()
	partes.reverse()
	partes = ocultables + partes
	for parte: Node3D in partes:
		parte.get_parent().remove_child(parte)
		parte.free()


static func _bajo(n: Node, nombres: Array[String]) -> bool:
	var p := n.get_parent()
	while p:
		if String(p.name) in nombres:
			return true
		p = p.get_parent()
	return false


## Malla sin piel con las piezas de «mallas», un material por superficie; «puestas»: cada una en su sitio (si no, en
## sus propios ejes: el sitio lo pone el nodo).
static func _rigida(mallas: Array[MeshInstance3D], comun: Material, puestas: bool) -> ArrayMesh:
	var grupos := {}  # material → arrays
	for mi in mallas:
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s)
			var datos := _datos(mat)
			var clave: Material = comun if not datos.is_empty() else mat
			if not grupos.has(clave):
				grupos[clave] = _vacio()
			_sumar(grupos[clave], mi.mesh.surface_get_arrays(s), mi.transform if puestas else Transform3D.IDENTITY, 0, datos)
	var malla := ArrayMesh.new()
	for mat: Material in grupos:
		var una := _array_mesh(grupos[mat], mat, 0, false)
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, una.surface_get_arrays(0), [], {},
				una.surface_get_format(0))
		malla.surface_set_material(malla.get_surface_count() - 1, mat)
	return malla


static func _colgar(padre: Node, malla: ArrayMesh, nombre: String, donde: Transform3D, escena: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.transform = donde
	padre.add_child(mi)
	mi.owner = escena
	return mi


## La pieza de equipo de una pieza del caballero, como las reparte AparienciaJugador.
static func _categoria(mi: Node, escena: Node) -> String:
	if String(mi.name).begins_with("mago_"):
		return "tunica"
	var nombres: Array[String] = []
	var p := mi.get_parent()
	while p and p != escena:
		nombres.append(String(p.name))
		p = p.get_parent()
	if "baston" in nombres:
		return "baston"
	if "mano_R" in nombres:
		return "espada"
	return "escudo" if "mano_L" in nombres else "coraza"


## Como _grupo, para el caballero: [nombre, parte en la mano, pieza de equipo]. Cada pieza de equipo va aparte (se
## muestra y se oculta con su sombra), y del cuerpo, además, lo de la cabeza.
static func _grupo_caballero(mi: MeshInstance3D, escena: Node) -> Array:
	var cat := _categoria(mi, escena)
	match cat:
		"coraza":
			return ["yelmo_unida" if _bajo(mi, ["cabeza"]) else "coraza_unida", "", cat]
		"tunica":
			return ["mago_sombrero" if _bajo(mi, ["sombrero"]) else "mago_unida", "", cat]
		"espada":
			return ["espada_unida", "mano_R", cat]
		"baston":
			return ["baston_unida", "baston", cat]
	return ["escudo_unida", "mano_L", cat]


## Las pistas de una parte pasan a su hueso; las de la tela, a su nueva ruta. «rutas»: ruta vieja → hueso o ruta nueva.
static func _redirigir(ap: AnimationPlayer, rutas: Dictionary, base: String) -> void:
	for clip: StringName in ap.get_animation_list():
		var anim := ap.get_animation(clip)
		for i in anim.get_track_count():
			var ruta := anim.track_get_path(i)
			var nodo := String(ruta.get_concatenated_names())
			var sub := String(ruta.get_concatenated_subnames())
			if rutas.has(nodo) and sub == "" and not String(rutas[nodo]).begins_with(base + "/"):
				anim.track_set_path(i, NodePath("%s:%s" % [base, rutas[nodo]]))
				continue
			for vieja: String in rutas:
				if nodo.begins_with(vieja + "/") and String(rutas[vieja]).begins_with(base + "/"):
					var nueva: String = rutas[vieja] + nodo.substr(vieja.length())
					anim.track_set_path(i, NodePath(nueva + (":" + sub if sub != "" else "")))
					break


## El mismo cálculo que perpendicular() en el sombreador.
static func perpendicular(n: Vector3) -> Vector3:
	return n.cross(Vector3.UP if absf(n.y) < 0.99 else Vector3.RIGHT).normalized()


static func _cambiar_de_padre(nodo: Node, padre: Node, escena: Node) -> void:
	var suyos: Array[Node] = [nodo]
	suyos.append_array(nodo.find_children("*", "", true, false))
	nodo.get_parent().remove_child(nodo)
	for n: Node in suyos:
		n.owner = null
	padre.add_child(nodo)
	for n: Node in suyos:
		n.owner = escena


## A qué grupo (malla) va una pieza rígida y de qué parte ocultable es: [nombre, parte].
static func _grupo(mi: MeshInstance3D, escena: Node, es_esqueleto: bool) -> Array:
	if not es_esqueleto:
		return ["unida_cuerpo", ""]
	var nombre := String(mi.name)
	var mano := ""
	var p := mi.get_parent()
	while p != escena and mano == "":
		if p.name == &"mano_R" or p.name == &"mano_L":
			mano = p.name
		p = p.get_parent()
	if String(mi.get_parent().name) in OCULTABLES:
		return [String(mi.get_parent().name), mano]
	if nombre.begins_with("escudo_borde"):
		return ["escudo_borde", mano]
	if nombre.begins_with("pupila"):
		return ["pupila_unida", mano]
	# Los nombres de grupo empiezan como lo que la silueta esconde (Piezas.SIN_HUESO), o no.
	if mano != "":
		if Piezas.sin_hueso(nombre):
			return [("hoja_" if mano == "mano_R" else "escudo_") + mano, mano]
		return [mano + "_hueso", mano]
	return ["coraza_unida", ""] if Piezas.sin_hueso(nombre) else ["unida_cuerpo", ""]


static func _libre(usados: Dictionary, nombre: String) -> String:
	usados[nombre] = int(usados.get(nombre, 0)) + 1
	return nombre if usados[nombre] == 1 else "%s_%d" % [nombre, usados[nombre]]


## Lo que un material liso o de madera deja en cada vértice, o {} si tiene que quedarse como está.
static func _datos(mat: Material) -> Dictionary:
	var marca := 0
	if mat.resource_name == "ropa":
		marca = 1
	elif "ropa" in mat.resource_name or mat.resource_name.begins_with("aldea_"):
		marca = 2
	if mat is ShaderMaterial:
		var m := mat as ShaderMaterial
		if m.shader.resource_path != MADERA:
			return {}
		var claro: Color = m.get_shader_parameter(&"color_claro")
		var veta: Color = (m.get_shader_parameter(&"color_veta") as Color).srgb_to_linear()
		return {"color": Color(claro.r, claro.g, claro.b, m.get_shader_parameter(&"contraste")),
				"c2": [veta.r, veta.g, veta.b, m.get_shader_parameter(&"espaciado")],
				"c3": [0.0, 0.0, m.get_shader_parameter(&"oscurecer"), 1.0 + 4.0 * marca]}
	var s := mat as StandardMaterial3D
	if s.emission_enabled:
		return {}
	if s.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		if s.albedo_color != Color.BLACK:
			return {}
		return {"color": Color.BLACK, "c2": [1.0, 0.0, 0.0, 1.0], "c3": [0.0, 0.0, 0.0, 2.0]}
	if not (s.uv1_triplanar and s.uv2_triplanar and s.detail_enabled and s.normal_enabled and s.rim_enabled
			and s.cull_mode == BaseMaterial3D.CULL_DISABLED and s.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED
			and s.detail_blend_mode == BaseMaterial3D.BLEND_MODE_MUL):
		push_error("fundir_personaje: el material «%s» no es como los de acabar()" % s.resource_name)
		return {}
	var detalle := s.detail_albedo.resource_path.get_file()
	return {"color": Color(s.albedo_color.r, s.albedo_color.g, s.albedo_color.b),
			"c2": [s.roughness, s.metallic, s.metallic_specular, s.normal_scale],
			"c3": [s.rim, s.uv2_scale.x, 1.0 if detalle == "tejido.png" else (2.0 if detalle == "hebras.png" else 0.0),
					4.0 * marca]}


static func _vacio() -> Dictionary:
	return {"v": PackedVector3Array(), "n": PackedVector3Array(), "t": PackedFloat32Array(), "col": PackedColorArray(),
			"c0": PackedFloat32Array(), "c1": PackedFloat32Array(), "c2": PackedFloat32Array(), "c3": PackedFloat32Array(),
			"b": PackedInt32Array(), "w": PackedFloat32Array(), "i": PackedInt32Array()}


## Añade una superficie rígida a un grupo, pasada a los ejes de su parte («t»), con peso 1 en «hueso».
static func _sumar(g: Dictionary, a: Array, t: Transform3D, hueso: int, datos: Dictionary) -> void:
	# Los Packed*Array de un diccionario se copian al sacarlos: se sacan, se llenan y se devuelven.
	var v: PackedVector3Array = g["v"]
	var n: PackedVector3Array = g["n"]
	var tg: PackedFloat32Array = g["t"]
	var col: PackedColorArray = g["col"]
	var c0: PackedFloat32Array = g["c0"]
	var c1: PackedFloat32Array = g["c1"]
	var c2: PackedFloat32Array = g["c2"]
	var c3: PackedFloat32Array = g["c3"]
	var b: PackedInt32Array = g["b"]
	var w: PackedFloat32Array = g["w"]
	var ind: PackedInt32Array = g["i"]
	var base := v.size()
	var normal := t.basis.inverse().transposed()
	var espejo := t.basis.determinant() < 0.0
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var color: Color = datos.get("color", Color.WHITE)
	var d2 := PackedFloat32Array(datos.get("c2", [0.0, 0.0, 0.0, 0.0]))
	var d3 := PackedFloat32Array(datos.get("c3", [0.0, 0.0, 0.0, 0.0]))
	for k in vs.size():
		var nk := ns[k].normalized()
		var tk := (t.basis * perpendicular(nk)).normalized()
		v.append(t * vs[k])
		n.append((normal * nk).normalized())
		tg.append_array(PackedFloat32Array([tk.x, tk.y, tk.z, -1.0 if espejo else 1.0]))
		col.append(color)
		c0.append_array(PackedFloat32Array([vs[k].x, vs[k].y, vs[k].z]))
		c1.append_array(PackedFloat32Array([nk.x, nk.y, nk.z]))
		c2.append_array(d2)
		c3.append_array(d3)
		b.append_array(PackedInt32Array([hueso, 0, 0, 0]))
		w.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for k in range(0, idx.size(), 3):
		ind.append(base + idx[k])
		ind.append(base + idx[k + (2 if espejo else 1)])
		ind.append(base + idx[k + (1 if espejo else 2)])
	g.merge({"v": v, "n": n, "t": tg, "col": col, "c0": c0, "c1": c1, "c2": c2, "c3": c3, "b": b, "w": w, "i": ind}, true)


static func _arreglos(g: Dictionary) -> Array:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = g["v"]
	a[Mesh.ARRAY_NORMAL] = g["n"]
	a[Mesh.ARRAY_TANGENT] = g["t"]
	a[Mesh.ARRAY_COLOR] = g["col"]
	a[Mesh.ARRAY_CUSTOM0] = g["c0"]
	a[Mesh.ARRAY_CUSTOM1] = g["c1"]
	a[Mesh.ARRAY_CUSTOM2] = g["c2"]
	a[Mesh.ARRAY_CUSTOM3] = g["c3"]
	a[Mesh.ARRAY_BONES] = g["b"]
	a[Mesh.ARRAY_WEIGHTS] = g["w"]
	a[Mesh.ARRAY_INDEX] = g["i"]
	return a


static func _array_mesh(g: Dictionary, mat: Material, marcas := 0, con_piel := true) -> ArrayMesh:
	var malla := ArrayMesh.new()
	var arreglos := _arreglos(g)
	if not con_piel:
		arreglos[Mesh.ARRAY_BONES] = null
		arreglos[Mesh.ARRAY_WEIGHTS] = null
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arreglos, [], {},
			(Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT) | marcas)
	malla.surface_set_material(0, mat)
	return malla


static func _malla(esq: Skeleton3D, piel: Skin, g: Dictionary, mat: Material, nombre: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = _array_mesh(g, mat)
	esq.add_child(mi)
	mi.owner = esq.owner
	mi.skin = piel
	mi.skeleton = NodePath("..")
	return mi


## La tela de un mismo esqueleto, piel y transformación se une en la primera de sus mallas.
static func _fundir_tela(telas: Array[MeshInstance3D], comun: Material, es_caballero: bool) -> void:
	var grupos := {}
	for mi: MeshInstance3D in telas:
		var clave: Array = [mi.get_node(mi.skeleton), _firma(mi.skin), mi.transform,
				String(mi.name) if String(mi.name) in TELA_CON_NOMBRE else ""]
		if not grupos.has(clave):
			grupos[clave] = []
		(grupos[clave] as Array).append(mi)
	for clave: Array in grupos:
		var mallas: Array = grupos[clave]
		var por_material := {}  # material → arrays
		var marcas := {}
		var propias: Array = []  # superficies que conservan su material: [arrays, material, marcas]
		for mi: MeshInstance3D in mallas:
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(s)
				var datos := _datos(mat)
				var a := mi.mesh.surface_get_arrays(s)
				var ocho := (mi.mesh as ArrayMesh).surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
				if datos.is_empty():
					propias.append([a, mat, ocho])
					continue
				if not por_material.has(ocho):
					por_material[ocho] = _vacio()
				if es_caballero and String(mi.name) in TELA_CON_NOMBRE:  # marca 3: se tiñe por instancia
					datos["c3"][3] = fmod(datos["c3"][3], 4.0) + 12.0
				_sumar_tela(por_material[ocho], a, datos)
				marcas[ocho] = ocho
		var malla := ArrayMesh.new()
		for ocho: int in por_material:
			var una := _array_mesh(por_material[ocho], comun, ocho)
			malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, una.surface_get_arrays(0), [], {},
					una.surface_get_format(0))
			malla.surface_set_material(malla.get_surface_count() - 1, comun)
		for propia: Array in propias:
			malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, propia[0], [], {}, propia[2])
			malla.surface_set_material(malla.get_surface_count() - 1, propia[1])
		var primera := mallas[0] as MeshInstance3D
		for i in primera.mesh.get_surface_count():
			primera.set_surface_override_material(i, null)
		primera.material_override = null
		primera.mesh = malla
		for i in range(1, mallas.size()):
			var mi := mallas[i] as MeshInstance3D
			mi.get_parent().remove_child(mi)
			mi.free()


static func _firma(piel: Skin) -> Array:
	var firma := []
	for i in piel.get_bind_count():
		firma.append([piel.get_bind_bone(i), piel.get_bind_name(i), piel.get_bind_pose(i)])
	return firma


static func _sumar_tela(g: Dictionary, a: Array, datos: Dictionary) -> void:
	var v: PackedVector3Array = g["v"]
	var n: PackedVector3Array = g["n"]
	var tg: PackedFloat32Array = g["t"]
	var col: PackedColorArray = g["col"]
	var c0: PackedFloat32Array = g["c0"]
	var c1: PackedFloat32Array = g["c1"]
	var c2: PackedFloat32Array = g["c2"]
	var c3: PackedFloat32Array = g["c3"]
	var b: PackedInt32Array = g["b"]
	var w: PackedFloat32Array = g["w"]
	var ind: PackedInt32Array = g["i"]
	var base := v.size()
	var cuantos := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	v.append_array(a[Mesh.ARRAY_VERTEX])
	n.append_array(a[Mesh.ARRAY_NORMAL])
	tg.append_array(a[Mesh.ARRAY_TANGENT])
	b.append_array(a[Mesh.ARRAY_BONES])
	w.append_array(a[Mesh.ARRAY_WEIGHTS])
	var d3 := PackedFloat32Array(datos["c3"])
	d3[3] += 16.0  # tela deformada: la textura sigue a la posición, como antes de fundir
	for k in cuantos:
		col.append(datos["color"])
		c0.append_array(PackedFloat32Array([0.0, 0.0, 0.0]))
		c1.append_array(PackedFloat32Array([0.0, 0.0, 0.0]))
		c2.append_array(PackedFloat32Array(datos["c2"]))
		c3.append_array(d3)
	for i: int in a[Mesh.ARRAY_INDEX]:
		ind.append(base + i)
	g.merge({"v": v, "n": n, "t": tg, "col": col, "c0": c0, "c1": c1, "c2": c2, "c3": c3, "b": b, "w": w, "i": ind}, true)
