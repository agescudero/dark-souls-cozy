extends "res://pruebas/prueba.gd"
## Entradas y textos: mapa de botones, iconos de botón y textos del juego.


# ══ de prueba_controles ══
func _botones(accion: StringName) -> Array[int]:
	var b: Array[int] = []
	if InputMap.has_action(accion):
		for e: InputEvent in InputMap.action_get_events(accion):
			if e is InputEventJoypadButton:
				b.append((e as InputEventJoypadButton).button_index)
	return b


func _teclas(accion: StringName) -> Array[int]:
	var t: Array[int] = []
	if InputMap.has_action(accion):
		for e: InputEvent in InputMap.action_get_events(accion):
			if e is InputEventKey:
				t.append((e as InputEventKey).physical_keycode)
	return t


func prueba_menus() -> void:
	iguales(_botones(&"pausa"), [JOY_BUTTON_BACK] as Array[int], "la pausa va en Back / Select (no en Start)")
	iguales(_botones(&"equipo"), [JOY_BUTTON_START] as Array[int], "el equipo va en Start (no en Y)")
	comprobar(KEY_ESCAPE in _teclas(&"pausa") and KEY_P in _teclas(&"pausa"), "en teclado, la pausa sigue en Esc y P")
	comprobar(KEY_I in _teclas(&"equipo") and KEY_TAB in _teclas(&"equipo"), "en teclado, el equipo sigue en I y Tab")


func prueba_reiniciar_sin_mando() -> void:
	iguales(_botones(&"reiniciar"), [] as Array[int], "reiniciar no tiene botón de mando")
	iguales(_teclas(&"reiniciar"), [KEY_R] as Array[int], "reiniciar sigue en la tecla R")


func prueba_y_interactua_o_cura() -> void:
	iguales(_botones(&"interactuar"), [JOY_BUTTON_Y] as Array[int], "Y interactúa")
	iguales(_botones(&"curar"), [JOY_BUTTON_Y] as Array[int], "Y también cura (si no hay nada delante)")
	iguales(_teclas(&"interactuar"), [KEY_E] as Array[int], "en teclado se interactúa con E")
	iguales(_teclas(&"curar"), [KEY_F] as Array[int], "en teclado se cura con F")


func _raton(accion: StringName) -> Array[int]:
	var r: Array[int] = []
	if InputMap.has_action(accion):
		for e: InputEvent in InputMap.action_get_events(accion):
			if e is InputEventMouseButton:
				r.append((e as InputEventMouseButton).button_index)
	return r


func _ejes(accion: StringName) -> Array[int]:
	var r: Array[int] = []
	if InputMap.has_action(accion):
		for e: InputEvent in InputMap.action_get_events(accion):
			if e is InputEventJoypadMotion:
				r.append((e as InputEventJoypadMotion).axis)
	return r


func prueba_atuendo_en_cruceta_y_flechas() -> void:
	iguales(_botones(&"atuendo_sig"), [JOY_BUTTON_DPAD_RIGHT] as Array[int], "cruceta → pasa al atuendo siguiente")
	iguales(_botones(&"atuendo_ant"), [JOY_BUTTON_DPAD_LEFT] as Array[int], "cruceta ← pasa al atuendo anterior")
	iguales(_teclas(&"atuendo_sig"), [KEY_RIGHT] as Array[int], "en teclado, → atuendo siguiente")
	iguales(_teclas(&"atuendo_ant"), [KEY_LEFT] as Array[int], "en teclado, ← atuendo anterior")


