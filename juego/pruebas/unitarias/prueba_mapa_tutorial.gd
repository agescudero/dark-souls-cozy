extends "res://pruebas/prueba.gd"
## Geometría del nivel tutorial (MapaTutorial), sin motor: medidas del mapa de Álvaro, que el recorrido de referencia
## sea transitable y no choque con nada, que el arroyo no se pise salvo por el puente, y las alturas del suelo.

const Ruta := preload("res://pruebas/datos/ruta_tutorial.gd")
const HOLGURA := 0.3  ## m: radio del caballero (0,25) y un poco más


func prueba_medidas_del_mapa() -> void:
	casi(MapaTutorial.largo_polilinea(MapaTutorial.SENDERO), 37.0, "el sendero mide unos 37 m", 2.0)
	casi(MapaTutorial.largo_polilinea(MapaTutorial.HONDONADA), 47.0, "la hondonada mide unos 47 m", 2.5)
	var r1: Array = MapaTutorial.ROCAS[0]
	var r2: Array = MapaTutorial.ROCAS[1]
	var paso: float = (r1[0] as Vector2).distance_to(r2[0]) - r1[1] - r2[1]
	casi(paso, 2.9, "el paso estrecho de ⑦ deja unos 2,8 m", 0.3)


func prueba_beats_transitables() -> void:
	# ④ (el farol junto al caballero sentado) y ⑤ (el carro) están fuera del camino a propósito.
	for b: StringName in MapaTutorial.BEATS:
		if b in [&"B04", &"B05"]:
			continue
		var s := MapaTutorial.transitable(MapaTutorial.BEATS[b])
		comprobar(s > 0.0, "%s está en lo transitable" % b, "distancia al borde %.2f" % s)


func prueba_recorrido_transitable_y_libre() -> void:
	var ruta: PackedVector2Array = Ruta.RUTA
	var peor := INF
	var donde := Vector2.ZERO
	var choques: Array[String] = []
	for i in ruta.size() - 1:
		var a := ruta[i]
		var b := ruta[i + 1]
		var n := ceili(a.distance_to(b) / 0.25)
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			var s := MapaTutorial.transitable(p)
			if s < peor:
				peor = s
				donde = p
			var obs := _obstaculo_en(p)
			if obs != "" and not obs in choques:
				choques.append(obs)
	comprobar(peor > HOLGURA, "todo el recorrido de ① a ⑮ es transitable con holgura",
			"lo más justo: %.2f m del borde en %s" % [peor, donde])
	comprobar(choques.is_empty(), "el recorrido no choca con rocas ni objetos", ", ".join(choques))


func prueba_arroyo_solo_por_el_puente() -> void:
	var dentro := 0
	for i in MapaTutorial.ARROYO.size() - 1:
		var a := MapaTutorial.ARROYO[i]
		var b := MapaTutorial.ARROYO[i + 1]
		for k in 41:
			var p := a.lerp(b, k / 40.0)
			if MapaTutorial.en_puente(p) > -0.5:
				continue
			if MapaTutorial.transitable(p) > 0.0:
				dentro += 1
	iguales(dentro, 0, "ningún punto del cauce es transitable fuera del puente")
	comprobar(MapaTutorial.transitable(MapaTutorial.PUENTE) > 1.0, "el centro del puente es transitable")


func prueba_alturas() -> void:
	var a := MapaTutorial.ARROYO
	casi(MapaTutorial.altura(a[2]), MapaTutorial.FONDO_ARROYO, "el cauce está a Y −1")
	casi(MapaTutorial.altura(Vector2(85, 22)), MapaTutorial.ALTURA_RUINAS, "las ruinas están a Y +0,5")
	casi(MapaTutorial.altura(Vector2(86, 11.5)), MapaTutorial.ALTURA_RUINAS, "la salida norte, también")
	casi(MapaTutorial.altura(Vector2(30, 8)), 0.0, "el sendero está a Y 0")
	# La rampa sube sin escalones: de x = 70 a 77, por el camino, nunca más de 5 cm por cada 25 cm.
	var antes := MapaTutorial.altura(Vector2(70, 27.2))
	var peor := 0.0
	var x := 70.25
	while x <= 77.0:
		var p := Vector2(x, lerpf(27.2, 25.9, (x - 70.0) / 7.0))
		var h := MapaTutorial.altura(p)
		peor = maxf(peor, absf(h - antes))
		antes = h
		x += 0.25
	comprobar(peor < 0.05, "la rampa a las ruinas no tiene escalones", "salto máximo %.3f m" % peor)
	# El camino baja hasta el tablero del puente: en sus extremos, el suelo queda a menos de 4 cm del tablero.
	var u := MapaTutorial.PUENTE_DIR.normalized()
	for lado: float in [-1.0, 1.0]:
		var extremo := MapaTutorial.PUENTE + u * lado * (MapaTutorial.PUENTE_TAM.x * 0.5 - 0.05)
		casi(MapaTutorial.altura(extremo), MapaTutorial.PUENTE_Y, "el suelo enrasa con el puente (%+d)" % lado, 0.04)


