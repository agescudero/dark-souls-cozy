class_name LuzConjuro
extends OmniLight3D
## La luz violeta de un mago del foso (tarea t2-atmosfera): sube mientras carga un conjuro, también el de guion de la
## cinemática, y se apaga en cuanto lo suelta, se le corta o muere. Componente: va colgado de su EsqueletoMago y solo le
## pregunta si está conjurando. Sin sombra.

const COLOR := Color("9a6bff")

@export var energia := 1.2
@export var alcance := 3.5  ## m
@export var t_subir := 0.5  ## s de 0 a «energia»
@export var t_apagar := 0.3  ## s de «energia» a 0


func _ready() -> void:
	name = "LuzConjuro"
	light_color = COLOR
	light_energy = 0.0
	omni_range = alcance
	shadow_enabled = false
	position.y = 0.8
	visible = false


func _process(delta: float) -> void:
	var mago := get_parent() as EsqueletoMago
	var carga := mago.conjurando()
	light_energy = move_toward(light_energy, energia if carga else 0.0, energia / (t_subir if carga else t_apagar) * delta)
	visible = light_energy > 0.0
