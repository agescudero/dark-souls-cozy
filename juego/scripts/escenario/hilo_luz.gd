class_name HiloLuz
extends Node3D
## El rayo fino de luz cobalto que une un cristal de la sala del sello con su mitad del sello (tutorial 04, ⑦–⑧; tarea t4-sala-sello).
## Por él viajan pulsos hacia la puerta, uno por segundo. `engordar()` lo hace más grueso (el cristal que queda tras romper el otro) y
## `recoger()` lo retrae hacia la puerta y lo borra. Solo se ve y suena: sin colisión ni capa. Los puntos son globales y se fijan con `unir()`.

signal recogido  ## terminó de recogerse (el nodo se borra justo después)

const GROSOR := 0.05  ## m
const RADIO_PULSO := 0.09  ## m
const PULSOS_POR_S := 1.0
const COLOR := Color("2A55FF")
const COLOR_PULSO := Color("8FB0FF")

var desde := Vector3.ZERO  ## extremo del cristal (global)
var hasta := Vector3.ZERO  ## extremo de la puerta (global)
var factor := 1.0  ## ×grosor
var recogiendose := false
var _recogido := 0.0  ## 0 = entero, 1 = recogido del todo
var _rayo: MeshInstance3D
var _pulso: MeshInstance3D
var _motas: CPUParticles3D  ## motas cobalto que suben a lo largo del hilo (t4-atmosfera)
var _t := 0.0
var _sonido: AudioStreamPlayer3D


func _ready() -> void:
	_rayo = MeshInstance3D.new()
	_rayo.name = "Rayo"
	_rayo.mesh = Recursos.obtener(&"hilo_luz_malla", func() -> Mesh:
		var c := CylinderMesh.new()
		c.top_radius = 0.5
		c.bottom_radius = 0.5
		c.height = 1.0
		c.radial_segments = 6
		c.rings = 1
		c.material = _material(COLOR)
		return c)
	_rayo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rayo)
	_pulso = MeshInstance3D.new()
	_pulso.name = "Pulso"
	_pulso.mesh = Recursos.obtener(&"hilo_luz_pulso", func() -> Mesh:
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 8
		s.rings = 4
		s.material = _material(COLOR_PULSO)
		return s)
	_pulso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pulso)
	_motas = _crear_motas()
	add_child(_motas)
	_sonido = Sonidos.reproducir_bucle(&"hilo_luz", self, 0.0, 12.0)
	top_level = true  # los puntos son globales
	_colocar()


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	return m


## Los dos extremos, en coordenadas globales.
func unir(cristal: Vector3, puerta: Vector3) -> void:
	desde = cristal
	hasta = puerta
	if is_inside_tree() and _rayo:
		_colocar()


## Más grueso (el cristal intensificado: ×1,5).
func engordar(f: float) -> void:
	factor = f
	_colocar()


## El extremo del cristal se retrae hacia la puerta en `segundos` s y el hilo se borra.
func recoger(segundos: float) -> void:
	if recogiendose:
		return
	recogiendose = true
	if _sonido and is_instance_valid(_sonido):
		_sonido.queue_free()
		_sonido = null
	Sonidos.reproducir(&"hilo_recoge", hasta)
	var t := create_tween()
	t.tween_property(self, "_recogido", 1.0, maxf(segundos, 0.01)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		recogido.emit()
		queue_free())


## Lo que queda visible del hilo, de su extremo del cristal al de la puerta (global).
func extremo_visible() -> Vector3:
	return desde.lerp(hasta, _recogido)


func _process(delta: float) -> void:
	_t += delta
	if recogiendose:
		_colocar()
	var fase := fposmod(_t * PULSOS_POR_S, 1.0)
	_pulso.global_position = extremo_visible().lerp(hasta, fase)
	_pulso.scale = Vector3.ONE * RADIO_PULSO * factor * sin(PI * fase)


func _colocar() -> void:
	var a := extremo_visible()
	var v := hasta - a
	var largo := v.length()
	if largo < 0.001:
		_rayo.visible = false
		return
	_rayo.visible = true
	var y := v / largo
	var x := y.cross(Vector3.UP if absf(y.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT).normalized()
	var b := Basis(x, y, x.cross(y))
	var g := GROSOR * factor
	_rayo.global_transform = Transform3D(b * Basis.from_scale(Vector3(g, largo, g)), a + v * 0.5)
	_motas.global_transform = Transform3D(b, a + v * 0.5)
	_motas.emission_box_extents = Vector3(0.12, largo * 0.5, 0.12)
	_motas.emitting = not recogiendose


## Las motas cobalto que suben junto al hilo: unas cuantas, lentas, que nacen a lo largo de él (`_colocar` las orienta).
func _crear_motas() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Motas"
	p.mesh = Recursos.obtener(&"hilo_luz_mota", func() -> Mesh:
		var s := SphereMesh.new()
		s.radius = 0.025
		s.height = 0.05
		s.radial_segments = 4
		s.rings = 2
		s.material = _material(COLOR_PULSO)
		return s)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = MapaSelloAtmosfera.MOTAS_HILO
	p.lifetime = 2.2
	p.preprocess = 2.2
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.12, 0.5, 0.12)
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.25
	p.gravity = Vector3(0, 0.1, 0)
	p.scale_amount_curve = Recursos.obtener(&"hilo_luz_mota_curva", func() -> Curve:
		var c := Curve.new()
		c.add_point(Vector2(0, 0))
		c.add_point(Vector2(0.25, 1))
		c.add_point(Vector2(1, 0))
		return c)
	return p
