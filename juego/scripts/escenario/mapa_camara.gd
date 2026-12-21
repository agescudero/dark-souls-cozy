class_name MapaCamara
extends RefCounted
## Datos puros del tramo 3 del tutorial, «La cámara de la llama» (docs/niveles/tutorial_03_prompt.md §2–§4 y su JSON), en
## sus coordenadas LOCALES: metros, X = este, Z = sur (en los Vector2, y = Z). Mundo = local + DESPLAZAMIENTO.
##
## Lo pisable son «formas» (como en MapaRuinas): el pasillo desde la puerta drazga del foso, la escalinata, el octógono
## de la cámara y la salida. La ladera de alrededor la calcula CampoCamara.

const DESPLAZAMIENTO := Vector3(188.0, 0.0, -71.0)
## Empieza donde acaba el dibujo del tramo 2 (MapaRuinas.MAPA llega a x = 11 de aquí) y deja sitio al sur y al este para
## el bosque que podría tapar el pasillo.
const MAPA := Rect2(11, 0, 40, 58)
const MARGEN := 15.0

# --- Lo pisable -------------------------------------------------------------------------------------

const ALTURA_PASILLO := 8.5
const ALTURA_CAMARA := 10.0
const ANCHO_CAMINO := 4.0
const PASILLO: PackedVector2Array = [Vector2(11, 43), Vector2(20, 43)]
## La escalinata sube del pasillo a la cámara: llana hasta z = 35, rampa de 14° hasta z = 29 y llana otra vez.
const ESCALINATA: PackedVector2Array = [Vector2(20, 43), Vector2(20, 25.5)]
const ESCALINATA_ABAJO := 35.0
const ESCALINATA_ARRIBA := 29.0
const CAMARA: PackedVector2Array = [Vector2(15, 10), Vector2(25, 10), Vector2(28, 13), Vector2(28, 23), Vector2(25, 26),
		Vector2(15, 26), Vector2(12, 23), Vector2(12, 13)]
const SALIDA: PackedVector2Array = [Vector2(20, 10.5), Vector2(20, 2)]

## [id, forma, datos, ancho o radio, suelo]
const FORMAS := [
	[&"pasillo", &"camino", PASILLO, ANCHO_CAMINO, &"losas"],
	[&"escalinata", &"camino", ESCALINATA, ANCHO_CAMINO, &"piedra"],
	[&"camara", &"poligono", CAMARA, 0.0, &"losas"],
	[&"salida", &"camino", SALIDA, ANCHO_CAMINO, &"piedra"],
]
## Las que tienen pendiente: donde se solapan con una llana, manda ella.
const PENDIENTES: Array[StringName] = [&"escalinata"]

# --- Muros (cajas) ---------------------------------------------------------------------------------

const ALTO_MURO := 5.0  ## al norte y al oeste de la cámara
const ALTO_PRETIL := 1.0  ## al sur y al este: nunca tapan al caballero
const ALTO_MURO_PASILLO := 2.5
## [puntos de la línea, grosor, alto]: JSON «muros».
const MUROS := [
	[[Vector2(11.5, 23), Vector2(11.5, 12.85), Vector2(14.85, 9.5), Vector2(17, 9.5)], 1.0, ALTO_MURO],
	[[Vector2(23, 9.5), Vector2(25.2, 9.5), Vector2(28.5, 12.85)], 1.0, ALTO_MURO],
	[[Vector2(28.5, 12.85), Vector2(28.5, 16.35)], 0.8, ALTO_PRETIL],  # (las piezas de los extremos se alargan medio grosor: acaba en 16,75) el tramo de 16,75 a 19,25 es arcano: lo pone ConjuntoArcano (ARCANO_PRETIL)
	[[Vector2(28.5, 19.65), Vector2(28.5, 23.2), Vector2(25.2, 26.5), Vector2(22, 26.5)], 0.8, ALTO_PRETIL],
	[[Vector2(18, 26.5), Vector2(14.85, 26.5), Vector2(11.5, 23)], 0.8, ALTO_PRETIL],
	[[Vector2(6.4, 40.5), Vector2(17.5, 40.5), Vector2(17.5, 27)], 1.0, ALTO_MURO_PASILLO],
	[[Vector2(22.5, 27), Vector2(22.5, 45.5)], 0.8, ALTO_PRETIL],
	[[Vector2(6.4, 45.5), Vector2(22.5, 45.5)], 0.8, ALTO_PRETIL],
]
const LARGO_PIEZA := 2.0  ## m: los muros se parten en piezas de este largo para seguir la escalinata

# --- Objetos ----------------------------------------------------------------------------------------

