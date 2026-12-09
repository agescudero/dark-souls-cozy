class_name MapaTutorial
extends RefCounted
## Geometría del nivel tutorial «El campamento caído» como datos puros: zonas, caminos, arroyo, puente, alturas del
## suelo y objetos. No crea nodos (eso lo hace NivelTutorial): así se puede probar sin el motor.
##
## Coordenadas del mapa de Álvaro (juego/tasks/tutorial-v1/recursos/tutorial_01_mapa.png): metros, X = este, Z = sur
## (−Z = norte), Y = arriba, origen en la esquina superior izquierda del mapa. La escena las usa tal cual.
##
## La pieza central es transitable(p): una «distancia con signo» (como un SDF): > 0 dentro de lo que se puede pisar,
## < 0 fuera, y su valor absoluto ≈ metros hasta el borde. Con ella se pintan los caminos, se levantan los límites
## invisibles (justo donde vale 0) y se plantan los árboles (donde es negativa).

## Z0 campamento: claro irregular (centro, radio medio).
const CAMPAMENTO := [Vector2(12, 37), 9.5]
## Z1 sendero de los estandartes (ancho 4,5 m).
const SENDERO: PackedVector2Array = [Vector2(17, 32.5), Vector2(21.5, 24.5), Vector2(19.5, 17), Vector2(23, 10.5),
		Vector2(29, 8), Vector2(35.5, 8)]
const ANCHO_SENDERO := 4.5
## Z2 claro del primer hueso (centro, radio).
const CLARO := [Vector2(42, 8), 7.0]
## Z3 hondonada de las luciérnagas (ancho 5 m) y el desvío al árbol hueco (2,8 m).
const HONDONADA: PackedVector2Array = [Vector2(47, 11.5), Vector2(53, 18), Vector2(51.5, 25), Vector2(55, 30.5),
		Vector2(61, 33.5), Vector2(67.5, 30.5), Vector2(72, 27), Vector2(76.5, 26)]
const ANCHO_HONDONADA := 5.0
const DESVIO: PackedVector2Array = [Vector2(52, 22), Vector2(48.5, 24), Vector2(45.8, 25.4)]
const ANCHO_DESVIO := 2.8
## Z4 ruinas del vado: polígono, a Y +0,5, con rampa desde x ≈ 72.
const RUINAS: PackedVector2Array = [Vector2(75.5, 22), Vector2(77, 16), Vector2(82, 14), Vector2(89, 14),
		Vector2(92.5, 17.5), Vector2(92.5, 26), Vector2(89.5, 30), Vector2(80, 30.5), Vector2(75.5, 28.5)]
const ALTURA_RUINAS := 0.5
const RAMPA := Vector2(72.0, 75.8)  ## x donde empieza y acaba la rampa que sube a las ruinas
## Salida norte, del arco roto al derrumbe (rectángulo x0, z0, ancho, fondo). Va a la altura de las ruinas.
const SALIDA_NORTE := Rect2(83.6, 9.6, 4.8, 5.4)
## Arroyo: cauce de 2,6 m a Y −1 con orillas en talud de 0,6 m. No se puede pisar salvo por el puente.
const ARROYO: PackedVector2Array = [Vector2(64, -1), Vector2(61, 10), Vector2(58.5, 19), Vector2(57, 25),
		Vector2(55, 30.8), Vector2(52.5, 38), Vector2(51, 44), Vector2(49.5, 51)]
const ANCHO_ARROYO := 2.6
const TALUD := 0.6
const FONDO_ARROYO := -1.0
## Puente: centro, largo × ancho y dirección (la del tramo (55, 30,5) → (61, 33,5)). Su tablero está a Y −0,25 y el
## camino baja suavemente hasta él.
const PUENTE := Vector2(55.1, 30.5)
const PUENTE_TAM := Vector2(5.2, 2.6)
const PUENTE_DIR := Vector2(6, 3)
const PUENTE_Y := -0.25
const BAJADA_PUENTE := Vector2(2.4, 6.5)  ## m desde el centro del puente: a qué distancia empieza y acaba la bajada

## Límites del dibujo (mapa) y margen de bosque de fondo alrededor.
const MAPA := Rect2(0, 0, 100, 50)
const MARGEN := 15.0

