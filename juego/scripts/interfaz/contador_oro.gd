class_name ContadorOro
extends Control
## Componente de Interfaz: el oro, abajo a la derecha, en espejo del contador de esperanza (mismo margen al borde, misma
## fuente y escala): un rombo oscuro con una moneda dentro y el número a su izquierda (tarea mas-mejoras-tutorial).
##
## No está siempre a la vista. Se ve si hay algún motivo (ver debe_verse):
##   - cambio: el oro sube o baja; visible T_VISIBLE s desde el último cambio, y el número late;
##   - zona poblada: el caballero está en una zona poblada del nivel (aldea, sala del trono), si tiene oro;
##   - menú de equipo: mientras está abierto, siempre (también con 0);
##   - peticiones: pedir_visible(motivo, true), para los comerciantes futuros, si tiene oro.
## Aparece subiendo desde abajo (la opacidad entra en los primeros 0,15 s) y se esconde bajando y desvaneciéndose.
## Escucha a EstadoJuego («señales hacia arriba»): nadie le llama para cambiar el número.

const MARGEN := 34.0  ## px del borde al centro del icono, como ContadorEsperanza
const ANCHO := 240.0
const ALTO := 70.0
const T_VISIBLE := 3.0  ## s visible tras un cambio
const SUBIDA := 40.0  ## px desde los que sube
const T_APARECER := 0.35
const T_OPACIDAD := 0.15
const T_ESCONDER := 0.3
const CADA_ZONA := 0.25  ## s entre consultas de la zona poblada
const COLOR_ORO := Color("C9A24A")
const COLOR_ORO_OSCURO := Color("8A6A2A")

var latidos := 0  ## veces que ha latido por un cambio (lo leen las pruebas)

var _caja: Control
var _numero: Label
var _icono: Node2D
var _t: Tween
var _t_cambio := 0.0  ## s que le quedan de «cambio» (se congela en pausa)
var _t_zona := 0.0
var _en_zona_poblada := false
var _en_equipo := false
var _peticiones: Dictionary[StringName, bool] = {}
var _mostrado := false  ## hacia dónde va la animación (visible o escondido)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -ANCHO
	offset_right = 0.0
	offset_top = -ALTO
	offset_bottom = 0.0
	_caja = Control.new()
	_caja.name = "Caja"
	_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caja.size = Vector2(ANCHO, ALTO)
	add_child(_caja)
	var marco := Polygon2D.new()
	marco.name = "Marco"
	marco.polygon = _rombo(17.0)
	marco.color = Color(0.05, 0.05, 0.07, 0.8)
	marco.position = Vector2(ANCHO - MARGEN, ALTO - MARGEN)
	_caja.add_child(marco)
	_icono = marco
	var aro := Polygon2D.new()
	aro.name = "Moneda"
	aro.polygon = _circulo(7.5, 16)
	aro.color = COLOR_ORO_OSCURO
	marco.add_child(aro)
	var cara := Polygon2D.new()
	cara.polygon = _circulo(6.0, 16)
	cara.color = COLOR_ORO
	aro.add_child(cara)
	var brillo := Polygon2D.new()
	brillo.polygon = PackedVector2Array([Vector2(-3.5, -2.5), Vector2(-1.2, -4.6), Vector2(-0.4, -3.8), Vector2(-2.6, -1.6)])
	brillo.color = Color(1.0, 0.92, 0.65)
	aro.add_child(brillo)
	_numero = Label.new()
	_numero.name = "Numero"
	_numero.add_theme_font_size_override(&"font_size", 30)
	_numero.add_theme_color_override(&"font_color", Color(1.0, 0.9, 0.62))
	_numero.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.8))
	_numero.add_theme_constant_override(&"shadow_offset_y", 2)
	_numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_numero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_numero.position = Vector2(0, ALTO - MARGEN - 22.0)
	_numero.size = Vector2(ANCHO - MARGEN - 26.0, 44.0)
	_numero.pivot_offset = Vector2(_numero.size.x - 10.0, 22.0)  # late desde su lado derecho
	_caja.add_child(_numero)
	_numero.text = str(EstadoJuego.oro)
	EstadoJuego.oro_cambiado.connect(_al_cambiar)
	_caja.position.y = SUBIDA
	_caja.modulate.a = 0.0
	visible = false