const PILA := Vector2(20, 16.5)
const RADIO_PILA := 0.8
const ALTO_PILA := 0.8
const COLUMNAS: PackedVector2Array = [Vector2(15.5, 20.5), Vector2(24.5, 20.5)]  ## rotas, 1,7 m
const MEDIA_COLUMNA := Vector2(12.3, 18)
const RADIO_MEDIA_COLUMNA := 0.45
const ALTO_MEDIA_COLUMNA := 3.6
## Braseros-percha P1–P4 (el jefe vuela de uno a otro).
const BRASEROS: PackedVector2Array = [Vector2(14, 12), Vector2(26, 12), Vector2(26, 24), Vector2(14, 24)]
const ARCO := Vector2(20, 9.5)
const ANTORCHA := Vector2(18.3, 40.9)
const VASIJA := Vector2(18.6, 41.6)
const RELIEVE: Array[Vector2] = [Vector2(8.5, 40.9), Vector2(14.5, 40.9)]

# --- Beats y «Continuará…» ---------------------------------------------------------------------------

const BEATS := {
	&"T3_B01": Vector2(8, 43), &"T3_B02": Vector2(20, 36.6), &"T3_B03": Vector2(21.4, 25), &"T3_B04": Vector2(20, 16.5),
	&"T3_B05": Vector2(20, 12.3), &"T3_B06": Vector2(26, 12), &"T3_B07": Vector2(26, 24), &"T3_B08": Vector2(14, 24),
	&"T3_B09": Vector2(15.4, 22.6), &"T3_B10": Vector2(20, 7.6),
}
## Dónde sale el caballero al pasar de la sala del foso (para los guiones).
const ENTRADA := Vector2(8, 43)



# --- El ritual y la fase 1 (④, ⑤; tarea t3-ritual-fase1) ----------------------------------------------

const MAGO_CORRO := Vector2(20, 19.7)  ## el mago de espaldas al caballero, antes de la cinemática
const UMBRAL_A := Vector2(18, 25)  ## trigger de ③
const UMBRAL_B := Vector2(22, 25)
const PARADA_CINEMATICA := Vector2(20, 24)  ## hasta aquí anda el caballero en la cinemática
const ENCUADRE_CINEMATICA := Vector2(19.5, 16.5)
const CENTRO_SALA := Vector2(20, 18)
const SOMBRERO_RECARGA := Vector2(20, 19.7)  ## dónde está el sombrero si se recarga con el jefe vencido y sin inspeccionar (§5.9)
const BLOQUEO_SALIDA_A := Vector2(18, 10.9)  ## línea del bloqueo suave ante la salida (⑨), 1 m antes del sello de salida
const BLOQUEO_SALIDA_B := Vector2(22, 10.9)
const BLOQUEO_ENTRADA_A := Vector2(18, 25.7)  ## línea del bloqueo suave ante la entrada (③, t3-cristal-pila), 0,6 m antes del sello de entrada
const BLOQUEO_ENTRADA_B := Vector2(22, 25.7)
## Sellos de brasas: extremos, alto a la vista.
const SELLO_ENTRADA: Array[Vector2] = [Vector2(18, 26.3), Vector2(22, 26.3)]
const SELLO_SALIDA: Array[Vector2] = [Vector2(18, 9.9), Vector2(22, 9.9)]
const ALTO_SELLO_ENTRADA := 1.0
const ALTO_SELLO_SALIDA := 2.4
## Puestos del mago en la fase 1 (B1, B2, B3).
const PUESTOS_MAGO: PackedVector2Array = [Vector2(20, 12.3), Vector2(15, 14.4), Vector2(25, 14.4)]
## Los nueve esqueletos: id, escena, sitio en el corro, puesto de combate (Vector2.ZERO = libre o escolta, no tiene fijo).
const LACAYOS := [
	[&"L1", &"espada", Vector2(17, 17.5), Vector2.ZERO],
	[&"L2", &"espada", Vector2(23, 17.5), Vector2.ZERO],
	[&"L3", &"espada", Vector2(20, 13.3), Vector2.ZERO],
	[&"L4", &"escudo", Vector2(18.1, 19.1), Vector2.ZERO],
	[&"L5", &"escudo", Vector2(21.9, 19.1), Vector2.ZERO],
	[&"L6", &"mago", Vector2(17, 15.5), Vector2(16.2, 11.6)],
	[&"L7", &"mago", Vector2(23, 15.5), Vector2(23.8, 11.6)],
	[&"L8", &"mago", Vector2(18.1, 13.9), Vector2(13.2, 16.6)],
	[&"L9", &"mago", Vector2(21.9, 13.9), Vector2(26.8, 16.6)],
]
## Escoltas L4 y L5: lateral (− izquierda, + derecha, mirando al caballero que está al sur) y adelante respecto al mago.
const ESCOLTA_LATERAL := 1.4
const ESCOLTA_ADELANTE := 1.7


# --- La vista arcana (tarea vista-arcana, tutorial 04 ④ y ⑤): lo que solo existe con la túnica -----------------------------

