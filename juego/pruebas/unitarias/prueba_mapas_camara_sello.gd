extends "res://pruebas/prueba.gd"
## Mapas de la cámara, la cámara de noche y el sello, y la costura entre tramos.


# ══ de prueba_mapa_camara ══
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


# ══ de prueba_mapa_camara_atmosfera ══
## Los campos grabados (m): [eje del muro, desde, hasta, alto desde, alto hasta]. «o» = muro oeste (z), «n» = muro norte (x).
const CAMPOS := [["o", 19.2, 22.4, 10.95, 12.95], ["o", 13.6, 16.8, 10.95, 12.95],
		["n", 15.3, 16.7, 10.95, 13.35], ["n", 23.3, 24.7, 10.95, 13.35]]
const CAMINO_SALIDA := 0.6  ## m que el derrumbe deja libres a cada lado del camino


func _en_campo(p: Vector3, holgura := 0.0) -> bool:
	for c: Array in CAMPOS:
		var en_muro: bool = (p.x < 12.7) if c[0] == "o" else (p.z > 9.7 and p.z < 10.6)
		var a: float = p.z if c[0] == "o" else p.x
		if en_muro and a > c[1] - holgura and a < c[2] + holgura and p.y > c[3] - holgura and p.y < c[4] + holgura:
			return true
	return false


func prueba_suelo_limpio() -> void:
	for r: Array in MapaCamaraAtmosfera.RAICES:
		for p: Vector3 in r[1]:
			var xz := Vector2(p.x, p.z)
			if p.y - MapaCamara.altura(xz) < 0.6:
				comprobar(MapaCamaraAtmosfera.admite_estorbo(xz), "raíz a ras de suelo junto a un muro", str(p))
	for l: Array in MapaCamaraAtmosfera.LOSAS:
		comprobar(MapaCamaraAtmosfera.admite_estorbo(l[0]), "losa levantada junto a un muro", str(l[0]))
	for h: Array in MapaCamaraAtmosfera.HIEDRA:
		var c: Vector3 = h[0]
		if c.y - h[2] * 0.5 - MapaCamara.altura(Vector2(c.x, c.z)) < 0.6:
			comprobar(MapaCamaraAtmosfera.admite_estorbo(Vector2(c.x, c.z)), "hiedra a ras de suelo junto a un muro", str(c))
	iguales(MapaCamaraAtmosfera.admite_estorbo(MapaCamara.PILA), false, "la pila no admite estorbos")
	iguales(MapaCamaraAtmosfera.admite_estorbo(MapaCamara.CENTRO_SALA), false, "el centro de la sala, limpio")


func prueba_nada_sobre_los_grabados() -> void:
	for r: Array in MapaCamaraAtmosfera.RAICES:
		for p: Vector3 in r[1]:
			comprobar(not _en_campo(p), "una raíz no cruza un grabado", str(p))
	for h: Array in MapaCamaraAtmosfera.HIEDRA:
		var c: Vector3 = h[0]
		# La caja de la mata, con un poco de holgura, no toca ningún campo.
		for dx: float in [-0.5, 0.5]:
			for dy: float in [-0.5, 0.5]:
				for dz: float in [-0.5, 0.5]:
					var esquina := c + Vector3(dx * h[1], dy * h[2], dz * h[3])
					comprobar(not _en_campo(esquina), "la hiedra no cubre un grabado", str(esquina))


func prueba_derrumbe_fuera_del_camino() -> void:
	for d: Array in MapaCamaraAtmosfera.DERRUMBE:
		var p: Vector2 = d[0]
		var radio := maxf((d[2] as Vector3).x, (d[2] as Vector3).z) * 0.5
		comprobar(MapaCamara.transitable(p) < -(radio + CAMINO_SALIDA - 0.5), "sillar fuera del camino de salida", str(p))
		comprobar(p.y < MapaCamara.ARCO.y, "sillar al norte del arco", str(p))


func prueba_nombres_de_los_fuegos() -> void:
	var nombres: Array = []
	for f: Array in MapaCamaraAtmosfera.FUEGOS:
		nombres.append(f[0])
	for i in MapaCamara.BRASEROS.size():
		comprobar("LuzBrasero%d" % (i + 1) in nombres, "BraserosCamara busca LuzBrasero%d" % (i + 1))
	comprobar("LuzAntorcha" in nombres, "la antorcha del recodo tiene luz")
	var con_sombra := 0
	for f: Array in MapaCamaraAtmosfera.FUEGOS:
		if f[5]:
			con_sombra += 1
	comprobar(con_sombra <= 1, "como mucho un brasero con sombra", "con sombra: %d" % con_sombra)


