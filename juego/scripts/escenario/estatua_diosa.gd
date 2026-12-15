class_name EstatuaDiosa
extends StaticBody3D
## Estatua de la diosa (tarea estatua-diosa): la esperanza. Piedra gris oscura, ala única y dos antorchas. Dos estados:
## apagada (un lugar sin esperanza) y encendida, con la llama blanca de la esperanza en las dos antorchas. Solo
## decorativa y sólida como un pilar: no se usa, no se rompe ni da esperanza. Frente del modelo: +Z.
## El modelo (arte/escenario/estatua_diosa/estatua_diosa_v1.py) trae los vacíos «llama_alta» y «llama_baja».
## La diosa es Elanda. Con «tono», «musgo_pintado» y «grietas_extra» y su modelo, es también la variante con musgo del
## santuario (escenas/estatua_elanda_musgo.tscn); la partida por la cintura es EstatuaRota.

const PIEDRA := preload("res://arte/shaders/piedra_tallada.gdshader")
const RUIDO := preload("res://arte/texturas/ruido.png")
const COLOR_OSCURO := Color("3a3b40")
const COLOR_CLARO := Color("55565b")
const SOMBRA := 0.42  ## la sombra del rostro: la misma piedra, oscurecida
const LISO := preload("res://arte/shaders/liso.gdshader")
## Mallas de plantas de la variante con musgo, cada una de un color liso (arte/.../naturaleza_estatua.py).
const PLANTAS := {&"hiedra": Color("344a26"), &"hiedra_clara": Color("52692e"), &"raiz": Color("4a3a28"),
		&"bulto": Color("46592a"), &"bulto_claro": Color("606d2e"), &"maleza": Color("4a5e2a")}
const MUSGO_HASTA := 0.68  ## m: musgo por altura en la piedra en pie (pedestal y pies)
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
@export_group("Piedra")
@export var tono := 1.0  ## multiplica los colores de la piedra (< 1, más oscura); se lee al entrar en el árbol
@export var musgo_pintado := 0.0  ## 1: el musgo que el modelo trae pintado
@export var grietas_extra := 0.0
@export var radio_hueco := 2.4  ## m en pantalla alrededor del caballero en los que se desvanece si lo tapa (no_tapar)

var _llamas: Array[Node3D] = []
var _t := 0.0


func _ready() -> void:
	vestir(self, tono, musgo_pintado, grietas_extra, radio_hueco)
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


## Pone su material a cada malla de una estatua: piedra, sombra del rostro o planta. Los trozos caídos (mallas
## «trozo_*») no llevan musgo por altura, que en el suelo les cubriría la cara: solo el pintado.
static func vestir(raiz: Node, tono_piedra: float, musgo: float, grietas: float, hueco := 2.4) -> void:
	var mallas := raiz.find_children("*", "MeshInstance3D", true, false)
	if raiz is MeshInstance3D:
		mallas.append(raiz)
	for n: Node in mallas:
		var nombre := String(n.name)
		var mi := n as MeshInstance3D
		if PLANTAS.has(n.name):
			mi.material_override = Recursos.obtener(StringName("estatua_" + nombre), _material_liso.bind(PLANTAS[n.name]))
			continue
		var factor := tono_piedra * (SOMBRA if nombre.ends_with("sombra") else 1.0)
		var hasta := -10.0 if nombre.begins_with("trozo_") else MUSGO_HASTA
		# Una clave por combinación: si la compartieran, una variante cambiaría la estatua de la demo.
		var clave := StringName("estatua_piedra_%.3f_%.2f_%.2f_%.2f_%.1f" % [factor, musgo, grietas, hasta, hueco])
		mi.material_override = Recursos.obtener(clave, _material.bind(factor, musgo, grietas, hasta, hueco))


static func _material(factor: float, musgo: float, grietas: float, hasta: float, hueco: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = PIEDRA
	m.set_shader_parameter(&"ruido", RUIDO)
	m.set_shader_parameter(&"color_oscuro", Color(COLOR_OSCURO * factor, 1.0))
	m.set_shader_parameter(&"color_claro", Color(COLOR_CLARO * factor, 1.0))
	m.set_shader_parameter(&"musgo_pintado", musgo)
	m.set_shader_parameter(&"grietas_extra", grietas)
	m.set_shader_parameter(&"musgo_hasta", hasta)
	m.set_shader_parameter(&"radio_hueco", hueco)
	return m


static func _material_liso(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LISO
	m.set_shader_parameter(&"color", color)
	return m
