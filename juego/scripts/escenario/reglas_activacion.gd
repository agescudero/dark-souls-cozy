class_name ReglasActivacion
extends RefCounted
## Qué se duerme por estar lejos o fuera de pantalla (tarea solo-lo-que-se-ve). Reglas puras, sin estado: las aplican
## ActivacionTramos (tramos enteros) y RitmoPersonajes (cada personaje).

## Ritmo de un personaje: completo; reducido (cerca pero fuera de pantalla); quieto (lejos).
enum Ritmo { COMPLETO, REDUCIDO, QUIETO }

const DORMIR_TRAMO := 45.0  ## m del punto de vista al dibujo del tramo
const DESPERTAR_TRAMO := 40.0
const ESPERA_DORMIR := 2.0  ## s lejos antes de dormir: sus guiones sueltan lo que tengan cogido (encuadre, ambiente)
const DORMIR_PERSONAJE := 40.0
const DESPERTAR_PERSONAJE := 38.0


## Distancia de un punto del suelo a un rectángulo (0 dentro).
static func distancia_a_rect(p: Vector2, r: Rect2) -> float:
	return p.distance_to(p.clamp(r.position, r.end))


## ¿Queda dormido un tramo? «t_lejos»: segundos seguidos a más de DORMIR_TRAMO.
static func tramo_dormido(dormido: bool, distancia: float, t_lejos: float, en_combate: bool) -> bool:
	if en_combate or distancia < DESPERTAR_TRAMO:
		return false
	return dormido or (distancia > DORMIR_TRAMO and t_lejos >= ESPERA_DORMIR)


## A qué ritmo va un personaje. Quien está en combate va completo, se vea o no.
static func ritmo(actual: Ritmo, distancia: float, en_pantalla: bool, en_combate: bool) -> Ritmo:
	if en_combate or en_pantalla:
		return Ritmo.COMPLETO
	if distancia > DORMIR_PERSONAJE or (actual == Ritmo.QUIETO and distancia >= DESPERTAR_PERSONAJE):
		return Ritmo.QUIETO
	return Ritmo.REDUCIDO
