extends "res://pruebas/prueba.gd"
## Geometría del tramo 4, «El sello drazgo» (MapaSello y CampoSello), sin motor: alturas de la tabla de diseño, suelo sin
## escalones ni cuestas, costura con el tramo 3, beats, muros, puerta, pedestales, relieve, nada que tape lo pisable.

const PASO := 0.25
const CUESTA := 16.5  ## grados
const VISTA := 35.264  ## grados: lo que baja la cámara


func prueba_alturas_de_la_tabla() -> void:
	var casos := {
		Vector2(20, 50): 10.0, Vector2(20, 47): 10.0, Vector2(20, 43): 10.0, Vector2(20, 40): 10.75, Vector2(20, 37): 11.5,
		Vector2(20, 36): 11.5, Vector2(26, 35): 11.5, Vector2(32, 30): 11.5, Vector2(32, 18): 11.5, Vector2(32, 11.6): 11.5,
		Vector2(32, 8): 11.5, Vector2(20, 5.5): 11.5,
	}
	for p: Vector2 in casos:
		casi(MapaSello.altura(p), casos[p], "altura en %s" % p, 0.02)
	var pendiente := rad_to_deg(atan((MapaSello.ALTURA_SALA - MapaSello.ALTURA_PASILLO)
			/ (MapaSello.ESCALINATA_ABAJO - MapaSello.ESCALINATA_ARRIBA)))
	casi(pendiente, 14.0, "la escalinata sube 14°", 0.1)


func prueba_formas_pisables() -> void:
	for p: Vector2 in [Vector2(20, 45), Vector2(20, 40), Vector2(26, 35), Vector2(32, 30), Vector2(32, 20), Vector2(32, 11.6),
			Vector2(32, 8), Vector2(25, 5), Vector2(20, 5.5), Vector2(16.5, 5.5)]:
		comprobar(MapaSello.transitable(p) > 0.0, "%s se pisa" % p, "%.2f" % MapaSello.transitable(p))
	for p: Vector2 in [Vector2(16, 40), Vector2(24, 40), Vector2(26, 30), Vector2(32, 1.5), Vector2(41.5, 8), Vector2(10, 5.5),
			Vector2(32, 36.6) + Vector2(0, 2)]:
		comprobar(MapaSello.transitable(p) < 0.0, "%s no se pisa" % p, "%.2f" % MapaSello.transitable(p))


func prueba_beats_en_lo_pisable() -> void:
	iguales(MapaSello.BEATS.size(), 6, "seis beats, ⑥ a ⑪")
	for b: StringName in MapaSello.BEATS:
		var p: Vector2 = MapaSello.BEATS[b]
		comprobar(MapaSello.transitable(p) > 0.2, "%s está en lo pisable" % b, "distancia al borde %.2f" % MapaSello.transitable(p))
	for p: Vector2 in [MapaSello.FIN_A, MapaSello.FIN_B]:
		comprobar(MapaSello.transitable(p) >= -0.01, "la línea del «Continuará…» está en lo pisable", str(p))
	comprobar(MapaSello.transitable(Vector2(19.8, 5.5)) > 0.0, "y se llega a ella andando desde el mirador")


func prueba_sin_zona_de_enemigos() -> void:
	for p: Vector2 in [Vector2(20, 40), Vector2(32, 18), Vector2(32, 5)]:
		iguales(MapaSello.zona_en(p), &"", "sin zona en %s" % p)


