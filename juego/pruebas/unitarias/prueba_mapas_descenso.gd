extends "res://pruebas/prueba.gd"
## Los datos del tramo 5 (MapaDescenso): alturas, cortes, beats y que se pueda ir y volver a todas partes.

const CELDA := 0.5
const HOLGURA := 0.2  ## m dentro de lo pisable para contar una celda (la cápsula; y que las formas se solapen de verdad)
const SUBE_ANDANDO := 0.3  ## m entre dos celdas contiguas (rampas)
const SUBE_SALTANDO := 0.95  ## Jugador.altura_salto, con un respiro
const ALCANCE_SALTO := 2.2  ## m

var _alturas := {}  ## celda → altura del suelo que se pisa (solo las celdas en las que se puede estar)
var _dentro := {}  ## celda → está en lo pisable (también el agua, que se salta por encima)


func prueba_alturas_de_la_tabla() -> void:
	var casos := {
		Vector2(17, 185.5): 11.5, Vector2(11, 173): 11.0, Vector2(19, 170): 10.2, Vector2(24, 169): 9.4, Vector2(29, 169): 8.5,
		Vector2(33, 166): 9.0, Vector2(34.5, 153): 9.0, Vector2(43, 151): 7.2, Vector2(42, 120): 6.0, Vector2(57, 119): 5.2,
		Vector2(33, 120): 9.0, Vector2(18, 120): 9.0, Vector2(45, 98): 4.6, Vector2(45, 84): 3.6, Vector2(46, 75): 2.8,
		Vector2(43.5, 68): 1.0, Vector2(62, 43): 2.2, Vector2(66, 49.5): 0.8, Vector2(60, 27): 2.0, Vector2(54.5, 20): 4.4,
		Vector2(60, 10): 1.4, Vector2(62, 0.5): 0.0,
	}
	for p: Vector2 in casos:
		casi(MapaDescenso.altura(p), casos[p], "altura en %s" % p, 0.02)


func prueba_cortes_con_su_cota_a_cada_lado() -> void:
	for c: Array in MapaDescenso.CORTES:
		var n := MapaDescenso.normal_corte(c)
		var medio: Vector2 = ((c[1] as Vector2) + (c[2] as Vector2)) * 0.5
		var arriba := medio + n * (MapaDescenso.grosor_corte(c) + 0.1)
		var abajo := medio - n * 0.3
		if MapaDescenso.transitable(arriba) > 0.0:
			casi(MapaDescenso.altura(arriba), c[3], "corte %s, lado alto" % c[0], 0.05)
		if MapaDescenso.transitable(abajo) > 0.0 and not MapaDescenso.forma_en(abajo)[0] in MapaDescenso.PENDIENTES:  # al pie puede haber rampa
			casi(MapaDescenso.altura(abajo), c[4], "corte %s, lado bajo" % c[0], 0.25)
		comprobar(c[3] > c[4], "corte %s: lo alto es más alto" % c[0])


## Dos puntos vecinos de lo pisable a distinta altura: o es una rampa, o hay una roca de corte que lo tapa.
func prueba_ningun_desnivel_sin_roca() -> void:
	var sin_roca: Array[Vector2] = []
	var m := MapaDescenso.MAPA
	for iz in int(m.size.y / CELDA):
		for ix in int(m.size.x / CELDA):
			var p := Vector2(ix, iz) * CELDA
			if MapaDescenso.transitable(p) < 0.0:
				continue
			for paso: Vector2 in [Vector2(CELDA, 0), Vector2(0, CELDA)]:
				var q := p + paso
				if MapaDescenso.transitable(q) >= 0.0 and absf(MapaDescenso.altura(p) - MapaDescenso.altura(q)) > 0.35 \
						and not _en_un_corte(p) and not _en_un_corte(q):
					sin_roca.append(p)
	comprobar(sin_roca.is_empty(), "todo desnivel de lo pisable tiene su roca",
			"%d puntos, p. ej. %s" % [sin_roca.size(), sin_roca.slice(0, 8)])


