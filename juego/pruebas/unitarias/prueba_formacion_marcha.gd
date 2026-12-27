extends "res://pruebas/prueba.gd"
## Las reglas del ejército que marcha (FormacionMarcha, tarea t5-ejercito).

const E := FormacionMarcha.Estado
const REGLAS := {"linea_z": 101.0, "dist_rompe": 6.0, "t_huida": 1.5}
const RADIO_EXPLOSION := 1.74  ## m del estallido al centro de un esqueleto (bola 1,5 m + cápsula)


func prueba_puestos_de_ocho() -> void:
	var p := FormacionMarcha.puestos(8)
	iguales(p.size(), 8, "ocho puestos")
	var laterales := [-2.1, -0.9, 0.3, 1.5, -1.5, -0.3, 0.9, 2.1]
	for i in 8:
		casi(p[i].x, laterales[i], "lateral del puesto %d" % i)
		casi(p[i].y, 0.6 if i < 4 else -0.6, "fondo del puesto %d" % i)


func prueba_puestos_con_menos() -> void:
	for n in range(1, 8):
		var p := FormacionMarcha.puestos(n)
		iguales(p.size(), n, "%d puestos" % n)
		var minimo := INF
		var izq := INF
		var der := -INF
		for i in n:
			izq = minf(izq, p[i].x)
			der = maxf(der, p[i].x)
			for j in range(i + 1, n):
				minimo = minf(minimo, p[i].distance_to(p[j]))
		comprobar(n == 1 or minimo >= 1.19, "con %d nadie a menos de 1,2 m" % n, "%.2f" % minimo)
		comprobar(n == 1 or absf(izq + der) < 0.01, "con %d el bloque está centrado" % n, "%.2f .. %.2f" % [izq, der])


## Una bola que estalla delante del segundo de la primera fila alcanza a cinco.
func prueba_una_bola_alcanza_a_cinco() -> void:
	var p := FormacionMarcha.puestos(8)
	var estallido := p[1] + Vector2(0, 0.25)
	var tocados := 0
	for q: Vector2 in p:
		if q.distance_to(estallido) <= RADIO_EXPLOSION:
			tocados += 1
	iguales(tocados, 5, "esqueletos alcanzados por una bola bien puesta")


func prueba_giro_y_puestos_en_el_suelo() -> void:
	var sureste := PI / 4.0
	casi(FormacionMarcha.frente(sureste).x, sqrt(0.5), "al sureste, +X")
	casi(FormacionMarcha.frente(sureste).y, sqrt(0.5), "al sureste, +Z")
	var delante := FormacionMarcha.en_mundo(Vector2(46, 87), 0.0, Vector2(0, 2))
	casi(delante.distance_to(Vector2(46, 89)), 0.0, "rumbo 0: el fondo positivo va a +Z")
	var lado := FormacionMarcha.en_mundo(Vector2.ZERO, sureste, Vector2(1, 0))
	casi(lado.dot(FormacionMarcha.frente(sureste)), 0.0, "la fila va perpendicular al rumbo")
	casi(FormacionMarcha.girar(0.0, Vector2(1, 0), deg_to_rad(40.0), 0.5), deg_to_rad(20.0), "gira como mucho 40°/s")
	casi(FormacionMarcha.girar(0.0, Vector2(0.1, 1), deg_to_rad(40.0), 1.0), atan2(0.1, 1.0), "y no se pasa")
	casi(FormacionMarcha.girar(1.0, Vector2.ZERO, 1.0, 1.0), 1.0, "sin dirección no gira")


func _sig(estado: int, en_zona := true, z := 98.0, t_fuera := 0.0, dist := 10.0, herido := false, aviso := false,
		formados := false) -> int:
	return FormacionMarcha.siguiente(estado as FormacionMarcha.Estado, en_zona, z, t_fuera, dist, herido, aviso, formados, REGLAS)


func prueba_activacion() -> void:
	iguales(_sig(E.ESPERA, true, 102.0), E.ESPERA, "antes de la línea, esperan")
	iguales(_sig(E.ESPERA, true, 101.0), E.AVISO, "al cruzar la línea, el aviso")
	iguales(_sig(E.ESPERA, false, 98.0), E.ESPERA, "fuera de la zona, nada")
	iguales(_sig(E.AVISO), E.AVISO, "el aviso dura hasta el golpe")
	iguales(_sig(E.AVISO, true, 98.0, 0.0, 10.0, false, true), E.MARCHA, "y después marchan")


func prueba_cuando_rompen_filas() -> void:
	for estado: int in [E.AVISO, E.MARCHA, E.REGRESO]:
		iguales(_sig(estado, true, 98.0, 0.0, 6.0), E.SUELTOS, "a 6 m rompen (estado %d)" % estado)
		iguales(_sig(estado, true, 98.0, 0.0, 6.1), estado, "a 6,1 m no (estado %d)" % estado)
		iguales(_sig(estado, false, 98.0, 0.0, 3.0), estado, "con el caballero fuera de la zona no (estado %d)" % estado)
	for estado: int in [E.ESPERA, E.AVISO, E.MARCHA, E.REGRESO]:
		iguales(_sig(estado, false, 120.0, 0.0, 14.0, true), E.SUELTOS, "herido rompen (estado %d)" % estado)
	iguales(_sig(E.ESPERA, true, 105.0, 0.0, 3.0), E.ESPERA, "en espera, sin cruzar la línea ni herir, no se mueven")


