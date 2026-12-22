class_name ReposoLejanos
extends Node
## Los enemigos lejanos, en reposo (tarea t5-tabas-vigia, §5.9 del nivel): a más de DORMIR m del caballero, sin proceso de
## física ni animación; se reactivan por debajo de DESPERTAR. Solo reactiva lo que él paró (un muerto ya hundido sigue
## como estaba) y no toca a un vigía a media carrera. Quien lo usa le da su lista.

const DORMIR := 40.0  ## m
const DESPERTAR := 38.0  ## m (histéresis: en la frontera no parpadea)

var enemigos: Array[Enemigo] = []
var _parados: Dictionary = {}  ## Enemigo → true: los que ha parado él


func en_reposo(e: Enemigo) -> bool:
	return _parados.has(e)


func _physics_process(_delta: float) -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Node3D
	if j == null:
		return
	for e in enemigos:
		if not is_instance_valid(e):
			continue
		var d := ((j.global_position - e.global_position) * Vector3(1, 0, 1)).length()
		var s := e as Esqueleto
		if d > DORMIR and not (s and s.vigia and s.vigia.manda()):
			if e.is_physics_processing():  # también si un reinicio lo ha vuelto a encender estando lejos
				e.set_physics_process(false)
				e.anim.activar(false)
				_parados[e] = true
		elif d < DESPERTAR and _parados.has(e):
			_parados.erase(e)
			e.set_physics_process(true)
			e.anim.activar(true)