func _en_un_corte(p: Vector2) -> bool:
	for c: Array in MapaDescenso.CORTES:
		var n := MapaDescenso.normal_corte(c)
		var d := (p - (c[1] as Vector2)).dot(n)
		var q := p - n * d
		if d >= -0.05 and d <= MapaDescenso.grosor_corte(c) + 0.05 and Geometry2D.get_closest_point_to_segment(q, c[1], c[2]).distance_to(q) < 0.3:
			return true
	return false


## Andando, ninguna cuesta de lo pisable pasa de 12° (medida en 1 m; en los cortes hay roca y se salta).
func prueba_rampas_suaves() -> void:
	var peor := 0.0
	var donde := Vector2.ZERO
	var m := MapaDescenso.MAPA
	for iz in int(m.size.y):
		for ix in int(m.size.x):
			var p := Vector2(ix, iz)
			if MapaDescenso.transitable(p) < 0.5 or MapaDescenso.AGUA_VADO.grow(1.0).has_point(p):
				continue
			for paso: Vector2 in [Vector2(1, 0), Vector2(0, 1)]:
				var q := p + paso
				if MapaDescenso.transitable(q) < 0.5 or _en_un_corte(p) or _en_un_corte(q) or _en_un_corte(p.lerp(q, 0.5)):
					continue
				var d := absf(MapaDescenso.altura(p) - MapaDescenso.altura(q))
				if d > peor:
					peor = d
					donde = p
	comprobar(rad_to_deg(atan(peor)) <= 14.0, "las rampas no pasan de 12° (con 2° de margen en los recodos)",
			"%.1f° en %s" % [rad_to_deg(atan(peor)), donde])


## En la costura con el tramo 4 (x = 21 de este) la entrada llega llana a la cota de la bajada, y el tramo 4 cede su oeste.
func prueba_costura_con_el_tramo_4() -> void:
	var p := Vector2(21, 185.5)
	var en4 := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x - MapaSello.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z - MapaSello.DESPLAZAMIENTO.z)
	casi(MapaDescenso.altura(p), MapaSello.ALTURA_SALA, "misma altura en la costura", 0.01)
	comprobar(MapaDescenso.transitable(p) > 0.0 or MapaSello.transitable(en4) > 0.0, "se pisa", str(en4))
	var tramo := TramoSello.new()
	comprobar(tramo.cede(Vector2(MapaSello.CEDE_OESTE - 0.5, 5)) and not tramo.cede(Vector2(MapaSello.CEDE_OESTE + 0.5, 5)),
			"las celdas al oeste de x₄ = 14 son del tramo 5")
	tramo.free()


## Arriba se vuelve saltando rocas, nunca por un camino paralelo al desnivel (decisión de Álvaro): sin las rocas, a la
## cornisa no se sube desde el corrillo.
func prueba_a_la_cornisa_solo_se_sube_saltando() -> void:
	_rejilla()
	for c: Vector2i in _alturas.keys():
		if Rect2(38, 150.7, 3.2, 1.6).has_point(Vector2(c) * CELDA):
			_alturas[c] = MapaDescenso.ALTURA_CORRILLO
	var desde_abajo := _recorrer(_celda(MapaDescenso.BEATS[&"T5_B04"]), false)
	comprobar(not desde_abajo.has(_celda(Vector2(34.5, 153))), "sin los pilares no se sube a la cornisa")


func prueba_beats_y_zonas() -> void:
	iguales(MapaDescenso.BEATS.size(), 14, "catorce beats")
	for b: StringName in MapaDescenso.BEATS:
		var p: Vector2 = MapaDescenso.BEATS[b]
		if b == &"T5_B08":  # la isla arcana: sobre el puente, que no es terreno
			comprobar(MapaDescenso.distancia_arcana(p) <= 0.0, "%s está sobre lo arcano" % b)
			continue
		comprobar(MapaDescenso.transitable(p) > 0.2, "%s está en lo pisable" % b, "distancia al borde %.2f" % MapaDescenso.transitable(p))
	for zona: StringName in MapaDescenso.ZONAS:
		for id: StringName in MapaDescenso.ZONAS[zona]:
			comprobar(MapaDescenso.FORMAS.any(func(f: Array) -> bool: return f[0] == id), "la forma %s de la zona %s existe" % [id, zona])
	iguales(MapaDescenso.zona_en(Vector2(45, 95)), &"t5_ejercito", "el campo del ejército es su zona")
	iguales(MapaDescenso.zona_en(Vector2(18, 120)), &"", "la isla no es de ninguna zona")
	iguales(MapaDescenso.zona_en(MapaDescenso.CAIDO), &"t5_caido", "el claro del caído tiene su zona, sin enemigos")


