class_name Deambulante
extends Personaje
## Personaje de exhibición: pasea por su zona sin hacer nada más. Sirve para ver cómo se mueven los modelos nuevos
## con sus animaciones (la sala del trono, junto a la zona de inicio, es el «probador» de personajes).
##   PARADO     en reposo un rato
##   CAMINANDO  va andando a un punto al azar de su zona, a «radio_paseo» de su sitio como mucho
##   CORRIENDO  igual, pero corriendo (de vez en cuando, para ver también ese clip)
## Ni ataca ni recibe golpes (no implementa el contrato «golpeable») y no se le puede fijar. Su capa es NEUTRALES:
## el caballero choca con él y los demás deambulantes también.

enum Estado { PARADO, CAMINANDO, CORRIENDO }

const T_MAX_TRAMO := 8.0  ## s: si en este tiempo no llega a su destino, se para
const T_ATASCO := 0.5  ## s yendo a menos de un tercio de su velocidad (le estorba otro personaje): se para

@export var radio_paseo := 3.0  ## m alrededor de su sitio
@export var vel_caminar := 0.6
@export var vel_correr := 2.0
@export var prob_correr := 0.25  ## probabilidad de que el siguiente tramo sea corriendo
@export var pausa := Vector2(1.5, 4.0)  ## s de reposo entre tramo y tramo (mínimo, máximo)

var estado := Estado.PARADO
var zona: StringName
var tramos := 0  ## tramos de paseo empezados (lo miran las pruebas)

var _casa: Vector3
var _destino: Vector3
var _t_pausa := 0.0
var _t_atascado := 0.0


func _ready() -> void:
	add_to_group(&"deambulantes")
	collision_layer = Capas.NEUTRALES
	collision_mask = Capas.ESCENARIO | Capas.JUGADOR | Capas.NEUTRALES
	_casa = global_position
	_destino = _casa
	zona = Nivel.zona_en(_casa)
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	var sin_acciones: Array[StringName] = []
	anim = Animador.new(modelo, sin_acciones, vel_caminar, vel_correr)
	_t_pausa = randf_range(0.3, pausa.x)


func _physics_process(delta: float) -> void:
	t_estado += delta
	var v := Vector3.ZERO
	if estado == Estado.PARADO:
		_t_pausa -= delta
		if _t_pausa <= 0.0:
			_echar_a_andar()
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
