extends SceneTree
# Herramienta: imprime el árbol del caballero importado y sus animaciones.
func _init() -> void:
	var escena: PackedScene = load("res://arte/caballero/caballero_v3_animado.glb")
	var raiz: Node = escena.instantiate()
	_imprimir(raiz, 0)
	var ap: AnimationPlayer = raiz.find_children("*", "AnimationPlayer")[0]
	for n in ap.get_animation_list():
		var a: Animation = ap.get_animation(n)
		print("ANIM %s  %.3fs  pistas=%d  bucle=%d" % [n, a.length, a.get_track_count(), a.loop_mode])
	var a2: Animation = ap.get_animation("saltar")
	for t in a2.get_track_count():
		print("  pista ", a2.track_get_path(t), " tipo ", a2.track_get_type(t))
	quit()

func _imprimir(n: Node, d: int) -> void:
	if d > 3: return
	print("  ".repeat(d), n.name, " <", n.get_class(), ">")
	for h in n.get_children():
		_imprimir(h, d + 1)
