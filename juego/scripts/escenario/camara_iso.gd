class_name CamaraIso
extends Camera3D
## Cámara isométrica ortográfica que sigue al jugador con suavizado.
##
## Ortográfica = sin perspectiva: las paralelas no convergen, como en Tunic o en un diorama.
## Se coloca girada 45° en Y y bajada unos 35° (el ángulo isométrico clásico) y a una distancia fija;
## con proyección ortográfica la distancia no cambia el tamaño, solo evita que corte el escenario.
##
## Zoom (tarea «zoom»): tres encuadres, cerca · normal · lejos. Acercar baja la cámara unos grados (la escena se ve
## más a nivel); alejar la sube (más cenital). Un golpe de stick derecho arriba / abajo (o rueda, Re Pág / Av Pág)
## = un paso, con una transición suave. Es solo vista: no cambia el combate (ver Fijador.radio_refijar).

enum Zoom { CERCA, NORMAL, LEJOS }
## Por nivel: alto visible (m) e inclinación (grados). NORMAL se rellena con «tamano» e «inclinacion».
const ZOOM_CERCA := Vector2(6.5, 28.0)
const ZOOM_LEJOS := Vector2(11.0, 40.0)
const RAPIDEZ_ZOOM := 7.5  ## 1/s; con 7,5 la transición está al 95 % en 0,4 s

@export var objetivo: CharacterBody3D
@export var tamano := 8.5  ## alto visible en metros
@export var inclinacion := 35.264  ## grados; atan(1/√2) es la isometría «verdadera»
@export var azimut := 45.0
@export var distancia := 30.0
@export var suavizado := 6.0  ## seguimiento horizontal (mayor = más pegada)
@export var suavizado_vertical := 3.0
@export var adelanto := 0.3  ## s de velocidad que la cámara se adelanta en la dirección de la marcha
@export var peso_fijado := 0.4  ## con un enemigo fijado, el encuadre se desplaza hacia él (0 = nada, 0.5 = punto medio)
@export_group("Duelo")
@export var peso_duelo_caballero := 0.35  ## foco del duelo: caballero, jefe y centro de la sala (suman 1)
@export var peso_duelo_jefe := 0.45
@export var peso_duelo_centro := 0.2
@export var factor_duelo := 1.35  ## cuánto se abre el encuadre durante el duelo
@export_group("")

var nivel := Zoom.NORMAL  ## nivel de zoom pedido (la cámara va hacia él)
var _bloqueos := {}  ## quién obliga ahora a verlo de lejos (ver forzar_lejos)
var _nivel_forzado := -1  ## ≥ 0: nivel de zoom impuesto (ver forzar_nivel); −1 = ninguno
var manual := false  ## las pruebas que fijan size a mano para sus fotos lo activan: el zoom deja de aplicarse
var inclinacion_actual := 0.0  ## grados, en transición hacia la del nivel
var foco_transparencias := Vector3.ZERO  ## lo último que se dijo a los sombreadores como posición del caballero
var sin_transparencias := false  ## la pone `Panoramica` mientras manda su cámara: nada se vuelve transparente
## Multiplica el alto visible del nivel de zoom (1 = el encuadre del nivel; 1,15 = un 15 % más abierto). Lo cambia
## ajustar_zoom() (el combate del claro del tutorial abre el encuadre). Se combina con los tres niveles.
var factor_zoom := 1.0
var _jefe_duelo: Node3D  ## con jefe, el foco es la mezcla del duelo y el peso del fijado no se aplica
var _centro_duelo := Vector3.ZERO
var _t_factor: Tween
## Enfoque de una cinemática (enfocar / volver_al_jugador): el encuadre va del caballero a «_enfoque» según
## «peso_enfoque» (0 = el caballero, 1 = el punto). Mismo ángulo: es un desplazamiento, no una cámara libre.
var peso_enfoque := 0.0
var _enfoque := Vector3.ZERO
var _nodo_enfoque: Node3D  ## si hay uno, el enfoque lo sigue en vivo (`enfocar_nodo`)
var _desfase_enfoque := Vector3.ZERO
var _t_enfoque: Tween

var _foco := Vector3.ZERO
var _adelanto := Vector3.ZERO
var _altura := 0.0
var _sacudida := 0.0
var _t := 0.0
var _toma_desde := Vector3.ZERO  ## toma de entrada (ver toma_desde): foco de partida
var _toma_encuadre := Vector2.ZERO  ## alto visible e inclinación de partida
var _toma_dur := 0.0
var _toma_t := 0.0


