class_name Fijador
extends RefCounted
## Componente del caballero: fijar enemigo («lock-on»). Elige a quién se fija, cambia de fijado con el stick derecho
## (acciones «fijar_izq» y «fijar_der») o con la rueda del ratón (rueda()), suelta el foco al morir o alejarse y pinta la marca ▼ sobre el fijado.
##
## Es un objeto ayudante (RefCounted, como un objeto Java normal) que el Jugador crea y llama en cada paso de
## física: así jugador.gd no carga con esta lógica, y el orden de ejecución lo decide el Jugador.

const ALTURA_MARCA := 1.45  ## m sobre los pies del fijado
const PENALIZA_ESPALDA := 1.6  ## al elegir el más cercano, lo que está a la espalda cuenta como más lejos

var objetivo: Enemigo = null  ## enemigo fijado (null = ninguno)
var alcance := 9.0  ## m a los que se puede fijar

var _jugador: Jugador
var _marca: Label3D


func _init(jugador: Jugador, p_alcance: float) -> void:
	_jugador = jugador
	alcance = p_alcance
	_marca = Efectos.etiqueta("▼", 56, Color(1.0, 0.85, 0.5), 12)
	_marca.top_level = true  # no gira ni se mueve con el caballero
	_marca.visible = false
	jugador.add_child(_marca)


## Una vez por paso de física. puede_fijar: false si el caballero está caído o reapareciendo (suelta el foco).
func actualizar(puede_fijar: bool) -> void:
	if not puede_fijar:
		objetivo = null
	elif objetivo and (not is_instance_valid(objetivo) or not objetivo.esta_vivo()):
		objetivo = mas_cercano(radio_refijar())  # muerto: el foco salta al más cercano, si lo hay
	elif objetivo and objetivo.global_position.distance_to(_jugador.global_position) > alcance_de(objetivo) * 1.4:
		objetivo = null
	if not puede_fijar:
		pass
	elif Input.is_action_just_pressed(&"fijar"):
		objetivo = null if objetivo else mas_cercano()
	elif objetivo and Input.is_action_just_pressed(&"fijar_der") and not Controles.derecho_vertical():
		objetivo = siguiente(1)
	elif objetivo and Input.is_action_just_pressed(&"fijar_izq") and not Controles.derecho_vertical():
		objetivo = siguiente(-1)
	_marca.visible = objetivo != null
	if objetivo:
		_marca.global_position = objetivo.global_position + Vector3.UP * ALTURA_MARCA


## Radio para saltar de foco cuando muere el fijado: la mitad del campo visual del encuadre normal (el alto que
## abarca la cámara ortográfica, 8,5 m → 4,25 m). No sigue al zoom: alejar la vista no debe dar ventaja en combate.
func radio_refijar() -> float:
	var cam := _jugador.camara
	return cam.tamano * 0.5 if cam else alcance * 0.5


func a_tiro() -> Array[Enemigo]:
	var lista: Array[Enemigo] = []
	for n: Node in _jugador.get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if e and e.esta_vivo() and e.global_position.distance_to(_jugador.global_position) <= alcance_de(e):
			lista.append(e)
	return lista


## El enemigo más cercano dentro de «radio»; se prefiere lo que se tiene delante.
func mas_cercano(radio := INF) -> Enemigo:
	var mejor: Enemigo = null
	var mejor_d := INF
	for e in a_tiro():
		var v := e.global_position - _jugador.global_position
		if v.length() > radio:
			continue
		var d := v.length() * (1.0 if v.normalized().dot(_jugador.frente_visual()) > 0.0 else PENALIZA_ESPALDA)
		if d < mejor_d:
			mejor_d = d
			mejor = e
	return mejor


## La rueda del ratón con un enemigo fijado: hacia abajo, el siguiente a la derecha; hacia arriba, el de la izquierda.
## Sin fijado no hace nada aquí (la rueda hace zoom: CamaraIso).
func rueda(sentido: int) -> void:
	if objetivo:
		objetivo = siguiente(sentido)


## El siguiente enemigo hacia la derecha (+1) o la izquierda (-1) DE LA PANTALLA.
func siguiente(sentido: int) -> Enemigo:
	var cam := _jugador.get_viewport().get_camera_3d()
	if not cam:
		return objetivo
	var x_actual := cam.unproject_position(objetivo.global_position).x
	var mejor: Enemigo = objetivo
	var mejor_dx := INF
	for e in a_tiro():
		if e == objetivo:
			continue
		var dx := (cam.unproject_position(e.global_position).x - x_actual) * sentido
		if dx > 0.0 and dx < mejor_dx:
			mejor_dx = dx
			mejor = e
	return mejor


## A cuántos metros se puede fijar a «e»: el suyo (`Enemigo.alcance_fijado`, p. ej. 20 m el jefe) o, si no lo tiene,
## el del caballero.
func alcance_de(e: Enemigo) -> float:
	return e.alcance_fijado if e.alcance_fijado > 0.0 else alcance
