class_name GuionPanoramica
extends RefCounted
## El guion de cámara de la panorámica (tarea t4-panoramica), lógica pura: tiempo → fase y pose (rumbo, cabeceo y
## desplazamiento lateral). `t = 0` es el momento en que el caballero cruza el trigger. Los valores por defecto son los de
## `Panoramica` (que los exporta y los copia aquí al construirse).

enum Fase { PASEO, ABRE, BARRIDO, VUELTA, QUIETA, FIN }

var t_asomado := 1.8  ## la cámara del juego sube y se abre; corte a la de vista
var t_a := 2.4  ## encuadre A: la bahía
var t_b := 9.6  ## encuadre B: fin del barrido
var t_c := 11.6  ## encuadre C: el poblado (empieza la quietud)
var t_fin := 14.0
var rumbo_a := -80.0
var rumbo_b := 40.0
var rumbo_c := -5.0
var cabeceo_ab := 11.0
var cabeceo_c := -14.0
var paralaje := 2.0  ## m de desplazamiento lateral total (de −paralaje/2 a +paralaje/2)


## `smootherstep` (6x⁵ − 15x⁴ + 10x³): arranca y frena con la derivada y la aceleración a cero.
static func suave(x: float) -> float:
	var k := clampf(x, 0.0, 1.0)
	return k * k * k * (k * (k * 6.0 - 15.0) + 10.0)


func fase(t: float) -> Fase:
	if t < t_asomado:
		return Fase.PASEO
	if t < t_a:
		return Fase.ABRE
	if t < t_b:
		return Fase.BARRIDO
	if t < t_c:
		return Fase.VUELTA
	if t < t_fin:
		return Fase.QUIETA
	return Fase.FIN


## Duración del plano visto desde `desde` (1,8 s en la repetición; 0 en la primera vez).
func duracion(desde := 0.0) -> float:
	return t_fin - desde


## Rumbo (°) en `t`: parado en A, barrido suave hasta B, vuelta suave a C.
func rumbo(t: float) -> float:
	if t < t_b:
		return lerpf(rumbo_a, rumbo_b, suave((t - t_a) / (t_b - t_a)))
	return lerpf(rumbo_b, rumbo_c, suave((t - t_b) / (t_c - t_b)))


## Cabeceo (°, positivo = arriba): +4° hasta B y baja suave a −14° en la vuelta.
func cabeceo(t: float) -> float:
	return lerpf(cabeceo_ab, cabeceo_c, suave((t - t_b) / (t_c - t_b)))


## Desplazamiento lateral de la cámara (m en X): de −paralaje/2 a +paralaje/2 durante el barrido; luego se queda.
func lateral(t: float) -> float:
	return (suave((t - t_a) / (t_b - t_a)) - 0.5) * paralaje


func pose(t: float) -> Dictionary:
	return {"rumbo": rumbo(t), "cabeceo": cabeceo(t), "lateral": lateral(t), "fase": fase(t)}


## Dirección de mirada (unitaria) de un rumbo y un cabeceo: 0° = norte (−Z), positivo hacia el este.
static func direccion(rumbo_grados: float, cabeceo_grados: float) -> Vector3:
	var r := deg_to_rad(rumbo_grados)
	var c := deg_to_rad(cabeceo_grados)
	return Vector3(sin(r) * cos(c), sin(c), -cos(r) * cos(c))


## Dónde se pone la cámara de vista en tercera persona: a «altura» y «retroceso» del caballero (en «base», sus pies)
## cuando mira al norte con «cabeceo_ref», y de ahí rodeándole (en un pivote a «altura_pivote») según el rumbo y el
## cabeceo. Como gira igual que la mirada, el caballero ocupa siempre el mismo sitio del encuadre.
static func orbita(base: Vector3, rumbo_grados: float, cabeceo_grados: float, altura: float, retroceso: float,
		altura_pivote: float, cabeceo_ref: float) -> Vector3:
	var desfase := Vector3(0.0, altura - altura_pivote, retroceso)
	var giro := Basis(Vector3.UP, deg_to_rad(-rumbo_grados)) * Basis(Vector3.RIGHT, deg_to_rad(cabeceo_grados - cabeceo_ref))
	return base + Vector3(0.0, altura_pivote, 0.0) + giro * desfase


## Punto del cilindro de radio `distancia` (centro `centro`) en un rumbo y una elevación.
static func punto_en_cilindro(centro: Vector3, distancia: float, rumbo_grados: float, elevacion: float) -> Vector3:
	return centro + direccion(rumbo_grados, elevacion) * distancia
