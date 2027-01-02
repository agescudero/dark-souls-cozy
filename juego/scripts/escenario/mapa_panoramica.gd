class_name MapaPanoramica
extends RefCounted
## Datos puros de la panorámica de Lordania (tarea t4-panoramica), transcritos de `tutorial_04_panoramica.json` (Godot no
## lee `docs/` en ejecución): los 16 lugares con su rumbo y su capa, el horizonte de cada telón, las siluetas provisionales,
## las luces lejanas (del JSON del arte) y la luna. Rumbos en grados: 0° = norte (−Z), positivo hacia el este; elevaciones en grados
## sobre el horizonte del mirador.

const ARCO_DESDE := -120.0  ## sector de cilindro de cada telón: 195°
const ARCO_HASTA := 75.0
const ELEV_MIN := -25.0  ## y su vertical: 55°
const ELEV_MAX := 30.0

## Distancia de cada capa a la cámara (m). C1 es real (copas del bosque) y el cielo va detrás de todo.
const DISTANCIAS := {&"C2": 600.0, &"C3": 1500.0, &"C4": 3000.0, &"C5": 5000.0}
const DISTANCIA_CIELO := 5500.0
const CAPAS: Array[StringName] = [&"C5", &"C4", &"C3", &"C2"]  ## de atrás adelante (orden de dibujo)
## Altura base del horizonte de cada telón (grados) y su color: más lejos = más azul y más claro (separa la niebla). Son oscuros a propósito: el mapa de tonos del tutorial (filmic) los aclara ≈ 3 veces en pantalla.
const HORIZONTE := {&"C2": -6.0, &"C3": -1.0, &"C4": 3.5, &"C5": 6.5}
const COLORES := {
	&"C2": Color(0.017, 0.021, 0.035), &"C3": Color(0.026, 0.033, 0.056), &"C4": Color(0.037, 0.048, 0.077),
	&"C5": Color(0.05, 0.063, 0.096),
}
const ONDULACION := {&"C2": 0.9, &"C3": 1.3, &"C4": 1.8, &"C5": 1.2}  ## amplitud de la franja de horizonte (grados)
## El collado de la cordillera (C4): el horizonte baja por encima de él y asoma la capital.
const COLLADO_RUMBO := 20.0
const COLLADO_ANCHO := 5.0
const COLLADO_HONDURA := 3.2

## Los 16 lugares: [id, rumbo, capa, tipo de silueta, ancho (°), alto (°), desnivel respecto al horizonte (°), color o null].
## Los rumbos y capas son los del JSON; el resto (formas) es provisional hasta que llegue el arte (`arte-panoramica-lordania`).
const OXIDO := Color(0.105, 0.052, 0.042)
const AGUA := Color(0.08, 0.11, 0.17)
const LUGARES := [
	[&"poblado", -5.0, &"C2", &"llano", 7.0, 1.4, -4.5, null],
	[&"cruce", -3.0, &"C2", &"llano", 4.0, 0.7, -2.6, null],
	[&"puertas", -2.0, &"C3", &"bloque", 3.0, 1.6, 0.0, null],
	[&"camino_real", -15.0, &"C4", &"tajo", 4.0, 3.0, -0.5, null],
	[&"montana_oculta", 12.0, &"C4", &"monte", 15.0, 6.5, 0.0, null],
	[&"silla", 20.0, &"C4", &"collado", 0.0, 0.0, 0.0, null],
	[&"galen_lorian", 24.0, &"C5", &"ciudad", 11.0, 6.5, 0.0, null],
	[&"castillo", 39.0, &"C5", &"castillo", 8.0, 9.5, 0.0, null],
	[&"tundra", 50.0, &"C3", &"meseta", 26.0, 4.5, 0.0, null],
	[&"catedral", 59.0, &"C3", &"monte", 17.0, 17.0, 0.0, null],
	[&"fiordo", -37.0, &"C3", &"agua", 7.0, 0.7, -3.2, AGUA],
	[&"atalaya", -54.0, &"C3", &"torre", 1.3, 14.0, 0.0, null],
	[&"silvafauces", -39.0, &"C4", &"monte", 12.0, 8.5, 0.0, OXIDO],
	[&"valle", -74.0, &"C2", &"monte", 22.0, 3.2, 0.0, null],
	[&"pesquero", -106.0, &"C3", &"llano", 5.0, 1.1, -1.2, null],
	[&"cementerio", -109.0, &"C3", &"mastiles", 7.0, 4.5, -1.2, null],
]

