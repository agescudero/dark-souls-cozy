class_name DecoradoTutorial
extends RefCounted
## Mallas low-poly por código del decorado del tutorial (F6). Cada pieza se monta en su marco local: origen en el suelo,
## en el centro de su caja de MapaTutorial.OBJETOS, el largo de la caja en X y el ancho en Z (como la caja). La
## colisión la sigue poniendo NivelTutorial con la caja de los datos; aquí solo lo que se ve. Todos los materiales son
## del sombreador «liso», que incluye no_tapar (lo que tapa al caballero se vuelve transparente).
## Paleta: la de la biblia, sombría; nada blanco (el blanco es de las llamitas de esperanza).

const MADERA := Color("8a6a4a")  ## tablas: clara para que coja la luz de la luna
const MADERA_OSCURA := Color("54402c")  ## ruedas, postes, troncos
const CORTEZA := Color("4a3a2e")
const TELA := Color("7d7464")  ## lona de las tiendas, rasgada y sucia
const TELA_OSCURA := Color("4e483e")
const ROJO := Color("7a2424")  ## el estandarte de la compañía
const ORO := Color("c8962e")
const PIEDRA := Color("5e5e66")
const PIEDRA_OSCURA := Color("44444c")
const HUESO := Color("b4aa92")
const ARBUSTO := Color("2c4433")
const HIERRO := Color("3b3f46")
const BRASA := Color("2a1610")
const BRASA_LUZ := Color(0.9, 0.28, 0.08)  ## lo que brilla de las brasas (naranja, no blanco)
const ARMAS_ROTAS := "res://arte/armas_rotas/armas_rotas_v1.glb"
const CUERDA := Color("8a7a5c")  ## cáñamo apagado: vientos de las tiendas, cuerdas del puente
const QUEMADO_HOGUERA :=0.7  ## cuánto se acercan al carbón los troncos de la hoguera
const LISO: Shader =preload("res://arte/shaders/liso.gdshader")
const MADERA_SOMBREADOR: Shader = preload("res://arte/shaders/madera_decorado.gdshader")
const PIEDRA_SOMBREADOR: Shader = preload("res://arte/shaders/escenario.gdshader")  ## piedra vieja de las ruinas (tipo 0)
const RUIDO: Texture2D = preload("res://arte/texturas/ruido.png")
const LONA: Shader = preload("res://arte/shaders/lona.gdshader")  ## telas: trama de tafetán (tejido.png) en triplanar
const TEJIDO: Texture2D = preload("res://arte/texturas/tejido.png")
const LADO_TRAMA_LONA := 1.4  ## m por textura de 32 hilos: lona gorda, un hilo cada 44 mm (4-5 px a la cámara del juego)
const LADO_TRAMA_PANO := 0.9  ## m: un paño (estandarte) es más fino, un hilo cada 28 mm


## La pieza de un objeto de MapaTutorial.OBJETOS (nombre, tipo, tamaño de su caja), o null si no tiene malla propia
## (los cuerpos los pone CuerpoCaido; los faroles los pone la luz cálida).
static func pieza(nombre: String, tam: Vector3) -> Node3D:
	if nombre == "Hoguera":
		return hoguera()
	if nombre.begins_with("Tienda"):
		if nombre in MapaTutorial.TIENDAS_EN_PIE:
			return tienda_en_pie(tam)
		return tienda(tam, nombre.hash())
	if nombre.begins_with("Asiento"):
		return tronco_asiento(tam)
	if nombre == "Armero":
		return armero(tam)
	if nombre == "Estandarte":
		return estandarte(tam)
	if nombre == "Carro":
		return carro()
	if nombre.begins_with("CajaCaida"):
		return caja(tam)
	if nombre == "PosteSendero":
		return poste_farol(tam)
	if nombre == "Farol1":
		return farol_suelo()
	if nombre == "MontonHuesos":
		return huesos(tam)
	if nombre.begins_with("Arbusto"):
		return arbusto(tam, nombre.hash())
	if nombre == "Antorcha":
		return antorcha(tam)
	if nombre.begins_with("Pilar") or nombre.begins_with("Arco"):
		return pilar(tam, nombre.hash(), nombre == "ArcoIzq")
	if nombre == "Brasero":
		return brasero(tam)
	return null


# --- Campamento ----------------------------------------------------------------------------------------

## Corro de piedras con troncos cruzados y un lecho de brasas que brilla (las llamas son partículas: AtmosferaTutorial).
static func hoguera() -> Node3D:
	var piedras := []
	for i in 9:
		var a := TAU * i / 9.0
		var t := Transform3D(Basis(Vector3.UP, a * 1.7).scaled(Vector3(1.0, 0.7, 0.8) * (0.16 + 0.04 * (i % 3))),
				Vector3(cos(a) * 0.48, 0.07, sin(a) * 0.48))
		piedras.append([Geometria.roca(40 + i), t])
	var brasas := [[_cilindro(0.34, 0.06, 9), Transform3D(Basis(), Vector3(0, 0.03, 0))]]
	var n := _nodo("Hoguera")
	n.add_child(_pieza("Piedras", piedras, PIEDRA_OSCURA))
	var troncos := _nodo("Troncos")
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var b := Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI / 2.0 - 0.5)
		troncos.add_child(_tronco("Tronco%d" % i, 0.06, 0.62, Transform3D(b, Vector3(cos(a) * 0.12, 0.2, -sin(a) * 0.12)),
				QUEMADO_HOGUERA))
	n.add_child(troncos)
	n.add_child(_pieza("Brasas", brasas, BRASA, BRASA_LUZ * 1.6))
	return n