## Puntos del recorrido (marcadores en la escena): beats B01–B15, checkpoints e inicio.
const BEATS := {
	&"B01": Vector2(11, 40), &"B02": Vector2(14.5, 37.5), &"B03": Vector2(18.2, 30.4), &"B04": Vector2(23.4, 20.8),
	&"B05": Vector2(19.4, 13.8), &"B06": Vector2(20, 16), &"B07": Vector2(32.2, 9.4), &"B08": Vector2(37, 8),
	&"B09": Vector2(45, 8.5), &"B10": Vector2(46, 25.4), &"B11": Vector2(55.1, 30.5), &"B12": Vector2(77.5, 26.2),
	&"B13": Vector2(83, 21.5), &"B14": Vector2(79.3, 25.0), &"B15": Vector2(86, 12.4),
	&"CP1": Vector2(30.3, 8), &"CP2": Vector2(76, 26), &"Inicio": Vector2(11, 40),
}

## Rocas con colisión: [centro, radio]. Las dos primeras forman el paso estrecho de ⑦ (≈ 2,8 m entre ellas);
## las cuatro últimas, el derrumbe de la salida norte.
const ROCAS := [
	[Vector2(34.5, 4.9), 1.6], [Vector2(34.5, 11.1), 1.6],
	[Vector2(38.6, 2.4), 0.9], [Vector2(48.6, 3.4), 0.8], [Vector2(36.2, 13.6), 0.7],
	[Vector2(84.6, 10.4), 1.3], [Vector2(86.4, 9.9), 1.4], [Vector2(88.0, 10.7), 1.1], [Vector2(85.6, 11.6), 0.8],
]

