class_name LuzLlama
extends OmniLight3D
## Luz violeta de la llama del bastón del hechicero oscuro (tarea sacerdote-curandero-oscuro).
## Cada fotograma se coloca sobre el nodo «llama» del modelo (busca el primero con ese nombre bajo `modelo`) y su
## energía oscila con ruido suave alrededor de `energia_base`. Sin sombras, por coste. Como cualquier nodo con
## process_mode heredado, en pausa no se procesa: la luz se queda quieta.

@export var modelo: Node3D  ## donde buscar el nodo «llama»
@export var energia_base := 1.2
@export var variacion := 0.3  ## ± sobre energia_base
@export var rapidez := 6.0  ## cuánto cambia el ruido por segundo

var _llama: Node3D
var _ruido := FastNoiseLite.new()
var _t := 0.0


func _ready() -> void:
	light_color = Color("#9B4DFF")
	omni_range = 2.5
	shadow_enabled = false
	light_energy = energia_base
	_ruido.frequency = 1.0
	_ruido.seed = get_instance_id() % 1000
	if modelo:
		_llama = modelo.find_child("llama", true, false) as Node3D


func _process(delta: float) -> void:
	_t += delta
	light_energy = energia_base + variacion * _ruido.get_noise_1d(_t * rapidez)
	if _llama:
		global_position = _llama.global_position