## Tienda de campaña caída: dos faldones de lona en tejadillo (la caja: largo en X, ancho en Z) con un desgarrón en
## un lado y el palo de una punta tumbado. Una lona sin grosor se ve por las dos caras (doble cara en la malla).
static func tienda(tam: Vector3, semilla: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var l := tam.x * 0.5
	var w := tam.z * 0.5
	var h := tam.y * (0.75 + 0.15 * rng.randf())  # cumbrera algo hundida
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)  # caras planas: la lona tiene dos caras en el mismo sitio (suavizar las anularía)
	# Faldón de la izquierda entero; el de la derecha con un desgarrón triangular (falta un trozo).
	_quad_doble(st, Vector3(-l, h, 0), Vector3(l, h * 0.85, 0), Vector3(l, 0, -w), Vector3(-l, 0, -w))
	var rx := rng.randf_range(-0.2, 0.3) * l
	_tri_doble(st, Vector3(-l, h, 0), Vector3(rx, h * 0.93, 0), Vector3(-l, 0, w))
	_tri_doble(st, Vector3(rx, h * 0.93, 0), Vector3(rx + 0.25 * l, 0.15, w * 0.85), Vector3(-l, 0, w))
	_tri_doble(st, Vector3(rx + 0.35 * l, h * 0.9, 0), Vector3(l, h * 0.85, 0), Vector3(l, 0, w))
	_tri_doble(st, Vector3(rx + 0.35 * l, h * 0.9, 0), Vector3(l, 0, w), Vector3(rx + 0.55 * l, 0.1, w * 0.8))
	st.generate_normals()
	var lona := MeshInstance3D.new()
	lona.name = "Lona"
	lona.mesh = st.commit()
	lona.material_override = _mat_lona(TELA, TELA_OSCURA, LADO_TRAMA_LONA, 0.45)
	var n := _nodo("Tienda")
	n.add_child(lona)
	var palos := [[_cilindro(0.035, h, 5), Transform3D(Basis(), Vector3(-l + 0.05, h * 0.5, 0))],
			[_cilindro(0.035, h * 1.1, 5), Transform3D(Basis(Vector3.BACK, 1.35), Vector3(l + 0.2, 0.06, 0.3))]]
	n.add_child(_pieza("Palos", palos, MADERA_OSCURA))
	return n


## Tienda que sigue en pie: cumbrera entera a toda la altura de la caja, faldones tensos hasta el suelo, una punta
## cerrada y la otra abierta (se ve el hueco oscuro de dentro), un palo en cada punta y vientos hasta estacas.
static func tienda_en_pie(tam: Vector3) -> Node3D:
	var l := tam.x * 0.5
	var w := tam.z * 0.5
	var h := tam.y * 0.95
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	_quad_doble(st, Vector3(-l, h, 0), Vector3(l, h, 0), Vector3(l, 0, -w), Vector3(-l, 0, -w))
	_quad_doble(st, Vector3(-l, h, 0), Vector3(l, h, 0), Vector3(l, 0, w), Vector3(-l, 0, w))
	_tri_doble(st, Vector3(-l, h, 0), Vector3(-l, 0, -w), Vector3(-l, 0, w))  # punta cerrada
	# punta abierta: dos solapas recogidas a los lados
	_tri_doble(st, Vector3(l, h, 0), Vector3(l, 0, -w), Vector3(l + 0.1, 0, -w * 0.45))
	_tri_doble(st, Vector3(l, h, 0), Vector3(l, 0, w), Vector3(l + 0.1, 0, w * 0.45))
	st.generate_normals()
	var lona := MeshInstance3D.new()
	lona.name = "Lona"
	lona.mesh = st.commit()
	lona.material_override = _mat_lona(TELA, TELA_OSCURA, LADO_TRAMA_LONA, 0.45)
	var n := _nodo("Tienda")
	n.add_child(lona)
	var dentro := SurfaceTool.new()  # el hueco: un triángulo oscuro un poco hacia dentro de la punta abierta
	dentro.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tri_doble(dentro, Vector3(l - 0.15, h * 0.92, 0), Vector3(l - 0.15, 0.01, -w * 0.85), Vector3(l - 0.15, 0.01, w * 0.85))
	dentro.generate_normals()
	var hueco := MeshInstance3D.new()
	hueco.name = "Hueco"
	hueco.mesh = dentro.commit()
	hueco.material_override = _mat(Color("15120e"))
	n.add_child(hueco)
	var palos := []
	for x: float in [-l, l]:
		palos.append([_cilindro(0.035, h + 0.12, 5), Transform3D(Basis(), Vector3(x, (h + 0.12) * 0.5, 0))])
	var cuerdas := []
	var estacas := []
	for x: float in [-1.0, 1.0]:
		var arriba := Vector3(x * l, h, 0)
		var estaca := Vector3(x * (l + 0.9), 0.02, 0)
		cuerdas.append([_cilindro(0.008, arriba.distance_to(estaca), 4), _entre(arriba, estaca)])
		estacas.append([_caja_m(Vector3(0.04, 0.16, 0.04)), Transform3D(Basis(Vector3.BACK, -x * 0.3), estaca + Vector3(0, 0.05, 0))])
	n.add_child(_pieza("Palos", palos, MADERA_OSCURA))
	n.add_child(_pieza("Estacas", estacas, MADERA_OSCURA))
	n.add_child(_pieza("Vientos", cuerdas, CUERDA))
	return n


