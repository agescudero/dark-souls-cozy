extends "res://pruebas/prueba.gd"
## La panorámica de Lordania (t4-panoramica): el guion de cámara (fases, rumbo, cabeceo, paralaje), los 16 lugares del DEL_JSON en
## su rumbo y su capa, las luces y las copas del bosque (C1).

const DEL_JSON := {
	&"poblado": [-5, &"C2"], &"cruce": [-3, &"C2"], &"puertas": [-2, &"C3"], &"camino_real": [-15, &"C4"],
	&"montana_oculta": [12, &"C4"], &"silla": [20, &"C4"], &"galen_lorian": [24, &"C5"], &"castillo": [39, &"C5"],
	&"tundra": [50, &"C3"], &"catedral": [59, &"C3"], &"fiordo": [-37, &"C3"], &"atalaya": [-54, &"C3"],
	&"silvafauces": [-39, &"C4"], &"valle": [-74, &"C2"], &"pesquero": [-106, &"C3"], &"cementerio": [-109, &"C3"],
}


func prueba_fases_y_tiempos() -> void:
	var g := GuionPanoramica.new()
	iguales(g.fase(0.0), GuionPanoramica.Fase.PASEO, "t = 0: paseo hasta asomarse")
	iguales(g.fase(1.9), GuionPanoramica.Fase.ABRE, "1,8–2,4 s: se abre y se corta a la cámara de vista")
	iguales(g.fase(2.4), GuionPanoramica.Fase.BARRIDO, "2,4 s: empieza el barrido")
	iguales(g.fase(9.6), GuionPanoramica.Fase.VUELTA, "9,6 s: vuelta al poblado")
	iguales(g.fase(11.6), GuionPanoramica.Fase.QUIETA, "11,6 s: quieta sobre las luces")
	iguales(g.fase(14.0), GuionPanoramica.Fase.FIN, "14,0 s: fin")
	casi(g.duracion(), 14.0, "dura 14,0 s")
	casi(g.duracion(g.t_asomado), 12.2, "la repetición desde 1,8 s dura 12,2 s")


func prueba_poses_de_los_encuadres() -> void:
	var g := GuionPanoramica.new()
	casi(g.rumbo(2.4), -80.0, "encuadre A: rumbo −80° en 2,4 s")
	casi(g.rumbo(9.6), 40.0, "encuadre B: rumbo +40° en 9,6 s")
	casi(g.rumbo(11.6), -5.0, "encuadre C: rumbo −5° en 11,6 s")
	casi(g.rumbo(13.0), -5.0, "y se queda en C")
	casi(g.rumbo(0.0), -80.0, "antes de A, quieta en −80°")
	casi(g.cabeceo(2.4), 11.0, "cabeceo +11° en A")
	casi(g.cabeceo(9.6), 11.0, "cabeceo +11° en B")
	casi(g.cabeceo(11.6), -14.0, "cabeceo −14° desde 11,6 s")
	casi(g.cabeceo(14.0), -14.0, "y se queda")
	casi(g.lateral(9.6) - g.lateral(2.4), 2.0, "2 m de desplazamiento lateral en el barrido")
	casi(g.lateral(2.4), -1.0, "de −1 m…")
	casi(g.lateral(9.6), 1.0, "…a +1 m")


func prueba_barrido_monotono_y_suave() -> void:
	var g := GuionPanoramica.new()
	var antes := g.rumbo(2.4)
	var monotono := true
	var salto := 0.0
	for k in range(1, 73):
		var t := 2.4 + k * 0.1
		var r := g.rumbo(t)
		monotono = monotono and r >= antes - 0.0001
		salto = maxf(salto, absf(r - antes))
		antes = r
	comprobar(monotono, "el barrido nunca retrocede")
	comprobar(salto < 4.0, "y sin saltos (el máximo por 0,1 s es %.2f°)" % salto)
	comprobar(absf(g.rumbo(2.45) - g.rumbo(2.4)) < 0.01, "arranca suave (derivada casi cero)")
	comprobar(absf(g.rumbo(9.6) - g.rumbo(9.55)) < 0.01, "y frena suave")
	var c0 := g.cabeceo(9.6)
	var c_bajan := true
	for k in range(1, 21):
		var c := g.cabeceo(9.6 + k * 0.1)
		c_bajan = c_bajan and c <= c0 + 0.0001
		c0 = c
	comprobar(c_bajan, "el cabeceo solo baja en la vuelta")


