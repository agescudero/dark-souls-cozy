class_name PasosJugador
extends RefCounted
## Componente del Jugador (como Carrera o Curarse): el sonido de sus pasos y de sus aterrizajes (tarea pasos).
##
## Los pasos no van por distancia recorrida sino con los pies: el Animador emite «pisada» cuando el ciclo de marcha
## pasa por un apoyo (ver Animador.APOYOS_*), así suenan con la pisada que se ve a cualquier marcha, con guardia, de
## lado o hacia atrás; y nada durante las acciones (voltereta, ataques, daño...) ni en el aire.
## Lo que se pisa lo dice el nivel activo (grupo «mapa», función suelo_en(p: Vector3) -> StringName).

const VOLUMEN_SUAVE := -4.0  ## dB de la pisada suave (la pierna que se junta en el chassé)
const T_AIRE_ATERRIZAJE := 0.2  ## s en el aire a partir de los que suena el aterrizaje
const T_AIRE_FUERTE := 0.8  ## s en el aire a los que el aterrizaje suena a todo volumen
const VOLUMEN_ATERRIZAJE_MIN := -6.0  ## dB del aterrizaje más corto (crece hasta 0 en T_AIRE_FUERTE)
const SILENCIO_TRAS_ATERRIZAR := 0.15  ## s sin pisadas tras un aterrizaje con sonido (que no se doble el golpe)
const SUELO_POR_DEFECTO := &"piedra"  ## si el nivel no dice qué se pisa

var cuantos := {&"tierra": 0, &"madera": 0, &"piedra": 0}  ## pasos sonados por suelo (para las pruebas)
var aterrizajes := 0  ## aterrizajes sonados (para las pruebas)
var ultimo: StringName  ## suelo del último paso o aterrizaje

var _j: Jugador
var _t_silencio := 0.0
var _mapa: Node


func _init(jugador: Jugador) -> void:
	_j = jugador
	_j.anim.con_pisadas = true
	_j.anim.pisada.connect(_al_pisar)


## Una vez por paso de física.
func actualizar(delta: float) -> void:
	_t_silencio -= delta


## El jugador ha tocado suelo tras «t_aire» s en el aire (salto o caída; no reaparecer).
func aterrizar(t_aire: float) -> void:
	if t_aire < T_AIRE_ATERRIZAJE or not _j.esta_vivo():
		return
	var p := _j.global_position
	ultimo = suelo_en(p)
	aterrizajes += 1
	var fuerza := clampf((t_aire - T_AIRE_ATERRIZAJE) / (T_AIRE_FUERTE - T_AIRE_ATERRIZAJE), 0.0, 1.0)
	Sonidos.reproducir(StringName("aterrizaje_%s" % ultimo), p, lerpf(VOLUMEN_ATERRIZAJE_MIN, 0.0, fuerza))
	_t_silencio = SILENCIO_TRAS_ATERRIZAR


## Qué se pisa en un punto según el nivel activo.
func suelo_en(p: Vector3) -> StringName:
	if not is_instance_valid(_mapa):
		_mapa = _j.get_tree().get_first_node_in_group(&"mapa")
	if _mapa and _mapa.has_method(&"suelo_en"):
		return _mapa.call(&"suelo_en", p) as StringName
	return SUELO_POR_DEFECTO


func _al_pisar(fuerte: bool) -> void:
	if _t_silencio > 0.0 or not _j.esta_vivo():
		return
	var p := _j.global_position
	ultimo = suelo_en(p)
	cuantos[ultimo] = int(cuantos.get(ultimo, 0)) + 1
	Sonidos.reproducir(StringName("pasos_%s" % ultimo), p, 0.0 if fuerte else VOLUMEN_SUAVE)
