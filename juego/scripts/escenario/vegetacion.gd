class_name Vegetacion
extends Node3D
## Base de la vegetación que se come las ruinas (tareas t2-atmosfera y t3-atmosfera): tubos de raíz y de rama, matas de
## hojas, `MultiMeshInstance3D` (una sola orden de dibujo para todas las copias de una malla) y los materiales con los
## sombreadores del tramo 1 (madera_decorado y copa, que se desvanecen si tapan al caballero). Sin colisión. Cada tramo la
## extiende con sus datos: VegetacionRuinas (santuario) y VegetacionCamara (cámara de la llama).

const AFINADO := 0.22  ## radio de la punta de una raíz, en fracción del de su arranque

var _rng := RandomNumberGenerator.new()


## Una raíz o una rama: troncos de cono encadenados a lo largo de la línea, cada vez más finos.
func _tubo(salida: Array[Transform3D], puntos: Array[Vector3], radio: float) -> void:
	var n := puntos.size() - 1
	for i in n:
		var a := puntos[i]
		var b := puntos[i + 1]
		var r := radio * lerpf(1.0, AFINADO, float(i) / n)
		var y := (b - a).normalized()
		var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		var base := Basis(x * r, (b - a) * 1.08, x.cross(y) * r)  # se solapan un poco: sin grietas en los codos
		salida.append(Transform3D(base, (a + b) * 0.5))


func _mata(salida: Array[Transform3D], datos: Array) -> void:
	var centro: Vector3 = datos[0]
	var caja := Vector3(datos[1], datos[2], datos[3])
	for i in int(datos[4]):
		var o := Vector3(_rng.randf() - 0.5, _rng.randf() - 0.5, _rng.randf() - 0.5) * caja
		var t := _rng.randf_range(0.75, 1.3)
		var base := Basis.from_euler(Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf() * TAU, _rng.randf_range(-0.6, 0.6)))
		salida.append(Transform3D(base.scaled_local(Vector3(t, t, t)), centro + o))


func _multi(nombre: String, malla: Mesh, material: Material, copias: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = copias.size()
	for i in copias.size():
		mm.set_instance_transform(i, copias[i])
	var nodo := MultiMeshInstance3D.new()
	nodo.name = nombre
	nodo.multimesh = mm
	nodo.material_override = material
	add_child(nodo)


func _material_madera() -> ShaderMaterial:
	return Recursos.obtener(&"veg_ruinas_madera_mat", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/madera_decorado.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		m.set_shader_parameter(&"modo", 1)
		m.set_shader_parameter(&"corteza", Color(0.46, 0.36, 0.26))
		return m)


func _material_copa(clave: StringName, color: Color, bulto: float) -> ShaderMaterial:
	return Recursos.obtener(clave, func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/copa.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		m.set_shader_parameter(&"color", color)
		m.set_shader_parameter(&"bulto", bulto)
		m.set_shader_parameter(&"alto_copa", Vector2(-0.8, 0.8))
		return m)


## Tramo de raíz o de rama: radio 1 abajo y algo menos arriba, alto 1 (se escala por copia). Eje Y, como pide el
## sombreador de la madera para pintar la corteza.
static func _malla_tramo() -> Mesh:
	var m := CylinderMesh.new()
	m.bottom_radius = 1.0
	m.top_radius = 0.78
	m.height = 1.0
	m.radial_segments = 6
	m.rings = 1
	return m


static func _malla_copa() -> Mesh:
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	m.radial_segments = 8
	m.rings = 5
	return m


static func _malla_hoja() -> Mesh:
	var m := SphereMesh.new()
	m.radius = 0.19
	m.height = 0.2
	m.radial_segments = 5
	m.rings = 2
	return m


static func _malla_losa() -> Mesh:
	var m := BoxMesh.new()
	m.size = Vector3(0.85, 0.09, 0.58)
	return m


## Un cubo de lado 1, que se escala por sillar (los sillares caídos y los parches de musgo).
static func _malla_sillar() -> Mesh:
	var m := BoxMesh.new()
	m.size = Vector3.ONE
	return m
