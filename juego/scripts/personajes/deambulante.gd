class_name Deambulante
extends Personaje
## Personaje de exhibición: pasea por su zona sin hacer nada más. Sirve para ver cómo se mueven los modelos nuevos
## con sus animaciones (la sala del trono, junto a la zona de inicio, es el «probador» de personajes).
##   PARADO     en reposo un rato
##   CAMINANDO  va andando a un punto al azar de su zona, a «radio_paseo» de su sitio como mucho
##   CORRIENDO  igual, pero corriendo (de vez en cuando, para ver también ese clip)
##   GESTO      hace uno de sus «gestos» (si tiene) al empezar una pausa; no echa a andar hasta acabarlo
## Ni ataca ni recibe golpes (no implementa el contrato «golpeable») y no se le puede fijar. Su capa es NEUTRALES:
## el caballero choca con él y los demás deambulantes también.

enum Estado { PARADO, CAMINANDO, CORRIENDO, GESTO }

const T_MAX_TRAMO := 8.0  ## s: si en este tiempo no llega a su destino, se para
const T_ATASCO := 0.5  ## s yendo a menos de un tercio de su velocidad (le estorba otro personaje): se para
const FUNDIDO_GESTO := 0.2  ## s para volver del gesto al reposo (los gestos acaban en su misma pose)

@export var radio_paseo := 3.0  ## m alrededor de su sitio
@export var vel_caminar := 0.6
@export var vel_correr := 2.0
@export var prob_correr := 0.25  ## probabilidad de que el siguiente tramo sea corriendo
@export var pausa := Vector2(1.5, 4.0)  ## s de reposo entre tramo y tramo (mínimo, máximo)
@export var gestos: Array[StringName] = []  ## clips que hace a veces al pararse (de uno en bucle, una vuelta)
@export var prob_gesto := 0.5  ## probabilidad de hacer uno al empezar una pausa
@export var zancadas := Vector2(1.0, 2.0)  ## m por ciclo de sus clips caminar y correr (ver Animador.zancadas)

var estado := Estado.PARADO
var zona: StringName
var tramos := 0  ## tramos de paseo empezados (lo miran las pruebas)
var gesto := &""  ## clip del gesto en marcha ("" = ninguno)

var _casa: Vector3
var _destino: Vector3
var _t_pausa := 0.0
var _t_atascado := 0.0
var _t_gesto := 0.0  ## s que le quedan al gesto


func _ready() -> void:
	add_to_group(&"deambulantes")
	collision_layer = Capas.NEUTRALES
	collision_mask = Capas.ANDAR | Capas.JUGADOR | Capas.NEUTRALES
	_casa = global_position
	_destino = _casa
	zona = zona_en(_casa)
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, gestos, vel_caminar, vel_correr)
	anim.zancadas = zancadas
	_t_pausa = randf_range(0.3, pausa.x)


func _physics_process(delta: float) -> void:
	t_estado += delta
	var v := Vector3.ZERO
	if estado == Estado.PARADO:
		_t_pausa -= delta
		if _t_pausa <= 0.0:
			_echar_a_andar()
	elif estado == Estado.GESTO:
		_t_gesto -= delta
		if _t_gesto <= 0.0:
			_acabar_gesto()
	else:
		var d := (_destino - global_position) * Vector3(1, 0, 1)
		if d.length() < 0.2 or t_estado > T_MAX_TRAMO or not paso_libre(d.normalized(), zona):
			_parar()
		else:
			var rapidez := vel_correr if estado == Estado.CORRIENDO else vel_caminar
			v = d.normalized() * rapidez
			var va := Vector2(velocity.x, velocity.z).length()
			_t_atascado = _t_atascado + delta if t_estado > 0.4 and va < rapidez / 3.0 else 0.0
			if _t_atascado > T_ATASCO:
				_parar()
				v = Vector3.ZERO
			girar_hacia(d, 5.0 if estado == Estado.CAMINANDO else 9.0, delta)
	andar(v, delta)
	if not is_on_floor():
		velocity.y -= 30.0 * delta
	move_and_slide()
	anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), is_on_floor())
	_girar_modelo(delta, 8.0)


func _echar_a_andar() -> void:
	_destino = punto_de_paseo(_casa, radio_paseo, zona)
	estado = Estado.CORRIENDO if randf() < prob_correr else Estado.CAMINANDO
	t_estado = 0.0
	tramos += 1


func _parar() -> void:
	estado = Estado.PARADO
	_t_atascado = 0.0
	t_estado = 0.0
	_t_pausa = randf_range(pausa.x, pausa.y)
	if not gestos.is_empty() and randf() < prob_gesto:
		hacer_gesto(gestos.pick_random() as StringName)


## Hace un gesto de los suyos, parado en el sitio; al acabar sigue con su pausa.
func hacer_gesto(clip: StringName) -> void:
	var reproductor := modelo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	gesto = clip
	estado = Estado.GESTO
	_t_gesto = reproductor.get_animation(clip).length - FUNDIDO_GESTO
	anim.poner(clip, 0.0, 0.1)


func _acabar_gesto() -> void:
	anim.soltar(FUNDIDO_GESTO)
	gesto = &""
	estado = Estado.PARADO
	t_estado = 0.0


## Pasea y hace gestos: no hay nada suyo que se tenga que ver sin mirarlo.
func puede_abaratarse() -> bool:
	return true
