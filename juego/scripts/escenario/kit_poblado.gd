class_name KitPoblado
extends Node3D
## Construye el decorado de una aldea con el kit de `arte/poblado/` (tarea kit-poblado; datos en
## `ComposicionesPoblado`). Todo el kit comparte un material. Las piezas de cada composición se funden en una malla sin
## sombra (las pequeñas) y otra con sombra (las demás); las muy repetidas van en un MultiMesh por tipo. Los choques son
## cajas. Sin luces, partículas ni `_process`. El nodo va en el origen del mundo.

const VISTA_PEQUENAS := 55.0  ## m desde la cámara (está a 30): más allá de lo que se ve, para que nada aparezca de golpe

var _repetidas := {}  ## pieza → Array[Transform3D]


func _ready() -> void:
	add_to_group(&"kit_poblado")


## Pone una composición con su origen en «origen». Al acabar de ponerlas todas, `cerrar()`.
func poner(nombre: StringName, origen: Vector3, giro := 0.0) -> void:
	var sin_sombra: Array = []
	var con_sombra: Array = []
	for d: Array in ComposicionesPoblado.colocadas(nombre, origen, giro):
		var pieza: StringName = d[0]
		var t: Transform3D = d[1]
		_choque(pieza, t)
		if pieza in ComposicionesPoblado.REPETIDAS:
			if not _repetidas.has(pieza):
				_repetidas[pieza] = [] as Array[Transform3D]
			(_repetidas[pieza] as Array[Transform3D]).append(t)
			continue
		var local := Transform3D(t.basis, t.origin - origen)
		(sin_sombra if pieza in ComposicionesPoblado.PEQUENAS else con_sombra).append([pieza, local])
	_fundida("%s_pequenas" % nombre, sin_sombra, origen, false)
	_fundida("%s_grandes" % nombre, con_sombra, origen, true)


## Crea los MultiMesh de las piezas repetidas de todo lo puesto.
func cerrar() -> void:
	for pieza: StringName in _repetidas:
		var copias: Array[Transform3D] = _repetidas[pieza]
		var centro := Vector3.ZERO
		for t: Transform3D in copias:
			centro += t.origin / copias.size()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = malla(pieza)
		mm.instance_count = copias.size()
		for i in copias.size():
			mm.set_instance_transform(i, Transform3D(copias[i].basis, copias[i].origin - centro))
		var nodo := MultiMeshInstance3D.new()
		nodo.name = "Repetidas_%s" % pieza
		nodo.multimesh = mm
		_vestir(nodo, centro, not pieza in ComposicionesPoblado.PEQUENAS)
	_repetidas.clear()


static func material() -> ShaderMaterial:
	return Recursos.obtener(&"poblado_kit_mat", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/poblado.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		return m)


## La malla de una pieza, sacada de su .glb.
static func malla(pieza: StringName) -> Mesh:
	return Recursos.obtener("poblado_kit_%s" % pieza, func() -> Mesh:
		var escena := (load("res://arte/poblado/poblado_%s_v1.glb" % pieza) as PackedScene).instantiate()
		var mi := escena.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var m := mi.mesh
		escena.free()
		return m)


func _fundida(clave: String, piezas: Array, origen: Vector3, sombra: bool) -> void:
	if piezas.is_empty():
		return
	var mi := MeshInstance3D.new()
	mi.name = clave
	mi.mesh = Recursos.obtener("poblado_fundida_%s_%s" % [clave, origen], func() -> Mesh:
		var st := SurfaceTool.new()
		for d: Array in piezas:
			st.append_from(malla(d[0]), 0, d[1])
		return st.commit())
	_vestir(mi, origen, sombra)


func _vestir(nodo: GeometryInstance3D, donde: Vector3, sombra: bool) -> void:
	nodo.position = donde
	nodo.material_override = material()
	if not sombra:
		nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nodo.visibility_range_end = VISTA_PEQUENAS
	add_child(nodo)


func _choque(pieza: StringName, t: Transform3D) -> void:
	var tam: Vector3 = ComposicionesPoblado.PIEZAS[pieza][1]
	if tam == Vector3.ZERO:
		return
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Choque_%s_%d" % [pieza, get_child_count()]
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.transform = t
	var col := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tam
	col.shape = caja
	col.position = ComposicionesPoblado.PIEZAS[pieza][2]
	cuerpo.add_child(col)
	add_child(cuerpo)
