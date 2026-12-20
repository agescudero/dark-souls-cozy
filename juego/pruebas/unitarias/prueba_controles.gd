extends "res://pruebas/prueba.gd"
## Mapa de botones (autoload Controles; tarea curar-tutorial-esperanza-menus, CA5): pausa en Back / Select, equipo en
## Start, Y para interactuar o curar (F en teclado) y reiniciar fuera del mando (solo R y la opción de la pausa).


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
