extends "res://pruebas/prueba.gd"
## Los datos de la atmósfera de la cámara de la llama (MapaCamaraAtmosfera), sin motor: el suelo de la pelea limpio,
## nada sobre los grabados, el derrumbe fuera del camino de salida y los nombres que busca BraserosCamara.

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
