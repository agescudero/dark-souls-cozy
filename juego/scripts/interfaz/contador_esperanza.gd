class_name ContadorEsperanza
extends Control
## Componente de Interfaz: la esperanza recogida, arriba a la derecha, simétrica a los rombos de vida de la izquierda
## (mismo margen al borde, misma altura y escala). Un icono de llama blanca y el número.
## Oculto hasta la primera llamita (o visible desde el principio si ya se trae esperanza, p. ej. al llegar a la demo).
## Al aparecer entra con fundido y un desplazamiento de 0,4 s; cada vez que sube, el número late (escala 1,3 → 1,0).
## Escucha a EstadoJuego («señales hacia arriba»): nadie le llama directamente.

const MARGEN := 34.0  ## px del borde al centro del icono: el mismo que el primer rombo de vida (34, 34)
const T_ENTRAR := 0.4
const DESPLAZAMIENTO := 40.0  ## px desde los que entra (desde la derecha)
const ANCHO := 240.0
const ALTO := 70.0

var parpadeos := 0  ## veces que ha parpadeado por querer curarse sin esperanza (lo leen las pruebas)

var _caja: Control
var _numero: Label
var _icono: Node2D
var _t: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Anclado arriba a la derecha: el borde derecho del control es el de la pantalla, mida lo que mida.
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -ANCHO
	offset_right = 0.0
	offset_top = 0.0
	offset_bottom = ALTO
	_caja = Control.new()
	_caja.name = "Caja"
	_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caja.size = Vector2(ANCHO, ALTO)
	add_child(_caja)
	# Marco oscuro como el de los rombos, con la llama dentro.
	var marco := Polygon2D.new()
	marco.name = "Marco"
	marco.polygon = _rombo(17.0)
	marco.color = Color(0.05, 0.05, 0.07, 0.8)
	marco.position = Vector2(ANCHO - MARGEN, MARGEN)
	_caja.add_child(marco)
	_icono = marco
	var llama := Polygon2D.new()
	llama.name = "Llama"
	llama.polygon = _llama()
	llama.color = Color(1, 1, 1)  # el blanco puro es la esperanza
	marco.add_child(llama)
	_numero = Label.new()
	_numero.name = "Numero"
	_numero.add_theme_font_size_override(&"font_size", 30)
	_numero.add_theme_color_override(&"font_color", Color(1, 1, 1))
	_numero.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.8))
	_numero.add_theme_constant_override(&"shadow_offset_y", 2)
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_numero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_numero.position = Vector2(0, MARGEN - 22.0)
	_numero.size = Vector2(ANCHO - MARGEN - 26.0, 44.0)
	_numero.pivot_offset = Vector2(_numero.size.x - 10.0, 22.0)  # late desde su lado derecho
	_caja.add_child(_numero)
	EstadoJuego.esperanza_cambiada.connect(_al_cambiar)
	var total := EstadoJuego.esperanza
	_numero.text = str(total)
	_caja.modulate.a = 1.0 if total > 0 else 0.0
	visible = total > 0


func _al_cambiar(total: int) -> void:
	if _t:
		_t.kill()
	if total <= 0:
		visible = false
		_caja.modulate.a = 0.0
		_numero.text = "0"
		return
	_t = create_tween()
	if not visible:
		# Primera vez: entra con el 0 y luego pasa al total con un latido.
		visible = true
		_numero.text = "0"
		_caja.position.x = DESPLAZAMIENTO
		_caja.modulate.a = 0.0
		_t.set_parallel(true)
		_t.tween_property(_caja, "modulate:a", 1.0, T_ENTRAR)
		_t.tween_property(_caja, "position:x", 0.0, T_ENTRAR).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		_t.set_parallel(false)
	else:
		_caja.modulate.a = 1.0
		_caja.position.x = 0.0
	_t.tween_callback(func() -> void: _numero.text = str(total))
	_t.tween_callback(func() -> void: _numero.scale = Vector2(1.3, 1.3))
	_t.tween_property(_numero, "scale", Vector2.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


## Quiso curarse sin esperanza (Jugador.curar_sin_esperanza): parpadea dos veces para que se entienda por qué no ha
## curado. Si estaba oculto (esperanza 0), aparece un momento con el «0» y vuelve a ocultarse.
func parpadear() -> void:
	parpadeos += 1
	if _t:
		_t.kill()
	var oculto := not visible or _caja.modulate.a < 0.05
	visible = true
	_caja.position.x = 0.0
	_numero.text = str(EstadoJuego.esperanza)
	_numero.scale = Vector2.ONE
	_t = create_tween()
	_t.tween_property(_caja, "modulate:a", 1.0, 0.08)
	for i in 2:
		_t.tween_property(_caja, "modulate:a", 0.2, 0.12)
		_t.tween_property(_caja, "modulate:a", 1.0, 0.12)
	if oculto:
		_t.tween_interval(0.5)
		_t.tween_property(_caja, "modulate:a", 0.0, 0.3)
		_t.tween_callback(func() -> void: visible = EstadoJuego.esperanza > 0)


## Lo que enseña ahora ("" si está oculto). Lo usan las pruebas.
func texto() -> String:
	return _numero.text if visible and _caja.modulate.a > 0.05 else ""


## Centro del icono en la pantalla (para comprobar la simetría con la vida).
func centro_icono() -> Vector2:
	return _icono.get_global_transform_with_canvas().origin - _caja.position


func _rombo(r: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -r), Vector2(r * 0.8, 0), Vector2(0, r), Vector2(-r * 0.8, 0)])


## Llama de unos 25 px de alto: lengua principal algo torcida y otra más pequeña a la derecha (no una gota).
static func _llama() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-1, -14), Vector2(1.5, -8.5), Vector2(4.5, -11), Vector2(5.5, -5),
			Vector2(8, 0), Vector2(7.5, 5.5), Vector2(4, 9.5), Vector2(0, 11), Vector2(-4, 9.5), Vector2(-7.5, 5.5),
			Vector2(-8, 0.5), Vector2(-5.5, -4.5), Vector2(-3.5, -8)])
