class_name MapaDescenso
extends RefCounted
## Datos puros del tramo 5 del tutorial, «El Descenso de los Caídos» (docs/niveles/tutorial_05_prompt.md §2–§3 y
## tutorial_05_nivel.json), en sus coordenadas LOCALES: metros, X = este, Z = sur (en los Vector2, y = Z). Mundo = local +
## DESPLAZAMIENTO. Desde el tramo 4: x₅ = x₄ + 4 y z₅ = z₄ + 180.
##
## Lo pisable son «formas» (como en MapaSello); las contiguas se solapan 0,5 m o más (el límite invisible sigue la línea
## «distancia = 0» y, con los bordes uno sobre otro, cerraría el paso). Varias formas comparten una misma función de
## altura, así da igual cuál mande donde se solapan.
##
## Los desniveles son «cortes»: el terreno (una rejilla de 0,5 m) cambia de cota por detrás de la línea, en el lado alto, y
## una caja de roca tapa ese trozo con su cara vertical en la línea. Los grandes caen al este, para que la cámara (que mira
## al noroeste) les vea la pared.

const DESPLAZAMIENTO := Vector3(184.0, 0.0, -295.0)
const MAPA := Rect2(0, 0, 84, 190)
const MARGEN := 15.0

# --- Alturas (tutorial_05_prompt.md §2) --------------------------------------------------------------

const ALTURA_ENTRADA := 11.5  ## la de la bajada del tramo 4
const ALTURA_CLARO := 11.0
const ALTURA_BANCAL_A := 10.2
const ALTURA_BANCAL_B := 9.4
const ALTURA_ZANJA := 8.5  ## el diseño decía 8,4: volver a B era un salto de 1 m
const ALTURA_BANCAL_C := 9.0
const ALTURA_CORNISA := 9.0
const ALTURA_CORRILLO := 7.2
const ALTURA_CAMPO_OESTE := 6.0
const ALTURA_CAMPO_ESTE := 5.2
const ALTURA_TERRAPLEN := 9.0  ## también el puente y la isla
const ALTURA_EJERCITO_SUR := 4.6
const ALTURA_EJERCITO_NORTE := 3.6
const ALTURA_VADO := 2.8
const ALTURA_AGUA_VADO := 1.8
const ALTURA_LECHO := 1.0
const ALTURA_ZARZAL := 2.2
const ALTURA_HOYO := 0.8
const ALTURA_RELLANO := 2.0
const ALTURA_SENDA := 4.4
const ALTURA_RETAGUARDIA := 1.4
const ALTURA_FIN := 0.0

# --- Lo pisable ---------------------------------------------------------------------------------------

const ENTRADA: PackedVector2Array = [Vector2(21, 185.5), Vector2(13, 185.5), Vector2(10, 180), Vector2(10.4, 178)]
const ENTRADA_LLANA := 3.5  ## m de camino a +11,5 antes de empezar a bajar: hasta donde aún manda la bajada del tramo 4
const CLARO := Vector2(11, 173)
const CLARO_RADIO := 6.0
const BANCAL_A: PackedVector2Array = [Vector2(15, 175), Vector2(21.5, 174), Vector2(21.5, 164), Vector2(16, 164), Vector2(14, 168)]
const BANCAL_B: PackedVector2Array = [Vector2(21, 174), Vector2(27.5, 172), Vector2(27.5, 163), Vector2(21, 164)]
const ZANJA: PackedVector2Array = [Vector2(27, 172), Vector2(30.5, 171), Vector2(30.5, 162.5), Vector2(27, 163)]
const BANCAL_C: PackedVector2Array = [Vector2(30, 171), Vector2(36.5, 169), Vector2(36.5, 160), Vector2(30, 162.5)]
const PASO_CORNISA: PackedVector2Array = [Vector2(34, 162), Vector2(34, 155)]
const CORNISA: PackedVector2Array = [Vector2(31, 157), Vector2(38.5, 157), Vector2(38.5, 149), Vector2(31, 149)]
const CORRILLO: PackedVector2Array = [Vector2(37.5, 157), Vector2(48, 155.5), Vector2(49.5, 148), Vector2(38, 147)]
const BARRANQUERA: PackedVector2Array = [Vector2(47, 149), Vector2(48.5, 142), Vector2(45, 136), Vector2(46, 129)]
## El campo llega hasta el pie del terraplén (x = 36,5): se salta abajo por todo el borde.
const CAMPO: PackedVector2Array = [Vector2(36.5, 130), Vector2(52, 130), Vector2(58, 124), Vector2(58, 114),
		Vector2(46, 112), Vector2(40, 112.5), Vector2(36.5, 112.5)]
const PIE_ROCAS: PackedVector2Array = [Vector2(36, 113), Vector2(36, 108), Vector2(45, 108.6), Vector2(45.5, 113)]
## Las dos esquinas del norte, curvas (en pico, el terraplén se veía como una caja). La del este, cerrada: en ella se
## aterriza al saltar desde "roca_pie_3".
const TERRAPLEN: PackedVector2Array = [Vector2(30, 129), Vector2(37.5, 129), Vector2(37.5, 113), Vector2(37.37, 112.5),
		Vector2(37, 112.13), Vector2(36.5, 112), Vector2(32.5, 112), Vector2(31.25, 112.33), Vector2(30.33, 113.25), Vector2(30, 114.5)]
