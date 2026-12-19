class_name PlanEsquinas
extends RefCounted
## Qué esquina toca al mago negro en las fases de vuelo (tarea t3-fases-vuelo; clase pura, sin motor). Las esquinas van
## en orden cíclico (P1 → P2 → P3 → P4): dos opuestas (0–2, 1–3) son una diagonal.
##   en orden: la primera es la más alejada del caballero y luego la siguiente de cada vez (fase 2);
##   al azar:  cualquiera menos la anterior (fases 3 y 4).
## Si el caballero está a menos de `salto` m de la que toca, se la salta: así una bola tarda siempre más de medio segundo en llegar.

var esquinas: Array[Vector2]
var salto := 4.0  ## m
var ultima := -1  ## la esquina a la que fue la última vez (−1 = ninguna todavía)


func _init(p_esquinas: Array[Vector2], p_salto := 4.0) -> void:
	esquinas = p_esquinas
	salto = p_salto


## Dos esquinas opuestas del cuadrilátero.
static func es_diagonal(a: int, b: int) -> bool:
	return absi(a - b) == 2


## Elige la siguiente, la anota como última y la devuelve. «caballero» en planta, en las mismas coordenadas que las esquinas.
func siguiente(en_orden: bool, caballero: Vector2, azar: RandomNumberGenerator) -> int:
	var candidata: int
	if en_orden:
		candidata = mas_lejana(caballero) if ultima < 0 else (ultima + 1) % esquinas.size()
	else:
		candidata = _otra(-1, azar)
	for i in esquinas.size():
		if esquinas[candidata].distance_to(caballero) >= salto:
			ultima = candidata
			return candidata
		candidata = (candidata + 1) % esquinas.size() if en_orden else _otra(candidata, azar)
	ultima = mas_lejana(caballero)  # todas demasiado cerca: la más lejana, pero nunca colgarse
	return ultima


func mas_lejana(caballero: Vector2) -> int:
	var mejor := 0
	var mejor_d := -1.0
	for i in esquinas.size():
		var d := esquinas[i].distance_to(caballero)
		if d > mejor_d:
			mejor_d = d
			mejor = i
	return mejor


## Al azar, sin «excepto» ni la última.
func _otra(excepto: int, azar: RandomNumberGenerator) -> int:
	var opciones: Array[int] = []
	for i in esquinas.size():
		if i != excepto and i != ultima:
			opciones.append(i)
	return opciones[azar.randi() % opciones.size()]
