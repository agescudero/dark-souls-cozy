class_name OndaCristal
extends Node3D
## La onda del estallido del cristal de la pila (tutorial 04, ③; tarea t3-cristal-pila): un anillo de luz cobalto que corre por el suelo desde
## la pila a `velocidad` m/s y se desvanece en los últimos metros. Solo se ve: no tiene colisión ni capa. Quien lo lanza (`CristalPila`)
## calcula cuándo le toca a cada sello con la misma velocidad.

const COLOR := Color("8FB0FF")  ## arista del cristal: nada blanco

var velocidad := 8.0  ## m/s
var radio_maximo := 12.0  ## m: donde acaba
var radio := 0.0  ## m ahora (lo lee el piloto)

var _anillo: MeshInstance3D


func _ready() -> void:
	_anillo = MeshInstance3D.new()
	_anillo.name = "Anillo"
	_anillo.mesh = Recursos.obtener(&"onda_cristal_malla", func() -> TorusMesh:
		var t := TorusMesh.new()  # anillo de radio 1 m y 3 cm de grosor: se escala en planta, así que el grosor crece con el radio
		t.inner_radius = 0.97
		t.outer_radius = 1.03
		t.rings = 48
		t.ring_segments = 6
		return t)
	_anillo.material_override = Recursos.obtener(&"onda_cristal_material", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(COLOR, 0.85)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m)
	_anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anillo.scale = Vector3(0.01, 0.06, 0.01)
	add_child(_anillo)


func _process(delta: float) -> void:
	radio += velocidad * delta
	if radio >= radio_maximo:
		queue_free()
		return
	_anillo.scale = Vector3(radio, 0.06, radio)
	_anillo.transparency = clampf((radio - (radio_maximo - 3.0)) / 3.0, 0.0, 1.0)  # se apaga en los últimos 3 m
