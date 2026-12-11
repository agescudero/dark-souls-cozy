class_name Carrera
extends RefCounted
## Componente del Jugador (como Fijador): correr manteniendo el botón de esquivar (tarea correr).
## Se corre si a la vez: el botón está mantenido (PulsacionEsquivar.mantenido), se pide movimiento, estado LIBRE, en el
## suelo y sin guardia. La velocidad es FACTOR_CARRERA × la del equipo (coraza 2,66 → 3,72 m/s; túnica 3,8 → 5,32).

const FACTOR_CARRERA := 1.4
const T_POLVO := 0.25  ## s entre nubecillas de polvo en los pies mientras corre

## Corre en este fotograma (lo leen el movimiento, el salto, la orientación y el piloto).
var corriendo := false
## s que lleva corriendo sin parar (la estocada en carrera pide un mínimo).
var t_corriendo := 0.0

var _j: Jugador
var _t_polvo := 0.0


func _init(jugador: Jugador) -> void:
	_j = jugador


## Velocidad de carrera con el equipo puesto.
func vel_carrera() -> float:
	return _j.vel_correr * FACTOR_CARRERA


## Se pide correr: botón mantenido y movimiento, en el suelo. El Jugador lo mira antes de decidir la guardia: si se
## pide correr con defender ya suelto, corta la bajada del escudo (tarea parry-esqueleto).
func pedida(dir: Vector3) -> bool:
	return _j.esquivar.mantenido and dir.length() > 0.2 and _j.is_on_floor()


## Lo llama el Jugador en su estado LIBRE, después de decidir la guardia y antes de moverse.
func actualizar(delta: float, dir: Vector3) -> void:
	corriendo = pedida(dir) and not _j.guardia_alta
	if not corriendo:
		parar()
		return
	t_corriendo += delta
	_t_polvo -= delta
	if _t_polvo <= 0.0:
		_t_polvo = T_POLVO
		Efectos.polvo(_j.get_parent(), _j.global_position + Vector3.UP * 0.05)


## Deja de correr (cualquier otro estado: atacar, rodar, recibir un golpe...).
func parar() -> void:
	corriendo = false
	t_corriendo = 0.0
	_t_polvo = 0.0


# --- Estocada en carrera ---------------------------------------------------------------------------------------
# Corriendo con espada desde hace t_min_carrera, atacar lanza una embestida: conserva la velocidad hasta el impacto,
# se desliza frenando hasta el fotograma ESTOCADA_PARADA y no se puede cancelar hasta ESTOCADA_CANCELABLE. No encadena
# con el combo. Golpe solo delante, con empuje y rompe_guardia (contra un escudo: sin daño, aturde y empuja).
# (Accede a ayudas internas del Jugador, como el ataque en caída: es su componente.)

const CLIP_ESTOCADA := &"ataque_carrera"
const ESTOCADA_IMPACTO := 6.0  ## fotogramas a 24 fps del clip «ataque_carrera»
const ESTOCADA_ACTIVO := Vector2(5.0, 8.0)
const ESTOCADA_PARADA := 10.0
const ESTOCADA_CANCELABLE := 16.0
const ESTOCADA_FIN := 20.0
const ESTOCADA_EMPUJE_M := 1.5
const ESTOCADA_DURACION_EMPUJE := 0.5
const ESTOCADA_FUERZA := 1.4  ## parada de impacto y sacudida al acertar, como el golpe 4 del combo
const ESTOCADA_ALTO := 0.4  ## m: altura del centro de la esfera de golpe

## s mínimos corriendo para que atacar sea estocada en carrera (antes, el golpe 1 del combo).
var t_min_carrera := 0.3

var _vel_estocada := 0.0
var _espadazo := false


func puede_estocada() -> bool:
	return corriendo and t_corriendo >= t_min_carrera and _j.equipo.arma == Equipo.ESPADA and not _j.guardia_alta


func empezar_estocada() -> void:
	_vel_estocada = maxf(Vector2(_j.velocity.x, _j.velocity.z).length(), vel_carrera())
	parar()
	_espadazo = false
	_j._golpeados.clear()
	_j._t_buffer_ataque = 0.0
	_j.anim.poner(CLIP_ESTOCADA, 0.0, 0.06)


## Lo llama el Jugador en su estado ESTOCADA. Devuelve true cuando la estocada ha terminado (vuelve a LIBRE).
func estado_estocada(dir: Vector3) -> bool:
	var f := _j.t_estado * Jugador.FPS
	# Embestida: la velocidad de carrera hasta el impacto y desde ahí frena hasta pararse en ESTOCADA_PARADA.
	var v := _vel_estocada * clampf((ESTOCADA_PARADA - f) / (ESTOCADA_PARADA - ESTOCADA_IMPACTO), 0.0, 1.0)
	var hv := _j._frente() * v
	_j.velocity.x = hv.x
	_j.velocity.z = hv.z
	if not _espadazo and f >= ESTOCADA_IMPACTO - 2.0:
		_espadazo = true
		Sonidos.reproducir(&"espadazo", _j.global_position)
	if f >= ESTOCADA_ACTIVO.x and f <= ESTOCADA_ACTIVO.y:
		var r := Medidas.radio(1)
		var centro := _j.global_position + _j.frente_visual() * r + Vector3.UP * ESTOCADA_ALTO
		_j._aplicar_golpe(golpe_estocada(), Golpe.golpeables_en(_j.get_world_3d(), centro, r))
	if f < ESTOCADA_CANCELABLE:
		_j._t_buffer_ataque = 0.0  # no encadena: atacar durante la estocada no deja nada en el búfer
		return false
	if _j.is_on_floor() and _j._t_buffer_rodar > 0.0:
		_j._empezar_rodar(dir)
	elif _j.is_on_floor() and _j._t_buffer_salto > 0.0:
		_j._saltar()
	elif dir.length() > 0.2 or Input.is_action_pressed(&"defender") or f >= ESTOCADA_FIN:
		_j.anim.soltar(0.2)
		return true
	return false


func golpe_estocada() -> Golpe:
	var g := _j._golpe_espada(ESTOCADA_FUERZA, 1)
	g.empuje_m = ESTOCADA_EMPUJE_M
	g.duracion_empuje = ESTOCADA_DURACION_EMPUJE
	g.rompe_guardia = true
	return g
