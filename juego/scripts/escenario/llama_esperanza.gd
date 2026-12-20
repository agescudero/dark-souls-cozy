class_name LlamaEsperanza
extends Node3D
## Llamita de esperanza (tutorial ⑨ ⑩): una llama blanca pequeña que flota a 0,8 m del suelo con un vaivén suave y da
## una luz blanca tenue. La regla de color reserva el blanco puro para la esperanza: estas llamitas
## y las antorchas de la diosa (EstatuaDiosa).
## Con el caballero cerca (radio 4,5 = 2,5 m) vuela hacia él y se recoge al llegar a 0,6 m (radio 0,7): suma su valor a
## EstadoJuego, suena un tintineo, el caballero se ilumina 0,5 s y el mando vibra un poco.
## La pone el nivel (en el suelo, donde el nodo; la llama flota sola a su altura). Se recoge por distancia (como
## Interactuable), sin Area3D: el radio es exacto.

signal recogida(valor: int)

@export var valor := 1  ## esperanza que suma
@export var altura := 0.8  ## m sobre el suelo
@export var radio_iman := Medidas.radio(4.5)  ## 2,5 m: a esta distancia vuela hacia el caballero
@export var radio_recoger := Medidas.radio(0.7)  ## 0,6 m
@export var vel_iman := 4.5  ## m/s máximos al volar hacia él
@export var energia_luz := 0.9
@export var alcance_luz := 3.2  ## m (la del desvío alumbra más: su brillo invita desde el camino)
@export var t_aparecer := 0.6  ## s que tarda en subir a su altura al aparecer (cuando la suelta un esqueleto)
@export var t_antes_iman := 0.8  ## s tras aparecer en que aún no vuela hacia el caballero: que se vea antes de cogerla
@export var escala_base := 1.0  ## tamaño de la llama (el parpadeo se multiplica por él); ESCALA_GRANDE para la de un jefe

var es_monton := false  ## el montón de la muerte (ver soltar_monton)

const COLOR := Color(1, 1, 1)
## Llamita grande (la de un jefe, tarea esperanza-enemigos): la misma llama, más grande y con más luz. A ojo.
const ESCALA_GRANDE := 1.7
const ALCANCE_GRANDE := 5.0  ## m
const ENERGIA_GRANDE := 1.8

var _llama: Node3D
var _luz: OmniLight3D
var _t := 0.0
var _alto := 0.0  ## m de la llama sobre el nodo, sin el vaivén (sube al aparecer)
var _volando := false
var _vel := 0.0
var _recogida := false
var _jugador: Jugador
var _arco_desde := Vector3.ZERO
var _arco_dura := 0.0  ## > 0: vuelo en arco en curso (ver volar_a)
var _arco_t := 0.0
var _arco_alto := 0.0


## Cruza flotando hasta el pecho de «objetivo» en «duracion» s, con un arco de «altura_arco» m, siguiéndole si se mueve, y
## se recoge sola al llegar (tutorial 02, ⑲). Mientras tanto no hace caso del imán.
func volar_a(objetivo: Jugador, duracion: float, altura_arco: float) -> void:
	_jugador = objetivo
	_arco_desde = punto_llama()
	_arco_dura = maxf(duracion, 0.01)
	_arco_t = 0.0
	_arco_alto = altura_arco


func _volar_en_arco(delta: float) -> void:
	_arco_t += delta
	var x := minf(_arco_t / _arco_dura, 1.0)
	var k := x * x * (3.0 - 2.0 * x)  # sale y llega despacio
	var punto := _arco_desde.lerp(pecho(_jugador), k) + Vector3.UP * (4.0 * _arco_alto * k * (1.0 - k))
	global_position += punto - punto_llama()
	if x >= 1.0:
		_recoger()


## Una llamita en el suelo, en pos (coordenadas de «padre»), hija suya: flota sola a su altura.
static func soltar(padre: Node3D, pos: Vector3, valor_ := 1, alcance := 3.2, energia := 0.9) -> LlamaEsperanza:
	var l := (load("res://escenas/llama_esperanza.tscn") as PackedScene).instantiate() as LlamaEsperanza
	l.valor = valor_
	l.alcance_luz = alcance
	l.energia_luz = energia
	l.position = pos
	padre.add_child(l)
	return l


