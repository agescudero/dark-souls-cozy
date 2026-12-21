class_name GuionJugador
extends RefCounted
## Componente del Jugador (como Fijador y Carrera): lo que hace el caballero cuando un guion del nivel le quita el control
## (estado GUION): tenderse, levantarse del suelo y andar solo hasta un punto. Tomar y devolver el control siguen en el
## Jugador (tocan sus búferes de entrada y su estado); aquí solo va lo que pasa mientras tanto.

const FOTOGRAMA_TENDIDO := 39.0  ## último fotograma de «caer_bocabajo»: tendido bocabajo

## Se está levantando (el clip va hacia atrás).
var levantando := false

var _j: Jugador
var _ritmo := 0.8
var _destino := Vector3.INF  ## a dónde anda solo (INF = a ninguna parte)
var _velocidad := 0.0  ## m/s a los que anda solo (0 = su paso de caminar)


func _init(jugador: Jugador) -> void:
	_j = jugador


## Olvida lo que estuviera haciendo (al tomar o devolver el control).
func soltar() -> void:
	levantando = false
	_destino = Vector3.INF
	_velocidad = 0.0


## Tendido bocabajo, inmóvil (pose final de «caer_bocabajo»), hasta levantarse().
func tumbar() -> void:
	_j.tomar_control()
	_j.anim.poner(&"caer_bocabajo", FOTOGRAMA_TENDIDO, 0.0)
	_j.anim.ritmo_accion = 0.0


func esta_tendido() -> bool:
	return not _j.con_control() and _j.anim.accion == &"caer_bocabajo"


## Se levanta: «caer_bocabajo» al revés, del último fotograma al primero, a «ritmo» (0,8 → 2,1 s; aún no hay un clip
## propio de levantarse). Al terminar devuelve el control y el Jugador emite «levantado».
func levantarse(ritmo := 0.8) -> void:
	if not esta_tendido():
		return
	levantando = true
	_ritmo = ritmo
	_j.t_estado = 0.0


## Anda solo hasta «p» (sin control; el guion se lo devuelve después). Al llegar se queda quieto en reposo. «velocidad» > 0
## sustituye al paso de caminar (m/s).
func caminar_a(p: Vector3, velocidad := 0.0) -> void:
	if _j.con_control():
		_j.tomar_control()
	_destino = p
	_velocidad = velocidad


func en_destino() -> bool:
	return _destino == Vector3.INF


## Cada fotograma en estado GUION. Devuelve true si se mueve solo (entonces el Jugador no frena).
func actualizar(delta: float) -> bool:
	if _destino != Vector3.INF:
		var d := (_destino - _j.global_position) * Vector3(1, 0, 1)
		if d.length() < 0.08:
			_destino = Vector3.INF
		else:
			_j.orientar(d)
			var hv := Vector3(_j.velocity.x, 0, _j.velocity.z).move_toward(
					d.normalized() * minf(_velocidad if _velocidad > 0.0 else _j.vel_caminar, d.length() * 3.0), _j.acel_suelo * delta)
			_j.velocity.x = hv.x
			_j.velocity.z = hv.z
			return true
	return false


## Tras frenar: lleva el clip hacia atrás si se está levantando. Devuelve true al terminar de levantarse.
func avanzar_levantarse() -> bool:
	if not levantando:
		return false
	var f := FOTOGRAMA_TENDIDO - _j.t_estado * Jugador.FPS * _ritmo
	_j.anim.buscar(maxf(f, 0.0))  # cada fotograma se lleva el clip a mano hacia atrás
	_j.anim.ritmo_accion = 0.0
	return f <= 0.0
