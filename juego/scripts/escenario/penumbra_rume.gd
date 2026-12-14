class_name PenumbraRume
extends Node
## Penumbra del poblado Rume (tarea poblado-rume): al cruzar el túnel se apagan el sol, el relleno y el ambiente de la
## demo. Depende de dónde está el caballero, no de un temporizador: si se para a mitad del túnel, la luz también.
## Los valores de fuera se leen de la escena al empezar; al salir quedan exactamente iguales.

## Suelo del poblado y el túnel (x, z): fuera de aquí no hay penumbra.
const CUEVA := Rect2(-17, 12.6, 13, 9)
const X_EMPIEZA := -4.5  ## m: dentro del túnel, donde empieza a oscurecer
const X_DENTRO := -7.0  ## m: boca de la plaza, ya del todo oscuro
const RETRASO := 0.5  ## s que tarda como mucho en ir de fuera a dentro (una reaparición no da un salto)

@export var sol: DirectionalLight3D
@export var relleno: DirectionalLight3D
@export var entorno: WorldEnvironment
@export var sol_dentro := 0.4
@export var relleno_dentro := 0.2
@export var ambiente_dentro := Color("5c7a6e")
@export var energia_dentro := 1.1
@export var niebla_dentro := Color("020504")  ## la niebla baja sube y se vuelve negra: tapa el agua de alrededor
@export var altura_niebla_dentro := -0.15
@export var densidad_niebla_dentro := 3.0

var aplicada := 0.0  ## penumbra puesta ahora mismo (0 fuera, 1 dentro)

var _sol_fuera: float
var _relleno_fuera: float
var _ambiente_fuera: Color
var _energia_fuera: float
var _niebla_fuera: Color
var _altura_niebla_fuera: float
var _densidad_niebla_fuera: float


## Penumbra que toca en un punto: 0 en el resto de la demo, 1 en la plaza y una transición suave por el túnel.
static func cantidad(p: Vector3) -> float:
	if not CUEVA.has_point(Vector2(p.x, p.z)):
		return 0.0
	return smoothstep(0.0, 1.0, inverse_lerp(X_EMPIEZA, X_DENTRO, p.x))


func _ready() -> void:
	# Una copia: el Environment de la escena lo guarda la caché de recursos, y al recargarla saldría ya oscurecido.
	entorno.environment = entorno.environment.duplicate() as Environment
	_sol_fuera = sol.light_energy
	_relleno_fuera = relleno.light_energy
	_ambiente_fuera = entorno.environment.ambient_light_color
	_energia_fuera = entorno.environment.ambient_light_energy
	_niebla_fuera = entorno.environment.fog_light_color
	_altura_niebla_fuera = entorno.environment.fog_height
	_densidad_niebla_fuera = entorno.environment.fog_height_density


func _process(delta: float) -> void:
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Node3D
	if jugador == null:
		return
	var antes := aplicada
	aplicada = move_toward(aplicada, cantidad(jugador.global_position), delta / RETRASO)
	if aplicada != antes:
		_aplicar()


func _aplicar() -> void:
	var e := entorno.environment
	sol.light_energy = lerpf(_sol_fuera, sol_dentro, aplicada)
	relleno.light_energy = lerpf(_relleno_fuera, relleno_dentro, aplicada)
	e.ambient_light_color = _ambiente_fuera.lerp(ambiente_dentro, aplicada)
	e.ambient_light_energy = lerpf(_energia_fuera, energia_dentro, aplicada)
	e.fog_light_color = _niebla_fuera.lerp(niebla_dentro, aplicada)
	e.fog_height = lerpf(_altura_niebla_fuera, altura_niebla_dentro, aplicada)
	e.fog_height_density = lerpf(_densidad_niebla_fuera, densidad_niebla_dentro, aplicada)