const PUENTE: PackedVector2Array = [Vector2(30.5, 120), Vector2(24, 120)]
const ISLA: PackedVector2Array = [Vector2(15.5, 114), Vector2(20.5, 114), Vector2(24, 117.5), Vector2(24, 122.5),
		Vector2(20.5, 126), Vector2(15.5, 126), Vector2(12, 122.5), Vector2(12, 117.5)]
const PASO_EJERCITO: PackedVector2Array = [Vector2(55, 116), Vector2(58, 109), Vector2(54, 103)]
const EXPLANADA: PackedVector2Array = [Vector2(36, 102), Vector2(54, 105), Vector2(57, 100), Vector2(56, 86),
		Vector2(50, 82), Vector2(38, 83), Vector2(34, 90)]
const BAJADA_VADO: PackedVector2Array = [Vector2(42, 84), Vector2(42, 77)]
const ORILLA_SUR: PackedVector2Array = [Vector2(40, 77), Vector2(50, 78), Vector2(51, 72), Vector2(41, 71.5)]
const VADO: PackedVector2Array = [Vector2(42, 73), Vector2(50, 73), Vector2(50, 63.5), Vector2(42, 63.5)]
const ORILLA_NORTE: PackedVector2Array = [Vector2(38, 64.5), Vector2(54, 65), Vector2(55, 57), Vector2(39, 56)]
const PASO_ZARZAL: PackedVector2Array = [Vector2(53, 61), Vector2(59, 57), Vector2(60, 50)]
const ZARZAL := Vector2(62, 44)
const ZARZAL_RADIO := 6.5
const HOYO := Rect2(64, 47.5, 5, 4)
const HOYO_FORMA: PackedVector2Array = [Vector2(64, 47.5), Vector2(69, 47.5), Vector2(69, 51.5), Vector2(64, 51.5)]
const PASO_ZARZAS: PackedVector2Array = [Vector2(67.5, 44), Vector2(74, 43)]
## El zarzal (t5-zarzal): zarzas [centro, radio, cierra el paso], vasijas del hoyo [sitio, monedas], la llamita y el
## agujero de las tablas por el que se ve su luz (corrido hacia la cámara).
const ZARZAS := [[Vector2(57.6, 44.6), 1.5, false], [Vector2(65.6, 40.8), 1.5, false], [Vector2(70.6, 43.6), 1.4, true]]
const VASIJAS_HOYO := [[Vector2(65.7, 48.0), 3], [Vector2(67.4, 48.7), 2], [Vector2(65.8, 49.0), 3]]
const LLAMITA_HOYO := Vector2(66.9, 48.0)
const HOYO_HUECO := Vector2(67.4, 48.5)
const RINCON := Vector2(76.5, 42.5)
const RINCON_RADIO := 3.2
const UMBRAL: PackedVector2Array = [Vector2(61, 38.5), Vector2(60, 32)]
const RELLANO: PackedVector2Array = [Vector2(54, 33), Vector2(66, 33), Vector2(67, 26), Vector2(65, 22), Vector2(55, 22), Vector2(53, 26)]
const PIE_SENDA: PackedVector2Array = [Vector2(49, 30.5), Vector2(54, 30.5), Vector2(54, 23.5), Vector2(49, 23.5)]
const SENDA: PackedVector2Array = [Vector2(51.8, 22.6), Vector2(55.4, 19), Vector2(55.8, 19)]
const GARGANTA: PackedVector2Array = [Vector2(60, 23), Vector2(60, 12)]
## Donde acaba la senda alta, abierto a la garganta: desde su borde (x = 56,75) se cae sobre los arqueros del muro, que se
## paran en z = 19 (tarea t5-muro-escudos). Por detrás de la línea de los escudos (z = 21,5): no se rodea el muro.
const RELLANO_SENDA: PackedVector2Array = [Vector2(56.2, 20), Vector2(58.5, 20), Vector2(58.5, 17.8), Vector2(56.2, 17.8)]
const RETAGUARDIA: PackedVector2Array = [Vector2(54, 13), Vector2(66, 13), Vector2(66, 7), Vector2(54, 7)]
const RECODO: PackedVector2Array = [Vector2(60, 8), Vector2(62, 4), Vector2(62, 0)]