func prueba_fijado_solo_con_stick_y_rueda() -> void:
	for a: StringName in [&"fijar_izq", &"fijar_der"]:
		iguales(_botones(a), [] as Array[int], "«%s» ya no usa la cruceta" % a)
		iguales(_teclas(a), [] as Array[int], "«%s» ya no usa las flechas" % a)
		iguales(_ejes(a), [JOY_AXIS_RIGHT_X] as Array[int], "«%s» va en el stick derecho" % a)
	iguales(_raton(&"rueda_abajo"), [MOUSE_BUTTON_WHEEL_DOWN] as Array[int], "rueda abajo: fijado siguiente (o zoom)")
	iguales(_raton(&"rueda_arriba"), [MOUSE_BUTTON_WHEEL_UP] as Array[int], "rueda arriba: fijado anterior (o zoom)")
	iguales(_raton(&"zoom_cerca"), [] as Array[int], "el zoom ya no cuelga de la rueda directamente")
	iguales(_teclas(&"zoom_cerca"), [KEY_PAGEUP] as Array[int], "Re Pág sigue acercando")
	iguales(_teclas(&"zoom_lejos"), [KEY_PAGEDOWN] as Array[int], "Av Pág sigue alejando")
	iguales(_ejes(&"zoom_cerca"), [JOY_AXIS_RIGHT_Y] as Array[int], "el stick derecho ↑ sigue acercando")


# ══ de prueba_iconos ══
func _iconos() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"IconosEntrada")


func prueba_formatear() -> void:
	var ic := _iconos()
	comprobar(ic != null, "existe el autoload IconosEntrada")
	if not ic:
		return
	iguales(ic.formatear("Pulsa {atacar}"), "Pulsa [img=30x30]res://ui/iconos/xbox/x.svg[/img]",
			"«{atacar}» es el icono de X de Xbox")
	iguales(ic.formatear("{bloquear} Protegerte"), "[img=30x30]res://ui/iconos/xbox/rt.svg[/img] Protegerte",
			"«{bloquear}» es RT (la guardia del juego), no LB")
	iguales(ic.formatear("Sin marcas"), "Sin marcas", "un texto sin marcas no cambia")
	iguales(ic.formatear("Pulsa {inventada} ya"), "Pulsa {inventada} ya", "una marca desconocida se deja tal cual (y avisa)")
	iguales(ic.formatear_para("{interactuar} Leer", ic.Familia.TECLADO), "[b]E[/b] Leer",
			"sin iconos de teclado, se escribe la tecla")


## Cada marca de Xbox tiene su SVG, y las tres familias tienen las mismas marcas.
func prueba_tablas_completas() -> void:
	var ic := _iconos()
	if not ic:
		return
	var xbox: Dictionary = ic.TABLAS[ic.Familia.XBOX]
	for marca: StringName in xbox:
		comprobar(ic.ruta_icono(xbox[marca], ic.Familia.XBOX) != "", "«{%s}» tiene icono de Xbox" % marca)
		for f: int in [ic.Familia.PLAYSTATION, ic.Familia.TECLADO]:
			comprobar((ic.TABLAS[f] as Dictionary).has(marca), "«{%s}» está en la tabla de %s" % [marca, ic.Familia.keys()[f]])
	for nombre: String in ["a", "b", "x", "y", "lb", "rb", "rt", "stick", "start", "back"]:
		comprobar(ResourceLoader.exists("res://ui/iconos/xbox/%s.svg" % nombre), "existe el icono %s.svg" % nombre)


## Marcas de los botones nuevos (curar-tutorial-esperanza-menus): Y cura, Start es el equipo y Back la pausa.
func prueba_marcas_de_menu_y_curar() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear("{curar}"), "[img=30x30]res://ui/iconos/xbox/y.svg[/img]", "«{curar}» es Y")
	iguales(ic.formatear("{equipo}"), "[img=30x30]res://ui/iconos/xbox/start.svg[/img]", "«{equipo}» es Start")
	iguales(ic.formatear("{pausa}"), "[img=30x30]res://ui/iconos/xbox/back.svg[/img]", "«{pausa}» es Back")
	iguales(ic.formatear_para("{curar}", ic.Familia.TECLADO), "[b]F[/b]", "en teclado, «{curar}» es F")


