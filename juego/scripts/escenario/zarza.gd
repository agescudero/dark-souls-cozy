class_name Zarza
extends StaticBody3D
## Zarza seca del zarzal (tarea t5-zarzal, tutorial 05 §5.5). Solo le afecta el fuego: al prender arde `t_ardiendo` s,
## quita `dano` (una vez por quema) a quien la toque y deja ceniza. Golpeable (Capas.CRISTALES: no bloquea); la que
## cierra el paso es además pared (Capas.LIMITES) y hace rebotar la espada. Vuelve con el mundo (ReinicioMundo).
## El origen del nodo está en el suelo, en el centro.

signal prendida  ## acaba de prender (quien esconda algo debajo lo escucha)

enum Estado { SECA, ARDIENDO, CENIZA }

const GRUPO := &"quemables"  ## lo que consulta la explosión de la bola hostil
const ALTO := 1.2  ## m de la maraña que se atraviesa
const ALTO_PARED := 3.0  ## m: la que cierra el paso no se salta
const FONDO_PARED := 1.2  ## m
const RAMAS := 46
const COLOR_RAMA := Color("5A4632")
const T_BRASAS := 5.0  ## s que tardan en apagarse las brasas
const T_HUMO := 4.0  ## s que sigue saliendo humo
const T_HUMO_SUBE := 2.0  ## s que dura cada voluta

var radio := 1.5
var cierra_paso := false
var ancho_pared := 3.4  ## m, a lo ancho del paso (eje X del nodo: el nivel lo gira)
var t_ardiendo := 1.5
var dano := 1
var no_vuelve: Callable  ## () -> bool: si da verdadero, el mundo no la repone y queda en ceniza
var estado := Estado.SECA

var _t := 0.0
var _quemados: Array[Node] = []
var _maranya: MeshInstance3D
var _ceniza: MeshInstance3D
var _fuego: Node3D
var _rescoldo: Node3D  ## brasas y humo, solo recién quemada


func _ready() -> void:
	add_to_group(GRUPO)
	add_to_group(ReinicioMundo.GRUPO)
	collision_mask = 0
	var col := CollisionShape3D.new()
	if cierra_paso:
		var caja := BoxShape3D.new()
		caja.size = Vector3(ancho_pared, ALTO_PARED, FONDO_PARED)
		col.shape = caja
		col.position.y = ALTO_PARED * 0.5
	else:
		var esfera := SphereShape3D.new()
		esfera.radius = radio
		col.shape = esfera
		col.position.y = ALTO * 0.5
	add_child(col)
	var alto := ALTO * (1.45 if cierra_paso else 1.0)
	_maranya = MeshInstance3D.new()
	_maranya.name = "Maranya"
	_maranya.mesh = Recursos.obtener(StringName("zarza_%.2f_%.2f" % [radio, alto]),
			MallasDescenso.zarza.bind(radio, alto, RAMAS)) as Mesh
	_maranya.material_override = Recursos.obtener(&"zarza_mata", MallasDescenso.material_mata)
	add_child(_maranya)
	_ceniza = MeshInstance3D.new()
	_ceniza.name = "Ceniza"
	_ceniza.mesh = Recursos.obtener(StringName("zarza_ceniza_%.2f" % radio), MallasDescenso.ceniza.bind(radio)) as Mesh
	_ceniza.material_override = Recursos.obtener(&"zarza_ceniza", MallasDescenso.material_ceniza)
	_ceniza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ceniza)
	_poner_seca()


## Contrato «golpeable». El fuego la prende; la espada no le hace nada: rebota en la que cierra el paso y en las demás
## solo sacude ramitas, sin frenar el brazo.
func recibir_golpe(golpe: Golpe) -> StringName:
	if golpe.tipo == Golpe.TIPO_BOLA or golpe.tipo == Golpe.TIPO_BOLA_DEVUELTA:
		prender()
		return Golpe.HERIDO
	if estado != Estado.SECA:
		return Golpe.ESQUIVADO
	_sacudir()
	return Golpe.BLOQUEADO if cierra_paso else Golpe.ESQUIVADO