func prueba_direccion() -> void:
	var n := GuionPanoramica.direccion(0.0, 0.0)
	comprobar(n.distance_to(Vector3(0, 0, -1)) < 0.001, "rumbo 0° mira al norte (−Z)")
	var e := GuionPanoramica.direccion(90.0, 0.0)
	comprobar(e.distance_to(Vector3(1, 0, 0)) < 0.001, "rumbo +90° mira al este (+X)")
	var arriba := GuionPanoramica.direccion(0.0, 30.0)
	comprobar(arriba.y > 0.49 and arriba.y < 0.51, "cabeceo positivo mira arriba")


func prueba_lugares_del_json() -> void:
	iguales(MapaPanoramica.LUGARES.size(), 16, "hay 16 lugares")
	for id: StringName in DEL_JSON:
		var datos: Array = DEL_JSON[id]
		var l := MapaPanoramica.lugar(id)
		comprobar(not l.is_empty(), "existe el lugar %s" % id)
		if l.is_empty():
			continue
		comprobar(absf((l[1] as float) - float(datos[0])) <= 1.0, "%s está en su rumbo (%d°)" % [id, datos[0]], str(l[1]))
		iguales(l[2], datos[1], "%s está en su capa %s" % [id, datos[1]])
		var rumbo := l[1] as float
		comprobar(rumbo >= MapaPanoramica.ARCO_DESDE and rumbo <= MapaPanoramica.ARCO_HASTA, "%s cae dentro del arco del telón" % id)


func prueba_siluetas_dentro_del_telon() -> void:
	for l: Array in MapaPanoramica.LUGARES:
		for poli: PackedVector2Array in MapaPanoramica.poligonos(l[0] as StringName):
			var dentro := not Geometry2D.triangulate_polygon(poli).is_empty()
			for p in poli:
				dentro = dentro and p.x >= MapaPanoramica.ARCO_DESDE and p.x <= MapaPanoramica.ARCO_HASTA \
						and p.y >= MapaPanoramica.ELEV_MIN and p.y <= MapaPanoramica.ELEV_MAX
			comprobar(dentro, "la silueta de %s se puede triangular y cabe en el telón" % l[0])


func prueba_horizonte_y_collado() -> void:
	comprobar(MapaPanoramica.horizonte(&"C4", 20.0) < MapaPanoramica.horizonte(&"C4", 35.0) - 1.5, "el collado baja el horizonte de C4 a +20°")
	comprobar(MapaPanoramica.horizonte(&"C2", 0.0) < MapaPanoramica.horizonte(&"C5", 0.0), "los telones lejanos quedan más altos")
	for capa: StringName in MapaPanoramica.CAPAS:
		var d := MapaPanoramica.DISTANCIAS[capa] as float
		comprobar(d >= 600.0 and d <= 5000.0, "la capa %s está a %.0f m" % [capa, d])


## Las luces salen de `luces.json` (arte-panoramica-lordania): 40 del poblado en C2, 3 del cruce, 9 del pesquero, humo y neblina aparte.
func prueba_luces() -> void:
	var luces := MapaPanoramica.luces()
	var calidas_poblado := 0
	var cruce := 0
	var pesquero := 0
	var blancas := 0
	var humo_titila := 0
	var capas_raras := 0
	for l: Dictionary in luces:
		var c := l["color"] as Color
		if c.r > 0.95 and c.g > 0.95 and c.b > 0.95:
			blancas += 1
		if not MapaPanoramica.DISTANCIAS.has(l["capa"]):
			capas_raras += 1
		var id := String(l["id"])
		var tipo := String(l["tipo"])
		if tipo != "" and (l["frecuencia"] as float) > 0.0:
			humo_titila += 1
		if tipo == "" and id.begins_with("poblado_") and l["capa"] == &"C2" and c.r > c.b * 1.5:
			calidas_poblado += 1
		elif id.begins_with("cruce_"):
			cruce += 1
		elif id.begins_with("pesquero_"):
			pesquero += 1
	iguales(blancas, 0, "ninguna luz es blanco puro")
	iguales(capas_raras, 0, "toda luz está en una capa conocida")
	iguales(calidas_poblado, 40, "el poblado lleva 40 luces cálidas")
	iguales(cruce, 3, "el cruce, 3")
	iguales(pesquero, 9, "el pueblo pesquero, 9")
	iguales(humo_titila, 0, "el humo y la neblina no titilan")
	iguales(luces.size(), 69, "69 luces lejanas en total (luces.json)")
	iguales(MapaPanoramica.luces().size(), luces.size(), "son deterministas")
	comprobar((MapaPanoramica.LUNA["color"] as Color).r < 0.95, "la luna es azul pálido, no blanca")