## Objetos de greybox (cajas; en la fase 6 se cambian por su malla): [nombre, centro, tamaño (x, y, z), giro Y en
## grados, colisión, color]. Los tamaños son orientativos.
const OBJETOS := [
	# Z0 campamento
	["Hoguera", Vector2(12, 37), Vector3(1.0, 0.3, 1.0), 0.0, true, "brasa"],
	["Tienda1", Vector2(6, 31), Vector3(2.4, 1.6, 2.0), 20.0, true, "tela"],
	["Tienda2", Vector2(5.5, 44), Vector3(2.4, 1.6, 2.0), -15.0, true, "tela"],
	["Tienda3", Vector2(18.5, 44.5), Vector3(2.4, 1.6, 2.0), 35.0, true, "tela"],
	["Asiento1", Vector2(13.9, 37.2), Vector3(0.4, 0.35, 1.4), 10.0, true, "madera"],
	["Asiento2", Vector2(11.0, 35.3), Vector3(1.4, 0.35, 0.4), 25.0, true, "madera"],
	["Asiento3", Vector2(10.3, 38.4), Vector3(1.4, 0.35, 0.4), -40.0, true, "madera"],
	["Armero", Vector2(19, 37.5), Vector3(1.6, 1.2, 0.4), 80.0, true, "madera"],
	["Estandarte", Vector2(18.4, 30.0), Vector3(0.8, 0.04, 3.77), 32.0, false, "estandarte"],
	["CuerpoArmas", Vector2(14.5, 37.5), Vector3(0.5, 0.25, 1.0), 60.0, false, "cuerpo_armas"],
	["Cuerpo1", Vector2(7, 35), Vector3(0.5, 0.25, 1.0), 30.0, false, "cuerpo"],
	["Cuerpo2", Vector2(9, 31.5), Vector3(0.5, 0.25, 1.0), -60.0, false, "cuerpo"],
	["Cuerpo3", Vector2(13, 43.5), Vector3(0.5, 0.25, 1.0), 80.0, false, "cuerpo"],
	["Cuerpo4", Vector2(6.5, 41), Vector3(0.5, 0.25, 1.0), -20.0, false, "cuerpo"],
	["Cuerpo5", Vector2(17.5, 41.5), Vector3(0.5, 0.25, 1.0), 45.0, false, "cuerpo"],
	["Cuerpo6", Vector2(16.5, 32), Vector3(0.5, 0.25, 1.0), -100.0, false, "cuerpo"],
	["Cuerpo7", Vector2(4.5, 37.5), Vector3(0.5, 0.25, 1.0), 10.0, false, "cuerpo"],
	# Z1 sendero
	["CaballeroSentado", Vector2(24.3, 20.6), Vector3(0.5, 0.7, 0.5), -80.0, true, "cuerpo"],
	["Farol1", Vector2(23.4, 21.9), Vector3(0.2, 0.4, 0.2), 0.0, true, "luz"],
	["Carro", Vector2(19.4, 13.8), Vector3(3.0, 1.3, 1.6), 30.0, true, "madera"],
	["CajaCaida1", Vector2(18.2, 15.2), Vector3(0.5, 0.5, 0.5), 15.0, true, "madera"],
	["CajaCaida2", Vector2(17.9, 12.6), Vector3(0.5, 0.5, 0.5), 50.0, true, "madera"],
	["PiedraPergamino", Vector2(32.2, 9.4), Vector3(0.7, 0.35, 0.5), 10.0, true, "piedra"],
	["PostePergamino", Vector2(31.3, 10.5), Vector3(0.15, 1.8, 0.15), 0.0, true, "luz"],
	# Z2 claro
	["MontonHuesos", Vector2(45, 8.5), Vector3(1.0, 0.3, 1.0), 0.0, false, "hueso"],
	# Z3 hondonada
	["Arbusto1", Vector2(50.4, 22.4), Vector3(1.2, 0.8, 1.2), 0.0, false, "arbusto"],
	["Arbusto2", Vector2(49.6, 25.4), Vector3(1.2, 0.8, 1.2), 30.0, false, "arbusto"],
	["Arbusto3", Vector2(51.4, 24.6), Vector3(1.2, 0.8, 1.2), 60.0, false, "arbusto"],
	["Antorcha", Vector2(74.2, 23.4), Vector3(0.15, 1.4, 0.15), 0.0, true, "luz"],
	# Z4 ruinas
	["Pilar1", Vector2(78.6, 17.1), Vector3(1.0, 2.6, 1.0), 8.0, true, "piedra"],
	["Pilar2", Vector2(90.8, 16.1), Vector3(1.0, 2.2, 1.0), -12.0, true, "piedra"],
	["Pilar3", Vector2(80.2, 28.9), Vector3(1.0, 2.4, 1.0), 20.0, true, "piedra"],
	["Pilar4", Vector2(86.8, 29.3), Vector3(1.0, 1.8, 1.0), -5.0, true, "piedra"],
	["Pilar5", Vector2(91.1, 27.8), Vector3(1.0, 2.8, 1.0), 14.0, true, "piedra"],
	["ArcoIzq", Vector2(83.6, 14.6), Vector3(0.9, 3.2, 0.9), 0.0, true, "piedra"],
	["ArcoDer", Vector2(87.6, 14.6), Vector3(0.9, 2.3, 0.9), 0.0, true, "piedra"],
	["Brasero", Vector2(88.2, 26.6), Vector3(0.7, 0.8, 0.7), 0.0, true, "brasa"],
]
## Arboledas muertas: árboles sin copa, solo troncos, donde las copas (anchas y bajas) taparían algo que se tiene que
## ver desde el camino:
##   - al norte del sendero (⑥): por ella cruza el esqueleto del presagio, y se le ve entre los troncos;
##   - junto al árbol hueco (⑩): entre el camino y la llamita del desvío, para que su brillo invite desde la hondonada.
const ARBOLEDA_MUERTA: PackedVector2Array = [Vector2(17.0, 8.6), Vector2(18.0, 4.0), Vector2(26.5, 2.0),
		Vector2(29.5, 0.8), Vector2(31.0, 3.0), Vector2(30.5, 5.7), Vector2(28.0, 6.0), Vector2(22.0, 8.6),
		Vector2(20.5, 9.8), Vector2(18.6, 10.5)]
const ARBOLEDA_HUECO: PackedVector2Array = [Vector2(44.5, 26.5), Vector2(47.0, 25.8), Vector2(49.8, 24.4),
		Vector2(51.0, 27.0), Vector2(49.5, 29.5), Vector2(45.5, 29.5)]
## Ruta del esqueleto del presagio: sale del bosque vivo (oculto por las copas), cruza la arboleda muerta y vuelve a
## perderse entre las copas. La del prompt, (16, 5,5) → (22,5, 3,2) → (29,5, 1,5), iba 4–6 m dentro del bosque, tapada.
const RUTA_PRESAGIO: PackedVector2Array = [Vector2(15.0, 8.0), Vector2(19.5, 5.6), Vector2(26.5, 3.8),
		Vector2(30.5, 1.0)]
## Árbol hueco gigante del desvío (⑩): centro y radio del tronco.
const ARBOL_HUECO := [Vector2(44, 26.3), 1.8]
## Árbol contra el que está sentado el caballero muerto (④).
const ARBOL_SENTADO := Vector2(24.95, 20.5)
## Lo que tiene que verse desde la cámara aunque esté al borde del bosque: el caballero sentado (④) y el estandarte.
const VISTAS: Array[Vector2] = [Vector2(24.3, 20.6), Vector2(18.4, 30.0)]

