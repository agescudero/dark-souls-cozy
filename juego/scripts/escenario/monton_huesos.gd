class_name MontonHuesos
extends Node3D
## Un montón de huesos (tarea t5-ejercito): los de un esqueleto al que venció el caído de la explanada. Son piezas del
## propio modelo del esqueleto (cráneo, brazos y piernas) tiradas por el suelo, más viejas y sin luz en los ojos. Decorado: sin colisión, sin IA
## y sin nada que golpear.

const MODELO := "res://arte/esqueleto_sin_escudo/esqueleto_sin_escudo_v1_animado.glb"
## [pivote del modelo, x, z, giro en Y, tumbado en X, tumbado en Z] de cada pieza.
const PIEZAS := [
	[&"cabeza", 0.02, 0.0, 0.6, -0.25, 1.1],
	[&"hombro_R", -0.5, 0.22, 2.1, 1.5, 0.9],
	[&"hombro_L", 0.55, -0.18, -0.9, 1.6, -1.2],
	[&"pierna_R", -0.3, -0.42, 1.2, 1.57, 0.4],
	[&"pierna_L", 0.22, 0.46, -2.4, 1.57, -0.5],
	[&"pierna_R", 0.18, -0.34, -0.5, 1.4, -1.0],
	[&"hombro_L", -0.2, 0.36, 0.2, 1.7, 0.6],
	[&"hombro_R", 0.3, 0.14, 3.0, 1.5, 1.8],
	[&"pierna_L", -0.4, -0.05, 2.6, 1.6, 1.3],
]
const BRILLO := 0.6  ## del hueso respecto al de un esqueleto en pie: viejo, pero todavía hueso


func _ready() -> void:
	var modelo := (load(MODELO) as PackedScene).instantiate() as Node3D
	var esqueleto := Piezas.huesos(modelo)  # el modelo está fundido: cada parte es un hueso
	for p: Array in PIEZAS:
		add_child(_pieza(esqueleto, p))
	modelo.free()


## Lo de un hueso y sus hijos (sin lo que cuelga de la mano), tumbado y apoyado en el suelo.
func _pieza(esqueleto: Skeleton3D, p: Array) -> Node3D:
	var pieza := MeshInstance3D.new()
	pieza.name = p[0]
	pieza.mesh = Recursos.obtener(StringName("monton_%s" % p[0]), _recortar.bind(esqueleto, p[0])) as Mesh
	var giro := Basis(Vector3.UP, p[3]) * Basis(Vector3.RIGHT, p[4]) * Basis(Vector3.BACK, p[5])
	# Por vértices y no por cajas: girada, la caja de un cráneo queda holgada y lo dejaría flotando.
	var minimo := Vector3.INF
	var maximo := -Vector3.INF
	for v: Vector3 in pieza.mesh.get_faces():
		var q := giro * v
		minimo = minimo.min(q)
		maximo = maximo.max(q)
	var centro := (minimo + maximo) * 0.5
	pieza.transform = Transform3D(giro, Vector3((p[1] as float) - centro.x, -minimo.y, (p[2] as float) - centro.z))
	return pieza


## Los triángulos de las mallas fundidas que van con «parte», pasados a sus ejes, con el hueso envejecido.
static func _recortar(esqueleto: Skeleton3D, parte: StringName) -> ArrayMesh:
	var pivote := esqueleto.find_bone(parte)
	var ejes := {}  # hueso → su sitio en los ejes del pivote
	for i in esqueleto.get_bone_count():
		var j := i
		while j >= 0 and j != pivote and not esqueleto.get_bone_name(j).begins_with("mano"):
			j = esqueleto.get_bone_parent(j)
		if j == pivote:
			ejes[i] = esqueleto.get_bone_global_rest(pivote).affine_inverse() * esqueleto.get_bone_global_rest(i)
	var malla := ArrayMesh.new()
	for n: Node in esqueleto.get_children():
		var mi := n as MeshInstance3D
		if not mi or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var recorte := _solo(a, ejes)
			if recorte.is_empty():
				continue
			var original := mi.get_active_material(s)
			var formato := (mi.mesh as ArrayMesh).surface_get_format(s) \
					& ~(Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS)
			malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, recorte, [], {}, formato)
			# El material de los fundidos es común (ya va envejecido en el color); el que brilla, copia apagada.
			malla.surface_set_material(malla.get_surface_count() - 1,
					original if original is ShaderMaterial else _viejo(original))
	return malla


## La superficie «a» reducida a los vértices de los huesos de «ejes», sin piel; [] si no hay ninguno.
static func _solo(a: Array, ejes: Dictionary) -> Array:
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var huesos: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var nuevo := {}  # índice viejo → nuevo
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var tg := PackedFloat32Array()
	var indices := PackedInt32Array()
	var viejos: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i: int in viejos:
		var hueso := huesos[i * 4]
		if not ejes.has(hueso):
			continue
		if not nuevo.has(i):
			var t: Transform3D = ejes[hueso]
			nuevo[i] = v.size()
			v.append(t * vs[i])
			n.append((t.basis.inverse().transposed() * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i]).normalized())
			var tangentes: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
			var tk := (t.basis * Vector3(tangentes[i * 4], tangentes[i * 4 + 1], tangentes[i * 4 + 2])).normalized()
			tg.append_array(PackedFloat32Array([tk.x, tk.y, tk.z, tangentes[i * 4 + 3]]))
		indices.append(nuevo[i])
	if indices.is_empty():
		return []
	var r: Array = []
	r.resize(Mesh.ARRAY_MAX)
	r[Mesh.ARRAY_VERTEX] = v
	r[Mesh.ARRAY_NORMAL] = n
	r[Mesh.ARRAY_TANGENT] = tg
	r[Mesh.ARRAY_INDEX] = indices
	var orden: Array = nuevo.keys()  # en el orden en que se han ido añadiendo
	var comun := a[Mesh.ARRAY_CUSTOM3] != null
	if a[Mesh.ARRAY_COLOR] != null:
		var color := PackedColorArray()
		for i: int in orden:
			var c := (a[Mesh.ARRAY_COLOR] as PackedColorArray)[i]
			# Como _viejo: la madera (tipo 1) no se oscurece.
			if comun and int((a[Mesh.ARRAY_CUSTOM3] as PackedFloat32Array)[i * 4 + 3]) % 4 != 1:
				c = Color(c.r * BRILLO, c.g * BRILLO, c.b * BRILLO, c.a)
			color.append(c)
		r[Mesh.ARRAY_COLOR] = color
	for canal: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
		if a[canal] == null:
			continue
		var datos: PackedFloat32Array = a[canal]
		var ancho := datos.size() / vs.size()
		var copia := PackedFloat32Array()
		for i: int in orden:
			copia.append_array(datos.slice(i * ancho, (i + 1) * ancho))
		r[canal] = copia
	return r


static func _viejo(original: Material) -> Material:
	var m := original.duplicate() as Material
	if m is BaseMaterial3D:
		var bm := m as BaseMaterial3D
		bm.albedo_color = Color(bm.albedo_color * BRILLO, bm.albedo_color.a)
		bm.emission_enabled = false  # las cuencas, apagadas
	return m