## [id, forma, datos, ancho o radio, suelo]
const FORMAS := [
	[&"entrada", &"camino", ENTRADA, 3.0, &"tierra"],
	[&"claro", &"claro", CLARO, CLARO_RADIO, &"tierra"],
	[&"bancal_a", &"poligono", BANCAL_A, 0.0, &"tierra"],
	[&"bancal_b", &"poligono", BANCAL_B, 0.0, &"tierra"],
	[&"zanja", &"poligono", ZANJA, 0.0, &"tierra"],
	[&"bancal_c", &"poligono", BANCAL_C, 0.0, &"tierra"],
	[&"paso_cornisa", &"camino", PASO_CORNISA, 4.0, &"tierra"],
	[&"cornisa", &"poligono", CORNISA, 0.0, &"piedra"],
	[&"corrillo", &"poligono", CORRILLO, 0.0, &"tierra"],
	[&"barranquera", &"camino", BARRANQUERA, 3.0, &"tierra"],
	[&"campo", &"poligono", CAMPO, 0.0, &"tierra"],
	[&"pie_rocas", &"poligono", PIE_ROCAS, 0.0, &"tierra"],
	[&"terraplen", &"poligono", TERRAPLEN, 0.0, &"piedra"],
	[&"paso_ejercito", &"camino", PASO_EJERCITO, 5.0, &"tierra"],
	[&"explanada", &"poligono", EXPLANADA, 0.0, &"tierra"],
	[&"bajada_vado", &"camino", BAJADA_VADO, 4.0, &"tierra"],
	[&"orilla_sur", &"poligono", ORILLA_SUR, 0.0, &"tierra"],
	[&"vado", &"poligono", VADO, 0.0, &"piedra"],
	[&"orilla_norte", &"poligono", ORILLA_NORTE, 0.0, &"tierra"],
	[&"paso_zarzal", &"camino", PASO_ZARZAL, 4.0, &"tierra"],
	[&"zarzal", &"claro", ZARZAL, ZARZAL_RADIO, &"tierra"],
	[&"hoyo", &"poligono", HOYO_FORMA, 0.0, &"tierra"],
	[&"paso_zarzas", &"camino", PASO_ZARZAS, 2.5, &"tierra"],
	[&"rincon", &"claro", RINCON, RINCON_RADIO, &"tierra"],
	[&"umbral", &"camino", UMBRAL, 4.0, &"tierra"],
	[&"rellano", &"poligono", RELLANO, 0.0, &"tierra"],
	[&"pie_senda", &"poligono", PIE_SENDA, 0.0, &"tierra"],
	[&"senda", &"camino", SENDA, 2.0, &"piedra"],
	[&"garganta", &"camino", GARGANTA, 4.0, &"piedra"],
	[&"rellano_senda", &"poligono", RELLANO_SENDA, 0.0, &"piedra"],
	[&"retaguardia", &"poligono", RETAGUARDIA, 0.0, &"tierra"],
	[&"recodo", &"camino", RECODO, 4.0, &"tierra"],
]
## Las que tienen pendiente: donde se solapan con una llana, manda ella.
const PENDIENTES: Array[StringName] = [&"entrada", &"barranquera", &"paso_ejercito",
		&"bajada_vado", &"paso_zarzal", &"umbral", &"garganta", &"recodo"]

# --- Cortes -------------------------------------------------------------------------------------------

## [id, extremo, extremo, cota alta, cota baja, hacia dónde queda lo alto]. La línea se alarga por los dos extremos hasta
## salirse de lo pisable: un corte que acabara dentro dejaría una rampa sin roca. Las alturas de cada forma (abajo)
## cambian por detrás de estas mismas líneas.
const CORTES := [
	[&"claro_a", Vector2(16.25, 164.5), Vector2(14.9, 177.5), ALTURA_CLARO, ALTURA_BANCAL_A, Vector2(-1, 0)],
	[&"a_b", Vector2(21.5, 163.5), Vector2(21.5, 174.5), ALTURA_BANCAL_A, ALTURA_BANCAL_B, Vector2(-1, 0)],
	[&"b_zanja", Vector2(27.5, 162.5), Vector2(27.5, 172.5), ALTURA_BANCAL_B, ALTURA_ZANJA, Vector2(-1, 0)],
	[&"zanja_c", Vector2(30.5, 162.5), Vector2(30.5, 171.5), ALTURA_BANCAL_C, ALTURA_ZANJA, Vector2(1, 0)],
	[&"cornisa", Vector2(38, 146.5), Vector2(38, 157.5), ALTURA_CORNISA, ALTURA_CORRILLO, Vector2(-1, 0)],
	[&"terraplen", Vector2(37, 113), Vector2(37, 129.5), ALTURA_TERRAPLEN, ALTURA_CAMPO_OESTE, Vector2(-1, 0)],
	[&"terraplen_curva_1", Vector2(37, 113), Vector2(36.87, 112.5), ALTURA_TERRAPLEN, ALTURA_CAMPO_OESTE, Vector2(-1, 0)],
	[&"terraplen_curva_2", Vector2(36.87, 112.5), Vector2(36.5, 112.13), ALTURA_TERRAPLEN, ALTURA_CAMPO_OESTE, Vector2(-1, 1)],
	[&"terraplen_curva_3", Vector2(36.5, 112.13), Vector2(36, 112), ALTURA_TERRAPLEN, ALTURA_CAMPO_OESTE, Vector2(0, 1)],
	[&"terraplen_norte", Vector2(32.5, 112), Vector2(36, 112), ALTURA_TERRAPLEN, ALTURA_CAMPO_OESTE, Vector2(0, 1)],
	[&"vado_sur", Vector2(41.5, 72), Vector2(50.5, 72), ALTURA_VADO, ALTURA_LECHO, Vector2(0, 1)],
	[&"vado_norte", Vector2(41.5, 64.5), Vector2(50.5, 64.5), ALTURA_VADO, ALTURA_LECHO, Vector2(0, -1)],
	[&"hoyo_norte", Vector2(63.5, 47.5), Vector2(69.5, 47.5), ALTURA_ZARZAL, ALTURA_HOYO, Vector2(0, -1)],
	[&"hoyo_sur", Vector2(63.5, 51.5), Vector2(69.5, 51.5), ALTURA_ZARZAL, ALTURA_HOYO, Vector2(0, 1)],
	[&"hoyo_oeste", Vector2(64, 47.5), Vector2(64, 51.5), ALTURA_ZARZAL, ALTURA_HOYO, Vector2(-1, 0)],
	[&"hoyo_este", Vector2(69, 47.5), Vector2(69, 51.5), ALTURA_ZARZAL, ALTURA_HOYO, Vector2(1, 0)],
	[&"senda_sur", Vector2(48.5, 23.5), Vector2(54.5, 23.5), ALTURA_SENDA, ALTURA_RELLANO, Vector2(0, -1)],
	[&"senda", Vector2(57, 12.9), Vector2(57, 20.5), ALTURA_SENDA, ALTURA_RETAGUARDIA, Vector2(-1, 0)],
]

