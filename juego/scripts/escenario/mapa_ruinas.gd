class_name MapaRuinas
extends RefCounted
## Datos puros del tramo 2 del tutorial, «El santuario de Elanda» (docs/niveles/tutorial_02_prompt.md y su JSON), en sus
## coordenadas LOCALES: metros, X = este, Z = sur (en los Vector2, y = Z). Mundo = local + DESPLAZAMIENTO.
##
## Lo pisable son «formas» (caminos, claros y polígonos); cada una tiene su suelo y su altura. La ladera de alrededor
## no está aquí: la calcula CampoRuinas a partir de estos datos.

const DESPLAZAMIENTO := Vector3(74.0, 0.0, -55.5)
const MAPA := Rect2(0, 0, 127, 67)
const MARGEN := 15.0

# --- Lo pisable -------------------------------------------------------------------------------------

const CAMINO: PackedVector2Array = [Vector2(12, 65.5), Vector2(12.2, 59), Vector2(12.5, 54)]  ## entrada (Z5)
const ANCHO_CAMINO := 4.0
const ATRIO := Vector2(12.5, 48)
const PASO_PATIO: PackedVector2Array = [Vector2(18, 47), Vector2(23.5, 46.5)]
const PATIO_RAICES: PackedVector2Array = [Vector2(24, 41), Vector2(38, 39.5), Vector2(42.5, 44), Vector2(41, 52.5),
		Vector2(29, 54), Vector2(24, 50)]
const BAJADA: PackedVector2Array = [Vector2(40.5, 50.5), Vector2(44, 54.5), Vector2(47.5, 56)]
const HORNACINA := Vector2(51, 57)
const RADIO_HORNACINA := 3.6
const ESCALINATA_1: PackedVector2Array = [Vector2(33, 40), Vector2(33.5, 32.5)]
const PLAZA := Vector2(34, 23)
const CORNISA: PackedVector2Array = [Vector2(26.5, 20.5), Vector2(21, 18), Vector2(15, 18.5), Vector2(11, 21)]
const BALCON_RAICES := Vector2(8.5, 22.5)
const PASO_ARQUERO: PackedVector2Array = [Vector2(40, 17.5), Vector2(46, 14.5), Vector2(53, 15), Vector2(57.5, 18.5)]
const PATIO_ARQUERO: PackedVector2Array = [Vector2(56, 19), Vector2(66, 17.5), Vector2(70.5, 21.5), Vector2(70, 30),
		Vector2(63, 33), Vector2(56.5, 30.5), Vector2(54.5, 24)]
## La rampa del arquero zigzaguea: sale del patio hacia el norte, sube hacia el oeste por el pasillo entre el patio y
## la repisa y entra en ella. (El trazado del JSON quedaba tapado y, en el codo, pasaba de 24° de pendiente.)
const RAMPA: PackedVector2Array = [Vector2(69, 22), Vector2(69.5, 17.5), Vector2(68.5, 15.8), Vector2(60, 15.5),
		Vector2(61.5, 12)]
const ANCHO_RAMPA := 2.4
## Con la esquina suroeste recortada: ahí desemboca la rampa.
const REPISA: PackedVector2Array = [Vector2(61, 7.5), Vector2(71, 7.5), Vector2(72.5, 13.5), Vector2(64, 14),
		Vector2(61, 12)]
## La escalinata grande mide 6 m (el 75 % de los 8 m del primer diseño) y el muro que la separa de la galería, 2,64 m
## (el 66 % de 4 m): el eje queda en x = 86,64.
const ESCALINATA_X := Vector2(83.64, 89.64)
const ESCALINATA_EJE := 86.64
const PASAJE: PackedVector2Array = [Vector2(66.5, 31.5), Vector2(68.5, 40.5), Vector2(73.5, 48.5), Vector2(80.5, 51.5),
		Vector2(83.6, 52.6), Vector2(86.64, 52.6)]
## La escalinata grande, la galería y la salida se alargan un poco sobre sus vecinas: dos formas que solo compartieran
## el canto dejarían una pared invisible en la junta.
const ESCALINATA: PackedVector2Array = [Vector2(83.64, 51), Vector2(89.64, 51), Vector2(89.64, 18), Vector2(83.64, 18)]
const GALERIA: PackedVector2Array = [Vector2(76.5, 18), Vector2(81, 18), Vector2(81, 40.5), Vector2(76.5, 40.5)]
const BALCON_D3 := Vector2(78.75, 42.5)
const TERRAZA: PackedVector2Array = [Vector2(75.5, 18.5), Vector2(75.5, 9), Vector2(79.5, 5.5), Vector2(95.5, 5),
		Vector2(99.5, 9), Vector2(99.5, 16), Vector2(93.5, 18.5)]
