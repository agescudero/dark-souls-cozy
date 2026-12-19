extends "res://pruebas/prueba.gd"
## Geometría del tramo 3, «La cámara de la llama» (MapaCamara y CampoCamara), sin motor: alturas de la tabla de diseño,
## suelo sin escalones ni cuestas fuertes, nada que tape lo pisable, zona, beats y muros.

const PASO := 0.25
const CUESTA := 16.5  ## grados
const VISTA := 35.264  ## grados: lo que baja la cámara


func prueba_alturas_de_la_tabla() -> void:
	var casos := {
		Vector2(11, 43): 8.5, Vector2(20, 43): 8.5, Vector2(20, 36): 8.5, Vector2(20, 35): 8.5, Vector2(20, 32): 9.25,
		Vector2(20, 29): 10.0, Vector2(20, 27): 10.0, Vector2(20, 18): 10.0, Vector2(13, 18): 10.0, Vector2(20, 5): 10.0,
	}
	for p: Vector2 in casos:
		casi(MapaCamara.altura(p), casos[p], "altura en %s" % p, 0.02)
	var pendiente := rad_to_deg(atan((10.0 - 8.5) / (MapaCamara.ESCALINATA_ABAJO - MapaCamara.ESCALINATA_ARRIBA)))
	casi(pendiente, 14.0, "la escalinata sube 14°", 0.1)


func prueba_beats_en_lo_pisable() -> void:
	iguales(MapaCamara.BEATS.size(), 10, "diez beats")
	for b: StringName in MapaCamara.BEATS:
		var p: Vector2 = MapaCamara.BEATS[b]
		var s := MapaCamara.transitable(p)
		if s <= 0.0:  # ① está en la salida del tramo 2, antes del pasillo
			s = MapaRuinas.transitable(p + Vector2(MapaCamara.DESPLAZAMIENTO.x - MapaRuinas.DESPLAZAMIENTO.x,
					MapaCamara.DESPLAZAMIENTO.z - MapaRuinas.DESPLAZAMIENTO.z))
		comprobar(s > 0.0, "%s está en lo pisable" % b, "distancia al borde %.2f" % s)
	for p: Vector2 in [MapaCamara.FIN_A, MapaCamara.FIN_B]:
		comprobar(MapaCamara.transitable(p) >= 0.0, "la línea del «Continuará…» está en lo pisable", str(p))


func prueba_zona_solo_la_camara() -> void:
	iguales(MapaCamara.zona_en(Vector2(20, 18)), &"t3_camara", "dentro de la cámara")
	iguales(MapaCamara.zona_en(Vector2(14, 24)), &"t3_camara", "en una esquina (P4)")
	for p: Vector2 in [Vector2(15, 43), Vector2(20, 32), Vector2(20, 27), Vector2(20, 8), Vector2(20, 5)]:
		iguales(MapaCamara.zona_en(p), &"", "sin zona en %s" % p)


## La costura con el tramo 2: su forma «salida» acaba en x = 12 y el pasillo empieza en 11 (se solapan).
func prueba_costura_con_el_tramo_2() -> void:
	var salida_2: PackedVector2Array = MapaRuinas.SALIDA
	var hasta := salida_2[1].x - MapaRuinas.DESPLAZAMIENTO.x + MapaRuinas.DESPLAZAMIENTO.x  # x del tramo 2
	var x3 := hasta - (MapaCamara.DESPLAZAMIENTO.x - MapaRuinas.DESPLAZAMIENTO.x)
	casi(x3, 12.0, "la salida del tramo 2 llega a x = 12 del tramo 3")
	casi(MapaCamara.PASILLO[0].x, 11.0, "y el pasillo empieza en 11")
	var z3 := (MapaRuinas.SALIDA[0].y + MapaRuinas.SALIDA[2].y) * 0.5 + MapaRuinas.DESPLAZAMIENTO.z - MapaCamara.DESPLAZAMIENTO.z
	casi(z3, MapaCamara.PASILLO[0].y, "a la misma z que el eje del pasillo")
	# El dibujo del tramo 2 acaba donde empieza el del 3: nadie más pisa las celdas del tramo 3.
	casi(MapaRuinas.MAPA.end.x - (MapaCamara.DESPLAZAMIENTO.x - MapaRuinas.DESPLAZAMIENTO.x), MapaCamara.MAPA.position.x,
			"MapaRuinas.MAPA acaba donde empieza MapaCamara.MAPA")


