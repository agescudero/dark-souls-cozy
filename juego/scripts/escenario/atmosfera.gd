class_name Atmosfera
extends Node3D
## Piezas comunes de la atmósfera nocturna de un tramo: haces de luna, partículas y sus materiales, y emisores de sonido
## en bucle que saben callarse. No conoce ningún mapa: cada tramo pone sus datos en su subclase (AtmosferaTutorial,
## AtmosferaRuinas) y dice en _en() dónde está su suelo.

const ALTURA_HAZ := 10.0  ## m sobre el suelo desde donde caen los haces
const COLOR_HAZ := Color(0.62, 0.74, 1.0)  ## frío y azulado: el blanco puro queda para las llamitas
const SILENCIO := 2.5  ## s de silencio del ambiente
const SILENCIO_DB := -40.0

var silenciado := false  ## el ambiente está callado
var emisores: Array[AudioStreamPlayer3D] = []  ## los que suenan en bucle
var _tween: Tween


## El punto «p» del suelo del tramo, «alto» metros por encima. Lo sobrescribe cada tramo.
func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, alto, p.y)


## Calla los ambientes SILENCIO s y los devuelve poco a poco.
func callar_ambiente() -> void:
	silenciado = true
	if _tween:
		_tween.kill()
	_tween = create_tween()
	for e in emisores:
		if is_instance_valid(e):
			_tween.parallel().tween_property(e, ^"volume_db", float(e.get_meta(&"base_db")) + SILENCIO_DB, 0.25)
	_tween.tween_interval(SILENCIO)
	_tween.tween_callback(func() -> void: silenciado = false)
	for e in emisores:
		if is_instance_valid(e):
			_tween.parallel().tween_property(e, ^"volume_db", float(e.get_meta(&"base_db")), 1.5)


# --- Luz -----------------------------------------------------------------------------------------------

## SpotLight3D: un foco con forma de cono (como un flexo). Desde ALTURA_HAZ m hacia abajo, con el ángulo justo para
## que el círculo de luz en el suelo tenga el radio de los datos ([centro, radio]). Su luz «ilumina» también la niebla
## volumétrica: por eso se ve el rayo cayendo y no solo el círculo del suelo.
func _haces(datos: Array, grupo: StringName) -> void:
	var nodo := Node3D.new()
	nodo.name = "Haces"
	add_child(nodo)
	for i in datos.size():
		var c: Vector2 = datos[i][0]
		var r: float = datos[i][1]
		var haz := SpotLight3D.new()
		haz.name = "Haz%d" % (i + 1)
		haz.light_color = COLOR_HAZ
		haz.light_energy = 3.0
		haz.light_volumetric_fog_energy = 4.0
		haz.spot_range = ALTURA_HAZ + 4.0
		haz.spot_attenuation = 0.0  # la luna no se apaga con la distancia: la misma luz arriba que en el suelo
		haz.spot_angle = rad_to_deg(atan(r / ALTURA_HAZ))
		haz.spot_angle_attenuation = 0.5
		haz.shadow_enabled = false
		haz.position = _en(c, ALTURA_HAZ)
		haz.rotation.x = -PI / 2.0
		haz.set_meta(&"radio", r)
		haz.add_to_group(grupo)
		nodo.add_child(haz)


# --- Partículas ----------------------------------------------------------------------------------------

## GPUParticles3D: un emisor de partículas que calcula la tarjeta gráfica (cientos de puntos sin coste de CPU). Su
## «process material» dice cómo nace y se mueve cada una (dónde, hacia dónde, cuánto vive); su «draw pass», qué malla
## se dibuja por partícula (aquí un cuadradito que siempre mira a la cámara).
func _particulas(nombre: StringName, cuantas: int, vida: float, pm: ParticleProcessMaterial,
		dibujo: Mesh) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = nombre
	p.amount = cuantas
	p.lifetime = vida
	p.process_material = pm
	p.draw_pass_1 = dibujo
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 6, 8))
	return p


