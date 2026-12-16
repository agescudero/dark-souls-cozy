class_name SombraFoso
extends MeshInstance3D
## Oscuridad sobre la sala del foso mientras el caballero no ha entrado (tarea t2-sala-foso): desde la llegada no se ve
## qué aguarda. Un muro más alto no sirve: la cámara está de este lado y taparía al caballero, no a los magos.
## Lo crea SecuenciaFoso y lo levanta al empezar la cinemática. Las cajas van en coordenadas locales del tramo.

## El norte (galería de los magos y foso), desde la cara interior del muro oeste.
const NORTE := AABB(Vector3(103.95, -14, 7.4), Vector3(17.05, 28, 13.1))
## La plataforma (K y columnas), que empieza pasada la línea de la cinemática: en la puerta, el caballero sigue a la luz.
const PLATAFORMA := AABB(Vector3(105.8, -14, 19.4), Vector3(15.2, 28, 15.2))
const BORDE := 0.6  ## m en los que la oscuridad entra de 0 a 1, hacia dentro de cada caja

var fuerza := 1.0
var levantandose := false
var _mat: ShaderMaterial


func _ready() -> void:
	name = "SombraFoso"
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://arte/shaders/sombra_foso.gdshader")
	_mat.render_priority = Material.RENDER_PRIORITY_MAX
	var origen := (get_parent() as Node3D).global_position
	_mat.set_shader_parameter(&"caja_a_min", origen + NORTE.position)
	_mat.set_shader_parameter(&"caja_a_max", origen + NORTE.end)
	_mat.set_shader_parameter(&"caja_b_min", origen + PLATAFORMA.position)
	_mat.set_shader_parameter(&"caja_b_max", origen + PLATAFORMA.end)
	_mat.set_shader_parameter(&"borde", BORDE)
	material_override = _mat


## La quita en «duracion» s y se borra.
func levantar(duracion: float) -> void:
	if levantandose:
		return
	levantandose = true
	var t := create_tween()
	t.tween_method(_poner, fuerza, 0.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(queue_free)


func _poner(valor: float) -> void:
	fuerza = valor
	_mat.set_shader_parameter(&"fuerza", valor)


## Cuánta oscuridad (0–1) cae sobre un punto, en coordenadas locales del tramo. La misma cuenta que el sombreador.
static func oscuridad_en(p: Vector3) -> float:
	return maxf(_dentro(p, NORTE), _dentro(p, PLATAFORMA))


static func _dentro(p: Vector3, caja: AABB) -> float:
	var a := p - caja.position
	var b := caja.end - p
	var d := minf(minf(minf(a.x, b.x), minf(a.y, b.y)), minf(a.z, b.z))
	return smoothstep(0.0, BORDE, d)