func _ready() -> void:
	add_to_group(&"camara")  # así la encuentra Efectos.sacudir() sin que nadie tenga que pasarla
	projection = PROJECTION_ORTHOGONAL
	size = tamano
	near = 0.1
	far = 100.0
	inclinacion_actual = inclinacion
	rotation_degrees = Vector3(-inclinacion, azimut, 0.0)
	# La cámara se mueve en _process (cada fotograma de pantalla) leyendo la posición interpolada del
	# jugador; si también la interpolase la física, iría con un fotograma de retraso.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	saltar_a_objetivo()


func _process(delta: float) -> void:
	if not objetivo:
		return
	_zoom(delta)
	var p := objetivo.get_global_transform_interpolated().origin
	# Altura: solo sigue el suelo sobre el que está el jugador, no cada salto (así no cabecea).
	if objetivo.is_on_floor() or p.y < _altura - 1.2 or p.y > _altura + 1.6:
		_altura = clampf(p.y, -1.5, 100.0)
	var v := objetivo.velocity
	_adelanto = _adelanto.lerp(Vector3(v.x, 0.0, v.z) * adelanto, 1.0 - exp(-2.5 * delta))
	var meta := foco_meta()
	_foco.x = lerpf(_foco.x, meta.x, 1.0 - exp(-suavizado * delta))
	_foco.z = lerpf(_foco.z, meta.z, 1.0 - exp(-suavizado * delta))
	_foco.y = lerpf(_foco.y, _altura + 0.45, 1.0 - exp(-suavizado_vertical * delta))
	if is_instance_valid(_nodo_enfoque):
		_enfoque = _nodo_enfoque.get_global_transform_interpolated().origin + _desfase_enfoque
	global_position = _vista(delta).lerp(_enfoque, peso_enfoque) + global_basis.z * distancia
	_avisar_transparencias(p)

	# Sacudida: desplazamiento del encuadre con ruido que se apaga rápido.
	_t += delta * 60.0
	_sacudida = move_toward(_sacudida, 0.0, delta * 0.6)
	h_offset = _sacudida * sin(_t * 1.7)
	v_offset = _sacudida * cos(_t * 2.3)


## Toma de entrada: la cámara empieza encuadrando «punto» con otro encuadre (alto visible en m e inclinación en grados)
## y llega al encuadre normal de juego en «duracion» s, con aceleración y frenada suaves. El despertar del tutorial (①).
func toma_desde(punto: Vector3, alto: float, inclinacion_grados: float, duracion: float) -> void:
	_toma_desde = punto
	_toma_encuadre = Vector2(alto, inclinacion_grados)
	_toma_dur = duracion
	_toma_t = 0.0


func cortar_toma() -> void:
	_toma_dur = 0.0


func en_toma() -> bool:
	return _toma_t < _toma_dur


## Dónde mira la cámara: el foco que sigue al caballero o, durante una toma, la mezcla con su punto de partida.
func _vista(delta: float) -> Vector3:
	if not en_toma():
		return _foco
	_toma_t += delta
	var k := smoothstep(0.0, 1.0, _toma_t / _toma_dur)
	var meta := encuadre(nivel_efectivo())
	size = lerpf(_toma_encuadre.x, meta.x * factor_zoom, k)
	rotation_degrees = Vector3(-lerpf(_toma_encuadre.y, meta.y, k), azimut, 0.0)
	return _toma_desde.lerp(_foco, k)


## Lo que tapa al caballero se vuelve casi transparente (arte/shaders/no_tapar.gdshaderinc). Los sombreadores lo
## calculan solos con dos «uniforms globales» (variables que leen todos a la vez; declarados en project.godot):
## dónde está el caballero y hacia dónde mira la cámara.
func _avisar_transparencias(p: Vector3) -> void:
	foco_transparencias = p
	# Con el «caballero» en las nubes ningún sombreador lo ve tapado.
	RenderingServer.global_shader_parameter_set(&"jugador_pos", Vector3(0.0, 1.0e6, 0.0) if sin_transparencias else p)
	RenderingServer.global_shader_parameter_set(&"camara_dir", -global_basis.z)


## Alto visible e inclinación (x, y) de un nivel de zoom.
func encuadre(n: Zoom) -> Vector2:
	match n:
		Zoom.CERCA:
			return ZOOM_CERCA
		Zoom.LEJOS:
			return ZOOM_LEJOS
	return Vector2(tamano, inclinacion)


