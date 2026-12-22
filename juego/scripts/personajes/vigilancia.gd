class_name Vigilancia
extends RefCounted
## Componente de Enemigo (tarea sigilo): si está desprevenido, qué ve y qué oye, cuándo se alerta (y alerta a su
## zona) y cuándo vuelve a la calma. Las reglas sin motor están en Percepcion y ConductaVistazos; los parámetros
## ajustables, en el grupo «Sigilo» de Enemigo (sigilo, conducta, cono, alcance, vistazos).
##
## Desprevenido: en reposo en su puesto, haciendo su conducta (ESTATICO o VISTAZOS), sin perseguir ni atacar, con los
## ojos casi apagados. Se alerta si ve al caballero (cono + alcance + línea de visión que tapa el escenario), si lo oye
## (Jugador.ruido_radio), si recibe un golpe o si se alerta otro de su zona. Solo detecta con el caballero en su zona:
## en los pasillos no se le ve. Es un objeto ayudante (como Fijador en el Jugador) que Enemigo crea y llama.

const BRILLO_DESPREVENIDO := 0.25  ## × el brillo normal de los ojos
const RETRASO_GRUPO := 0.3  ## s que tardan en alertarse los demás de su zona
const T_CALMA_FIJOS := 1.0  ## s con el caballero fuera de su zona para que se calmen el arquero y el mago
const ALTURA_OJOS := 0.7  ## m: desde dónde mira (el rayo de la línea de visión)
const ALTURA_PECHO := 0.6  ## m: a qué punto del caballero mira
const ALTURA_EXCLAMACION := 1.4
const COLOR_EXCLAMACION := Color(1.0, 0.75, 0.3)

## Motivos de alerta (señal Enemigo.alertado).
const VISTA := &"vista"
const RUIDO := &"ruido"
const GOLPE := &"golpe"
const GRUPO := &"grupo"

var desprevenido := false

var _e: Enemigo
var _vistazos: ConductaVistazos
var _mirada_inicial := 0.0
var _t_fuera := 0.0


func _init(e: Enemigo) -> void:
	_e = e
	_mirada_inicial = e.mirada
	_vistazos = ConductaVistazos.new(e.t_vistazo_base, e.t_vistazo_aviso, e.t_vistazo_alterno, _t_giro())
	if e.sigilo:
		_quedarse_desprevenido(0.01)


## Orientación de la escena: a la que vuelve al calmarse (y la «base» de los vistazos).
func mirada_inicial() -> float:
	return _mirada_inicial


func mirada_alterna() -> float:
	return deg_to_rad(_e.mirada_alterna_grados)


## Fase de los vistazos (la lee el piloto automático).
func fase_vistazos() -> ConductaVistazos.Fase:
	return _vistazos.fase


## Cada paso de física mientras está desprevenido y en reposo: su conducta y, si toca, se alerta.
func vigilar(delta: float) -> void:
	_conducta(delta)
	_detectar()


func _conducta(delta: float) -> void:
	var objetivo := _mirada_inicial
	if _e.conducta == Enemigo.Conducta.VISTAZOS:
		if _vistazos.avanzar(delta):
			Sonidos.reproducir(&"esqueleto_vigia", _e.global_position)
		objetivo = _vistazos.mirada(_mirada_inicial, mirada_alterna())
	_e.mirada = rotate_toward(_e.mirada, objetivo, _e.giro_vistazo * delta)


func _detectar() -> void:
	var j := _e.objetivo
	# Cayendo con la espada alzada no se le ve ni se le oye: el ataque en caída sorprende (t5-tabas-vigia).
	if not _e.objetivo_vivo() or not _e.en_mi_zona(j.global_position) or j.indetectable():
		return
	var dist := _e.vector_al_objetivo().length()
	if Percepcion.oye(dist, j.ruido_radio(), _e.distraido):
		alertar(RUIDO)
	elif Percepcion.en_cono(_e.global_position, _e.frente_visual(), j.global_position, _e.semiangulo_vista,
			Percepcion.vista(_e.alcance_de_vista(), _e.distraido)) and _linea_de_vision(j):
		alertar(VISTA)


