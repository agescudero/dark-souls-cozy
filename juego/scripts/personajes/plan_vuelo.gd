class_name PlanVuelo
extends RefCounted
## Las reglas del vuelo de un jefe sin motor (funciones estáticas puras; tarea mago-negro-jefe): la curva suave de
## aceleración y frenada, el arco lateral con subida a mitad de camino y qué clip de vuelo toca según hacia dónde se mueve
## respecto a su frente. Las usa `MagoNegro`.

const ARCO := 1.2  ## m de desvío lateral a mitad de camino (vuelos largos)
const SUBIDA := 0.4  ## m que sube de más a mitad de camino
const DIST_ARCO_PLENO := 4.0  ## por debajo de esta distancia el arco y la subida se encogen proporcionalmente
const VEL_MIN_CLIP := 0.5  ## m/s por debajo de los cuales se queda en `flotar`
const VENTAJA_ACTUAL := 0.15  ## el clip actual aguanta aunque otro gane por menos que esto (no parpadea)


## Smootherstep: 0 → 1 con velocidad y aceleración nulas en los extremos (arranca y frena sin brusquedad).
static func suavizado(s: float) -> float:
	var x := clampf(s, 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


## Dónde está a la fracción de tiempo «s» (0–1) de un vuelo de «desde» a «hasta». «lado» (+1 o −1) elige hacia qué
## lado se curva. La altura va en las propias coordenadas (y de desde y de hasta) y se suaviza igual que el resto.
static func posicion(desde: Vector3, hasta: Vector3, s: float, lado := 1.0) -> Vector3:
	var t := suavizado(s)
	var p := desde.lerp(hasta, t)
	var d := hasta - desde
	d.y = 0.0
	var largo := d.length()
	if largo < 0.01:
		return p
	var perp := Vector3(d.z, 0.0, -d.x) / largo
	var escala := minf(largo / DIST_ARCO_PLENO, 1.0)
	var m := sin(PI * t)  # 0 al salir y al llegar, 1 a mitad de camino
	return p + perp * lado * ARCO * escala * m + Vector3.UP * SUBIDA * escala * m


## El clip de vuelo según el movimiento. «dir»: dirección relativa a su frente (x = su derecha, y = delante); «vel»: m/s;
## «actual»: el clip que está sonando (aguanta si la diferencia es pequeña).
static func clip_para(dir: Vector2, vel: float, actual: StringName) -> StringName:
	if vel < VEL_MIN_CLIP or dir.length() < 0.01:
		return &"flotar"
	var d := dir.normalized()
	var puntos := {&"flotar_avanzar": d.y, &"flotar_atras": -d.y, &"flotar_der": d.x, &"flotar_izq": -d.x}
	if puntos.has(actual):
		puntos[actual] += VENTAJA_ACTUAL
	var mejor := &"flotar_avanzar"
	var mejor_p := -INF
	for c: StringName in puntos:
		if puntos[c] > mejor_p:
			mejor_p = puntos[c]
			mejor = c
	return mejor
