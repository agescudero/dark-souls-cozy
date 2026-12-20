extends "res://pruebas/prueba.gd"
## CuentasResurreccion (tarea t3-ritual-fase1): hilo a los 8,5 s, en pie a los 10 s, vuelta a cero al herir al jefe,
## pausa, vaciado y varias cuentas a la vez.


func _avanzar(c: CuentasResurreccion, segundos: float) -> Dictionary:
	var hilo: Array = []
	var en_pie: Array = []
	var t := 0.0
	while t < segundos - 0.0001:
		var r := c.avanzar(0.1)
		hilo.append_array(r[&"hilo"])
		en_pie.append_array(r[&"en_pie"])
		t += 0.1
	return {&"hilo": hilo, &"en_pie": en_pie}


func prueba_hilo_y_en_pie() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	var r := _avanzar(c, 8.3)
	comprobar(r[&"hilo"].is_empty() and not c.tiene_hilo(&"L1"), "a los 8,3 s aún no hay hilo")
	r = _avanzar(c, 0.4)
	iguales(r[&"hilo"], [&"L1"], "a los 8,5 s sale el hilo")
	comprobar(c.tiene_hilo(&"L1") and r[&"en_pie"].is_empty(), "con hilo, aún no está en pie")
	r = _avanzar(c, 1.4)
	comprobar(r[&"hilo"].is_empty(), "el hilo sale una sola vez")
	iguales(r[&"en_pie"], [&"L1"], "a los 10 s está en pie")
	comprobar(not c.tiene(&"L1") and c.cuantas() == 0, "al levantarse la cuenta termina")


func prueba_herir_al_jefe_pone_a_cero() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	c.alta(&"L2")
	_avanzar(c, 9.0)
	iguales(c.herir_jefe().size(), 2, "herirle rompe los dos hilos")
	comprobar(not c.tiene_hilo(&"L1") and not c.tiene_hilo(&"L2"), "ya no hay hilos")
	casi(c.progreso(&"L1"), 0.0, "la cuenta vuelve a cero")
	var r := _avanzar(c, 9.9)
	comprobar(r[&"en_pie"].is_empty(), "tras herirle hacen falta otros 10 s completos")
	r = _avanzar(c, 0.2)
	iguales(r[&"en_pie"].size(), 2, "a los 10 s tras el golpe se levantan")


func prueba_cuentas_independientes() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	_avanzar(c, 6.0)
	c.alta(&"L2")
	var r := _avanzar(c, 2.6)
	iguales(r[&"hilo"], [&"L1"], "el primero ya tiene hilo y el segundo no")
	r = _avanzar(c, 1.5)
	iguales(r[&"en_pie"], [&"L1"], "se levantan por orden de caída")
	comprobar(c.tiene(&"L2"), "el segundo sigue contando")
	casi(c.progreso(&"L2"), 4.1 / 10.0, "progreso del segundo", 0.02)


func prueba_pausa_y_vaciado() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	c.pausar()
	var r := _avanzar(c, 20.0)
	comprobar(r[&"hilo"].is_empty() and r[&"en_pie"].is_empty() and c.tiene(&"L1"), "en pausa no avanza nada")
	c.reanudar()
	r = _avanzar(c, 10.1)
	iguales(r[&"en_pie"], [&"L1"], "al reanudar sigue donde estaba")
	c.alta(&"L2")
	c.vaciar()
	iguales(c.cuantas(), 0, "vaciar quita todo")
	c.alta(&"L3")
	c.alta(&"L3")
	iguales(c.cuantas(), 1, "dar de alta dos veces no duplica")


func prueba_valores_ajustables() -> void:
	var c := CuentasResurreccion.new()
	c.t_hilo = 1.0
	c.t_en_pie = 2.0
	c.alta(&"X")
	var r := _avanzar(c, 1.1)
	iguales(r[&"hilo"], [&"X"], "el hilo sigue el valor exportado")
	r = _avanzar(c, 1.0)
	iguales(r[&"en_pie"], [&"X"], "y el tiempo en pie también")


func prueba_duracion_propia_por_esqueleto() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"corto", 6.0)
	c.alta(&"largo", 12.0)
	var r := _avanzar(c, 4.6)
	iguales(r[&"hilo"], [&"corto"], "el hilo del corto sale 1,5 s antes de su final (a los 4,5 s)")
	r = _avanzar(c, 1.5)
	iguales(r[&"en_pie"], [&"corto"], "el corto se levanta a los 6 s y el largo no")
	comprobar(c.tiene(&"largo") and not c.tiene_hilo(&"largo"), "el largo sigue contando")
	r = _avanzar(c, 6.0)
	iguales(r[&"en_pie"], [&"largo"], "el largo se levanta a los 12 s")


func prueba_herir_conserva_duraciones_y_escalona() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"corto", 6.0)
	c.alta(&"largo", 12.0)
	_avanzar(c, 5.0)
	c.herir_jefe()
	casi(c.total_de(&"largo"), 12.0, "herirle no cambia la duración")
	var r := _avanzar(c, 5.9)
	comprobar(r[&"en_pie"].is_empty(), "tras herirle ninguno se alza antes de su tiempo")
	r = _avanzar(c, 0.2)
	iguales(r[&"en_pie"], [&"corto"], "primero el corto")
	r = _avanzar(c, 6.0)
	iguales(r[&"en_pie"], [&"largo"], "seis segundos después, el largo")


func prueba_sorteo_en_rango_y_separado() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var c := CuentasResurreccion.new()
	var totales: Array[float] = []
	for i in 9:
		totales.append(c.alta_sorteada(i, rng, 6.0, 14.0))
	for t: float in totales:
		comprobar(t >= 6.0 and t <= 14.0 + 0.001, "duración dentro de 6–14 s (%.2f)" % t)
	var f4 := CuentasResurreccion.new()
	var t4 := f4.alta_sorteada(&"x", rng, 6.0, 14.0, 1.6)
	comprobar(t4 >= 9.6 and t4 <= 22.4 + 0.001, "en la fase 4 va de 9,6 a 22,4 s (%.2f)" % t4)
	# Separación: con otra cuenta que acaba a los 10 s, un sorteo en 9–12 s nunca acaba a menos de 1 s de ella.
	rng.seed = 1
	for i in 20:
		var d := CuentasResurreccion.new()
		d.alta(&"a", 10.0)
		var n := d.alta_sorteada(&"b", rng, 9.0, 12.0)
		comprobar(n >= 11.0 - 0.0001 and n <= 12.0, "acaba al menos 1 s después de la otra (%.2f)" % n)