## Abre (factor > 1) o cierra el encuadre respecto al de su nivel de zoom, en «duracion» s con aceleración y frenada
## suaves. El factor es absoluto: ajustar_zoom(1.15, …) y después ajustar_zoom(1.0, …) vuelve al encuadre normal.
func ajustar_zoom(factor: float, duracion: float) -> void:
	if _t_factor:
		_t_factor.kill()
	_t_factor = create_tween()
	_t_factor.tween_property(self, "factor_zoom", factor, duracion).set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN_OUT)


## Lleva el encuadre a «punto» en «duracion» s, con aceleración y frenada suaves (cinemática de las ruinas, ⑫). `peso`: 1 = el punto, 0,5 = a medias con el caballero.
func enfocar(punto: Vector3, duracion: float, peso := 1.0) -> void:
	_nodo_enfoque = null
	_enfoque = punto + Vector3.UP * 0.45  # a la misma altura relativa que el foco del caballero
	_mover_enfoque(peso, duracion)


## Como `enfocar`, pero el encuadre sigue a «nodo» en vivo (más «desfase»): derrota del mago negro, que vuela y se desliza.
## Se suelta con `enfocar` o `volver_al_jugador`; si el nodo desaparece, el encuadre se queda donde estaba.
func enfocar_nodo(nodo: Node3D, duracion: float, desfase := Vector3.UP * 0.45) -> void:
	_nodo_enfoque = nodo
	_desfase_enfoque = desfase
	_enfoque = nodo.global_position + desfase
	_mover_enfoque(1.0, duracion)


## Devuelve el encuadre al caballero en «duracion» s.
func volver_al_jugador(duracion: float) -> void:
	_nodo_enfoque = null
	_mover_enfoque(0.0, duracion)


## Enfoca «punto» a medias (`peso`) y vuelve sola: `ida` s hasta allí, a los `total` s de empezar regresa en `vuelta` s.
## Todo en el tween de la cámara: quien lo pide puede ser de un tramo dormido, cuyas esperas no avanzan. Otro enfoque lo corta.
func asomar(punto: Vector3, ida: float, peso: float, total: float, vuelta: float) -> void:
	enfocar(punto, ida, peso)
	_t_enfoque.tween_interval(maxf(total - ida, 0.0))
	_t_enfoque.tween_property(self, "peso_enfoque", 0.0, maxf(vuelta, 0.01)).set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN_OUT)


## Suelta cualquier enfoque al instante (al reaparecer, con la pantalla en negro).
func soltar_enfoque() -> void:
	if _t_enfoque:
		_t_enfoque.kill()
	_nodo_enfoque = null
	peso_enfoque = 0.0


## Encuadre de duelo (cámara de la llama, §5.7): el foco pasa a ser la mezcla de caballero, «jefe» y «centro» (en planta) y el
## encuadre se abre `factor_duelo`. Sustituye al peso del fijado. `terminar_duelo()` lo deshace.
func duelo(jefe: Node3D, centro: Vector3) -> void:
	_jefe_duelo = jefe
	_centro_duelo = Vector3(centro.x, 0.0, centro.z)
	ajustar_zoom(factor_duelo, 0.8)


func terminar_duelo() -> void:
	if _jefe_duelo == null:
		return
	_jefe_duelo = null
	ajustar_zoom(1.0, 0.8)


func en_duelo() -> bool:
	return is_instance_valid(_jefe_duelo)


## Hacia dónde tira el foco (en planta): el caballero con su adelanto y, si hay duelo, la mezcla de caballero, jefe y centro;
## si no, desplazado hacia el enemigo fijado (`peso_fijado`). Es lo que persigue `_process`; las pruebas lo leen.
func foco_meta() -> Vector3:
	var p := objetivo.get_global_transform_interpolated().origin
	var meta := Vector3(p.x, 0.0, p.z) + _adelanto
	var fijado: Node3D = objetivo.get(&"fijado")
	if is_instance_valid(_jefe_duelo):  # duelo: 40 % caballero + 40 % jefe + 20 % centro (no se suma el peso del fijado)
		var j := _jefe_duelo.get_global_transform_interpolated().origin
		var suma := peso_duelo_caballero + peso_duelo_jefe + peso_duelo_centro
		return (meta * peso_duelo_caballero + Vector3(j.x, 0.0, j.z) * peso_duelo_jefe + _centro_duelo * peso_duelo_centro) / suma
	if fijado:  # encuadra al caballero y al enemigo fijado a la vez
		var e := fijado.global_position
		meta = meta.lerp(Vector3(e.x, 0.0, e.z), peso_fijado)
	return meta