func prueba_emisores_con_nombre() -> void:
	var vistos := {}
	for e: Array in MapaCamaraAtmosfera.EMISORES + MapaCamaraAtmosfera.EMISORES_MUDOS:
		comprobar(not vistos.has(e[0]), "nombre de emisor único", str(e[0]))
		vistos[e[0]] = true
	comprobar(vistos.has("CantoRitual"), "el cántico tiene emisor (mudo)")


func prueba_el_pasillo_sigue_transitable() -> void:
	# Lo que está en el camino es bajo (se pasa por encima) y las raíces, la hiedra y las losas no lo cruzan.
	for s: Array in MapaCamaraAtmosfera.SILLARES_PASILLO:
		var p: Vector2 = s[0]
		if MapaCamara.transitable(p) > 0.0:
			comprobar((s[2] as Vector3).y <= 0.25, "un sillar dentro del camino es bajo", str(p))
			comprobar(MapaCamara.transitable(p) < 1.0, "y se queda en el borde del camino", str(p))
	for l: Array in MapaCamaraAtmosfera.LOSAS_PASILLO:
		comprobar(MapaCamara.transitable(l[0]) < 1.2, "una losa levantada junto a un muro", str(l[0]))
	for r: Array in MapaCamaraAtmosfera.RAICES_PASILLO:
		for p: Vector3 in r[1]:
			var altura_suelo := MapaCamara.altura(Vector2(p.x, p.z))
			comprobar(p.y - altura_suelo > 0.15, "una raíz del pasillo no se arrastra por el suelo", str(p))
			comprobar(not (p.x > 8.4 and p.x < 14.6 and p.z > 40.9 and p.z < 41.2 and p.y > 7.8 and p.y < 10.0),
					"una raíz no tapa el panel de relieve", str(p))
	for h: Array in MapaCamaraAtmosfera.HIEDRA_PASILLO:
		var c: Vector3 = h[0]
		var tapa_panel: bool = c.z < 41.3 and c.z > 40.8 and absf(c.x - 11.5) < 3.2 + h[1] * 0.5 and c.y - h[2] * 0.5 < 10.0 and c.y + h[2] * 0.5 > 7.8
		comprobar(not tapa_panel or c.y - h[2] * 0.5 >= 10.0, "la hiedra no tapa el panel de relieve", str(c))


# ══ de prueba_mapa_sello ══
const PASO_mapa_sello := 0.25
const CUESTA_mapa_sello := 16.5  ## grados
const VISTA_mapa_sello := 35.264  ## grados: lo que baja la cámara


func prueba_alturas_de_la_tabla_mapa_sello() -> void:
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


func prueba_beats_en_lo_pisable_mapa_sello() -> void:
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


func prueba_muros_mapa_sello() -> void:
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


## Entre dos puntos pisables vecinos no hay escalón y ninguna cuesta pasa de CUESTA_mapa_sello.
func prueba_sin_escalones_ni_cuestas_mapa_sello() -> void:
	var zona := MapaSello.MAPA
	var tope := tan(deg_to_rad(CUESTA_mapa_sello))
	var nx := int(zona.size.x / PASO_mapa_sello) + 1
	var antes := PackedFloat32Array()
	antes.resize(nx)
	antes.fill(NAN)
	var peor := 0.0
	var donde := Vector2.ZERO
	for j in int(zona.size.y / PASO_mapa_sello) + 1:
		var izq := NAN
		for i in nx:
			var p := zona.position + Vector2(i, j) * PASO_mapa_sello
			var h := MapaSello.altura(p) if MapaSello.transitable(p) > 0.0 else NAN
			for otra: float in [izq, antes[i]]:
				if not is_nan(h) and not is_nan(otra) and absf(h - otra) / PASO_mapa_sello > peor:
					peor = absf(h - otra) / PASO_mapa_sello
					donde = p
			antes[i] = h
			izq = h
	comprobar(peor <= tope + 0.005, "no hay escalones ni cuestas de más de %.1f°" % CUESTA_mapa_sello,
			"%.1f° en %s" % [rad_to_deg(atan(peor)), donde])


