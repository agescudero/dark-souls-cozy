extends "res://pruebas/prueba.gd"
## Mundo continuo (tarea t2-mundo-continuo): la composición de tramos y la costura entre «El campamento caído» y el
## camino de entrada del santuario, por el derrumbe de la salida norte. Sin árbol de escena: solo datos.

## De la salida norte de las ruinas al final del camino de entrada.
const CAMINO: PackedVector2Array = [Vector2(86, 14), Vector2(86, 10), Vector2(86.2, 3.5), Vector2(86.5, -1.5)]


func prueba_camino_de_la_costura() -> void:
	var n := NivelTutorial.new()
	var peor_s := INF
	var peor_h := 0.0
	for i in CAMINO.size() - 1:
		var pasos := ceili(CAMINO[i].distance_to(CAMINO[i + 1]) / 0.1)
		for k in pasos + 1:
			var m := n.muestra(CAMINO[i].lerp(CAMINO[i + 1], float(k) / pasos))
			peor_s = minf(peor_s, m.x)
			peor_h = maxf(peor_h, absf(m.y - 0.5))
	comprobar(peor_s > 0.9, "todo el camino es transitable, con holgura", "%.2f m" % peor_s)
	comprobar(peor_h < 0.01, "y a Y +0,5, sin escalón", "%.3f m" % peor_h)
	n.free()


func prueba_altura_sin_saltos() -> void:
	var n := NivelTutorial.new()
	var peor := 0.0
	var donde := Vector2.ZERO
	var x := 78.0
	while x < 95.0:
		var z := -8.0
		while z < 13.0:
			var h := n.altura(Vector2(x, z))
			var salto := maxf(absf(h - n.altura(Vector2(x + 0.1, z))), absf(h - n.altura(Vector2(x, z + 0.1))))
			if salto > peor:
				peor = salto
				donde = Vector2(x, z)
			z += 0.1
		x += 0.1
	comprobar(peor < 0.15, "alrededor de la costura el suelo es continuo", "salto de %.2f m en %s" % [peor, donde])
	n.free()


## Lejos de la costura, el tramo 1 mide exactamente como antes de haber tramos.
func prueba_tramo_1_intacto() -> void:
	var n := NivelTutorial.new()
	for p: Vector2 in [Vector2(12, 37), Vector2(42, 8), Vector2(55.1, 30.5), Vector2(57, 24), Vector2(72, 27),
			Vector2(84, 22), Vector2(30, -5), Vector2(110, 25)]:
		if MapaTutorial.MAPA.grow(2.0).has_point(p):
			casi(n.transitable(p), MapaTutorial.transitable(p), "transitable en %s" % p)
			casi(n.altura(p), MapaTutorial.altura(p), "altura en %s" % p)
		casi(n.altura_pisable(p), MapaTutorial.altura_pisable(p), "altura pisable en %s" % p)
	n.free()


func prueba_quien_contesta() -> void:
	var n := NivelTutorial.new()
	var uno := n.campamento
	var dos := n.santuario
	iguales(n.dueno(Vector2(86, 1)), uno, "la celda dentro del mapa del tramo 1 es suya")
	iguales(n.dueno(Vector2(86, -1)), dos, "pasado su mapa, el camino es del tramo 2")
	iguales(n.dueno(Vector2(60, -5)), uno, "el margen de bosque del tramo 1 sigue siendo suyo")
	iguales(n.dueno(Vector2(86, -25)), dos, "más allá, el del tramo 2")
	iguales(n.dueno(Vector2(-200, -200)), null, "fuera de todo, de nadie")
	var casos := {
		Vector2(84, 22): [&"ruinas", &"piedra"], Vector2(86, 14): [&"ruinas", &"piedra"],
		Vector2(86.3, 2): [&"", &"piedra"], Vector2(86.5, -1): [&"", &"piedra"],
		Vector2(42, 8): [&"claro", &"tierra"], Vector2(55.1, 30.5): [&"", &"madera"],
	}
	for p: Vector2 in casos:
		var w := Vector3(p.x, 0, p.y)
		iguales(n.zona_en(w), casos[p][0], "zona en %s" % p)
		iguales(n.suelo_en(w), casos[p][1], "suelo en %s" % p)
	n.free()


func prueba_derrumbe_abierto() -> void:
	var rocas := MapaTutorial.ROCAS.slice(MapaTutorial.PRIMERA_DERRUMBE)
	iguales(rocas.size(), 2, "dos rocas, una a cada lado")
	var paso: float = (rocas[0][0] as Vector2).distance_to(rocas[1][0]) - float(rocas[0][1]) - float(rocas[1][1])
	comprobar(paso >= 2.4 and paso <= 2.9, "paso de unos 2,6 m entre ellas", "%.2f m" % paso)
	var fin := (MapaRuinas.FIN_A + MapaRuinas.FIN_B) * 0.5
	comprobar(MapaRuinas.transitable(fin) > 1.0, "la línea del «Continuará…» cruza el camino de salida")
	comprobar(fin.x > MapaRuinas.PUERTA[0].x + 2.0, "y está en ⑳, tras la puerta del santuario")
