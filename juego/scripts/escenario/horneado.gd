class_name Horneado
extends Object
## Lee y escribe el terreno horneado (juego/datos/horneado/): un .res por tramo y un índice con la firma y el resumen de
## cada archivo (tarea arranque-suelo). Funciones estáticas puras: no guarda nada y no nombra ni al nivel ni a los tramos
## (dos scripts que se nombran el uno al otro no se liberan al cerrar).
##
## La firma junta la lista de tramos y el contenido de los fuentes que producen el terreno. Si no coincide, falta un
## archivo o está tocado, no se lee nada y el nivel se calcula como siempre. En el juego exportado los fuentes van
## compilados y no se pueden leer: se confía en lo horneado (la unitaria prueba_horneado lo vigila antes de exportar).

const CARPETA := "res://datos/horneado"
const INDICE := "indice.json"
const FUENTES := "res://scripts/escenario"
## Fuentes (por el principio del nombre) que deciden cómo sale el terreno. De más solo obliga a hornear otra vez.
const PREFIJOS: Array[String] = ["campo_", "mapa_", "tramo", "constructor_terreno", "constructor_bosque",
		"nivel_por_tramos", "nivel_tutorial", "geometria", "horneado", "terreno_horneado"]


## «tramos»: por cada uno, [nombre, ruta de su script, desplazamiento].
static func firma(tramos: Array) -> String:
	var nombres := Array(DirAccess.get_files_at(FUENTES))
	nombres.sort()
	var partes := PackedStringArray([str(tramos)])
	for n: String in nombres:
		if n.ends_with(".gd") and PREFIJOS.any(func(p: String) -> bool: return n.begins_with(p)):
			# Sin retornos de carro: la firma es la misma en un clon con otros finales de línea.
			partes.append(n + FileAccess.get_file_as_string(FUENTES.path_join(n)).replace("\r", "").md5_text())
	return "\n".join(partes).md5_text()


## Nombre del tramo → TerrenoHorneado. Vacío (con un aviso) si no vale todo.
static func leer(carpeta: String, tramos: Array) -> Dictionary:
	var rutas := comprobar(carpeta, tramos)
	var leidos := {}
	for nombre: String in rutas:
		var h := ResourceLoader.load(rutas[nombre]) as TerrenoHorneado
		if h == null or not h.completo:
			return _no_vale(carpeta, "%s no se lee" % (rutas[nombre] as String).get_file())
		leidos[nombre] = h
	return leidos


## Nombre del tramo → ruta de su archivo, sin leerlos. Vacío (con un aviso) si no vale todo.
static func comprobar(carpeta: String, tramos: Array) -> Dictionary:
	var en_editor := OS.has_feature("editor")
	var indice: Variant = null
	if FileAccess.file_exists(carpeta.path_join(INDICE)):
		var json := JSON.new()  # JSON.parse_string daría un ERROR con un índice roto
		if json.parse(FileAccess.get_file_as_string(carpeta.path_join(INDICE))) == OK:
			indice = json.data
	if not indice is Dictionary or not (indice as Dictionary).get("archivos") is Dictionary:
		return _no_vale(carpeta, "falta el índice o está roto")
	var datos := indice as Dictionary
	if en_editor and datos.get("firma") != firma(tramos):
		return _no_vale(carpeta, "los fuentes o los tramos han cambiado")
	var leidos := {}
	for t: Array in tramos:
		var archivo := "%s.res" % t[0]
		var ruta := carpeta.path_join(archivo)
		# El resumen se mira antes de cargar: Godot daría un ERROR con un archivo a medias.
		if not ResourceLoader.exists(ruta) or (en_editor and FileAccess.get_md5(ruta) != (datos["archivos"] as Dictionary).get(archivo)):
			return _no_vale(carpeta, "%s falta o está tocado" % archivo)
		leidos[t[0]] = ruta
	return leidos


## «horneados»: nombre del tramo → TerrenoHorneado ya lleno.
static func guardar(carpeta: String, tramos: Array, horneados: Dictionary) -> Error:
	var error := DirAccess.make_dir_recursive_absolute(carpeta)
	if error != OK:
		return error
	var archivos := {}
	for t: Array in tramos:
		var h := horneados[t[0]] as TerrenoHorneado
		h.completo = true
		var archivo := "%s.res" % t[0]
		error = ResourceSaver.save(h, carpeta.path_join(archivo), ResourceSaver.FLAG_COMPRESS)
		if error != OK:
			return error
		archivos[archivo] = FileAccess.get_md5(carpeta.path_join(archivo))
	var indice := FileAccess.open(carpeta.path_join(INDICE), FileAccess.WRITE)
	if indice == null:
		return FileAccess.get_open_error()
	indice.store_string(JSON.stringify({"firma": firma(tramos), "archivos": archivos}, "\t") + "\n")
	return OK


static func _no_vale(carpeta: String, motivo: String) -> Dictionary:
	push_warning("Terreno sin hornear (%s: %s). Se calcula al arrancar; para hornearlo, hornear.bat." % [carpeta, motivo])
	return {}
