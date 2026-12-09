extends "res://pruebas/prueba.gd"
## Textos del tutorial (datos/textos.csv; tutorial-v1, CA6): están todas las claves, se traducen, sus marcas de botón
## existen, y los scripts y la escena del tutorial no llevan texto visible escrito a mano.

const CSV := "res://datos/textos.csv"
## Las claves del prompt (apartado 8) con los cambios del SPEC: fuera tut_bloqueo y ui_continuar. Fuera también
## tut_proteger y tut_contraatacar (la lección de bloqueo se quitó en curar-tutorial-esperanza-menus).
const CLAVES := [&"tut_mover", &"tut_recoger", &"tut_equipado", &"tut_desarmado", &"tut_leer", &"perg_01_ambiente",
		&"perg_01", &"tut_atacar_recordatorio", &"esperanza_01", &"ui_cerrar",
		&"fin_seccion"]
const FUERA := [&"tut_bloqueo", &"ui_continuar", &"tut_proteger", &"tut_contraatacar"]
const ESCENA := "res://escenas/tutorial.tscn"


func _textos() -> Dictionary:
	var t := {}
	var f := FileAccess.open(CSV, FileAccess.READ)
	if not f:
		return t
	f.get_csv_line()  # cabecera: keys,es
	while not f.eof_reached():
		var linea := f.get_csv_line()
		if linea.size() >= 2 and linea[0] != "":
			t[StringName(linea[0])] = linea[1]
	return t


func prueba_claves_y_traducciones() -> void:
	var t := _textos()
	comprobar(not t.is_empty(), "se lee %s" % CSV)
	for k: StringName in CLAVES:
		comprobar(t.has(k) and String(t[k]).strip_edges() != "", "la clave «%s» tiene texto" % k)
		comprobar(TranslationServer.translate(k) != String(k), "tr(«%s») devuelve el texto, no la clave" % k)
	for k: StringName in FUERA:
		comprobar(not t.has(k), "la clave «%s» ya no existe (no hay panel congelado)" % k)
	var ic: Node = (Engine.get_main_loop() as SceneTree).root.get_node(^"IconosEntrada")
	var marca := RegEx.create_from_string("\\{([a-z_]+)\\}")
	for k: StringName in t:
		for m: RegExMatch in marca.search_all(t[k]):
			comprobar((ic.TABLAS[ic.Familia.XBOX] as Dictionary).has(StringName(m.get_string(1))),
					"la marca %s de «%s» existe" % [m.get_string(), k])


## Scripts del tutorial: los que empiezan por «tutorial_», nivel_tutorial.gd y secuencia_ruinas.gd.
func _scripts_tutorial(carpeta := "res://scripts") -> Array[String]:
	var lista: Array[String] = []
	for f in ResourceLoader.list_directory(carpeta):
		if f.ends_with("/"):
			lista.append_array(_scripts_tutorial(carpeta.path_join(f.trim_suffix("/"))))
		elif f.ends_with(".gd") and (f.begins_with("tutorial_") or f in ["nivel_tutorial.gd", "secuencia_ruinas.gd"]):
			lista.append(carpeta.path_join(f))
	return lista


func prueba_claves_usadas_existen() -> void:
	var t := _textos()
	var scripts := _scripts_tutorial()
	comprobar(scripts.size() >= 2, "hay scripts del tutorial que revisar", str(scripts))
	var uso := RegEx.create_from_string("(?:\\btr|translate)\\(\\s*&?\"([a-z0-9_]+)\"|texto_clave\\s*=\\s*&\"([a-z0-9_]+)\"")
	var usadas := 0
	for ruta in scripts:
		for m: RegExMatch in uso.search_all(FileAccess.get_file_as_string(ruta)):
			var k := m.get_string(1) if m.get_string(1) != "" else m.get_string(2)
			usadas += 1
			comprobar(t.has(StringName(k)), "%s usa la clave «%s», que existe" % [ruta.get_file(), k])
	comprobar(usadas >= 6, "los scripts del tutorial sacan sus textos de textos.csv", "%d usos" % usadas)


## Ningún texto visible escrito a mano: en las llamadas que enseñan texto, solo tr(), claves (&"...") o marcado
## (BBCode, %s, saltos de línea). En la escena, ninguna propiedad «text».
func prueba_sin_texto_a_mano() -> void:
	var enseña := RegEx.create_from_string("mostrar_(aviso|panel|mensaje_narrativo)\\(|\\.text\\s*=|mensaje\\(")
	var literal := RegEx.create_from_string("(?<![&^])\"((?:[^\"\\\\]|\\\\.)*)\"")
	var marcado := RegEx.create_from_string("\\[/?[a-z]+[^\\]]*\\]|%[sd]|\\\\n")
	var letra := RegEx.create_from_string("[A-Za-zÁÉÍÓÚáéíóúÑñ]")
	for ruta in _scripts_tutorial():
		var n := 0
		for linea in FileAccess.get_file_as_string(ruta).split("\n"):
			n += 1
			if linea.strip_edges().begins_with("#") or not enseña.search(linea):
				continue
			var sin_tr := RegEx.create_from_string("(?:\\btr|translate)\\([^)]*\\)").sub(linea, "", true)
			for m: RegExMatch in literal.search_all(sin_tr):
				var resto := marcado.sub(m.get_string(1), "", true)
				comprobar(not letra.search(resto), "%s:%d no escribe texto visible a mano" % [ruta.get_file(), n], linea.strip_edges())
	var escena := FileAccess.get_file_as_string(ESCENA)
	comprobar(not RegEx.create_from_string("(?m)^text\\s*=").search(escena), "tutorial.tscn no lleva textos escritos a mano")
