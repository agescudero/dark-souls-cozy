extends "res://pruebas/prueba.gd"
## Conocimiento al día (ia/conocimiento/, ver ia/comandos/mantener_conocimiento.md): cada archivo del juego y del arte
## aparece en alguna ficha de estructura, cada ficha está en su índice y los enlaces entre fichas no están rotos.
## Así, al añadir un script, una escena, un sombreador, un guion o un script de Blender, la batería obliga a
## documentarlo donde lo buscará la próxima sesión. Lee archivos de fuera del proyecto Godot (la raíz del repo), solo
## como texto.
##
## Un archivo cuenta como citado si su nombre aparece entre comillas invertidas (`nivel.gd`) o tras una barra
## (`trono/trono_v1.py`); los guiones y las unitarias, por su nombre sin extensión (`caida`).

## Carpetas que no se recorren (versiones antiguas, cachés).
const IGNORADAS: Array[String] = ["historico", "__pycache__", ".godot"]

var _raiz := ""


func _init() -> void:
	_raiz = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()


func prueba_archivos_en_fichas_de_estructura() -> void:
	var texto := _texto_de_fichas(_raiz.path_join("ia/conocimiento/estructura"))
	comprobar(texto != "", "hay fichas en ia/conocimiento/estructura/")
	if texto == "":
		return
	var faltan: Array[String] = []
	var con_extension: Array[String] = []
	con_extension.append_array(_buscar("juego/scripts", [".gd"]))
	con_extension.append_array(_buscar("juego/escenas", [".tscn"]))
	con_extension.append_array(_buscar("juego/arte", [".gd", ".gdshader", ".gdshaderinc"]))
	con_extension.append_array(_buscar("juego/utilidades", [".gd"]))
	con_extension.append_array(_buscar("arte", [".py"]))
	for ruta: String in con_extension:
		var nombre := ruta.get_file()
		if not (texto.contains("`%s`" % nombre) or texto.contains("/%s`" % nombre)):
			faltan.append(ruta)
	var pruebas: Array[String] = []
	pruebas.append_array(_buscar("juego/pruebas/guiones", [".gd"]))
	pruebas.append_array(_buscar("juego/pruebas/unitarias", [".gd"]))
	for ruta: String in pruebas:
		if not texto.contains("`%s`" % ruta.get_file().get_basename()):
			faltan.append(ruta)
	comprobar(faltan.is_empty(), "cada archivo del juego y del arte está en su ficha de ia/conocimiento/estructura/",
			"faltan: " + ", ".join(faltan))


func prueba_fichas_en_su_indice() -> void:
	for carpeta: String in ["mecanicas", "estructura"]:
		var dir := _raiz.path_join("ia/conocimiento").path_join(carpeta)
		var indice := FileAccess.get_file_as_string(dir.path_join("INDICE.md"))
		comprobar(indice != "", "existe ia/conocimiento/%s/INDICE.md" % carpeta)
		var fuera: Array[String] = []
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".md") and f != "INDICE.md" and not indice.contains("(%s)" % f):
				fuera.append(f)
		comprobar(fuera.is_empty(), "todas las fichas de %s están en su índice" % carpeta, ", ".join(fuera))


func prueba_enlaces_entre_fichas() -> void:
	var enlace := RegEx.create_from_string("\\]\\(([^)#<>]+\\.md)\\)")
	var rotos: Array[String] = []
	for carpeta: String in ["mecanicas", "estructura"]:
		var dir := _raiz.path_join("ia/conocimiento").path_join(carpeta)
		for f: String in DirAccess.get_files_at(dir):
			if not f.ends_with(".md"):
				continue
			var texto := FileAccess.get_file_as_string(dir.path_join(f))
			for m: RegExMatch in enlace.search_all(texto):
				var destino := dir.path_join(m.get_string(1)).simplify_path()
				if not FileAccess.file_exists(destino):
					rotos.append("%s/%s → %s" % [carpeta, f, m.get_string(1)])
	comprobar(rotos.is_empty(), "los enlaces entre fichas de conocimiento llevan a fichas que existen", ", ".join(rotos))


## Todo el texto de las fichas .md de una carpeta, junto.
func _texto_de_fichas(dir: String) -> String:
	var texto := ""
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".md"):
			texto += FileAccess.get_file_as_string(dir.path_join(f)) + "\n"
	return texto


## Rutas (relativas a la raíz del repo) de los archivos con esas extensiones bajo «carpeta», recursivo.
func _buscar(carpeta: String, extensiones: Array[String]) -> Array[String]:
	var lista: Array[String] = []
	var dir := _raiz.path_join(carpeta)
	if not DirAccess.dir_exists_absolute(dir):
		return lista
	for f: String in DirAccess.get_files_at(dir):
		for ext: String in extensiones:
			if f.ends_with(ext):
				lista.append(carpeta.path_join(f))
				break
	for d: String in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d in IGNORADAS:
			continue
		lista.append_array(_buscar(carpeta.path_join(d), extensiones))
	return lista