## Arte definitivo (`arte-panoramica-lordania`, `panoramica.py`): cada capa es un PNG de 4096 × 1024 con el rumbo lineal
## (−120°…+75°) y las filas lineales en tan(elevación) (cilindro verdadero) desde −15° hacia arriba, con píxeles cuadrados:
## el borde superior sale de ancho_tan = alto / (ancho / rad(195°)). Los telones provisionales siguen en ELEV_MIN…ELEV_MAX.
const ARTE_ANCHO_PX := 4096
const ARTE_ALTO_PX := 1024
const ARTE_ELEV_MIN := -15.0
const ARTE_ELEV_MAX := 30.2438  ## atan(tan(−15°) + 1024 / (4096 / rad(195°)))
const ARTE_ELEV_PROLONGA := -40.0  ## el telón sigue hacia abajo hasta aquí repitiendo la última fila del PNG (la cámara de vista mira más abajo de −15°)
const RUTA_LUCES := "res://arte/panoramica/luces.json"
const LUZ_HALO := 2.0  ## el cuadrado de una luz mide 2 × su radio × esto (el punto brillante ocupa el centro)
const HUMO_RADIO_PX := 10.0  ## el humo del poblado no trae radio en el JSON

## La luna: la luz del tutorial es solo un foco direccional; el disco se pinta en el cielo (color azul pálido, nunca blanco).
const LUNA := {"rumbo": 26.0, "elevacion": 27.0, "diametro": 2.4, "color": Color("687A99")}  ## #C8D8F0 el mapa de tonos lo dejaba blanco


## El lugar con ese id (Array de LUGARES) o [].
static func lugar(id: StringName) -> Array:
	for l: Array in LUGARES:
		if l[0] == id:
			return l
	return []


static func rumbo_de(id: StringName) -> float:
	return lugar(id)[1] as float


static func capa_de(id: StringName) -> StringName:
	return lugar(id)[2] as StringName


## Elevación del horizonte (franja de cordillera) de una capa en un rumbo: base + ondulación determinista − el collado.
static func horizonte(capa: StringName, rumbo: float) -> float:
	var fase := float(String(capa).substr(1).to_int()) * 1.7
	var h: float = HORIZONTE[capa]
	var a: float = ONDULACION[capa]
	h += a * (0.6 * sin(rumbo * 0.19 + fase) + 0.4 * sin(rumbo * 0.53 + fase * 2.0))
	if capa == &"C4":
		var d := (rumbo - COLLADO_RUMBO) / COLLADO_ANCHO
		h -= COLLADO_HONDURA * exp(-d * d)
	return h


