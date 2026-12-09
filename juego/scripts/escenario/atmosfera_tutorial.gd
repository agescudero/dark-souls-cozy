class_name AtmosferaTutorial
extends Node3D
## Atmósfera del tutorial (F6): todo lo que hace que el bosque se lea de noche y que la luz guíe. Lo crea NivelTutorial
## con los datos de MapaTutorial:
##   · haces de luna: focos fríos y estrechos desde arriba que se ven en la niebla volumétrica (② las armas, ⑨ el claro
##     y dos respiros de la hondonada);
##   · luces cálidas con parpadeo (LuzParpadeo): los señuelos de un objetivo al siguiente; el brasero, la más fuerte;
##   · partículas: brasas y humo en la hoguera, luciérnagas;
##   · niebla baja sobre el arroyo (FogVolume);
##   · ambientes en bucle (grillos, viento, brasas, arroyo), un búho de vez en cuando y los pasos (PasosTutorial).
## Al morir B (⑭) el ambiente calla 2,5 s y vuelve: el silencio marca el momento.

const ALTURA_HAZ := 10.0  ## m sobre el suelo desde donde caen los haces
const COLOR_HAZ := Color(0.62, 0.74, 1.0)  ## frío y azulado: el blanco puro queda para las llamitas
const SILENCIO := 2.5  ## s de silencio del ambiente al morir B
const SILENCIO_DB := -40.0
const INTERVALO_BUHO := Vector2(15.0, 30.0)
const COLOR_LUNA_JUGADOR := Color(0.78, 0.85, 1.0)  ## pálida y algo azulada
const ALTURA_LUNA := 14.0  ## m desde donde cae el foco que acompaña al caballero
const RADIO_LUNA := 7.0  ## m del círculo de luz a sus pies
## Dónde cantan los grillos (en bucle): repartidos por el camino.
const GRILLOS := [Vector2(10, 36), Vector2(24, 22), Vector2(34, 10), Vector2(47, 22), Vector2(62, 31), Vector2(80, 24)]

var ruinas: SecuenciaRuinas  ## para callar el ambiente al morir B
var silenciado := false  ## el ambiente está callado (al morir B)
var emisores: Array[AudioStreamPlayer3D] = []
var pasos: PasosTutorial
var buhos := 0  ## cuántas veces ha ululado (para las pruebas)
var _t_buho := 0.0
var _viento: Node3D
var _luna: SpotLight3D
var _jugador: Node3D
var _tween: Tween


func _ready() -> void:
	_haces()
	_luces_calidas()
	_luna_jugador()
	_fuego()
	_brasas_y_humo()
	_luciernagas()
	_rastro_salida()
	_niebla_arroyo()
	_ambientes()
	pasos = PasosTutorial.new()
	pasos.name = "Pasos"
	add_child(pasos)
	_t_buho = randf_range(INTERVALO_BUHO.x * 0.4, INTERVALO_BUHO.y * 0.4)
	if ruinas:
		ruinas.b_murio.connect(callar_ambiente)


func _process(delta: float) -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Node3D
	if _jugador and _viento:
		_viento.global_position = _jugador.global_position + Vector3.UP * 3.0
	if _jugador and _luna:
		# Desde el noroeste y arriba, apuntando a los pies: la sombra del caballero cae hacia el sureste, como la luna.
		var desde := Vector3(-0.45, 1.0, -0.45).normalized() * ALTURA_LUNA
		_luna.global_position = _jugador.global_position + desde
		_luna.look_at(_jugador.global_position, Vector3.FORWARD)
	_t_buho -= delta
	if _t_buho <= 0.0:
		_t_buho = randf_range(INTERVALO_BUHO.x, INTERVALO_BUHO.y)
		buhos += 1
		Sonidos.reproducir(&"buho", _en(MapaTutorial.BUHO, 4.0))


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
## que el círculo de luz en el suelo tenga el radio de los datos. Su luz «ilumina» también la niebla volumétrica: por
## eso se ve el rayo cayendo y no solo el círculo del suelo.
func _haces() -> void:
	var nodo := Node3D.new()
	nodo.name = "Haces"
	add_child(nodo)
	for i in MapaTutorial.HACES.size():
		var c: Vector2 = MapaTutorial.HACES[i][0]
		var r: float = MapaTutorial.HACES[i][1]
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
		haz.add_to_group(&"haces_luna")
		nodo.add_child(haz)


