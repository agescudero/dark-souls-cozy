extends SceneTree
## CA4: lo que se monta tras pulsar «Jugar» (solo los tramos iniciales), como lo hace Transicion.


func _initialize() -> void:
	_medir.call_deferred()


func _medir() -> void:
	await process_frame
	var escena: Node = (load("res://escenas/tutorial.tscn") as PackedScene).instantiate()
	var nivel: Node = escena.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n.has_method(&"separar_tramos"))[0]
	nivel.set(&"gradual", "--todo" not in OS.get_cmdline_user_args())
	var t0 := Time.get_ticks_usec()
	var tramos: Array = nivel.call(&"separar_tramos")
	root.add_child(escena)
	paused = true
	for t: Node in tramos:
		nivel.call(&"anadir_tramo", t)
	nivel.call(&"completar")
	print("montar tras «Jugar»: %.0f ms (%d tramos)" % [(Time.get_ticks_usec() - t0) / 1000.0, tramos.size()])
	escena.queue_free()
	await process_frame
	quit()
