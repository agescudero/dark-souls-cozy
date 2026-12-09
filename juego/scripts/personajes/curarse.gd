class_name Curarse
extends RefCounted
## Componente del Jugador (como Carrera): curarse con Y (F en teclado) gastando esperanza (tarea
## curar-tutorial-esperanza-menus). Las reglas (cuánto cura, cuánto cuesta, cuándo se puede) están en Curacion.
##
## Es un gesto breve (clip «curar», 17 fotogramas a 24 fps ≈ 0,7 s) que deja al caballero expuesto: anda al 30 % y no
## ataca, ni rueda, ni salta, ni corre, ni alza la guardia hasta el final. La cura surte efecto en el fotograma EFECTO:
## si antes le golpean (pasa a HERIDO), muere o una escena le quita el control, el gesto se corta sin curar y sin gastar
## esperanza. Con la vida llena o sin esperanza no hay gesto: solo un «toc» (y, sin esperanza, el contador parpadea).
## (Accede a ayudas internas del Jugador, como Carrera: es su componente.)

const CLIP := &"curar"
const EFECTO := 8.0  ## fotograma del clip en que sube la vida y se gasta la esperanza
const FIN := 17.0
const FACTOR_VEL := 0.3  ## de la velocidad del equipo, andando durante el gesto

var _j: Jugador
var _curado := false  ## el gesto en curso ya ha curado


func _init(jugador: Jugador) -> void:
	_j = jugador


## Lo llama Interfaz al pulsar «curar» (si no había nada con lo que interactuar). Devuelve true si empieza el gesto.
func intentar() -> bool:
	if _j.estado != Jugador.Estado.LIBRE or not _j.is_on_floor() or _j._t_sin_entrada > 0.0:
		return false  # ocupado (atacando, rodando, en el aire...) o recién cerrado un menú: Y no hace nada
	match Curacion.motivo(_j.vida, _j.vida_max(), EstadoJuego.esperanza):
		Curacion.Motivo.PUEDE:
			_empezar()
			return true
		Curacion.Motivo.SIN_ESPERANZA:
			Sonidos.reproducir(&"curar_no", _j.global_position)
			_j.curar_sin_esperanza.emit()
		Curacion.Motivo.VIDA_LLENA:
			Sonidos.reproducir(&"curar_no", _j.global_position)
	return false


func _empezar() -> void:
	_j._cambiar(Jugador.Estado.CURAR)
	_j.carrera.parar()
	_curado = false
	_j.anim.poner(CLIP, 0.0, 0.08)


## Estado CURAR del Jugador. Devuelve true cuando el gesto acaba (vuelve a LIBRE).
func estado_curar(delta: float, dir: Vector3) -> bool:
	var f := _j.t_estado * Jugador.FPS
	# Nada se acumula en los búferes: al acabar no sale un ataque o una voltereta pulsados durante el gesto.
	_j._t_buffer_ataque = 0.0
	_j._t_buffer_rodar = 0.0
	_j._t_buffer_salto = 0.0
	var vel_obj := dir * _j.vel_correr * FACTOR_VEL
	var hv := Vector3(_j.velocity.x, 0.0, _j.velocity.z)
	var acel := _j.acel_suelo if vel_obj.length() >= hv.length() else _j.frenada_suelo
	hv = hv.move_toward(vel_obj, acel * delta)
	_j.velocity.x = hv.x
	_j.velocity.z = hv.z
	if _j.fijado:
		_j._mirar_fijado()
	elif dir.length() > 0.1:
		_j.orientar(dir)
	if not _curado and f >= EFECTO:
		_curado = true
		_curar()
	if f >= FIN:
		_j.anim.soltar(0.15)
		return true
	return false


func _curar() -> void:
	if Curacion.motivo(_j.vida, _j.vida_max(), EstadoJuego.esperanza) != Curacion.Motivo.PUEDE \
			or not EstadoJuego.gastar_esperanza(Curacion.COSTE):
		return
	_j.vida = Curacion.vida_tras_curar(_j.vida, _j.vida_max())
	_j.vida_cambiada.emit(_j.vida, _j.vida_max())
	Efectos.luz_esperanza(_j)
	Sonidos.reproducir(&"curar", _j.global_position)
	Input.start_joy_vibration(0, 0.2, 0.3, 0.2)  # vibración suave (si hay mando)