## El arte definitivo está enchufado: los archivos existen con el nombre que se carga (cazaría un `telon_c2.png` que no existe).
func prueba_arte_enchufado() -> void:
	for capa: StringName in MapaPanoramica.CAPAS:
		var ruta := TelonPanoramica.new(capa).ruta_textura()
		comprobar(ResourceLoader.exists(ruta), "existe la textura de %s" % capa, ruta)
	comprobar(ResourceLoader.exists(TelonPanoramica.RUTA_AULLIDO), "existe aullido.png", TelonPanoramica.RUTA_AULLIDO)
	comprobar(FileAccess.file_exists(MapaPanoramica.RUTA_LUCES), "existe luces.json", MapaPanoramica.RUTA_LUCES)


## La malla con arte cubre el sector del arte (−120…+75° × −15…+30,24°) con las filas lineales en tan(elevación).
func prueba_malla_del_arte() -> void:
	casi(MapaPanoramica.ARTE_ELEV_MIN, -15.0, "el borde inferior del arte")
	casi(MapaPanoramica.ARTE_ELEV_MAX, 30.24, "el borde superior del arte", 0.02)
	var telon := TelonPanoramica.new(&"C3")
	var malla := telon.malla_con_arte()
	var arrays := malla.surface_get_arrays(0)
	var v := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var uv := arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
	var d := telon.distancia()
	var tan_bajo := tan(deg_to_rad(MapaPanoramica.ARTE_ELEV_MIN))
	var tan_alto := tan(deg_to_rad(MapaPanoramica.ARTE_ELEV_MAX))
	var mal := 0
	var el_min := 1000.0
	var el_max := -1000.0
	var rumbo_min := 1000.0
	var rumbo_max := -1000.0
	for i in v.size():
		var p := v[i]
		var el := rad_to_deg(asin(p.y / d))
		var rumbo := rad_to_deg(atan2(p.x, -p.z))
		el_min = minf(el_min, el)
		el_max = maxf(el_max, el)
		rumbo_min = minf(rumbo_min, rumbo)
		rumbo_max = maxf(rumbo_max, rumbo)
		if el < MapaPanoramica.ARTE_ELEV_MIN - 0.01:  # la prolongación hacia abajo repite la última fila (v = 1)
			if not is_equal_approx(uv[i].y, 1.0):
				mal += 1
			continue
		# v lineal en tan: la tangente de la elevación de cada vértice se deduce de su v.
		var esperado := tan_alto - uv[i].y * (tan_alto - tan_bajo)
		if absf(tan(deg_to_rad(el)) - esperado) > 0.002:
			mal += 1
	iguales(mal, 0, "cada vértice tiene su v lineal en tan(elevación)")
	casi(el_min, MapaPanoramica.ARTE_ELEV_PROLONGA, "la malla se prolonga hacia abajo (última fila sujeta)", 0.05)
	casi(el_max, MapaPanoramica.ARTE_ELEV_MAX, "y al superior", 0.05)
	casi(rumbo_min, -120.0, "desde −120°", 0.05)
	casi(rumbo_max, 75.0, "hasta +75°", 0.05)
	telon.free()


## La órbita de la tercera persona (mejoras-mirador): el caballero queda en el mismo sitio de la pantalla.
func prueba_orbita_en_reposo() -> void:
	var base := Vector3(10, 5, 20)
	var pos := GuionPanoramica.orbita(base, 0.0, -14.0, 2.7, 3.8, 1.0, -14.0)
	comprobar(pos.distance_to(base + Vector3(0, 2.7, 3.8)) < 0.001, "en reposo: 2,7 m de alto y 3,8 m detrás", str(pos))


func prueba_orbita_mantiene_al_caballero_en_pantalla() -> void:
	var base := Vector3(10, 5, 20)
	var pivote := base + Vector3(0, 1.0, 0)
	var referencia := Vector3.ZERO
	var peor := 0.0
	for r: float in [0.0, -83.0, -5.0, 38.0]:
		for c: float in [-14.0, -2.0, 8.0, 11.0]:
			var pos := GuionPanoramica.orbita(base, r, c, 2.7, 3.8, 1.0, -14.0)
			var camara := Transform3D(Basis.looking_at(GuionPanoramica.direccion(r, c), Vector3.UP), pos)
			var visto := camara.affine_inverse() * pivote  # el pivote en coordenadas de la cámara
			if referencia == Vector3.ZERO:
				referencia = visto
			peor = maxf(peor, visto.distance_to(referencia))
	comprobar(peor < 0.001, "con cualquier rumbo y cabeceo el caballero está en el mismo sitio del encuadre", "%.3f" % peor)


