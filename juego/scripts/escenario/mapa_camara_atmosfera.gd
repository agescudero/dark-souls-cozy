class_name MapaCamaraAtmosfera
extends RefCounted
## Datos puros de la atmósfera de la cámara de la llama (tarea t3-atmosfera; docs/niveles/tutorial_03_prompt.md §6), en
## coordenadas LOCALES del tramo 3 (x, z) y con alturas absolutas del tramo (el suelo de la cámara está a 10 m).
## Los muros norte y oeste miden 5 m (cara interior en x = 12 y z = 10; coronación a 15 m); los grabados ocupan de 12,95 m
## hacia abajo en G1–G3 y hasta 13,35 m en G4 y G5: todo lo que cuelga de un muro se queda por encima o en los huecos.

# --- Luz ----------------------------------------------------------------------------------------------

## Haz de la luna sobre la pila: [centro, radio]. El techo se hundió: entra la luna entera. Con sombra.
const HAZ_PILA := [MapaCamara.PILA, 3.4]
## Haz de la salida: apagado hasta que cae el sello de salida (⑩).
const HAZ_SALIDA := [Vector2(20, 5), 2.2]
## Lunas del pasillo (sin sombra: la sombra es solo de la pila): en el tramo recto y a medio camino de la escalinata.
const HACES_PASILLO := [[Vector2(13.0, 43.0), 2.4], [Vector2(20.0, 37.0), 2.0]]
## [nombre, sitio, alto sobre el suelo, energía, alcance, sombras]. Los nombres de los braseros los busca BraserosCamara.
const FUEGOS := [
	["LuzBrasero1", MapaCamara.BRASEROS[0], 1.3, 1.8, 7.0, false],
	["LuzBrasero2", MapaCamara.BRASEROS[1], 1.3, 1.8, 7.0, false],
	["LuzBrasero3", MapaCamara.BRASEROS[2], 1.3, 1.8, 7.0, false],  # sin sombra: se recortó para llegar a 60 fps (el SPEC admitía uno)
	["LuzBrasero4", MapaCamara.BRASEROS[3], 1.3, 1.8, 7.0, false],
	["LuzAntorcha", MapaCamara.ANTORCHA, 1.45, 1.2, 5.0, false],
]
const COLOR_PILA := Color(0.74, 0.84, 1.0)  ## blanco azulado: el blanco puro es solo de las llamitas
const COLOR_PILA_COBALTO := Color(0.25, 0.45, 1.0)  ## la pila con el cristal drazgo (t3-cristal-pila): cobalto, nada blanco
const LATIDO_CRISTAL := 2.0  ## s por latido de la pila con el cristal (el pulso del cristal)
const ENERGIA_PILA := 1.2
const ALCANCE_PILA := 9.0  ## m
const LATIDO_PILA := 4.0  ## s por latido: lento, como respirando
const ALTO_LLAMA_PILA := 0.3  ## m sobre el borde de la pila
## El resplandor que se ve desde el pie de la escalinata: [sitio, alto, energía, alcance]. Late con la pila y se apaga con ella.
const RESPLANDOR_ESCALINATA := [Vector2(20, 28.0), 1.6, 0.9, 7.5]
const ENERGIA_BAJA := 0.35  ## fracción de la energía de los braseros que queda al final
const T_BAJAR := 2.5  ## s que tardan en bajar
const ENERGIA_VOLUMETRICA := 4.0

# --- Partículas ----------------------------------------------------------------------------------------

const MOTAS_PILA := 20
const LUCIERNAGAS := [[Vector2(20, 4), 12], [Vector2(13, 47.5), 6]]  ## tras el arco y fuera del pasillo: [sitio, cuántas]
## Polvo flotando en la luna del pasillo: [sitio, cuántas, mitad del lado de la caja que ocupa].
const POLVO_PASILLO := [Vector2(13.0, 43.0), 14, 2.4]
## Las chispas de la antorcha del recodo: cuántas.
const BRASAS_ANTORCHA := 8

# --- Sonido --------------------------------------------------------------------------------------------

## Los que ya suenan: [nombre, sitio, alto, evento, dB sobre el evento, distancia máxima en m].
const EMISORES := [
	["BrasasBrasero1", MapaCamara.BRASEROS[0], 1.3, &"brasas", 2.0, 16.0],
	["BrasasBrasero2", MapaCamara.BRASEROS[1], 1.3, &"brasas", 2.0, 16.0],
	["BrasasBrasero3", MapaCamara.BRASEROS[2], 1.3, &"brasas", 2.0, 16.0],
	["BrasasBrasero4", MapaCamara.BRASEROS[3], 1.3, &"brasas", 2.0, 16.0],
	["BrasasAntorcha", MapaCamara.ANTORCHA, 1.45, &"brasas", -4.0, 10.0],
	["VientoArco", Vector2(20, 4), 3.0, &"viento", 0.0, 30.0],
]
## Sin grabación todavía: [nombre, sitio, alto]. Los de los actores los pone cada tarea cuando haya sonido.
const EMISORES_MUDOS := [["CantoRitual", MapaCamara.PILA, 1.5], ["GoteoPasillo", Vector2(11.0, 43.0), 1.0]]

