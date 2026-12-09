extends "res://pruebas/prueba.gd"
## Salud general del proyecto: todos los scripts compilan (con los tipos obligatorios: una variable sin tipo es
## un error, ver project.godot), todas las escenas se cargan e instancian, las escenas del juego no llevan
## código de pruebas, los controles tienen teclado y mando, y cada evento de sonido tiene algo que sonar.


func prueba_scripts_compilan() -> void:
	for ruta in _archivos("res://scripts", ".gd") + _archivos("res://utilidades", ".gd") + _archivos("res://pruebas", ".gd"):
		var s := load(ruta) as GDScript
		comprobar(s != null and s.can_instantiate(), "compila %s" % ruta)


func prueba_escenas_se_instancian() -> void:
	for ruta in _archivos("res://escenas", ".tscn"):
		var escena := load(ruta) as PackedScene
		comprobar(escena != null, "se carga %s" % ruta)
		if escena:
			var n := escena.instantiate()
			comprobar(n != null, "se instancia %s" % ruta)
			if n:
				n.free()


func prueba_escenas_sin_codigo_de_pruebas() -> void:
	for ruta in _archivos("res://escenas", ".tscn"):
		var texto := FileAccess.get_file_as_string(ruta)
		comprobar(not texto.contains("res://pruebas/"), "%s no usa nada de pruebas/" % ruta)


func prueba_tipado_obligatorio() -> void:
	iguales(ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration"), 2,
			"declarar sin tipo es un error de compilación")


func prueba_controles() -> void:
	# Acción → [necesita tecla, necesita botón o eje de mando]
	var acciones := {
		&"mover_izq": true, &"mover_der": true, &"mover_arriba": true, &"mover_abajo": true,
		&"saltar": true, &"rodar": true, &"atacar": true, &"defender": true, &"fijar": true,
		&"fijar_izq": true, &"fijar_der": true, &"zoom_cerca": true, &"zoom_lejos": true, &"volver": true, &"reiniciar": true, &"pausa": true, &"equipo": true,
		&"interactuar": true, &"confirmar": true,
	}
	for a: StringName in acciones:
		comprobar(InputMap.has_action(a), "existe la acción «%s»" % a)
		if not InputMap.has_action(a):
			continue
		var tecla := false
		var mando := false
		for ev: InputEvent in InputMap.action_get_events(a):
			tecla = tecla or ev is InputEventKey
			mando = mando or ev is InputEventJoypadButton or ev is InputEventJoypadMotion
		comprobar(tecla, "«%s» tiene tecla" % a)
		comprobar(mando, "«%s» tiene botón de mando" % a)
	comprobar(_tiene_boton(&"volver", JOY_BUTTON_B), "círculo / B cierra menús («volver»)")
	comprobar(_tiene_boton(&"equipo", JOY_BUTTON_Y), "triángulo / Y abre el equipo")
	comprobar(_tiene_boton(&"pausa", JOY_BUTTON_START), "Start pausa")
	comprobar(_tiene_boton(&"interactuar", JOY_BUTTON_Y), "Y interactúa (el mismo botón que el equipo; lo resuelve Interfaz)")
	comprobar(_tiene_boton(&"confirmar", JOY_BUTTON_A), "A confirma en los paneles")


func prueba_sonidos() -> void:
	var s: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"Sonidos")
	comprobar(s != null, "existe el autoload Sonidos")
	if not s:
		return
	for ev: StringName in s.EVENTOS:
		var banco: Array = s._bancos.get(ev, [])
		comprobar(not banco.is_empty(), "el evento «%s» tiene sonido (real o provisional)" % ev)


func _tiene_boton(accion: StringName, boton: JoyButton) -> bool:
	for ev: InputEvent in InputMap.action_get_events(accion):
		if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == boton:
			return true
	return false


func _archivos(carpeta: String, extension: String) -> Array[String]:
	var lista: Array[String] = []
	for f in ResourceLoader.list_directory(carpeta):
		if f.ends_with("/"):
			lista.append_array(_archivos(carpeta.path_join(f.trim_suffix("/")), extension))
		elif f.ends_with(extension):
			lista.append(carpeta.path_join(f))
	return lista


## El juego arranca en el menú de inicio (elegir tutorial o demo); «--demo» va directo a la demo, «--tutorial» al
## tutorial, y los guiones del piloto a la escena para la que se escribieron (tarea tutorial-v1).
func prueba_escena_inicial() -> void:
	var arranque := load("res://scripts/nucleo/arranque.gd") as GDScript
	iguales(ProjectSettings.get_setting("application/run/main_scene"), "res://escenas/menu_inicio.tscn",
			"la escena principal es el menú de inicio")
	iguales(arranque.escena_inicial(PackedStringArray()), "res://escenas/menu_inicio.tscn", "sin opciones, el menú")
	iguales(arranque.escena_inicial(PackedStringArray(["--tutorial"])), "res://escenas/tutorial.tscn",
			"con --tutorial, el tutorial")
	iguales(arranque.escena_inicial(PackedStringArray(["--demo"])), "res://escenas/demo.tscn", "con --demo, la demo")
	iguales(arranque.escena_inicial(PackedStringArray(["--piloto", "--guion=zoom"])), "res://escenas/demo.tscn",
			"los guiones de siempre, en la demo")
	iguales(arranque.escena_inicial(PackedStringArray(["--piloto", "--guion=tutorial_recorrido"])),
			"res://escenas/tutorial.tscn", "los guiones «tutorial_*», en el tutorial")


## Menú de inicio: dos botones, Tutorial (con el foco, para el mando) y Demo, cada uno hacia su escena, y con texto.
func prueba_menu_inicio() -> void:
	var escena := load("res://escenas/menu_inicio.tscn") as PackedScene
	comprobar(escena != null, "existe el menú de inicio")
	if escena == null:
		return
	var menu := escena.instantiate()
	var botones: Array[Button] = []
	for n: Node in menu.find_children("*", "Button", true, false):
		botones.append(n as Button)
	iguales(botones.size(), 2, "el menú tiene dos botones")
	var destinos: Array[String] = []
	for b: Button in botones:
		destinos.append(String(b.get_meta(&"escena", "")))
	iguales(destinos, ["res://escenas/tutorial.tscn", "res://escenas/demo.tscn"],
			"el primero lleva al tutorial y el segundo a la demo")
	menu.free()