## Desde la entrada se llega a todos los beats, y desde cualquier sitio al que se llega se puede volver a la entrada.
func prueba_sitios_del_ejercito() -> void:
	var sitios: Array[Vector2] = [MapaDescenso.CAIDO_OCRE, MapaDescenso.EJERCITO_ANCLA]
	sitios.append_array(MapaDescenso.HUESOS)
	for local in FormacionMarcha.puestos(16):
		sitios.append(FormacionMarcha.en_mundo(MapaDescenso.EJERCITO_CENTRO, MapaDescenso.EJERCITO_RUMBO, local))
	for p in sitios:
		comprobar(MapaDescenso.transitable(p) > 0.3 and MapaDescenso.zona_en(p) == &"t5_ejercito",
				"%s: pisable y en la zona del ejército" % p, "borde %.2f" % MapaDescenso.transitable(p))


func prueba_se_va_y_se_vuelve() -> void:
	_rejilla()
	var salida := _celda(MapaDescenso.BEATS[&"T5_B01"])
	var ida := _recorrer(salida, false)
	for b: StringName in MapaDescenso.BEATS:
		if b == &"T5_B08":
			continue  # solo con la túnica: lo cubre el guion t5_isla
		comprobar(ida.has(_celda(MapaDescenso.BEATS[b])), "a %s se llega desde la entrada" % b)
	var vuelta := _recorrer(salida, true)
	var encerrado: Array[Vector2] = []
	for c: Vector2i in ida:
		if not vuelta.has(c):
			encerrado.append(Vector2(c) * CELDA)
	comprobar(encerrado.is_empty(), "desde todas partes se puede volver a la entrada",
			"%d celdas sin vuelta, p. ej. %s" % [encerrado.size(), encerrado.slice(0, 4)])


## Las calles de los troncos (dos de los leñeros y la del caballero) no tocan ninguna roca de cobertura y van por lo
## pisable de principio a fin.
func prueba_calles_de_los_troncos() -> void:
	var calles: Array[Vector2] = [Vector2(MapaDescenso.X_CALLES, MapaDescenso.LENEROS[0].y),
			Vector2(MapaDescenso.X_CALLES, MapaDescenso.LENEROS[1].y), MapaDescenso.TRONCO_CABALLERO]
	for c: Vector2 in calles:
		var x := c.x
		while x <= MapaDescenso.FIN_CALLE:
			var p := Vector2(x, c.y)
			comprobar(MapaDescenso.transitable(p) >= 0.0, "la calle z %.1f va por lo pisable" % c.y, "en x %.1f" % x)
			for r: Array in MapaDescenso.ROCAS:
				comprobar(not ReglasTronco.choca_roca(p, Vector2.RIGHT, 2.0, r[0], r[1]),
						"la calle z %.1f no toca la roca %s" % [c.y, r[0]], "en x %.1f" % x)
			x += 0.25
	for h: float in MapaDescenso.FRANJA_HUECOS:
		for x: float in [MapaDescenso.FRANJA_CENTRO + h - 1.5, MapaDescenso.FRANJA_CENTRO + h + 1.5]:
			var p := Vector2(x, MapaDescenso.TRONCO_CABALLERO.y)
			iguales(MapaDescenso.zona_en(p), &"t5_troncos", "la patrulla no sale del campo (x %.1f)" % x)
			comprobar(x >= MapaDescenso.FRANJA_X.x and x <= MapaDescenso.FRANJA_X.y, "la fila cabe en su franja", "x %.1f" % x)
	for a: Vector2 in MapaDescenso.ARQUEROS_TRONCOS:
		iguales(MapaDescenso.zona_en(a), &"t5_troncos", "los arqueros viven en el campo")


