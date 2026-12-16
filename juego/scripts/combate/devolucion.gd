class_name Devolucion
extends RefCounted
## Adónde sale un proyectil mágico devuelto por el escudo con tiempo perfecto (tarea bloqueo-fuego). Clase pura:
## no toca el motor (quién se ve y quién no lo decide Jugador con un rayo y se lo pasa aquí como dato).
##
##   1. Si el enemigo fijado es válido, va a por él.
##   2. Si no, al válido más cercano. Válido = dentro del cono de ±ANGULO_CONO respecto al frente del caballero,
##      a ≤ ALCANCE_BUSQUEDA (en horizontal) y a la vista.
##   3. Sin nadie válido, rebota a ANGULO_REBOTE del frente, en horizontal, como una pelota contra una pala
##      (tipo Arkanoid): sale por el lado contrario al que entró; si llega casi de frente, el lado lo decide el azar.

const ANGULO_CONO := 60.0  ## grados a cada lado del frente
const ALCANCE_BUSQUEDA := 15.0  ## m en horizontal (12 hasta la tarea t2-sala-foso: los magos del foso están lejos)
const ANGULO_REBOTE := 45.0  ## grados del frente
const UMBRAL_FRONTAL := 0.1  ## |llegada · derecha| por debajo de esto (≈ 6°) se considera «de frente»: lado al azar


## Si el candidato en «p» vale como blanco para una bola devuelta desde «origen» por un caballero que mira a «frente».
static func valido(origen: Vector3, frente: Vector3, p: Vector3, visible: bool) -> bool:
	if not visible:
		return false
	var v := Vector3(p.x - origen.x, 0.0, p.z - origen.z)
	var f := Vector3(frente.x, 0.0, frente.z).normalized()
	if v.length() > ALCANCE_BUSQUEDA or v.length() < 0.001 or f.is_zero_approx():
		return false
	return v.normalized().dot(f) >= cos(deg_to_rad(ANGULO_CONO))


## Índice del blanco elegido entre «candidatos» (posiciones de su punto de fijado), o −1 si no vale ninguno.
## visibles: uno por candidato. fijado: índice del enemigo fijado, o −1.
static func elegir(origen: Vector3, frente: Vector3, candidatos: Array[Vector3], visibles: Array[bool],
		fijado := -1) -> int:
	if fijado >= 0 and fijado < candidatos.size() and valido(origen, frente, candidatos[fijado], visibles[fijado]):
		return fijado
	var mejor := -1
	var mejor_d := INF
	for i in candidatos.size():
		if not valido(origen, frente, candidatos[i], visibles[i]):
			continue
		var p := candidatos[i]
		var d := Vector2(p.x - origen.x, p.z - origen.z).length()
		if d < mejor_d:
			mejor_d = d
			mejor = i
	return mejor


## Dirección (horizontal, unitaria) del rebote sin blanco. frente: hacia dónde mira el caballero; llegada: hacia
## dónde viajaba la bola (hacia el caballero); azar: 0..1, decide el lado si llega casi de frente (< 0,5 izquierda).
static func rebote(frente: Vector3, llegada: Vector3, azar: float) -> Vector3:
	var f := Vector3(frente.x, 0.0, frente.z).normalized()
	var der := f.cross(Vector3.UP)  # con el frente -Z, la derecha es +X
	var lateral := Vector3(llegada.x, 0.0, llegada.z).normalized().dot(der)
	# El reflejo sobre el escudo (normal f) conserva la componente lateral: sale hacia el lado al que iba.
	var lado := signf(lateral)
	if absf(lateral) < UMBRAL_FRONTAL:
		lado = -1.0 if azar < 0.5 else 1.0
	var a := deg_to_rad(ANGULO_REBOTE)
	return (f * cos(a) + der * lado * sin(a)).normalized()