# --- Rocas y piezas -----------------------------------------------------------------------------------

## Rocas que se pisan: [id, centro, tamaño (x, z), cara de arriba, base].
const BLOQUES := [
	[&"pilar_cornisa_1", Vector2(40.4, 151.5), Vector2(1.4, 1.4), 7.8, 6.9],  # se vuelve a la cornisa saltando: 0,6 m cada vez
	[&"pilar_cornisa_2", Vector2(38.7, 151.5), Vector2(1.4, 1.4), 8.4, 6.9],
	[&"roca_pie_1", Vector2(43, 110.4), Vector2(2.2, 2.2), 6.8, 5.7],
	[&"roca_pie_2", Vector2(40.2, 109.4), Vector2(2.2, 2.2), 7.7, 5.7],
	[&"roca_pie_3", Vector2(37.3, 109.8), Vector2(2.2, 2.2), 8.5, 5.7],
	[&"piedra_vado_1", Vector2(45, 70.8), Vector2(1.6, 1.6), ALTURA_VADO, 0.7],
	[&"piedra_vado_2", Vector2(46.4, 68.4), Vector2(1.6, 1.6), ALTURA_VADO, 0.7],
	[&"piedra_vado_3", Vector2(44.8, 66.1), Vector2(1.6, 1.6), ALTURA_VADO, 0.7],
	[&"roca_hoyo", Vector2(62.9, 49.4), Vector2(1.4, 1.4), 3.1, 1.9],
	[&"piedra_hoyo", Vector2(64.6, 48.0), Vector2(1.2, 1.0), 1.5, 0.5],
	[&"roca_senda_1", Vector2(52.2, 28.6), Vector2(2, 2), 2.8, 1.7],
	[&"roca_senda_2", Vector2(50.9, 25.7), Vector2(2, 2.4), 3.6, 1.7],
]
## Rocas de cobertura (no se suben): [centro, radio, alto]. Las tres primeras, las del campo de los troncos, son más altas:
## las flechas les bajan desde el terraplén.
const ROCAS := [[Vector2(44.5, 127.5), 0.9, 1.4], [Vector2(48.5, 122.5), 0.9, 1.4], [Vector2(54.5, 118), 0.7, 1.4],
		[Vector2(57.4, 33.6), 0.8, ALTO_ROCA], [Vector2(63, 33.6), 0.8, ALTO_ROCA], [Vector2(56, 27), 0.9, ALTO_ROCA],
		[Vector2(64.4, 26.6), 0.9, ALTO_ROCA]]
const ALTO_ROCA := 1.1

# --- El campo de los troncos (⑥ y ⑦) -----------------------------------------------------------------
const LENEROS: PackedVector2Array = [Vector2(35.85, 125), Vector2(35.85, 120)]  ## L1 y L2: su z es la de su calle; a 0,45 m del tronco
const ARQUEROS_TRONCOS: PackedVector2Array = [Vector2(35.6, 127.3), Vector2(35.6, 118), Vector2(35.6, 122.5),
		Vector2(34, 113.8)]