func prueba_rescate_y_arboles() -> void:
	comprobar(MapaDescenso.ALTURA_LECHO < MapaDescenso.COTA_RESCATE and MapaDescenso.COTA_RESCATE < MapaDescenso.ALTURA_AGUA_VADO,
			"en el vado se rescata bajo el agua y antes de hacer pie")
	var r := MapaDescenso.AGUA_VADO
	comprobar(MapaDescenso.ALTURA_HOYO > -6.0 and not r.has_point(Vector2(66, 49.5)), "en el hoyo no se rescata")
	for p: Vector2 in [Vector2(20, 170), Vector2(27, 120), Vector2(46, 68)]:
		comprobar(not MapaDescenso.admite_arbol(p), "sin árbol en %s" % p)
	comprobar(MapaDescenso.admite_arbol(Vector2(70, 120)), "con árbol en mitad del bosque")


func prueba_vista_arcana() -> void:
	for id: StringName in [&"puente", &"isla"]:
		comprobar(not MapaDescenso.FORMAS.any(func(f: Array) -> bool: return f[0] == id), "%s no es terreno" % id)
	comprobar(MapaDescenso.transitable(Vector2(27, 120)) < 0.0 and MapaDescenso.transitable(Vector2(18, 120)) < 0.0, "sin túnica no hay suelo pisable ahí")
	iguales(MapaDescenso.ARCANO_VASIJAS.size(), 7, "siete vasijas")
	iguales(MapaDescenso.ARCANO_ORO.size(), 7, "con su oro")
	var total := 0
	for n: int in MapaDescenso.ARCANO_ORO:
		total += n
		comprobar(n >= 2 and n <= 4, "de 2 a 4 monedas", "%d" % n)
	iguales(total, 21, "21 monedas")
	for p: Vector2 in MapaDescenso.ARCANO_VASIJAS + [MapaDescenso.ARCANO_ALTAR]:
		comprobar(Geometry2D.is_point_in_polygon(p, MapaDescenso.ISLA), "dentro de la isla: %s" % p)
	var campo := CampoDescenso.new()
	var alto := -INF
	for h in MapaDescenso.huellas_arcanas(MapaDescenso.ARCANO_BOCA - 0.75):
		var x := 11.0
		while x <= 29.25:
			var z := 113.0
			while z <= 127.0:
				var p := Vector2(x, z)
				if Geometry2D.is_point_in_polygon(p, h):
					alto = maxf(alto, campo.h(p))
				z += 0.5
			x += 0.5
	comprobar(alto <= 6.0, "debajo de lo arcano el terreno queda a +6 o menos", "%.2f" % alto)


func _celda(p: Vector2) -> Vector2i:
	return Vector2i((p / CELDA).round())


func _superficie(p: Vector2) -> float:
	for b: Array in MapaDescenso.BLOQUES:
		if Rect2((b[1] as Vector2) - (b[2] as Vector2) * 0.5, b[2]).has_point(p):
			return b[3]
	var h := MapaDescenso.altura(p)
	for c: Array in MapaDescenso.CORTES:
		var n := MapaDescenso.normal_corte(c)
		var d := (p - (c[1] as Vector2)).dot(n)
		var q := p - n * d
		if d >= 0.0 and d <= MapaDescenso.grosor_corte(c) and Geometry2D.get_closest_point_to_segment(q, c[1], c[2]).distance_to(q) < 0.01:
			h = maxf(h, c[3])
	return h


func _rejilla() -> void:
	var m := MapaDescenso.MAPA
	for iz in int(m.size.y / CELDA) + 1:
		for ix in int(m.size.x / CELDA) + 1:
			var c := Vector2i(ix, iz)
			var p := Vector2(c) * CELDA
			if MapaDescenso.transitable(p) < HOLGURA:
				continue
			_dentro[c] = true
			var h := _superficie(p)
			if not (MapaDescenso.AGUA_VADO.has_point(p) and h < MapaDescenso.COTA_RESCATE):
				_alturas[c] = h


