extends SceneTree

func _initialize() -> void:
	_medir.call_deferred()

func _t(f: Callable) -> float:
	var t0 := Time.get_ticks_usec()
	f.call()
	return (Time.get_ticks_usec() - t0) / 1000.0

func _medir() -> void:
	await process_frame
	var t0 := Time.get_ticks_usec()
	var esc: Node = load("res://escenas/tutorial.tscn").instantiate()
	print("cargar e instanciar: %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var nivel: Variant = esc if esc.has_method("separar_tramos") else null
	if nivel == null:
		for n: Node in esc.find_children("*", "Node3D", true, false):
			if n.has_method("separar_tramos"):
				nivel = n
				break
	var tramos: Array = nivel.separar_tramos()
	print("montar sin tramos: %.0f ms" % _t(func() -> void: root.add_child(esc)))
	paused = true
	var total := 0.0
	for i: int in tramos.size():
		var ms := _t(func() -> void: nivel.anadir_tramo(tramos[i]))
		total += ms
		print("%s: %.0f ms" % [tramos[i].name, ms])
	print("tramos: %.0f ms; completar: %.0f ms" % [total, _t(func() -> void: nivel.completar())])
	for tr: Variant in tramos:
		print("  %s nodos=%d enemigos=%d" % [tr.name, tr.find_children("*", "", true, false).size(), get_nodes_in_group(&"enemigos").filter(func(e: Node) -> bool: return tr.is_ancestor_of(e)).size()])
	print("memoria estatica %.0f MB" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))
	quit()
