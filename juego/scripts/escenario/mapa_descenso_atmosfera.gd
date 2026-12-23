class_name MapaDescensoAtmosfera
extends RefCounted
## Datos puros de la noche del tramo 5 (tarea t5-atmosfera; tutorial_05_prompt.md §6), en coordenadas locales del tramo.

# --- Luz ----------------------------------------------------------------------------------------------

## Haces de luna: [centro, radio]. El quinto del nivel, sobre el caído ocre, lo pone Ejercito.
const HACES := [[Vector2(8.5, 172), 2.4], [Vector2(36, 156), 2.2], [Vector2(46, 92), 4.0], [Vector2(78, 43), 2.0]]
const HAZ_SOMBRA := 2  ## el de la explanada del ejército: la única luz con sombra del tramo
const BRASEROS: PackedVector2Array = [Vector2(31.5, 127), Vector2(52.6, 59), Vector2(64.6, 9)]
const ALTO_BRASERO := 1.35  ## m sobre el suelo a los que está su luz
const ENERGIA_BRASERO := 1.8
const ALCANCE_BRASERO := 7.0
const AMBIENTE_ABAJO := 1.15  ## cuánto sube la luz ambiente en lo más bajo (1 = como arriba)

# --- Partículas y niebla ------------------------------------------------------------------------------

## [sitio, cuántas]
const LUCIERNAGAS := [[Vector2(33, 167), 14], [Vector2(62, 45), 14], [Vector2(62, 3), 18]]
const CHISPAS := 10  ## de la antorcha
const NIEBLA_VADO := Vector3(13, 1.1, 9)  ## ancho, alto y fondo de la niebla baja sobre el agua

# --- El suelo que dibuja la bajada ----------------------------------------------------------------

## Hacia dónde cae la ladera: el campo de los troncos baja al este y todo lo demás, al norte.
const CAMPO_AL_ESTE := Rect2(30, 107, 30, 24)
## Regueros secos: [de dónde arranca, m que baja].
const REGUEROS := [
	[Vector2(12, 177), 6.0], [Vector2(8, 176), 5.0], [Vector2(18, 173), 7.0], [Vector2(24, 172), 7.0], [Vector2(33, 168), 6.0],
	[Vector2(42, 155), 6.0], [Vector2(46.5, 154), 5.0], [Vector2(37, 127), 9.0], [Vector2(40, 122), 11.0], [Vector2(38, 117), 8.0],
	[Vector2(48, 126), 7.0], [Vector2(40, 101), 12.0], [Vector2(44, 103), 15.0], [Vector2(50, 102), 13.0], [Vector2(53.5, 99), 11.0],
	[Vector2(37.5, 96), 9.0], [Vector2(43, 77), 4.5], [Vector2(48.5, 76), 4.0], [Vector2(43, 63), 5.5], [Vector2(51, 63), 5.0],
	[Vector2(61, 49), 8.0], [Vector2(66, 46), 6.0], [Vector2(57, 32), 8.0], [Vector2(62, 31), 7.0], [Vector2(65, 29), 5.0],
	[Vector2(51, 30), 5.0], [Vector2(57, 12), 4.0], [Vector2(63, 12), 4.5],
]
## Raíces que cruzan a ras de suelo (planas: no son peldaños): [un extremo, el otro].
const RAICES := [
	[Vector2(5.5, 170), Vector2(11, 168.5)], [Vector2(15, 166.5), Vector2(19.5, 168)], [Vector2(36, 98), Vector2(42, 96)],
	[Vector2(55.5, 94), Vector2(50, 92.5)], [Vector2(36.5, 87), Vector2(41, 85.5)], [Vector2(54, 87), Vector2(49.5, 89)],
	[Vector2(37, 124), Vector2(41, 126)], [Vector2(56, 118), Vector2(51.5, 121)], [Vector2(54, 29), Vector2(59, 30.5)],
	[Vector2(65.5, 25), Vector2(61, 24)], [Vector2(40, 60), Vector2(44.5, 58)], [Vector2(55, 46), Vector2(59, 47.5)],
]
## Matas de hierba peinada ladera abajo por m²: en lo ancho, en el resto de lo pisable y en la ladera de al lado.
const HIERBA_ANCHA := 1.5
const HIERBA := 0.8
const HIERBA_LADERA := 1.0
## Las manchas de hierba se alargan cuesta abajo: cuánto se estira el ruido (a lo ancho, a lo largo) y desde qué valor hay.
const MANCHA_HIERBA := Vector2(0.5, 0.11)
const MANCHA_DESDE := 0.12
const FORMAS_ANCHAS: Array[StringName] = [&"claro", &"explanada", &"campo", &"rellano", &"orilla_sur", &"orilla_norte",
		&"zarzal", &"corrillo"]
## Piedrecillas que ruedan solas: cada cuánto (s), cuántas y cuánto recorren (m).
const PIEDRECILLAS_CADA := Vector2(4.0, 9.0)
const PIEDRECILLAS := Vector2i(3, 6)
const PIEDRECILLAS_M := 2.0