func _luces_calidas() -> void:
	var nodo := Node3D.new()
	nodo.name = "LucesCalidas"
	add_child(nodo)
	for datos: Array in MapaTutorial.LUCES_CALIDAS:
		var l := LuzParpadeo.new()
		l.name = datos[0]
		l.energia_base = datos[3]
		l.alcance = datos[4]
		l.position = _en(datos[1], datos[2])
		if datos[0] == &"Hoguera":  # la llama la ponen las partículas de fuego; luz más rojiza y con sombras
			l.con_llama = false
			l.color = LuzParpadeo.COLOR_HOGUERA
			l.sombras = true
			l.variacion = 0.3
			l.rapidez = 7.0
		nodo.add_child(l)


## Luna que acompaña: un foco pálido desde lo alto, en la dirección de la luna, que deja un círculo de luz alrededor
## del caballero (unos 7 m de radio). Sin él, lejos de las luces, el camino apenas se leía. Pálido pero no blanco
## puro (el blanco es de las llamitas).
func _luna_jugador() -> void:
	_luna = SpotLight3D.new()
	_luna.name = "LunaJugador"
	_luna.light_color = COLOR_LUNA_JUGADOR
	_luna.light_energy = 2.2
	_luna.light_volumetric_fog_energy = 0.0  # no un rayo visible: solo luz en el suelo
	_luna.spot_range = ALTURA_LUNA * 2.0
	_luna.spot_attenuation = 0.0
	_luna.spot_angle = rad_to_deg(atan(RADIO_LUNA / ALTURA_LUNA))
	_luna.spot_angle_attenuation = 1.6  # borde muy suave: se funde con la noche
	_luna.shadow_enabled = true
	_luna.add_to_group(&"luna_jugador")
	add_child(_luna)


# --- Partículas y niebla -----------------------------------------------------------------------------

