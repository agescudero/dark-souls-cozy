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


func prueba_luces() -> void:
	var luces := MapaPanoramica.luces()
	var por_capa := {}
	var calidas_poblado := 0
	var blancas := 0
	for l: Dictionary in luces:
		var c := l["color"] as Color
		if c.r > 0.95 and c.g > 0.95 and c.b > 0.95:
			blancas += 1
		por_capa[l["capa"]] = int(por_capa.get(l["capa"], 0)) + 1
		if absf((l["rumbo"] as float) + 5.0) < 3.0 and c == MapaPanoramica.COLOR_CALIDO:
			calidas_poblado += 1
	iguales(blancas, 0, "ninguna luz es blanco puro")
	comprobar(calidas_poblado >= 40, "el poblado lleva unas 40 luces cálidas", str(calidas_poblado))
	comprobar(luces.size() >= 55, "y en total %d luces lejanas" % luces.size())
	iguales(MapaPanoramica.luces().size(), luces.size(), "son deterministas")
	comprobar((MapaPanoramica.LUNA["color"] as Color).r < 0.95, "la luna es azul pálido, no blanca")


func prueba_copas_de_c1() -> void:
	var asomo := Vector3(32.0, 10.5, 3.6)
	var copas := MapaPanoramica.copas(asomo, 1200, 0.32)
	iguales(copas.size(), 1200, "1.200 copas")
	var mal := 0
	var cerca := 1.0e9
	var tamano_ok := true
	for c in copas:
		var p := Vector2(c.x, c.z)
		if MapaSello.MAPA.grow(MapaSello.MARGEN).has_point(p):
			mal += 1
		cerca = minf(cerca, p.distance_to(Vector2(asomo.x, asomo.z)))
		tamano_ok = tamano_ok and c.w >= 3.0 and c.w <= 6.0
	iguales(mal, 0, "ninguna copa en el dibujo de los tramos")
	comprobar(cerca >= 20.0, "ninguna a menos de 20 m", "%.1f" % cerca)
	comprobar(tamano_ok, "copas de 3 a 6 m")
	var lejos: Vector4 = copas[0]
	for c in copas:
		if Vector2(c.x, c.z).distance_to(Vector2(asomo.x, asomo.z)) > Vector2(lejos.x, lejos.z).distance_to(Vector2(asomo.x, asomo.z)):
			lejos = c
	comprobar(lejos.y < asomo.y - 20.0, "las lejanas están mucho más abajo: baja la ladera", "%.1f" % lejos.y)
