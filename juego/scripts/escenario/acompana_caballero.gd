class_name AcompanaCaballero
extends Node3D
## Lo que va con el caballero por todo el nivel aunque lo monte un tramo (su luz de luna y el viento del campamento):
## cuelga del nivel y no del tramo, que se duerme al quedar lejos (ActivacionTramos).

var luna: SpotLight3D
var altura_luna := 14.0  ## m desde donde cae la luz
var viento: Node3D
var _jugador: Node3D


func _process(_delta: float) -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Node3D
		return
	if viento:
		viento.global_position = _jugador.global_position + Vector3.UP * 3.0
	if luna:
		# Desde el noroeste y arriba, apuntando a los pies: la sombra del caballero cae hacia el sureste, como la luna.
		luna.global_position = _jugador.global_position + Vector3(-0.45, 1.0, -0.45).normalized() * altura_luna
		luna.look_at(_jugador.global_position, Vector3.FORWARD)
