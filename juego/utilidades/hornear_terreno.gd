extends SceneTree
## Calcula el terreno de todos los tramos del tutorial y lo guarda en datos/horneado/ (tarea arranque-suelo). Se lanza con
## hornear.bat, desde la raíz del repo, después de cambiar un mapa o un constructor del suelo, el relieve o el bosque.
## Monta los tramos como la carga por partes, sin dar el nivel por completado: no empieza nada de la partida.
## Sin tipos de clases del juego: este guion se compila antes de que existan los autoloads.


func _initialize() -> void:
	_hornear.call_deferred()


func _hornear() -> void:
	await process_frame
	var escena: Node = (load("res://escenas/tutorial.tscn") as PackedScene).instantiate()
	var nivel: Node = null
	for n: Node in escena.find_children("*", "Node3D", true, false):
		if n.has_method(&"separar_tramos"):
			nivel = n
			break
	if nivel == null:
		print("ERROR: escenas/tutorial.tscn no tiene un nivel por tramos")
		escena.free()
		quit(1)
		return
	nivel.set(&"usar_horneado", false)
	nivel.set(&"gradual", false)  # se hornean todos
	var tramos: Array = nivel.call(&"separar_tramos")
	root.add_child(escena)
	paused = true
	var horneados := {}
	for i: int in tramos.size():
		nivel.call(&"anadir_tramo", tramos[i])
		var tramo: Node = tramos[i]
		horneados[String(tramo.name)] = tramo.call(&"cocido")
	var guion: Script = load("res://scripts/escenario/horneado.gd")
	var carpeta: String = guion.get_script_constant_map()["CARPETA"]
	var error: Error = guion.call(&"guardar", carpeta, nivel.call(&"ficha_tramos"), horneados)
	print("Terreno horneado en %s (%d tramos)" % [carpeta, tramos.size()] if error == OK
			else "ERROR: no se ha podido hornear (%s)" % error_string(error))
	escena.queue_free()
	await process_frame
	quit(0 if error == OK else 1)