## Puente de tablones (tarea mejora-tutorial), en el marco del puente: x a lo largo (de orilla a orilla), z de
## barandilla a barandilla, y = 0 la cara de arriba que se pisa. Dos vigas debajo; tablones transversales con rendijas,
## cada uno algo girado, desnivelado y de largo distinto (alguno con la punta rota); postes donde estaban, un poco
## torcidos, con nudos de cuerda; barandilla de cuerda combada entre postes y ataduras de los tablones a las vigas.
## Solo se ve: la colisión es la de NivelTutorial.
static func puente(tam: Vector3) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 707
	var n := _nodo("Decorado")
	var largo := tam.x
	var ancho := tam.z
	var z_viga := ancho * 0.5 - 0.4
	var grueso := 0.05
	var vigas := []
	for z: float in [-z_viga, z_viga]:
		vigas.append([_caja_m(Vector3(largo + 0.3, 0.16, 0.18)), Transform3D(Basis(), Vector3(0, -grueso - 0.08, z))])
	var tablones := []
	var ataduras := []
	var x := -largo * 0.5
	var cuantos := 0
	var rotos := [rng.randi_range(2, 6), rng.randi_range(10, 15)]
	while x < largo * 0.5 - 0.1:
		var w := minf(rng.randf_range(0.22, 0.28), largo * 0.5 - x)
		var l := ancho - rng.randf_range(0.0, 0.16)
		var dz := rng.randf_range(-0.05, 0.05)
		if cuantos in rotos:  # punta rota: más corto por un lado
			var corte := rng.randf_range(0.25, 0.4)
			l -= corte
			dz += corte * 0.5 * (1.0 if cuantos % 2 == 0 else -1.0)
		var dy := rng.randf_range(-0.009, 0.009) - grueso * 0.5  # desnivel: ±0,9 cm (la cara de arriba, a ±1 cm)
		var b := Basis(Vector3.UP, deg_to_rad(rng.randf_range(-2.0, 2.0)))
		var cx := x + w * 0.5
		tablones.append([_caja_m(Vector3(w, grueso, l)), Transform3D(b, Vector3(cx, dy, dz))])
		if cuantos % 3 == 1:  # ataduras cada tres tablones, en las dos vigas
			for z: float in [-z_viga, z_viga]:
				for dzc: float in [-0.035, 0.035]:
					ataduras.append([_cilindro(0.01, w + 0.03, 4), Transform3D(Basis(Vector3.BACK, PI / 2.0),
							Vector3(cx, dy + grueso * 0.5 + 0.006, z + dzc))])
				for lado: float in [-1.0, 1.0]:
					ataduras.append([_cilindro(0.01, 0.24, 4), Transform3D(Basis(),
							Vector3(cx + lado * (w * 0.5 + 0.012), -0.11, z))])
		x += w + rng.randf_range(0.02, 0.04)
		cuantos += 1
	var postes := []
	var nudos := []
	var cuerdas := []
	var alto_cuerdas := [0.62, 0.36]
	var z_poste := ancho * 0.5 - 0.06
	for lado: float in [-1.0, 1.0]:
		var cabezas: Array[Vector3] = []
		for px: float in [-largo * 0.5 + 0.1, 0.0, largo * 0.5 - 0.1]:
			var inclina := Basis(Vector3.RIGHT, rng.randf_range(-0.05, 0.05)) * Basis(Vector3.BACK, rng.randf_range(-0.05, 0.05))
			var pie := Vector3(px, -0.3, lado * z_poste)
			postes.append([_cilindro(0.06, 1.0, 6, 0.07), Transform3D(inclina, pie + inclina.y * 0.5)])
			cabezas.append(pie)
			for h: float in alto_cuerdas:
				nudos.append([_cilindro(0.085, 0.04, 8), Transform3D(inclina, pie + inclina.y * (h + 0.3))])
		for i in cabezas.size() - 1:
			for h: float in alto_cuerdas:
				var a := cabezas[i] + Vector3(0, h + 0.3, 0)
				var c := cabezas[i + 1] + Vector3(0, h + 0.3, 0)
				var tramos := 7
				var prev := a
				for k in range(1, tramos + 1):
					var t := float(k) / tramos
					var p := a.lerp(c, t) + Vector3(0, -0.13 * 4.0 * t * (1.0 - t), 0)  # comba (parábola ≈ catenaria)
					cuerdas.append([_cilindro(0.015, prev.distance_to(p) + 0.01, 5), _entre(prev, p)])
					prev = p
	n.add_child(_pieza("Vigas", vigas, MADERA_OSCURA))
	n.add_child(_pieza("Tablones", tablones, MADERA))
	n.add_child(_pieza("Postes", postes, MADERA_OSCURA))
	n.add_child(_pieza("Nudos", nudos, CUERDA))
	n.add_child(_pieza("Barandilla", cuerdas, CUERDA))
	n.add_child(_pieza("Ataduras", ataduras, CUERDA))
	n.set_meta(&"tablones", cuantos)
	return n


## Transform que lleva un cilindro (eje Y, centrado) de a hasta b.
static func _entre(a: Vector3, b: Vector3) -> Transform3D:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	return Transform3D(Basis(x, y, z), (a + b) * 0.5)