func _ready() -> void:
	add_to_group(&"llamas_esperanza")
	_llama = crear_llama(energia_luz, alcance_luz)
	add_child(_llama)
	_luz = _llama.get_node(^"Luz") as OmniLight3D
	# Aparece desde abajo (la suelta un esqueleto al caer).
	_alto = altura * 0.35
	_llama.position.y = _alto
	var t := create_tween()
	t.tween_property(self, "_alto", altura, t_aparecer).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _physics_process(delta: float) -> void:
	_t += delta
	if _recogida:
		return
	if not _jugador:
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		if not _jugador:
			return
	if _arco_dura > 0.0:
		_volar_en_arco(delta)
		return
	var meta := pecho(_jugador)
	var donde := punto_llama()
	var dist := donde.distance_to(meta)
	if not _volando and _t >= t_antes_iman and dist <= radio_iman and _jugador.esta_vivo():
		_volando = true
	if _volando:
		_vel = minf(_vel + 12.0 * delta, vel_iman)
		var paso := (meta - donde).limit_length(_vel * delta)
		global_position += paso
		dist = punto_llama().distance_to(meta)
		if dist <= radio_recoger:
			_recoger()
			return
	# Vaivén suave (quieto mientras vuela) y parpadeo de la luz.
	if not _volando:
		_llama.position.y = _alto + 0.05 * sin(_t * 2.3)
	_llama.scale = Vector3.ONE * escala_base * (1.0 + 0.06 * sin(_t * 9.0) + 0.04 * sin(_t * 23.0))
	_luz.light_energy = energia_luz * (1.0 + 0.13 * sin(_t * 7.0))


## Dónde está la llama ahora (el nodo está en el suelo; la llama, encima).
func punto_llama() -> Vector3:
	return _llama.global_position if _llama else global_position + Vector3.UP * altura


## A dónde vuela: el pecho del caballero, más o menos a la altura de la llama.
static func pecho(j: Node3D) -> Vector3:
	return j.global_position + Vector3.UP * 0.55


func esta_recogida() -> bool:
	return _recogida


func _recoger() -> void:
	_recogida = true
	if es_monton:
		# El montón de la muerte: se cobra del registro (que lo borra) y suena el alivio, no el tintineo.
		EstadoJuego.recoger_monton()
		Sonidos.reproducir(&"esperanza_recuperada")
		var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
		if interfaz:
			interfaz.mostrar_mensaje_narrativo(tr(&"esperanza_recuperada"))
	else:
		EstadoJuego.sumar_esperanza(valor)
		Sonidos.reproducir(&"esperanza")
	Efectos.luz_esperanza(_jugador)
	Input.start_joy_vibration(0, 0.25, 0.45, 0.2)  # vibración ligera (si hay mando)
	recogida.emit(valor)
	queue_free()


## El montón que deja una muerte (tarea muerte-souls): una llamita grande de «valor_» esperanza, sin espera de aparición.
## Recogerla lo cobra del registro de EstadoJuego (que se borra), suena el alivio y sale el mensaje.
static func soltar_monton(padre: Node3D, pos: Vector3, valor_: int) -> LlamaEsperanza:
	var l := soltar(padre, pos, valor_, ALCANCE_GRANDE, ENERGIA_GRANDE)
	l.escala_base = ESCALA_GRANDE
	l.es_monton = true
	l.t_antes_iman = 0.0
	l.add_to_group(MontonEsperanza.GRUPO)
	return l


## La llama blanca de la esperanza (núcleo, halo, luz sin sombras «Luz» y chispas), sin comportamiento. La comparten la
## llamita y las antorchas de la diosa (EstatuaDiosa): un solo aspecto para la esperanza.
static func crear_llama(energia: float, alcance: float) -> Node3D:
	var llama := Node3D.new()
	llama.name = "Llama"
	var nucleo := MeshInstance3D.new()
	nucleo.name = "Nucleo"
	nucleo.mesh = Recursos.obtener(&"llama_nucleo", _malla_llama.bind(0.055, 0.2))
	nucleo.material_override = Recursos.obtener(&"llama_nucleo_mat", _material.bind(1.0, 4.0))
	nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	llama.add_child(nucleo)
	var halo := MeshInstance3D.new()
	halo.name = "Halo"
	halo.mesh = Recursos.obtener(&"llama_halo", _malla_llama.bind(0.11, 0.34))
	halo.material_override = Recursos.obtener(&"llama_halo_mat", _material.bind(0.28, 2.0))
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	llama.add_child(halo)
	var luz := OmniLight3D.new()
	luz.name = "Luz"
	luz.light_color = COLOR
	luz.light_energy = energia
	luz.omni_range = alcance
	luz.omni_attenuation = 1.4
	llama.add_child(luz)
	llama.add_child(_chispas())
	return llama


static func _chispas() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Chispas"
	p.amount = 10
	p.lifetime = 1.2
	p.mesh = Recursos.obtener(&"llama_chispa", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.012
		m.height = 0.024
		m.radial_segments = 4
		m.rings = 2
		return m)
	p.material_override = Recursos.obtener(&"llama_nucleo_mat", _material.bind(1.0, 4.0))
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.06
	p.direction = Vector3.UP
	p.spread = 25.0
	p.gravity = Vector3(0, 0.25, 0)
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.25
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	p.local_coords = false
	return p


## Llama: una gota alargada (esfera estirada hacia arriba).
static func _malla_llama(radio: float, alto: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = radio
	m.height = alto
	m.radial_segments = 10
	m.rings = 6
	return m


static func _material(opacidad: float, emision: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(COLOR, opacidad)
	m.emission_enabled = true
	m.emission = COLOR
	m.emission_energy_multiplier = emision
	if opacidad < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m
