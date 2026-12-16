class_name Mensajes
extends Control
## Componente de Interfaz: los textos del tutorial (y de lo que venga después).
##   - aviso: abajo en el centro, no bloquea («{mover} Moverse»);
##   - mensaje narrativo: centrado en el tercio superior, entra y sale con fundido, no bloquea;
##   - aviso flotante: sobre el objeto con el que se puede interactuar («{interactuar} Recoger»);
##   - panel: modal, pausa el juego y espera «confirmar» (el pergamino de ⑦).
## Todos los textos pasan por IconosEntrada.formatear(): las marcas {accion} salen como iconos de botón.
## Interfaz lo crea y delega en él; nadie más lo llama directamente.

signal panel_cerrado

const ESPERA_PANEL := 0.8  ## s reales antes de que «confirmar» cierre un panel (que no se cierre sin querer)
const COLOR_TEXTO := Color(0.95, 0.92, 0.85)
const N_ENTRA := 0.6  ## s del mensaje narrativo: entrada, permanencia y salida
const N_QUEDA := 3.5
const N_SALE := 0.8

## Estilos de panel: fondo, borde, texto.
const ESTILOS := {
	&"pergamino": [Color("d6c296"), Color("6b4f2e"), Color("3a2818")],
	&"tutorial": [Color(0.07, 0.06, 0.08, 0.92), Color(0.92, 0.78, 0.5, 0.7), Color(0.95, 0.92, 0.85)],
	# Memorial (tarea mecanica-memorial): piedra gris muy oscura, borde de plata apagada, texto color hueso.
	&"memorial": [Color(0.09, 0.09, 0.1, 0.94), Color(0.62, 0.64, 0.68, 0.6), Color(0.9, 0.87, 0.78)],
}

var _aviso: RichTextLabel
var _t_aviso: Tween
var _narrativo: RichTextLabel
var _t_narrativo: Tween
var _zona: RichTextLabel
var _t_zona: Tween
var _flotante: RichTextLabel
var _objetivo: Interactuable
var _panel_fondo: ColorRect
var _panel: PanelContainer
var _texto_panel: RichTextLabel
var _pie_panel: RichTextLabel
var _abierto_en := 0  ## ms del reloj real en que se abrió el panel (con el juego en pausa no corre el del árbol)


func _ready() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # los textos ya llegan traducidos con tr()
	# Anclas y márgenes a la vez: cambiar solo las anclas ya dentro del árbol conserva el tamaño de antes (cero).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_aviso = _rotulo(26)
	_aviso.anchor_left = 0.0
	_aviso.anchor_right = 1.0
	_aviso.anchor_top = 1.0
	_aviso.anchor_bottom = 1.0
	_aviso.offset_top = -220.0  # caben dos líneas (la lección del parry); crece hacia arriba
	_aviso.offset_bottom = -130.0
	_aviso.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_aviso.offset_left = 0.0
	_aviso.offset_right = 0.0

	_narrativo = _rotulo(36)
	_narrativo.add_theme_color_override(&"default_color", Color(0.98, 0.95, 0.88))
	_narrativo.anchor_left = 0.0
	_narrativo.anchor_right = 1.0
	_narrativo.anchor_top = 0.2
	_narrativo.anchor_bottom = 0.2
	_narrativo.offset_top = -40.0
	_narrativo.offset_bottom = 40.0
	_narrativo.offset_left = 0.0
	_narrativo.offset_right = 0.0

	_zona = _rotulo(84)
	_zona.add_theme_color_override(&"default_color", Color(0.98, 0.95, 0.88))
	_zona.anchor_left = 0.0
	_zona.anchor_right = 1.0
	_zona.anchor_top = 0.3
	_zona.anchor_bottom = 0.3
	_zona.offset_top = -80.0
	_zona.offset_bottom = 80.0
	_zona.offset_left = 0.0
	_zona.offset_right = 0.0

	_flotante = _rotulo(22)
	_flotante.modulate.a = 1.0  # se enseña y se oculta con visible
	_flotante.size = Vector2(420, 44)

	_crear_panel()


func _process(_delta: float) -> void:
	_colocar_flotante()
	if _panel_fondo.visible:
		_pie_panel.modulate.a = 1.0 if puede_cerrar_panel() else 0.35


# --- Aviso y mensaje narrativo ---------------------------------------------------------------

func mostrar_aviso(texto: String, segundos: float) -> void:
	_aviso.text = "[center]%s[/center]" % IconosEntrada.formatear(texto)
	if _t_aviso:
		_t_aviso.kill()
	_t_aviso = create_tween().set_ignore_time_scale(true)  # en tiempo real: con cámara lenta también se lee
	_t_aviso.tween_property(_aviso, "modulate:a", 1.0, 0.25)
	_t_aviso.tween_interval(segundos)
	_t_aviso.tween_property(_aviso, "modulate:a", 0.0, 0.4)


func ocultar_aviso() -> void:
	if _t_aviso:
		_t_aviso.kill()
	_t_aviso = create_tween().set_ignore_time_scale(true)  # en tiempo real: con cámara lenta también se lee
	_t_aviso.tween_property(_aviso, "modulate:a", 0.0, 0.4)


## Texto del aviso visible ahora mismo ("" si no hay). Lo usan las pruebas.
func aviso_visible() -> String:
	return _aviso.text if _aviso.modulate.a > 0.05 else ""


## Texto del mensaje narrativo visible ahora mismo ("" si no hay). Lo usan las pruebas.
func narrativo_visible() -> String:
	return _narrativo.text if _narrativo.modulate.a > 0.05 else ""


