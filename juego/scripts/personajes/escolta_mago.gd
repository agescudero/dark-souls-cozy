class_name EscoltaMago
extends Node
## Un escolta del mago negro, L4 o L5 (tarea t3-ritual-fase1): no se separa de él y solo pelea si el caballero se acerca
## a menos de `PlanEscolta.RADIO_PELEA` de él. Se apoya en lo que ya hace `Esqueleto`: su puesto es un punto que se
## mueve con el mago (`cambiar_puesto`) y su correa nace en el mago, con ese radio. Fuera de la correa vuelve andando
## a su puesto, a `vel_seguir` m/s. Las reglas, en `PlanEscolta`.

@export var vel_seguir := 2.4  ## m/s con los que sigue al mago

var escolta: Esqueleto
var mago: Node3D
var jugador: Node3D
var lado := 1.0  ## +1 = L4 (a la izquierda del caballero), −1 = L5
var activo := true


func configurar(e: Esqueleto, m: Node3D, j: Node3D, costado: float) -> void:
	escolta = e
	mago = m
	jugador = j
	lado = costado
	escolta.vel_regreso = vel_seguir
	escolta.correa = PlanEscolta.RADIO_PELEA
	escolta.vista = 20.0


func _physics_process(_delta: float) -> void:
	if not activo or not is_instance_valid(escolta) or not is_instance_valid(mago) or not is_instance_valid(jugador):
		return
	var m := Vector2(mago.global_position.x, mago.global_position.z)
	var c := Vector2(jugador.global_position.x, jugador.global_position.z)
	var p := PlanEscolta.punto(m, c, lado)
	escolta.cambiar_puesto(Vector3(p.x, mago.global_position.y, p.y))
	escolta.ancla_correa = mago.global_position
