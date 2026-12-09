class_name BrilloUsable
extends Node
## «Lo que brilla se puede usar»: un destello emisivo cada «periodo» segundos sobre todas las mallas del nodo padre
## (las armas del cuerpo de ②, el pergamino de ⑦...). Es el lenguaje visual del juego para lo que se puede coger o
## leer: las armas rotas del decorado no brillan.
## Se pone como hijo del objeto; al borrar el objeto se borra con él.

@export var periodo := 2.5  ## s entre destellos
@export var color := Color(1.0, 0.95, 0.8)
@export var intensidad := 1.6  ## energía de la emisión en el pico

var _mat: StandardMaterial3D
var _t := 0.0


func _ready() -> void:
	_mat = StandardMaterial3D.new()
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat.albedo_color = Color(color, 0.0)
	for n: Node in get_parent().find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_overlay = _mat


func _process(delta: float) -> void:
	_t = fmod(_t + delta, periodo)
	# Pico corto (0,5 s) al principio de cada periodo: sube rápido y se apaga despacio.
	var k := 0.0
	if _t < 0.12:
		k = _t / 0.12
	elif _t < 0.6:
		k = 1.0 - (_t - 0.12) / 0.48
	_mat.albedo_color = Color(color * intensidad, k * 0.55)


## Cuánto brilla ahora (0..1). Lo usan las pruebas.
func brillo() -> float:
	return _mat.albedo_color.a / 0.55 if _mat else 0.0