func prueba_huida_y_vuelta() -> void:
	for estado: int in [E.AVISO, E.MARCHA, E.SUELTOS]:
		iguales(_sig(estado, false, 110.0, 1.4), estado, "1,4 s fuera no es huir (estado %d)" % estado)
		iguales(_sig(estado, false, 110.0, 1.5), E.REGRESO, "1,5 s sí (estado %d)" % estado)
	iguales(_sig(E.REGRESO, false, 110.0, 9.0), E.REGRESO, "sigue volviendo")
	iguales(_sig(E.REGRESO, false, 110.0, 9.0, 20.0, false, false, true), E.ESPERA, "formados, a esperar")
	iguales(_sig(E.SUELTOS, true, 90.0, 0.0, 1.0), E.SUELTOS, "sueltos se quedan sueltos")


func prueba_anillos() -> void:
	var d: Array[float] = [9.0, 2.0, 3.0, 8.0, 1.0, 7.0, 4.0, 6.0]
	var vivos: Array[bool] = [true, true, true, true, true, true, true, true]
	var nadie: Array[bool] = [false, false, false, false, false, false, false, false]
	var r := FormacionMarcha.interiores(d, vivos, nadie, 4)
	iguales(r, [false, true, true, false, true, false, true, false] as Array[bool], "los cuatro más cercanos dentro")
	vivos[4] = false
	d[0] = 0.5
	d[7] = 5.0
	var r2 := FormacionMarcha.interiores(d, vivos, r, 4)
	iguales(r2, [true, true, true, false, false, false, true, false] as Array[bool],
			"al caer uno, entra el más cercano de fuera y los demás se quedan")
	var pocos: Array[bool] = [true, false, false, false, false, false, false, false]
	iguales(FormacionMarcha.interiores(d, pocos, r, 4).count(true), 1, "con un solo vivo, un solo interior")


func prueba_puestos_de_dieciseis() -> void:
	var p := FormacionMarcha.puestos(16)
	iguales(p.size(), 16, "dieciséis puestos")
	var izq := INF
	var der := -INF
	for i in 16:
		casi(p[i].y, 0.6 if i < 8 else -0.6, "dos filas de ocho: puesto %d" % i)
		izq = minf(izq, p[i].x)
		der = maxf(der, p[i].x)
	casi(der - izq, 9.0, "una muralla de 9 m")


func prueba_papeles_del_cerco() -> void:
	var angulos: Array[float] = []
	var vivos: Array[bool] = []
	for i in 16:
		angulos.append(-0.75 + i * 0.1)
		vivos.append(true)
	var destinos := PackedFloat32Array([1.7, 2.1, 2.5, 3.0])
	var r := TacticaCerco.papeles(angulos, vivos, destinos)
	iguales(r["papel"], [-1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1] as Array[int], "cuatro por punta")
	casi(r["destino"][0], 3.0, "el más abierto, al fondo")
	casi(r["destino"][15], 3.0, "en las dos puntas")
	casi(r["destino"][3], 1.7, "el más centrado, al costado")
	for i in 9:
		vivos[i] = false
	var pocos := TacticaCerco.papeles(angulos, vivos, destinos)
	iguales((pocos["papel"] as Array).count(0), 14, "con siete, uno por punta")


func prueba_puntos_del_cerco() -> void:
	var j := Vector2(10, 10)
	var p := TacticaCerco.punto(j, 0.0, 1, 0.3, 2.9, 3.0, 1.8)
	casi(p.distance_to(j), 3.0, "una punta viaja por fuera")
	casi(TacticaCerco.angulo(j, p, 0.0), 0.3 + PI / 6.0, "de 30° en 30°")
	var q := TacticaCerco.punto(j, 0.0, -1, -2.8, 2.9, 3.0, 1.8)
	casi(q.distance_to(j), 1.8, "llegada, se cierra")
	casi(TacticaCerco.angulo(j, q, 0.0), -2.9, "en su ángulo")
	var detras := TacticaCerco.punto(j, 0.0, 1, -3.1, 2.9, 3.0, 1.8)
	casi(TacticaCerco.angulo(j, detras, 0.0), 2.9, "pasada la espalda, vuelve por detrás y no por delante")
	var centro := TacticaCerco.punto(j, 0.0, 0, 0.2, 0.0, 3.0, 2.8)
	casi(TacticaCerco.angulo(j, centro, 0.0), 0.2, "el centro se queda donde está si ya es delante")
	casi(centro.distance_to(j), 2.8, "en su anillo")
	var vuelta := TacticaCerco.punto(j, 0.0, 0, 2.5, 0.0, 3.0, 1.4)
	casi(TacticaCerco.angulo(j, vuelta, 0.0), 2.5 - PI / 6.0, "el que quedó detrás vuelve rodeando")


func prueba_segundo_atacante() -> void:
	var nadie: Array[float] = []
	var uno: Array[float] = [0.0]
	var dos: Array[float] = [0.0, PI]
	var espalda: Array[float] = [3.0]
	comprobar(TacticaCerco.puede_sumarse(nadie, 0.0, 2, PI / 2.0), "sin nadie, cualquiera")
	comprobar(not TacticaCerco.puede_sumarse(uno, PI / 4.0, 2, PI / 2.0), "del mismo lado, no")
	comprobar(TacticaCerco.puede_sumarse(uno, -PI * 0.75, 2, PI / 2.0), "desde la espalda, sí")
	comprobar(not TacticaCerco.puede_sumarse(dos, PI / 2.0, 2, PI / 2.0), "nunca tres")
	comprobar(not TacticaCerco.puede_sumarse(uno, PI, 1, PI / 2.0), "con una plaza, uno")
	comprobar(not TacticaCerco.puede_sumarse(espalda, -3.0, 2, PI / 2.0), "a la espalda, ±180° es el mismo lado")
