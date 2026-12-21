class_name MapaSelloAtmosfera
extends RefCounted
## Datos puros de la atmósfera del tramo 4, «El sello drazgo» (tarea t4-atmosfera; docs/niveles/tutorial_04_prompt.md §6), en
## coordenadas LOCALES del tramo (x, z). Las alturas de lo que cuelga o brota (raíces, hiedra) son RELATIVAS al suelo de ese
## punto (`MapaSello.altura`): el pasillo está a +10, la sala y el mirador a +11,5 y la escalinata sube entre los dos.
## Los muros del pasillo miden 2,56 m (pieza `muro_alto` del kit), los de la sala 5 m y los pretiles 1 m.

# --- Luz ----------------------------------------------------------------------------------------------

## Haces de luna: [centro, radio]. El de la sala (índice HAZ_SOMBRA) es la ÚNICA luz con sombra del tramo.
const HACES := [[Vector2(20.0, 41.0), 2.4], [Vector2(32.0, 19.5), 3.2]]
const HAZ_SOMBRA := 1
## [nombre, sitio, alto sobre el suelo, energía, alcance, sombras]. La antorcha es un mástil exento delante del muro norte del
## pasillo (la cara del muro está en z = 33): a más de ALCANCE + 1 m del relieve, que no debe alumbrar.
const ANTORCHA := Vector2(27.6, 33.4)
const FUEGOS := [["LuzAntorcha", ANTORCHA, 1.45, 1.2, 5.0, false]]
const COLOR_COBALTO := Color("2A55FF")
## Luz de cada cristal alto de la sala (la pone el propio cristal) y del sello de la puerta.
const ALCANCE_LUZ_CRISTAL := 4.0  ## m
const SELLO_ALTO := 3.0  ## m sobre el suelo de la sala: el centro del sello
const SELLO_ENERGIA := 1.0
const SELLO_ALCANCE := 5.0  ## m
## El resplandor cálido del valle (el pueblo, muy abajo): [sitio, alto sobre el suelo del mirador, energía, alcance, color].
const VALLE := [Vector2(32.0, 0.5), -1.0, 0.5, 12.0, Color("D9A066")]

# --- Partículas ----------------------------------------------------------------------------------------

## Polvo en los haces: [sitio, cuántas, mitad del lado de la caja que ocupa].
const POLVO := [[Vector2(20.0, 41.0), 14, 2.4], [Vector2(32.0, 19.5), 14, 3.2]]
const BRASAS_ANTORCHA := 8
## El polvo que cae de la puerta: [sitio, cuántas, mitad del ancho].
const POLVO_PUERTA := [Vector2(32.0, 12.4), 12, 2.6]
const MOTAS_HILO := 10  ## por hilo de luz
## Luciérnagas del mirador, hacia la bajada: [sitio, cuántas].
const LUCIERNAGAS := [[Vector2(25.0, 6.5), 10]]

# --- Sonido --------------------------------------------------------------------------------------------

## Los que ya suenan: [nombre, sitio, alto, evento, dB sobre el evento, distancia máxima en m].
const EMISORES := [
	["BrasasAntorcha", ANTORCHA, 1.45, &"brasas", -4.0, 10.0],
	["VientoPasillo", Vector2(20.0, 40.0), 3.0, &"viento", 0.0, 20.0],
	["VientoMirador", Vector2(32.0, 4.5), 3.0, &"viento", 2.0, 30.0],
]
## Sin grabación todavía (mudos): [nombre, sitio, alto]. Eventos del documento tutorial_04_audio.md.
const EMISORES_MUDOS := [
	["VientoAcantilado", Vector2(36.4, 4.4), 1.5], ["ValleLejano", Vector2(32.0, 2.0), 1.5], ["GoteoPasillo", Vector2(24.0, 40.0), 1.0],
]

# --- El paso del tiempo --------------------------------------------------------------------------------