## Polígonos (rumbo°, elevación°) de la silueta de un lugar, ya sobre el horizonte de su capa. Provisionales y deterministas.
static func poligonos(id: StringName) -> Array[PackedVector2Array]:
	var l := lugar(id)
	var salida: Array[PackedVector2Array] = []
	if l.is_empty():
		return salida
	var r: float = l[1]
	var capa: StringName = l[2]
	var tipo: StringName = l[3]
	var w: float = l[4]
	var h: float = l[5]
	var base := horizonte(capa, r) + (l[6] as float)
	var s := w * 0.5
	match tipo:
		&"monte":
			salida.append(PackedVector2Array([Vector2(r - s, base - 1.0), Vector2(r - s * 0.45, base + h * 0.8), Vector2(r, base + h),
					Vector2(r + s * 0.5, base + h * 0.75), Vector2(r + s, base - 1.0)]))
		&"meseta":
			salida.append(PackedVector2Array([Vector2(r - s, base - 1.0), Vector2(r - s * 0.2, base + h * 0.55),
					Vector2(r + s * 0.4, base + h * 0.8), Vector2(r + s, base + h), Vector2(r + s, base - 1.0)]))
		&"torre":
			salida.append(PackedVector2Array([Vector2(r - s, base - 1.0), Vector2(r - s, base + h * 0.9), Vector2(r, base + h),
					Vector2(r + s, base + h * 0.9), Vector2(r + s, base - 1.0)]))
		&"llano":
			for k in 5:
				var x := r - s + w * (k + 0.5) / 5.0
				var alto := h * (0.5 + 0.5 * absf(sin(k * 2.3 + 1.0)))
				var m := w / 12.0
				salida.append(PackedVector2Array([Vector2(x - m, base - 0.4), Vector2(x - m, base + alto * 0.7), Vector2(x, base + alto),
						Vector2(x + m, base + alto * 0.7), Vector2(x + m, base - 0.4)]))
		&"bloque":
			salida.append(PackedVector2Array([Vector2(r - s, base - 0.5), Vector2(r - s, base + h), Vector2(r + s, base + h),
					Vector2(r + s, base - 0.5)]))
		&"tajo":
			salida.append(PackedVector2Array([Vector2(r - s, base + h), Vector2(r - s * 0.6, base + h), Vector2(r + s, base - 0.5),
					Vector2(r + s * 0.4, base - 0.5)]))
		&"agua":
			salida.append(PackedVector2Array([Vector2(r - s, base), Vector2(r - s, base + h), Vector2(r + s, base + h),
					Vector2(r + s, base)]))
		&"ciudad":
			for k in 9:
				var x := r - s + w * (k + 0.5) / 9.0
				var alto := h * (0.35 + 0.65 * absf(sin(k * 1.9 + 0.4)))
				var m := w / 30.0
				salida.append(PackedVector2Array([Vector2(x - m, base - 0.5), Vector2(x - m, base + alto * 0.85), Vector2(x, base + alto),
						Vector2(x + m, base + alto * 0.85), Vector2(x + m, base - 0.5)]))
			salida.append(PackedVector2Array([Vector2(r - s, base - 0.5), Vector2(r - s, base + h * 0.25), Vector2(r + s, base + h * 0.25),
					Vector2(r + s, base - 0.5)]))
		&"castillo":
			salida.append(PackedVector2Array([Vector2(r - s, base - 1.0), Vector2(r - s * 0.6, base + h * 0.45), Vector2(r + s * 0.6, base + h * 0.45),
					Vector2(r + s, base - 1.0)]))  # el risco
			var m := w / 16.0
			for dx: float in [-0.35, 0.0, 0.3]:
				var alto := h * (1.0 if dx == 0.0 else 0.75)
				var x := r + dx * w
				salida.append(PackedVector2Array([Vector2(x - m, base + h * 0.4), Vector2(x - m, base + alto * 0.9), Vector2(x, base + alto),
						Vector2(x + m, base + alto * 0.9), Vector2(x + m, base + h * 0.4)]))
		&"mastiles":
			for k in 4:
				var x := r - s + w * (k + 0.5) / 4.0
				var m := 0.06
				salida.append(PackedVector2Array([Vector2(x - m, base), Vector2(x - m, base + h * (0.7 + 0.1 * k)), Vector2(x + m, base + h * (0.7 + 0.1 * k)),
						Vector2(x + m, base)]))
			salida.append(PackedVector2Array([Vector2(r - s, base - 0.4), Vector2(r - s, base + 0.2), Vector2(r + s, base + 0.2),
					Vector2(r + s, base - 0.4)]))
		&"collado":
			pass  # lo hace el horizonte de C4
	return salida


