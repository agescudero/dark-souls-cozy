class_name Puesto
extends Node3D
## Un sitio del poblado donde un aldeano hace algo (tajo, fragua, banco...). Es un marcador del escenario: su posición
## y su orientación son las de quien lo usa (el aldeano se coloca aquí y mira hacia -Z local). Lo reparte `VidaAldea`.

@export var tipo: StringName = &"banco"  ## tajo, huerto, horno, fragua, estanque, corral, banco, mesa, mercadillo, guardia, plaza, corro
@export var aforo := 1  ## cuántos aldeanos a la vez


func _ready() -> void:
	add_to_group(&"puestos")


## Dónde se coloca quien lo usa (suelo) y hacia dónde mira.
func punto_de_uso() -> Vector3:
	return global_position


func direccion_de_uso() -> Vector3:
	return -global_transform.basis.z