## Nombre del obstáculo con colisión que pisa el punto (con la holgura del caballero), o "".
func _obstaculo_en(p: Vector2) -> String:
	for r: Array in MapaTutorial.ROCAS:
		if p.distance_to(r[0]) < float(r[1]) + HOLGURA:
			return "roca en %s" % r[0]
	for o: Array in MapaTutorial.OBJETOS:
		if not o[4]:
			continue
		var c: Vector2 = o[1]
		var tam: Vector3 = o[2]
		var g := deg_to_rad(o[3] as float)
		var d := p - c
		# Giro Y de Godot: el eje x local va a (cos g, −sin g) en el plano (x, z), y el z local a (sin g, cos g).
		var lx := d.dot(Vector2(cos(g), -sin(g)))
		var lz := d.dot(Vector2(sin(g), cos(g)))
		if absf(lx) < tam.x * 0.5 + HOLGURA and absf(lz) < tam.z * 0.5 + HOLGURA:
			return o[0]
	if p.distance_to(MapaTutorial.ARBOL_HUECO[0]) < float(MapaTutorial.ARBOL_HUECO[1]) + HOLGURA:
		return "árbol hueco"
	for arbol in MapaTutorial.arboles_sentados():
		if p.distance_to(arbol) < 0.35 + HOLGURA:
			return "árbol de un caballero sentado"
	return ""


## ⑥ El esqueleto del presagio cruza por fuera de lo transitable (tras los límites: no se le puede alcanzar) y, en el
## tramo que se ve, por la arboleda muerta (sin copas que lo tapen). Empieza y acaba fuera de ella, entre las copas.
func prueba_ruta_del_presagio() -> void:
	var ruta: PackedVector2Array = MapaTutorial.RUTA_PRESAGIO
	var dentro := 0
	var total := 0
	var peor := -INF
	for i in ruta.size() - 1:
		var n := ceili(ruta[i].distance_to(ruta[i + 1]) / 0.25)
		for k in n:
			var p := ruta[i].lerp(ruta[i + 1], float(k) / n)
			peor = maxf(peor, MapaTutorial.transitable(p))
			total += 1
			if Geometry2D.is_point_in_polygon(p, MapaTutorial.ARBOLEDA_MUERTA):
				dentro += 1
	comprobar(peor < -1.0, "la ruta del presagio va por fuera de lo transitable (a más de 1 m del borde)",
			"%.2f m" % peor)
	var parte := float(dentro) / total
	comprobar(parte > 0.35 and parte < 0.6, "cruza la arboleda muerta por el centro de su carrera, no hasta el final",
			"%d de %d" % [dentro, total])
	comprobar(not Geometry2D.is_point_in_polygon(ruta[0], MapaTutorial.ARBOLEDA_MUERTA)
			and not Geometry2D.is_point_in_polygon(ruta[ruta.size() - 1], MapaTutorial.ARBOLEDA_MUERTA),
			"empieza y acaba entre las copas del bosque vivo (aparece y desaparece sin verse)")


