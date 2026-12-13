class_name Figurante
extends StaticBody3D
## Personaje de exhibición que no se mueve del sitio: respira en bucle («reposo») y nada más. Para modelos sin clips de
## marcha (los Rumes mujer y artesano), que Deambulante y Animador sí necesitan. Como los deambulantes, va en la capa
## NEUTRALES, el caballero choca con él y no recibe golpes ni se puede fijar. Mira hacia donde se gire el nodo.

const CLIP := &"reposo"

@onready var _animador: AnimationPlayer = $Modelo.find_children("*", "AnimationPlayer", true, false)[0]


func _ready() -> void:
	collision_layer = Capas.NEUTRALES
	collision_mask = 0
	_animador.get_animation(CLIP).loop_mode = Animation.LOOP_LINEAR  # (los .glb no traen el bucle)
	_animador.play(CLIP)
	_animador.seek(randf() * _animador.current_animation_length)  # cada uno respira a su aire
