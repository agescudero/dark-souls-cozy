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
const ACERO_APAGADO := Color("6a6e75")  ## hoja rota: apagada, no brilla
const ESCUDO_AZUL := Color("23364f")  ## campo del escudo, oscurecido
const BRASA := Color("2a1610")
const BRASA_LUZ := Color(0.9, 0.28, 0.08)  ## lo que brilla de las brasas (naranja, no blanco)
const LISO: Shader = preload("res://arte/shaders/liso.gdshader")


## La pieza de un objeto de MapaTutorial.OBJETOS (nombre, tipo, tamaño de su caja), o null si no tiene malla propia
## (los cuerpos los pone CuerpoCaido; los faroles los pone la luz cálida).
static func pieza(nombre: String, tam: Vector3) -> Node3D:
	if nombre == "Hoguera":
		return hoguera()
	if nombre.begins_with("Tienda"):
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
	if nombre == "PiedraPergamino":
		return piedra_plana(tam)
	if nombre == "PostePergamino":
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
	var troncos := []
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var b := Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI / 2.0 - 0.5)
		troncos.append([_cilindro(0.06, 0.62, 6), Transform3D(b, Vector3(cos(a) * 0.12, 0.2, -sin(a) * 0.12))])
	var brasas := [[_cilindro(0.34, 0.06, 9), Transform3D(Basis(), Vector3(0, 0.03, 0))]]
	var n := _nodo("Hoguera")
	n.add_child(_pieza("Piedras", piedras, PIEDRA_OSCURA))
	n.add_child(_pieza("Troncos", troncos, CORTEZA))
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
	lona.material_override = _mat(TELA)
	var n := _nodo("Tienda")
	n.add_child(lona)
	var palos := [[_cilindro(0.035, h, 5), Transform3D(Basis(), Vector3(-l + 0.05, h * 0.5, 0))],
			[_cilindro(0.035, h * 1.1, 5), Transform3D(Basis(Vector3.BACK, 1.35), Vector3(l + 0.2, 0.06, 0.3))]]
	n.add_child(_pieza("Palos", palos, MADERA_OSCURA))
	return n


## Tronco para sentarse junto a la hoguera, a lo largo de la caja.
static func tronco_asiento(tam: Vector3) -> Node3D:
	var largo := maxf(tam.x, tam.z)
	var b := Basis(Vector3.BACK, PI / 2.0) if tam.x >= tam.z else Basis(Vector3.RIGHT, PI / 2.0)
	var n := _nodo("Tronco")
	n.add_child(_pieza("Tronco", [[_cilindro(tam.y * 0.5, largo, 7), Transform3D(b, Vector3(0, tam.y * 0.5, 0))]],
			CORTEZA))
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
	n.add_child(_pieza("Pano", pano, ROJO))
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
	n.add_child(_pieza("Tablas", tablas, MADERA))
	n.add_child(_pieza("Ruedas", oscuras, MADERA_OSCURA))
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


## Piedra plana donde descansa el pergamino.
static func piedra_plana(tam: Vector3) -> Node3D:
	var n := _nodo("Piedra")
	var b := Basis().scaled(Vector3(tam.x * 0.55, tam.y * 0.9, tam.z * 0.55))
	n.add_child(_pieza("Piedra", [[Geometria.roca(77), Transform3D(b, Vector3(0, tam.y * 0.3, 0))]], PIEDRA))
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