## Zonas de enemigos (F5): el claro y las ruinas; los caminos entre ellas no son de nadie. Los checkpoints, en mitad
## del camino; CP2 ya dentro de las ruinas (al reaparecer allí, B lo tiene en su zona).
func prueba_zonas_y_checkpoints() -> void:
	var casos := {
		Vector2(42, 8): &"claro", Vector2(45, 8.5): &"claro", Vector2(35.5, 8): &"claro",
		Vector2(83, 21.5): &"ruinas", Vector2(79.3, 25.0): &"ruinas", Vector2(76, 26): &"ruinas",
		Vector2(11, 40): &"", Vector2(30.3, 8): &"", Vector2(55.1, 30.5): &"", Vector2(73, 26.5): &"",
		Vector2(86, 12.4): &"",
	}
	for p: Vector2 in casos:
		iguales(MapaTutorial.zona_en(p), casos[p], "zona de %s" % p)
	for cp: Array in MapaTutorial.CHECKPOINTS:
		var s := MapaTutorial.transitable(MapaTutorial.BEATS[cp[0]])
		comprobar(s > 1.5, "%s está en mitad del camino" % cp[0], "%.2f m al borde" % s)


## Atmósfera (F6): los haces caen en lo transitable y nunca sobre un caballero sentado; cada luz cálida está sobre su
## objeto (hoguera, faroles, antorcha, brasero) y la del brasero es la más fuerte; las luciérnagas, cerca del camino; los
## pasos suenan según lo que se pisa.
func prueba_atmosfera() -> void:
	iguales(MapaTutorial.HACES.size(), 4, "cuatro haces de luna")
	for h: Array in MapaTutorial.HACES:
		comprobar(MapaTutorial.transitable(h[0]) > 0.0, "el haz de %s cae en lo transitable" % h[0])
	# El decorado no lleva haz: la luz promete algo, y los caballeros sentados no dan nada (tarea caidos-sin-luz).
	for h: Array in MapaTutorial.HACES:
		for s: Array in MapaTutorial.SENTADOS:
			var d := (h[0] as Vector2).distance_to(MapaTutorial.objeto(s[0])[1])
			comprobar(d > float(h[1]) + 1.0, "el haz de %s no señala a %s" % [h[0], s[0]], "a %.2f m" % d)
	var objetos := {}
	for o: Array in MapaTutorial.OBJETOS:
		objetos[o[0]] = o[1]
	var objeto_de := {&"Hoguera": "Hoguera", &"FarolSentado": "Farol1", &"FarolSendero": "PosteSendero",
			&"Antorcha": "Antorcha", &"Brasero": "Brasero"}
	var mas_fuerte: StringName
	var energia := 0.0
	for l: Array in MapaTutorial.LUCES_CALIDAS:
		var o: String = objeto_de[l[0]]
		comprobar((l[1] as Vector2).distance_to(objetos[o]) < 0.05, "la luz %s está sobre su objeto (%s)" % [l[0], o])
		if float(l[3]) > energia:
			energia = l[3]
			mas_fuerte = l[0]
	iguales(mas_fuerte, &"Brasero", "el brasero es la luz cálida más fuerte")
	iguales(MapaTutorial.LUCIERNAGAS.size(), 5, "cinco nubes de luciérnagas")
	for l: Array in MapaTutorial.LUCIERNAGAS:
		comprobar(MapaTutorial.transitable(l[0]) > -3.0, "las luciérnagas de %s se ven desde el camino" % l[0])
	# Rastro de la salida: sobre el camino, empieza dentro del campamento y se aleja de la hoguera punto a punto.
	var centro: Vector2 = MapaTutorial.CAMPAMENTO[0]
	var radio: float = MapaTutorial.CAMPAMENTO[1]
	var r := MapaTutorial.RASTRO_SALIDA
	comprobar(r.size() >= 5, "el rastro de la salida tiene al menos 5 puntos")
	comprobar(r[0].distance_to(centro) < radio * 0.6 and r[r.size() - 1].distance_to(centro) > radio,
			"el rastro empieza dentro del campamento (se ve al despertar) y acaba fuera",
			"%.1f → %.1f m del centro" % [r[0].distance_to(centro), r[r.size() - 1].distance_to(centro)])
	var alejandose := true
	for i in r.size():
		comprobar(MapaTutorial.transitable(r[i]) > 0.5, "el punto %d del rastro está en el camino" % i)
		if i > 0 and r[i].distance_to(centro) <= r[i - 1].distance_to(centro):
			alejandose = false
	comprobar(alejandose, "el rastro se aleja del campamento")
	comprobar(r[r.size() - 1].distance_to(MapaTutorial.LUCIERNAGAS[0][0]) < 3.5,
			"el rastro acaba junto a la primera nube de luciérnagas")
	iguales(MapaTutorial.suelo_en(MapaTutorial.PUENTE), &"madera", "en el puente se pisa madera")
	iguales(MapaTutorial.suelo_en(Vector2(83, 21.5)), &"piedra", "en las ruinas se pisa piedra")
	iguales(MapaTutorial.suelo_en(Vector2(12, 40)), &"tierra", "en el campamento se pisa tierra")
	iguales(MapaTutorial.suelo_en(Vector2(73, 26.5)), &"tierra", "en la rampa, aún tierra")