func prueba_copas_de_c1() -> void:
	var asomo := Vector3(32.0, 10.5, 3.6)
	var ojo := asomo + Vector3(0, 2.7, 3.8)
	var copas := MapaPanoramica.copas(asomo, ojo, 7000)
	iguales(copas.size(), 7000, "7.000 árboles")
	var en_tramo := 0
	var cerca := 1.0e9
	var cima_max := -90.0
	var lejanas_min := 0.0
	var redondas := 0
	for c in copas:
		var p := Vector2(c.pie.x, c.pie.z)
		if MapaSello.MAPA.grow(MapaSello.MARGEN).has_point(p):
			en_tramo += 1
		var d := p.distance_to(Vector2(asomo.x, asomo.z))
		cerca = minf(cerca, d)
		var llano := p.distance_to(Vector2(ojo.x, ojo.z))
		var elevacion := rad_to_deg(atan2(c.pie.y + c.alto - ojo.y, llano))
		cima_max = maxf(cima_max, elevacion)
		if d > 130.0:
			lejanas_min = minf(lejanas_min, elevacion)
		redondas += 1 if c.redonda else 0
	iguales(en_tramo, 0, "ninguno en el dibujo de los tramos")
	comprobar(cerca >= 17.0, "ninguno a menos de 17 m", "%.1f" % cerca)
	comprobar(cima_max <= -13.5 + 0.01, "ninguna cima sube de −13,5° (se vería el poblado tapado)", "%.2f" % cima_max)
	comprobar(lejanas_min >= -18.0, "las lejanas llegan hasta donde acaba el arte (−15°): no queda pozo", "%.2f" % lejanas_min)
	comprobar(redondas > 2400 and redondas < 3200, "≈ 40 % de copas redondas, el resto pinos", str(redondas))


# --- La vista libre del mirador (contemplar-libre): `MiradaLibre` -------------------------------------------

func _libre(aspecto := 16.0 / 9.0) -> MiradaLibre:
	var m := MiradaLibre.new(-5.0, -14.0)
	m.fijar_limites(MiradaLibre.semicampo(43.0, aspecto))
	return m


func _girar(m: MiradaLibre, entrada: Vector2, segundos: float, dt := 1.0 / 60.0) -> void:
	var t := 0.0
	while t < segundos:
		m.actualizar(dt, entrada)
		t += dt


func prueba_libre_arranca_donde_se_pide() -> void:
	var m := _libre()
	casi(m.rumbo, -5.0, "arranca mirando al poblado (rumbo −5°)")
	casi(m.cabeceo, -14.0, "con el cabeceo del final del plano (−14°)")
	_girar(m, Vector2.ZERO, 2.0)
	casi(m.rumbo, -5.0, "sin entrada no se mueve (rumbo)")
	casi(m.cabeceo, -14.0, "ni en cabeceo")


func prueba_libre_inercia() -> void:
	var m := _libre()
	m.rumbo = m.rumbo_min  # lejos del tope derecho: que el tope blando no cuente aquí
	_girar(m, Vector2(1, 0), 0.05)
	comprobar(m.vel_rumbo > 0.0 and m.vel_rumbo < m.vel_max_rumbo * 0.5, "al empezar acelera, no salta a la velocidad máxima", "%.2f" % m.vel_rumbo)
	_girar(m, Vector2(1, 0), 1.0)
	comprobar(m.vel_rumbo > m.vel_max_rumbo * 0.95 and m.vel_rumbo <= m.vel_max_rumbo + 0.001, "con la entrada sostenida llega a la velocidad máxima", "%.2f" % m.vel_rumbo)
	_girar(m, Vector2.ZERO, 2.0)
	comprobar(absf(m.vel_rumbo) < 0.5, "al soltar, la velocidad decae a 0", "%.3f" % m.vel_rumbo)