func prueba_muros() -> void:
	for m: Array in MapaCamara.MUROS:
		var alto: float = m[2]
		var pts: Array = m[0]
		for p: Vector2 in pts:
			comprobar(MapaCamara.transitable(p) < 0.6 or alto == MapaCamara.ALTO_MURO_PASILLO,
					"el eje del muro %s no pisa lo caminable (a %.2f)" % [p, MapaCamara.transitable(p)])
	# Altos solo al norte y al oeste de la cámara; al sur y al este, a 1 m como mucho.
	for m: Array in MapaCamara.MUROS:
		var alto: float = m[2]
		var c: Vector2 = (m[0] as Array)[(m[0] as Array).size() - 1]
		if alto == MapaCamara.ALTO_MURO:
			comprobar(c.x < 12.0 or c.y < 14.0, "los muros altos están al norte o al oeste", str(c))
		elif alto == MapaCamara.ALTO_PRETIL:
			comprobar(alto <= 1.0, "los del sur y el este miden 1 m como mucho")


## Entre dos puntos pisables vecinos no hay escalón y ninguna cuesta pasa de CUESTA.
func prueba_sin_escalones_ni_cuestas() -> void:
	var zona := MapaCamara.MAPA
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
			var h := MapaCamara.altura(p) if MapaCamara.transitable(p) > 0.0 else NAN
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
	var campo := CampoCamara.new()
	var sube := tan(deg_to_rad(VISTA))
	var tapados: Array[String] = []
	var zona := MapaCamara.MAPA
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
	var campo := CampoCamara.new()
	casi(campo.h(Vector2(20, 18)), 10.0, "la cámara está a +10", 0.02)
	casi(campo.h(Vector2(15, 43)), 8.5, "el pasillo, a +8,5", 0.02)
	comprobar(campo.s(Vector2(20, 18)) > 0.0 and campo.s(Vector2(40, 18)) < 0.0, "fuera de la cámara no se pisa")
	comprobar(campo.h(Vector2(31, 18)) < 10.0 and campo.h(Vector2(31, 18)) > 5.0, "pasado el pretil hay ladera, no un cortado",
			"Y %.1f" % campo.h(Vector2(31, 18)))
	casi(campo.h(Vector2(45, 18)), 0.0, "y lejos está a ras", 0.3)


func prueba_corro_y_puestos() -> void:
	iguales(MapaCamara.LACAYOS.size(), 9, "nueve esqueletos")
	var pila := MapaCamara.PILA
	for l: Array in MapaCamara.LACAYOS:
		var corro: Vector2 = l[2]
		comprobar(MapaCamara.zona_en(corro) == &"t3_camara" and MapaCamara.transitable(corro) > 0.3,
				"%s está en su sitio del corro, en la cámara" % l[0], "%s" % corro)
		comprobar(corro.distance_to(pila) < 4.2 and corro.distance_to(pila) > 2.5, "%s está en torno a la pila" % l[0],
				"a %.2f m" % corro.distance_to(pila))
		var puesto: Vector2 = l[3]
		if puesto != Vector2.ZERO:
			comprobar(MapaCamara.zona_en(puesto) == &"t3_camara" and MapaCamara.transitable(puesto) > 0.3,
					"%s tiene su puesto en lo pisable" % l[0], "%s" % puesto)
	for p: Vector2 in MapaCamara.PUESTOS_MAGO:
		comprobar(MapaCamara.transitable(p) > 0.3, "el puesto %s del mago es pisable" % p)
	comprobar(MapaCamara.transitable(MapaCamara.MAGO_CORRO) > 0.3, "el mago empieza en la cámara")
	for p: Vector2 in [MapaCamara.UMBRAL_A, MapaCamara.UMBRAL_B, MapaCamara.PARADA_CINEMATICA]:
		comprobar(MapaCamara.transitable(p) > 0.0, "%s está en lo pisable" % p)
	for s: Array[Vector2] in [MapaCamara.SELLO_ENTRADA, MapaCamara.SELLO_SALIDA]:
		iguales(s[0].y, s[1].y, "el sello es horizontal")
		casi(absf(s[1].x - s[0].x), 4.0, "el sello cierra los 4 m del camino", 0.01)
	comprobar(MapaCamara.SELLO_ENTRADA[0].y > MapaCamara.UMBRAL_A.y, "el sello de entrada queda a la espalda del umbral")
	comprobar(MapaCamara.SELLO_SALIDA[0].y < MapaCamara.PUESTOS_MAGO[0].y, "el de salida queda al norte de la sala")
