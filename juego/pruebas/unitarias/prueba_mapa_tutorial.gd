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
	if p.distance_to(MapaTutorial.ARBOL_SENTADO) < 0.35 + HOLGURA:
		return "árbol del caballero sentado"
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
	comprobar(float(dentro) / total > 0.6, "la mayor parte de la ruta cruza la arboleda muerta", "%d de %d" % [dentro, total])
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


## Atmósfera (F6): los haces caen en lo transitable; cada luz cálida está sobre su objeto (hoguera, faroles, antorcha,
## brasero) y la del brasero es la más fuerte; las luciérnagas, cerca del camino; los pasos suenan según lo que se pisa.
func prueba_atmosfera() -> void:
	iguales(MapaTutorial.HACES.size(), 4, "cuatro haces de luna")
	for h: Array in MapaTutorial.HACES:
		comprobar(MapaTutorial.transitable(h[0]) > 0.0, "el haz de %s cae en lo transitable" % h[0])
	var objetos := {}
	for o: Array in MapaTutorial.OBJETOS:
		objetos[o[0]] = o[1]
	var objeto_de := {&"Hoguera": "Hoguera", &"FarolSentado": "Farol1", &"FarolPergamino": "PostePergamino",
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