## Tronco para sentarse junto a la hoguera, a lo largo de la caja.
static func tronco_asiento(tam: Vector3) -> Node3D:
	var largo := maxf(tam.x, tam.z)
	var b := Basis(Vector3.BACK, PI / 2.0) if tam.x >= tam.z else Basis(Vector3.RIGHT, PI / 2.0)
	var n := _nodo("Tronco")
	n.add_child(_tronco("Tronco", tam.y * 0.5, largo, Transform3D(b, Vector3(0, tam.y * 0.5, 0))))
	return n


## Armero roto: dos postes y el travesaño, uno de los postes partido y caído, y dos lanzas apoyadas.
static func armero(tam: Vector3) -> Node3D:
	var l := tam.x * 0.5
	var maderas := [
		[_caja_m(Vector3(0.1, tam.y, 0.1)), Transform3D(Basis(), Vector3(-l + 0.1, tam.y * 0.5, 0))],
		[_caja_m(Vector3(0.1, tam.y * 0.45, 0.1)), Transform3D(Basis(), Vector3(l - 0.1, tam.y * 0.22, 0))],
		[_caja_m(Vector3(0.1, tam.y * 0.55, 0.1)),
				Transform3D(Basis(Vector3.BACK, -1.2), Vector3(l + 0.1, 0.12, 0.12))],  # el trozo partido, en el suelo
		[_caja_m(Vector3(tam.x, 0.08, 0.08)), Transform3D(Basis(Vector3.BACK, -0.35), Vector3(0, tam.y * 0.7, 0))],
	]
	var hierros := []
	for x: float in [-0.2, 0.25]:
		var b := Basis(Vector3.RIGHT, 0.32) * Basis(Vector3.BACK, 0.1 * x)
		hierros.append([_cilindro(0.02, tam.y * 1.3, 5), Transform3D(b, Vector3(x, tam.y * 0.6, 0.2))])
	var n := _nodo("Armero")
	n.add_child(_pieza("Madera", maderas, MADERA_OSCURA))
	n.add_child(_pieza("Lanzas", hierros, HIERRO))
	return n


## Estandarte caído: el asta en el suelo a lo largo de la caja (en Z) y el paño rojo desplegado junto a la punta,
## con la estrella dorada de la compañía.
static func estandarte(tam: Vector3) -> Node3D:
	var largo := tam.z
	var asta := [[_cilindro(0.03, largo, 6), Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.03, 0))],
			[_cilindro(0.05, 0.06, 6), Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.04, largo * 0.5))]]
	var pano := [[_caja_m(Vector3(0.75, 0.012, 1.1)),
			Transform3D(Basis(Vector3.UP, 0.08), Vector3(0.38, 0.015, -largo * 0.5 + 0.7))]]
	var estrella := [[_prisma(_estrella(0.22, 0.09, 5), 0.01), Transform3D(Basis(), Vector3(0.38, 0.022, -largo * 0.5 + 0.7))]]
	var n := _nodo("Estandarte")
	n.add_child(_pieza("Asta", asta, MADERA_OSCURA))
	var tela_pano := _pieza("Pano", pano, ROJO)
	tela_pano.material_override = _mat_lona(ROJO.lightened(0.1), ROJO.darkened(0.4), LADO_TRAMA_PANO, 0.0)
	n.add_child(tela_pano)
	n.add_child(_pieza("Estrella", estrella, ORO))
	return n


# --- Sendero -------------------------------------------------------------------------------------------------

## ⑤ Carro volcado bocabajo (caja de 3 × 1,3 × 1,6 m, el largo en X): la caja de tablas en el suelo, una rueda arriba
## en su eje, la otra caída al lado y las varas hacia un extremo.
static func carro() -> Node3D:
	var n := _nodo("Carro")
	var tablas := []
	tablas.append([_caja_m(Vector3(2.4, 0.08, 1.4)), Transform3D(Basis(), Vector3(0, 0.46, 0))])  # el fondo, ahora arriba
	for z: float in [-0.66, 0.66]:
		tablas.append([_caja_m(Vector3(2.4, 0.42, 0.08)), Transform3D(Basis(), Vector3(0, 0.21, z))])
	for x: float in [-1.16, 1.16]:
		tablas.append([_caja_m(Vector3(0.08, 0.42, 1.24)), Transform3D(Basis(), Vector3(x, 0.21, 0))])
	for x: float in [-0.6, 0.0, 0.6]:  # travesaños del fondo
		tablas.append([_caja_m(Vector3(0.12, 0.06, 1.44)), Transform3D(Basis(), Vector3(x, 0.53, 0))])
	var oscuras := []
	var eje_z := Basis(Vector3.RIGHT, PI / 2.0)  # cilindro con su eje a lo largo de Z
	oscuras.append([_cilindro(0.06, 1.7, 6), Transform3D(eje_z, Vector3(0.3, 0.62, 0))])
	oscuras.append([_cilindro(0.5, 0.1, 10), Transform3D(eje_z, Vector3(0.3, 0.62, 0.78))])  # rueda en su sitio
	oscuras.append([_cilindro(0.5, 0.1, 10), Transform3D(Basis(Vector3.BACK, 0.12), Vector3(-1.0, 0.12, -0.2))])  # caída
	for z: float in [-0.45, 0.45]:  # varas que suben desde un extremo
		var b := Basis(Vector3.BACK, 0.45)
		oscuras.append([_caja_m(Vector3(1.1, 0.07, 0.07)), Transform3D(b, Vector3(1.55, 0.3, z))])
	var herrajes := []  # tarea mejora-tutorial: bujes de las ruedas y cantoneras de hierro en las esquinas de la caja
	herrajes.append([_cilindro(0.13, 0.14, 8), Transform3D(eje_z, Vector3(0.3, 0.62, 0.78))])
	herrajes.append([_cilindro(0.13, 0.14, 8), Transform3D(Basis(Vector3.BACK, 0.12), Vector3(-1.0, 0.12, -0.2))])
	for x: float in [-1.17, 1.17]:
		for z: float in [-0.67, 0.67]:
			herrajes.append([_caja_m(Vector3(0.11, 0.44, 0.11)), Transform3D(Basis(), Vector3(x, 0.22, z))])
	n.add_child(_pieza("Tablas", tablas, MADERA))
	n.add_child(_pieza("Ruedas", oscuras, MADERA_OSCURA))
	n.add_child(_pieza("Herrajes", herrajes, HIERRO))
	return n