const ANTESALA: PackedVector2Array = [Vector2(99, 13), Vector2(101.2, 18), Vector2(101.2, 27.5), Vector2(104.5, 27.5)]
const PLATAFORMA: PackedVector2Array = [Vector2(104, 20), Vector2(119.5, 20), Vector2(119.5, 34), Vector2(104, 34)]
const GALERIA_MAGOS: PackedVector2Array = [Vector2(104.5, 8.15), Vector2(119, 8.15), Vector2(119, 16.65), Vector2(104.5, 16.65)]
const SALIDA: PackedVector2Array = [Vector2(119, 25.5), Vector2(126, 25.5), Vector2(126, 29.5), Vector2(119, 29.5)]

## [id, forma, datos, ancho o radio, suelo]
const FORMAS := [
	[&"entrada", &"camino", CAMINO, ANCHO_CAMINO, &"piedra"],
	[&"atrio", &"claro", ATRIO, 6.0, &"losas"],
	[&"paso_patio", &"camino", PASO_PATIO, 4.5, &"piedra"],
	[&"patio", &"poligono", PATIO_RAICES, 0.0, &"losas"],
	[&"bajada", &"camino", BAJADA, 2.8, &"musgo"],
	[&"hornacina", &"claro", HORNACINA, RADIO_HORNACINA, &"losas"],
	[&"escalinata_1", &"camino", ESCALINATA_1, 4.0, &"piedra"],
	[&"plaza", &"claro", PLAZA, 8.0, &"losas"],
	[&"cornisa", &"camino", CORNISA, 2.6, &"musgo"],
	[&"balcon_raices", &"claro", BALCON_RAICES, 2.6, &"musgo"],
	[&"paso_arquero", &"camino", PASO_ARQUERO, 4.0, &"piedra"],
	[&"patio_arquero", &"poligono", PATIO_ARQUERO, 0.0, &"losas"],
	[&"rampa", &"camino", RAMPA, ANCHO_RAMPA, &"piedra"],
	[&"repisa", &"poligono", REPISA, 0.0, &"losas"],
	[&"pasaje", &"camino", PASAJE, 4.0, &"piedra"],
	[&"escalinata", &"poligono", ESCALINATA, 0.0, &"piedra"],
	[&"galeria", &"poligono", GALERIA, 0.0, &"losas"],
	[&"d3", &"claro", BALCON_D3, 2.6, &"losas"],
	[&"terraza", &"poligono", TERRAZA, 0.0, &"losas"],
	[&"antesala", &"camino", ANTESALA, 3.5, &"losas"],
	[&"plataforma", &"poligono", PLATAFORMA, 0.0, &"losas"],
	[&"galeria_magos", &"poligono", GALERIA_MAGOS, 0.0, &"losas"],
	[&"salida", &"poligono", SALIDA, 0.0, &"piedra"],
]
## Las que tienen pendiente: donde se solapan con una llana, mandan ellas.
const PENDIENTES: Array[StringName] = [&"bajada", &"escalinata_1", &"rampa", &"escalinata"]
const D3_HASTA_X := 81.0  ## el balcón D3 no se mete en el muro de contención

# --- Foso -------------------------------------------------------------------------------------------

const FOSO := Rect2(104, 16.65, 15.5, 3.35)  ## sin suelo: al caer actúa el rescate del caballero
const SALA_FOSO := Rect2(104, 8, 15.5, 26)  ## dentro, la cámara se ve de lejos y no se puede acercar
const MARGEN_SEGURO := 1.0  ## m: más cerca del foso no se guarda el «último suelo seguro»
## La escena y el combate del foso (t2-sala-foso): K al borde, M1–M4 a 1 m del filo de enfrente, la línea que lanza la
## cinemática (x, y de z a z), dónde se para a mirar el caballero y qué rectángulo enmarca la cámara.
const FOSO_K := Vector2(111, 21.5)
const FOSO_MAGOS: PackedVector2Array = [Vector2(106.5, 15.7), Vector2(109.5, 15.7), Vector2(112.5, 15.7),
		Vector2(115.5, 15.7)]