## GPUParticles3D: un emisor de partículas que calcula la tarjeta gráfica (cientos de puntos sin coste de CPU). Su
## «process material» dice cómo nace y se mueve cada una (dónde, hacia dónde, cuánto vive); su «draw pass», qué malla
## se dibuja por partícula (aquí un cuadradito que siempre mira a la cámara).
func _brasas_y_humo() -> void:
	var hoguera := _en(MapaTutorial.LUCES_CALIDAS[0][1], 0.15)
	var brasas := _particulas(&"Brasas", 26, 2.4, Recursos.obtener(&"atm_brasas_pm", _pm_brasas),
			Recursos.obtener(&"atm_brasa", _quad.bind(0.035, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	brasas.position = hoguera
	brasas.add_to_group(&"particulas_atmosfera")
	add_child(brasas)
	var humo := _particulas(&"Humo", 10, 5.0, Recursos.obtener(&"atm_humo_pm", _pm_humo),
			Recursos.obtener(&"atm_humo", _quad.bind(0.5, Color(0.32, 0.34, 0.38), 0.0, 0.18)))
	humo.position = hoguera + Vector3.UP * 0.4
	humo.add_to_group(&"particulas_atmosfera")
	add_child(humo)


func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", _quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaTutorial.LUCIERNAGAS.size():
		var datos: Array = MapaTutorial.LUCIERNAGAS[i]
		var p := _particulas(StringName("Luciernagas%d" % (i + 1)), datos[1], 7.0,
				Recursos.obtener(&"atm_luciernagas_pm", _pm_luciernagas), dibujo)
		p.position = _en(datos[0], 1.0)
		p.preprocess = 7.0  # ya revoloteando al llegar
		p.add_to_group(&"particulas_atmosfera")
		p.add_to_group(&"luciernagas")
		add_child(p)


## Rastro de la salida del campamento: nubecitas de luciérnagas sobre el sendero, una tras otra, que llevan la vista
## del claro al camino (en vez de un cartel).
func _rastro_salida() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", _quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaTutorial.RASTRO_SALIDA.size():
		var p := _particulas(StringName("Rastro%d" % (i + 1)), 8, 6.0,
				Recursos.obtener(&"atm_rastro_pm", _pm_rastro), Recursos.obtener(&"atm_luciernaga_rastro", _quad.bind(0.13, Color(0.78, 1.0, 0.35), 5.0, 1.0)))
		p.position = _en(MapaTutorial.RASTRO_SALIDA[i], 0.8)
		p.preprocess = 6.0
		p.add_to_group(&"particulas_atmosfera")
		p.add_to_group(&"rastro_salida")
		add_child(p)


## Llamas de la hoguera: lenguas que nacen en la base, suben deprisa encogiendo y pasan de amarillo a naranja y a
## rojo. Se suman a lo que hay detrás (mezcla aditiva): donde se cruzan varias, el centro brilla casi amarillo.
func _fuego() -> void:
	var base := _en(MapaTutorial.LUCES_CALIDAS[0][1], 0.3)  # sobre la caja de la hoguera (0,3 m)
	var llamas := _particulas(&"Fuego", 22, 0.8, Recursos.obtener(&"atm_fuego_pm", _pm_fuego.bind(0.28, 1.0)),
			Recursos.obtener(&"atm_llama", _quad_fuego.bind(0.3)))
	llamas.position = base
	llamas.add_to_group(&"particulas_atmosfera")
	add_child(llamas)
	var nucleo := _particulas(&"FuegoNucleo", 10, 0.5, Recursos.obtener(&"atm_nucleo_pm", _pm_fuego.bind(0.14, 0.7)),
			Recursos.obtener(&"atm_llama_nucleo", _quad_fuego.bind(0.2)))
	nucleo.position = base
	nucleo.add_to_group(&"particulas_atmosfera")
	add_child(nucleo)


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


## Como _quad, pero que suma su color a lo de detrás (fuego) y lo toma del color de la partícula (la rampa).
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


static func _pm_rastro() -> ParticleProcessMaterial:
	var m := _pm_luciernagas()
	m.emission_box_extents = Vector3(1.0, 0.4, 1.0)
	return m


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


static func _pm_humo() -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.15
	m.direction = Vector3.UP
	m.spread = 12.0
	m.initial_velocity_min = 0.25
	m.initial_velocity_max = 0.45
	m.gravity = Vector3(0.05, 0.05, 0)
	m.scale_min = 0.6
	m.scale_max = 1.0
	var curva := CurveTexture.new()
	curva.curve = Curve.new()
	curva.curve.add_point(Vector2(0, 0.4))
	curva.curve.add_point(Vector2(1, 2.0))
	m.scale_curve = curva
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


## Cuadradito que mira siempre a la cámara (billboard), de color plano; con «brillo» > 0, emisivo.
static func _quad(lado: float, color: Color, brillo: float, opacidad: float) -> Mesh:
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


## FogVolume: una caja dentro de la cual la niebla volumétrica es más densa (como un «banco» de niebla). Una por tramo
## del arroyo, girada a lo largo del cauce y baja: se queda pegada al agua.
func _niebla_arroyo() -> void:
	var nodo := Node3D.new()
	nodo.name = "NieblaArroyo"
	add_child(nodo)
	var mat: FogMaterial = Recursos.obtener(&"atm_niebla_arroyo", _mat_niebla)
	var a := MapaTutorial.ARROYO
	for i in a.size() - 1:
		var d := a[i + 1] - a[i]
		var medio := (a[i] + a[i + 1]) * 0.5
		var f := FogVolume.new()
		f.name = "Tramo%d" % (i + 1)
		f.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		f.size = Vector3(d.length() + 1.5, 1.6, MapaTutorial.ANCHO_ARROYO + MapaTutorial.TALUD * 2.0 + 1.0)
		f.material = mat
		f.position = Vector3(medio.x, MapaTutorial.FONDO_ARROYO + 0.6, medio.y)
		f.rotation.y = -atan2(d.y, d.x)  # su eje X a lo largo del tramo
		f.add_to_group(&"niebla_arroyo")
		nodo.add_child(f)


static func _mat_niebla() -> FogMaterial:
	var m := FogMaterial.new()
	m.density = 0.5
	m.albedo = Color(0.55, 0.62, 0.72)
	m.height_falloff = 1.5
	m.edge_fade = 0.4
	return m


# --- Sonido ------------------------------------------------------------------------------------------------

func _ambientes() -> void:
	var nodo := Node3D.new()
	nodo.name = "Ambiente"
	add_child(nodo)
	for i in GRILLOS.size():
		_emisor(nodo, "Grillos%d" % (i + 1), &"grillos", _en(GRILLOS[i], 1.0), 0.0, 22.0)
	_viento = _emisor(nodo, "Viento", &"viento", Vector3.ZERO, 0.0, 1000.0)
	_emisor(nodo, "BrasasHoguera", &"brasas", _en(MapaTutorial.LUCES_CALIDAS[0][1], 0.3), 0.0, 14.0)
	_emisor(nodo, "BrasasBrasero", &"brasas", _en(MapaTutorial.LUCES_CALIDAS[4][1], 0.9), 2.0, 16.0)
	_emisor(nodo, "Arroyo", &"arroyo", _en(MapaTutorial.PUENTE, -0.5), 0.0, 24.0)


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


static func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p) + alto, p.y)