## Caja de madera caída: cuerpo de tablas y dos flejes más oscuros.
static func caja(tam: Vector3) -> Node3D:
	var n := _nodo("Caja")
	n.add_child(_pieza("Tablas", [[Geometria.caja_biselada(tam * 0.96, 0.03), Transform3D(Basis(), Vector3(0, tam.y * 0.48, 0))]],
			MADERA))
	var flejes := []
	for x: float in [-tam.x * 0.3, tam.x * 0.3]:
		flejes.append([_caja_m(Vector3(0.05, tam.y * 1.0, tam.z * 1.0)), Transform3D(Basis(), Vector3(x, tam.y * 0.5, 0))])
	n.add_child(_pieza("Flejes", flejes, MADERA_OSCURA))
	return n


## Poste con un farol colgado de un brazo, a la altura de la luz (LuzParpadeo pone la llamita y la luz).
static func poste_farol(tam: Vector3) -> Node3D:
	var n := _nodo("Poste")
	var maderas := [[_caja_m(Vector3(0.12, tam.y + 0.2, 0.12)), Transform3D(Basis(), Vector3(0, (tam.y + 0.2) * 0.5, 0))],
			[_caja_m(Vector3(0.35, 0.06, 0.06)), Transform3D(Basis(), Vector3(0.15, tam.y + 0.1, 0))]]
	n.add_child(_pieza("Madera", maderas, MADERA_OSCURA))
	n.add_child(_farol(Vector3(0, tam.y - 0.05, 0)))
	return n


## Farol en el suelo, junto al caballero sentado.
static func farol_suelo() -> Node3D:
	var n := _nodo("Farol")
	n.add_child(_farol(Vector3(0, 0.0, 0)))
	return n


## Jaula del farol: base, techo y cuatro varillas de hierro (la llama la pone LuzParpadeo a su altura).
static func _farol(base: Vector3) -> Node3D:
	var partes := [[_caja_m(Vector3(0.18, 0.03, 0.18)), Transform3D(Basis(), base + Vector3(0, 0.015, 0))],
			[_cilindro(0.0, 0.09, 4, 0.13), Transform3D(Basis(Vector3.UP, PI / 4.0), base + Vector3(0, 0.33, 0))],
			[_cilindro(0.015, 0.08, 5), Transform3D(Basis(), base + Vector3(0, 0.41, 0))]]
	for i in 4:
		var a := TAU * i / 4.0 + PI / 4.0
		partes.append([_caja_m(Vector3(0.015, 0.27, 0.015)), Transform3D(Basis(), base + Vector3(cos(a) * 0.08, 0.15, sin(a) * 0.08))])
	return _pieza("Farol", partes, HIERRO)


# --- Claro y hondonada ----------------------------------------------------------------------------------------

## Montón de huesos de donde se alza el esqueleto del claro (⑨): huesos largos cruzados y una calavera.
static func huesos(tam: Vector3) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var partes := []
	for i in 9:
		var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.BACK, PI / 2.0 + rng.randf_range(-0.3, 0.3))
		var p := Vector3(rng.randf_range(-0.35, 0.35), 0.04 + 0.03 * (i % 3), rng.randf_range(-0.35, 0.35)) * Vector3(tam.x, 1, tam.z)
		partes.append([_cilindro(0.025, rng.randf_range(0.22, 0.38), 5), Transform3D(b, p)])
	var craneo := SphereMesh.new()
	craneo.radius = 0.1
	craneo.height = 0.17
	craneo.radial_segments = 8
	craneo.rings = 4
	partes.append([craneo, Transform3D(Basis(Vector3.BACK, 0.4), Vector3(0.12, 0.09, -0.05))])
	var n := _nodo("Huesos")
	n.add_child(_pieza("Huesos", partes, HUESO))
	return n


