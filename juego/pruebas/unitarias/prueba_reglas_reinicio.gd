extends "res://pruebas/prueba.gd"
## Reglas del reinicio del mundo (clase pura ReglasReinicio; tarea muerte-souls): quién vuelve a su puesto al morir o
## descansar y cuánta esperanza queda en el montón.


func prueba_quien_se_reinicia() -> void:
	var zonas := [&"patio"]
	comprobar(ReglasReinicio.se_reinicia(false, true, &"plaza", zonas), "un enemigo normal, fuera de la zona del memorial, sí")
	comprobar(not ReglasReinicio.se_reinicia(false, true, &"patio", zonas), "en la zona de un memorial formado, no")
	comprobar(not ReglasReinicio.se_reinicia(true, true, &"plaza", zonas), "un jefe, nunca")
	comprobar(not ReglasReinicio.se_reinicia(false, false, &"plaza", zonas), "un lacayo de jefe (reinicio_memorial = false), no")
	comprobar(ReglasReinicio.se_reinicia(false, true, &"", zonas), "sin zona (un pasillo), sí")
	comprobar(ReglasReinicio.se_reinicia(false, true, &"patio", []), "sin memoriales formados, todos")


func prueba_monton() -> void:
	iguales(ReglasReinicio.monton_al_morir(5), 5, "se deja todo lo que se llevaba")
	iguales(ReglasReinicio.monton_al_morir(0), 0, "con 0 no hay montón")
	iguales(ReglasReinicio.monton_al_morir(-2), 0, "nunca negativo")
	iguales(ReglasReinicio.ESPERANZA_AL_REAPARECER, 1, "se reaparece con 1")