## El dibujo acaba en z = 46 y la salida del tramo 3 llega hasta ahí: nadie más se queda las celdas del arco y de la cámara.
func prueba_costura_con_el_tramo_3() -> void:
	casi(MapaSello.MAPA.end.y, 46.0, "el dibujo del tramo 4 acaba en z = 46")
	# La salida del tramo 3 acaba en z3 = 2, que aquí es z = 46.
	casi(MapaCamara.SALIDA[1].y + (MapaCamara.DESPLAZAMIENTO.z - MapaSello.DESPLAZAMIENTO.z), 46.0, "la salida del tramo 3 acaba en z = 46")
	casi(MapaSello.SALIDA_3[1].y, 46.0, "y MapaSello la conoce")
	casi(MapaSello.PASILLO[0].y, 47.0, "el pasillo empieza 1 m más allá, para solaparse")
	casi(MapaSello.altura(Vector2(20, 47)), MapaCamara.ALTURA_CAMARA, "con la misma altura que la salida")
	comprobar(MapaSello.transitable(Vector2(20, 46.5)) > 0.0 and MapaCamara.transitable(Vector2(20, 2.5)) > 0.0,
			"en la costura se pisa desde los dos lados")
	# Ni el arco ni la cámara quedan dentro del dibujo.
	comprobar(not MapaSello.MAPA.has_point(MapaCamara.ARCO + Vector2(0, 44)), "el arco no está en el dibujo del tramo 4")
	comprobar(not MapaSello.MAPA.has_point(MapaCamara.CENTRO_SALA + Vector2(0, 44)), "la cámara tampoco")
	var d := MapaCamara.DESPLAZAMIENTO - MapaSello.DESPLAZAMIENTO
	casi(d.x, 0.0, "mismo x")
	casi(d.z, 44.0, "z₄ = z₃ + 44")


func prueba_muros() -> void:
	iguales(MapaSello.MUROS.size(), 8, "ocho líneas de muro")
	var n3 := 0
	var n5 := 0
	for m: Array in MapaSello.MUROS:
		var alto: float = m[2]
		match alto:
			MapaSello.ALTO_MURO_PASILLO:
				n3 += 1
			MapaSello.ALTO_MURO_SALA:
				n5 += 1
			_:
				comprobar(alto <= 1.0, "el resto son pretiles de 1 m como mucho")
		for p: Vector2 in m[0]:
			comprobar(MapaSello.transitable(p) < 0.6, "el eje del muro %s no pisa lo caminable" % p,
					"a %.2f" % MapaSello.transitable(p))
	iguales(n3, 1, "un muro de 3,5 m (oeste y norte del pasillo)")
	iguales(n5, 2, "dos de 5 m (oeste-noroeste y noreste de la sala)")
	# Los de 5 m, al norte y al oeste de la sala (z ≤ 24,3 y, por el este, solo hasta el chaflán).
	for m: Array in MapaSello.MUROS:
		if m[2] == MapaSello.ALTO_MURO_SALA:
			for p: Vector2 in m[0]:
				comprobar(p.y <= 24.3 and p.y >= 11.4, "%s: muro alto en el norte o el oeste de la sala" % p)


func prueba_puerta_pedestales_y_relieve() -> void:
	# La puerta cierra el hueco entre los dos muros de la sala: 29 a 35 de ancho a z = 11,5.
	casi(MapaSello.PUERTA_TAM.z, 6.0, "la puerta mide 6 m de ancho")
	casi(MapaSello.PUERTA_TAM.y, 4.5, "y 4,5 de alto")
	casi(MapaSello.PUERTA.x - MapaSello.PUERTA_TAM.z * 0.5, 29.0, "arranca en x = 29")
	for p: Array in MapaSello.PEDESTALES:
		var c: Vector2 = p[0]
		comprobar(MapaSello.transitable(c) > 0.0, "el pedestal %s está dentro de la sala" % c)
		casi(p[2], 1.3, "plinto de 1,3 m (no se sube: el salto es de 1 m)")
	for r: Array in MapaSello.ROCAS:
		comprobar(MapaSello.transitable(r[0]) > -r[1], "la roca %s está en el mirador o en su borde" % r[0])
	# El relieve: de frente a la cámara (mira al sureste) y pegado al chaflán, por el lado del pasillo.
	var a := MapaSello.RELIEVE[0]
	var b := MapaSello.RELIEVE[1]
	var normal := (b - a).rotated(PI / 2.0).normalized()  # el lado hacia el que mira el panel (+Z del kit, giro Y)
	comprobar(absf(normal.dot(Vector2(1, 1).normalized())) > 0.99, "el relieve mira a la diagonal sureste", str(normal))
	var medio := (a + b) * 0.5
	comprobar(MapaSello.transitable(medio + Vector2(1, 1).normalized() * 0.9) > 0.0 and MapaSello.transitable(medio - Vector2(1, 1).normalized() * 0.9) < 0.0,
			"el pasillo está al lado al que mira el relieve")