## Arbusto: un núcleo alto, una corona de matas bajas alrededor y unos penachos arriba, todo facetado y con las hojas
## del sombreador de las copas (matas, degradado por altura y sombra por debajo), para que tenga bulto y no sea plano.
static func arbusto(tam: Vector3, semilla: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var bolas := [[tam.x * 0.42, 1.55, Vector3(0, tam.y * 0.55, 0)]]  # [radio, alto / radio, centro]
	for i in 6:
		var a := TAU * (i + rng.randf_range(-0.3, 0.3)) / 6.0
		var r := tam.x * rng.randf_range(0.23, 0.33)
		bolas.append([r, rng.randf_range(1.4, 1.75), Vector3(cos(a), 0, sin(a)) * tam.x * rng.randf_range(0.36, 0.5)
				+ Vector3.UP * r * 0.62])
	for i in 4:
		var a := TAU * (i + rng.randf_range(-0.35, 0.35)) / 4.0
		var r := tam.x * rng.randf_range(0.17, 0.25)
		bolas.append([r, rng.randf_range(1.8, 2.3), Vector3(cos(a), 0, sin(a)) * tam.x * rng.randf_range(0.12, 0.27)
				+ Vector3.UP * tam.y * rng.randf_range(0.85, 1.08)])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in bolas:
		var e := SphereMesh.new()
		e.radius = b[0]
		e.height = float(b[0]) * float(b[1])
		e.radial_segments = 7
		e.rings = 4
		var giro := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.BACK, rng.randf_range(-0.25, 0.25))
		st.append_from(e, 0, Transform3D(giro, b[2] as Vector3))
	var mi := MeshInstance3D.new()
	mi.name = "Hojas"
	mi.mesh = st.commit()
	mi.material_override = Recursos.obtener(&"deco_arbusto", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/copa.gdshader") as Shader
		m.set_shader_parameter(&"ruido", RUIDO)
		m.set_shader_parameter(&"color", ARBUSTO)
		m.set_shader_parameter(&"alto_copa", Vector2(0.0, 1.15))
		m.set_shader_parameter(&"bulto", 0.07)
		return m) as ShaderMaterial
	var n := _nodo("Arbusto")
	n.add_child(mi)
	return n


## Antorcha clavada en el suelo: palo, cabeza envuelta y la luz cálida encima (LuzParpadeo).
static func antorcha(tam: Vector3) -> Node3D:
	var n := _nodo("Antorcha")
	n.add_child(_pieza("Palo", [[_cilindro(0.035, tam.y, 6, 0.045), Transform3D(Basis(Vector3.BACK, 0.06), Vector3(0, tam.y * 0.5, 0))]],
			MADERA_OSCURA))
	n.add_child(_pieza("Cabeza", [[_cilindro(0.06, 0.16, 6, 0.05), Transform3D(Basis(), Vector3(0.03, tam.y - 0.02, 0))]],
			BRASA, BRASA_LUZ))
	return n


## Árbol hueco del desvío (⑩): tronco enorme y algo cónico, la copa partida en astillas, raíces que asoman y una
## boca oscura hacia la cámara (sureste), por donde se adivina el hueco. Casi negro, no negro puro.
static func arbol_hueco(radio: float, alto: float) -> Node3D:
	var n := _nodo("ArbolHueco")
	var tronco := [[_cilindro(radio * 0.7, alto, 10, radio), Transform3D(Basis(), Vector3(0, alto * 0.5, 0))]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 10
	for i in 6:  # astillas de la copa partida
		var a := TAU * i / 6.0
		var h := rng.randf_range(0.5, 1.4)
		var b := Basis(Vector3(sin(a), 0, -cos(a)), rng.randf_range(0.1, 0.3))
		tronco.append([_cilindro(0.0, h, 4, radio * 0.28), Transform3D(b, Vector3(cos(a), 0, sin(a)) * radio * 0.55 + Vector3(0, alto + h * 0.45, 0))])
	for i in 5:  # raíces
		var a := TAU * i / 5.0 + 0.3
		var b := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 1.15)
		tronco.append([_cilindro(0.08, radio * 1.3, 5, 0.2), Transform3D(b, Vector3(cos(a), 0, sin(a)) * radio * 1.05 + Vector3(0, 0.15, 0))])
	var corteza := _pieza("Tronco", tronco, CORTEZA)
	corteza.material_override = _mat_madera(CORTEZA, 1)  # corteza (sus caras de arriba, las astillas, como testas)
	corteza.set_instance_shader_parameter(&"radio", radio)
	n.add_child(corteza)
	var boca := SphereMesh.new()
	boca.radius = radio * 0.42
	boca.height = 1.6
	boca.radial_segments = 8
	boca.rings = 4
	var hacia := Vector3(1, 0, 1).normalized()  # la cámara
	var t := Transform3D(Basis(Vector3.UP, PI / 4.0).scaled(Vector3(1, 1, 0.35)), hacia * radio * 0.86 + Vector3(0, 0.85, 0))
	n.add_child(_pieza("Boca", [[boca, t]], Color("0b0907")))
	return n


# --- Ruinas ----------------------------------------------------------------------------------------------------

