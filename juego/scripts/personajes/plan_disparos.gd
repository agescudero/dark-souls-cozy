class_name PlanDisparos
extends RefCounted
## Reglas puras del director de disparos (sin motor; las usa DirectorDisparos y las prueba prueba_plan_disparos):
## adónde apunta un tirador, cuándo suelta cada flecha de una salva y a quién le toca el turno.


## Punto al que apunta un tirador: donde estará el caballero dentro de «t_vuelo» s si sigue con su velocidad, tomando
## solo la fracción «adelanto» (0 = a donde está ahora; 1 = puntería perfecta contra quien corre recto).
static func punto_de_mira(caballero: Vector3, velocidad: Vector3, t_vuelo: float, adelanto: float) -> Vector3:
	var v := Vector3(velocidad.x, 0.0, velocidad.z)
	return caballero + v * (t_vuelo * clampf(adelanto, 0.0, 1.0))


## Instantes (s desde el comienzo de la salva) en que empieza el tensado de cada tirador: el i-ésimo, i · desfase.
static func instantes_de_salva(n: int, desfase: float) -> Array[float]:
	var r: Array[float] = []
	for i in n:
		r.append(i * desfase)
	return r


## ¿Toca empezar una salva? «desde_ultima» son los segundos desde que empezó la anterior (o ≥ periodo la primera vez).
static func toca_salva(desde_ultima: float, periodo: float) -> bool:
	return desde_ultima >= periodo


## Segundos entre turnos con «vivos» tiradores en pie: tabla[vivos − 1] (con más, el último valor); sin tabla, «defecto».
static func intervalo_por_vivos(vivos: int, tabla: PackedFloat32Array, defecto: float) -> float:
	if tabla.is_empty():
		return defecto
	return tabla[clampi(vivos, 1, tabla.size()) - 1]


## Índice del siguiente tirador con turno: el primero con línea libre después de «ultimo», dando la vuelta a la lista.
## «vivos» y «con_linea» son paralelos (uno por tirador). Devuelve -1 si nadie puede tirar (se espera).
static func siguiente_turno(vivos: Array[bool], con_linea: Array[bool], ultimo: int) -> int:
	var n := vivos.size()
	for paso in range(1, n + 1):
		var i := (ultimo + paso) % n if ultimo >= 0 else paso - 1
		if vivos[i] and con_linea[i]:
			return i
	return -1
