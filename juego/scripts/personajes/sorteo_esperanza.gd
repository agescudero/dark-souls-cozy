class_name SorteoEsperanza
extends RefCounted
## Regla del sorteo de esperanza al morir un enemigo (tarea esperanza-enemigos). Clase pura, sin motor: se prueba con
## unitarias (prueba_sorteo_esperanza.gd). El contador vive en EstadoJuego y la aparición la hace AparicionEsperanza.
##
## Hay premio si la tirada (en [0, 1)) cae por debajo de la probabilidad del enemigo, o si ya van MAX_SIN_PREMIO muertes
## seguidas sin premio (el seguro). Un jefe siempre da. Con premio el contador vuelve a 0; sin premio, suma 1.

const MAX_SIN_PREMIO := 4  ## muertes seguidas sin premio tras las que la siguiente da seguro


## ¿Esta muerte da premio? «sin_premio»: muertes seguidas sin premio hasta ahora.
static func hay_premio(sin_premio: int, probabilidad: float, tirada: float, jefe := false) -> bool:
	return jefe or sin_premio >= MAX_SIN_PREMIO or tirada < probabilidad


## El contador tras esta muerte.
static func contador_tras(sin_premio: int, premio: bool) -> int:
	return 0 if premio else sin_premio + 1