## Pilar en ruinas: tambores de piedra apilados, cada uno algo desplazado, el último partido en bisel. El izquierdo
## del arco conserva un trozo del dintel. Tarea mejora-tutorial: piedra vieja (escenario.gdshader, tipo 0, con musgo
## que cuelga del borde de arriba de cada tambor); cada tambor es su propia malla, con la meta «piedra», para que
## NivelTutorial le diga al sombreador dónde están su borde de arriba y su base (Geometria.marcar).
static func pilar(tam: Vector3, semilla: int, con_dintel: bool) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var n := _nodo("Pilar")
	n.add_child(_piedra("Zocalo", Geometria.caja_biselada(Vector3(tam.x * 1.25, 0.25, tam.z * 1.25), 0.04),
			Transform3D(Basis(), Vector3(0, 0.125, 0))))
	var y := 0.25
	var i := 0
	while y < tam.y - 0.1:
		var alto := minf(rng.randf_range(0.45, 0.7), tam.y - y)
		var b := Basis(Vector3.UP, rng.randf_range(-0.12, 0.12))
		var off := Vector3(rng.randf_range(-0.04, 0.04), 0, rng.randf_range(-0.04, 0.04))
		n.add_child(_piedra("Tambor%d" % i, Geometria.caja_biselada(Vector3(tam.x * 0.92, alto - 0.02, tam.z * 0.92), 0.05),
				Transform3D(b, off + Vector3(0, y + alto * 0.5, 0))))
		y += alto
		i += 1
	if con_dintel:
		n.add_child(_piedra("Dintel", Geometria.caja_biselada(Vector3(1.8, 0.4, tam.z * 0.95), 0.05),
				Transform3D(Basis(Vector3.BACK, -0.08), Vector3(0.75, tam.y + 0.15, 0))))
	# Un tambor caído al pie (los pilares bajos lo han perdido).
	if tam.y < 2.5:
		n.add_child(_piedra("Caido", Geometria.caja_biselada(Vector3(tam.x * 0.9, 0.5, tam.z * 0.9), 0.05),
				Transform3D(Basis(Vector3.BACK, PI / 2.0 - 0.1) * Basis(Vector3.UP, 0.5), Vector3(tam.x * 0.95, 0.3, 0.2))))
	return n


## Una pieza de piedra vieja de las ruinas (la marca NivelTutorial ya colocada).
static func _piedra(nombre: String, malla: Mesh, t: Transform3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.transform = t
	mi.material_override = material_piedra_vieja()
	mi.set_meta(&"piedra", true)
	return mi


## Material compartido de la piedra vieja (escenario.gdshader, tipo 0). Cada malla que lo use necesita su
## Geometria.marcar (borde de arriba y base). Lo usa también el túmulo del memorial.
static func material_piedra_vieja() -> ShaderMaterial:
	return Recursos.obtener(&"deco_piedra_vieja", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = PIEDRA_SOMBREADOR
		m.set_shader_parameter(&"ruido", RUIDO)
		m.set_shader_parameter(&"tipo", 0)
		return m) as ShaderMaterial


## Brasero: trípode de hierro con un cuenco de brasas (la luz cálida más fuerte del nivel está encima).
static func brasero(tam: Vector3) -> Node3D:
	var hierros := []
	for i in 3:
		var a := TAU * i / 3.0
		var b := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.22)
		hierros.append([_cilindro(0.025, tam.y * 0.85, 5), Transform3D(b, Vector3(cos(a) * 0.18, tam.y * 0.4, sin(a) * 0.18))])
	hierros.append([_cilindro(tam.x * 0.45, 0.16, 9, tam.x * 0.3), Transform3D(Basis(), Vector3(0, tam.y * 0.8, 0))])
	var n := _nodo("Brasero")
	n.add_child(_pieza("Hierro", hierros, HIERRO))
	n.add_child(_pieza("Brasas", [[_cilindro(tam.x * 0.4, 0.05, 9), Transform3D(Basis(), Vector3(0, tam.y * 0.88, 0))]],
			BRASA, BRASA_LUZ * 1.8))
	return n


# --- Armas rotas (junto a los cuerpos) ------------------------------------------------------------------------

## Fragmentos de la espada y el escudo del caballero (arte/escenario/armas_rotas/armas_rotas_v1.py: cortes de sus
## mallas reales), tumbados en el suelo y apagados como el cuerpo: la empuñadura con su tramo de hoja, uno o dos
## trozos más de hoja y el medio escudo, a veces con su pico suelto.
static func armas_rotas(semilla: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var n := _nodo("ArmasRotas")
	var glb := (load(ARMAS_ROTAS) as PackedScene).instantiate()
	var elegidos: Array[String] = ["espada_empunadura", "escudo_mitad"]
	elegidos.append("espada_punta" if rng.randf() < 0.5 else "espada_trozo")
	if rng.randf() < 0.5:
		elegidos.append("espada_trozo" if elegidos[2] == "espada_punta" else "espada_punta")
	if rng.randf() < 0.5:
		elegidos.append("escudo_trozo")
	for nombre in elegidos:
		var mi := glb.find_child(nombre, true, false) as MeshInstance3D
		if not mi:
			continue
		var f := mi.duplicate() as MeshInstance3D
		f.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3.ZERO)
		if nombre.begins_with("escudo"):
			f.position = Vector3(rng.randf_range(0.2, 0.4), 0.0, rng.randf_range(-0.35, 0.0))
		else:
			f.position = Vector3(rng.randf_range(-0.25, 0.15), 0.0, rng.randf_range(-0.2, 0.3))
		for i in f.mesh.get_surface_count():
			var original := f.get_active_material(i)
			if original:
				f.set_surface_override_material(i, Recursos.obtener(
						StringName("cuerpo_%d" % original.get_instance_id()), CuerpoCaido.apagado.bind(original)))
		n.add_child(f)
	glb.free()
	return n


# --- Utilidades ------------------------------------------------------------------------------------------------

static func _nodo(nombre: String) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	return n


## Una malla con las partes dadas ([malla, transform]) fusionadas, de un solo color. La madera (MADERA, MADERA_OSCURA)
## lleva el sombreador de madera, con la veta de cada parte a lo largo de su lado más largo; lo demás, el liso.
## Los dos con no_tapar.
static func _pieza(nombre: String, partes: Array, color: Color, emision := Color.BLACK) -> MeshInstance3D:
	var madera := color == MADERA or color == MADERA_OSCURA
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var i := 0
	for p: Array in partes:
		var malla: Mesh = p[0]
		var t: Transform3D = p[1]
		if madera:
			malla = _con_veta(malla, t, hash(nombre) + i * 7919)
		st.append_from(malla, 0, t)
		i += 1
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = st.commit()
	mi.material_override = _mat_madera(color) if madera else _mat(color, emision)
	return mi