## Checkpoints (F5), en orden: [nombre, hacia dónde mira el caballero al reaparecer]. Su sitio está en BEATS.
## CP1, a la entrada del claro, mirando al este (al claro); CP2, al pie de la rampa, mirando a la plaza de las ruinas.
const CHECKPOINTS := [[&"CP1", Vector2(1, 0)], [&"CP2", Vector2(8, -4)]]
## Radio (m) en que se activa un checkpoint: cubre el ancho del sendero (4,5 m) y de la hondonada (5 m).
const RADIO_CHECKPOINT := 3.0

## Atmósfera (F6). Haces de luna: [centro, radio del círculo de luz en el suelo]. Iluminan lo que importa: las armas
## de ② (lo que brilla se puede usar), el claro del combate como un foco de escenario y dos respiros de la hondonada.
const HACES := [[Vector2(14.5, 37.5), 2.2], [Vector2(42, 8), 4.0], [Vector2(53, 18.5), 2.5], [Vector2(63.5, 32.5), 2.5]]
## Luces cálidas (naranja apagado, con parpadeo): [nombre, posición, altura de la llama, energía, alcance]. Son los
## señuelos que llevan de un objetivo al siguiente; el brasero de las ruinas, la más fuerte.
const LUCES_CALIDAS := [
	[&"Hoguera", Vector2(12, 37), 1.2, 4.0, 12.0],  # alumbra todo el campamento (Álvaro: «apenas alumbra»)
	[&"FarolSentado", Vector2(23.4, 21.9), 0.35, 0.9, 3.5],
	[&"FarolPergamino", Vector2(31.3, 10.5), 1.75, 1.1, 4.5],
	[&"Antorcha", Vector2(74.2, 23.4), 1.45, 1.5, 6.0],
	[&"Brasero", Vector2(88.2, 26.6), 0.9, 4.5, 11.0],
]
## Luciérnagas: [centro, cuántas]. En el desvío del árbol hueco, más.
const LUCIERNAGAS := [[Vector2(21, 20), 14], [Vector2(26, 9), 12], [Vector2(55.5, 27.5), 16], [Vector2(47.5, 24.5), 26],
		[Vector2(64, 33), 16]]
## Rastro de luciérnagas que marca la salida del campamento (③): del borde del campamento al sendero, cada vez más
## lejos, hasta la nube de (21, 20). Álvaro no veía por dónde se salía del primer claro.
const RASTRO_SALIDA: PackedVector2Array = [Vector2(15.6, 34.6), Vector2(17, 32.5), Vector2(18.3, 30.2),
		Vector2(19.6, 27.9), Vector2(20.9, 25.6), Vector2(21.3, 23.0)]
## Donde ulula el búho, de vez en cuando.
const BUHO := Vector2(59.6, 21.2)


## Qué se pisa en un punto (para el sonido de los pasos): madera en el puente, piedra en las losas de las ruinas,
## tierra en el resto.
static func suelo_en(p: Vector2) -> StringName:
	if en_puente(p) > 0.0:
		return &"madera"
	if Geometry2D.is_point_in_polygon(p, RUINAS):
		return &"piedra"
	return &"tierra"


## Zonas de enemigos (como Nivel.ZONAS en la demo): los enemigos solo persiguen dentro de la suya.
##   claro: el círculo de la correa del esqueleto del claro (9 m alrededor del centro), así la zona no le corta antes;
##   ruinas: la meseta (polígono RUINAS), sin la rampa: B no baja a la hondonada.
const ZONA_CLARO := [Vector2(42, 8), 9.0]


## La zona de enemigos a la que pertenece un punto (&"" fuera de ellas).
static func zona_en(p: Vector2) -> StringName:
	if p.distance_to(ZONA_CLARO[0]) <= ZONA_CLARO[1]:
		return &"claro"
	if Geometry2D.is_point_in_polygon(p, RUINAS):
		return &"ruinas"
	return &""


## ¿Va aquí un árbol muerto (sin copa)? Ver ARBOLEDA_MUERTA y ARBOLEDA_HUECO.
static func en_arboleda_muerta(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, ARBOLEDA_MUERTA) or Geometry2D.is_point_in_polygon(p, ARBOLEDA_HUECO)