## Raíces: [radio al nacer, línea quebrada de puntos (x, altura sobre el suelo, z)]. Pasan por encima de los muros y cuelgan de su
## cara interior. Ninguna a menos de DISTANCIA_RELIEVE del relieve.
const RAICES := [
	# Muro oeste del pasillo (cara en x = 18).
	[0.2, [Vector3(17.2, 2.7, 45.0), Vector3(17.8, 2.8, 45.0), Vector3(18.05, 2.4, 45.1), Vector3(18.1, 1.6, 44.9),
			Vector3(18.05, 0.9, 45.1), Vector3(18.1, 0.5, 45.0)]],
	[0.16, [Vector3(17.2, 3.1, 41.0), Vector3(17.8, 3.1, 41.0), Vector3(18.05, 2.5, 41.1), Vector3(18.05, 1.5, 40.9),
			Vector3(18.1, 0.7, 41.0)]],
	# Muro norte del pasillo (cara en z = 33), lejos de la antorcha.
	[0.2, [Vector3(23.6, 2.7, 32.2), Vector3(23.6, 2.8, 32.8), Vector3(23.7, 2.4, 33.05), Vector3(23.5, 1.6, 33.1),
			Vector3(23.6, 0.9, 33.05)]],
	[0.18, [Vector3(25.4, 2.7, 32.2), Vector3(25.4, 2.8, 32.8), Vector3(25.3, 2.3, 33.05), Vector3(25.4, 1.4, 33.1)]],
	# Muros de 5 m de la sala: por la coronación y por la cara.
	[0.22, [Vector3(22.2, 5.1, 20.5), Vector3(22.8, 5.2, 20.4), Vector3(23.05, 4.8, 20.4), Vector3(23.1, 4.0, 20.3),
			Vector3(23.05, 3.3, 20.5)]],
	[0.18, [Vector3(22.2, 5.1, 16.4), Vector3(22.8, 5.2, 16.5), Vector3(23.05, 4.6, 16.4), Vector3(23.1, 3.6, 16.6)]],
	[0.2, [Vector3(26.4, 5.1, 11.2), Vector3(26.4, 5.2, 11.8), Vector3(26.3, 4.7, 12.05), Vector3(26.4, 3.8, 12.1)]],
	[0.2, [Vector3(38.0, 5.1, 11.2), Vector3(38.0, 5.2, 11.8), Vector3(38.1, 4.7, 12.05), Vector3(38.0, 3.8, 12.1)]],
	# La balaustrada del mirador: asoman por la coronación y cuelgan por el lado del acantilado.
	[0.14, [Vector3(26.5, 1.05, 2.9), Vector3(26.5, 1.1, 2.5), Vector3(26.6, 0.9, 2.2), Vector3(26.5, 0.4, 2.15)]],
	[0.14, [Vector3(36.0, 1.05, 2.9), Vector3(36.0, 1.1, 2.5), Vector3(36.1, 0.9, 2.2), Vector3(36.0, 0.4, 2.15)]],
]

## Hiedra pegada a una cara: [centro (x, altura, z), ancho X, alto, fondo Z, hojas]. Nunca cerca del relieve.
const HIEDRA := [
	[Vector3(18.07, 2.3, 46.0), 0.2, 0.7, 1.2, 24], [Vector3(18.07, 1.2, 39.0), 0.2, 1.4, 0.8, 24],
	[Vector3(23.0, 2.3, 32.93), 1.2, 0.6, 0.2, 20], [Vector3(29.1, 1.8, 32.93), 0.4, 1.6, 0.2, 18],
	[Vector3(23.07, 4.4, 18.0), 0.2, 0.7, 3.0, 36], [Vector3(23.07, 2.5, 14.9), 0.2, 2.0, 0.5, 28],
	[Vector3(25.2, 4.3, 12.07), 1.6, 0.7, 0.2, 24], [Vector3(38.8, 4.3, 12.07), 1.6, 0.7, 0.2, 24],
]

## Losas levantadas junto a los muros (a menos de 1 m): [sitio, hacia dónde se apoya, en grados].
const LOSAS := [
	[Vector2(18.45, 44.5), 180.0], [Vector2(18.45, 40.4), 180.0],
	[Vector2(24.5, 33.4), 270.0], [Vector2(29.0, 33.4), 270.0],
	[Vector2(23.45, 19.5), 180.0], [Vector2(23.45, 14.8), 180.0], [Vector2(25.3, 12.45), 270.0], [Vector2(38.6, 12.45), 270.0],
]