# --- El paso del tiempo --------------------------------------------------------------------------------

## Raíces: [radio al nacer, línea quebrada de puntos (x, altura, z)]. Pasan por encima de los muros y cuelgan de su cara
## interior sin tapar los grabados; solo una llega al suelo, pegada al muro.
const RAICES := [
	# Muro oeste.
	[0.22, [Vector3(10.9, 15.0, 21.0), Vector3(11.7, 15.2, 20.9), Vector3(12.1, 14.9, 20.8), Vector3(12.2, 14.2, 20.6),
			Vector3(12.15, 13.5, 20.9), Vector3(12.2, 13.25, 21.2)]],
	[0.16, [Vector3(11.2, 15.1, 17.1), Vector3(11.9, 15.1, 17.0), Vector3(12.15, 14.2, 17.1), Vector3(12.15, 12.8, 17.2),
			Vector3(12.2, 11.6, 17.0), Vector3(12.4, 10.4, 17.3)]],
	[0.18, [Vector3(10.8, 15.0, 15.2), Vector3(11.8, 15.2, 15.0), Vector3(12.15, 14.6, 14.9), Vector3(12.2, 13.9, 15.2),
			Vector3(12.25, 13.4, 15.0)]],
	# Muro norte, a los lados de la salida.
	[0.2, [Vector3(16.0, 15.0, 8.9), Vector3(16.1, 15.2, 9.7), Vector3(16.0, 14.9, 10.05), Vector3(15.7, 14.3, 10.1),
			Vector3(15.8, 13.8, 10.05)]],
	[0.2, [Vector3(24.0, 15.0, 8.9), Vector3(23.9, 15.2, 9.7), Vector3(24.0, 14.9, 10.05), Vector3(24.3, 14.3, 10.1),
			Vector3(24.2, 13.8, 10.05)]],
	# Las dos diagonales del norte.
	[0.2, [Vector3(13.15, 15.05, 11.15), Vector3(13.5, 14.4, 11.5), Vector3(13.55, 13.7, 11.55)]],
	[0.2, [Vector3(26.85, 15.05, 11.18), Vector3(26.5, 14.4, 11.5), Vector3(26.45, 13.5, 11.55)]],
	# Muros del pasillo (2,5 m): se ve que la ruina viene de lejos.
	[0.2, [Vector3(14.0, 11.1, 40.2), Vector3(14.0, 10.9, 41.05), Vector3(14.1, 10.0, 41.1), Vector3(14.2, 9.3, 41.05)]],
	[0.2, [Vector3(17.2, 12.2, 31.0), Vector3(17.95, 12.0, 31.0), Vector3(18.05, 11.0, 31.1), Vector3(18.1, 10.35, 31.0)]],
]

## Hiedra pegada a una cara: [centro (x, altura, z), ancho X, alto, fondo Z, hojas]. En los bordes y por encima de G1 y G4,
## nunca sobre el campo grabado.
const HIEDRA := [
	# G1 (muro oeste, z de 19,2 a 22,4): el borde sur y la coronación.
	[Vector3(12.1, 11.6, 22.85), 0.2, 2.2, 0.55, 50], [Vector3(12.1, 13.65, 20.8), 0.2, 0.7, 3.0, 40],
	# G4 (muro norte, x de 15,3 a 16,7): los dos lados y la coronación.
	[Vector3(15.0, 11.8, 10.07), 0.4, 2.4, 0.2, 40], [Vector3(17.05, 11.7, 10.07), 0.3, 2.2, 0.2, 34],
	[Vector3(16.0, 13.8, 10.07), 1.8, 0.5, 0.2, 26],
]

## Losas levantadas junto a los muros (a menos de 1 m): [sitio, hacia dónde se apoya, en grados].
const LOSAS := [
	[Vector2(12.7, 14.6), 180.0], [Vector2(12.8, 20.0), 180.0], [Vector2(12.7, 21.9), 180.0],
	[Vector2(16.4, 10.7), 270.0], [Vector2(23.2, 10.8), 270.0],
	[Vector2(27.6, 16.2), 0.0], [Vector2(27.7, 20.5), 0.0], [Vector2(15.6, 25.7), 90.0],
	[Vector2(18.5, 33.0), 180.0], [Vector2(21.5, 37.5), 0.0],
]
const GROSOR_SUELO_LIMPIO := 1.0  ## m desde el borde de la sala: más adentro, nada que sobresalga del suelo

## El derrumbe pequeño junto al arco, por fuera de los muros: [sitio, giro, tamaño, inclinación en grados].
## A los lados de la salida (de x = 18 a 22): nunca encima del camino.
const DERRUMBE := [
	[Vector2(17.0, 8.3), 20.0, Vector3(1.1, 0.55, 0.7), 0.0], [Vector2(16.2, 7.4), -35.0, Vector3(0.8, 0.4, 0.6), 0.0],
	[Vector2(17.3, 7.1), 50.0, Vector3(0.6, 0.35, 0.5), 8.0], [Vector2(22.9, 8.4), -25.0, Vector3(1.0, 0.5, 0.7), 0.0],
	[Vector2(23.6, 7.3), 40.0, Vector3(0.7, 0.4, 0.6), 6.0], [Vector2(22.5, 6.8), 10.0, Vector3(0.5, 0.3, 0.45), 0.0],
]