## ¿Se puede pasar de «a» a «b»? Andando a la de al lado (bajando lo que sea) o de un salto, sin salirse de lo pisable.
func _pasa(a: Vector2i, b: Vector2i) -> bool:
	var sube: float = _alturas[b] - _alturas[a]
	var lejos := Vector2(b - a).length() * CELDA
	if lejos <= CELDA * 1.5 and sube <= SUBE_ANDANDO:
		return true
	if sube > SUBE_SALTANDO or lejos > ALCANCE_SALTO:
		return false
	var pasos := ceili(lejos / CELDA)
	for i in range(1, pasos):
		if not _dentro.has(Vector2i(Vector2(a).lerp(Vector2(b), float(i) / pasos).round())):
			return false
	return true


func _recorrer(desde: Vector2i, al_reves: bool) -> Dictionary:
	var alcance := ceili(ALCANCE_SALTO / CELDA)
	var vistas := {desde: true}
	var cola: Array[Vector2i] = [desde]
	var i := 0
	while i < cola.size():
		var a := cola[i]
		i += 1
		for dz in range(-alcance, alcance + 1):
			for dx in range(-alcance, alcance + 1):
				var b := a + Vector2i(dx, dz)
				if vistas.has(b) or not _alturas.has(b):
					continue
				if _pasa(b, a) if al_reves else _pasa(a, b):
					vistas[b] = true
					cola.append(b)
	return vistas


## ⑬ (tarea t5-muro-escudos): los puestos del muro son suyos, y la senda alta desemboca encima de donde paran los arqueros.
func prueba_el_muro_de_escudos() -> void:
	var f := FormacionMuro.new()
	f.linea = f.z_fin
	for i in 3:
		iguales(MapaDescenso.zona_en(Vector2(FormacionMuro.X_TRES[i], f.z_ini)), &"t5_muro", "escudo %d en su zona" % i)
	for p: Vector2 in MapaDescenso.MURO_ARQUEROS:
		comprobar(MapaDescenso.transitable(p) > 0.2, "arquero en lo pisable en %s" % p)
	var borde := Vector2(FormacionMuro.X_GARGANTA.x - 0.25, f.z_arqueros())
	casi(MapaDescenso.altura(borde), MapaDescenso.ALTURA_SENDA, "la senda llega hasta la altura de los arqueros", 0.02)
	comprobar(MapaDescenso.altura(borde) - MapaDescenso.altura(Vector2(58.5, f.z_arqueros())) > 2.0, "se cae desde arriba")
	comprobar(borde.y < f.linea - 1.0, "por detrás de la línea")
	# El tronco de 3 m llega a los escudos firmes sin dar antes en ninguna roca.
	var dir := (MapaDescenso.MURO_TRONCO_FIN - MapaDescenso.MURO_TRONCO).normalized()
	var z := MapaDescenso.MURO_TRONCO.y
	while z > f.linea:
		for r: Array in MapaDescenso.ROCAS:
			comprobar(not ReglasTronco.choca_roca(Vector2(60, z), dir, 3.0, r[0], r[1]), "el tronco pasa en z=%.1f" % z)
		z -= 0.5


## Tramo 5, encuentros ④ y ⑤: todos los puestos y la carrera del vigía se pisan, y el trigger cierra la barranquera.
func prueba_puestos_de_los_encuentros() -> void:
	var puestos: Array[Vector2] = [MapaDescenso.TABA_1, MapaDescenso.TABA_2, MapaDescenso.VIGIA, MapaDescenso.CUERNO,
			MapaDescenso.ANTORCHA]
	puestos.append_array(MapaDescenso.DORMIDOS)
	for p: Vector2 in puestos:
		comprobar(MapaDescenso.transitable(p) > (-0.2 if p == MapaDescenso.ANTORCHA else 0.0), "puesto en lo pisable %s" % p, "%.2f" % MapaDescenso.transitable(p))
	var carrera: Array[Vector2] = [MapaDescenso.VIGIA]
	carrera.append_array(MapaDescenso.RUTA_VIGIA)
	var largo := 0.0
	var fuera: Array[Vector2] = []
	for i in carrera.size() - 1:
		var tramo := carrera[i].distance_to(carrera[i + 1])
		largo += tramo
		for k in int(tramo / 0.5) + 1:
			var p := carrera[i].lerp(carrera[i + 1], k * 0.5 / tramo)
			if MapaDescenso.transitable(p) < 0.3:
				fuera.append(p)
	comprobar(fuera.is_empty(), "la carrera del vigía se pisa entera", str(fuera.slice(0, 6)))
	comprobar(largo > 10.0 and largo < 16.0, "la carrera del vigía da tiempo a alcanzarle y no se eterniza", "%.1f m" % largo)
	var a := MapaDescenso.TRIGGER_VIGIA_A
	var b := MapaDescenso.TRIGGER_VIGIA_B
	comprobar(MapaDescenso.transitable(a - (b - a).normalized() * 0.4) < 0.0
			and MapaDescenso.transitable(b + (b - a).normalized() * 0.4) < 0.0,
			"el trigger del vigía cierra la boca de la barranquera de lado a lado",
			"%.2f y %.2f" % [MapaDescenso.transitable(a), MapaDescenso.transitable(b)])