## Marca {fijar} (tarea pulido-tutorial): R3 en Xbox (icono propio), «R3» escrito en PlayStation y Q en teclado.
func prueba_marca_fijar() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear("{fijar}"), "[img=30x30]res://ui/iconos/xbox/r3.svg[/img]", "«{fijar}» es R3 en Xbox")
	iguales(ic.formatear_para("{fijar}", ic.Familia.PLAYSTATION), "[b]R3[/b]", "en PlayStation se escribe R3")
	iguales(ic.formatear_para("{fijar}", ic.Familia.TECLADO), "[b]Q[/b]", "en teclado, «{fijar}» es Q")
	comprobar(ResourceLoader.exists("res://ui/iconos/xbox/r3.svg"), "existe el icono r3.svg")


func prueba_familia_cambiada() -> void:
	var ic := _iconos()
	if not ic:
		return
	var avisos: Array[int] = []
	var al_cambiar := func(f: int) -> void: avisos.append(f)
	ic.familia_cambiada.connect(al_cambiar)
	ic.familia_actual = ic.Familia.PLAYSTATION
	iguales(ic.formatear("{atacar}"), "[b]▢[/b]", "con PlayStation, atacar es el cuadrado")
	ic.familia_actual = ic.Familia.PLAYSTATION
	ic.familia_actual = ic.Familia.XBOX
	ic.familia_cambiada.disconnect(al_cambiar)
	iguales(avisos.size(), 2, "familia_cambiada avisa solo cuando cambia de verdad")


## Marca {atuendo} (tarea atuendo-rapido): la cruceta ← → en Xbox (icono propio), «◀ ▶» en PlayStation y «← →» en teclado.
func prueba_marca_atuendo() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear_para("{atuendo}", ic.Familia.XBOX), "[img=30x30]res://ui/iconos/xbox/cruceta_lr.svg[/img]", "«{atuendo}» es la cruceta en Xbox")
	iguales(ic.formatear_para("{atuendo}", ic.Familia.PLAYSTATION), "[b]◀ ▶[/b]", "en PlayStation se escribe ◀ ▶")
	iguales(ic.formatear_para("{atuendo}", ic.Familia.TECLADO), "[b]← →[/b]", "en teclado, «{atuendo}» es ← →")
	comprobar(ResourceLoader.exists("res://ui/iconos/xbox/cruceta_lr.svg"), "existe el icono cruceta_lr.svg")


# ══ de prueba_textos ══
const CSV := "res://datos/textos.csv"
## Las claves del prompt (apartado 8) con los cambios del SPEC: fuera tut_bloqueo y ui_continuar. Fuera también
## tut_proteger y tut_contraatacar (la lección de bloqueo se quitó en curar-tutorial-esperanza-menus).
const CLAVES := [&"tut_mover", &"tut_recoger", &"tut_equipado", &"tut_desarmado",
		&"tut_atacar", &"esperanza_01", &"tut_curar", &"ui_cerrar",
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


# ══ Rótulo de zona (t5-titulo-caido) ══
func prueba_rotulo_de_zona() -> void:
	comprobar(RotuloZona.COLOR != Color.WHITE and RotuloZona.COLOR.b < 0.95, "el rótulo es hueso, nunca blanco puro")
	comprobar(not RotuloZona.debe_esperar(false, false, false, 0.0, false), "sin nada encima, el rótulo sale")
	comprobar(RotuloZona.debe_esperar(true, false, false, 0.0, false), "espera a un mensaje narrativo")
	comprobar(RotuloZona.debe_esperar(false, true, false, 0.0, false), "espera a un panel")
	comprobar(RotuloZona.debe_esperar(false, false, true, 0.0, false), "espera a las barras de cine")
	comprobar(RotuloZona.debe_esperar(false, false, false, 1.0, false), "espera al fundido a negro")
	comprobar(RotuloZona.debe_esperar(false, false, false, 0.0, true), "espera a la pausa")
	var csv := FileAccess.get_file_as_string("res://datos/textos.csv")
	comprobar("\nt5_titulo,El Descenso de los Caídos" in csv, "textos.csv tiene el título del tramo 5")
