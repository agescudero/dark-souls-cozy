class_name Curacion
extends RefCounted
## Reglas de la curación del caballero (tarea curar-tutorial-esperanza-menus). Clase pura, sin motor: se prueba con
## unitarias (prueba_equipo_y_curas.gd). El gesto, el sonido y el destello los pone el componente Curarse.
##
## Curarse gasta COSTE esperanza y sube CURA rombos de vida sin pasar del máximo. Con la vida llena o sin esperanza
## no pasa nada (no se gasta). CURA es «mejorable más adelante»: por eso vida_tras_curar() la recibe como parámetro.

const CURA := 4  ## rombos (hoy, con 3 o 4 de máximo, equivale a llenar la vida)
const COSTE := 1  ## esperanza

enum Motivo { PUEDE, VIDA_LLENA, SIN_ESPERANZA, MUERTO }


## Si se puede curar y, si no, por qué. Con la vida llena y sin esperanza manda «vida llena» (no hace falta curarse).
static func motivo(vida: int, vida_max: int, esperanza: int) -> Motivo:
	if vida <= 0:
		return Motivo.MUERTO
	if vida >= vida_max:
		return Motivo.VIDA_LLENA
	if esperanza < COSTE:
		return Motivo.SIN_ESPERANZA
	return Motivo.PUEDE


static func vida_tras_curar(vida: int, vida_max: int, cura := CURA) -> int:
	return mini(vida + cura, vida_max)


const VIDA_AVISO := 2  ## con tantos rombos o menos, la primera vez sale «Cúrate con Y»


## ¿Toca enseñar «cúrate»? Con poca vida (pero viva) y solo si no se ha enseñado nunca en la partida.
static func debe_avisar(vida: int, ya_visto: bool) -> bool:
	return not ya_visto and vida > 0 and vida <= VIDA_AVISO