## Marcha desde cada punto pisable hacia la cámara (al sureste y hacia arriba): ningún terreno se cruza.
func prueba_nada_tapa_mapa_sello() -> void:
	var campo := CampoSello.new()
	var sube := tan(deg_to_rad(VISTA_mapa_sello))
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


func prueba_ladera_mapa_sello() -> void:
	var campo := CampoSello.new()
	casi(campo.h(Vector2(32, 18)), 11.5, "la sala está a +11,5", 0.02)
	casi(campo.h(Vector2(20, 44)), 10.0, "el pasillo bajo, a +10", 0.02)
	comprobar(campo.s(Vector2(32, 18)) > 0.0 and campo.s(Vector2(45, 18)) < 0.0, "fuera de la sala no se pisa")
	comprobar(campo.h(Vector2(43, 18)) < 11.5 and campo.h(Vector2(43, 18)) > 6.0, "al este hay ladera, no un cortado",
			"Y %.1f" % campo.h(Vector2(43, 18)))
	comprobar(campo.h(Vector2(32, 0.5)) < 11.5 and campo.h(Vector2(32, 0.5)) > 6.0, "al norte del mirador cae el acantilado",
			"Y %.1f" % campo.h(Vector2(32, 0.5)))
	casi(campo.h(Vector2(-3, 30)), 0.0, "y lejos está a ras", 0.3)


# ══ de prueba_tramos ══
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


# --- La costura con el tramo 3 (t3-greybox) ---------------------------------------------------------------

## El mundo en el que cada tramo local «p» es una celda.
func _mundo_3(p: Vector2) -> Vector2:
	return p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)


## Del final de la sala del foso, por la forma «salida» del tramo 2 y el pasillo del tramo 3: se camina de continuo.
func prueba_costura_del_pasillo() -> void:
	var n := NivelTutorial.new()
	var peor_s := INF
	var peor_h := 0.0
	var x := 7.0
	while x <= 16.0:
		var m := n.muestra(_mundo_3(Vector2(x, 43)))
		peor_s = minf(peor_s, m.x)
		peor_h = maxf(peor_h, absf(m.y - 8.5))
		x += 0.1
	comprobar(peor_s > 1.4, "el pasillo del tramo 3 sigue a la salida del tramo 2, con holgura (≥ 1,4 m a cada lado)", "%.2f m" % peor_s)
	comprobar(peor_h < 0.02, "y a Y +8,5, sin escalón", "%.3f m" % peor_h)
	n.free()


## Las celdas de la cámara, el pasillo (desde x = 11) y la salida son del tramo 3, no del 2 (que llega a x = 11).
func prueba_dueno_de_la_camara() -> void:
	var n := NivelTutorial.new()
	for p: Vector2 in [Vector2(12.25, 18), Vector2(12.75, 20), Vector2(12.5, 14), Vector2(11.5, 43), Vector2(11.25, 41.5),
			Vector2(20, 18), Vector2(27, 18), Vector2(20, 30), Vector2(20, 5), Vector2(20, 1)]:
		iguales(n.dueno(_mundo_3(p)), n.camara, "la celda %s es del tramo 3" % p)
	iguales(n.dueno(_mundo_3(Vector2(10.5, 43))), n.santuario, "y la de x = 10,5, del santuario")
	n.free()


## Ni el suelo ni la ladera del tramo 2 pisan la cámara: en lo pisable manda el tramo 3.
func prueba_camara_sin_restos_del_tramo_2() -> void:
	var n := NivelTutorial.new()
	for p: Vector2 in [Vector2(12.5, 18), Vector2(13, 14), Vector2(12.5, 22), Vector2(14, 12), Vector2(20, 18)]:
		var m := n.muestra(_mundo_3(p))
		casi(m.y, 10.0, "la altura en %s es la de la cámara" % p, 0.05)
		comprobar(m.x > 0.0, "y es pisable", "%s" % p)
		iguales(n.zona_en(Vector3(_mundo_3(p).x, 10, _mundo_3(p).y)), &"t3_camara", "de la zona t3_camara en %s" % p)
	n.free()


