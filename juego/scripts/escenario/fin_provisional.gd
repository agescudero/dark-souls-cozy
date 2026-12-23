class_name FinProvisional
extends Node3D
## Hasta donde llega hoy el recorrido: al pisar la línea a–b (en locales del nodo que lo contiene), «Continuará…», fundido
## y se carga la demo (la esperanza y el oro viajan en EstadoJuego). Es una de las excepciones admitidas a la norma de
## mundo continuo, y temporal: la línea se mueve según crezca el tutorial (hoy, ⑩ del tramo 3, tras la cámara de la llama).

@export var a := Vector2.ZERO
@export var b := Vector2.ZERO
@export var distancia := 0.8  ## m a la línea a los que salta
@export var t_continuara := 3.0
@export var t_fundido := 1.0
@export var escena_siguiente := "res://escenas/demo.tscn"

var puerta: PuertaDrazga  ## si la hay, no salta hasta que esté abierta del todo
var permitido := Callable()  ## opcional, `() -> bool`: si da falso, no salta (la salida de la cámara de la llama, hasta que se apaguen los sellos)
var antes := Callable()  ## opcional, `(jugador: Jugador) -> void`: se espera antes del «Continuará…» (el remate del tramo 5)
var cruzado := false


func _physics_process(_delta: float) -> void:
	if cruzado or (puerta and not puerta.esta_abierta):
		return
	if permitido.is_valid() and not (permitido.call() as bool):
		return
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not jugador or not jugador.con_control():
		return
	var local := to_local(jugador.global_position)
	var p := Vector2(local.x, local.z)
	if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= distancia:
		_fin(jugador)


func _fin(jugador: Jugador) -> void:
	cruzado = true
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	jugador.tomar_control()
	interfaz.menu_bloqueado = true
	Efectos.poner_escala(1.0)
	if antes.is_valid():
		await antes.call(jugador)
	interfaz.mostrar_aviso(tr(&"fin_seccion"), t_continuara)
	var espera := create_tween()  # del nodo: se congela con la pausa y muere con él
	espera.tween_interval(t_continuara)
	await espera.finished
	await interfaz.fundido(1.0, t_fundido)
	get_tree().change_scene_to_file(escena_siguiente)