## Hacia dónde baja el suelo en «p».
static func ladera_abajo(p: Vector2) -> Vector2:
	return Vector2(1, 0) if CAMPO_AL_ESTE.has_point(p) else Vector2(0, -1)


# --- El poblado que se acerca ---------------------------------------------------------------------

## Cuatro hondonadas, cada vez más cerca, con más luces y más grandes: [mirador desde el que se ve, centro, radio (m), lo
## que se hunde (m), cuántas luces, m de cada punto, casas, chimeneas con humo].
const POBLADO := [
	[Vector2(19, 185.5), Vector2(18, 176.5), 1.3, 0.6, 5, 0.12, 0, 0],
	[Vector2(31, 113), Vector2(20, 100.5), 2.6, 0.6, 9, 0.18, 0, 0],
	[Vector2(52, 59), Vector2(49.5, 51), 3.4, 0.6, 15, 0.24, 3, 0],
	[Vector2(62, 1), Vector2(60.5, -7.5), 5.0, 2.0, 40, 0.30, 9, 3],
]
## Ámbar y naranja: nunca cerca del blanco (el azul, siempre corto).
const COLORES_POBLADO: Array[Color] = [Color(1.0, 0.45, 0.08), Color(0.9, 0.32, 0.05), Color(1.0, 0.55, 0.14)]
const CLARO_AL_FRENTE := 6.0  ## m hacia la cámara (sureste) sin árboles delante de una hondonada


## ¿Cae «p» en una hondonada o entre ella y la cámara? Ahí no crece nada que la tape.
static func en_hondonada(p: Vector2) -> bool:
	for h: Array in POBLADO:
		var rel: Vector2 = p - (h[1] as Vector2)
		var radio: float = h[2]
		var hacia := rel.dot(Vector2(1, 1).normalized())
		if rel.length() < radio + 1.5 or (hacia > 0.0 and hacia < radio + CLARO_AL_FRENTE and absf(rel.dot(Vector2(1, -1).normalized())) < radio + 1.0):
			return true
	return false


## Cuánto baja el terreno en «p» por las hondonadas.
static func hundido(p: Vector2) -> float:
	var m := 0.0
	for h: Array in POBLADO:
		var d := p.distance_to(h[1])
		var radio: float = h[2]
		m = maxf(m, float(h[3]) * smoothstep(0.0, 1.0, clampf((radio + 1.2 - d) / 1.8, 0.0, 1.0)))
	return m


# --- Sonido -------------------------------------------------------------------------------------------

## Los que suenan (hay sintético): [nombre, evento, sitio, m sobre el suelo, dB, alcance]. El oyente es la cámara, a
## unos 30 m del caballero: el alcance cuenta con ello.
const EMISORES := [
	["VientoEntrada", &"viento", Vector2(14, 178), 3.0, 0.0, 70.0],
	["VientoTerraplen", &"viento", Vector2(34, 122), 3.0, -2.0, 70.0],
	["VientoRellano", &"viento", Vector2(60, 30), 3.0, -2.0, 60.0],
	["GrillosArriba", &"grillos", Vector2(20, 168), 0.5, 0.0, 60.0],
	["GrillosExplanada", &"grillos", Vector2(46, 90), 0.5, -2.0, 60.0],
	["GrillosZarzal", &"grillos", Vector2(62, 40), 0.5, -2.0, 55.0],
	["GrillosPoblado", &"grillos", Vector2(62, 2), 0.5, 2.0, 55.0],
	["ArroyoAlto", &"arroyo", Vector2(27, 114), 0.2, -4.0, 50.0],
	["ArroyoVado", &"arroyo", Vector2(46, 68), 0.2, 0.0, 55.0],
	["ArroyoBajo", &"arroyo", Vector2(66, 70), 0.2, -4.0, 45.0],
]
## Los que aún no tienen grabación: con nombre y sin sonido (docs/niveles/tutorial_05_audio.md). [nombre, evento, sitio,
## m sobre el suelo, dB, alcance]. Los del poblado, cada uno más fuerte y desde más lejos.
const EMISORES_MUDOS := [
	["PobladoLejano1", &"poblado_lejano", Vector2(18, 176.5), 1.0, -12.0, 45.0],
	["PobladoLejano2", &"poblado_lejano", Vector2(20, 100.5), 1.0, -9.0, 55.0],
	["PobladoLejano3", &"poblado_lejano", Vector2(49.5, 51), 1.0, -6.0, 65.0],
	["PobladoLejano4", &"poblado_lejano", Vector2(60.5, -7.5), 1.0, -3.0, 80.0],
	["Perro", &"perro", Vector2(64, -5), 0.5, -6.0, 60.0],
	["PuertaPoblado", &"puerta_poblado", Vector2(57, -7), 1.0, -8.0, 50.0],
	["Voces", &"voces", Vector2(60.5, -8), 1.5, -6.0, 55.0],
]
