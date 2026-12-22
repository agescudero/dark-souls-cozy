class_name MapaSello
extends RefCounted
## Datos puros del tramo 4 del tutorial, «El sello drazgo» (docs/niveles/tutorial_04_prompt.md §2–§4 y
## tutorial_04_nivel.json), en sus coordenadas LOCALES: metros, X = este, Z = sur (en los Vector2, y = Z). Mundo = local +
## DESPLAZAMIENTO. Desde el tramo 3: x₄ = x₃ y z₄ = z₃ + 44.
##
## Lo pisable son «formas» (como en MapaCamara): el pasillo del relieve, la escalinata, la sala del sello, el umbral de
## la puerta, el mirador y el arranque de la bajada. La ladera de alrededor la calcula CampoSello.

const DESPLAZAMIENTO := Vector3(188.0, 0.0, -115.0)
## El dibujo del tramo acaba en z = 46: las celdas de z ≥ 46 (arco, cámara) son del tramo 3, que además va antes en la
## lista y gana donde se solapan (NivelPorTramos.dueno).
const MAPA := Rect2(0, 0, 48, 46)
const MARGEN := 15.0
## Al oeste de x = 14, muy lejos de la bajada, el dibujo es del tramo 5 (ver Tramo.cede).
const CEDE_OESTE := 14.0

# --- Lo pisable -------------------------------------------------------------------------------------

const ALTURA_PASILLO := 10.0  ## como la cámara: el pasillo y el principio de la escalinata
const ALTURA_SALA := 11.5  ## todo lo demás
const ANCHO_CAMINO := 4.0
const ESCALINATA_ABAJO := 43.0  ## llana (+10) hasta aquí; rampa de 14° hasta ESCALINATA_ARRIBA
const ESCALINATA_ARRIBA := 37.0

## La salida del tramo 3 vista desde aquí: solo para que la costura no levante ladera (el pasillo empieza 1 m más allá).
const SALIDA_3: PackedVector2Array = [Vector2(20, 54.5), Vector2(20, 46)]
const PASILLO: PackedVector2Array = [Vector2(18, 47), Vector2(18, 36.5), Vector2(21.5, 33), Vector2(30, 33), Vector2(30, 25),
		Vector2(34, 25), Vector2(34, 37), Vector2(22, 37), Vector2(22, 47)]
const ESCALINATA: PackedVector2Array = [Vector2(20, 43), Vector2(20, 37)]
const SALA: PackedVector2Array = [Vector2(25, 12), Vector2(39, 12), Vector2(41, 14), Vector2(41, 24), Vector2(39, 26),
		Vector2(25, 26), Vector2(23, 24), Vector2(23, 14)]
const UMBRAL: PackedVector2Array = [Vector2(29, 10.5), Vector2(35, 10.5), Vector2(35, 12.5), Vector2(29, 12.5)]
const MIRADOR: PackedVector2Array = [Vector2(27, 11), Vector2(37, 11), Vector2(40, 8.5), Vector2(40, 3), Vector2(22, 3),
		Vector2(22, 8)]
## El JSON dibuja la bajada rayada hasta x = 6 («bloqueado»: será otro diseño); aquí solo se pisa hasta x = 16.
const BAJADA: PackedVector2Array = [Vector2(22, 5.5), Vector2(16, 5.5)]
const ANCHO_BAJADA := 3.0

## Las formas se solapan 0,5 m o más en cada unión (pasillo ↔ sala, mirador ↔ umbral ↔ sala): el límite invisible sigue la línea
## «distancia = 0» y, con los bordes justo encima uno del otro, cerraría el paso en la propia costura.
## [id, forma, datos, ancho o radio, suelo]
const FORMAS := [
	[&"salida3", &"camino", SALIDA_3, ANCHO_CAMINO, &"piedra"],
	[&"pasillo", &"poligono", PASILLO, 0.0, &"piedra"],
	[&"escalinata", &"camino", ESCALINATA, ANCHO_CAMINO, &"piedra"],
	[&"sala", &"poligono", SALA, 0.0, &"losas"],
	[&"umbral", &"poligono", UMBRAL, 0.0, &"losas"],
	[&"mirador", &"poligono", MIRADOR, 0.0, &"losas"],
	[&"bajada", &"camino", BAJADA, ANCHO_BAJADA, &"piedra"],
]
## Las que tienen pendiente: donde se solapan con una llana, manda ella.
const PENDIENTES: Array[StringName] = [&"escalinata"]

# --- Muros (cajas) ---------------------------------------------------------------------------------

const ALTO_MURO_PASILLO := 2.56  ## al oeste y al norte del pasillo (también el chaflán del relieve): la pieza `muro_alto` del kit (t4-atmosfera; antes 3,5 m en caja)
const ALTO_MURO_SALA := 5.0  ## norte, noroeste, noreste y oeste de la sala
const ALTO_PRETIL := 1.0  ## el resto: nunca tapan al caballero
const LIMITE_MIRADOR := 3.0  ## m: el límite invisible al norte, sobre la balaustrada
const LARGO_PIEZA := 2.0  ## m: los muros se parten en piezas de este largo para seguir la escalinata
## [puntos de la línea, grosor, alto]: JSON «muros» y tutorial_04_prompt.md §2.
const MUROS := [
	[[Vector2(17.5, 47), Vector2(17.5, 36.29), Vector2(21.29, 32.5), Vector2(29.5, 32.5), Vector2(29.5, 29)], 1.0, ALTO_MURO_PASILLO],
	[[Vector2(29.5, 29), Vector2(29.5, 26.5)], 0.8, ALTO_PRETIL],  # el final, bajo: un muro alto aquí taparía el rincón suroeste de la sala
	[[Vector2(22.5, 47), Vector2(22.5, 37.5), Vector2(34.5, 37.5), Vector2(34.5, 26.5)], 0.8, ALTO_PRETIL],
	[[Vector2(22.5, 24.21), Vector2(22.5, 13.79), Vector2(24.79, 11.5), Vector2(29, 11.5)], 1.0, ALTO_MURO_SALA],
	[[Vector2(35, 11.5), Vector2(39.21, 11.5), Vector2(41.5, 13.79)], 1.0, ALTO_MURO_SALA],
	[[Vector2(41.5, 13.79), Vector2(41.5, 24.21), Vector2(39.21, 26.5), Vector2(34.5, 26.5)], 0.8, ALTO_PRETIL],
	[[Vector2(29.5, 26.5), Vector2(24.79, 26.5), Vector2(22.5, 24.21)], 0.8, ALTO_PRETIL],
	[[Vector2(22, 2.5), Vector2(40.5, 2.5), Vector2(40.5, 8.7), Vector2(37.5, 11.2)], 0.6, ALTO_PRETIL],
]

