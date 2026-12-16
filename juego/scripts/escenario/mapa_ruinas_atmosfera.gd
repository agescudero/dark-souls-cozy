class_name MapaRuinasAtmosfera
extends RefCounted
## Datos de la atmósfera y la vegetación del santuario (tarea t2-atmosfera): solo datos, en coordenadas locales de
## TramoRuinas (x, z), como MapaRuinas. Los usan AtmosferaRuinas, VegetacionRuinas y DecoradoRuinas.

# --- Luz -----------------------------------------------------------------------------------------------

## Haces de luna: [centro, radio en el suelo]. Sin sombra.
const HACES := [[Vector2(12.5, 44.5), 2.2], [Vector2(34, 22.5), 3.5], [Vector2(51, 57), 1.8], [Vector2(87.5, 8.5), 2.4],
		[Vector2(111, 21.5), 2.4]]
## Antorchas y braseros: [nombre, sitio, tipo, altura de la luz, energía, alcance en m, con sombra].
const FUEGOS := [
	["Antorcha1", Vector2(23.5, 43.5), &"antorcha", 1.45, 1.2, 5.0, false],
	["Antorcha2", Vector2(34, 13.8), &"antorcha", 1.45, 1.2, 5.0, false],
	["Brasero1", Vector2(69.5, 9), &"brasero", 1.3, 1.8, 7.0, false],
	["Brasero2", Vector2(85.5, 17.5), &"brasero", 1.3, 1.8, 7.0, true],
	["Brasero3", Vector2(92.5, 17.5), &"brasero", 1.3, 1.8, 7.0, true],
	["Brasero4", Vector2(105.5, 9.65), &"brasero", 1.3, 1.8, 7.0, false],
	["Brasero5", Vector2(118.2, 9.65), &"brasero", 1.3, 1.8, 7.0, false],
]
## El fogonazo de presagio: fuera de las cajas de SombraFoso, baña el muro oeste del foso y la antesala.
const FOGONAZO := Vector3(98.0, 13.0, 14.0)
const COLORES_FOGONAZO: Array[Color] = [Color("ff8a33"), Color("9a6bff")]
## Densidad de la niebla volumétrica según la altura del caballero: (Y, densidad) abajo y arriba.
const NIEBLA_ABAJO := Vector2(0.5, 0.012)
const NIEBLA_ARRIBA := Vector2(8.5, 0.006)

# --- Partículas y nieblas locales ----------------------------------------------------------------------

## Nubes de luciérnagas: [centro, cuántas].
const LUCIERNAGAS := [[Vector2(14, 50.5), 14], [Vector2(53.5, 15.5), 14], [Vector2(44.5, 54), 12], [Vector2(71.5, 43.5), 12],
		[Vector2(82, 12), 12]]
## Rastro por el camino principal: sale del noreste de la plaza, junto a la columna, hacia el patio del arquero. El
## desvío de la cornisa (D2) no lleva ninguna: se encuentra mirando.
const RASTRO: PackedVector2Array = [Vector2(36.4, 20.6), Vector2(39.2, 18.4), Vector2(42.6, 16.2), Vector2(46, 14.6), Vector2(49.8, 14.7)]
## Y el del pasaje, que lleva hasta el pie de la escalinata de los arqueros.
const RASTRO_ESCALINATA: PackedVector2Array = [Vector2(69, 41.6), Vector2(71.3, 45.2), Vector2(73.8, 48.4),
		Vector2(77, 50), Vector2(80.3, 51.3), Vector2(84, 52.2)]
## El enjambre pequeño del balcón D3.
const ENJAMBRE_D3 := Vector2(78.8, 42.5)
const HORNACINA := Vector2(51, 57)
const NIEBLA_HORNACINA := Vector3(3.6, 0.8, 3.6)  ## diámetro, alto, diámetro
## Cuánto queda la cara alta de la niebla del foso por debajo de su borde bajo, y hasta dónde baja.
const NIEBLA_FOSO_ALTO := Vector2(8.0, -4.0)
## Tapa negra dentro del foso: la volumétrica sola, con cámara ortográfica, deja ver las paredes hasta abajo.
const TAPA_FOSO := 6.6
## Brasas que suben en la antesala: de (99, 13) a (104,5, 27,5).
const BRASAS_ANTESALA := Rect2(99, 13, 5.5, 14.5)

# --- Sonido --------------------------------------------------------------------------------------------

## Emisores sin sonido todavía (AudioStreamPlayer3D con stream nulo): [nombre, sitio, altura sobre el suelo].
const EMISORES_MUDOS := [
	["GoteoHornacina", Vector2(51, 57), 1.5], ["ConjuroMago", Vector2(109.5, 15.7), 1.0],
	["ConjuroTriple", Vector2(109.5, 15.7), 1.0], ["ArcoTensa", Vector2(80.6, 30.5), 1.0],
	["SalvaFlechas", Vector2(80.6, 30.5), 1.0], ["FlechaEnMadera", Vector2(50.5, 16.6), 1.2],
	["LosaPuerta", Vector2(119.3, 27.5), 1.0],
]
const VIENTO := Vector2(87.5, 12.5)
## Explosiones del presagio: [nombre, sitio, dB sobre el evento, distancia máxima en m].
const EXPLOSIONES := [["ExplosionesLejanas", Vector2(111.8, 12.65), -2.0, 60.0], ["ExplosionesCercanas", Vector2(101.2, 23), 2.0, 24.0]]

