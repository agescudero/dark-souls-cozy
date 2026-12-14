class_name MapaRuinas
extends RefCounted
## Datos puros del tramo 2 del tutorial, «El santuario de Elanda» (docs/niveles/tutorial_02_prompt.md y su JSON), en sus
## coordenadas LOCALES: metros, X = este, Z = sur. Mundo = local + DESPLAZAMIENTO.
##
## De momento (tarea t2-mundo-continuo) solo está el camino de entrada, para comprobar la costura con el tramo 1: empieza
## en (12, 65,5), que es el derrumbe (86, 10) del mundo.

const DESPLAZAMIENTO := Vector3(74.0, 0.0, -55.5)
## Lo dibujado y su margen de bosque. «t2-greybox» lo ampliará al santuario entero (0, 0, 125, 63).
const MAPA := Rect2(2, 40, 22, 27)
const MARGEN := 15.0

const CAMINO: PackedVector2Array = [Vector2(12, 65.5), Vector2(12.2, 59), Vector2(12.5, 54)]
const ANCHO_CAMINO := 4.0
const ALTURA := 0.5  ## la de las ruinas del vado (tramo 1): se entra sin escalón

## Provisional: la línea donde sale «Continuará…», al final del camino. Irá a ⑳: (122, 25,5) – (122, 29,5).
const FIN_A := Vector2(10, 55)
const FIN_B := Vector2(15, 55)


static func transitable(p: Vector2) -> float:
	return ANCHO_CAMINO * 0.5 - Geometria.distancia_polilinea(p, CAMINO)


## Con el mismo fundido al bosque que la meseta de las ruinas (MapaTutorial.altura).
static func altura(p: Vector2) -> float:
	var m := transitable(p)
	return ALTURA * smoothstep(-0.4, 0.2, m) if m > -0.4 else 0.0
