class_name RotuloZona
extends Control
## El nombre de una zona, en grande y con un filete a cada lado, al llegar a ella (componente de Interfaz, para todo el
## juego). No pausa, no quita el control ni atrapa el ratón. Espera a que no haya nada encima (mensaje narrativo, panel,
## barras de cine, fundido a negro o menú); con la pausa se oculta y se congela. Suena «zona_nueva» cuando sale de verdad.

const COLOR := Color(0.98, 0.95, 0.88)  ## hueso cálido: el blanco puro es solo de la esperanza
const TAMANO := 84
const ALTURA := 0.3  ## de la pantalla, el centro del rótulo
const T_CAMPANA := 0.35  ## s: entra con la campana del sonido
const T_ENTRA := 0.8
const T_QUEDA := 2.4
const T_SALE := 1.0
const FILETE_GROSOR := 2.0
const FILETE_LARGO := 160.0  ## px como mucho; se acorta si no cabe
const FILETE_SEPARACION := 32.0  ## px del texto
const MARGEN := 16.0  ## px al borde de la pantalla

var _mensajes: Mensajes
var _cine: Cine
var _negro: ColorRect
var _texto: Label
var _tween: Tween
var _pendiente := &""  ## clave que espera su turno (si llegan dos, vale la última)


## Antes de entrar en el árbol: a quién preguntar si hay algo en pantalla.
func vigilar(mensajes: Mensajes, cine: Cine, negro: ColorRect) -> void:
	_mensajes = mensajes
	_cine = cine
	_negro = negro


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE  # Interfaz sigue en pausa; el rótulo, no
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # mostrar() ya traduce
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	_texto = Label.new()
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.add_theme_font_size_override(&"font_size", TAMANO)
	_texto.add_theme_color_override(&"font_color", COLOR)
	_texto.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.85))
	_texto.add_theme_constant_override(&"shadow_offset_x", 1)
	_texto.add_theme_constant_override(&"shadow_offset_y", 2)
	_texto.add_theme_constant_override(&"shadow_outline_size", 4)
	add_child(_texto)
	_texto.anchor_right = 1.0
	_texto.anchor_top = ALTURA
	_texto.anchor_bottom = ALTURA
	_texto.offset_left = 0.0
	_texto.offset_right = 0.0
	_texto.offset_top = -80.0
	_texto.offset_bottom = 80.0
	resized.connect(queue_redraw)


func _notification(que: int) -> void:
	if que == NOTIFICATION_PAUSED:
		visible = false
	elif que == NOTIFICATION_UNPAUSED:
		visible = true


## Pide el rótulo con la clave de textos.csv de la zona. Sale en cuanto no haya nada encima.
func mostrar(clave: StringName) -> void:
	_pendiente = clave


## ¿Hay algo en pantalla a lo que el rótulo deba esperar?
static func debe_esperar(narrativo: bool, panel: bool, barras: bool, negro: float, pausa: bool) -> bool:
	return narrativo or panel or barras or pausa or negro > 0.05


func _process(_delta: float) -> void:
	if _pendiente == &"" or debe_esperar(_mensajes.narrativo_en_marcha(), _mensajes.panel_abierto(),
			_cine.barras_puestas(), _negro.color.a, get_tree().paused):
		return
	_lanzar(tr(_pendiente))
	_pendiente = &""


func _lanzar(nombre: String) -> void:
	_texto.text = nombre
	modulate.a = 0.0
	queue_redraw()
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)  # en tiempo real: con cámara lenta también se lee
	_tween.tween_interval(T_CAMPANA)
	_tween.tween_property(self, "modulate:a", 1.0, T_ENTRA)
	_tween.tween_interval(T_QUEDA)
	_tween.tween_property(self, "modulate:a", 0.0, T_SALE)
	Sonidos.reproducir(&"zona_nueva")


## Los dos filetes, a los lados del nombre.
func _draw() -> void:
	if _texto.text == "":
		return
	var ancho := _texto.get_theme_font(&"font").get_string_size(_texto.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANO).x
	var largo := minf(FILETE_LARGO, (size.x - ancho) * 0.5 - FILETE_SEPARACION - MARGEN)
	if largo <= 0.0:
		return
	var y := size.y * ALTURA
	var dentro := ancho * 0.5 + FILETE_SEPARACION
	for lado: float in [-1.0, 1.0]:
		var x := size.x * 0.5 + lado * dentro
		draw_line(Vector2(x, y), Vector2(x + lado * largo, y), COLOR, FILETE_GROSOR)


## Nombre de zona visible ahora mismo ("" si no hay). Lo usan las pruebas.
func texto_visible() -> String:
	return _texto.text if is_visible_in_tree() and modulate.a > 0.05 else ""


## ¿Hay uno esperando su turno? Lo usan las pruebas.
func esperando() -> bool:
	return _pendiente != &""
