extends "res://pruebas/prueba.gd"
## Reglas puras de la vida del poblado (tarea mejorar-aldeanos): fases, elección por peso, reservas de puestos y charlas.


func _act(nombre: StringName, fase: int, puesto: StringName, peso: float) -> ActividadAldeano:
	var a := ActividadAldeano.new()
	a.nombre = nombre
	a.fase = fase
	a.puesto = puesto
	a.peso = peso
	return a


func prueba_fases() -> void:
	iguales(PlanRutina.fase_siguiente(PlanRutina.Fase.TRABAJO), PlanRutina.Fase.DESCANSO, "trabajo → descanso")
	iguales(PlanRutina.fase_siguiente(PlanRutina.Fase.CHARLA), PlanRutina.Fase.TRABAJO, "la charla cierra el ciclo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.TRABAJO, 0.0), 40.0, "trabajo dura 40 s como mínimo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.TRABAJO, 1.0), 90.0, "y 90 s como máximo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.COMIDA, 2.0), 20.0, "una tirada fuera de rango se recorta")


func prueba_elegir_por_peso() -> void:
	var lista: Array[ActividadAldeano] = [
		_act(&"a", PlanRutina.Fase.TRABAJO, &"", 1.0),
		_act(&"b", PlanRutina.Fase.TRABAJO, &"", 3.0),
		_act(&"c", PlanRutina.Fase.DESCANSO, &"", 5.0),
	]
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.1).nombre, &"a", "tirada baja: la primera")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.5).nombre, &"b", "tirada media: la de más peso")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 1.0).nombre, &"b", "tirada 1 no se sale de la lista")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.DESCANSO, {}, &"", 0.3).nombre, &"c", "solo las de su fase")
	comprobar(PlanRutina.elegir(lista, PlanRutina.Fase.COMIDA, {}, &"", 0.3) == null, "sin actividades en la fase: nada")


func prueba_elegir_con_puestos_y_sin_repetir() -> void:
	var lista: Array[ActividadAldeano] = [
		_act(&"talar", PlanRutina.Fase.TRABAJO, &"tajo", 5.0),
		_act(&"barrer", PlanRutina.Fase.TRABAJO, &"", 1.0),
	]
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 1}, &"", 0.1).nombre, &"talar", "con tajo libre, tala")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 0}, &"", 0.1).nombre, &"barrer", "sin tajo libre, gesto en el sitio")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.1).nombre, &"barrer", "puesto desconocido = sin libres")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 1}, &"talar", 0.1).nombre, &"barrer", "no repite la anterior si hay otra")
	var sola: Array[ActividadAldeano] = [_act(&"talar", PlanRutina.Fase.TRABAJO, &"", 1.0)]
	iguales(PlanRutina.elegir(sola, PlanRutina.Fase.TRABAJO, {}, &"talar", 0.1).nombre, &"talar", "si no hay otra, repite")


func prueba_reservas() -> void:
	var reservas := {}
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "ana"), "el primero reserva")
	comprobar(not PlanRutina.reservar(reservas, &"tajo1", 1, "beto"), "con aforo 1, el segundo no")
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "ana"), "reservar dos veces lo mismo no lo duplica")
	iguales(PlanRutina.libres_de(reservas, &"tajo1", 1), 0, "no quedan libres")
	comprobar(PlanRutina.reservar(reservas, &"banco1", 2, "ana"), "ana ocupa otro puesto a la vez")
	comprobar(PlanRutina.reservar(reservas, &"banco1", 2, "beto"), "un banco de aforo 2 admite dos")
	comprobar(not PlanRutina.reservar(reservas, &"banco1", 2, "carla"), "pero no tres")
	PlanRutina.liberar(reservas, "ana")
	iguales(PlanRutina.libres_de(reservas, &"tajo1", 1), 1, "al liberar a ana, el tajo queda libre")
	iguales(PlanRutina.libres_de(reservas, &"banco1", 2), 1, "y en el banco queda un sitio")
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "beto"), "ahora beto puede")


func prueba_charlas() -> void:
	var cerca: Array[Vector2] = [Vector2(3, 0), Vector2(1, 0), Vector2(20, 0)]
	var libres: Array[bool] = [true, true, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), 1, "la pareja es la más cercana")
	libres = [true, false, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), 0, "salta a los que no están libres")
	libres = [false, false, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), -1, "a más de 8 m no hay pareja")
	comprobar(not PlanRutina.puede_charlar(Vector2.ZERO, Vector2(1, 0), true, PlanRutina.MAX_EN_CHARLA - 1),
		"nunca un corro de tres: si el otro ya charla con alguien, no")
	iguales(PlanRutina.quien_habla(0.0, 4.0, 0), 0, "habla primero quien inicia")
	iguales(PlanRutina.quien_habla(4.5, 4.0, 0), 1, "pasado el turno, habla el otro")
	iguales(PlanRutina.quien_habla(8.5, 4.0, 0), 0, "y vuelve")
