class_name TacticaCerco
extends RefCounted
## Las reglas sin motor del cerco del ejército (tarea esqueletos-segunda-mitad-descenso): quién va en cada punta, a dónde
## se mueve cada uno alrededor del caballero sin pasarle por encima y cuándo puede sumarse un segundo tajo. Las aplican
## Ejercito y Esqueleto; se prueban en prueba_formacion_marcha.gd.
## Ángulos en radianes como el rumbo de los personajes (0 = +Z) y relativos al «eje»: la dirección del caballero al
## centro del ejército. 0 es delante del caballero, mirando al ejército; ±PI, a su espalda.

const PASO := PI / 6.0  ## lo que se avanza de una vez al rodear: la cuerda pasa por fuera
const LLEGADO := PI / 12.0  ## a esto de su ángulo, una punta deja de viajar y se cierra


## El ángulo de «quien» visto desde el caballero, respecto al eje.
static func angulo(jugador: Vector2, quien: Vector2, eje: float) -> float:
	var d := quien - jugador
	return wrapf(atan2(d.x, d.y) - eje, -PI, PI)


## Papel de cada uno (−1 y +1 las puntas, 0 el centro) y, a las puntas, su ángulo de destino (positivo): los «por_ala»
## de cada extremo, el más abierto al ángulo mayor («angulos_ala», de menor a mayor). Los caídos, centro. Con pocos, las
## puntas se reducen a la cuarta parte.
static func papeles(angulos: Array[float], vivos: Array[bool], angulos_ala: PackedFloat32Array,
		por_ala := 4) -> Dictionary:
	var papel: Array[int] = []
	var destino: Array[float] = []
	var orden: Array[int] = []
	for i in angulos.size():
		papel.append(0)
		destino.append(0.0)
		if vivos[i]:
			orden.append(i)
	orden.sort_custom(func(a: int, b: int) -> bool: return angulos[a] < angulos[b])
	var n := mini(mini(por_ala, angulos_ala.size()), orden.size() / 4)
	for k in n:
		var izq := orden[k]
		var der := orden[orden.size() - 1 - k]
		var a := angulos_ala[angulos_ala.size() - 1 - k]
		papel[izq] = -1
		destino[izq] = a
		papel[der] = 1
		destino[der] = a
	return {"papel": papel, "destino": destino}


## El punto al que va ahora uno que está en «actual» (ángulo respecto al eje). Una punta viaja por su lado a «radio_viaje»
## hasta su «destino» y allí se cierra a «radio_cierre»; el centro (papel 0) se queda delante, a ±«frente», en su anillo
## («radio_cierre»). Nunca se apunta a más de PASO de donde está: no se cruza por encima del caballero.
static func punto(jugador: Vector2, eje: float, papel: int, actual: float, destino: float, radio_viaje: float,
		radio_cierre: float, frente := PI / 3.0) -> Vector2:
	var a: float
	var radio := radio_cierre
	if papel == 0:
		a = actual + clampf(clampf(actual, -frente, frente) - actual, -PASO, PASO)
	else:
		# Medido hacia su lado, sin salto a la espalda: de −90° (el lado contrario) a 270°.
		var b := wrapf(actual * papel, -PI / 2.0, PI * 1.5)
		var falta := destino - b
		if absf(falta) > LLEGADO:
			radio = radio_viaje
		a = (b + clampf(falta, -PASO, PASO)) * papel
	return jugador + Vector2(sin(eje + a), cos(eje + a)) * radio


## ¿Puede empezar otro tajo? Con «plazas» libres y a «separacion» o más de todos los que ya atacan.
static func puede_sumarse(atacando: Array[float], mio: float, plazas: int, separacion: float) -> bool:
	if atacando.size() >= plazas:
		return false
	return atacando.all(func(a: float) -> bool: return absf(angle_difference(a, mio)) >= separacion - 0.001)