## Tarea mejora-tutorial: 7 tiendas en corro, cada una a ≥ 1 m de cualquier otro objeto, con el centro como mucho a 0,6 m
## fuera de lo transitable (las del borde se meten a medias en el bosque, a propósito) y la huella entera a
## ≥ 1,5 m del rastro de la salida (no cierran el paso).
func prueba_tiendas() -> void:
	var tiendas: Array = MapaTutorial.OBJETOS.filter(func(o: Array) -> bool: return String(o[0]).begins_with("Tienda"))
	comprobar(tiendas.size() == 7, "hay 7 tiendas", "%d" % tiendas.size())
	var cerca: Array[String] = []
	var fuera: Array[String] = []
	var rastro: Array[String] = []
	for t: Array in tiendas:
		var puntos := _puntos_de(t)
		for o: Array in MapaTutorial.OBJETOS:
			if o == t:
				continue
			var d := INF
			for p in puntos:
				d = minf(d, _dist_a_objeto(p, o))
			if d < 1.0:
				cerca.append("%s–%s %.2f m" % [t[0], o[0], d])
		for p in puntos:
			if MapaTutorial.transitable(t[1]) <= -0.6 and not str(fuera).contains(String(t[0]) + " "):
				fuera.append("%s %.2f m" % [t[0], MapaTutorial.transitable(t[1])])
			if MapaTutorial.distancia_polilinea(p, MapaTutorial.RASTRO_SALIDA) < 1.5 and not t[0] in rastro:
				rastro.append(t[0])
	comprobar(cerca.is_empty(), "cada tienda a ≥ 1 m de los demás objetos", ", ".join(cerca))
	comprobar(fuera.is_empty(), "las tiendas, con el centro en el campamento (≤ 0,6 m fuera del borde)", ", ".join(fuera))
	comprobar(rastro.is_empty(), "las tiendas, a ≥ 1,5 m del rastro de la salida", ", ".join(rastro))


## Puntos de la huella de un objeto de OBJETOS (rejilla de 9 × 9 en su rectángulo girado).
func _puntos_de(o: Array) -> PackedVector2Array:
	var tam: Vector3 = o[2]
	var giro := -deg_to_rad(o[3] as float)  # el giro Y de Godot, visto en el plano x-z del mapa
	var r := PackedVector2Array()
	for i in 9:
		for j in 9:
			var l := Vector2((i / 8.0 - 0.5) * tam.x, (j / 8.0 - 0.5) * tam.z)
			r.append((o[1] as Vector2) + l.rotated(giro))
	return r


## Distancia de p al rectángulo girado de un objeto (0 si está dentro).
func _dist_a_objeto(p: Vector2, o: Array) -> float:
	var tam: Vector3 = o[2]
	var l := (p - (o[1] as Vector2)).rotated(deg_to_rad(o[3] as float))
	var q := Vector2(maxf(absf(l.x) - tam.x * 0.5, 0.0), maxf(absf(l.y) - tam.z * 0.5, 0.0))
	return q.length()


