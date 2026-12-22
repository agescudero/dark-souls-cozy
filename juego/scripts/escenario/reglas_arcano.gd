class_name ReglasArcano
extends RefCounted
## Reglas puras de la vista arcana (tarea vista-arcana): qué existe según el atuendo, cómo avanza el fundido y cuándo alguien
## «pisa» un conjunto arcano. Sin nodos ni estado: `ConjuntoArcano` las llama y la unitaria `prueba_arcano` las comprueba.

const MARGEN_HUELLA := 0.3  ## m que la huella se ensancha en planta al preguntar si alguien la pisa
const ALTO_PIES := 1.5  ## m sobre el suelo del conjunto hasta los que alguien cuenta como «encima»
const ZUMBIDO_PLENO := 0.35  ## fracción del radio dentro de la que el zumbido suena entero


## ¿Existe el conjunto? `CON_TUNICA` existe con la túnica y solo si la vista está activa. `SIN_TUNICA` es lo que la vista
## arcana quita (el pretil): existe siempre, salvo con la vista activa y la túnica puesta (inactiva = el mundo de siempre).
static func existe(sin_tunica: bool, con_tunica: bool, activo: bool) -> bool:
	if sin_tunica:
		return not (activo and con_tunica)
	return activo and con_tunica


## Avanza el progreso del fundido (0 = ausente, 1 = existe) hacia el objetivo, a razón de 1/duracion por segundo.
## Invertir a medias sigue desde donde esté. Con duración 0, salta al objetivo.
static func avanzar(progreso: float, objetivo_existe: bool, delta: float, duracion: float) -> float:
	var meta := 1.0 if objetivo_existe else 0.0
	if duracion <= 0.0:
		return meta
	return move_toward(progreso, meta, delta / duracion)


## Cuánto del zumbido (0 = nada, 1 = entero) oye el caballero a «distancia» m de donde suena, con ese radio. Se mide desde
## él y no desde la cámara, que es el oyente de Godot y está a 30 m.
static func volumen_zumbido(distancia: float, radio: float) -> float:
	if radio <= 0.0:
		return 0.0
	return clampf((radio - distancia) / (radio * (1.0 - ZUMBIDO_PLENO)), 0.0, 1.0)


## ¿Tiene ya (o todavía) colisión? Mitad del fundido: existe desde progreso ≥ 0,5.
static func con_colision(progreso: float) -> bool:
	return progreso >= 0.5


## ¿`p` cae dentro de `poligono` o a menos de `margen` de su borde?
static func en_huella(p: Vector2, poligono: PackedVector2Array, margen: float) -> bool:
	if poligono.size() < 3:
		return false
	if Geometry2D.is_point_in_polygon(p, poligono):
		return true
	if margen <= 0.0:
		return false
	for i in poligono.size():
		var a := poligono[i]
		var b := poligono[(i + 1) % poligono.size()]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if q.distance_to(p) <= margen:
			return true
	return false


## ¿Alguien con los pies en (`p`, `y_pies`) está encima de un suelo de esta huella a la altura `y_suelo`?
## Cuenta quien está en la huella (con margen) y con los pies entre un poco por debajo del suelo y `ALTO_PIES` por encima.
static func pisa(p: Vector2, y_pies: float, huellas: Array, y_suelo: float, margen := MARGEN_HUELLA) -> bool:
	if y_pies < y_suelo - 0.5 or y_pies > y_suelo + ALTO_PIES:
		return false
	for h: PackedVector2Array in huellas:
		if en_huella(p, h, margen):
			return true
	return false
