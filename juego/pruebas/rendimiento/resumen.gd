extends RefCounted
## Las cuentas de la medición base (tarea rendimiento-base), sin motor: mediana de las pasadas, cuánto difieren, qué
## limita cada punto y cuánto pesan los personajes. Una «medida» es el diccionario que escribe piloto/medidor.gd.

## Columnas de la tabla: clave, título y si es un tiempo en ms.
const COLUMNAS := [["ms", "ms medios", true], ["p99", "p99", true], ["render_cpu", "CPU render", true], ["gpu", "GPU", true],
		["proceso", "proceso", true], ["fisica", "física/fotograma", true], ["fisica_tic", "física/tic", true],
		["draws", "draw calls", false], ["triangulos", "triángulos", false]]
const DIFERENCIA_MAXIMA := 0.10  ## (máx − mín) / mediana entre pasadas
const TIEMPO_PEQUENO := 2.0  ## ms: por debajo, vale una diferencia absoluta
const DIFERENCIA_PEQUENA := 0.2  ## ms
const AHORRO_GPU := 0.15  ## la media resolución baja al menos esto los ms: limita la GPU
const AHORRO_CPU := 0.05  ## baja menos que esto y la CPU tarda más que la GPU: limita la CPU
const AHORRO_PERSONAJES := 0.30  ## quitarlos ahorra al menos esto: son los personajes


static func mediana(valores: Array) -> float:
	if valores.is_empty():
		return 0.0
	var v := valores.duplicate()
	v.sort()
	var n := v.size()
	return float(v[n / 2]) if n % 2 == 1 else (float(v[n / 2 - 1]) + float(v[n / 2])) / 2.0


## (máx − mín) / mediana; 0 si todo es cero.
static func diferencia(valores: Array) -> float:
	var m := mediana(valores)
	if m <= 0.0:
		return 0.0
	return (float(valores.max()) - float(valores.min())) / m


static func estable(valores: Array, es_tiempo: bool) -> bool:
	if valores.is_empty():
		return false
	if es_tiempo and mediana(valores) < TIEMPO_PEQUENO:
		return float(valores.max()) - float(valores.min()) <= DIFERENCIA_PEQUENA
	return diferencia(valores) < DIFERENCIA_MAXIMA


## La mediana de cada columna de varias pasadas.
static func medianas(pasadas: Array) -> Dictionary:
	var r := {}
	for c: Array in COLUMNAS:
		r[c[0]] = mediana(columna(pasadas, c[0]))
	return r


static func columna(pasadas: Array, clave: String) -> Array:
	var v := []
	for p: Dictionary in pasadas:
		v.append(p[clave])
	return v


## Los títulos de las columnas que no se repiten de una pasada a otra.
static func inestables(pasadas: Array) -> Array[String]:
	var r: Array[String] = []
	for c: Array in COLUMNAS:
		if not estable(columna(pasadas, c[0]), c[2]):
			r.append("%s (%.0f %%)" % [c[1], diferencia(columna(pasadas, c[0])) * 100.0])
	return r


## Fracción de los ms medios que se ahorra al pasar de «base» a «variante» (negativa si empeora).
static func ahorro(base: Dictionary, variante: Dictionary) -> float:
	if float(base["ms"]) <= 0.0:
		return 0.0
	return (float(base["ms"]) - float(variante["ms"])) / float(base["ms"])


## «GPU», «CPU» o «mixto».
static func limita(base: Dictionary, media_resolucion: Dictionary) -> String:
	var a := ahorro(base, media_resolucion)
	if a >= AHORRO_GPU:
		return "GPU"
	var cpu := float(base["proceso"]) + float(base["fisica"]) + float(base["render_cpu"])
	if a < AHORRO_CPU and cpu > float(base["gpu"]):
		return "CPU"
	return "mixto"


static func son_los_personajes(base: Dictionary, sin_personajes: Dictionary) -> bool:
	return ahorro(base, sin_personajes) >= AHORRO_PERSONAJES