# ══ vista-arcana: los datos arcanos de la cámara de la llama ══
func prueba_datos_arcanos() -> void:
	var octogono := MapaCamara.ARCANO_ORATORIO
	iguales(MapaCamara.ARCANO_VASIJAS.size(), 9, "nueve vasijas en el oratorio")
	iguales(MapaCamara.ARCANO_ORO.size(), 9, "un dato de oro por vasija")
	for n: int in MapaCamara.ARCANO_ORO:
		comprobar(n >= 2 and n <= 4, "cada vasija lleva de 2 a 4 monedas", str(n))
	for v: Vector2 in MapaCamara.ARCANO_VASIJAS:
		comprobar(Geometry2D.is_point_in_polygon(v, octogono), "la vasija %s está dentro del oratorio" % v)
		comprobar(v.distance_to(MapaCamara.ARCANO_ALTAR) > 1.0, "la vasija %s no pisa el altar" % v)
	comprobar(Geometry2D.is_point_in_polygon(MapaCamara.ARCANO_LLAMITA, octogono), "la llamita está en el oratorio")
	iguales(MapaCamara.ARCANO_LLAMITA, MapaCamara.ARCANO_ALTAR, "la llamita está sobre el altar")
	casi(MapaCamara.ARCANO_ALTURA, MapaCamara.ALTURA_CAMARA, "el puente y el oratorio flotan a la altura de la cámara")
	# El pretil arcano cierra justo el hueco que dejan los dos trozos fijos del pretil este.
	var este: Array = MapaCamara.MUROS[2]
	var sur: Array = MapaCamara.MUROS[3]
	casi((este[0] as Array)[1].y + MapaCamara.ARCANO_PRETIL_GROSOR * 0.5, MapaCamara.ARCANO_PRETIL[0].y, "el pretil fijo del norte acaba donde empieza el arcano")
	casi((sur[0] as Array)[0].y - MapaCamara.ARCANO_PRETIL_GROSOR * 0.5, MapaCamara.ARCANO_PRETIL[1].y, "el pretil fijo del sur empieza donde acaba el arcano")
	# Las huellas: el puente nace en el borde de la cámara y entra en el oratorio; nada arcano pisa lo caminable salvo la costura.
	var huellas := MapaCamara.huellas_arcanas()
	iguales(huellas.size(), 2, "dos huellas: el puente y el oratorio")
	comprobar(MapaCamara.en_huella_arcana(Vector2(31, 18), 0.0) and MapaCamara.en_huella_arcana(Vector2(37, 18), 0.0), "el puente y el oratorio están en la huella")
	comprobar(not MapaCamara.en_huella_arcana(Vector2(20, 18), 2.0), "el centro de la cámara no es huella arcana")
	comprobar(MapaCamara.en_huella_arcana(Vector2(42.0, 18), MapaCamara.ARCANO_MARGEN_ARBOL), "a 1,5 m del oratorio no se planta un árbol")
	comprobar(not MapaCamara.en_huella_arcana(Vector2(45.0, 18), MapaCamara.ARCANO_MARGEN_ARBOL), "más lejos sí")


