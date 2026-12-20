extends "res://pruebas/prueba.gd"
## La ruleta de atuendos (scripts/equipo/ruleta_atuendos.gd) y los datos Equipo.ATUENDOS. Lógica pura.


func _con(piezas: Array[StringName]) -> Equipo:
	var e := Equipo.new()
	e.obtenidas = piezas
	return e


func prueba_atuendos_son_datos() -> void:
	iguales(Equipo.ATUENDOS.size(), 2, "hay dos atuendos")
	iguales(Equipo.ATUENDOS[0]["id"], &"caballero", "el primero es el caballero")
	iguales(Equipo.ATUENDOS[0]["piezas"], [Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO], "caballero: coraza, espada y escudo")
	iguales(Equipo.ATUENDOS[1]["id"], &"hechicero", "el segundo es el hechicero")
	iguales(Equipo.ATUENDOS[1]["piezas"], [Equipo.TUNICA, Equipo.BASTON], "hechicero: túnica y bastón")


func prueba_disponibles_solo_con_todas_las_piezas() -> void:
	iguales(RuletaAtuendos.disponibles(_con([])), [] as Array[StringName], "sin nada: ruleta vacía")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA])), [] as Array[StringName], "solo la coraza: no hay atuendo")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA, Equipo.ESPADA])), [] as Array[StringName], "sin escudo: caballero incompleto")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO])), [&"caballero"] as Array[StringName], "coraza, espada y escudo: caballero")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.TUNICA])), [] as Array[StringName], "túnica sin bastón: no hay hechicero")
	iguales(RuletaAtuendos.disponibles(Equipo.new()), [&"caballero", &"hechicero"] as Array[StringName], "con todo: los dos, en orden")


func prueba_actual() -> void:
	var e := Equipo.new()
	iguales(RuletaAtuendos.actual(e), &"caballero", "empieza de caballero")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	iguales(RuletaAtuendos.actual(e), &"", "túnica sin bastón no es un atuendo")
	e.cambiar(Equipo.Ranura.ARMA, Equipo.BASTON)
	iguales(RuletaAtuendos.actual(e), &"hechicero", "túnica y bastón: hechicero")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	e.cambiar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	iguales(RuletaAtuendos.actual(e), &"", "coraza y espada sin escudo: conjunto raro")


func prueba_destino_con_uno() -> void:
	var e := _con([Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO])
	iguales(RuletaAtuendos.destino(e, 1), &"", "con un solo atuendo, → no hace nada")
	iguales(RuletaAtuendos.destino(e, -1), &"", "con un solo atuendo, ← no hace nada")
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "conjunto raro con un solo atuendo: se pone entero")


func prueba_destino_con_dos_alterna() -> void:
	var e := Equipo.new()
	iguales(RuletaAtuendos.destino(e, 1), &"hechicero", "caballero → siguiente: hechicero")
	iguales(RuletaAtuendos.destino(e, -1), &"hechicero", "caballero ← anterior: hechicero (alternan)")
	RuletaAtuendos.aplicar_a(e, &"hechicero")
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "hechicero → siguiente: caballero")
	iguales(RuletaAtuendos.destino(e, -1), &"caballero", "hechicero ← anterior: caballero")


func prueba_destino_conjunto_raro_con_dos() -> void:
	var e := Equipo.new()
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "conjunto raro, →: el primero")
	iguales(RuletaAtuendos.destino(e, -1), &"hechicero", "conjunto raro, ←: el último")


func prueba_aplicar_a() -> void:
	var e := Equipo.new()
	RuletaAtuendos.aplicar_a(e, &"hechicero")
	iguales([e.vestimenta, e.arma, e.defensa], [Equipo.TUNICA, Equipo.BASTON, Equipo.NADA], "hechicero: túnica, bastón y sin escudo")
	RuletaAtuendos.aplicar_a(e, &"caballero")
	iguales([e.vestimenta, e.arma, e.defensa], [Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO], "caballero: coraza, espada y escudo")