func mostrar_mensaje_narrativo(texto: String) -> void:
	_narrativo.text = "[center]%s[/center]" % IconosEntrada.formatear(texto)
	if _t_narrativo:
		_t_narrativo.kill()
	_t_narrativo = create_tween().set_ignore_time_scale(true)
	_t_narrativo.tween_property(_narrativo, "modulate:a", 1.0, N_ENTRA)
	_t_narrativo.tween_interval(N_QUEDA)
	_t_narrativo.tween_property(_narrativo, "modulate:a", 0.0, N_SALE)


## El nombre de una zona, en grande, como al llegar a un sitio nuevo en Dark Souls: entra despacio, se queda y se va.
func mostrar_rotulo_zona(texto: String) -> void:
	_zona.text = "[center]%s[/center]" % texto
	if _t_zona:
		_t_zona.kill()
	_t_zona = create_tween().set_ignore_time_scale(true)
	_t_zona.tween_interval(0.35)  # entra con la campana del sonido «zona_nueva»
	_t_zona.tween_property(_zona, "modulate:a", 1.0, 0.9)
	_t_zona.tween_interval(2.8)
	_t_zona.tween_property(_zona, "modulate:a", 0.0, 1.3)


## Nombre de zona visible ahora mismo ("" si no hay). Lo usan las pruebas.
func rotulo_zona_visible() -> String:
	return _zona.text if _zona.modulate.a > 0.05 else ""


# --- Aviso flotante de interacción -----------------------------------------------------------

func mostrar_flotante(objetivo: Interactuable) -> void:
	_objetivo = objetivo
	if objetivo:
		_flotante.text = "[center]%s[/center]" % IconosEntrada.formatear(tr(objetivo.texto_clave))
	_colocar_flotante()


func flotante_visible() -> String:
	return _flotante.text if _flotante.visible else ""


func _colocar_flotante() -> void:
	var cam := get_viewport().get_camera_3d()
	var ver := is_instance_valid(_objetivo) and cam != null and not _panel_fondo.visible
	if ver:
		var p := _objetivo.global_position + Vector3.UP * _objetivo.altura_aviso
		ver = not cam.is_position_behind(p)
		_flotante.position = cam.unproject_position(p) - _flotante.size * 0.5
	_flotante.visible = ver


# --- Panel modal ------------------------------------------------------------------------------

## Abre el panel, pausa el juego y espera a que se cierre con «confirmar».
func mostrar_panel(texto: String, estilo: StringName) -> void:
	var colores: Array = ESTILOS.get(estilo, ESTILOS[&"tutorial"])
	var caja := _panel.get_theme_stylebox(&"panel") as StyleBoxFlat
	caja.bg_color = colores[0]
	caja.border_color = colores[1]
	_texto_panel.add_theme_color_override(&"default_color", colores[2])
	_pie_panel.add_theme_color_override(&"default_color", colores[2])
	_texto_panel.text = IconosEntrada.formatear(texto)
	_pie_panel.text = "[right]%s[/right]" % IconosEntrada.formatear(tr(&"ui_cerrar"))
	_panel_fondo.visible = true
	_abierto_en = Time.get_ticks_msec()
	get_tree().paused = true
	await panel_cerrado


func panel_abierto() -> bool:
	return _panel_fondo.visible


## Texto del panel abierto ("" si no hay). Lo usan las pruebas.
func texto_panel() -> String:
	return _texto_panel.text if _panel_fondo.visible else ""


func puede_cerrar_panel() -> bool:
	return (Time.get_ticks_msec() - _abierto_en) / 1000.0 >= ESPERA_PANEL


## Con el panel abierto, Interfaz le pasa todas las pulsaciones (y ninguna llega al juego).
func entrada_panel(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"confirmar") and puede_cerrar_panel():
		_panel_fondo.visible = false
		get_tree().paused = false
		panel_cerrado.emit()


func _crear_panel() -> void:
	_panel_fondo = ColorRect.new()
	_panel_fondo.color = Color(0.02, 0.02, 0.04, 0.5)
	_panel_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_fondo.visible = false
	add_child(_panel_fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_fondo.add_child(centro)
	_panel = PanelContainer.new()
	var caja := StyleBoxFlat.new()
	caja.set_border_width_all(3)
	caja.set_corner_radius_all(5)
	caja.set_content_margin_all(40)
	caja.shadow_color = Color(0, 0, 0, 0.5)
	caja.shadow_size = 14
	_panel.add_theme_stylebox_override(&"panel", caja)
	centro.add_child(_panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override(&"separation", 28)
	_panel.add_child(columna)
	_texto_panel = RichTextLabel.new()
	_texto_panel.bbcode_enabled = true
	_texto_panel.fit_content = true
	_texto_panel.scroll_active = false
	_texto_panel.custom_minimum_size = Vector2(560, 0)
	_texto_panel.add_theme_font_size_override(&"normal_font_size", 28)
	_texto_panel.add_theme_font_size_override(&"italics_font_size", 28)
	columna.add_child(_texto_panel)
	_pie_panel = RichTextLabel.new()
	_pie_panel.bbcode_enabled = true
	_pie_panel.fit_content = true
	_pie_panel.scroll_active = false
	_pie_panel.add_theme_font_size_override(&"normal_font_size", 22)
	columna.add_child(_pie_panel)


func _rotulo(tam: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override(&"normal_font_size", tam)
	r.add_theme_font_size_override(&"bold_font_size", tam)
	r.add_theme_color_override(&"default_color", COLOR_TEXTO)
	r.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.85))
	r.add_theme_constant_override(&"shadow_offset_y", 2)
	r.add_theme_constant_override(&"shadow_offset_x", 1)
	r.add_theme_constant_override(&"shadow_outline_size", 4)
	r.modulate.a = 0.0
	add_child(r)
	return r
