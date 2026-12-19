class_name BarraJefe
extends Control
## Componente de Interfaz: la barra de vida de un jefe, centrada abajo (56 % del ancho, 18 px de alto, a 72 px del borde
## inferior sobre la base de 1600 × 900), con su nombre encima y una marca en cada cambio de fase. Genérica: sirve a
## cualquier jefe con `mostrar(nombre, maxima, marcas)`, `poner(vida)` y `ocultar()`; o se enlaza a su fuente con
## `vincular()` y la barra escucha sus señales (nadie del combate la pinta a mano).
##
## Se llena en 0,8 s al aparecer. Al herirle, baja al momento y lo perdido se queda en dorado 0,4 s antes de vaciarse.
## Al llegar a una marca, la barra late una vez. Sin números. Contrato de la fuente: señal `vida_cambiada(vida, maxima)`
## y, para ocultarse, `derrotado`.

const ANCHO_REL := 0.56
const ALTO_BARRA := 18.0
const DESDE_BORDE := 72.0  ## px del borde inferior a la base de la barra
const ALTO_NOMBRE := 30.0
const T_LLENADO := 0.8
const T_RASTRO := 0.4  ## lo perdido se queda en dorado este tiempo
const T_VACIAR := 0.25  ## y luego se vacía en este
const T_LATIDO := 0.35
const T_OCULTAR := 1.0  ## tras `derrotado`, la barra se va a este tiempo
const T_DESVANECER := 0.3

const C_FONDO := Color(0.04, 0.03, 0.03, 0.92)
const C_VIDA := Color(0.82, 0.24, 0.13)
const C_VIDA_ALTA := Color(0.95, 0.34, 0.16)
const C_RASTRO := Color(0.95, 0.76, 0.25)
const C_MARCO := Color(0.78, 0.64, 0.35)
const C_MARCA := Color(0.96, 0.92, 0.8)
const C_NOMBRE := Color(0.96, 0.92, 0.8)

var latidos := 0  ## veces que ha latido (lo leen las pruebas)

var _nombre := ""
var _maxima := 1
var _marcas: Array[float] = []
var _vida := 1
var _llenado := 0.0  ## 0–1: cuánto se ha llenado la barra al aparecer
var _rastro := 1.0  ## fracción hasta la que llega el dorado (≥ la vida actual)
var _t_rastro := 0.0
var _t_latido := -1.0
var _activa := false
var _t_ocultar := -1.0
var _t_desvanecer := -1.0
var _fuente: Object


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = (1.0 - ANCHO_REL) * 0.5
	anchor_right = (1.0 + ANCHO_REL) * 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 0.0
	offset_right = 0.0
	offset_bottom = -DESDE_BORDE + 0.0
	offset_top = -DESDE_BORDE - ALTO_BARRA - ALTO_NOMBRE
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


## Muestra la barra de un jefe: nombre, vida máxima y marcas (fracciones de 0 a 1, p. ej. 0.25, 0.5 y 0.75).
func mostrar(nombre: String, maxima: int, marcas: Array[float]) -> void:
	_nombre = nombre
	_maxima = maxi(maxima, 1)
	_marcas = marcas
	_vida = _maxima
	_rastro = 1.0
	_t_rastro = 0.0
	_t_latido = -1.0
	_llenado = 0.0
	_activa = true
	_t_ocultar = -1.0
	_t_desvanecer = -1.0
	modulate.a = 1.0
	visible = true
	queue_redraw()


## Pone la vida actual: baja al momento (lo perdido queda en dorado) y, si cruza una marca, late.
func poner(vida: int) -> void:
	var antes := fraccion()
	_vida = clampi(vida, 0, _maxima)
	var ahora := fraccion()
	if ahora < antes:
		_t_rastro = T_RASTRO  # el dorado espera y luego se vacía
		_rastro = maxf(_rastro, antes)
		for m in _marcas:
			if antes > m and ahora <= m:
				_t_latido = 0.0
				latidos += 1
	elif ahora > _rastro:
		_rastro = ahora
	queue_redraw()


## Se va (con un fundido corto) al cabo de `tras` segundos.
func ocultar(tras := 0.0) -> void:
	_t_ocultar = tras
	if tras <= 0.0:
		_t_ocultar = -1.0
		_t_desvanecer = T_DESVANECER