## Tarea mejora-tutorial: dos surcos de derrape paralelos (1,3 m), que empiezan ~5 m antes del carro viniendo del
## campamento y acaban a < 0,5 m de su caja, sin pasar por encima de ninguna caja con colisión.
func prueba_surcos() -> void:
	var surcos := MapaTutorial.surcos()
	iguales(surcos.size(), 2, "dos surcos")
	if surcos.size() != 2:
		return
	var carro: Array = []
	for o: Array in MapaTutorial.OBJETOS:
		if o[0] == "Carro":
			carro = o
	var a: PackedVector2Array = surcos[0]
	var b: PackedVector2Array = surcos[1]
	comprobar(absf(a[-1].distance_to(b[-1]) - 1.3) < 0.1 and absf(a[0].distance_to(b[0]) - 1.3) < 0.1,
			"separados 1,3 m (el ancho del carro)")
	var largo := MapaTutorial.largo_polilinea(a)
	comprobar(largo > 4.5 and largo < 6.0, "unos 5 m de largo", "%.2f m" % largo)
	var fin := maxf(_dist_a_objeto(a[-1], carro), _dist_a_objeto(b[-1], carro))
	comprobar(fin < 0.5, "acaban a < 0,5 m de la caja del carro", "%.2f m" % fin)
	comprobar(a[0].distance_to(MapaTutorial.CAMPAMENTO[0]) < a[-1].distance_to(MapaTutorial.CAMPAMENTO[0]),
			"vienen del campamento")
	var pisan: Array[String] = []
	for s: PackedVector2Array in surcos:
		for i in s.size() - 1:
			for k in 11:
				var p := s[i].lerp(s[i + 1], k / 10.0)
				for o: Array in MapaTutorial.OBJETOS:
					if o[4] and _dist_a_objeto(p, o) < 0.1 and not String(o[0]) in pisan:
						pisan.append(o[0])
	comprobar(pisan.is_empty(), "no pasan por encima de ninguna caja con colisión", str(pisan))


## Tarea mejora-tutorial: losas de las ruinas — ~6 % ausentes, ~8 % hundidas, ~25 % agrietadas (por su id, igual
## que en suelo_tutorial.gdshader); el azar es estable (los mismos valores siempre) y está en [0, 1).
func prueba_losas() -> void:
	var cuenta := {&"ausente": 0, &"hundida": 0, &"entera": 0}
	var grietas := 0
	var total := 0
	var vistos := {}
	for y in range(90, 300):
		for x in range(750, 900):
			var p := Vector2(x, y) * 0.1
			if MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS) < 0.0:
				continue
			var id := MapaTutorial.losa_en(p)
			if vistos.has(id):
				continue
			vistos[id] = true
			total += 1
			cuenta[MapaTutorial.estado_losa(id)] += 1
			if MapaTutorial.losa_agrietada(id):
				grietas += 1
	var parte := func(n: int) -> float: return float(n) / maxf(total, 1)
	comprobar(total > 300, "hay cientos de losas en las ruinas", str(total))
	comprobar(absf(parte.call(cuenta[&"ausente"]) - 0.06) < 0.025, "~6 % ausentes", "%.3f" % parte.call(cuenta[&"ausente"]))
	comprobar(absf(parte.call(cuenta[&"hundida"]) - 0.08) < 0.03, "~8 % hundidas", "%.3f" % parte.call(cuenta[&"hundida"]))
	comprobar(absf(parte.call(grietas) - 0.25) < 0.05, "~25 % agrietadas", "%.3f" % parte.call(grietas))
	var a := MapaTutorial.azar_losa(Vector2i(812, 37), 0)
	comprobar(a >= 0.0 and a < 1.0 and a == MapaTutorial.azar_losa(Vector2i(812, 37), 0)
			and a != MapaTutorial.azar_losa(Vector2i(812, 37), 1), "azar por losa estable, en [0, 1) y distinto por sal")


## Distancia de un punto al rectángulo (girado) de un objeto de OBJETOS: 0 dentro.
func _distancia_a_objeto(p: Vector2, o: Array) -> float:
	var tam: Vector3 = o[2]
	var g := deg_to_rad(o[3] as float)
	var d := p - (o[1] as Vector2)
	var lx := absf(d.dot(Vector2(cos(g), -sin(g)))) - tam.x * 0.5
	var lz := absf(d.dot(Vector2(sin(g), cos(g)))) - tam.z * 0.5
	return Vector2(maxf(lx, 0.0), maxf(lz, 0.0)).length()