const FOSO_TRIGGER_X := 105.5
const FOSO_TRIGGER_Z := Vector2(21, 33.5)
const FOSO_PARADA := Vector2(107, 27.5)
const FOSO_ENCUADRE := Rect2(104, 6, 15.5, 19)

# --- Muros y objetos (greybox) ----------------------------------------------------------------------

const ALTO_MURO_ALTO := 2.5
## Muros de la puerta del atrio y arco ciclópeo (todos en z = 54,5; ancho 1,4).
const MUROS_ATRIO := [[5.5, 9.2], [15.8, 19.5]]  ## x de cada tramo de muro
const Z_PUERTA_ATRIO := 54.5
## Con qué piezas del kit drazgo se levantan: [pieza, nombre del nodo, x del centro]. El arco deja 4 m de paso.
const PIEZAS_ATRIO := [[&"muro_alto_4", "MuroAtrio0", 7.5], [&"arco", "Arco", 12.5], [&"muro_roto", "MuroAtrio1", 17.5]]
## Sala del foso: [de, a, Y de la cara alta]. El del norte es alto; los demás, 1 m sobre su suelo.
const MUROS_FOSO := [
	[Vector2(103.05, 7.45), Vector2(120.45, 7.45), 11.5],
	[Vector2(120, 7.9), Vector2(120, 18.35), 10.0],
	[Vector2(120, 18.35), Vector2(120, 25.5), 9.5],
	[Vector2(120, 29.5), Vector2(120, 34.15), 9.5],
	[Vector2(120.45, 34.6), Vector2(103.05, 34.6), 9.5],
	[Vector2(103.5, 34.15), Vector2(103.5, 29.4), 9.5],
	[Vector2(103.5, 25.6), Vector2(103.5, 18.35), 9.5],
	[Vector2(103.5, 18.35), Vector2(103.5, 7.9), 10.0],
]
const ANCHO_MURO_FOSO := 0.9
const BASE_MURO_FOSO := 7.0
## Muro de contención entre la galería y la escalinata: su cara alta baja con los peldaños, «PRETIL» por encima de
## ellos (sin pasar de la galería), para que las flechas de los arqueros lleguen a toda la escalinata.
const MURO_RETEN_X := Vector2(81, 83.64)
const MURO_RETEN_Z := Vector2(19.5, 49.5)
const PRETIL := 0.6

const PILARES: PackedVector2Array = [Vector2(26.5, 42.5), Vector2(39.5, 51.5), Vector2(27.8, 16.8), Vector2(40.2, 16.8),
		Vector2(27.2, 29.6), Vector2(40.8, 29.6), Vector2(57.2, 20.6), Vector2(68.6, 29.4), Vector2(78, 8.5),
		Vector2(97, 8)]