## Los caballeros de la franja (tarea zona-troncos): patrullan el carril de tu tronco, en fila, delante de la salida.
const FRANJA_CENTRO := 49.0  ## x del centro de la fila al empezar
const FRANJA_HUECOS: PackedFloat32Array = [-3.0, -1.0, 1.0, 3.0]  ## cada uno respecto al centro
const FRANJA_X := Vector2(43.5, 54.5)  ## de dónde no salen peleando
const X_CALLES := 36.3  ## de dónde salen los troncos de los leñeros
const FIN_CALLE := 57.0
const TRONCO_CABALLERO := Vector2(36.3, 115.5)
const TRONCOS_X_INICIO := 52.0  ## el encuentro empieza al entrar al campo por el oeste de esta x
## El árbol hueco del refugiado (t5-refugiado): centro, radio, hacia dónde abre (a la cámara y algo al sur), el niño
## dentro y por dónde se va (al norte, por el bosque).
const ARBOL_HUECO := Vector2(76.86, 42.28)
const ARBOL_RADIO := 1.0
const BOCA_ARBOL := Vector2(0.4, 0.92)
const REFUGIADO := Vector2(77, 42.6)
const RUTA_REFUGIADO: PackedVector2Array = [REFUGIADO, Vector2(77.5, 43.7), Vector2(78.8, 43), Vector2(78.8, 39),
		Vector2(76.5, 31), Vector2(75, 24)]
const DESPEJE_HUIDA := 1.5  ## m sin árboles a los lados de la ruta
## El tronco caído que cruza la zanja, de B a C: la tapa de su colisión es plana.
const TRONCO_A := Vector2(27.2, 166.6)
const TRONCO_B := Vector2(30.8, 166.6)
const ANCHO_TRONCO := 0.8

# --- Agua ---------------------------------------------------------------------------------------------

## El arroyo: [x, z, altura de la superficie, ancho]. No se cruza más que por el vado.
const AGUA := [
	[22.0, 150.0, 7.0, 2.2], [25.0, 134.0, 6.0, 2.2], [27.0, 120.0, 5.0, 2.2], [27.0, 108.0, 4.0, 2.2], [30.0, 94.0, 3.0, 2.2],
	[33.0, 80.0, 2.4, 2.2], [39.5, 69.5, ALTURA_AGUA_VADO, 5.4], [45.0, 68.5, ALTURA_AGUA_VADO, 5.4],
	[52.0, 67.8, ALTURA_AGUA_VADO, 2.6], [66.0, 70.0, 1.1, 2.6], [84.0, 75.0, 0.5, 2.6],
]
## El combate del vado (EncuentroVado): puestos, y la línea a partir de la cual (hacia el norte) se entabla.
const VADO_MAGOS: PackedVector2Array = [Vector2(42, 61), Vector2(50.5, 61.5)]
const VADO_ESCUDO := Vector2(46, 62)
const VADO_TRIGGER_Z := 76.0

## La parte del vado en la que se cae al agua, y por debajo de qué altura rescata.
const LEJOS_AGUA := 6.0
const AGUA_VADO := Rect2(42, 64.5, 8, 7.5)
const COTA_RESCATE := 1.5
const MARGEN_SEGURO := 1.0  ## m alrededor del agua del vado que no valen como «último suelo firme»

# --- Vista arcana (beat ⑧, `ArcanoIsla`) --------------------------------------------------------------

## El puente y la isla solo existen con la túnica: no son terreno (no están en FORMAS), flotan a ALTURA_TERRAPLEN.
const ARCANO_ANCHO_PUENTE := 2.5
const ARCANO_GRUESO := 0.3  ## m de losa
const ARCANO_PRETIL := 0.6  ## m, lo que se ve del borde
const ARCANO_ALTO_LIMITE := 3.0  ## m, pared invisible (capa LIMITES)
const ARCANO_CERCA := Rect2(-2, 100, 46, 40)  ## la planta de lo arcano con 14 m de margen
const ARCANO_BOCA := 30.0  ## el borde oeste del terraplén
const ARCANO_BOCA_HUELLA := 29.8  ## con el margen de 0,3 no alcanza a quien está en el terraplén contra el tapón
const ARCANO_TAPON_X := 29.75  ## el centro del tapón (0,3 de grosor)
const ARCANO_ALTAR := Vector2(15, 120)
const ARCANO_ALTO_ALTAR := 0.7
const ARCANO_VASIJAS: Array[Vector2] = [Vector2(16.4, 115.2), Vector2(19.8, 115.2), Vector2(22.6, 118.2), Vector2(22.6, 122),
		Vector2(19.8, 124.8), Vector2(16.4, 124.8), Vector2(13.2, 123.2)]
const ARCANO_ORO: Array[int] = [3, 2, 4, 3, 2, 4, 3]  ## monedas por vasija
const ARCANO_PILARES := [[Vector2(15.7, 114.5), 2.2], [Vector2(12.5, 117.7), 1.5], [Vector2(15.7, 125.5), 1.8],
		[Vector2(20.4, 114.5), 1.1]]
const ARCANO_ZUMBIDO := Vector2(30.8, 118.4)
const ARCANO_RADIO_ZUMBIDO := 7.0  ## m: desde el campo de abajo (a 8 m) no se oye
const ARCANO_MARGEN_ARBOL := 2.0  ## m alrededor de lo arcano sin árboles
const ARCANO_MARGEN_HONDO := 2.0  ## m alrededor en los que el terreno está en el fondo; más allá sube 1 m por metro
const ARCANO_FONDO := 5.8  ## lo más alto que queda el terreno debajo

# --- El ejército y el segundo caído (tarea t5-ejercito) ------------------------------------------------