## La explosión de una bola hostil (no lleva tipo): prende si la alcanza.
func alcanzada_por_fuego(centro: Vector3, radio_m: float) -> void:
	if centro.distance_to(global_position + Vector3.UP * ALTO * 0.5) <= radio + radio_m:
		prender()


func prender() -> void:
	if estado != Estado.SECA:
		return
	estado = Estado.ARDIENDO
	_t = 0.0
	_quemados.clear()
	_fuego = _crear_fuego()
	add_child(_fuego)
	Sonidos.reproducir(&"zarza_arde", global_position)
	prendida.emit()


func reiniciar_mundo() -> void:
	if no_vuelve.is_valid() and no_vuelve.call():
		_consumir()
	else:
		_poner_seca()


func _poner_seca() -> void:
	estado = Estado.SECA
	_quemados.clear()
	_apagar_fuego()
	_apagar_rescoldo()
	_maranya.visible = true
	_maranya.scale = Vector3.ONE
	_ceniza.visible = false
	collision_layer = Capas.CRISTALES | (Capas.LIMITES if cierra_paso else 0)


func _consumir() -> void:
	estado = Estado.CENIZA
	_apagar_fuego()
	_apagar_rescoldo()
	_maranya.visible = false
	_ceniza.visible = true
	collision_layer = 0


func _apagar_fuego() -> void:
	if _fuego:
		_fuego.queue_free()
		_fuego = null


func _apagar_rescoldo() -> void:
	if is_instance_valid(_rescoldo):
		_rescoldo.queue_free()
	_rescoldo = null


## Brasas que se apagan solas y un hilo de humo; después no queda más que la ceniza fría.
func _encender_rescoldo() -> void:
	_rescoldo = Node3D.new()
	_rescoldo.name = "Rescoldo"
	add_child(_rescoldo)
	var brasas := CPUParticles3D.new()
	var punto := BoxMesh.new()
	punto.size = Vector3(0.04, 0.025, 0.04)
	punto.material = Recursos.obtener(&"zarza_brasa", _material_particula.bind(false))
	brasas.mesh = punto
	brasas.one_shot = true
	brasas.explosiveness = 1.0
	brasas.amount = 24
	brasas.lifetime = T_BRASAS
	brasas.lifetime_randomness = 0.6
	brasas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	brasas.emission_box_extents = Vector3(radio * 0.55, 0.02, radio * 0.55)
	brasas.gravity = Vector3.ZERO
	brasas.scale_amount_min = 0.5
	brasas.scale_amount_max = 1.3
	brasas.color_ramp = Recursos.obtener(&"zarza_brasa_rampa",
			_rampa.bind([Color(1.0, 0.72, 0.25), Color(1.0, 0.35, 0.05), Color(0.35, 0.05, 0.02, 0.0)]))
	brasas.position.y = 0.1
	brasas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rescoldo.add_child(brasas)
	var humo := CPUParticles3D.new()
	var voluta := SphereMesh.new()
	voluta.radius = 0.16
	voluta.height = 0.32
	voluta.radial_segments = 9
	voluta.rings = 5
	voluta.material = Recursos.obtener(&"zarza_humo", _material_particula.bind(true))
	humo.mesh = voluta
	humo.amount = 16
	humo.lifetime = T_HUMO_SUBE
	humo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	humo.emission_sphere_radius = radio * 0.3
	humo.direction = Vector3.UP
	humo.spread = 10.0
	humo.gravity = Vector3(0.15, 0.25, 0.0)
	humo.initial_velocity_min = 0.35
	humo.initial_velocity_max = 0.6
	humo.scale_amount_min = 0.5
	humo.scale_amount_max = 1.4
	humo.color_ramp = Recursos.obtener(&"zarza_humo_rampa",
			_rampa.bind([Color(0.6, 0.57, 0.55, 0.0), Color(0.6, 0.57, 0.55, 0.38), Color(0.6, 0.57, 0.55, 0.0)]))
	humo.position.y = 0.2
	humo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rescoldo.add_child(humo)
	var t := _rescoldo.create_tween()  # del nodo: la pausa lo congela y muere con él
	t.tween_interval(T_HUMO)
	t.tween_callback(func() -> void: humo.emitting = false)
	t.tween_interval(maxf(T_HUMO_SUBE, T_BRASAS - T_HUMO) + 0.2)
	t.tween_callback(_apagar_rescoldo)