## Cajas con oro del campamento (tarea mas-mejoras-tutorial, CA7): dentro del campamento con holgura, a ≥ 1,2 m de
## cualquier objeto (de su centro al borde del objeto), lejos del despertar y de las armas y fuera del recorrido.
func prueba_cajas_oro() -> void:
	iguales(MapaTutorial.CAJAS_ORO.size(), 8, "hay 8 cajas con oro en el campamento")
	iguales(MapaTutorial.ORO_POR_CAJA, 2, "cada una suelta 2 monedas")
	var ruta: PackedVector2Array = Ruta.RUTA
	for i in MapaTutorial.CAJAS_ORO.size():
		var c: Vector2 = MapaTutorial.CAJAS_ORO[i][0]
		var nombre := "caja %d %s" % [i + 1, c]
		var s := MapaTutorial._campamento(c)
		comprobar(s >= 1.0, "%s está dentro del campamento con ≥ 1 m de holgura" % nombre, "%.2f m" % s)
		var cerca := INF
		var quien := ""
		for o: Array in MapaTutorial.OBJETOS:
			var d := _distancia_a_objeto(c, o)
			if d < cerca:
				cerca = d
				quien = o[0]
		comprobar(cerca >= 1.2, "%s a ≥ 1,2 m de cualquier objeto" % nombre, "%.2f m de %s" % [cerca, quien])
		for b: StringName in [&"B01", &"B02"]:
			var db: float = c.distance_to(MapaTutorial.BEATS[b])
			comprobar(db >= 2.0, "%s a ≥ 2 m de %s" % [nombre, b], "%.2f m" % db)
		for j in range(i + 1, MapaTutorial.CAJAS_ORO.size()):
			var otra: Vector2 = MapaTutorial.CAJAS_ORO[j][0]
			comprobar(c.distance_to(otra) >= 2.0, "%s separada de la caja %d" % [nombre, j + 1])
		var dr := MapaTutorial.distancia_polilinea(c, ruta)
		comprobar(dr >= 1.0, "%s fuera del recorrido de referencia" % nombre, "%.2f m" % dr)
		# Que se vea: con la cámara al sureste, ≥ 5 m de campamento entre la caja y los árboles de ese lado.
		var claro := 0.0
		while MapaTutorial.transitable(c + MapaTutorial.HACIA_CAMARA * claro) > 0.0 and claro < 15.0:
			claro += 0.25
		comprobar(claro >= 5.0, "%s se ve desde la cámara (≥ 5 m de claro hacia ella)" % nombre, "%.2f m" % claro)


## Cajas con oro del sendero: alcanzables, sin meterse en otro objeto ni en la línea por la que se anda, y tres o más
## en torno al carro.
func prueba_cajas_oro_sendero() -> void:
	var cajas: Array = MapaTutorial.CAJAS_ORO_SENDERO
	var ruta: PackedVector2Array = Ruta.RUTA
	var carro: Vector2 = MapaTutorial.objeto("Carro")[1]
	var junto_al_carro := 0
	comprobar(cajas.size() >= 6, "hay al menos 6 cajas con oro camino del carro", str(cajas.size()))
	for i in cajas.size():
		var c: Vector2 = cajas[i][0]
		var nombre := "caja de sendero %d %s" % [i + 1, c]
		comprobar(MapaTutorial.transitable(c) >= 0.3, "%s está en lo pisable" % nombre, "%.2f m" % MapaTutorial.transitable(c))
		for o: Array in MapaTutorial.OBJETOS:
			comprobar(_distancia_a_objeto(c, o) >= 0.45, "%s no toca %s" % [nombre, o[0]], "%.2f m" % _distancia_a_objeto(c, o))
		var dr := MapaTutorial.distancia_polilinea(c, ruta)
		comprobar(dr >= 0.9, "%s fuera del recorrido de referencia" % nombre, "%.2f m" % dr)
		for j in range(i + 1, cajas.size()):
			comprobar(c.distance_to(cajas[j][0]) >= 1.2, "%s separada de la %d" % [nombre, j + 1])
		if c.distance_to(carro) < 4.5:
			junto_al_carro += 1
	comprobar(junto_al_carro >= 3, "al menos 3 en torno al carro", str(junto_al_carro))