const TAM_PILAR := Vector3(0.7, 2.4, 0.7)
const COLUMNAS: PackedVector2Array = [Vector2(107.5, 26), Vector2(115.5, 26.5)]  ## rotas: cobertura
const RADIO_COLUMNA := 0.8
const ARBOLES_SUELTOS: PackedVector2Array = [Vector2(18.2, 51.8), Vector2(32.5, 44.5)]
## Estatuas de Elanda E1–E5 (tarea t2-desvios-estatuas): [sitio, se puede observar, hacia dónde mira]. Cada una recibe
## al caballero: mira al punto por el que llega (el arco, la escalinata, la hornacina, lo alto y, E5, al otro lado del
## foso).
const ESTATUAS := [
	[Vector2(12.5, 44.5), true, Vector2(12.5, 54)], [Vector2(34, 22.5), true, Vector2(33.5, 31)],
	[Vector2(52.6, 54.4), true, Vector2(51, 57)], [Vector2(87.5, 8.5), true, Vector2(89, 18.5)],
	[Vector2(111.8, 9.45), false, Vector2(107, 27.5)],
]
const TONO_ESTATUAS := 0.85  ## piedra más oscura que la de la estatua de la demo
const HUELLA_ESTATUA := Vector3(1.1, 3.0, 1.1)  ## la caja de estatua_diosa.tscn
## Solo se desvanecen si de verdad tapan al caballero (con los 2,4 m de serie, se borraban al observarlas).
const HUECO_ESTATUAS := 1.2
## Vasijas del atrio, la hornacina, el balcón D3 y la repisa: [sitio, monedas que suelta].
const VASIJAS := [
	[Vector2(7.6, 50.8), 2], [Vector2(8.2, 45.2), 0], [Vector2(17.2, 44.6), 2],
	[Vector2(49, 59.5), 2], [Vector2(53.5, 58.8), 2], [Vector2(54.1, 56), 0],
	[Vector2(77, 41.3), 2], [Vector2(80.6, 41.4), 2],
	[Vector2(70.2, 8.6), 3], [Vector2(62.3, 8.4), 3], [Vector2(70.6, 11.4), 2],  # la repisa: recompensa de la cuesta
]
## Llamitas sueltas del balcón de las raíces y del balcón D3.
const LLAMITAS: PackedVector2Array = [Vector2(7.8, 22.8), Vector2(78.8, 43.4)]
const VALOR_LLAMITA := 1
const LUZ_LLAMITA := Vector2(6.0, 2.2)  ## alcance (m) y energía: como la del desvío del tramo 1
## Arbustos que tapan a medias la cornisa (sin colisión).
const ARBUSTOS: PackedVector2Array = [Vector2(25.3, 18.2), Vector2(23.8, 21)]
## El seto que tapa, desde el patio, el muro sur de la rampa y la repisa (y a los esqueletos de arriba): abetos que planta
## el bosque en la franja entre la rampa y el patio, de oeste a este y en una fila (la franja mide poco más de un metro: ningún tronco a menos de 0,25 m de lo pisable).
const SETO_REPISA: PackedVector2Array = [Vector2(60.4, 17.55), Vector2(61.5, 17.55), Vector2(62.6, 17.55), Vector2(63.5, 17.55),
		Vector2(72.0, 17.2), Vector2(73.2, 16.2), Vector2(71.6, 19.0), Vector2(73.6, 18.4),
		# El hueco entre la terraza (+8,5) y la repisa (+5,5): una pared de abetos que tapa la repisa a quien llega por arriba.
		Vector2(73.4, 7.6), Vector2(74.4, 8.6), Vector2(73.3, 9.6), Vector2(74.5, 10.6), Vector2(73.5, 11.6), Vector2(74.5, 12.6),
		Vector2(73.7, 13.6), Vector2(74.6, 14.6), Vector2(74.4, 16.0), Vector2(74.6, 17.4)]
## La columna que marca por dónde sigue el camino principal al salir de la plaza: se le hace claro como a los desvíos.
const SENAL_CAMINO := Vector2(40.2, 16.8)
## Claro del bosque delante de lo que se viene a ver en los desvíos: desde cada cosa hacia la cámara (sureste), ni un
## árbol a menos de CLARO_RADIO en CLARO_LARGO metros (tapa_desvio).
const CLARO_LARGO := 5.5
const CLARO_RADIO := 1.8
const CLARO_RADIO_ESTATUA := 2.8  ## son anchas (el ala) y altas
const POSTE := Vector2(50.5, 16.6)
const RELIEVE := [Vector2(74.5, 46.2), Vector2(80.5, 48.8)]
const PUERTA := [Vector2(119.5, 25.5), Vector2(119.5, 29.5)]
## El pasaje que lleva a la escalinata de los arqueros se ve despejado: ni un árbol a menos de CLARO_PASAJE_RADIO del
## tramo que va de cada punto del camino hacia la cámara, en CLARO_PASAJE_LARGO metros (tapa_pasaje).
const CLARO_PASAJE_LARGO := 4.5
const CLARO_PASAJE_RADIO := 1.6
## La flecha del presagio va de la repisa al poste: sin árboles en esa línea.
const LINEA_PRESAGIO: PackedVector2Array = [Vector2(66, 11), Vector2(50.5, 16.6)]
const ZONA_SIN_ARBOLES := Rect2(58, 12, 15, 7.5)  ## la rampa, entre el patio y la repisa

# --- Puntos ------------------------------------------------------------------------------------------

## Puestos de los arqueros de la galería (A1–A3), pegados al canto: desde más atrás, las flechas que bajan se clavan en
## el propio suelo de la galería. (Los arqueros llegan con «t2-arqueros».)
const PUESTOS_ARQUEROS: PackedVector2Array = [Vector2(80.6, 37), Vector2(80.6, 30.5), Vector2(80.6, 24)]

