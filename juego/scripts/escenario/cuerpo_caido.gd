class_name CuerpoCaido
extends Node3D
## Un caballero de la compañía caída (tutorial, F6): el mismo modelo que el protagonista, quieto en el fotograma 39 de
## «caer_bocabajo» (tendido bocabajo) o sentado contra un árbol (④ y otros, con su «pose»), con los materiales oscurecidos y desaturados
## (copias: el .glb no se toca) y sin espada ni escudo. Los de decorado llevan al lado sus armas rotas
## (DecoradoTutorial.armas_rotas). Sin IA, y la animación se queda parada (sin coste por fotograma). Nada de sangre.
## Es sólido (tarea mecanica-memorial): una caja en Capas.ESCENARIO con la silueta del cuerpo posado (caja_silueta), que
## no se atraviesa andando ni rodando (encima sí se puede saltar). La usa también el aliado del tutorial al quedar tendido.

const MODELO := "res://arte/caballero/caballero_v3_animado.glb"
const CLIP := &"caer_bocabajo"
const FOTOGRAMA := 39.0
const FPS := 24.0
const OSCURO := 0.5  ## cuánto de su luz conservan los materiales
const DESATURADO := 0.6  ## cuánto se acercan al gris
const ALTO_TENDIDO := 0.35  ## m: alto de la caja de un cuerpo tendido (el sentado, el suyo)
const MARGEN := 0.03  ## m que se recorta la caja por cada lado (que no se note un tope invisible)

@export var sentado := false  ## ④: sentado contra el árbol, con la cabeza gacha
@export var armas_rotas := true  ## los de decorado; el de ② no (sus armas de verdad están al lado)
## Retoque de la postura de los sentados (tarea mas-mejoras-tutorial), para que no parezcan clones: &"" la de ④,
## &"ladeado_der" / &"ladeado_izq" (cabeza ladeada a su derecha o a su izquierda y algo atrás, contra el tronco) o
## &"gacho" (cabeza muy gacha y el brazo derecho caído al suelo).
@export var pose: StringName = &""
## Color de la capa y el penacho, sin apagar (tarea t5-titulo-caido); transparente = como los demás.
@export var tinte_capa := Color(0, 0, 0, 0)

var modelo: Node3D
var colision: StaticBody3D


func _ready() -> void:
	add_to_group(&"cuerpos")
	modelo = (load(MODELO) as PackedScene).instantiate() as Node3D
	modelo.name = "Modelo"
	add_child(modelo)
	_ocultar_piezas()
	_apagar_materiales()
	if tinte_capa.a > 0.0:
		_tenir_capa()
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
	colision = crear_colision(self, caja_silueta(self, modelo, INF if sentado else ALTO_TENDIDO))
	if armas_rotas:
		# En los sentados, semilla por el nombre de su objeto del nivel (todos los cuerpos se llaman «Cuerpo»).
		var a := DecoradoTutorial.armas_rotas(hash(name) if not sentado else hash(String(get_parent().name)))
		a.position = Vector3(0.55, 0, 0.1) if not sentado else ARMAS_SENTADO.get(pose, Vector3(-0.1, 0, 0.6)) as Vector3
		add_child(a)


## Caja que envuelve las piezas rígidas visibles del modelo tal como están posadas ahora, en coordenadas de «raiz»,
## desde el suelo y con «alto_max» de alto como mucho. Las mallas con esqueleto (capa, penacho) no cuentan: su AABB es
## el de reposo (de pie) y no el deformado.
static func caja_silueta(raiz: Node3D, modelo_: Node3D, alto_max: float) -> AABB:
	var a := AABB()
	var hay := false
	var a_raiz := raiz.global_transform.affine_inverse()
	for n: Node in modelo_.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or not mi.mesh or mi.skin != null or mi.skeleton != NodePath("") \
				or _es_arma(mi, modelo_):
			continue
		var b: AABB = a_raiz * mi.global_transform * mi.get_aabb()
		a = b if not hay else a.merge(b)
		hay = true
	if not hay:
		return AABB(Vector3(-0.3, 0, -0.5), Vector3(0.6, ALTO_TENDIDO, 1.0))
	var arriba := minf(a.end.y, alto_max)
	a.position.y = 0.0
	a.size.y = maxf(arriba, 0.1)
	return a.grow(-MARGEN) if a.size.x > 3.0 * MARGEN and a.size.z > 3.0 * MARGEN else a


## Lo que cuelga de las manos (espada, escudo, bastón): un arma tirada no hace sólido el cuerpo hasta donde llega.
static func _es_arma(n: Node, modelo_: Node) -> bool:
	var p := n.get_parent()
	while p and p != modelo_:
		if p.name == &"mano_R" or p.name == &"mano_L":
			return true
		p = p.get_parent()
	return false


