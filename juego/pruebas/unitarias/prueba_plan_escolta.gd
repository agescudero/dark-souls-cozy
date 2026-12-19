extends "res://pruebas/prueba.gd"
## PlanEscolta (tarea t3-ritual-fase1): el puesto de cada escolta respecto al mago y cuándo pelean.


func prueba_puesto_de_los_escoltas() -> void:
	var mago := Vector2(20, 19.7)
	var caballero := Vector2(20, 26)  # al sur: el mago le mira de frente
	var l4 := PlanEscolta.punto(mago, caballero, 1.0)
	var l5 := PlanEscolta.punto(mago, caballero, -1.0)
	casi(l4.y, 19.7 + 1.7, "1,7 m por delante del mago (hacia el caballero)", 0.001)
	casi(l5.y, 19.7 + 1.7, "los dos, a la misma altura", 0.001)
	comprobar(l4.x < 20.0 and l5.x > 20.0, "L4 al oeste y L5 al este: el caballero, mirando al norte, ve a L4 a su izquierda")
	casi(absf(l4.x - 20.0), 1.4, "1,4 m a un lado", 0.001)
	casi(l4.distance_to(l5), 2.8, "entre los dos, 2,8 m", 0.001)


func prueba_puesto_sigue_al_caballero() -> void:
	var mago := Vector2(15, 14.4)
	var caballero := Vector2(25, 14.4)  # ahora está al este
	var l4 := PlanEscolta.punto(mago, caballero, 1.0)
	casi(l4.x, 15.0 + 1.7, "por delante, hacia el este", 0.001)
	casi(l4.distance_to(mago), sqrt(1.7 * 1.7 + 1.4 * 1.4), "a la misma distancia del mago", 0.001)
	var sobre := PlanEscolta.punto(mago, mago, 1.0)
	comprobar(sobre.is_finite(), "con el caballero encima, no revienta")


func prueba_cuando_pelean() -> void:
	var mago := Vector2(20, 12.3)
	comprobar(not PlanEscolta.pelea(mago, Vector2(20, 24)), "lejos del mago no pelean")
	comprobar(not PlanEscolta.pelea(mago, Vector2(20, 16.9)), "a 4,6 m aún no")
	comprobar(PlanEscolta.pelea(mago, Vector2(20, 16.7)), "a 4,4 m sí")