## Copia de la malla con el color de vértice que lee madera_decorado.gdshader: hacia dónde corre la veta (su lado
## más largo, ya girado con t, en rgb) y un tono propio de la parte (a).
static func _con_veta(malla: Mesh, t: Transform3D, semilla: int) -> ArrayMesh:
	var tam := malla.get_aabb().size
	var eje := Vector3.RIGHT
	if tam.y >= tam.x and tam.y >= tam.z:
		eje = Vector3.UP
	elif tam.z >= tam.x:
		eje = Vector3.BACK
	eje = (t.basis * eje).normalized()
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var color := Color(eje.x * 0.5 + 0.5, eje.y * 0.5 + 0.5, eje.z * 0.5 + 0.5, rng.randf())
	var arrays := malla.surface_get_arrays(0)
	var colores := PackedColorArray()
	colores.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colores.fill(color)
	arrays[Mesh.ARRAY_COLOR] = colores
	var copia := ArrayMesh.new()
	copia.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return copia


## Un tronco cortado (corteza en el costado, anillos en las testas): cilindro de su radio y largo con el eje en el Y
## local, colocado con t. quemado: 0 sano, 1 carbón.
static func _tronco(nombre: String, radio: float, largo: float, t: Transform3D, quemado := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = _cilindro(radio, largo, 10)
	mi.transform = t
	mi.material_override = _mat_madera(CORTEZA, 1, quemado)
	mi.set_instance_shader_parameter(&"radio", radio)
	return mi


## Material de madera (madera_decorado.gdshader), compartido (Recursos). modo 0 tablas, 1 tronco.
static func _mat_madera(color: Color, modo := 0, quemado := 0.0) -> ShaderMaterial:
	return Recursos.obtener(StringName("deco_madera_%s_%d_%.2f" % [color.to_html(), modo, quemado]), func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = MADERA_SOMBREADOR
		m.set_shader_parameter(&"ruido", RUIDO)
		m.set_shader_parameter(&"modo", modo)
		var base := MADERA if color == CORTEZA else color
		m.set_shader_parameter(&"claro", base.lightened(0.12))
		m.set_shader_parameter(&"oscuro", base.darkened(0.35))
		m.set_shader_parameter(&"corteza", CORTEZA)
		m.set_shader_parameter(&"quemado", quemado)
		return m)


## Material de tela con trama de tafetán (lona.gdshader), compartido entre piezas iguales (Recursos). «lado»: metros por
## textura de 32 hilos; «rozadura»: cuánto oscurece el pie (0 en un paño tendido).
static func _mat_lona(claro: Color, oscuro: Color, lado: float, rozadura: float) -> ShaderMaterial:
	return Recursos.obtener(StringName("deco_lona_%s_%s_%.2f_%.2f" % [claro.to_html(), oscuro.to_html(), lado, rozadura]), func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = LONA
		m.set_shader_parameter(&"tejido", TEJIDO)
		m.set_shader_parameter(&"ruido", RUIDO)
		m.set_shader_parameter(&"color", claro)
		m.set_shader_parameter(&"color_oscuro", oscuro)
		m.set_shader_parameter(&"lado_trama", lado)
		m.set_shader_parameter(&"rozadura", rozadura)
		return m)


## Material liso de un color, compartido entre piezas iguales (Recursos).
static func _mat(color: Color, emision := Color.BLACK) -> ShaderMaterial:
	return Recursos.obtener(StringName("deco_%s_%s" % [color.to_html(), emision.to_html()]), func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = LISO
		m.set_shader_parameter(&"color", color)
		m.set_shader_parameter(&"emision", emision)
		return m)


static func _caja_m(tam: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = tam
	return b


static func _cilindro(radio: float, alto: float, lados: int, radio_abajo := -1.0) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio if radio_abajo < 0.0 else radio_abajo
	c.height = alto
	c.radial_segments = lados
	c.rings = 1
	return c


## Polígono extruido hacia arriba «alto» m (tapa, base y costados), apoyado en y = 0.
static func _prisma(contorno: PackedVector2Array, alto: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var tris := Geometry2D.triangulate_polygon(contorno)
	for i in range(0, tris.size(), 3):
		var a := contorno[tris[i]]
		var b := contorno[tris[i + 1]]
		var c := contorno[tris[i + 2]]
		_tri_doble(st, Vector3(a.x, alto, a.y), Vector3(b.x, alto, b.y), Vector3(c.x, alto, c.y))
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i + 1) % contorno.size()]
		_quad_doble(st, Vector3(a.x, alto, a.y), Vector3(b.x, alto, b.y), Vector3(b.x, 0, b.y), Vector3(a.x, 0, a.y))
	st.generate_normals()
	return st.commit()


static func _estrella(r: float, r_int: float, puntas: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in puntas * 2:
		var a := PI * i / puntas - PI / 2.0
		pts.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r_int))
	return pts


## Triángulo visible por las dos caras (lona, polígonos planos).
static func _tri_doble(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for v: Vector3 in [a, b, c, a, c, b]:
		st.add_vertex(v)


static func _quad_doble(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri_doble(st, a, b, c)
	_tri_doble(st, a, c, d)