## ¿Nada del escenario entre sus ojos y el pecho del caballero? (Columnas y muros tapan; cajas y personajes, no.)
func _linea_de_vision(j: Jugador) -> bool:
	var desde := _e.global_position + Vector3.UP * ALTURA_OJOS
	var hasta := j.global_position + Vector3.UP * ALTURA_PECHO
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ANDAR)
	return _e.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Deja de estar desprevenido: ojos encendidos, «!», señal y, salvo que le avise su grupo, un chasquido y aviso a los
## demás de su zona (que se alertan RETRASO_GRUPO s después).
func alertar(motivo: StringName) -> void:
	if not desprevenido:
		return
	desprevenido = false
	_t_fuera = 0.0
	_e.brillar(1.0, 0.1)
	_exclamar()
	_e.alertado.emit(motivo)
	if motivo == GRUPO:
		return
	Sonidos.reproducir(&"esqueleto_alerta", _e.global_position)
	for n: Node in _e.get_tree().get_nodes_in_group(&"enemigos"):
		var otro := n as Enemigo
		if otro != _e and otro.zona == _e.zona and otro.esta_desprevenido() and otro.esta_vivo():
			otro.alertar_en(RETRASO_GRUPO)


## ¿Hay alguien vivo y alerta en su zona (aparte de él)? Al rearmarse, vuelve alerta si es así.
func zona_alerta() -> bool:
	for n: Node in _e.get_tree().get_nodes_in_group(&"enemigos"):
		var otro := n as Enemigo
		if otro != _e and otro.zona == _e.zona and otro.esta_vivo() and not otro.esta_desprevenido():
			return true
	return false


## De alerta a desprevenido (la pelea acabó): vuelve a su conducta desde el principio. de_golpe: sin fundido de ojos.
func calmar(de_golpe := false) -> void:
	if not _e.sigilo or desprevenido:
		return
	_quedarse_desprevenido(0.01 if de_golpe else 0.4)


## Para los que no se mueven de su puesto (arquero y mago): se calman tras T_CALMA_FIJOS s sin el caballero vivo en su
## zona. Cada paso de física mientras están alerta.
func calma_fijo(delta: float) -> void:
	if desprevenido or not _e.sigilo:
		return
	if _e.objetivo_vivo() and _e.en_mi_zona(_e.objetivo.global_position):
		_t_fuera = 0.0
		return
	_t_fuera += delta
	if _t_fuera >= T_CALMA_FIJOS:
		calmar()


## Sin sigilo (el tutorial, o un guion de pruebas que no trata de la detección): alerta para siempre, sin «!».
func desactivar() -> void:
	_e.sigilo = false
	if desprevenido:
		desprevenido = false
		_e.brillar(1.0, 0.01)


func _quedarse_desprevenido(fundido: float) -> void:
	desprevenido = true
	_t_fuera = 0.0
	_vistazos.reiniciar()
	_e.brillar(BRILLO_DESPREVENIDO, fundido)


## Lo que tarda en girar de la base a la alterna (y vuelta) a giro_vistazo rad/s.
func _t_giro() -> float:
	return absf(angle_difference(_mirada_inicial, mirada_alterna())) / maxf(_e.giro_vistazo, 0.1)


## «!» ámbar sobre la cabeza: salta, se queda un momento y se desvanece (se borra solo).
func _exclamar() -> void:
	var l := Efectos.etiqueta("!", 64, COLOR_EXCLAMACION)
	l.name = "Exclamacion"
	l.position = Vector3(0, ALTURA_EXCLAMACION, 0)
	l.scale = Vector3.ONE * 0.4
	_e.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector3.ONE * 1.25, 0.12)
	t.tween_property(l, "scale", Vector3.ONE, 0.08)
	t.tween_interval(0.4)
	t.tween_property(l, "modulate:a", 0.0, 0.2)
	t.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.2)
	t.tween_callback(l.queue_free)