func prueba_puestos_del_vado() -> void:
	var puestos: Array[Vector2] = [MapaDescenso.VADO_MAGOS[0], MapaDescenso.VADO_MAGOS[1], MapaDescenso.VADO_ESCUDO]
	for p: Vector2 in puestos:
		comprobar(MapaDescenso.transitable(p) > 0.4 and MapaDescenso.zona_en(p) == &"t5_vado"
				and not MapaDescenso.AGUA_VADO.grow(MapaDescenso.MARGEN_SEGURO).has_point(p),
				"vado: %s se pisa, es de la zona y está lejos del agua" % p)
		casi(MapaDescenso.altura(p), MapaDescenso.ALTURA_VADO, "vado: %s en la orilla" % p, 0.02)
	# La línea del combate cae en la orilla sur: entre el agua y la bajada.
	comprobar(MapaDescenso.VADO_TRIGGER_Z > MapaDescenso.AGUA_VADO.end.y
			and MapaDescenso.zona_en(Vector2(49.5, MapaDescenso.VADO_TRIGGER_Z)) == &"t5_vado",
			"vado: la línea cruza la orilla sur, también por el este")


## t5-zarzal: el hoyo es de la zona del zarzal y lo suyo cae dentro, sin pisar la piedra de salida; andando por el centro
## del camino al norte no se llega a 3 m de ningún dormido.
func prueba_refugiado() -> void:
	var puesto := MapaDescenso.REFUGIADO
	comprobar(puesto.distance_to(MapaDescenso.RINCON) < MapaDescenso.RINCON_RADIO - 0.5, "el refugiado está dentro del rincón")
	comprobar(puesto.distance_to(MapaDescenso.ARBOL_HUECO) < MapaDescenso.ARBOL_RADIO - 0.4, "y dentro del árbol hueco")
	var ruta := MapaDescenso.RUTA_REFUGIADO
	comprobar(ruta[0] == puesto and ruta[ruta.size() - 1].y < puesto.y - 15.0, "la huida sale de su puesto y va al norte")
	var campo := CampoDescenso.new()
	var antes := campo.h(puesto)
	var salto := 0.0
	var choca := ""
	for i in ruta.size() - 1:
		var pasos := ceili(ruta[i].distance_to(ruta[i + 1]) / 0.5)
		for k in range(1, pasos + 1):
			var p := ruta[i].lerp(ruta[i + 1], float(k) / pasos)
			var y := campo.h(p)
			salto = maxf(salto, absf(y - antes))
			antes = y
			for r: Array in MapaDescenso.ROCAS:
				if p.distance_to(r[0]) < float(r[1]) + 0.2:
					choca = "roca en %s" % p
	comprobar(salto <= 0.75, "la huida no tiene cortes (baja la ladera del norte; él la suaviza)", str(salto))
	comprobar(choca == "", "ni atraviesa rocas", choca)
	comprobar(MapaDescenso.distancia_huida(Vector2(78.8, 39)) < 0.1 and MapaDescenso.distancia_huida(Vector2(70, 39)) > 3.0,
			"distancia a la ruta, para quitar los árboles")


