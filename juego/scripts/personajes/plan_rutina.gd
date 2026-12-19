class_name PlanRutina
extends RefCounted
## Reglas puras de la vida del poblado (sin motor; las usa Aldeano y las prueba prueba_plan_rutina):
## el «día de pega» en fases, la elección de la actividad siguiente por peso, y las reservas de puestos y de charlas.

enum Fase { TRABAJO, DESCANSO, COMIDA, CHARLA }

## Duración de cada fase en segundos (mínimo, máximo), por orden de `Fase`.
const DURACION: Array[Vector2] = [Vector2(40, 90), Vector2(15, 30), Vector2(10, 20), Vector2(15, 40)]
const MAX_EN_CHARLA := 2  ## nunca un corro de más de dos
const DIST_BUSCAR_PAREJA := 8.0  ## m


static func fase_siguiente(fase: int) -> int:
	return (fase + 1) % Fase.size()


## Duración de una fase para una tirada `t` en [0, 1].
static func duracion_fase(fase: int, t: float) -> float:
	var d := DURACION[fase]
	return lerpf(d.x, d.y, clampf(t, 0.0, 1.0))


## Elige la actividad siguiente entre las de la fase, por peso. Descarta las que piden un puesto sin libres
## (`libres`: tipo de puesto → cuántos quedan) y las que se acaban de hacer (`evita`), salvo que no quede otra.
## `t` es la tirada en [0, 1). Devuelve null si no hay ninguna posible.
static func elegir(actividades: Array[ActividadAldeano], fase: int, libres: Dictionary, evita: StringName, t: float) -> ActividadAldeano:
	var posibles: Array[ActividadAldeano] = []
	for a: ActividadAldeano in actividades:
		if a.fase != fase:
			continue
		if a.puesto != &"" and int(libres.get(a.puesto, 0)) <= 0:
			continue
		posibles.append(a)
	var sin_repetir: Array[ActividadAldeano] = []
	for a: ActividadAldeano in posibles:
		if a.nombre != evita:
			sin_repetir.append(a)
	if not sin_repetir.is_empty():
		posibles = sin_repetir
	if posibles.is_empty():
		return null
	var total := 0.0
	for a: ActividadAldeano in posibles:
		total += maxf(a.peso, 0.0)
	if total <= 0.0:
		return posibles[0]
	var objetivo := clampf(t, 0.0, 0.999999) * total
	for a: ActividadAldeano in posibles:
		objetivo -= maxf(a.peso, 0.0)
		if objetivo < 0.0:
			return a
	return posibles[posibles.size() - 1]


## Duración de una actividad para una tirada `t` en [0, 1].
static func duracion_actividad(a: ActividadAldeano, t: float) -> float:
	return lerpf(a.duracion.x, a.duracion.y, clampf(t, 0.0, 1.0))


## Reserva un sitio de un puesto. `reservas`: puesto (id) → Array de quienes lo ocupan. Falla si está lleno.
static func reservar(reservas: Dictionary, puesto: Variant, aforo: int, quien: Variant) -> bool:
	var ocupantes: Array = reservas.get(puesto, [])
	if quien in ocupantes:
		return true
	if ocupantes.size() >= aforo:
		return false
	ocupantes.append(quien)
	reservas[puesto] = ocupantes
	return true


## Libera lo que ocupaba `quien` (en cualquier puesto).
static func liberar(reservas: Dictionary, quien: Variant) -> void:
	for puesto: Variant in reservas.keys():
		var ocupantes: Array = reservas[puesto]
		ocupantes.erase(quien)
		if ocupantes.is_empty():
			reservas.erase(puesto)


## Cuántos sitios libres hay de un puesto.
static func libres_de(reservas: Dictionary, puesto: Variant, aforo: int) -> int:
	var ocupantes: Array = reservas.get(puesto, [])
	return maxi(aforo - ocupantes.size(), 0)


## ¿Se puede formar una charla? Hace falta un compañero libre dentro del alcance y que no haya ya `MAX_EN_CHARLA`.
static func puede_charlar(yo: Vector2, candidato: Vector2, candidato_libre: bool, en_su_charla: int) -> bool:
	return candidato_libre and en_su_charla < MAX_EN_CHARLA - 1 and yo.distance_to(candidato) <= DIST_BUSCAR_PAREJA


## El mejor compañero de charla entre los candidatos (posiciones y si están libres): el más cercano que se pueda.
## Devuelve su índice o -1.
static func buscar_pareja(yo: Vector2, posiciones: Array[Vector2], libres_para_charlar: Array[bool]) -> int:
	var mejor := -1
	var mejor_dist := INF
	for i in posiciones.size():
		if not puede_charlar(yo, posiciones[i], libres_para_charlar[i], 0):
			continue
		var d := yo.distance_to(posiciones[i])
		if d < mejor_dist:
			mejor_dist = d
			mejor = i
	return mejor


## Turno de palabra de una charla: quién habla en el instante `t` (0 o 1), alternando cada `turno` s.
static func quien_habla(t: float, turno: float, inicia: int) -> int:
	if turno <= 0.0:
		return inicia
	return (inicia + int(t / turno)) % 2