## Cuerpo estático con una caja «caja» (en coordenadas de «padre»), en la capa del escenario.
static func crear_colision(padre: Node3D, caja: AABB) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = caja.get_center()
	var forma := BoxShape3D.new()
	forma.size = caja.size
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	padre.add_child(cuerpo)
	return cuerpo


## Dónde van las armas rotas de un sentado, por pose (su +X es su izquierda; +Z, hacia delante).
const ARMAS_SENTADO := {
	&"ladeado_der": Vector3(0.5, 0, 0.2),  # a su lado, junto a la cadera izquierda
	&"ladeado_izq": Vector3(0.05, 0, 0.75),  # delante, a los pies
}
## Retoques de cada pose sobre la de ④ (ajustables a ojo, en la foto): [cabeza x, cabeza z, hombro_R x, hombro_R z].
const POSES := {
	&"": [0.45, 0.0, -0.25, 0.0],
	&"ladeado_der": [0.45, 0.35, -0.25, 0.0],
	&"ladeado_izq": [0.15, -0.35, -0.25, 0.0],  # algo atrás: la nuca contra el tronco
	&"gacho": [0.7, 0.0, -0.35, -0.25],  # el brazo derecho cuelga y se abre hasta el suelo
}


## Sentado con las piernas estiradas (el muñeco no tiene rodillas): piernas al frente, cuerpo bajado hasta la cadera,
## espalda algo echada hacia atrás (contra el tronco) y cabeza gacha; «pose» retoca la cabeza y el brazo derecho.
func _sentar() -> void:
	var p_pose: Array = POSES.get(pose, POSES[&""])
	var cadera := 0.0
	for lado: String in ["pierna_R", "pierna_L"]:
		var p := modelo.find_child(lado, true, false) as Node3D
		if p:
			cadera = maxf(cadera, p.global_position.y - global_position.y)
			p.rotation.x -= PI / 2.0 - 0.08
	var cabeza := modelo.find_child("cabeza", true, false) as Node3D
	if cabeza:
		cabeza.rotation.x += float(p_pose[0])
		cabeza.rotation.z += float(p_pose[1])  # + ladea hacia su derecha (−X)
	for lado: String in ["hombro_R", "hombro_L"]:
		var h := modelo.find_child(lado, true, false) as Node3D
		if h:
			h.rotation.x += float(p_pose[2]) if lado == "hombro_R" else -0.25  # brazos caídos hacia delante
			if lado == "hombro_R":
				h.rotation.z += float(p_pose[3])  # − abre el brazo derecho hacia fuera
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


## Capa y penacho de tinte_capa, por copias propias: las apagadas las comparten todos los cuerpos.
func _tenir_capa() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name != &"capa_tela" and mi.name != &"penacho":
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i) as BaseMaterial3D
			if mat:
				mi.set_surface_override_material(i, Recursos.obtener(
						StringName("cuerpo_tinte_%d_%s" % [mat.get_instance_id(), tinte_capa.to_html()]), _tenido.bind(mat, tinte_capa)))


static func _tenido(original: BaseMaterial3D, color: Color) -> Material:
	var m := original.duplicate() as BaseMaterial3D
	m.albedo_color = color
	return m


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


## Espada y escudo enteros tirados en el suelo (el caído de la demo): copias de las mallas que el caballero lleva en
## las manos, tumbadas en «espada» y «escudo» (coordenadas del padre), con los materiales apagados como el cuerpo.
static func armas_enteras(espada: Transform3D, escudo: Transform3D) -> Node3D:
	var armas := Node3D.new()
	armas.name = "Armas"
	var caballero := (load(MODELO) as PackedScene).instantiate() as Node3D
	var piezas := {&"Espada": [caballero.find_child("mano_R", true, false), espada],
			&"Escudo": [caballero.find_child("mano_L", true, false), escudo]}
	for nombre: StringName in piezas:
		var pieza := Node3D.new()
		pieza.name = nombre
		# Tumbada: lo que en la mano apunta hacia arriba (la hoja; el escudo, de canto) queda horizontal.
		pieza.transform = (piezas[nombre][1] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO)
		armas.add_child(pieza)
		for n: Node in (piezas[nombre][0] as Node).get_children():
			if n is MeshInstance3D:
				var mi := n.duplicate() as MeshInstance3D
				for i in mi.mesh.get_surface_count():
					var original := mi.get_active_material(i)
					if original:
						mi.set_surface_override_material(i, Recursos.obtener(
								StringName("cuerpo_%d" % original.get_instance_id()), apagado.bind(original)) as Material)
				pieza.add_child(mi)
	caballero.free()
	return armas


## Color de la capa tal como se ve (apagado), para la cinta de su memorial.
func color_capa() -> Color:
	var capa := modelo.find_child("capa_tela", true, false) as MeshInstance3D
	var m: BaseMaterial3D = capa.get_active_material(0) as BaseMaterial3D if capa and capa.mesh else null
	return m.albedo_color if m else Color(0.4, 0.12, 0.1)