## Arbusto: tres o cuatro bolas facetadas apretadas.
static func arbusto(tam: Vector3, semilla: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var partes := []
	for i in 4:
		var r := tam.x * rng.randf_range(0.28, 0.4)
		var e := SphereMesh.new()
		e.radius = r
		e.height = r * 1.6
		e.radial_segments = 7
		e.rings = 4
		var p := Vector3(rng.randf_range(-0.25, 0.25) * tam.x, r * 0.7, rng.randf_range(-0.25, 0.25) * tam.z)
		partes.append([e, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p)])
	var n := _nodo("Arbusto")
	n.add_child(_pieza("Hojas", partes, ARBUSTO))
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
	n.add_child(_pieza("Tronco", tronco, CORTEZA))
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
## del arco conserva un trozo del dintel.
static func pilar(tam: Vector3, semilla: int, con_dintel: bool) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var partes := [[Geometria.caja_biselada(Vector3(tam.x * 1.25, 0.25, tam.z * 1.25), 0.04), Transform3D(Basis(), Vector3(0, 0.125, 0))]]
	var y := 0.25
	while y < tam.y - 0.1:
		var alto := minf(rng.randf_range(0.45, 0.7), tam.y - y)
		var b := Basis(Vector3.UP, rng.randf_range(-0.12, 0.12))
		var off := Vector3(rng.randf_range(-0.04, 0.04), 0, rng.randf_range(-0.04, 0.04))
		partes.append([Geometria.caja_biselada(Vector3(tam.x * 0.92, alto - 0.02, tam.z * 0.92), 0.05),
				Transform3D(b, off + Vector3(0, y + alto * 0.5, 0))])
		y += alto
	if con_dintel:
		partes.append([Geometria.caja_biselada(Vector3(1.8, 0.4, tam.z * 0.95), 0.05),
				Transform3D(Basis(Vector3.BACK, -0.08), Vector3(0.75, tam.y + 0.15, 0))])
	var n := _nodo("Pilar")
	n.add_child(_pieza("Piedra", partes, PIEDRA))
	# Un tambor caído al pie (los pilares bajos lo han perdido).
	if tam.y < 2.5:
		n.add_child(_pieza("Caido", [[Geometria.caja_biselada(Vector3(tam.x * 0.9, 0.5, tam.z * 0.9), 0.05),
				Transform3D(Basis(Vector3.BACK, PI / 2.0 - 0.1) * Basis(Vector3.UP, 0.5), Vector3(tam.x * 0.95, 0.3, 0.2))]], PIEDRA_OSCURA))
	return n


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

## Media espada (hoja partida con su guarda y empuñadura) y medio escudo astillado, tumbados en el suelo y apagados.
static func armas_rotas(semilla: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var n := _nodo("ArmasRotas")
	var largo := rng.randf_range(0.18, 0.32)
	var espada := [[_caja_m(Vector3(0.05, 0.012, largo)), Transform3D(Basis(), Vector3(0, 0.012, largo * 0.5 + 0.05))],
			[_caja_m(Vector3(0.17, 0.025, 0.03)), Transform3D(Basis(), Vector3(0, 0.015, 0.04))]]
	var empunadura := [[_cilindro(0.016, 0.1, 5), Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.016, -0.02))]]
	var hoja := _nodo("Espada")
	hoja.add_child(_pieza("Hoja", espada, ACERO_APAGADO))
	hoja.add_child(_pieza("Empunadura", empunadura, MADERA_OSCURA))
	hoja.rotation.y = rng.randf() * TAU
	hoja.position = Vector3(rng.randf_range(-0.15, 0.15), 0, rng.randf_range(-0.1, 0.1))
	n.add_child(hoja)
	var escudo := _nodo("Escudo")
	escudo.add_child(_pieza("Campo", [[_prisma(_medio_escudo(0.24, rng), 0.03), Transform3D()]], ESCUDO_AZUL))
	escudo.rotation.y = rng.randf() * TAU
	escudo.position = Vector3(rng.randf_range(0.25, 0.4), 0.0, rng.randf_range(-0.35, 0.0))
	n.add_child(escudo)
	return n


## Contorno de medio escudo redondo: la mitad curva y un borde astillado en zigzag.
static func _medio_escudo(r: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 9:
		var a := PI * i / 8.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	for i in range(5, 0, -1):  # astillas de vuelta, de -r a r
		pts.append(Vector2(-r + 2.0 * r * (5 - i + 0.5) / 5.0, rng.randf_range(-0.05, 0.03)))
	return pts


# --- Utilidades ------------------------------------------------------------------------------------------------

static func _nodo(nombre: String) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	return n


## Una malla con las partes dadas ([malla, transform]) fusionadas, de un solo color (sombreador liso, con no_tapar).
static func _pieza(nombre: String, partes: Array, color: Color, emision := Color.BLACK) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Array in partes:
		st.append_from(p[0] as Mesh, 0, p[1] as Transform3D)
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = st.commit()
	mi.material_override = _mat(color, emision)
	return mi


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