# --- Vegetación ----------------------------------------------------------------------------------------

## Raíces: [radio al nacer, línea quebrada de puntos 3D (x, altura, z)]; se afinan hasta la punta. Caen por las caras
## sur o este, que son las que ve la cámara.
const RAICES := [
	# Sobre el arco: bajan de la clave por los dos lados.
	[0.26, [Vector3(12.9, 6.5, 54.3), Vector3(13.6, 5.9, 54.9), Vector3(14.4, 5.0, 55.08), Vector3(15.0, 3.8, 55.1),
			Vector3(15.35, 2.5, 55.14), Vector3(15.55, 1.4, 55.2), Vector3(15.8, 0.5, 55.7)]],
	[0.17, [Vector3(14.2, 5.2, 55.05), Vector3(14.35, 4.2, 55.1), Vector3(14.3, 3.4, 55.06), Vector3(14.55, 2.7, 55.1)]],
	[0.23, [Vector3(11.8, 6.4, 54.35), Vector3(10.9, 5.5, 54.95), Vector3(10.2, 4.3, 55.08), Vector3(9.7, 3.1, 55.12),
			Vector3(9.45, 1.8, 55.16), Vector3(9.2, 0.5, 55.6)]],
	[0.14, [Vector3(10.6, 5.0, 55.05), Vector3(10.75, 4.1, 55.1), Vector3(10.6, 3.5, 55.08)]],
	# Sobre el muro oeste del atrio.
	[0.22, [Vector3(6.4, 3.25, 53.6), Vector3(6.7, 3.2, 54.5), Vector3(6.9, 2.95, 55.08), Vector3(6.7, 2.0, 55.12),
			Vector3(7.1, 1.1, 55.16), Vector3(7.0, 0.5, 55.75)]],
	[0.15, [Vector3(8.4, 3.18, 54.3), Vector3(8.55, 2.9, 55.08), Vector3(8.35, 2.1, 55.1), Vector3(8.6, 1.55, 55.12)]],
	# Sobre el muro roto, desde el árbol.
	[0.27, [Vector3(18.1, 1.0, 52.1), Vector3(17.5, 1.9, 53.4), Vector3(17.0, 2.5, 54.1), Vector3(16.6, 2.75, 54.7),
			Vector3(16.3, 2.1, 55.12), Vector3(16.5, 1.2, 55.16), Vector3(16.2, 0.5, 55.8)]],
	# Sobre el muro norte del foso.
	[0.22, [Vector3(108.0, 11.55, 7.0), Vector3(108.3, 11.5, 7.95), Vector3(108.5, 10.5, 8.02), Vector3(108.2, 9.2, 8.1)]],
	[0.2, [Vector3(115.6, 11.55, 7.0), Vector3(115.3, 11.5, 7.95), Vector3(115.0, 10.3, 8.02), Vector3(115.4, 9.2, 8.1)]],
]

## Matas sobre la coronación rota del muro de contención: [z, ancho en z, hojas]. Su altura la da el muro.
const MATAS_RETEN := [[21.5, 2.2, 70], [25.0, 1.6, 55], [29.5, 2.4, 80], [32.5, 1.4, 45], [37.5, 2.6, 85], [41.0, 1.5, 50],
		[45.5, 2.2, 70], [48.3, 1.4, 45]]
## Hiedra: matas pegadas a una cara. [centro 3D, ancho X, alto, fondo Z, cuántas hojas].
const HIEDRA := [
	[Vector3(6.3, 2.4, 55.02), 1.5, 1.6, 0.2, 90], [Vector3(8.7, 1.6, 55.02), 1.2, 2.0, 0.2, 72],
	[Vector3(7.4, 3.12, 54.6), 2.6, 0.2, 0.9, 75], [Vector3(9.75, 1.5, 55.04), 0.8, 1.7, 0.2, 46],
	[Vector3(15.15, 3.4, 55.04), 0.9, 2.4, 0.2, 66], [Vector3(16.3, 2.1, 55.02), 1.3, 1.4, 0.2, 62],
	[Vector3(18.7, 1.0, 55.02), 1.5, 0.8, 0.22, 50], [Vector3(11.6, 6.65, 54.6), 2.2, 0.9, 0.7, 56],
	# Muro de contención (cara este).
	[Vector3(83.7, 7.7, 22.5), 0.2, 1.4, 2.6, 70], [Vector3(83.7, 6.6, 30.5), 0.2, 1.5, 2.4, 66],
	[Vector3(83.7, 4.9, 39.0), 0.2, 1.4, 2.6, 66], [Vector3(83.7, 3.3, 46.5), 0.2, 1.0, 2.2, 48],
	# Muro norte del foso (cara sur).
	[Vector3(105.6, 10.4, 7.98), 2.0, 1.8, 0.2, 70], [Vector3(112.0, 10.7, 7.98), 2.4, 1.3, 0.2, 64],
	[Vector3(118.3, 10.2, 7.98), 2.0, 2.0, 0.2, 68],
]
## Cada pilar lleva además su mata, al pie y por el lado de la cámara: [ancho, alto, fondo, hojas].
const HIEDRA_PILAR := [0.95, 1.3, 0.95, 30]

## Árboles que salen de entre las losas: [sitio, semilla]. Los mismos sitios que MapaRuinas.ARBOLES_SUELTOS; el tronco
## choca (lo pone DecoradoRuinas) y lo demás no.
const ARBOLES := [[Vector2(18.2, 51.8), 7], [Vector2(32.5, 44.5), 11]]