const ARCANO_PRETIL: Array[Vector2] = [Vector2(28.5, 16.75), Vector2(28.5, 19.25)]  ## el tramo del pretil este que se esfuma con la túnica
const ARCANO_PRETIL_GROSOR := 0.8
## El puente nace en el borde de la cámara (x = 28, no 28,5 como el pretil): así el suelo es continuo, sin escalón ni hueco.
const ARCANO_PUENTE: Array[Vector2] = [Vector2(28.0, 18), Vector2(33.5, 18)]
const ARCANO_ANCHO_PUENTE := 2.5
const ARCANO_ORATORIO: PackedVector2Array = [Vector2(35, 14.5), Vector2(39, 14.5), Vector2(40.5, 16), Vector2(40.5, 20),
		Vector2(39, 21.5), Vector2(35, 21.5), Vector2(33.5, 20), Vector2(33.5, 16)]
const ARCANO_ALTURA := ALTURA_CAMARA  ## el puente y el oratorio flotan a la altura de la cámara
const ARCANO_GRUESO := 0.3  ## m de losa
const ARCANO_PRETIL_ORATORIO := 0.6  ## m
const ARCANO_ALTO_ARCO := 2.5  ## m, arcos rotos al norte y al oeste
const ARCANO_ALTO_LIMITE := 3.0  ## m, pared invisible del borde (capa LIMITES)
const ARCANO_ALTAR := Vector2(37, 18)
const ARCANO_ALTO_ALTAR := 0.7
const ARCANO_LLAMITA := Vector2(37, 18)  ## sobre el altar, fija, valor 1
const ARCANO_VASIJAS: Array[Vector2] = [Vector2(35.2, 15.3), Vector2(36.6, 15.2), Vector2(38.9, 15.4), Vector2(39.8, 16.9),
		Vector2(39.8, 19.1), Vector2(38.8, 20.7), Vector2(37.2, 20.8), Vector2(35.3, 20.7), Vector2(34.4, 20.3)]
const ARCANO_ORO: Array[int] = [3, 2, 4, 2, 3, 4, 2, 3, 2]  ## monedas por vasija (2–4)
const ARCANO_ZUMBIDO := Vector2(28.5, 18)  ## de dónde suena
const ARCANO_DERIVA := Vector2(31, 18)  ## adonde se va la cámara la primera vez
const ARCANO_MARGEN_ARBOL := 2.0  ## m alrededor de la huella arcana donde no se planta ningún árbol
## Pilares de los arcos rotos del norte y del oeste: [posición, alto]
const ARCANO_PILARES := [
	[Vector2(35.4, 14.85), 2.5], [Vector2(36.5, 14.85), 1.7], [Vector2(38.6, 14.85), 2.5],
	[Vector2(33.85, 16.3), 2.5], [Vector2(33.85, 19.7), 1.9],
]


## Las huellas en planta de lo arcano (puente y oratorio), en coordenadas del tramo.
static func huellas_arcanas() -> Array[PackedVector2Array]:
	var m := ARCANO_ANCHO_PUENTE * 0.5
	var a := ARCANO_PUENTE[0]
	var b := ARCANO_PUENTE[1]
	return [PackedVector2Array([Vector2(a.x, a.y - m), Vector2(b.x, b.y - m), Vector2(b.x, b.y + m), Vector2(a.x, a.y + m)]),
			ARCANO_ORATORIO]


## ¿Cae `p` en la huella arcana, ensanchada `margen` m? (Para los árboles y el esparcido: nada bajo el oratorio.)
static func en_huella_arcana(p: Vector2, margen: float) -> bool:
	for h in huellas_arcanas():
		if ReglasArcano.en_huella(p, h, margen):
			return true
	return false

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
		&"pasillo":
			return ALTURA_PASILLO
		&"escalinata":
			return altura_escalinata(p.y)
	return ALTURA_CAMARA


static func altura_escalinata(z: float) -> float:
	return lerpf(ALTURA_CAMARA, ALTURA_PASILLO, clampf((z - ESCALINATA_ARRIBA) / (ESCALINATA_ABAJO - ESCALINATA_ARRIBA), 0.0, 1.0))


## Lo más alto que llega una forma (hasta dónde puede levantar ladera).
static func techo(id: StringName) -> float:
	return ALTURA_PASILLO if id == &"pasillo" else ALTURA_CAMARA


static func losas(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		if f[4] == &"losas":
			s = maxf(s, distancia_forma(f, p))
	return s


static func suelo_en(_p: Vector2) -> StringName:
	return &"piedra"


## Zona de enemigos (tutorial_03_prompt.md §3): solo la cámara.
static func zona_en(p: Vector2) -> StringName:
	return &"t3_camara" if Geometria.distancia_poligono(p, CAMARA) > 0.0 else &""


## ¿Puede haber un árbol aquí? Ni sobre lo pisable ni pegado a los muros.
static func admite_arbol(p: Vector2) -> bool:
	return transitable(p) < -2.5
