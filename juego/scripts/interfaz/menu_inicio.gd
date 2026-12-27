class_name MenuInicio
extends Control
## Menú de inicio: al lanzar el juego se elige qué probar, el nivel tutorial o la demo (la escena con todo lo hecho
## hasta ahora). Cada botón con destino lleva en su metadato «escena» la escena a la que va. Teclado, ratón y mando: el
## primer botón tiene el foco, la cruceta / flechas cambian y A / Enter aceptan (ui_accept). Atacar o saltar también
## aceptan, como en el menú de pausa.
## «Avanzar» abre un submenú (el nodo «Avances») con un salto por botón: abre el tutorial ya en un punto (metadato «avance»;
## ver NivelTutorial.aplicar_avance). «Volver» (o cancelar) regresa al menú principal.
## Para saltárselo: «-- --tutorial» o «-- --demo» (ver Arranque).
## Al elegir un destino (tarea menu-inicio): suena «empezar_partida», el botón parpadea en dorado, lo demás se apaga y
## Transicion funde a negro y carga.

const DORADO := Color(0.92, 0.78, 0.5)  ## el del título
const DESTELLO := Color(2.0, 1.75, 1.2)  ## por cuánto se multiplica el botón en lo alto de cada destello
const DESTELLOS := 4
const T_PARPADEO := 0.6  ## s que duran los destellos
const T_APAGAR := 0.5  ## s en desvanecerse lo demás

var _elegido: Button
var _colocando := false  ## el foco lo está poniendo el menú, no el jugador: sin «tic»


func _ready() -> void:
	for n: Node in find_children("*", "Button", true, false):
		var b := n as Button
		b.focus_entered.connect(_tic)
		b.mouse_entered.connect(func() -> void:
			if not b.has_focus():
				_tic())
		if b.has_meta(&"escena"):
			b.pressed.connect(_ir.bind(String(b.get_meta(&"escena")), StringName(b.get_meta(&"avance", ""))))
	(get_node(^"Caja/Avanzar") as Button).pressed.connect(_mostrar_avances.bind(true))
	(get_node(^"Avances/Volver") as Button).pressed.connect(_mostrar_avances.bind(false))
	_mostrar_avances(false)


## Enseña el submenú de avances o el principal, con el foco en su primer botón.
func _mostrar_avances(si: bool) -> void:
	var principal := get_node(^"Caja") as Control
	var avances := get_node(^"Avances") as Control
	principal.visible = not si
	avances.visible = si
	var botones := (avances if si else principal).find_children("*", "Button", true, false)
	_colocando = true
	(botones[0] as Button).grab_focus()
	_colocando = false


## El «tic» de pasar de una opción a otra (ya elegida una, silencio).
func _tic() -> void:
	if not _colocando and not _elegido:
		Sonidos.reproducir(&"menu_mover")


func _unhandled_input(evento: InputEvent) -> void:
	if _elegido or evento is InputEventMouseButton:
		return
	if evento.is_action_pressed(&"ui_cancel") and (get_node(^"Avances") as Control).visible:
		_mostrar_avances(false)
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed(&"atacar") or evento.is_action_pressed(&"saltar"):
		var b := get_viewport().gui_get_focus_owner() as Button
		if b:
			b.pressed.emit()
		get_viewport().set_input_as_handled()


func _ir(escena: String, avance: StringName) -> void:
	if _elegido or Transicion.activa:
		return
	_elegido = get_viewport().gui_get_focus_owner() as Button
	for n: Node in find_children("*", "Button", true, false):
		var b := n as Button
		if b.is_visible_in_tree() and String(b.get_meta(&"escena", "")) == escena and StringName(b.get_meta(&"avance", "")) == avance:
			_elegido = b  # pulsado con el ratón, el foco puede estar en otro
	EstadoJuego.avance = avance
	Sonidos.reproducir(&"empezar_partida")
	_responder(_elegido)
	Transicion.empezar(escena)


## El botón elegido destella en dorado; el resto de botones y el título se desvanecen.
func _responder(elegido: Button) -> void:
	for estado: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		elegido.add_theme_color_override(estado, DORADO)
	var destellos := create_tween()
	for i in DESTELLOS:
		destellos.tween_property(elegido, "modulate", DESTELLO, T_PARPADEO / DESTELLOS * 0.35)
		destellos.tween_property(elegido, "modulate", Color.WHITE, T_PARPADEO / DESTELLOS * 0.65)
	for n: Node in find_children("*", "Control", true, false):
		if n != elegido and (n is Button or n is Label):
			create_tween().tween_property(n, "modulate:a", 0.0, T_APAGAR)