# ══ t4-atmosfera: los datos de la noche del tramo 4 ══
func _punto_suelo(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func prueba_sello_atmosfera_luces() -> void:
	var con_sombra := 0
	for i in MapaSelloAtmosfera.HACES.size():
		if i == MapaSelloAtmosfera.HAZ_SOMBRA:
			con_sombra += 1
	for f: Array in MapaSelloAtmosfera.FUEGOS:
		if f[5]:
			con_sombra += 1
	iguales(con_sombra, 1, "una sola luz con sombra en el tramo 4 (la luna de la sala)")
	var haz: Array = MapaSelloAtmosfera.HACES[MapaSelloAtmosfera.HAZ_SOMBRA]
	comprobar(Geometria.distancia_poligono(haz[0], MapaSello.SALA) > haz[1], "el haz con sombra cae dentro de la sala", str(haz[0]))
	for h: Array in MapaSelloAtmosfera.HACES:
		comprobar(MapaSello.transitable(h[0]) > 0.0, "el haz de luna cae sobre lo pisable", str(h[0]))
	# La antorcha no alumbra el relieve: su luz no llega a él.
	var alcance: float = MapaSelloAtmosfera.FUEGOS[0][4]
	var medio := (MapaSello.RELIEVE[0] + MapaSello.RELIEVE[1]) * 0.5
	comprobar(MapaSelloAtmosfera.ANTORCHA.distance_to(medio) > alcance + 1.0, "la antorcha no alumbra el relieve",
			"a %.1f m" % MapaSelloAtmosfera.ANTORCHA.distance_to(medio))
	comprobar(MapaSello.transitable(MapaSelloAtmosfera.ANTORCHA) > 0.0, "el mástil de la antorcha está en el pasillo, delante del muro")
	comprobar(MapaSelloAtmosfera.ALCANCE_LUZ_CRISTAL <= 4.0, "la luz de cada cristal alcanza 4 m como mucho")
	var c := MapaSelloAtmosfera.COLOR_COBALTO
	comprobar(c.b > c.r * 2.0 and c.b > c.g, "las luces del sello son cobalto, no blancas")


func prueba_sello_atmosfera_no_estorba() -> void:
	for r: Array in MapaSelloAtmosfera.RAICES:
		for p: Vector3 in r[1]:
			var xz := _punto_suelo(p)
			comprobar(not MapaSelloAtmosfera.cerca_del_relieve(xz), "una raíz no toca el relieve", str(p))
			if p.y < 0.6:
				comprobar(MapaSelloAtmosfera.admite_estorbo(xz), "raíz a ras de suelo en un sitio que la admite", str(p))
	for h: Array in MapaSelloAtmosfera.HIEDRA:
		var c: Vector3 = h[0]
		comprobar(not MapaSelloAtmosfera.cerca_del_relieve(_punto_suelo(c)), "la hiedra no cubre el relieve", str(c))
		if c.y - h[2] * 0.5 < 0.6:
			comprobar(MapaSelloAtmosfera.admite_estorbo(_punto_suelo(c)), "hiedra a ras de suelo en un sitio que la admite", str(c))
	for l: Array in MapaSelloAtmosfera.LOSAS:
		comprobar(MapaSelloAtmosfera.admite_estorbo(l[0]), "losa levantada en un sitio que la admite", str(l[0]))
	for d: Array in MapaSelloAtmosfera.SILLARES:
		comprobar(MapaSelloAtmosfera.admite_estorbo(d[0]), "sillar en un sitio que lo admite", str(d[0]))
		var tam: Vector3 = d[2]
		if MapaSello.transitable(d[0]) > 0.0:
			comprobar(tam.y <= 0.35, "un sillar dentro del camino no pasa de 0,35 m", str(d[0]))
	for m: Array in MapaSelloAtmosfera.MUSGO:
		comprobar(MapaSelloAtmosfera.admite_estorbo(m[0]), "musgo en un sitio que lo admite", str(m[0]))


func prueba_sello_atmosfera_zonas_vedadas() -> void:
	iguales(MapaSelloAtmosfera.admite_estorbo(Vector2(32, 19.5)), false, "el centro de la sala, limpio")
	for ped: Array in MapaSello.PEDESTALES:
		iguales(MapaSelloAtmosfera.admite_estorbo(ped[0]), false, "el pedestal no admite estorbos")
		iguales(MapaSelloAtmosfera.admite_estorbo(ped[0] + Vector2(0, 2.0)), false, "ni su anillo vedado")
	var medio := (MapaSello.RELIEVE[0] + MapaSello.RELIEVE[1]) * 0.5
	iguales(MapaSelloAtmosfera.admite_estorbo(medio), false, "el relieve no admite nada delante")
	iguales(MapaSelloAtmosfera.admite_estorbo(medio + Vector2(0.5, 0.5)), false, "ni a su pie")
	comprobar(MapaSelloAtmosfera.en_linea_de_tiro(Vector2(29.0, 20.0)), "la franja hacia el cristal oeste cuenta como línea de tiro")
	comprobar(not MapaSelloAtmosfera.en_linea_de_tiro(Vector2(23.5, 22.0)), "el muro oeste de la sala queda fuera de la línea de tiro")
	# Los emisores tienen nombre único y los dos sitios mudos del documento de audio existen.
	var vistos := {}
	for e: Array in MapaSelloAtmosfera.EMISORES + MapaSelloAtmosfera.EMISORES_MUDOS:
		comprobar(not vistos.has(e[0]), "nombre de emisor único", str(e[0]))
		vistos[e[0]] = true
	for n: String in ["VientoAcantilado", "ValleLejano", "GoteoPasillo"]:
		comprobar(vistos.has(n), "el emisor mudo %s existe" % n)
	for e: Array in MapaSelloAtmosfera.EMISORES:
		comprobar(Sonidos.EVENTOS.has(e[3]), "el evento %s existe en Sonidos" % e[3])
