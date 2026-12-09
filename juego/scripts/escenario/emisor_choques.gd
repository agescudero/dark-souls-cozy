class_name EmisorChoques
extends Node3D
## Choques metálicos de la pelea de las ruinas (tutorial ⑪): suenan cada 0,6–1,4 s desde donde pelean el aliado y el
## esqueleto A, más fuerte según se acerca el caballero, y nada a más de «distancia_max» m. Guían hacia el siguiente
## evento antes de verlo. Avisa «adelanto» s antes de cada choque (señal «va_a_chocar») para que el esqueleto alce
## la espada a tiempo y el golpe en el escudo coincida con el sonido.
## Se pausa durante la cinemática (que pone sus propios golpes) y se apaga para siempre al morir el aliado.

signal va_a_chocar  ## dentro de «adelanto» s sonará un choque
signal choque  ## acaba de sonar

@export var intervalo := Vector2(0.6, 1.4)  ## s entre choques (mín, máx)
@export var distancia_max := 40.0  ## m: más lejos no se oye (el SPEC decía 45 con el emisor en (88, 21); con la pelea
## en el centro de la plaza, a 45 m ya llegaba al claro, a 43,5 m)
@export var adelanto := 0.0  ## s de aviso antes de cada choque

var activo := true
var apagado := false
var choques := 0  ## cuántos han sonado (con el caballero lo bastante cerca o no)
var _t := 0.0
var _aviso_dado := false


func _ready() -> void:
	_t = randf_range(intervalo.x, intervalo.y)


func _physics_process(delta: float) -> void:
	if not activo or apagado:
		return
	_t -= delta
	if not _aviso_dado and _t <= adelanto:
		_aviso_dado = true
		va_a_chocar.emit()
	if _t <= 0.0:
		_sonar()
		_t = randf_range(maxf(intervalo.x, adelanto + 0.05), maxf(intervalo.y, adelanto + 0.1))
		_aviso_dado = false


func _sonar() -> void:
	choques += 1
	choque.emit()
	var oyente := get_tree().get_first_node_in_group(&"jugador") as Node3D
	if oyente and oyente.global_position.distance_to(global_position) <= distancia_max:
		Sonidos.reproducir(&"bloqueo_espada", global_position)


## ¿Se oiría desde «p»?
func audible_desde(p: Vector3) -> bool:
	return activo and not apagado and p.distance_to(global_position) <= distancia_max


func pausar(si: bool) -> void:
	activo = not si
	_aviso_dado = false
	_t = randf_range(intervalo.x, intervalo.y)


func apagar() -> void:
	apagado = true