## Las luces lejanas, de `luces.json` (las puso el arte sobre sus lugares): [{"id", "tipo", "rumbo", "elevacion", "capa",
## "color" (rgb; el alfa es la intensidad), "ancho" y "alto" (° del cuadrado que se dibuja), "fase", "frecuencia" (rad/s;
## 0 = no titila)}]. `tipo` es "" para una luz, o "humo" (columnas del poblado: un punto sin radio) / "neblina" (un parche:
## rumbo y elevación son rangos [desde, hasta]); ambos son tenues y no titilan. Deterministas (la fase sale de un generador
## con semilla). Sin el JSON, ninguna luz.
static func luces() -> Array[Dictionary]:
	var salida: Array[Dictionary] = []
	var json := load(RUTA_LUCES) as JSON
	if json == null or not (json.data is Dictionary):
		return salida
	var grados_por_px := (ARCO_HASTA - ARCO_DESDE) / ARTE_ANCHO_PX
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for l: Dictionary in (json.data as Dictionary).get("luces", []):
		var c: Array = l["color"]
		var tipo := String(l.get("tipo", ""))
		var rumbo := 0.0
		var elevacion := 0.0
		var ancho := 0.0
		var alto := 0.0
		if l["rumbo"] is Array:  # un parche (la neblina de Galen Lorian): el cuadrado cubre el rango
			var r: Array = l["rumbo"]
			var e: Array = l["elevacion"]
			rumbo = ((r[0] as float) + (r[1] as float)) * 0.5
			elevacion = ((e[0] as float) + (e[1] as float)) * 0.5
			ancho = absf((r[1] as float) - (r[0] as float))
			alto = absf((e[1] as float) - (e[0] as float))
		else:
			rumbo = l["rumbo"] as float
			elevacion = l["elevacion"] as float
			var px := l.get("radio_px", HUMO_RADIO_PX if tipo == "humo" else 6) as float
			ancho = px * grados_por_px * 2.0 * LUZ_HALO
			alto = ancho
		var periodo := l.get("periodo", 0.0) as float
		var titila := bool(l.get("titila", false)) and periodo > 0.0
		salida.append({
			"id": String(l["id"]), "tipo": tipo, "rumbo": rumbo, "elevacion": elevacion, "capa": StringName(l["capa"] as String),
			"color": Color(c[0] as float, c[1] as float, c[2] as float, l.get("intensidad", 1.0) as float),
			"ancho": ancho, "alto": alto,
			"fase": rng.randf() * TAU, "frecuencia": TAU / periodo if titila else 0.0,
		})
	return salida


## Un árbol del bosque que baja la ladera: «pie» es el centro de su base, en las coordenadas locales del tramo.
class Arbol:
	var pie := Vector3.ZERO
	var ancho := 0.0
	var alto := 0.0
	var redonda := false  ## copa redonda o pino
	var color := Color.BLACK


const ELEV_CERCA := -33.0  ## elevación (°, desde el ojo) de las cimas más cercanas
const ELEV_LEJOS := -14.0  ## y de las más lejanas: un grado sobre donde acaba el arte de los telones (−15°)
const ELEV_TOPE := -13.5  ## ninguna cima sube de aquí: las luces del poblado empiezan en ≈ −11,5°
const PARTE_REDONDAS := 0.4
const COPA_CERCA := Color(0.022, 0.040, 0.052)
const COPA_LEJOS := Color(0.12, 0.17, 0.27)


## El bosque que baja la ladera (C1, real): polares alrededor de «asomo», sin pisar el dibujo de los tramos ni a menos de
## `minima` m. La altura de cada cima no sale de una pendiente fija sino de su elevación vista desde «ojo» (la cámara en
## reposo): así las lejanas suben hasta el borde del arte y no queda un pozo entre el bosque y el paisaje pintado.
static func copas(asomo: Vector3, ojo: Vector3, cuantas: int, minima := 17.0, maxima := 150.0) -> Array[Arbol]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var salida: Array[Arbol] = []
	var zona := MapaSello.MAPA.grow(MapaSello.MARGEN)
	var intentos := 0
	while salida.size() < cuantas and intentos < cuantas * 8:
		intentos += 1
		var k := rng.randf()
		var d := lerpf(minima, maxima, k)
		var r := rng.randf_range(ARCO_DESDE, ARCO_HASTA)
		var p := Vector2(asomo.x + d * sin(deg_to_rad(r)), asomo.z - d * cos(deg_to_rad(r)))
		if zona.has_point(p):
			continue
		var a := Arbol.new()
		a.redonda = rng.randf() < PARTE_REDONDAS
		a.ancho = rng.randf_range(2.2, 4.2) * (0.7 + 0.8 * k) * (0.85 if a.redonda else 1.0)
		a.alto = a.ancho * (rng.randf_range(1.6, 2.1) if a.redonda else rng.randf_range(1.5, 2.3))
		# Las redondas, un poco más abajo: la línea del bosque la dibujan los pinos.
		var elevacion := minf(lerpf(ELEV_CERCA, ELEV_LEJOS, pow(k, 0.6)) + rng.randf_range(-1.2, 1.2) - (0.8 if a.redonda else 0.0), ELEV_TOPE)
		var cima := ojo.y + p.distance_to(Vector2(ojo.x, ojo.z)) * tan(deg_to_rad(elevacion))
		a.pie = Vector3(p.x, cima - a.alto, p.y)
		a.color = COPA_CERCA.lerp(COPA_LEJOS, k) * rng.randf_range(0.8, 1.2)
		a.color.a = 1.0
		salida.append(a)
	return salida