func prueba_zarzal() -> void:
	iguales(MapaDescenso.zona_en(Vector2(68, 51)), &"t5_zarzal", "el hoyo es de la zona del zarzal")
	var piedra := Rect2()
	for b: Array in MapaDescenso.BLOQUES:
		if b[0] == &"piedra_hoyo":
			piedra = Rect2((b[1] as Vector2) - (b[2] as Vector2) * 0.5, b[2])
	var dentro: Array = MapaDescenso.VASIJAS_HOYO.map(func(v: Array) -> Vector2: return v[0])
	dentro.append(MapaDescenso.LLAMITA_HOYO)
	for p: Vector2 in dentro:
		comprobar(MapaDescenso.HOYO.grow(-0.2).has_point(p) and not piedra.grow(0.22).has_point(p),
				"%s está dentro del hoyo y libre de la piedra" % p)
	var camino := [Vector2(60, 50), Vector2(62, 44), Vector2(61, 38.5)]
	for z: Array in MapaDescenso.ZARZAS.slice(0, 2):
		for i in camino.size() - 1:
			var cerca := Geometry2D.get_closest_point_to_segment(z[0], camino[i], camino[i + 1])
			comprobar(cerca.distance_to(z[0]) > 3.0, "el camino pasa a más de 3 m de la zarza %s" % z[0])


func prueba_el_poblado() -> void:
	var luces := 0
	var tam := 0.0
	var cuantas: Array[int] = []
	for h: Array in MapaDescensoAtmosfera.POBLADO:
		var centro: Vector2 = h[1]
		var radio: float = h[2]
		cuantas.append(h[4])
		comprobar(int(h[4]) > luces and float(h[5]) > tam, "la hondonada de %s: más luces y más grandes que la anterior" % centro)
		luces = h[4]
		tam = h[5]
		var dentro := false  # nada de ella pisa el camino
		for k in 16:
			for r: float in [0.0, radio * 0.5, radio]:
				dentro = dentro or MapaDescenso.transitable(centro + Vector2.from_angle(TAU * k / 16.0) * r) > -0.5
		comprobar(not dentro, "la hondonada de %s queda fuera de lo pisable" % centro)
		comprobar(MapaDescensoAtmosfera.hundido(centro) > 0.5 and MapaDescensoAtmosfera.en_hondonada(centro),
				"la hondonada de %s hunde el terreno y no deja crecer nada encima" % centro)
	comprobar(cuantas.slice(0, 3) == [5, 9, 15] and cuantas[3] >= 36, "5, 9, 15 y unas 40 luces", str(cuantas))
	for c: Color in MapaDescensoAtmosfera.COLORES_POBLADO:
		comprobar(c.b < 0.3 and c.r > c.g * 1.4, "luz cálida, nunca blanca: %s" % c)


func prueba_la_noche() -> void:
	var haces := MapaDescensoAtmosfera.HACES
	comprobar(haces.size() == 4 and (haces[MapaDescensoAtmosfera.HAZ_SOMBRA][0] as Vector2) == Vector2(46, 92),
			"cuatro haces (el quinto es el del caído ocre) y la sombra, en el del ejército")
	comprobar(MapaDescensoAtmosfera.BRASEROS.size() == 3, "tres braseros")
	for p in MapaDescensoAtmosfera.BRASEROS:
		comprobar(MapaDescenso.transitable(p) > 0.0 and MapaDescensoAtmosfera.ALTO_BRASERO > 1.0, "el brasero de %s está a la vista" % p)
	comprobar(AtmosferaDescenso.factor_ambiente(MapaDescenso.ALTURA_ENTRADA) == 1.0
			and is_equal_approx(AtmosferaDescenso.factor_ambiente(0.0), 1.15), "la noche clarea un 15 % al bajar")
	var nombres := {}
	for d: Array in MapaDescensoAtmosfera.EMISORES + MapaDescensoAtmosfera.EMISORES_MUDOS:
		nombres[d[0]] = true
	comprobar(nombres.size() == MapaDescensoAtmosfera.EMISORES.size() + MapaDescensoAtmosfera.EMISORES_MUDOS.size(),
			"cada emisor, con su nombre")