const BEATS := {
	&"T2_B01": Vector2(12.2, 61), &"T2_B02": Vector2(12.5, 44.5), &"T2_B03": Vector2(34, 47),
	&"T2_B04": Vector2(51, 57), &"T2_B05": Vector2(33.3, 36), &"T2_B06": Vector2(34, 23),
	&"T2_B07": Vector2(8.5, 22.5), &"T2_B08": Vector2(46, 14.5), &"T2_B09": Vector2(62, 25.5),
	&"T2_B10": Vector2(77.5, 50.5), &"T2_B11": Vector2(86.64, 47.5), &"T2_B12": Vector2(86.64, 34),
	&"T2_B13": Vector2(78.75, 33), &"T2_B14": Vector2(87.5, 8.5), &"T2_B15": Vector2(101.2, 23),
	&"T2_B16": Vector2(105.5, 31.5), &"T2_B17": Vector2(111, 21.5), &"T2_B18": Vector2(112.5, 15.7),
	&"T2_B19": Vector2(113, 24), &"T2_B20": Vector2(119.5, 27.5),
}
## [nombre, sitio, orden, hacia dónde mira el caballero al reaparecer]
const CHECKPOINTS := [
	[&"CP3", Vector2(33.5, 32.5), 4, Vector2(0, -1)],
	[&"CP4", Vector2(82, 51.7), 5, Vector2(1, 0)],
	[&"CP5", Vector2(101.2, 23), 6, Vector2(0, 1)],
]
const RADIO_CHECKPOINT := 3.0
## La línea donde sale «Continuará…» (⑳), tras la puerta.
const FIN_A := Vector2(122, 25.5)
const FIN_B := Vector2(122, 29.5)

# --- Combates del patio y de la plaza (t2-emboscada) ------------------------------------------------

## ③ Patio de las raíces: P1 con escudo, de pie, mirando a la entrada; P2 sin escudo, dormido.
const PATIO_P1 := Vector2(37, 45.5)
const PATIO_P1_MIRA := Vector2(24, 46.5)
const PATIO_P2 := Vector2(30.5, 50.5)
const PATIO_CENTRO := Vector2(33, 46)  ## ancla de la correa de los del patio
## ⑥ Plaza: F1 con escudo; F2 y F3 sin escudo, dormidos en las hornacinas; F4, sin escudo, sale a la espalda.
const PLAZA_F1 := Vector2(34, 16)
const PLAZA_F2 := Vector2(27, 25.5)
const PLAZA_F3 := Vector2(41, 25.5)
const PLAZA_RUTA_F1: PackedVector2Array = [Vector2(34, 16), Vector2(30.2, 20.2), Vector2(32.5, 26)]
## El trigger de un solo uso: la línea z = 27, de x = 28 a x = 40.
const PLAZA_TRIGGER_Z := 27.0
const PLAZA_TRIGGER_X := Vector2(28, 40)
## Puestos de F4 (junto a los pilares sur, 1,4 m hacia dentro: los pilares caen fuera del claro y allí no hay zona).
const PLAZA_F4: PackedVector2Array = [Vector2(28.8, 28.0), Vector2(39.2, 28.0)]

# --- Arqueros (t2-arqueros) -------------------------------------------------------------------------

## ⑧ Presagio: trigger de un solo uso en la banda de 1,5 m al este de la línea x = 46, de z = 12,5 a z = 16,5.
const PRESAGIO_TRIGGER_X := 46.0
const PRESAGIO_TRIGGER_Z := Vector2(12.5, 16.5)
## ⑨ A0 en la repisa (mira hacia el patio) y S1 en el patio.
## Desde aquí sale la flecha del presagio (sin nadie visible); los dos esqueletos de la repisa esperan arriba de la rampa.
const PRESAGIO_ORIGEN := Vector2(66, 11)
const REPISA_E1 := Vector2(67.5, 9.5)
const REPISA_E2 := Vector2(65.5, 12.3)
const REPISA_MIRA := Vector2(55, 18)
const PATIO_S1 := Vector2(62, 25.5)
const PATIO_S1_MIRA := Vector2(57, 17)
## ⑪ Umbral de la escalinata: la banda de 1,5 m al norte de la línea z = 47,5, de x = 83,64 a x = 89,64.
const SALVA_TRIGGER_Z := 47.5
const SALVA_TRIGGER_X := ESCALINATA_X
## ⑫ G1 espera arriba y baja por el centro al cruzar la línea z = 34 (misma banda y mismo ancho).
const ESCALINATA_G1 := Vector2(86.64, 21.5)
const ESCALINATA_RUTA_G1: PackedVector2Array = [Vector2(86.64, 21.5), Vector2(86.64, 29)]
const ESCALINATA_TRIGGER_Z := 34.0
const ESCALINATA_CENTRO := Vector2(86.64, 34)  ## ancla de la correa de G1
## ⑬ G2, sin escudo, en la galería, mirando al norte.
const GALERIA_G2 := Vector2(78.5, 27.2)
const GALERIA_G2_MIRA := Vector2(78.5, 20)
## ⑬ Al entrar en la galería, A1–A3 (en este orden) se reagrupan en una línea de cara al norte, de lado a lado del pasillo.
const GALERIA_LINEA: PackedVector2Array = [Vector2(80.2, 36), Vector2(78.75, 36), Vector2(77.3, 36)]
const GALERIA_LINEA_MIRA := Vector2(78.75, 20)
## Un esqueleto con escudo se alza en la galería, a unos metros detrás del caballero, cuando se acerca a la línea.
const GALERIA_G3_X := 78.75
const GALERIA_G3_Z_MIN := 21.0


