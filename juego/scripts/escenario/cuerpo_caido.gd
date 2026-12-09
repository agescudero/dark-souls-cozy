class_name CuerpoCaido
extends Node3D
## Un caballero de la compañía caída (tutorial, F6): el mismo modelo que el protagonista, quieto en el fotograma 39 de
## «caer_bocabajo» (tendido bocabajo) o sentado contra un árbol (④), con los materiales oscurecidos y desaturados
## (copias: el .glb no se toca) y sin espada ni escudo. Los de decorado llevan al lado sus armas rotas
## (DecoradoTutorial.armas_rotas). Es decorado: sin colisión ni IA, y la animación se queda parada (sin coste por
## fotograma). Nada de sangre.

const MODELO := "res://arte/caballero/caballero_v3_animado.glb"
const CLIP := &"caer_bocabajo"
const FOTOGRAMA := 39.0
const FPS := 24.0
const OSCURO := 0.5  ## cuánto de su luz conservan los materiales
const DESATURADO := 0.6  ## cuánto se acercan al gris

@export var sentado := false  ## ④: sentado contra el árbol, con la cabeza gacha
@export var armas_rotas := true  ## los de decorado; el de ② no (sus armas de verdad están al lado)

var modelo: Node3D


func _ready() -> void:
	add_to_group(&"cuerpos")
	modelo = (load(MODELO) as PackedScene).instantiate() as Node3D
	modelo.name = "Modelo"
	add_child(modelo)
	_ocultar_piezas()
	_apagar_materiales()
	var anim := modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if sentado:
		if anim:
			anim.play(&"reposo")
			anim.seek(0.0, true)
			anim.pause()
		_sentar()
	elif anim:
		anim.play(CLIP)
		anim.seek(FOTOGRAMA / FPS, true)
		anim.pause()  # parado en ese fotograma: no se procesa más
	if armas_rotas:
		var a := DecoradoTutorial.armas_rotas(hash(name))
		a.position = Vector3(0.55, 0, 0.1) if not sentado else Vector3(-0.1, 0, 0.6)
		add_child(a)


## Sentado con las piernas estiradas (el muñeco no tiene rodillas): piernas al frente, cuerpo bajado hasta la cadera,
## espalda algo echada hacia atrás (contra el tronco) y cabeza gacha.
func _sentar() -> void:
	var cadera := 0.0
	for lado: String in ["pierna_R", "pierna_L"]:
		var p := modelo.find_child(lado, true, false) as Node3D
		if p:
			cadera = maxf(cadera, p.global_position.y - global_position.y)
			p.rotation.x -= PI / 2.0 - 0.08
	var cabeza := modelo.find_child("cabeza", true, false) as Node3D
	if cabeza:
		cabeza.rotation.x += 0.45
	for lado: String in ["hombro_R", "hombro_L"]:
		var h := modelo.find_child(lado, true, false) as Node3D
		if h:
			h.rotation.x -= 0.25  # brazos caídos hacia delante, sobre las piernas
	modelo.position.y = -cadera + 0.06
	modelo.rotation.x = -0.18


## Fuera espada, escudo y las piezas del mago (el .glb lleva las dos vestimentas): solo la coraza.
func _ocultar_piezas() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if String(mi.name).begins_with("mago_") or _cuelga_de(mi, ["mano_R", "mano_L", "baston"]):
			mi.visible = false


func _cuelga_de(n: Node, padres: Array) -> bool:
	var p := n.get_parent()
	while p and p != modelo:
		if String(p.name) in padres:
			return true
		p = p.get_parent()
	return false


## Cada material, por una copia más oscura y gris (compartida entre todos los cuerpos: Recursos).
func _apagar_materiales() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.visible or not mi.mesh:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for i in mi.mesh.get_surface_count():
			var original := mi.get_active_material(i)
			if original:
				mi.set_surface_override_material(i, Recursos.obtener(
						StringName("cuerpo_%d" % original.get_instance_id()), apagado.bind(original)))


static func apagado(original: Material) -> Material:
	var m := original.duplicate() as Material
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		b.albedo_color = _apagar(b.albedo_color)
		b.emission_enabled = false
		b.metallic *= 0.5
		b.roughness = maxf(b.roughness, 0.75)
	elif m is ShaderMaterial:  # madera (tarea juguetes): tiene un multiplicador de color
		var s := m as ShaderMaterial
		for p: StringName in [&"color_claro", &"color_veta"]:
			var c: Variant = s.get_shader_parameter(p)
			if c is Color:
				s.set_shader_parameter(p, _apagar(c as Color))
	return m


static func _apagar(c: Color) -> Color:
	var gris := c.get_luminance()
	return Color(lerpf(c.r, gris, DESATURADO), lerpf(c.g, gris, DESATURADO), lerpf(c.b, gris, DESATURADO), c.a) * \
			Color(OSCURO, OSCURO, OSCURO, 1.0)