const EJERCITO_CENTRO := Vector2(46, 88)  ## centro del bloque formado (dos filas de 8)
const EJERCITO_RUMBO := PI / 4.0  ## formados, miran al sureste
const EJERCITO_ANCLA := Vector2(46, 92)  ## centro de la correa: la explanada
const EJERCITO_LINEA_Z := 101.0  ## al norte de esta z, dentro de la explanada, se ponen en marcha
const CAIDO_OCRE := Vector2(46.5, 83.8)
const HUESOS := [Vector2(44.6, 83.7), Vector2(48.3, 84.2)]

# --- Zonas, beats y «Continuará…» ---------------------------------------------------------------------

## Zona de enemigos → las formas que la componen. El resto no es de nadie (la isla tampoco: desde ella no se pelea).
# --- Encuentros (t5-tabas-vigia) ----------------------------------------------------------------------
## Los dos de las tabas (corrillo), frente a frente y de lado a la cámara (si no, uno tapa la partida). Más al sur que
## en el dibujo: en z = 152,2 los pilares de vuelta a la cornisa paraban el salto.
const TABA_1 := Vector2(40.6, 154.0)
const TABA_2 := Vector2(42.0, 152.8)
## El vigía y hacia dónde mira; su carrera hasta el cuerno (~12,1 m) y el trigger de la boca de la barranquera.
const VIGIA := Vector2(48.2, 143)
const VIGIA_MIRA := Vector2(41.2, 152.8)
const RUTA_VIGIA := [Vector2(48.2, 143), Vector2(45, 136), Vector2(45.7, 131.6)]
const TRIGGER_VIGIA_A := Vector2(45.4, 147)
const TRIGGER_VIGIA_B := Vector2(49.6, 147)
const CUERNO := Vector2(45.7, 131)
const ANTORCHA := Vector2(47.4, 130.4)
const DORMIDOS := [Vector2(47.4, 139.4), Vector2(44.4, 136.4), Vector2(46.3, 133.2)]

const ZONAS := {
	&"t5_caido": [&"claro"],  ## sin enemigos: la del memorial (sin zona, contaría a todos los que no tienen)
	&"t5_corrillo": [&"cornisa", &"corrillo"],
	&"t5_barranquera": [&"barranquera"],
	&"t5_troncos": [&"campo", &"pie_rocas", &"terraplen"],
	&"t5_ejercito": [&"explanada"],
	&"t5_vado": [&"orilla_sur", &"vado", &"orilla_norte"],
	&"t5_zarzal": [&"zarzal", &"hoyo"],
	&"t5_muro": [&"rellano", &"pie_senda", &"senda", &"garganta", &"rellano_senda", &"retaguardia"],
}
const BEATS := {
	&"T5_B01": Vector2(17, 185.5), &"T5_B02": Vector2(8.5, 172), &"T5_B03": Vector2(29, 166.6), &"T5_B04": Vector2(41.2, 152.8),
	&"T5_B05": Vector2(48.2, 143), &"T5_B06": Vector2(46, 125), &"T5_B07": Vector2(40.2, 109.4), &"T5_B08": Vector2(27.2, 120),
	&"T5_B09": Vector2(45, 92), &"T5_B10": Vector2(46.4, 68.4), &"T5_B11": Vector2(62, 45.4), &"T5_B12": Vector2(77, 42.6),
	&"T5_B13": Vector2(60, 21.5), &"T5_B14": Vector2(62, 4),
}
# --- La entrada (tarea t5-titulo-caido) ----------------------------------------------------------------

const TITULO := Rect2(16, 184, 1, 3)  ## ①: al cruzarlo hacia el oeste sale el nombre del tramo
const CAIDO := Vector2(8.5, 172)  ## ②: el caballero de la capa verde, primer memorial del tramo
const CAIDO_GIRO := 60.0  ## grados
const VASIJA := Vector2(33.6, 166.3)  ## ③: en el bancal C
const VASIJA_ORO := 3

## La línea donde sale «Continuará…» (⑭).
## El muro de escudos (⑬, tarea t5-muro-escudos): puestos en ESPERA, línea de activación y encuentro. Las x de los escudos
## las manda FormacionMuro.
const MURO_ZONA := &"t5_muro"
const MURO_TRONCO := Vector2(60, 30.8)  ## el tronco de 3 m, con la cuña detrás
const MURO_TRONCO_FIN := Vector2(60, 12)
const MURO_ARQUEROS: PackedVector2Array = [Vector2(58.5, 13.5), Vector2(59.5, 13.5), Vector2(60.5, 13.5), Vector2(61.5, 13.5)]
const MURO_MAGO := Vector2(56.2, 18.1)  ## al final de la senda alta, a +4,4, al norte de por donde se salta

const FIN_A := Vector2(60, 2.5)
const FIN_B := Vector2(64, 2.5)


# --- Cortes: consultas --------------------------------------------------------------------------------

## La normal de un corte, hacia el lado alto.
static func normal_corte(c: Array) -> Vector2:
	var n := ((c[2] as Vector2) - (c[1] as Vector2)).orthogonal().normalized()
	return n if n.dot(c[5] as Vector2) > 0.0 else -n