# --- El pasillo y la escalinata -------------------------------------------------------------------------

## Raíces de los muros del pasillo, además de las dos de RAICES: dejan libre el panel de relieve (x de 8,5 a 14,5).
const RAICES_PASILLO := [
	[0.2, [Vector3(7.4, 11.1, 40.2), Vector3(7.5, 10.95, 41.05), Vector3(7.45, 10.0, 41.1), Vector3(7.6, 9.0, 41.05),
			Vector3(7.55, 8.7, 41.2)]],
	[0.18, [Vector3(15.3, 11.1, 40.2), Vector3(15.4, 10.95, 41.05), Vector3(15.3, 10.1, 41.1), Vector3(15.5, 9.2, 41.05)]],
	[0.2, [Vector3(17.2, 11.1, 38.9), Vector3(17.95, 10.95, 38.9), Vector3(18.05, 10.0, 39.0), Vector3(18.1, 9.2, 38.9)]],
	[0.16, [Vector3(17.2, 11.1, 36.1), Vector3(17.95, 10.95, 36.1), Vector3(18.05, 10.2, 36.0), Vector3(18.1, 9.6, 36.2)]],
]
## Hiedra del pasillo: [centro, ancho X, alto, fondo Z, hojas]. Por encima del panel y en los bordes de las dos caras.
const HIEDRA_PASILLO := [
	[Vector3(11.5, 10.6, 41.07), 3.0, 0.7, 0.2, 30], [Vector3(16.4, 9.6, 41.07), 0.8, 2.2, 0.2, 30],
	[Vector3(18.07, 9.8, 39.7), 0.2, 2.0, 0.8, 30],
	[Vector3(9.0, 9.4, 45.5), 2.4, 0.35, 0.8, 24], [Vector3(15.6, 9.4, 45.5), 2.0, 0.35, 0.8, 22],
	[Vector3(22.5, 9.2, 40.0), 0.8, 0.35, 2.4, 20],
]
## Losas levantadas contra los muros del pasillo (se suman a LOSAS): [sitio, hacia dónde se apoya, en grados].
const LOSAS_PASILLO := [
	[Vector2(9.0, 41.45), 270.0], [Vector2(13.8, 41.5), 270.0], [Vector2(10.4, 44.95), 90.0], [Vector2(12.3, 44.95), 90.0],
	[Vector2(15.8, 44.95), 90.0], [Vector2(18.4, 36.0), 180.0], [Vector2(21.6, 42.5), 0.0],
]
## Sillares caídos, con el mismo formato que DERRUMBE. Los de dentro del camino son bajos y se quedan en su borde: se pasa por
## encima; los de fuera (más allá del pretil) son los que se cayeron de verdad.
const SILLARES_PASILLO := [
	[Vector2(8.3, 41.5), 15.0, Vector3(0.9, 0.22, 0.6), 0.0], [Vector2(16.4, 44.85), -20.0, Vector3(0.8, 0.2, 0.55), 4.0],
	[Vector2(11.6, 44.9), 30.0, Vector3(0.6, 0.18, 0.5), 0.0],
	[Vector2(7.5, 46.7), 25.0, Vector3(1.2, 0.5, 0.8), 0.0], [Vector2(14.4, 47.0), -15.0, Vector3(1.0, 0.45, 0.7), 0.0],
	[Vector2(21.0, 46.4), 40.0, Vector3(0.9, 0.4, 0.7), 6.0], [Vector2(24.0, 40.5), 10.0, Vector3(1.0, 0.5, 0.8), 0.0],
	[Vector2(24.2, 33.0), -30.0, Vector3(0.9, 0.45, 0.7), 0.0],
]
## Musgo en el suelo, por los bordes: [sitio, ancho X, fondo Z]. Parches planos, sin relieve.
const MUSGO_PASILLO := [
	[Vector2(9.5, 41.5), 1.6, 0.7], [Vector2(12.6, 41.4), 1.2, 0.6], [Vector2(15.0, 41.5), 1.4, 0.6],
	[Vector2(10.0, 44.9), 1.8, 0.6], [Vector2(14.2, 44.85), 1.5, 0.7], [Vector2(18.3, 42.1), 0.8, 1.4],
	[Vector2(21.6, 38.0), 0.7, 1.6], [Vector2(18.3, 31.5), 0.6, 1.4], [Vector2(21.7, 30.0), 0.6, 1.2],
]
const SEMILLA := 33


## ¿Está «p» donde se puede poner algo que sobresalga del suelo? Dentro de la sala, solo a menos de GROSOR_SUELO_LIMPIO del
## borde (junto a los muros); fuera de ella, siempre.
static func admite_estorbo(p: Vector2) -> bool:
	return Geometria.distancia_poligono(p, MapaCamara.CAMARA) < GROSOR_SUELO_LIMPIO