# --- Transitable -------------------------------------------------------------------------------

## Distancia con signo a lo transitable: > 0 dentro, < 0 fuera (≈ metros al borde).
static func transitable(p: Vector2) -> float:
	var s := _campamento(p)
	s = maxf(s, ANCHO_SENDERO * 0.5 - distancia_polilinea(p, SENDERO))
	s = maxf(s, CLARO[1] - p.distance_to(CLARO[0]))
	s = maxf(s, ANCHO_HONDONADA * 0.5 - distancia_polilinea(p, HONDONADA))
	s = maxf(s, ANCHO_DESVIO * 0.5 - distancia_polilinea(p, DESVIO))
	s = maxf(s, distancia_poligono(p, RUINAS))
	s = maxf(s, caja_con_signo(p, SALIDA_NORTE))
	# El arroyo y sus taludes no se pisan; el puente sí.
	s = minf(s, distancia_polilinea(p, ARROYO) - (ANCHO_ARROYO * 0.5 + TALUD))
	return maxf(s, en_puente(p))


## Distancia con signo al tablero del puente (> 0 encima).
static func en_puente(p: Vector2) -> float:
	var u := PUENTE_DIR.normalized()
	var d := p - PUENTE
	var a := absf(d.dot(u))
	var b := absf(d.dot(u.orthogonal()))
	return minf(PUENTE_TAM.x * 0.5 - a, PUENTE_TAM.y * 0.5 - b)


## Borde un poco irregular: el claro del campamento no es un círculo perfecto.
static func _campamento(p: Vector2) -> float:
	var c: Vector2 = CAMPAMENTO[0]
	var ang := (p - c).angle()
	var r: float = CAMPAMENTO[1] + 0.5 * sin(3.0 * ang + 1.0) + 0.3 * sin(5.0 * ang + 2.0)
	return r - p.distance_to(c)


static func caja_con_signo(p: Vector2, r: Rect2) -> float:
	return minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))


# --- Alturas -----------------------------------------------------------------------------------

## Altura del suelo en un punto (Y del terreno; el tablero del puente va aparte).
static func altura(p: Vector2) -> float:
	var h := 0.0
	# Bajada suave del camino hasta el puente.
	var dp := p.distance_to(PUENTE)
	h = minf(h, PUENTE_Y * (1.0 - smoothstep(BAJADA_PUENTE.x, BAJADA_PUENTE.y, dp)))
	# Cauce y taludes del arroyo.
	var da := distancia_polilinea(p, ARROYO) - ANCHO_ARROYO * 0.5
	if da < TALUD:
		h = minf(h, lerpf(FONDO_ARROYO, 0.0, smoothstep(0.0, TALUD, da)))
	# Meseta de las ruinas (con la salida norte) y rampa de subida.
	var m := maxf(distancia_poligono(p, RUINAS), caja_con_signo(p, SALIDA_NORTE))
	if m > -0.4:
		h = maxf(h, ALTURA_RUINAS * smoothstep(-0.4, 0.2, m))
	if p.x > RAMPA.x - 1.0 and p.x < RUINAS[0].x + 1.0 and distancia_segmento(p, HONDONADA[6], HONDONADA[7]) < 4.0:
		h = maxf(h, ALTURA_RUINAS * smoothstep(RAMPA.x, RAMPA.y, p.x))
	return h


## Altura de lo que se pisa en un punto: el puente o el terreno.
static func altura_pisable(p: Vector2) -> float:
	return PUENTE_Y if en_puente(p) > 0.0 else altura(p)


# --- Utilidades geométricas --------------------------------------------------------------------

static func distancia_segmento(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


static func distancia_polilinea(p: Vector2, linea: PackedVector2Array) -> float:
	var d := INF
	for i in linea.size() - 1:
		d = minf(d, distancia_segmento(p, linea[i], linea[i + 1]))
	return d


## Distancia con signo a un polígono: > 0 dentro.
static func distancia_poligono(p: Vector2, poli: PackedVector2Array) -> float:
	var d := INF
	for i in poli.size():
		d = minf(d, distancia_segmento(p, poli[i], poli[(i + 1) % poli.size()]))
	return d if Geometry2D.is_point_in_polygon(p, poli) else -d


static func largo_polilinea(linea: PackedVector2Array) -> float:
	var l := 0.0
	for i in linea.size() - 1:
		l += linea[i].distance_to(linea[i + 1])
	return l