## A cuántos metros de la línea (hacia el lado alto) empieza la cota alta. Un corte recto cae sobre las líneas de la
## rejilla y basta media celda; uno en diagonal la cruza y necesita celda y media para que la rampa no asome por la cara.
static func transicion(c: Array) -> float:
	var n := normal_corte(c)
	return 0.25 if is_zero_approx(n.x) or is_zero_approx(n.y) else 0.75


## El grosor de la roca de un corte: tapa toda la rampa del terreno.
static func grosor_corte(c: Array) -> float:
	return transicion(c) * 2.0


# --- Alturas: consultas -------------------------------------------------------------------------------

static func transitable(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		s = maxf(s, Geometria.distancia_forma(f, p))
	return s


## La forma que manda en un punto: si está dentro de una con pendiente, esa; si no, la que más dentro lo tiene.
static func forma_en(p: Vector2) -> Array:
	var mejor: Array = []
	var d_mejor := -INF
	for f: Array in FORMAS:
		var d := Geometria.distancia_forma(f, p)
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
		&"entrada":
			return rampa(p, ENTRADA, ENTRADA_LLANA, 0.0, ALTURA_ENTRADA, ALTURA_CLARO)
		&"claro", &"bancal_a", &"bancal_b", &"zanja", &"bancal_c":
			return altura_bancales(p)
		&"paso_cornisa":
			return ALTURA_BANCAL_C
		&"cornisa", &"corrillo":
			return ALTURA_CORNISA if p.x <= 37.75 else ALTURA_CORRILLO
		&"barranquera":
			return rampa(p, BARRANQUERA, 2.0, 1.5, ALTURA_CORRILLO, altura_campo(p))
		&"campo", &"pie_rocas", &"terraplen":
			return altura_campo(p)
		&"paso_ejercito":
			return rampa(p, PASO_EJERCITO, 4.0, 1.5, altura_campo(p), ALTURA_EJERCITO_SUR)
		&"explanada":
			return altura_explanada(p)
		&"bajada_vado":
			return rampa(p, BAJADA_VADO, 1.0, 0.5, altura_explanada(p), ALTURA_VADO)
		&"orilla_sur", &"vado", &"orilla_norte":
			return ALTURA_LECHO if p.y >= 64.5 and p.y <= 72.0 and p.x > 41.5 and p.x < 50.5 else ALTURA_VADO
		&"paso_zarzal":
			return rampa(p, PASO_ZARZAL, 3.0, 1.0, ALTURA_VADO, ALTURA_ZARZAL)
		&"zarzal", &"hoyo", &"paso_zarzas", &"rincon":
			return ALTURA_HOYO if p.x >= HOYO.position.x and p.x <= HOYO.end.x and p.y >= HOYO.position.y and p.y <= HOYO.end.y else ALTURA_ZARZAL
		&"umbral":
			return rampa(p, UMBRAL, 1.0, 0.5, ALTURA_ZARZAL, ALTURA_RELLANO)
		&"rellano":
			return ALTURA_RELLANO
		&"pie_senda", &"senda":
			return ALTURA_SENDA if p.y <= 23.25 and (p.x < 55.0 or p.y < 21.0) else ALTURA_RELLANO
		&"garganta", &"retaguardia":
			return altura_garganta(p)
		&"rellano_senda":
			return ALTURA_SENDA if p.x <= 56.75 else altura_garganta(p)
		&"recodo":
			# Por z, no por el camino: en el recodo daría un salto por dentro de la curva.
			return lerpf(ALTURA_RETAGUARDIA, ALTURA_FIN, clampf((7.0 - p.y) / 6.5, 0.0, 1.0))
	return 0.0


## El claro y los bancales: por detrás de cada corte, la cota del lado alto.
static func altura_bancales(p: Vector2) -> float:
	if p.x <= 21.25:
		var c: Array = CORTES[0]
		return c[3] if (p - (c[1] as Vector2)).dot(normal_corte(c)) >= transicion(c) else c[4]
	if p.x <= 27.25:
		return ALTURA_BANCAL_B
	return ALTURA_ZANJA if p.x < 30.75 else ALTURA_BANCAL_C


## El campo de los troncos (baja al este) y el terraplén, 3 m más alto.
static func altura_campo(p: Vector2) -> float:
	if p.x <= 36.75 and p.y >= 112.25 and p.y <= 129.25 and not _esquina_quitada(p):
		return ALTURA_TERRAPLEN
	return lerpf(ALTURA_CAMPO_OESTE, ALTURA_CAMPO_ESTE, clampf((p.x - 46.0) / 10.0, 0.0, 1.0))


## Lo que las curvas le quitan al terraplén en sus dos esquinas del norte (siguen a los cortes "terraplen_curva_…").
static func _esquina_quitada(p: Vector2) -> bool:
	if p.x > 36.0 and p.y < 113.0:
		return p.distance_to(Vector2(36, 113)) > 0.75
	return p.x < 32.5 and p.y < 114.5 and Vector2((32.5 - p.x) / 2.5, (114.5 - p.y) / 2.25).length() > 1.0


static func altura_explanada(p: Vector2) -> float:
	return lerpf(ALTURA_EJERCITO_NORTE, ALTURA_EJERCITO_SUR, clampf((p.y - 84.0) / 14.0, 0.0, 1.0))


## La garganta baja en rampa hacia la retaguardia.
static func altura_garganta(p: Vector2) -> float:
	return lerpf(ALTURA_RETAGUARDIA, ALTURA_RELLANO, clampf((p.y - 12.0) / 11.0, 0.0, 1.0))


## Una rampa a lo largo de un camino: «desde» en sus primeros «llano_ini» metros, «hasta» en los últimos «llano_fin».
static func rampa(p: Vector2, camino: PackedVector2Array, llano_ini: float, llano_fin: float, desde: float, hasta: float) -> float:
	var recorrido := 0.0
	var total := 0.0
	var mejor := INF
	for i in camino.size() - 1:
		var a := camino[i]
		var b := camino[i + 1]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if p.distance_to(q) < mejor:
			mejor = p.distance_to(q)
			recorrido = total + a.distance_to(q)
		total += a.distance_to(b)
	return lerpf(desde, hasta, clampf((recorrido - llano_ini) / (total - llano_ini - llano_fin), 0.0, 1.0))


## Lo más alto que llega una forma (hasta dónde puede levantar ladera).
static func techo(id: StringName) -> float:
	var t := 0.0
	for f: Array in FORMAS:
		if f[0] != id:
			continue
		var pts: PackedVector2Array = PackedVector2Array([f[2]]) if f[1] == &"claro" else f[2]
		for p in pts:
			t = maxf(t, altura_forma(id, p))
	return t + 0.5


static func suelo_en(p: Vector2) -> StringName:
	var f := forma_en(p)
	return f[4] if not f.is_empty() else &"tierra"


static func zona_en(p: Vector2) -> StringName:
	for zona: StringName in ZONAS:
		for f: Array in FORMAS:
			if f[0] in ZONAS[zona] and Geometria.distancia_forma(f, p) >= 0.0:
				return zona
	return &""


# --- Agua: consultas ----------------------------------------------------------------------------------

## El punto del arroyo más cercano: x = distancia a su eje, y = altura de la superficie, z = medio ancho. A más de
## LEJOS_AGUA en z de un trozo, ese trozo no cuenta (y si ninguno cuenta, x = INF): se pregunta por cada vértice.
static func agua_en(p: Vector2) -> Vector3:
	var mejor := Vector3(INF, 0.0, 0.0)
	for i in AGUA.size() - 1:
		var a := Vector2(AGUA[i][0], AGUA[i][1])
		var b := Vector2(AGUA[i + 1][0], AGUA[i + 1][1])
		if p.y < minf(a.y, b.y) - LEJOS_AGUA or p.y > maxf(a.y, b.y) + LEJOS_AGUA:
			continue
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		var d := p.distance_to(q)
		var t := a.distance_to(q) / a.distance_to(b)
		var medio := lerpf(AGUA[i][3], AGUA[i + 1][3], t) * 0.5
		if d - medio < mejor.x - mejor.z:
			mejor = Vector3(d, lerpf(AGUA[i][2], AGUA[i + 1][2], t), medio)
	return mejor


# --- Vista arcana: consultas --------------------------------------------------------------------------

## La planta de lo arcano (el puente y la isla), en planta. `desde`: la x donde se hace empezar el puente.
static func huellas_arcanas(desde := ARCANO_BOCA_HUELLA) -> Array[PackedVector2Array]:
	var m := ARCANO_ANCHO_PUENTE * 0.5
	var z := PUENTE[0].y
	var fin := PUENTE[1].x
	return [PackedVector2Array([Vector2(desde, z - m), Vector2(desde, z + m), Vector2(fin, z + m), Vector2(fin, z - m)]), ISLA]


## m en planta desde «p» hasta lo arcano (0 = encima o debajo). INF si está lejos: se pregunta por cada vértice del
## relieve y por cada árbol, y a esa distancia ya no le importa a nadie.
static func distancia_huida(p: Vector2) -> float:
	var d := INF
	for i in RUTA_REFUGIADO.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, RUTA_REFUGIADO[i], RUTA_REFUGIADO[i + 1])))
	return d


static func distancia_arcana(p: Vector2) -> float:
	var d := INF
	if not ARCANO_CERCA.has_point(p):
		return d
	for h in huellas_arcanas(PUENTE[0].x):
		d = minf(d, maxf(0.0, -Geometria.distancia_forma([&"arcano", &"poligono", h, 0.0, &"piedra"], p)))
	return d


## ¿Puede haber un árbol aquí? Ni sobre lo pisable ni pegado a él, ni en el arroyo. «s»: la distancia a lo pisable,
## si ya se tiene (la del relieve): medirla forma a forma es caro y el reparto pregunta miles de veces.
static func admite_arbol(p: Vector2, s := INF) -> bool:
	var w := agua_en(p)
	return (transitable(p) if s == INF else s) < -2.5 and w.x > w.z + 1.0
