class_name LuzParpadeo
extends OmniLight3D
## Luz cálida de fuego (tutorial, F6): hoguera, faroles, antorcha y brasero. Naranja apagado, nunca blanco (el blanco
## puro es de las llamitas de esperanza). Su energía y su alcance oscilan con ruido suave, como una llama, y lleva
## una llamita emisiva pequeña para que el resplandor (glow) tenga de dónde salir. Sin sombras salvo la hoguera: cinco
## luces con sombra omnidireccional cuestan demasiado para lo que aportan con este ángulo de cámara.

const COLOR := Color(1.0, 0.55, 0.24)
const COLOR_HOGUERA := Color(1.0, 0.36, 0.12)  ## más rojiza

@export var energia_base := 1.2
@export var alcance := 5.0  ## m
@export var variacion := 0.22  ## fracción de la energía que sube y baja
@export var rapidez := 5.0  ## cuánto cambia el ruido por segundo
@export var con_llama := true
@export var color := COLOR
@export var sombras := false
@export var grupo := &"luces_calidas"  ## el tramo 2 pone el suyo: cada atmósfera cuenta sus luces

var _t := 0.0
var _ruido := FastNoiseLite.new()


func _ready() -> void:
	add_to_group(grupo)
	light_color = color
	shadow_enabled = sombras
	omni_range = alcance
	omni_attenuation = 1.1
	light_energy = energia_base
	light_volumetric_fog_energy = 0.6
	_ruido.frequency = 1.0
	_ruido.seed = get_instance_id() % 997
	_t = randf() * 100.0
	if con_llama:
		var llama := MeshInstance3D.new()
		llama.name = "Llama"
		llama.mesh = Recursos.obtener(&"parpadeo_llama", _malla_llama)
		llama.material_override = Recursos.obtener(&"parpadeo_llama_mat", _material_llama)
		llama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(llama)


func _process(delta: float) -> void:
	_t += delta
	var r := _ruido.get_noise_1d(_t * rapidez)
	light_energy = energia_base * (1.0 + variacion * r)
	omni_range = alcance * (1.0 + variacion * 0.3 * r)


static func _malla_llama() -> Mesh:
	var m := SphereMesh.new()
	m.radius = 0.06
	m.height = 0.2
	m.radial_segments = 6
	m.rings = 3
	return m


static func _material_llama() -> Material:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.62, 0.3)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.5, 0.18)
	m.emission_energy_multiplier = 3.0
	return m
