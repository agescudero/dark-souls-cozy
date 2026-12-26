extends RefCounted
## Qué guiones del piloto hay que pasar según lo que se ha cambiado (opción «cambios» de pruebas.bat).
## Lógica pura, sin motor ni git: el ejecutor le da la lista de archivos cambiados y el mapa de `cobertura.txt`.
##
## Formato de cobertura.txt. Comentarios con «#».
##   @nombre = guion guion…        un bloque. Cada guion normal está en uno (y, además, puede estar en «humo»).
##   prefijo | guiones y @bloques  una fila: ruta desde la raíz del repo. Un prefijo sirve para una carpeta
##                                 («juego/scripts/combate/») o para un archivo y sus parecidos
##                                 («juego/scripts/personajes/esqueleto» cubre también esqueleto_mago.gd).
##   prefijo | -                   no pide guiones (solo las unitarias, que siempre van).
## Se pasan los guiones de todas las filas que encajan, los de los bloques pedidos y el humo. Nunca la batería entera:
## un archivo compartido lleva «@humo», y uno de `juego/` sin fila pasa el humo (y la unitaria obliga a ponerle fila).
## Un guion cambiado (`juego/pruebas/guiones/<x>.gd`) se pasa a sí mismo.

const HUMO := "humo"
const NADA := "-"
const RAIZ_JUEGO := "juego/"
const CARPETA_GUIONES := "juego/pruebas/guiones/"
## Lo que, al cambiar, pide ademÃ¡s la tirada con ventana que cuenta las Ã³rdenes de dibujo (rendimiento/presupuesto.gd).
const PREFIJOS_VENTANA: Array[String] = ["juego/arte/", "juego/escenas/", "juego/scripts/escenario/", "juego/project.godot",
		"juego/pruebas/rendimiento/presupuesto"]


## {nombre: Array[String] de guiones} de las líneas «@nombre = …».
static func bloques(texto: String) -> Dictionary:
	var res := {}
	for linea: String in texto.split("\n"):
		var l := linea.split("#")[0].strip_edges()
		if not l.begins_with("@") or not "=" in l:
			continue
		var partes := l.split("=")
		res[partes[0].strip_edges().trim_prefix("@")] = _nombres(partes[1])
	return res


static func _nombres(texto: String) -> Array[String]:
	var res: Array[String] = []
	for g: String in texto.strip_edges().split(" ", false):
		res.append(g)
	return res


## Filas [prefijo, Array[String] de guiones] del texto de cobertura.txt.
static func leer(texto: String) -> Array:
	var filas: Array = []
	for linea: String in texto.split("\n"):
		var l := linea.split("#")[0].strip_edges()
		if l == "" or not "|" in l:
			continue
		var partes := l.split("|")
		filas.append([partes[0].strip_edges(), _nombres(partes[1])])
	return filas


## Normaliza una ruta de git: sin «.uid» ni «.import» (van siempre con su archivo).
static func _limpia(ruta: String) -> String:
	for sufijo: String in [".uid", ".import"]:
		if ruta.ends_with(sufijo):
			return ruta.trim_suffix(sufijo)
	return ruta


## Guiones de un bloque, o el propio nombre si es un guion.
static func _expandir(nombre: String, definidos: Dictionary) -> Array:
	if nombre.begins_with("@"):
		return definidos.get(nombre.trim_prefix("@"), [])
	return [nombre]


## → {guiones: Array[String] (ordenados, solo existentes), motivo: String}
## «pedidos»: nombres de bloques que se pasan hayan cambiado o no sus archivos.
static func elegir(cambios: PackedStringArray, filas: Array, todos: Array[String], definidos: Dictionary,
		pedidos: Array[String]) -> Dictionary:
	var elegidos := {}
	var huerfanos := sin_fila(cambios, filas)
	for c: String in cambios:
		var ruta := _limpia(c)
		if ruta.begins_with(CARPETA_GUIONES) and ruta.ends_with(".gd"):
			var propio := ruta.trim_prefix(CARPETA_GUIONES).get_basename()
			if propio in todos:
				elegidos[propio] = true
		for fila: Array in filas:
			if not ruta.begins_with(fila[0] as String):
				continue
			for nombre: String in fila[1]:
				if nombre != NADA:
					for g: String in _expandir(nombre, definidos):
						elegidos[g] = true
	for b: String in pedidos:
		for g: String in definidos.get(b, []):
			elegidos[g] = true
	# El humo acompaña a cualquier tirada que juegue algo.
	if not elegidos.is_empty() or not huerfanos.is_empty() or not pedidos.is_empty():
		for g: String in definidos.get(HUMO, []):
			elegidos[g] = true
	var lista: Array[String] = []
	for g: String in elegidos:
		if g in todos:
			lista.append(g)
	lista.sort()
	var motivo := "%d archivos cambiados" % cambios.size()
	if not pedidos.is_empty():
		motivo += ", bloques " + " ".join(pedidos)
	if not huerfanos.is_empty():
		motivo += "; %s no está en cobertura.txt" % huerfanos[0]
	return {"guiones": lista, "motivo": motivo}


## Â¿Toca arte o niveles?
static func pide_ventana(cambios: PackedStringArray) -> bool:
	for c: String in cambios:
		if PREFIJOS_VENTANA.any(func(p: String) -> bool: return c.begins_with(p)):
			return true
	return false


## Archivos de `juego/` que no encajan en ninguna fila (los guiones se responden solos).
static func sin_fila(rutas: PackedStringArray, filas: Array) -> Array[String]:
	var res: Array[String] = []
	for c: String in rutas:
		var ruta := _limpia(c)
		if not ruta.begins_with(RAIZ_JUEGO) or ruta.begins_with(CARPETA_GUIONES):
			continue
		if not filas.any(func(fila: Array) -> bool: return ruta.begins_with(fila[0] as String)):
			res.append(ruta)
	return res


## Guiones que no salen en ninguna fila (para la unitaria que obliga a mantener el mapa) y guiones o bloques
## nombrados que no existen.
static func huecos(filas: Array, todos: Array[String], definidos: Dictionary) -> Dictionary:
	var citados := {}
	var inventados: Array[String] = []
	for fila: Array in filas:
		for nombre: String in fila[1]:
			if nombre == NADA:
				continue
			if nombre.begins_with("@") and not definidos.has(nombre.trim_prefix("@")):
				inventados.append(nombre)
			for g: String in _expandir(nombre, definidos):
				citados[g] = true
				if not g in todos:
					inventados.append(g)
	for b: String in definidos:
		for g: String in definidos[b]:
			if not g in todos:
				inventados.append(g)
	var sueltos: Array[String] = []
	for g: String in todos:
		if not citados.has(g):
			sueltos.append(g)
	return {"sin_fila": sueltos, "inexistentes": inventados}


## Orden de lanzamiento: los más largos primero, para que ninguno alargue la cola al final. Un guion sin medida (nuevo)
## va delante, por si es largo: antes los de «primeros», después por nombre; los medidos, de más a menos segundos.
static func ordenar(lista: Array[String], duraciones: Dictionary, primeros: Array[String]) -> Array[String]:
	var res: Array[String] = lista.duplicate()
	res.sort_custom(func(a: String, b: String) -> bool:
		if duraciones.has(a) != duraciones.has(b):
			return not duraciones.has(a)
		if duraciones.has(a) and duraciones[a] != duraciones[b]:
			return duraciones[a] > duraciones[b]
		var ia := primeros.find(a)
		var ib := primeros.find(b)
		if ia >= 0 or ib >= 0:
			return ia >= 0 and (ib < 0 or ia < ib)
		return a < b)
	return res
