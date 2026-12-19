class_name MenuInicio
extends Control
## Menú de inicio: al lanzar el juego se elige qué probar, el nivel tutorial o la demo (la escena con todo lo hecho
## hasta ahora). Cada botón lleva en su metadato «escena» la escena a la que va. Teclado, ratón y mando: el primer
## botón tiene el foco, la cruceta / flechas cambian y A / Enter aceptan (ui_accept). Atacar o saltar también
## aceptan, como en el menú de pausa.
## «Avanzar» abre el tutorial ya en un punto (metadato «avance»; ver NivelTutorial.aplicar_avance).
## Para saltárselo: «-- --tutorial» o «-- --demo» (ver Arranque).


func _ready() -> void:
	var primero: Button = null
	for n: Node in find_children("*", "Button", true, false):
		var b := n as Button
		b.pressed.connect(_ir.bind(String(b.get_meta(&"escena")), StringName(b.get_meta(&"avance", ""))))
		if primero == null:
			primero = b
	primero.grab_focus()


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		return
	if evento.is_action_pressed(&"atacar") or evento.is_action_pressed(&"saltar"):
		var b := get_viewport().gui_get_focus_owner() as Button
		if b:
			b.pressed.emit()
		get_viewport().set_input_as_handled()


func _ir(escena: String, avance: StringName) -> void:
	EstadoJuego.avance = avance
	# Aplazado: cambiar de escena en mitad del manejo de la pulsación dejaría esta función sin árbol.
	get_tree().change_scene_to_file.call_deferred(escena)