func enfocando() -> bool:
	return peso_enfoque > 0.001


func _mover_enfoque(meta: float, duracion: float) -> void:
	if _t_enfoque:
		_t_enfoque.kill()
	_t_enfoque = create_tween()
	_t_enfoque.tween_property(self, "peso_enfoque", meta, maxf(duracion, 0.01)).set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN_OUT)


## Obliga a ver de lejos, sin poder acercar, mientras «motivo» no lo suelte (salas donde hay que ver lo de enfrente).
## El nivel que eligió el jugador se conserva y vuelve al soltar el último motivo.
func forzar_lejos(motivo: StringName, activo: bool) -> void:
	if activo:
		_bloqueos[motivo] = true
	else:
		_bloqueos.erase(motivo)


## Obliga a ver con ese nivel de zoom (p. ej. `Zoom.CERCA` en la caída del mago negro) sin que el jugador lo cambie, hasta
## `soltar_nivel()`. Manda sobre `forzar_lejos`. El nivel que eligió el jugador (`nivel`) no se toca.
func forzar_nivel(forzado: Zoom) -> void:
	_nivel_forzado = forzado


func soltar_nivel() -> void:
	_nivel_forzado = -1


func zoom_bloqueado() -> bool:
	return _nivel_forzado >= 0 or not _bloqueos.is_empty()


func nivel_efectivo() -> Zoom:
	if _nivel_forzado >= 0:
		return _nivel_forzado as Zoom
	return Zoom.LEJOS if zoom_bloqueado() else nivel


func acercar() -> void:
	_paso(-1)


func alejar() -> void:
	_paso(1)


func _paso(sentido: int) -> void:
	if zoom_bloqueado():
		return
	nivel = clampi(nivel + sentido, Zoom.CERCA, Zoom.LEJOS) as Zoom  # en los extremos no hace nada


func _zoom(delta: float) -> void:
	# Teclas y stick: un paso por pulsación (mantener no encadena). Del stick derecho solo cuenta el golpe
	# vertical: si pesa más el horizontal, es un cambio de fijado (Controles.derecho_vertical). La rueda no pasa
	# por aquí (no queda «recién pulsada»): va por _unhandled_input.
	if Input.is_action_just_pressed(&"zoom_cerca") and Controles.derecho_vertical():
		acercar()
	elif Input.is_action_just_pressed(&"zoom_lejos") and Controles.derecho_vertical():
		alejar()
	if manual:
		return
	var meta := encuadre(nivel_efectivo())
	var k := 1.0 - exp(-RAPIDEZ_ZOOM * delta)
	size = lerpf(size, meta.x * factor_zoom, k)
	inclinacion_actual = lerpf(inclinacion_actual, meta.y, k)
	rotation_degrees = Vector3(-inclinacion_actual, azimut, 0.0)


## La rueda del ratón manda pulsar y soltar en el mismo instante: se lee como evento, no como estado. Solo hace zoom
## sin enemigo fijado (con uno, cambia de objetivo).
func _unhandled_input(evento: InputEvent) -> void:
	var rueda := evento as InputEventMouseButton
	if not rueda or not rueda.pressed:
		return
	if objetivo and objetivo.get(&"fijado"):
		return  # con un enemigo fijado la rueda cambia de objetivo (Jugador._unhandled_input), no hace zoom
	if evento.is_action_pressed(&"rueda_arriba"):
		acercar()
	elif evento.is_action_pressed(&"rueda_abajo"):
		alejar()


func saltar_a_objetivo() -> void:
	if not objetivo:
		return
	var p := objetivo.global_position
	_altura = p.y
	_adelanto = Vector3.ZERO
	_foco = Vector3(p.x, p.y + 0.45, p.z)
	global_position = _foco + global_basis.z * distancia


func sacudir(intensidad: float) -> void:
	_sacudida = maxf(_sacudida, intensidad)


func aterrizaje(tiempo_en_el_aire: float) -> void:
	if tiempo_en_el_aire > 0.6:
		sacudir(0.05 * tiempo_en_el_aire)
