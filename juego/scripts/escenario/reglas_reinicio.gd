class_name ReglasReinicio
extends RefCounted
## Reglas sin motor del reinicio del mundo (tarea muerte-souls): quién vuelve a su puesto cuando el caballero muere o
## descansa en un memorial. Las usa ReinicioMundo; se prueban en prueba_reglas_reinicio.gd.


## ¿Se reinicia este enemigo? No si es un jefe, ni si va marcado «reinicio_memorial = false» (los lacayos de un jefe), ni
## si vive en la zona de un memorial formado (esa zona se limpió para poder usarlo). Una zona vacía («&""»: un pasillo)
## no es de ningún memorial.
static func se_reinicia(jefe: bool, reinicio_memorial: bool, zona: StringName, zonas_con_memorial: Array) -> bool:
	if jefe or not reinicio_memorial:
		return false
	return zona == &"" or not zonas_con_memorial.has(zona)


## Valor del montón que queda al morir: todo lo que se llevaba (0 = no hay montón).
static func monton_al_morir(esperanza: int) -> int:
	return maxi(esperanza, 0)


## Esperanza con la que se reaparece: siempre 1, se llevara lo que se llevara.
const ESPERANZA_AL_REAPARECER := 1