## Escucha a la fuente: `vida_cambiada(vida, maxima)` mueve la barra y `derrotado` la oculta 1 s después.
func vincular(fuente: Object, nombre: String, marcas: Array[float]) -> void:
	desvincular()
	_fuente = fuente
	var maxima: int = fuente.get(&"vida_maxima") if fuente.get(&"vida_maxima") != null else 1
	mostrar(nombre, maxima, marcas)
	fuente.connect(&"vida_cambiada", _al_cambiar_vida)
	if fuente.has_signal(&"derrotado"):
		fuente.connect(&"derrotado", _al_derrotar)


func desvincular() -> void:
	if is_instance_valid(_fuente):
		if _fuente.is_connected(&"vida_cambiada", _al_cambiar_vida):
			_fuente.disconnect(&"vida_cambiada", _al_cambiar_vida)
		if _fuente.has_signal(&"derrotado") and _fuente.is_connected(&"derrotado", _al_derrotar):
			_fuente.disconnect(&"derrotado", _al_derrotar)
	_fuente = null


func _al_cambiar_vida(vida: int, maxima: int) -> void:
	if maxima != _maxima:
		_maxima = maxi(maxima, 1)
	poner(vida)


func _al_derrotar() -> void:
	ocultar(T_OCULTAR)


func esta_activa() -> bool:
	return _activa


## Vida actual en 0–1.
func fraccion() -> float:
	return float(_vida) / float(_maxima)


## Hasta dónde llega el dorado, en 0–1 (≥ la vida mientras se vacía el rastro).
func fraccion_rastro() -> float:
	return maxf(_rastro, fraccion())


## Cuánto se ha llenado, en 0–1 (1 al terminar de aparecer).
func llenado() -> float:
	return _llenado


func nombre() -> String:
	return _nombre


func _process(delta: float) -> void:
	avanzar(delta)


## Un paso de tiempo (separado de `_process` para poder probarlo sin motor corriendo).
func avanzar(delta: float) -> void:
	if not _activa:
		return
	if _llenado < 1.0:
		_llenado = minf(_llenado + delta / T_LLENADO, 1.0)
	if _t_rastro > 0.0:
		_t_rastro -= delta
	elif _rastro > fraccion():
		_rastro = maxf(fraccion(), _rastro - delta / T_VACIAR)
	if _t_latido >= 0.0:
		_t_latido += delta
		if _t_latido >= T_LATIDO:
			_t_latido = -1.0
	if _t_ocultar >= 0.0:
		_t_ocultar -= delta
		if _t_ocultar <= 0.0:
			_t_ocultar = -1.0
			_t_desvanecer = T_DESVANECER
	if _t_desvanecer >= 0.0:
		_t_desvanecer -= delta
		modulate.a = clampf(_t_desvanecer / T_DESVANECER, 0.0, 1.0)
		if _t_desvanecer <= 0.0:
			_t_desvanecer = -1.0
			_activa = false
			visible = false
			desvincular()
	queue_redraw()


func _draw() -> void:
	if not _activa:
		return
	var ancho := size.x
	var y := ALTO_NOMBRE
	var latido := 0.0
	if _t_latido >= 0.0:  # un solo latido: sube y baja
		latido = sin(PI * _t_latido / T_LATIDO)
	var extra := 4.0 * latido
	var barra := Rect2(0.0, y - extra * 0.5, ancho, ALTO_BARRA + extra)
	draw_rect(barra, C_FONDO)
	var lleno := minf(fraccion(), _llenado)
	var rastro := minf(fraccion_rastro(), _llenado)
	if rastro > lleno:
		draw_rect(Rect2(barra.position.x + 2.0 + (ancho - 4.0) * lleno, barra.position.y + 2.0,
				(ancho - 4.0) * (rastro - lleno), barra.size.y - 4.0), C_RASTRO)
	if lleno > 0.0:
		var r := Rect2(barra.position.x + 2.0, barra.position.y + 2.0, (ancho - 4.0) * lleno, barra.size.y - 4.0)
		draw_rect(r, C_VIDA)
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, r.size.y * 0.35), C_VIDA_ALTA)
	draw_rect(barra, C_MARCO, false, 1.5)
	for m in _marcas:
		var x := 2.0 + (ancho - 4.0) * m
		var c := Vector2(x, barra.position.y + barra.size.y * 0.5)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(4, 0), c + Vector2(0, 6),
				c + Vector2(-4, 0)]), C_MARCA)
	var fuente := ThemeDB.fallback_font
	draw_string(fuente, Vector2(2.0, ALTO_NOMBRE - 8.0), _nombre, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, C_NOMBRE)
