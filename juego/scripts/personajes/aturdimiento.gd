class_name Aturdimiento
extends RefCounted
## Componente del Jugador (como Curarse): el caballero aturdido (tarea mejora-esqueletos). Lo provoca el parry de un
## esqueleto con escudo al que se golpea de frente mientras prepara su tajo (ver Esqueleto.recibir_golpe).
##
## Durante los segundos que dure: sin control (ni moverse, ni atacar, ni rodar, ni saltar, ni defender, ni curarse) y
## sin guardar en el búfer lo que se pulse; guardia baja; retrocede ATRAS_M en ATRAS_S; clip «recibir_dano» congelado a
## los CONGELAR s en la pose de tambaleo, con estrellas sobre la cabeza (las de los enemigos). Un golpe lo termina (pasa
## a HERIDO, como cualquier golpe sin guardia). Al acabar sin golpe vuelve a LIBRE.
## (Accede a ayudas internas del Jugador, como Curarse: es su componente.)

const ATRAS_M := 0.3  ## m de retroceso, alejándose de quien le aturde
const ATRAS_S := 0.3  ## s que tarda en recorrerlos
const CONGELAR := 0.25  ## s del clip «recibir_dano» en que se queda congelado
const ALTURA_ESTRELLAS := 1.0  ## m sobre los pies (justo encima del yelmo: más alto, en la vista isométrica parecían del de detrás)

var _j: Jugador
var _estrellas: Node3D
var _segundos := 0.0


func _init(jugador: Jugador) -> void:
	_j = jugador
	_estrellas = Efectos.estrellas(jugador, ALTURA_ESTRELLAS)


## Aturde «segundos» s desde «origen» (quien le aturde). Muerto, en un guion o reapareciendo no hace nada.
func empezar(origen: Vector3, segundos: float) -> void:
	if _j.estado in [Jugador.Estado.MUERTO, Jugador.Estado.BLOQUEADO, Jugador.Estado.GUION]:
		return
	_j._cambiar(Jugador.Estado.ATURDIDO)  # baja la guardia y corta lo que estuviera haciendo
	_segundos = segundos
	_j._t_parry = 0.0
	_j._invulnerable_rodar = false
	_j.carrera.parar()
	_j._empuje = Vector3.ZERO
	_j.empujar(-_j.direccion_hacia(origen), ATRAS_M, ATRAS_S)
	_j.anim.poner(&"recibir_dano", 0.0, 0.05)
	_estrellas.visible = true
	Sonidos.reproducir(&"aturdido", _j.global_position)


## Estado ATURDIDO del Jugador. Devuelve true cuando se le pasa (vuelve a LIBRE).
func estado_aturdido(delta: float) -> bool:
	_descartar_entrada()
	_j._aplicar_empuje(delta)  # solo el retroceso: no anda
	if _j.t_estado >= CONGELAR:
		_j.anim.ritmo_accion = 0.0  # congelado en el tambaleo
	if _j.t_estado < _segundos:
		return false
	_j.anim.soltar(0.2)  # devuelve también el ritmo a 1
	return true


## Cada fotograma: las estrellas solo se ven aturdido (un golpe, morir o reaparecer las apagan solas) y giran.
func actualizar(delta: float) -> void:
	var aturdido := _j.estado == Jugador.Estado.ATURDIDO
	_estrellas.visible = aturdido
	if aturdido:
		_estrellas.rotate_y(delta * 4.0)


func aturdido() -> bool:
	return _j.estado == Jugador.Estado.ATURDIDO


## Lo pulsado durante el aturdimiento no cuenta: ni sale al acabar (búfer) ni alza el escudo en «defensa perfecta» si
## se mantiene defender (el reloj de la guardia se da por viejo).
func _descartar_entrada() -> void:
	_j._t_buffer_salto = 0.0
	_j._t_buffer_ataque = 0.0
	_j._t_buffer_rodar = 0.0
	_j.esquivar.descartar()
	_j._t_desde_guardia = 99.0
