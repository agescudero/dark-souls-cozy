class_name MarcaDelatora
extends Node3D
## La túnica delata a un dormido (tarea t5-tabas-vigia): mientras su Enemigo («delatable») está enterrado, con la túnica
## puesta y el caballero a 12 m o menos, se ve su silueta tumbada bajo tierra, a través del suelo. Se apaga al alzarse.
## No choca, no se puede golpear ni fijar. La crea el propio Enemigo como hija suya (no del modelo, que está oculto).

const ALCANCE := 12.0  ## m en planta
const FUNDIDO := 0.6  ## s en aparecer o desaparecer (como ConjuntoArcano)
const CLIP := &"caer_bocabajo"
## Lo que no es hueso ni extremidad (arma, armadura, ropa, huecos de la cara) no sale en la silueta: por el principio
## del nombre de la malla.
const SIN_HUESO := ["hoja", "empunadura", "guarda", "pomo", "acanaladura", "daga", "capa", "faldon", "coraza", "peto",
		"cinturon", "bolsa", "hebilla", "gola", "lama", "mancha", "amuleto", "hombrera", "escudo", "cuenca", "boca", "boquete"]

var presencia := 0.0
var _e: Enemigo
var _figura: Node3D
var _mallas: Array[MeshInstance3D] = []


func _ready() -> void:
	_e = get_parent() as Enemigo
	visible = false


func _physics_process(delta: float) -> void:
	var quiere := _quiere_verse()
	if not quiere and presencia <= 0.0:
		return
	if _figura == null:
		_montar()
	presencia = move_toward(presencia, 1.0 if quiere else 0.0, delta / FUNDIDO)
	if _e.esta_alzandose() or not _e.esta_dormido():
		presencia = 0.0  # al alzarse se apaga de golpe: ya sale él
	visible = presencia > 0.0
	_figura.rotation.y = _e.mirada
	for m in _mallas:
		m.set_instance_shader_parameter(&"presencia", presencia)


func _quiere_verse() -> bool:
	var j := _e.objetivo
	if not _e.esta_dormido() or _e.esta_alzandose() or j == null:
		return false
	return j.equipo.vestimenta == Equipo.TUNICA \
			and ((j.global_position - global_position) * Vector3(1, 0, 1)).length() <= ALCANCE


## Una copia del modelo en la última pose de caer_bocabajo, con el material de la silueta.
func _montar() -> void:
	_figura = _e.modelo.duplicate() as Node3D
	for a: Node in _figura.find_children("*", "AnimationTree", true, false):
		a.free()
	_figura.visible = true
	_figura.position = Vector3.ZERO
	_figura.rotation = Vector3.ZERO
	add_child(_figura)
	var material: ShaderMaterial = Recursos.obtener(&"silueta_arcana", _material)
	for n: Node in _figura.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if SIN_HUESO.any(func(principio: String) -> bool: return String(m.name).begins_with(principio)):
			m.visible = false
			continue
		m.material_override = material
		m.material_overlay = null
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mallas.append(m)
	var ap := _figura.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	ap.play(CLIP)
	ap.seek(ap.get_animation(CLIP).length, true)
	ap.pause()


static func _material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/silueta_arcana.gdshader") as Shader
	m.render_priority = 1
	return m
