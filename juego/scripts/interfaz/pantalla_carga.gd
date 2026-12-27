class_name PantallaCarga
extends CanvasLayer
## La pantalla negra de carga (tarea menu-inicio): funde a negro, enseña «Cargando...» y la barra abajo a la derecha y,
## mientras existe, se queda todas las pulsaciones. La crea y la borra Transicion; la pone como último hijo de la
## raíz para que su _input vaya antes que el de cualquier escena.

const CAPA := 100  ## por encima de todo
const BARRA := Vector2(320, 8)
const MARGEN := 40.0  ## px a los bordes (lienzo de 1600 × 900)
const COLOR_BARRA := Color(0.92, 0.66, 0.28)
const COLOR_HUECO := Color(0.16, 0.14, 0.12)
const COLOR_TEXTO := Color(0.92, 0.85, 0.7)

var _raiz: Control
var _negro: ColorRect
var _carga: VBoxContainer
var _relleno: ColorRect
var _progreso := 0.0


func _init() -> void:
	name = "PantallaCarga"
	layer = CAPA
	process_mode = Node.PROCESS_MODE_ALWAYS
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)
	_negro = ColorRect.new()
	_negro.color = Color.BLACK
	_negro.modulate.a = 0.0
	_negro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_negro)
	_carga = VBoxContainer.new()
	_carga.visible = false
	_carga.add_theme_constant_override(&"separation", 10)
	_carga.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_carga.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_carga.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_carga.offset_right = -MARGEN
	_carga.offset_left = -MARGEN
	_carga.offset_bottom = -MARGEN
	_carga.offset_top = -MARGEN
	_raiz.add_child(_carga)
	var texto := Label.new()
	texto.name = "Texto"
	texto.text = "cargando"
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	texto.add_theme_font_size_override(&"font_size", 28)
	texto.add_theme_color_override(&"font_color", COLOR_TEXTO)
	_carga.add_child(texto)
	var hueco := ColorRect.new()
	hueco.color = COLOR_HUECO
	hueco.custom_minimum_size = BARRA
	_carga.add_child(hueco)
	_relleno = ColorRect.new()
	_relleno.color = COLOR_BARRA
	_relleno.size = Vector2(0, BARRA.y)
	hueco.add_child(_relleno)


func _input(_evento: InputEvent) -> void:
	get_viewport().set_input_as_handled()


## Funde a negro (opacidad 1) o desde negro (0) en «segundos». Con await, espera a que acabe.
func fundir(opacidad: float, segundos: float) -> void:
	if opacidad < 1.0:
		_carga.visible = false
	var t := create_tween()
	t.tween_property(_negro, "modulate:a", opacidad, segundos)
	await t.finished


func mostrar_carga() -> void:
	_carga.visible = true


## La barra nunca retrocede.
func poner(progreso: float) -> void:
	_progreso = maxf(_progreso, clampf(progreso, 0.0, 1.0))
	_relleno.size = Vector2(BARRA.x * _progreso, BARRA.y)


func progreso() -> float:
	return _progreso


func negro() -> float:
	return _negro.modulate.a


func carga_visible() -> bool:
	return _carga.visible
