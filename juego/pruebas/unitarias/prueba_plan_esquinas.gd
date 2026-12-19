extends "res://pruebas/prueba.gd"
## PlanEsquinas (tarea t3-fases-vuelo, CA4–CA6): esquina por esquina en orden (la primera, la más alejada del caballero),
## al azar sin repetir, y el salto de la que tenga al caballero a menos de 4 m.

const E: Array[Vector2] = [Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)]  ## P1 NO, P2 NE, P3 SE, P4 SO


func _plan() -> PlanEsquinas:
	return PlanEsquinas.new(E, 4.0)


func _azar() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r


func prueba_orden_con_la_primera_mas_lejana() -> void:
	var p := _plan()
	var cab := Vector2(5, 5)  # junto a P3: la más lejana es P1
	iguales(p.siguiente(true, cab, _azar()), 0, "la primera es la más alejada del caballero")
	cab = Vector2(0, 0)
	iguales(p.siguiente(true, cab, _azar()), 1, "luego P2")
	iguales(p.siguiente(true, cab, _azar()), 2, "luego P3")
	iguales(p.siguiente(true, cab, _azar()), 3, "luego P4")
	iguales(p.siguiente(true, cab, _azar()), 0, "y vuelta a P1")


func prueba_azar_sin_repetir_y_con_diagonales() -> void:
	var p := _plan()
	var r := _azar()
	var antes := -1
	var sin_repetir := true
	var diagonales := 0
	for i in 200:
		var s := p.siguiente(false, Vector2(0, 0), r)
		if s == antes:
			sin_repetir = false
		if antes >= 0 and PlanEsquinas.es_diagonal(antes, s):
			diagonales += 1
		antes = s
	comprobar(sin_repetir, "nunca repite esquina")
	comprobar(diagonales > 20, "hay diagonales", str(diagonales))


func prueba_salto_a_menos_de_4_m() -> void:
	var p := _plan()
	var cab := Vector2(6, -6)  # encima de P2
	p.ultima = 0
	iguales(p.siguiente(true, cab, _azar()), 2, "en orden: P2 tiene al caballero encima, salta a P3")
	var r := _azar()
	for i in 100:
		p.ultima = 0
		var s := p.siguiente(false, cab, r)
		comprobar(s != 1, "al azar nunca va a la que tiene al caballero cerca", str(s))
		comprobar(s != 0, "ni repite")


func prueba_todas_cerca_va_a_la_mas_lejana() -> void:
	var p := PlanEsquinas.new(E, 100.0)  # con 100 m todas están «cerca»
	p.ultima = 0
	var s := p.siguiente(true, Vector2(5, 5), _azar())
	iguales(s, 0, "se cuelga en ninguna: elige la más lejana al caballero")


func prueba_diagonal() -> void:
	comprobar(PlanEsquinas.es_diagonal(0, 2), "P1–P3")
	comprobar(PlanEsquinas.es_diagonal(3, 1), "P4–P2")
	comprobar(not PlanEsquinas.es_diagonal(0, 1), "P1–P2 es un lado")
	comprobar(not PlanEsquinas.es_diagonal(0, 3), "P1–P4 es un lado")