# --- Objetos ----------------------------------------------------------------------------------------

## La puerta drazga grande: centro del vano y tamaño de la losa (grosor, alto, ancho). Va a lo largo de X.
const PUERTA := Vector2(32, 11.5)
const PUERTA_TAM := Vector3(0.8, 4.5, 6.0)
## Pedestales: [centro, lado, alto]. Plinto de 1,3 m: no se sube (el salto es de 1 m).
const PEDESTALES := [[Vector2(26.5, 15), 2.4, 1.3], [Vector2(37.5, 15), 2.4, 1.3]]
## Rocas del mirador: [centro, radio].
const ROCAS := [[Vector2(24.2, 9.6), 0.9], [Vector2(38.6, 3.9), 0.7]]
## El panel de relieve del chaflán, de un extremo a otro; mira al sureste.
const RELIEVE: Array[Vector2] = [Vector2(18.8, 35.7), Vector2(20.7, 33.8)]  ## 2,7 m: lo que mide la pieza `relieve_baston`
const ALTO_RELIEVE := 0.4  ## m sobre el suelo del pasillo

# --- Beats y «Continuará…» ---------------------------------------------------------------------------

## Los del JSON caen dentro de un muro, de la puerta o de un plinto: los marcadores quedan delante.
const BEATS := {
	&"T4_B06": Vector2(20.6, 35.6), &"T4_B07": Vector2(32, 13), &"T4_B08": Vector2(37.5, 19.5), &"T4_B09": Vector2(32, 13),
	&"T4_B10": Vector2(32, 3.3), &"T4_B11": Vector2(19, 5.5),
}
## Un recorrido de referencia, de la salida del tramo 3 a la bajada (los guiones).
const RUTA: PackedVector2Array = [Vector2(20, 50), Vector2(20, 38), Vector2(23, 35), Vector2(32, 35), Vector2(32, 27),
		Vector2(32, 20), Vector2(32, 13), Vector2(32, 8), Vector2(26, 5.5), Vector2(20, 5.5)]
## Dónde aparece el caballero en los avances del menú.
const AVANCE_SALA := Vector2(32, 22)
const AVANCE_MIRADOR := Vector2(32, 10.4)  ## justo tras la puerta: el atajo llega al trigger de la panorámica (z = 9,5)
## La panorámica (t4-panoramica): trigger, dónde se asoma el caballero y su «Contemplar».
const PANORAMICA_A := Vector2(29, 9.5)
const PANORAMICA_B := Vector2(35, 9.5)
const ASOMO := Vector2(32, 3.6)
const CONTEMPLAR := Vector2(32, 3.3)

# --- Consultas ---------------------------------------------------------------------------------------

static func distancia_forma(f: Array, p: Vector2) -> float:
	return Geometria.distancia_forma(f, p)


static func transitable(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		s = maxf(s, distancia_forma(f, p))
	return s


## La forma que manda en un punto: si está dentro de una con pendiente, esa; si no, la que más dentro lo tiene.
static func forma_en(p: Vector2) -> Array:
	var mejor: Array = []
	var d_mejor := -INF
	for f: Array in FORMAS:
		var d := distancia_forma(f, p)
		if d >= 0.0 and f[0] in PENDIENTES:
			return f
		if d > d_mejor:
			d_mejor = d
			mejor = f
	return mejor


static func altura(p: Vector2) -> float:
	return altura_forma(forma_en(p)[0], p)


static func altura_forma(id: StringName, p: Vector2) -> float:
	match id:
		&"salida3":
			return ALTURA_PASILLO
		&"pasillo":
			return ALTURA_PASILLO if p.y > ESCALINATA_ABAJO else ALTURA_SALA
		&"escalinata":
			return altura_escalinata(p.y)
	return ALTURA_SALA


static func altura_escalinata(z: float) -> float:
	return lerpf(ALTURA_SALA, ALTURA_PASILLO, clampf((z - ESCALINATA_ARRIBA) / (ESCALINATA_ABAJO - ESCALINATA_ARRIBA), 0.0, 1.0))


## Lo más alto que llega una forma (hasta dónde puede levantar ladera).
static func techo(id: StringName) -> float:
	return ALTURA_PASILLO if id == &"salida3" else ALTURA_SALA


static func losas(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		if f[4] == &"losas":
			s = maxf(s, distancia_forma(f, p))
	return s


static func suelo_en(_p: Vector2) -> StringName:
	return &"piedra"


## Sin enemigos en todo el tramo (tutorial_04_prompt.md §2).
static func zona_en(_p: Vector2) -> StringName:
	return &""


## ¿Puede haber un árbol aquí? Ni sobre lo pisable ni pegado a los muros.
static func admite_arbol(p: Vector2) -> bool:
	return transitable(p) < -2.5
