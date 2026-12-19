class_name PlanEscolta
extends RefCounted
## Las reglas puras de los escoltas del mago negro, L4 y L5 (tarea t3-ritual-fase1): dónde se colocan respecto a él y
## cuándo pelean. Las usa `EscoltaMago`.

const LATERAL := 1.4  ## m a cada lado del mago
const ADELANTE := 1.7  ## m por delante del mago, hacia el caballero
const RADIO_PELEA := 4.5  ## m del mago a los que el caballero hace pelear a sus escoltas


## Su puesto: «adelante» m del mago hacia el caballero y «lateral» m al costado. «lado» = +1 es el costado que el caballero
## ve a su izquierda (L4, el del oeste cuando mira al norte) y −1 el de su derecha (L5). Todo en el plano (x, z).
static func punto(mago: Vector2, caballero: Vector2, lado: float) -> Vector2:
	var f := caballero - mago
	f = Vector2(0.0, 1.0) if f.length() < 0.01 else f.normalized()
	var perp := Vector2(-f.y, f.x)
	return mago + f * ADELANTE + perp * LATERAL * lado


## ¿Pelean los escoltas? Solo si el caballero está a menos de `RADIO_PELEA` del mago.
static func pelea(mago: Vector2, caballero: Vector2) -> bool:
	return mago.distance_to(caballero) < RADIO_PELEA