# --- Consultas ---------------------------------------------------------------------------------------

## Distancia con signo a una forma: > 0 dentro.
static func distancia_forma(f: Array, p: Vector2) -> float:
	var d := 0.0
	match f[1]:
		&"camino":
			d = float(f[3]) * 0.5 - Geometria.distancia_polilinea(p, f[2])
		&"claro":
			d = float(f[3]) - p.distance_to(f[2])
		_:
			d = Geometria.distancia_poligono(p, f[2])
	return minf(d, D3_HASTA_X - p.x) if f[0] == &"d3" else d


## El rectángulo que encierra una forma.
static func caja_forma(f: Array) -> Rect2:
	if f[1] == &"claro":
		return Rect2(f[2] as Vector2, Vector2.ZERO).grow(float(f[3]))
	var pts: PackedVector2Array = f[2]
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r.grow(float(f[3]) * 0.5)


static func transitable(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		s = maxf(s, distancia_forma(f, p))
	return s


## La forma que manda en un punto: si está dentro de una con pendiente, esa; si no, la que más dentro lo tiene (o la
## que más cerca le pasa).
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


## La altura del suelo pisable (junto al borde, la de la forma más cercana).
static func altura(p: Vector2) -> float:
	return altura_forma(forma_en(p)[0], p)


static func altura_forma(id: StringName, p: Vector2) -> float:
	match id:
		&"entrada", &"atrio", &"paso_patio", &"patio":
			return 0.5
		&"bajada":
			# De +0,5 (el patio) a −0,5 (la hornacina), según lo cerca que se esté de cada uno.
			var a := maxf(-Geometria.distancia_poligono(p, PATIO_RAICES), 0.0)
			var b := maxf(p.distance_to(HORNACINA) - RADIO_HORNACINA, 0.0)
			return 0.5 - a / maxf(a + b, 0.001)
		&"hornacina":
			return -0.5
		&"escalinata_1":
			return 0.5 + 2.0 * clampf((40.0 - p.y) / 7.5, 0.0, 1.0)
		&"rampa":
			return altura_rampa(p)
		&"repisa":
			return 5.5
		&"escalinata":
			return altura_escalinata(p.y)
		&"galeria", &"d3", &"terraza", &"antesala", &"plataforma", &"salida":
			return 8.5
		&"galeria_magos":
			return 9.0
	return 2.5  # plaza, cornisa y balcón, paso y patio del arquero, pasaje


## Lo más alto que llega una forma (hasta dónde puede levantar ladera).
static func techo(id: StringName) -> float:
	match id:
		&"entrada", &"atrio", &"paso_patio", &"patio", &"bajada", &"hornacina":
			return 0.5
		&"repisa":
			return 5.5
		&"escalinata", &"galeria", &"d3", &"terraza", &"antesala", &"plataforma", &"salida":
			return 8.5
		&"galeria_magos":
			return 9.0
	return 2.5  # (la rampa levanta ladera como si fuera llana abajo)


static func altura_escalinata(z: float) -> float:
	return clampf(2.5 + 6.0 * (50.5 - z) / 32.0, 2.5, 8.5)


## La cara alta del muro de contención en «z».
static func alto_muro_reten(z: float) -> float:
	return minf(altura_escalinata(z) + PRETIL, 8.5)


# La rampa sube según lo que se ha andado desde el patio por dentro de ella (el camino más corto, que se ciñe a las
# esquinas de dentro): así es continua en los codos y la pendiente es la misma en todas partes.
static func altura_rampa(p: Vector2) -> float:
	if Geometry2D.is_point_in_polygon(p, PATIO_ARQUERO):
		return 2.5
	if Geometry2D.is_point_in_polygon(p, REPISA):
		return 5.5
	return 2.5 + 3.0 * clampf(recorrido_rampa(p) / largo_rampa(), 0.0, 1.0)


## Metros desde el patio hasta «p» por dentro de la rampa.
static func recorrido_rampa(p: Vector2) -> float:
	var q := p
	var d := Geometria.distancia_polilinea(p, RAMPA)
	var medio := ANCHO_RAMPA * 0.5
	if d > medio:  # fuera: el punto del borde más cercano
		var eje := _mas_cercano(RAMPA, p, false)
		q = eje + (p - eje).limit_length(medio)
	var esquinas := _esquinas_rampa()
	var recorridos := PackedFloat32Array()
	for i in esquinas.size():
		recorridos.append(_recorrido_hasta(esquinas[i], esquinas, recorridos))
	return _recorrido_hasta(q, esquinas, recorridos)


## Metros desde el patio hasta la repisa por la rampa.
static func largo_rampa() -> float:
	var esquinas := _esquinas_rampa()
	var recorridos := PackedFloat32Array()
	var mejor := INF
	for i in esquinas.size():
		recorridos.append(_recorrido_hasta(esquinas[i], esquinas, recorridos))
		for llegada in _entradas(REPISA, RAMPA.size() - 2, esquinas[i]):
			if _a_la_vista(esquinas[i], llegada):
				mejor = minf(mejor, recorridos[i] + esquinas[i].distance_to(llegada))
	return mejor


static func _recorrido_hasta(p: Vector2, esquinas: PackedVector2Array, recorridos: PackedFloat32Array) -> float:
	var mejor := INF
	for salida in _entradas(PATIO_ARQUERO, 0, p):
		if p.distance_to(salida) < mejor and _a_la_vista(p, salida):
			mejor = p.distance_to(salida)
	for i in recorridos.size():
		var d := recorridos[i] + p.distance_to(esquinas[i])
		if d < mejor and _a_la_vista(p, esquinas[i]):
			mejor = d
	return mejor


# Por dónde se puede pasar de la rampa a un rellano (su polígono) desde «p»: el punto más cercano del canto y los dos
# donde los bordes del tramo «n» de la rampa lo cruzan (si el más cercano queda fuera de la rampa, es uno de ellos).
static func _entradas(rellano: PackedVector2Array, n: int, p: Vector2) -> PackedVector2Array:
	var res := PackedVector2Array([_mas_cercano(rellano, p, true)])
	var a := RAMPA[n]
	var b := RAMPA[n + 1]
	var lado := (b - a).orthogonal().normalized() * ANCHO_RAMPA * 0.499
	for borde: Vector2 in [lado, -lado]:
		for i in rellano.size():
			var corte: Variant = Geometry2D.segment_intersects_segment(a + borde, b + borde, rellano[i],
					rellano[(i + 1) % rellano.size()])
			if corte != null:
				res.append(corte as Vector2)
	return res


# Las esquinas de dentro de cada codo (un pelo metidas en la rampa).
static func _esquinas_rampa() -> PackedVector2Array:
	var res := PackedVector2Array()
	for i in range(1, RAMPA.size() - 1):
		var u := (RAMPA[i] - RAMPA[i - 1]).normalized()
		var v := (RAMPA[i + 1] - RAMPA[i]).normalized()
		var mitad := absf(u.angle_to(v)) * 0.5
		res.append(RAMPA[i] + (v - u).normalized() * (ANCHO_RAMPA * 0.499 / cos(mitad)))
	return res


static func _a_la_vista(a: Vector2, b: Vector2) -> bool:
	var pasos := ceili(a.distance_to(b) / 0.1)
	for i in range(1, pasos):
		var p := a.lerp(b, float(i) / pasos)
		if Geometria.distancia_polilinea(p, RAMPA) > ANCHO_RAMPA * 0.5 + 0.002 \
				and Geometria.distancia_poligono(p, PATIO_ARQUERO) < -0.02 and Geometria.distancia_poligono(p, REPISA) < -0.02:
			return false
	return true


static func _mas_cercano(linea: PackedVector2Array, p: Vector2, cerrada: bool) -> Vector2:
	var mejor := linea[0]
	for i in linea.size() - (0 if cerrada else 1):
		var q := Geometry2D.get_closest_point_to_segment(p, linea[i], linea[(i + 1) % linea.size()])
		if q.distance_to(p) < mejor.distance_to(p):
			mejor = q
	return mejor


## Distancia con signo al foso: > 0 dentro.
static func en_foso(p: Vector2) -> float:
	var d := (p - FOSO.get_center()).abs() - FOSO.size * 0.5
	return -maxf(d.x, d.y) if maxf(d.x, d.y) < 0.0 else -d.max(Vector2.ZERO).length()


static func losas(p: Vector2) -> float:
	var s := -INF
	for f: Array in FORMAS:
		if f[4] == &"losas":
			s = maxf(s, distancia_forma(f, p))
	return s


## Qué se pisa: piedra en losas y peldaños; en el musgo y fuera, tierra.
static func suelo_en(p: Vector2) -> StringName:
	var mejor := 0.0
	var suelo := &"tierra"
	for f: Array in FORMAS:
		var d := distancia_forma(f, p)
		if d > mejor:
			mejor = d
			suelo = &"tierra" if f[4] == &"musgo" else &"piedra"
	return suelo


## Zonas de enemigos (tutorial_02_prompt.md §3).
static func zona_en(p: Vector2) -> StringName:
	const ZONAS := {&"patio": &"t2_patio", &"plaza": &"t2_plaza", &"patio_arquero": &"t2_arquero",
			&"rampa": &"t2_arquero", &"repisa": &"t2_arquero", &"escalinata": &"t2_escalinata",
			&"galeria": &"t2_escalinata", &"d3": &"t2_escalinata", &"plataforma": &"t2_foso",
			&"galeria_magos": &"t2_foso"}
	for f: Array in FORMAS:
		if ZONAS.has(f[0]) and distancia_forma(f, p) > 0.0:
			return ZONAS[f[0]]
	return &""


## ¿Puede haber un árbol aquí? (ni en el foso, ni en los muros, ni en los pasillos que han de quedar libres)
static func admite_arbol(p: Vector2) -> bool:
	if en_foso(p) > -1.0 or ZONA_SIN_ARBOLES.has_point(p):
		return false
	if Geometria.distancia_polilinea(p, LINEA_PRESAGIO) < 1.4:
		return false
	for muro: Array in MUROS_FOSO:
		if Geometria.distancia_segmento(p, muro[0], muro[1]) < ANCHO_MURO_FOSO * 0.5 + 0.6:
			return false
	if p.x > MURO_RETEN_X.x - 0.6 and p.x < MURO_RETEN_X.y + 0.6 and p.y > MURO_RETEN_Z.x and p.y < MURO_RETEN_Z.y + 0.6:
		return false
	if absf(p.y - Z_PUERTA_ATRIO) < 1.5 and p.x > MUROS_ATRIO[0][0] - 0.6 and p.x < float(MUROS_ATRIO[1][1]) + 0.6:
		return false
	return Geometria.distancia_segmento(p, RELIEVE[0], RELIEVE[1]) > 1.0


## ¿Un árbol en p taparía el pasaje hacia la escalinata? Se mira desde el final del patio del arquero hasta el pie.
static func tapa_pasaje(p: Vector2) -> bool:
	var hacia_camara := Vector2.ONE.normalized() * CLARO_PASAJE_LARGO
	for i in range(1, PASAJE.size() - 1):
		var pasos := ceili(PASAJE[i].distance_to(PASAJE[i + 1]))
		for k in pasos + 1:
			var q := PASAJE[i].lerp(PASAJE[i + 1], float(k) / pasos)
			if Geometria.distancia_segmento(p, q, q + hacia_camara) < CLARO_PASAJE_RADIO:
				return true
	return false


## ¿Un árbol en p se pondría entre la cámara y algo de los desvíos?
static func tapa_desvio(p: Vector2) -> bool:
	var sitios := Array(LLAMITAS) + Array(ARBUSTOS) + [SENAL_CAMINO]
	var hacia_camara := Vector2.ONE.normalized() * CLARO_LARGO
	for e: Array in ESTATUAS:
		if Geometria.distancia_segmento(p, e[0], e[0] + hacia_camara) < CLARO_RADIO_ESTATUA:
			return true
	for v: Array in VASIJAS:
		sitios.append(v[0])
	for q: Vector2 in sitios:
		if Geometria.distancia_segmento(p, q, q + hacia_camara) < CLARO_RADIO:
			return true
	return false
