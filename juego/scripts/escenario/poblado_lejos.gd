class_name PobladoLejos
extends Node3D
## El poblado que se acerca (tarea t5-atmosfera, tutorial 05 §6): junto a cada mirador, una hondonada fuera de lo pisable
## (el rebaje es del terreno: MapaDescensoAtmosfera.hundido) con un fondo oscuro, luces cálidas que titilan y, en las dos
## últimas, tejados; la cuarta, además, con humo. Cada vez más luces y más grandes. Sin colisión. Hija de TramoDescenso
## (sus coordenadas); tipa a su padre como Tramo, nunca TramoDescenso (ciclo entre scripts).

const HALO := 3.0  ## el cuadrado de cada luz mide tantas veces su punto: lo demás es resplandor
const PARED := Color("4a3f36")
const TEJA := Color("6a3f30")
const HUMO := Color(0.3, 0.33, 0.4)

var luces: Array[MultiMeshInstance3D] = []  ## una por hondonada
var puntos: Array[PackedVector3Array] = []  ## dónde está cada luz (sin pantalla, el MultiMesh no lo recuerda)
var casas := 0
var _tramo: Tramo
var _azar := RandomNumberGenerator.new()


func _ready() -> void:
	_tramo = get_parent() as Tramo
	_azar.seed = 31
	for i in MapaDescensoAtmosfera.POBLADO.size():
		_hondonada(i, MapaDescensoAtmosfera.POBLADO[i])


func _hondonada(i: int, d: Array) -> void:
	var centro: Vector2 = d[1]
	var radio: float = d[2]
	var cuantas: int = d[4]
	var tam: float = d[5]
	_fondo(i, centro, radio)
	var sitios: Array[Vector3] = []
	# Primero las ventanas de las casas (en el hastial, que mira a la cámara); el resto, faroles sueltos.
	for k in int(d[6]):
		var p := _sitio(centro, radio * 0.75, k, int(d[6]))
		var ancho := _azar.randf_range(0.7, 1.1) * (0.8 + radio * 0.08)
		var base := Vector3(p.x, _tramo.altura(p), p.y)
		var giro := Basis(Vector3.UP, PI * 0.25 + _azar.randf_range(-0.3, 0.3))  # el frente (+z), hacia la cámara
		_casa(base, ancho, giro, k < int(d[7]))
		for lado: float in [-0.24, 0.24]:
			if sitios.size() < cuantas:
				sitios.append(base + giro * Vector3(ancho * lado, ancho * 0.3, ancho * 0.46))
	var faroles := cuantas - sitios.size()
	for k in faroles:
		var p := _sitio(centro, radio * 0.95, k, faroles)
		sitios.append(Vector3(p.x, _tramo.altura(p) + _azar.randf_range(0.2, 0.7), p.y))
	_encender(i, sitios, tam)
	var resplandor := OmniLight3D.new()
	resplandor.name = "Resplandor%d" % (i + 1)
	resplandor.light_color = MapaDescensoAtmosfera.COLORES_POBLADO[0]
	resplandor.light_energy = 0.5
	resplandor.omni_range = radio * 1.3
	resplandor.position = Vector3(centro.x, _tramo.altura(centro) + 1.4, centro.y)
	add_child(resplandor)


## Repartidos en espiral (girasol) con algo de desorden: llenan el círculo sin amontonarse.
func _sitio(centro: Vector2, radio: float, k: int, de: int) -> Vector2:
	var r := radio * sqrt((k + 0.5) / de) * _azar.randf_range(0.85, 1.05)
	return centro + Vector2.from_angle(k * 2.4 + _azar.randf_range(-0.3, 0.3)) * r


func _encender(i: int, sitios: Array[Vector3], tam: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mm.mesh = q
	mm.instance_count = sitios.size()
	for k in sitios.size():
		var t := tam * HALO * _azar.randf_range(0.85, 1.15)
		mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ONE * t), sitios[k]))
		mm.set_instance_color(k, MapaDescensoAtmosfera.COLORES_POBLADO[_azar.randi() % 3])
		mm.set_instance_custom_data(k, Color(_azar.randf(), 0, 0))
	var nodo := MultiMeshInstance3D.new()
	nodo.name = "Luces%d" % (i + 1)
	nodo.multimesh = mm
	nodo.material_override = Recursos.obtener(&"farol_lejano", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/farol_lejano.gdshader")
		return m)
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)
	luces.append(nodo)
	puntos.append(PackedVector3Array(sitios))


## La oscuridad del fondo: un disco que se deshace por el borde, pegado al terreno.
func _fondo(i: int, centro: Vector2, radio: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	const LADOS := 24
	var anillos := [[0.0, 0.8], [0.7, 0.75], [1.25, 0.0]]
	for a in anillos.size() - 1:
		for k in LADOS:
			for v: Array in [[a, k], [a + 1, k + 1], [a + 1, k], [a, k], [a, k + 1], [a + 1, k + 1]]:
				var p: Vector2 = centro + Vector2.from_angle(TAU * float(v[1]) / LADOS) * radio * float(anillos[v[0]][0])
				st.set_color(Color(0.008, 0.01, 0.02, anillos[v[0]][1]))
				st.add_vertex(Vector3(p.x, _tramo.altura(p) + 0.06, p.y))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.name = "Fondo%d" % (i + 1)
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Una casa vista desde lejos: el cuerpo y un tejado a dos aguas.
func _casa(base: Vector3, ancho: float, giro: Basis, con_humo: bool) -> void:
	casas += 1
	var alto := ancho * 0.6
	var cuerpo := BoxMesh.new()
	cuerpo.size = Vector3(ancho, alto, ancho * 0.8)
	_pieza(cuerpo, PARED, Transform3D(giro, base + Vector3.UP * alto * 0.5))
	var tejado := PrismMesh.new()
	tejado.size = Vector3(ancho * 1.25, alto * 0.8, ancho * 1.05)
	_pieza(tejado, TEJA, Transform3D(giro, base + Vector3.UP * (alto + alto * 0.4)))
	if not con_humo:
		return
	var humo := CPUParticles3D.new()
	humo.name = "Humo"
	humo.mesh = Recursos.obtener(&"atm_humo_lejano", Atmosfera.quad.bind(0.7, HUMO, 0.0, 0.22))
	humo.amount = 7
	humo.lifetime = 5.0
	humo.preprocess = 5.0
	humo.direction = Vector3(0.3, 1, -0.3)
	humo.spread = 10.0
	humo.initial_velocity_min = 0.25
	humo.initial_velocity_max = 0.4
	humo.gravity = Vector3.ZERO
	humo.scale_amount_min = 0.6
	humo.scale_amount_max = 1.4
	humo.position = base + Vector3(ancho * 0.2, alto * 2.0, 0)
	add_child(humo)


func _pieza(malla: Mesh, color: Color, donde: Transform3D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Casa"
	mi.mesh = malla
	mi.material_override = Recursos.obtener("poblado_lejos_" + color.to_html(), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 1.0
		m.emission_enabled = true  # de lejos y sin luna, la silueta se perdería en el fondo
		m.emission = color
		m.emission_energy_multiplier = 0.12
		return m)
	mi.transform = donde
	add_child(mi)
