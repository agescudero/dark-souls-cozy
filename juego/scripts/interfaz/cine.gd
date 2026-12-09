class_name Cine
extends Control
## Componente de Interfaz: recursos de cine para las escenas del nivel.
##   - barras negras arriba y abajo (*letterbox*): entran y salen en 0,4 s (cinemática de las ruinas, ⑫ ⑬);
##   - desaturado del mundo (lección de bloqueo, ⑭): un rectángulo a pantalla completa con un sombreador que lee lo
##     ya pintado (la «textura de pantalla») y le quita color. Va por debajo del resto de la interfaz.
## Interfaz lo crea y delega en él.

const T_BARRAS := 0.4
const ALTO_BARRA := 0.11  ## fracción del alto de la pantalla que tapa cada barra

var _arriba: ColorRect
var _abajo: ColorRect
var _gris: ColorRect
var _mat_gris: ShaderMaterial
var _t_barras: Tween
var _t_gris: Tween
var _barras := 0.0  ## 0 = ocultas, 1 = puestas


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gris = ColorRect.new()
	_gris.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat_gris = ShaderMaterial.new()
	_mat_gris.shader = load("res://arte/shaders/desaturar.gdshader")
	_mat_gris.set_shader_parameter(&"cantidad", 0.0)
	_gris.material = _mat_gris
	_gris.visible = false
	add_child(_gris)
	_arriba = _barra()
	_abajo = _barra()
	_colocar_barras(0.0)


func _barra() -> ColorRect:
	var b := ColorRect.new()
	b.color = Color(0.0, 0.0, 0.0)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(b)
	return b


## Pone (true) o quita (false) las barras de cine.
func barras(si: bool) -> void:
	if _t_barras:
		_t_barras.kill()
	_t_barras = create_tween().set_ignore_time_scale(true)
	_t_barras.tween_method(_colocar_barras, _barras, 1.0 if si else 0.0, T_BARRAS).set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN_OUT)


func barras_puestas() -> float:
	return _barras


func _colocar_barras(k: float) -> void:
	_barras = k
	var alto := ALTO_BARRA * k
	_arriba.anchor_left = 0.0
	_arriba.anchor_right = 1.0
	_arriba.anchor_top = 0.0
	_arriba.anchor_bottom = alto
	_abajo.anchor_left = 0.0
	_abajo.anchor_right = 1.0
	_abajo.anchor_top = 1.0 - alto
	_abajo.anchor_bottom = 1.0
	for b: ColorRect in [_arriba, _abajo]:
		b.offset_left = 0.0
		b.offset_right = 0.0
		b.offset_top = 0.0
		b.offset_bottom = 0.0
		b.visible = k > 0.001


## Quita color al mundo: «cantidad» de 0 (normal) a 1 (gris), en «segundos» reales (sigue aunque el juego vaya lento).
func desaturar(cantidad: float, segundos: float) -> void:
	if _t_gris:
		_t_gris.kill()
	_gris.visible = true
	_t_gris = create_tween()
	_t_gris.set_ignore_time_scale(true)
	_t_gris.tween_method(_poner_gris, desaturado(), cantidad, maxf(segundos, 0.01))


func desaturado() -> float:
	return _mat_gris.get_shader_parameter(&"cantidad") as float


func _poner_gris(c: float) -> void:
	_mat_gris.set_shader_parameter(&"cantidad", c)
	_gris.visible = c > 0.001
