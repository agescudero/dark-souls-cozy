extends RefCounted
## Presupuesto de rendimiento (tarea presupuesto-rendimiento), sin motor: cuántas órdenes de dibujo puede tener cada
## punto de referencia, qué percentil 99 se exige y el veredicto sobre las medidas que imprime piloto/medidor.gd.
## Subir un tope es una decisión de diseño: se escribe en el SPEC de la tarea que lo necesite y se le dice a Álvaro.

const Resumen := preload("res://pruebas/rendimiento/resumen.gd")

const DRAWS_TECHO := 1500  ## ningún punto puede pedir más
const MARGEN := 1.25  ## tope de un punto = lo medido × MARGEN, hacia arriba a múltiplos de PASO
const PASO := 50
## Punto de referencia → órdenes de dibujo (media de la ventana, variante «base», 1920 × 1080).
const DRAWS := {
	"aldea": 850,
	"poblado_rume": 350,
	"campamento": 1000,
	"camara_llama": 1100,
	"ejercito": 650,  # 16 soldados (esqueletos-segunda-mitad-descenso; autorizado por Álvaro): 512 medidas × 1,25
	"panoramica": 200,
}
## Los guiones que miden esos puntos (se lanzan con ventana).
const GUIONES: Array[String] = ["base_rendimiento", "tutorial_base_rendimiento"]
const P99_MAXIMO := 16.7  ## ms (60 fps), a 1080p
const GPU_REFERENCIA := "RTX 4060"  ## en otra gráfica el p99 solo avisa
## Ventana de cada punto en la tirada rápida (solo órdenes de dibujo).
const SEGUNDOS_RAPIDA := 3.0


## 0 si el punto no existe.
static func tope(punto: String) -> int:
	return DRAWS.get(punto, 0) as int


## El tope que corresponde a una cifra medida.
static func tope_para(medido: float) -> int:
	return mini(ceili(medido * MARGEN / PASO) * PASO, DRAWS_TECHO)


## Las líneas «medicion {json}» de la salida de un guion.
static func medidas(salida: String) -> Array:
	var res: Array = []
	for l: String in salida.split("\n"):
		if l.begins_with("medicion "):
			var d: Variant = JSON.parse_string(l.trim_prefix("medicion "))
			if d is Dictionary:
				res.append(d)
	return res


## → {bien, fallos, avisos} (Array[String]). Varias medidas de un punto son pasadas: vale la mediana. «con_p99»: se
## exige el percentil 99 (tirada completa); solo falla en la gráfica de referencia y sin «otro_godot» abierto.
static func juzgar(todas: Array, con_p99: bool, otro_godot: bool) -> Dictionary:
	var bien: Array[String] = []
	var fallos: Array[String] = []
	var avisos: Array[String] = []
	var por_punto := {}
	for m: Dictionary in todas:
		var p: String = m.get("punto", "")
		if not por_punto.has(p):
			por_punto[p] = []
		(por_punto[p] as Array).append(m)
	for punto: String in DRAWS:
		if not por_punto.has(punto):
			fallos.append("%s: no se ha medido" % punto)
			continue
		var suyas: Array = por_punto[punto]
		if suyas.any(func(m: Dictionary) -> bool: return not m.get("valida", false)):
			fallos.append("%s: el punto no se montó como toca" % punto)
			continue
		var draws := roundi(Resumen.mediana(suyas.map(func(m: Dictionary) -> float: return m.get("draws", 0.0))))
		var maximo := tope(punto)
		var cifras := "%s: %d órdenes de dibujo (tope %d)" % [punto, draws, maximo]
		if draws <= 0:
			fallos.append("%s: no se ha dibujado nada (¿ventana minimizada?)" % punto)
		elif draws > maximo:
			fallos.append(cifras)
		else:
			bien.append(cifras)
		if not con_p99:
			continue
		var p99 := Resumen.mediana(suyas.map(func(m: Dictionary) -> float: return m.get("p99", 0.0)))
		var gpu: String = (suyas[0] as Dictionary).get("gpu_nombre", "")
		var texto := "%s: p99 %.1f ms (máximo %.1f) en %s" % [punto, p99, P99_MAXIMO, gpu]
		if p99 < P99_MAXIMO:
			bien.append(texto)
		elif not gpu.contains(GPU_REFERENCIA):
			avisos.append(texto + "; no es la gráfica de referencia")
		elif otro_godot:
			avisos.append(texto + "; hay otro Godot abierto")
		else:
			fallos.append(texto)
	return {"bien": bien, "fallos": fallos, "avisos": avisos}
