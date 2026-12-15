extends "res://pruebas/prueba.gd"
## Reglas puras del flanqueo y de la cadencia de grupo de los esqueletos (tarea t2-emboscada).


func prueba_punto_de_flanco() -> void:
	var caballero := Vector2(34, 27)
	var frontal := Vector2(34, 20)  # F1 al norte
	var este := TacticaFlanqueo.punto_de_flanco(caballero, frontal, 1.0, 2.2)
	var oeste := TacticaFlanqueo.punto_de_flanco(caballero, frontal, -1.0, 2.2)
	casi(este.x, 36.2, "el lado +1 cae al este con el frontal al norte", 0.001)
	casi(este.y, 27.0, "y a la altura del caballero", 0.001)
	casi(oeste.x, 31.8, "el lado -1 cae al oeste", 0.001)
	casi(este.distance_to(caballero), 2.2, "a 2,2 m del caballero", 0.001)
	# Perpendicular al eje caballero → F1, con cualquier orientación.
	for f: Vector2 in [Vector2(40, 20), Vector2(30, 33), Vector2(34, 27.5)]:
		var p := TacticaFlanqueo.punto_de_flanco(caballero, f, 1.0, 2.2)
		casi((p - caballero).normalized().dot((f - caballero).normalized()), 0.0, "perpendicular al eje hacia %s" % f, 0.001)
	# Sin eje (frontal encima del caballero) no falla y mantiene la distancia.
	var sin_eje := TacticaFlanqueo.punto_de_flanco(caballero, caballero, 1.0, 2.2)
	casi(sin_eje.distance_to(caballero), 2.2, "sin eje sigue a 2,2 m", 0.001)


func prueba_cadencia_de_grupo() -> void:
	var vacio: Array[float] = []
	comprobar(TacticaFlanqueo.grupo_permite(vacio, 0.9), "sin compañeros se puede atacar")
	comprobar(not TacticaFlanqueo.grupo_permite([0.5, 99.0] as Array[float], 0.9), "un compañero atacó hace 0,5 s: no")
	comprobar(TacticaFlanqueo.grupo_permite([0.9, 5.0] as Array[float], 0.9), "a los 0,9 s ya se puede")
	comprobar(TacticaFlanqueo.grupo_permite([0.1] as Array[float], 0.0), "con cadencia 0 siempre")
