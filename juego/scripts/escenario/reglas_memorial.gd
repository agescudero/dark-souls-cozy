class_name ReglasMemorial
extends RefCounted
## Reglas del memorial (tarea mecanica-memorial), sin motor: cuándo se puede usar, a quién reinicia, dónde se arrodilla
## el caballero y dónde reaparece. Las usa el componente Memorial; se prueban en prueba_memorial.gd.
## Convención de giros: la base de un Transform3D mira hacia su +Z (como Checkpoint y Jugador.orientar).

## Orden del checkpoint del memorial: por encima de los del tutorial (CP1 = 1, CP2 = 2), que nunca lo sustituyen.
const ORDEN := 100


## Solo con la zona del memorial en calma: ningún enemigo vivo en ella (en el tutorial, «B derrotado»).
static func puede_usarse(vivos_en_zona: int) -> bool:
	return vivos_en_zona <= 0


## ¿Se reinicia este enemigo al descansar o al morir? Los jefes nunca; los del tutorial llevan reinicio_memorial = false.
static func se_reinicia(jefe: bool, reinicio_memorial: bool) -> bool:
	return reinicio_memorial and not jefe


## En el tutorial el memorial solo cura y guarda el punto (no reinicia a nadie).
static func reinicia_al_descansar(es_tutorial: bool) -> bool:
	return not es_tutorial


## Al morir en la demo se reinicia a todos, haya memorial formado o no (ya no se rearman solos). En el tutorial, no
## (allí NivelTutorial devuelve a su puesto a los vivos de la zona donde se cayó, como antes).
static func reinicia_al_morir(es_tutorial: bool) -> bool:
	return not es_tutorial


## Dónde se arrodilla el caballero: a «dist» del centro, delante o detrás del túmulo (el lado más cercano a «desde»,
## de donde llega), mirando al centro. «frente», el frente del túmulo en el suelo.
static func puesto(centro: Vector3, frente: Vector3, desde: Vector3, dist: float) -> Transform3D:
	var f := _plano(frente)
	var delante := centro + f * dist
	var detras := centro - f * dist
	var p := delante if _dist_suelo(desde, delante) <= _dist_suelo(desde, detras) else detras
	return Transform3D(_mirando(centro - p), p)


## Al formar, el caballero se arrodilla en el lado del cuerpo desde el que presentó respetos, a «dist» del centro.
static func puesto_formar(centro: Vector3, desde: Vector3, dist: float) -> Transform3D:
	var d := _plano(desde - centro)
	if d == Vector3.ZERO:
		d = Vector3(0, 0, 1)
	var p := centro + d * dist
	return Transform3D(_mirando(centro - p), p)


## Frente del túmulo (adonde mira el escudo): hacia donde se presentaron los respetos («desde»), pero siempre hacia la
## mitad de abajo de la pantalla: si «desde» queda arriba, se invierte solo la componente vertical en pantalla y se
## conserva la horizontal (desde arriba a la izquierda, el escudo mira abajo a la izquierda). «arriba»: la dirección
## del suelo que sube en la pantalla (la de la cámara).
static func frente_tumulo(centro: Vector3, desde: Vector3, arriba: Vector3) -> Vector3:
	var u := _plano(arriba)
	var d := _plano(desde - centro)
	if d == Vector3.ZERO:
		return -u if u != Vector3.ZERO else Vector3(0, 0, 1)
	var v := d.dot(u)
	if v > 0.0:
		d -= u * 2.0 * v
	return _plano(d)


## Dónde se reaparece: el puesto delantero, de espaldas al túmulo (mirando hacia su frente).
static func punto_reaparicion(centro: Vector3, frente: Vector3, dist: float) -> Transform3D:
	var f := _plano(frente)
	return Transform3D(_mirando(f), centro + f * dist)


## Base cuyo +Z apunta a «dir» (en el suelo), con +Y arriba.
static func _mirando(dir: Vector3) -> Basis:
	var z := _plano(dir)
	if z.length() < 0.001:
		z = Vector3(0, 0, 1)
	var x := Vector3.UP.cross(z).normalized()
	return Basis(x, Vector3.UP, z)


static func _dist_suelo(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Dirección en el suelo (normalizada; cero si no hay).
static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized() if Vector3(v.x, 0.0, v.z).length() > 0.0001 else Vector3.ZERO
