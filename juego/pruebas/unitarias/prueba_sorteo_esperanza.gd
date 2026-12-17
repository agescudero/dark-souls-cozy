extends "res://pruebas/prueba.gd"
## Regla del sorteo de esperanza (clase pura SorteoEsperanza; tarea esperanza-enemigos, CA1 y CA2): premio si la tirada
## es menor que la probabilidad, seguro a las 4 muertes sin premio, jefe siempre, y el contador.


func prueba_valores() -> void:
	iguales(SorteoEsperanza.MAX_SIN_PREMIO, 4, "el seguro salta tras 4 muertes sin premio")


func prueba_tirada_contra_probabilidad() -> void:
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.10), "tirada 0,10 < 0,25: premio")
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.0), "tirada 0 < 0,25: premio")
	comprobar(not SorteoEsperanza.hay_premio(0, 0.25, 0.25), "tirada = probabilidad: no hay premio (es estricto)")
	comprobar(not SorteoEsperanza.hay_premio(0, 0.25, 0.90), "tirada 0,90 >= 0,25: no hay premio")
	comprobar(not SorteoEsperanza.hay_premio(3, 0.0, 0.99), "con 3 sin premio todavía no hay seguro")


func prueba_seguro() -> void:
	comprobar(SorteoEsperanza.hay_premio(4, 0.25, 0.99), "con 4 sin premio, premio con cualquier tirada")
	comprobar(SorteoEsperanza.hay_premio(4, 0.0, 0.99), "el seguro vale aunque la probabilidad sea 0")
	comprobar(SorteoEsperanza.hay_premio(9, 0.25, 0.99), "por encima de 4 (no debería pasar) también")


func prueba_jefe() -> void:
	comprobar(SorteoEsperanza.hay_premio(0, 0.0, 0.99, true), "un jefe siempre da")
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.99, true), "un jefe siempre da, sea cual sea su probabilidad")


func prueba_contador() -> void:
	iguales(SorteoEsperanza.contador_tras(0, false), 1, "sin premio suma 1")
	iguales(SorteoEsperanza.contador_tras(3, false), 4, "sin premio suma 1 (3 → 4)")
	iguales(SorteoEsperanza.contador_tras(2, true), 0, "con premio vuelve a 0")
	iguales(SorteoEsperanza.contador_tras(4, true), 0, "con el seguro vuelve a 0")


func _racha_maxima(semilla: int, probabilidad: float, muertes: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var sin := 0
	var maxima := 0
	var premios := 0
	var secuencia: Array[bool] = []
	for i in muertes:
		var premio := SorteoEsperanza.hay_premio(sin, probabilidad, rng.randf())
		sin = SorteoEsperanza.contador_tras(sin, premio)
		maxima = maxi(maxima, sin)
		if premio:
			premios += 1
		secuencia.append(premio)
	return [maxima, premios, secuencia]


func prueba_nunca_mas_de_4_seguidas_y_es_reproducible() -> void:
	for p: float in [0.0, 0.25, 0.30, 0.50]:
		var r := _racha_maxima(12345, p, 10000)
		comprobar(r[0] <= 4, "con p = %s nunca hay más de 4 muertes seguidas sin premio" % p, "racha %d" % r[0])
	var a := _racha_maxima(777, 0.25, 10000)
	var b := _racha_maxima(777, 0.25, 10000)
	comprobar(a[2] == b[2], "la misma semilla da la misma secuencia")
	var c := _racha_maxima(778, 0.25, 10000)
	comprobar(a[2] != c[2], "otra semilla da otra secuencia")
	# Nota de balance del SPEC: con p = 0,25 el seguro sube la tasa real a ≈ 33 %.
	var tasa := float(a[1]) / 10000.0
	comprobar(tasa > 0.30 and tasa < 0.36, "la tasa real con p = 0,25 ronda el 33 %", "tasa %.3f" % tasa)