## Sillares caídos, sin colisión y bajos: [sitio, giro, tamaño, inclinación en grados]. Los de dentro del camino no pasan de
## 0,35 m y se quedan en su borde; los de fuera son los que se cayeron de verdad. Los de la sala, junto al muro oeste.
const SILLARES := [
	[Vector2(18.5, 43.2), 15.0, Vector3(0.9, 0.22, 0.6), 0.0], [Vector2(21.6, 45.6), -20.0, Vector3(0.8, 0.2, 0.55), 4.0],
	[Vector2(16.2, 41.8), 25.0, Vector3(1.2, 0.5, 0.8), 0.0], [Vector2(24.0, 44.4), -15.0, Vector3(1.0, 0.45, 0.7), 0.0],
	[Vector2(24.2, 38.5), 10.0, Vector3(0.9, 0.4, 0.7), 0.0], [Vector2(21.0, 31.4), 40.0, Vector3(0.9, 0.4, 0.7), 6.0],
	[Vector2(27.0, 31.3), -30.0, Vector3(1.0, 0.45, 0.8), 0.0],
	[Vector2(23.5, 22.0), 20.0, Vector3(0.9, 0.3, 0.6), 0.0], [Vector2(23.6, 17.8), -10.0, Vector3(1.0, 0.35, 0.7), 0.0],
	[Vector2(23.9, 23.4), 35.0, Vector3(0.7, 0.25, 0.5), 0.0],
]

## Musgo en el suelo, por los bordes: [sitio, ancho X, fondo Z]. Parches planos, sin relieve.
const MUSGO := [
	[Vector2(18.4, 42.0), 0.6, 1.4], [Vector2(18.4, 38.5), 0.6, 1.2], [Vector2(21.7, 45.0), 0.7, 1.4],
	[Vector2(22.4, 40.0), 0.6, 1.2], [Vector2(26.0, 33.3), 1.6, 0.6], [Vector2(23.4, 21.0), 0.6, 1.6], [Vector2(23.4, 13.5), 0.7, 1.0],
]

# --- Zonas donde no se pone nada --------------------------------------------------------------------------

const DISTANCIA_RELIEVE := 1.2  ## m: nada vegetal a menos de esto del relieve
const GROSOR_SALA_LIMPIA := 1.0  ## m desde el borde de la sala: más adentro, nada que sobresalga del suelo
const ANILLO_PEDESTAL := 2.5  ## m al centro de cada pedestal: anillo vedado de 0,9 m + el plinto + margen
const SEMIANCHO_LINEA := 0.75  ## m: media anchura de la franja de la línea de tiro
const ENTRADA_SALA := Vector2(32.0, 25.0)  ## de donde se sale hacia los cristales: el pasillo desemboca aquí


## ¿Está «p» a menos de DISTANCIA_RELIEVE del relieve?
static func cerca_del_relieve(p: Vector2) -> bool:
	var q := Geometry2D.get_closest_point_to_segment(p, MapaSello.RELIEVE[0], MapaSello.RELIEVE[1])
	return p.distance_to(q) < DISTANCIA_RELIEVE


## ¿Está «p» en la franja entre la entrada de la sala y alguno de los dos cristales?
static func en_linea_de_tiro(p: Vector2) -> bool:
	for ped: Array in MapaSello.PEDESTALES:
		var c: Vector2 = ped[0]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, ENTRADA_SALA, c)) < SEMIANCHO_LINEA:
			return true
	return false


## ¿Está «p» donde se puede poner algo que sobresalga del suelo? Nunca junto al relieve; dentro de la sala, solo a menos de
## GROSOR_SALA_LIMPIA del borde, fuera de los anillos de los pedestales y de la línea de tiro; en el resto, en el borde de lo pisable
## (a menos de 0,6 m) o fuera.
static func admite_estorbo(p: Vector2) -> bool:
	if cerca_del_relieve(p):
		return false
	var d := Geometria.distancia_poligono(p, MapaSello.SALA)
	if d >= 0.0:
		if d >= GROSOR_SALA_LIMPIA:
			return false
		for ped: Array in MapaSello.PEDESTALES:
			if p.distance_to(ped[0]) < ANILLO_PEDESTAL:
				return false
		return not en_linea_de_tiro(p)
	return MapaSello.transitable(p) < 0.6
