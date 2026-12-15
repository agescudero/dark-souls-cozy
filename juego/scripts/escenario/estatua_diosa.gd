class_name EstatuaDiosa
extends StaticBody3D
## Estatua de la diosa (tarea estatua-diosa): la esperanza. Piedra gris oscura, ala única y dos antorchas. Dos estados:
## apagada (un lugar sin esperanza) y encendida, con la llama blanca de la esperanza en las dos antorchas. Solo
## decorativa y sólida como un pilar: no se usa, no se rompe ni da esperanza. Frente del modelo: +Z.
## El modelo (arte/escenario/estatua_diosa/estatua_diosa_v1.py) trae los vacíos «llama_alta» y «llama_baja».

const PIEDRA := preload("res://arte/shaders/piedra_tallada.gdshader")
const RUIDO := preload("res://arte/texturas/ruido.png")
const COLOR_OSCURO := Color("3a3b40")
const COLOR_CLARO := Color("55565b")
const SOMBRA := 0.42  ## la sombra del rostro: la misma piedra, oscurecida
const VACIOS: Array[StringName] = [&"llama_alta", &"llama_baja"]

@export var encendida := false:
	set(valor):
		encendida = valor
		if is_node_ready():
			_actualizar()
@export var escala_llama := Vector3(0.9, 1.7, 0.9)  ## frente a la llamita de esperanza: más alta que ancha
@export var alto_llama := 0.16  ## m del centro de la llama sobre el vacío: nace en el cuenco, no hundida en él
@export var energia_luz := 1.1
@export var alcance_luz := 4.0  ## m
@export var tono := 1.0  ## multiplica el color de la piedra (< 1, más oscura); se lee al entrar en el árbol
@export var radio_hueco := 2.4  ## m en pantalla alrededor del caballero en los que se desvanece si lo tapa (no_tapar)

var _llamas: Array[Node3D] = []
var _t := 0.0


func _ready() -> void:
	for n: Node in find_children("*", "MeshInstance3D", true, false):
		var parte := &"sombra" if n.name == &"sombra" else &"piedra"
		var clave := "estatua_%s_%.2f_%.1f" % [parte, tono, radio_hueco]
		(n as MeshInstance3D).material_override = Recursos.obtener(StringName(clave),
				_material.bind((SOMBRA if parte == &"sombra" else 1.0) * tono, radio_hueco))
	_actualizar()


func _process(delta: float) -> void:
	_t += delta
	for i in _llamas.size():  # cada llama a su aire
		var t := _t + i * 1.7
		_llamas[i].scale = escala_llama * (1.0 + 0.05 * sin(t * 8.0) + 0.03 * sin(t * 21.0))
		(_llamas[i].get_node(^"Luz") as OmniLight3D).light_energy = energia_luz * (1.0 + 0.1 * sin(t * 6.0))


## Deja las antorchas como dice «encendida». Se puede llamar las veces que haga falta: nunca duplica llamas.
func _actualizar() -> void:
	if not encendida:
		for l in _llamas:
			l.get_parent().remove_child(l)
			l.queue_free()
		_llamas.clear()
	elif _llamas.is_empty():
		for v in VACIOS:
			var l := LlamaEsperanza.crear_llama(energia_luz, alcance_luz)
			l.scale = escala_llama
			l.position.y = alto_llama
			find_child(String(v), true, false).add_child(l)
			_llamas.append(l)
	set_process(encendida)


static func _material(tono_piedra: float, hueco: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = PIEDRA
	m.set_shader_parameter(&"ruido", RUIDO)
	m.set_shader_parameter(&"color_oscuro", Color(COLOR_OSCURO * tono_piedra, 1.0))
	m.set_shader_parameter(&"color_claro", Color(COLOR_CLARO * tono_piedra, 1.0))
	m.set_shader_parameter(&"radio_hueco", hueco)
	return m