func prueba_libre_topes_blandos_y_duros() -> void:
	var m := _libre()
	var max_vel := 0.0
	var t := 0.0
	while t < 12.0:
		m.actualizar(1.0 / 60.0, Vector2(1, 1))
		max_vel = maxf(max_vel, m.vel_rumbo)
		t += 1.0 / 60.0
	casi(m.rumbo, m.rumbo_max, "el rumbo llega al tope derecho y no lo pasa", 0.01)
	casi(m.cabeceo, m.cabeceo_max, "el cabeceo, al de arriba", 0.01)
	_girar(m, Vector2(-1, -1), 20.0)
	casi(m.rumbo, m.rumbo_min, "y al tope izquierdo", 0.01)
	casi(m.cabeceo, m.cabeceo_min, "y al de abajo", 0.01)
	# Blando: lanzado a toda velocidad hacia el tope, frena antes de llegar (sin golpe) y no lo rebasa.
	var b := _libre()
	b.rumbo = b.rumbo_max - 10.0
	b.vel_rumbo = b.vel_max_rumbo
	var vel_a_1_grado := -1.0
	var pasa := false
	t = 0.0
	while t < 6.0:
		b.actualizar(1.0 / 60.0, Vector2(1, 0))
		if vel_a_1_grado < 0.0 and b.rumbo_max - b.rumbo <= 1.0:
			vel_a_1_grado = b.vel_rumbo
		pasa = pasa or b.rumbo > b.rumbo_max + 0.0001
		t += 1.0 / 60.0
	comprobar(vel_a_1_grado >= 0.0 and vel_a_1_grado < b.vel_max_rumbo * 0.4, "a 1° del tope ya va a menos del 40 % de la velocidad máxima", "%.2f" % vel_a_1_grado)
	comprobar(not pasa, "y sin rebasarlo en ningún fotograma")
	# Duro: un paso enorme no lo saca.
	var d := _libre()
	d.actualizar(5.0, Vector2(1, 1))
	comprobar(d.rumbo <= d.rumbo_max and d.cabeceo <= d.cabeceo_max, "un fotograma de 5 s no se pasa del tope")
	var e := _libre()
	e.actualizar(5.0, Vector2(-1, -1))
	comprobar(e.rumbo >= e.rumbo_min and e.cabeceo >= e.cabeceo_min, "ni por el otro lado")


func prueba_libre_limites_por_aspecto() -> void:
	casi(MiradaLibre.semicampo(43.0, 16.0 / 9.0), 35.0, "el semicampo horizontal a 16:9 son ≈ 35°", 0.15)
	var a := _libre(16.0 / 9.0)
	var an := _libre(21.0 / 9.0)
	var c := _libre(4.0 / 3.0)
	comprobar(a.rumbo_min < -80.0 and a.rumbo_min > -86.0 and a.rumbo_max > 36.0 and a.rumbo_max < 40.0, "a 16:9 el centro va de ≈ −83° a ≈ +38°", "%.1f %.1f" % [a.rumbo_min, a.rumbo_max])
	comprobar(an.rumbo_max - an.rumbo_min < a.rumbo_max - a.rumbo_min, "a 21:9 el arco de giro se estrecha")
	comprobar(c.rumbo_max - c.rumbo_min > a.rumbo_max - a.rumbo_min, "y a 4:3 se ensancha")
	for m: MiradaLibre in [a, an, c]:
		var semi := MiradaLibre.semicampo(43.0, 16.0 / 9.0) if m == a else (MiradaLibre.semicampo(43.0, 21.0 / 9.0) if m == an else MiradaLibre.semicampo(43.0, 4.0 / 3.0))
		comprobar(m.rumbo_min - semi >= MapaPanoramica.ARCO_DESDE - 0.001 and m.rumbo_max + semi <= MapaPanoramica.ARCO_HASTA + 0.001,
				"el encuadre nunca sale del arte (±%.0f°)" % semi, "%.1f %.1f" % [m.rumbo_min - semi, m.rumbo_max + semi])
	# Con un campo mayor que el arco, se queda quieto en el centro.
	var ancho := MiradaLibre.new(0.0, 0.0)
	ancho.fijar_limites(120.0)
	casi(ancho.rumbo_min, ancho.rumbo_max, "con un campo mayor que el arco no hay giro")
	# Lo que hay que ver a 16:9: el pueblo pesquero y la Catedral con su Aullido.
	comprobar(a.rumbo_min - 35.0 <= -108.0 and (a.rumbo_min + 35.0) >= -106.0 - 0.001, "a la izquierda entran el pueblo pesquero y el cementerio (−106° y −109°)")
	comprobar(a.rumbo_max - 35.0 <= 59.0 - 9.0 and a.rumbo_max + 35.0 >= 59.0 + 9.0, "a la derecha entra la Catedral con su Aullido (59° ± 9°)")


func prueba_libre_paralaje() -> void:
	var m := _libre()
	m.rumbo = m.rumbo_min
	casi(m.lateral(), -m.paralaje * 0.5, "el paralaje va de −1 m en el extremo izquierdo")
	m.rumbo = m.rumbo_max
	casi(m.lateral(), m.paralaje * 0.5, "a +1 m en el derecho")
	m.rumbo = (m.rumbo_min + m.rumbo_max) * 0.5
	casi(m.lateral(), 0.0, "y 0 en el centro")