## Entre dos puntos pisables vecinos no hay escalón y ninguna cuesta pasa de CUESTA.
func prueba_sin_escalones_ni_cuestas() -> void:
	var zona := MapaSello.MAPA
	var tope := tan(deg_to_rad(CUESTA))
	var nx := int(zona.size.x / PASO) + 1
	var antes := PackedFloat32Array()
	antes.resize(nx)
	antes.fill(NAN)
	var peor := 0.0
	var donde := Vector2.ZERO
	for j in int(zona.size.y / PASO) + 1:
		var izq := NAN
		for i in nx:
			var p := zona.position + Vector2(i, j) * PASO
			var h := MapaSello.altura(p) if MapaSello.transitable(p) > 0.0 else NAN
			for otra: float in [izq, antes[i]]:
				if not is_nan(h) and not is_nan(otra) and absf(h - otra) / PASO > peor:
					peor = absf(h - otra) / PASO
					donde = p
			antes[i] = h
			izq = h
	comprobar(peor <= tope + 0.005, "no hay escalones ni cuestas de más de %.1f°" % CUESTA,
			"%.1f° en %s" % [rad_to_deg(atan(peor)), donde])


## Marcha desde cada punto pisable hacia la cámara (al sureste y hacia arriba): ningún terreno se cruza.
func prueba_nada_tapa() -> void:
	var campo := CampoSello.new()
	var sube := tan(deg_to_rad(VISTA))
	var tapados: Array[String] = []
	var zona := MapaSello.MAPA
	var z := zona.position.y
	while z < zona.end.y:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, z)
			if campo.s(p) > 0.25:
				var h := campo.h(p)
				var d := 0.3
				while d < 18.0:
					var q := p + Vector2(d, d) * sqrt(0.5)
					if campo.s(q) < -0.5 and campo.h(q) > h + d * sube + 0.1:
						tapados.append("%s (por %s)" % [p, q])
						break
					d += 0.25
			x += 0.5
		z += 0.5
	comprobar(tapados.is_empty(), "nada del terreno tapa lo pisable",
			"%d puntos: %s" % [tapados.size(), ", ".join(tapados.slice(0, 4))])


func prueba_ladera() -> void:
	var campo := CampoSello.new()
	casi(campo.h(Vector2(32, 18)), 11.5, "la sala está a +11,5", 0.02)
	casi(campo.h(Vector2(20, 44)), 10.0, "el pasillo bajo, a +10", 0.02)
	comprobar(campo.s(Vector2(32, 18)) > 0.0 and campo.s(Vector2(45, 18)) < 0.0, "fuera de la sala no se pisa")
	comprobar(campo.h(Vector2(43, 18)) < 11.5 and campo.h(Vector2(43, 18)) > 6.0, "al este hay ladera, no un cortado",
			"Y %.1f" % campo.h(Vector2(43, 18)))
	comprobar(campo.h(Vector2(32, 0.5)) < 11.5 and campo.h(Vector2(32, 0.5)) > 6.0, "al norte del mirador cae el acantilado",
			"Y %.1f" % campo.h(Vector2(32, 0.5)))
	casi(campo.h(Vector2(-3, 30)), 0.0, "y lejos está a ras", 0.3)