## Presagio: en su último tercio el esqueleto corre entre árboles con copa, no por la arboleda muerta.
func prueba_presagio_acaba_tapado() -> void:
	var ruta := MapaTutorial.RUTA_PRESAGIO
	var largo := MapaTutorial.largo_polilinea(ruta)
	var s := 0.0
	var a_la_vista := 0
	var al_descubierto: Array[String] = []
	for i in ruta.size() - 1:
		var tramo := ruta[i].distance_to(ruta[i + 1])
		for k in int(tramo / 0.25):
			var p := ruta[i].move_toward(ruta[i + 1], k * 0.25)
			var f := (s + k * 0.25) / largo
			if f > 0.2 and f < 0.55 and MapaTutorial.en_arboleda_muerta(p):
				a_la_vista += 1
			if f > 0.667 and MapaTutorial.en_arboleda_muerta(p):
				al_descubierto.append(str(p.snappedf(0.1)))
		s += tramo
	comprobar(a_la_vista > 10, "antes se le sigue viendo por la arboleda muerta", str(a_la_vista))
	comprobar(al_descubierto.is_empty(), "el último tercio de su carrera va entre copas", ", ".join(al_descubierto.slice(0, 5)))


## Caballeros sentados (tarea mas-mejoras-tutorial, CA3): 4 (④ y tres más), cada uno dentro del camino junto al borde,
## con su árbol fuera, mirando al camino (de espaldas al árbol), separados entre sí, del carro y del poste, lejos de la
## ruta del presagio y sin estrechar el paso (≥ 3 m libres al lado).
func prueba_sentados() -> void:
	iguales(MapaTutorial.SENTADOS.size(), 4, "hay 4 caballeros sentados")
	var otros: Array[Vector2] = [MapaTutorial.objeto("Carro")[1], MapaTutorial.objeto("PosteSendero")[1]]
	var cuerpos: Array[Vector2] = []
	for s: Array in MapaTutorial.SENTADOS:
		var o := MapaTutorial.objeto(s[0])
		comprobar(not o.is_empty(), "%s está en OBJETOS" % s[0])
		if o.is_empty():
			continue
		var c: Vector2 = o[1]
		var arbol: Vector2 = s[1]
		var sc := MapaTutorial.transitable(c)
		var sa := MapaTutorial.transitable(arbol)
		var nuevo: bool = s[0] != "CaballeroSentado"  # ④ está fuera del camino a propósito (como B04), desde tutorial-v1
		if nuevo:
			comprobar(sc >= 0.3 and sc <= 1.0, "%s dentro del camino, junto al borde" % s[0], "%.2f m" % sc)
		comprobar(sa <= -0.4, "%s: su árbol, fuera del camino" % s[0], "%.2f m" % sa)
		var d := c - arbol
		var giro := rad_to_deg(atan2(d.x, d.y))
		comprobar(absf(wrapf(giro - float(o[3]), -180.0, 180.0)) < 5.0, "%s mira al camino, de espaldas a su árbol" % s[0],
				"giro %.1f, del árbol %.1f" % [o[3], giro])
		comprobar(d.length() > 0.5 and d.length() < 1.3, "%s apoyado en su árbol" % s[0], "%.2f m" % d.length())
		for q in otros:
			comprobar(c.distance_to(q) >= 4.0, "%s a ≥ 4 m del carro y del poste" % s[0], "%.2f m" % c.distance_to(q))
		for q in cuerpos:
			comprobar(c.distance_to(q) >= 4.0, "%s a ≥ 4 m de los otros sentados" % s[0], "%.2f m" % c.distance_to(q))
		cuerpos.append(c)
		var dp := MapaTutorial.distancia_polilinea(c, MapaTutorial.RUTA_PRESAGIO)
		comprobar(dp >= 2.0, "%s a ≥ 2 m de la ruta del presagio" % s[0], "%.2f m" % dp)
		# Paso libre: desde el cuerpo, hacia el camino (alejándose del árbol), hasta el borde.
		var paso := 0.0
		var dir := d.normalized()
		while MapaTutorial.transitable(c + dir * (paso + 0.05)) > 0.0 and paso < 10.0:
			paso += 0.05
		if nuevo:
			comprobar(paso - 0.25 >= 3.0, "%s deja ≥ 3 m de paso libre" % s[0], "%.2f m" % (paso - 0.25))
	comprobar(MapaTutorial.sentado("CaballeroSentado")[2] == &"" and not MapaTutorial.sentado("CaballeroSentado")[3],
			"④ conserva su pose y no tiene armas rotas (tiene su farol)")
	var poses: Array = []
	for s: Array in MapaTutorial.SENTADOS:
		poses.append(s[2])
	comprobar(poses.size() == 4 and poses.count(poses[0]) == 1 and poses.count(poses[1]) == 1
			and poses.count(poses[2]) == 1, "cada sentado tiene su pose", str(poses))