func _process(delta: float) -> void:
	if not get_tree().paused:
		_t_cambio = maxf(_t_cambio - delta, 0.0)
		_t_zona -= delta
		if _t_zona <= 0.0:
			_t_zona = CADA_ZONA
			_en_zona_poblada = _consultar_zona()
	_actualizar()


## ¿Hay algún motivo para enseñarlo? Con 0 de oro, solo el menú de equipo (la aldea no enseña un «0»).
func debe_verse() -> bool:
	if _en_equipo:
		return true
	if _t_cambio > 0.0:
		return true
	if EstadoJuego.oro <= 0:
		return false
	return _en_zona_poblada or _peticiones.values().has(true)


## El menú de equipo se abre o se cierra (lo llama Interfaz).
func menu_equipo(abierto: bool) -> void:
	_en_equipo = abierto
	_numero.text = str(EstadoJuego.oro)
	_actualizar()


## Para quien necesite enseñar el oro mientras dure algo (un comerciante, más adelante).
func pedir_visible(motivo: StringName, si: bool) -> void:
	if si:
		_peticiones[motivo] = true
	else:
		_peticiones.erase(motivo)
	_actualizar()


func _al_cambiar(total: int, _cambio: int) -> void:
	if total == 0 and _cambio < 0 and not _mostrado and not _en_equipo:
		_numero.text = "0"  # «Reiniciar»: a 0 sin animación (la escena se recarga)
		return
	_t_cambio = T_VISIBLE
	latidos += 1
	_numero.text = str(total)
	_numero.scale = Vector2(1.3, 1.3)
	var l := create_tween()
	l.tween_property(_numero, "scale", Vector2.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_actualizar()


func _actualizar() -> void:
	var ver := debe_verse()
	if ver == _mostrado:
		return
	_mostrado = ver
	if _t:
		_t.kill()
	_t = create_tween().set_parallel(true)
	if ver:
		visible = true
		# Sigue desde donde esté (si se estaba escondiendo, no salta): la duración, proporcional a lo que falta.
		var falta := clampf(_caja.position.y / SUBIDA, 0.05, 1.0)
		_t.tween_property(_caja, "position:y", 0.0, T_APARECER * falta) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		_t.tween_property(_caja, "modulate:a", 1.0, T_OPACIDAD * (1.0 - _caja.modulate.a) + 0.01)
	else:
		var falta := clampf(1.0 - _caja.position.y / SUBIDA, 0.05, 1.0)
		_t.tween_property(_caja, "position:y", SUBIDA, T_ESCONDER * falta) \
				.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		_t.tween_property(_caja, "modulate:a", 0.0, T_ESCONDER * falta).set_ease(Tween.EASE_IN)
		_t.chain().tween_callback(func() -> void: visible = false)


func _consultar_zona() -> bool:
	var j := get_tree().get_first_node_in_group(&"jugador") as Node3D
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	return j != null and nivel != null and nivel.has_method(&"zona_poblada_en") \
			and bool(nivel.call(&"zona_poblada_en", j.global_position))


## Lo que enseña ahora ("" si está oculto o casi). Lo usan las pruebas.
func texto() -> String:
	return _numero.text if visible and _caja.modulate.a > 0.05 else ""


## Desplazamiento hacia abajo de la caja (0 = en su sitio; SUBIDA = escondida). Lo usan las pruebas.
func bajada() -> float:
	return _caja.position.y


## Centro del icono en la pantalla, en su sitio (para comprobar el espejo con la esperanza).
func centro_icono() -> Vector2:
	return _icono.get_global_transform_with_canvas().origin - _caja.position


func _rombo(r: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -r), Vector2(r * 0.8, 0), Vector2(0, r), Vector2(-r * 0.8, 0)])


static func _circulo(r: float, lados: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in lados:
		p.append(Vector2.from_angle(TAU * i / lados) * r)
	return p
