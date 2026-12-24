extends RefCounted
## Qué guiones del piloto hay que pasar según lo que se ha cambiado (opción «cambios» de pruebas.bat).
## Lógica pura, sin motor ni git: el ejecutor le da la lista de archivos cambiados y el mapa de `cobertura.txt`.
##
## Formato de cobertura.txt: una fila por línea, «prefijo de ruta desde la raíz del repo | guiones separados por
## espacios». Comentarios con «#». Un prefijo sirve para una carpeta («juego/scripts/combate/») o para un archivo y sus
## parecidos («juego/scripts/personajes/esqueleto» cubre esqueleto.gd y esqueleto_mago.gd). Guiones especiales:
##   *  → toda la batería (cambio transversal)      -  → ningún guion (solo las unitarias, que siempre van)
## Se unen los guiones de todas las filas que encajan. Un archivo bajo `juego/` que no encaja en ninguna fila obliga a
## pasar todo (más vale pasar de más que dejar algo sin probar); los de fuera de `juego/` no cuentan salvo que encajen.
## Un guion cambiado (`juego/pruebas/guiones/<x>.gd`) se pasa a sí mismo.

const TODO := "*"
const NADA := "-"
const RAIZ_JUEGO := "juego/"
const CARPETA_GUIONES := "juego/pruebas/guiones/"


## Filas [prefijo, Array[String] de guiones] del texto de cobertura.txt.
static func leer(texto: String) -> Array:
	var filas: Array = []
	for linea: String in texto.split("\n"):
		var l := linea.split("#")[0].strip_edges()
		if l == "" or not "|" in l:
			continue
		var partes := l.split("|")
		var nombres: Array[String] = []
		for g: String in partes[1].strip_edges().split(" ", false):
			nombres.append(g)
		filas.append([partes[0].strip_edges(), nombres])
	return filas


## Normaliza una ruta de git: sin «.uid» ni «.import» (van siempre con su archivo).
static func _limpia(ruta: String) -> String:
	for sufijo: String in [".uid", ".import"]:
		if ruta.ends_with(sufijo):
			return ruta.trim_suffix(sufijo)
	return ruta


## → {completa: bool, guiones: Array[String] (ordenados, solo existentes), motivo: String}
static func elegir(cambios: PackedStringArray, filas: Array, todos: Array[String]) -> Dictionary:
	var elegidos := {}
	var sin_fila: Array[String] = []
	for c: String in cambios:
		var ruta := _limpia(c)
		if ruta.begins_with(CARPETA_GUIONES) and ruta.ends_with(".gd"):
			elegidos[ruta.trim_prefix(CARPETA_GUIONES).get_basename()] = true
		var encajo := ruta.begins_with(CARPETA_GUIONES)  # un guion o su carpeta ya es una respuesta
		for fila: Array in filas:
			if not ruta.begins_with(fila[0] as String):
				continue
			encajo = true
			for g: String in fila[1]:
				if g == TODO:
					return {"completa": true, "guiones": todos.duplicate(), "motivo": "%s es transversal" % ruta}
				if g != NADA:
					elegidos[g] = true
		if not encajo and ruta.begins_with(RAIZ_JUEGO):
			sin_fila.append(ruta)
	if not sin_fila.is_empty():
		return {"completa": true, "guiones": todos.duplicate(),
				"motivo": "%s no está en cobertura.txt" % sin_fila[0]}
	var lista: Array[String] = []
	for g: String in elegidos:
		if g in todos:
			lista.append(g)
	lista.sort()
	return {"completa": false, "guiones": lista, "motivo": "%d archivos cambiados" % cambios.size()}


## Guiones que no salen en ninguna fila (para la unitaria que obliga a mantener el mapa) y nombres que no existen.
static func huecos(filas: Array, todos: Array[String]) -> Dictionary:
	var citados := {}
	var inventados: Array[String] = []
	for fila: Array in filas:
		for g: String in fila[1]:
			if g == TODO or g == NADA:
				continue
			citados[g] = true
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
