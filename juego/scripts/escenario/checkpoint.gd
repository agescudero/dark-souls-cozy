class_name Checkpoint
extends Node3D
## Punto de reaparición (tutorial F5): invisible; al pasar el caballero a menos de «radio», guarda en EstadoJuego su
## posición y su giro (el caballero reaparecerá aquí, mirando hacia el frente del nodo, +Z local). Se mide por distancia,
## como Interactuable y LlamaEsperanza, sin Area3D: el radio es exacto.
## Los checkpoints van en orden: uno anterior al último guardado no lo sustituye (volver atrás no te hace perderlo).

@export var orden := 1
@export var radio := 3.0  ## m

var _jugador: Jugador


func _physics_process(_delta: float) -> void:
	if not _jugador:
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		if not _jugador:
			return
	if (EstadoJuego.checkpoint_en(_escena()) and EstadoJuego.checkpoint_orden >= orden) or not _jugador.esta_vivo():
		return
	var d := (_jugador.global_position - global_position) * Vector3(1, 0, 1)
	if d.length() <= radio:
		EstadoJuego.guardar_checkpoint(global_transform, orden, _escena())


## ¿Es este el checkpoint donde se reaparecerá?
func activo() -> bool:
	return EstadoJuego.checkpoint_en(_escena()) and EstadoJuego.checkpoint_orden == orden


func _escena() -> String:
	var actual := get_tree().current_scene
	return actual.scene_file_path if actual else ""