static func _material_particula(transparente: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	if transparente:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.1
	return m


static func _rampa(colores: Array) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(range(colores.size()).map(func(i: int) -> float: return float(i) / (colores.size() - 1)))
	g.colors = PackedColorArray(colores)
	return g


func _physics_process(delta: float) -> void:
	if estado == Estado.SECA:
		# Una bola lanzada desde dentro no la toca con su rayo (empieza dentro de la forma): prende al verla pasar.
		for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
			var b := n as BolaFuego
			if b and not cierra_paso and b.global_position.distance_to(global_position + Vector3.UP * ALTO * 0.5) < radio:
				prender()
		return
	if estado != Estado.ARDIENDO:
		return
	_t += delta
	_maranya.scale = Vector3.ONE * lerpf(1.0, 0.6, clampf(_t / t_ardiendo, 0.0, 1.0))
	_quemar()
	if _t >= t_ardiendo:
		_consumir()
		_encender_rescoldo()


## Quita `dano` a quien la toque, una vez por quema. El escudo no lo para; rodando se libra (y puede quemarse después).
func _quemar() -> void:
	for c in Golpe.golpeables_en(get_world_3d(), global_position + Vector3.UP * 0.4, radio, Capas.JUGADOR | Capas.ENEMIGOS):
		if c in _quemados:
			continue
		var g := Golpe.new(global_position, 1.0, dano)
		g.imbloqueable = true
		g.tipo = Golpe.TIPO_OTRO
		if c.call(&"recibir_golpe", g) != Golpe.ESQUIVADO:
			_quemados.append(c)


func _sacudir() -> void:
	var t := create_tween()
	t.tween_property(_maranya, "rotation:z", 0.07, 0.05)
	t.tween_property(_maranya, "rotation:z", -0.04, 0.08)
	t.tween_property(_maranya, "rotation:z", 0.0, 0.1)
	_ramitas()


func _ramitas() -> void:
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.14, 0.02, 0.02)
	m.material = Recursos.obtener(&"zarza_rama", _material.bind(COLOR_RAMA))
	p.mesh = m
	p.one_shot = true
	p.amount = 10
	p.lifetime = 0.5
	p.explosiveness = 1.0
	p.spread = 80.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.5
	p.gravity = Vector3(0, -8.0, 0)
	p.position.y = ALTO * 0.6
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _crear_fuego() -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "Fuego"
	var llamas := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.16
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.5, 0.12, 0.75)
	m.material = mat
	llamas.mesh = m
	llamas.amount = 60
	llamas.lifetime = 0.6
	llamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING  # en corro: en medio se ve lo que hubiera debajo
	llamas.emission_ring_axis = Vector3.UP
	llamas.emission_ring_height = 0.2
	llamas.emission_ring_inner_radius = radio * 0.55
	llamas.emission_ring_radius = radio * 0.85
	llamas.direction = Vector3.UP
	llamas.spread = 15.0
	llamas.initial_velocity_min = 0.6
	llamas.initial_velocity_max = 1.1
	llamas.gravity = Vector3(0, 1.0, 0)
	llamas.scale_amount_min = 0.4
	llamas.scale_amount_max = 1.1
	llamas.position.y = 0.2
	raiz.add_child(llamas)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.55, 0.2)
	luz.light_energy = 2.5
	luz.omni_range = radio * 3.0
	luz.position.y = 1.0
	raiz.add_child(luz)
	return raiz


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m