static func _pm_fuego(radio: float, velocidad: float) -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = radio
	m.direction = Vector3.UP
	m.spread = 8.0
	m.initial_velocity_min = velocidad * 0.7
	m.initial_velocity_max = velocidad * 1.2
	m.gravity = Vector3(0, 1.2, 0)
	m.radial_accel_min = -0.6  # se juntan hacia el centro al subir: forma de llama
	m.radial_accel_max = -0.3
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.3
	m.scale_min = 0.8
	m.scale_max = 1.3
	var curva := CurveTexture.new()
	curva.curve = Curve.new()
	curva.curve.add_point(Vector2(0, 0.6))
	curva.curve.add_point(Vector2(0.25, 1.0))
	curva.curve.add_point(Vector2(1, 0.1))
	m.scale_curve = curva
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.62, 0.18, 1.0))
	g.set_color(1, Color(0.6, 0.06, 0.02, 0.0))
	g.add_point(0.35, Color(0.95, 0.32, 0.06, 0.85))
	var rampa := GradientTexture1D.new()
	rampa.gradient = g
	m.color_ramp = rampa
	return m


static func _pm_rastro() -> ParticleProcessMaterial:
	var m := _pm_luciernagas()
	m.emission_box_extents = Vector3(1.0, 0.4, 1.0)
	return m


static func _pm_brasas() -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.25
	m.direction = Vector3.UP
	m.spread = 25.0
	m.initial_velocity_min = 0.4
	m.initial_velocity_max = 1.0
	m.gravity = Vector3(0, 0.15, 0)
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.6
	m.scale_min = 0.5
	m.scale_max = 1.2
	var curva := CurveTexture.new()
	curva.curve = Curve.new()
	curva.curve.add_point(Vector2(0, 1))
	curva.curve.add_point(Vector2(1, 0))
	m.scale_curve = curva
	return m


## Motas que suben despacio (la pila, los hilos de luz, el oratorio): una esfera pequeña de emisión y una deriva suave hacia arriba.
static func _pm_motas() -> ParticleProcessMaterial:
	var m := _pm_brasas()
	m.emission_sphere_radius = 0.5
	m.spread = 60.0
	m.initial_velocity_min = 0.1
	m.initial_velocity_max = 0.35
	m.gravity = Vector3(0, 0.12, 0)
	m.turbulence_noise_strength = 0.3
	return m


## Polvo flotando en un haz de luna: una caja de «mitad» de lado, sin gravedad.
static func _pm_polvo(mitad: float) -> ParticleProcessMaterial:
	var m := _pm_motas()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(mitad, 0.8, mitad * 0.5)
	m.gravity = Vector3(0, 0.0, 0)
	return m


static func _pm_luciernagas() -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(2.5, 0.6, 2.5)
	m.direction = Vector3.UP
	m.spread = 180.0
	m.initial_velocity_min = 0.05
	m.initial_velocity_max = 0.2
	m.gravity = Vector3.ZERO
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.4
	m.turbulence_noise_speed_random = 0.3
	var curva := CurveTexture.new()  # se encienden y se apagan
	curva.curve = Curve.new()
	curva.curve.add_point(Vector2(0, 0))
	curva.curve.add_point(Vector2(0.2, 1))
	curva.curve.add_point(Vector2(0.8, 1))
	curva.curve.add_point(Vector2(1, 0))
	m.scale_curve = curva
	return m


## Como quad, pero que suma su color a lo de detrás (fuego) y lo toma del color de la partícula (la rampa).
static func _quad_fuego(lado: float) -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(lado, lado * 1.8)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.05, 1.05, 1.05)  # apenas por encima de 1: brilla (resplandor) sin quemarse a blanco
	m.albedo_texture = Recursos.obtener(&"atm_mancha", _mancha)
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.material = m
	return q


## Cuadradito que mira siempre a la cámara (billboard), de color plano; con «brillo» > 0, emisivo.
static func quad(lado: float, color: Color, brillo: float, opacidad: float) -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(lado, lado)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(color, opacidad)
	m.albedo_texture = Recursos.obtener(&"atm_mancha", _mancha)  # redonda y difuminada: sin cuadrados
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if brillo > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = brillo
	q.material = m
	return q


## Mancha redonda: blanca en el centro y transparente hacia el borde (un degradado radial generado, sin archivo).
static func _mancha() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 32
	t.height = 32
	return t


# --- Sonido --------------------------------------------------------------------------------------------

## Material de una niebla local (FogVolume).
static func _mat_fog(densidad: float, color: Color) -> FogMaterial:
	var m := FogMaterial.new()
	m.density = densidad
	m.albedo = color
	m.edge_fade = 0.3
	return m


## Un punto del que sale un bucle; devuelve el nodo (el emisor es su hijo).
func _emisor(padre: Node3D, nombre: String, evento: StringName, pos: Vector3, db: float, dist: float) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	var e := Sonidos.reproducir_bucle(evento, n, db, dist)
	if e:
		e.set_meta(&"base_db", e.volume_db)
		emisores.append(e)
	return n
