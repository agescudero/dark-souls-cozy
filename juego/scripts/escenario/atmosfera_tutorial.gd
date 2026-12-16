class_name AtmosferaTutorial
extends Atmosfera
## Atmósfera del tutorial (F6): todo lo que hace que el bosque se lea de noche y que la luz guíe. Lo crea NivelTutorial
## con los datos de MapaTutorial (las piezas comunes a todos los tramos están en Atmosfera):
##   · haces de luna: focos fríos y estrechos desde arriba que se ven en la niebla volumétrica (② las armas, ⑨ el claro
##     y dos respiros de la hondonada);
##   · luces cálidas con parpadeo (LuzParpadeo): los señuelos de un objetivo al siguiente; el brasero, la más fuerte;
##   · partículas: brasas y humo en la hoguera, luciérnagas;
##   · niebla baja sobre el arroyo (FogVolume);
##   · ambientes en bucle (grillos, viento, brasas, arroyo) y un búho de vez en cuando (los pasos
##     los hace sonar el propio caballero: PasosJugador).
## Al morir B (⑭) el ambiente calla 2,5 s y vuelve: el silencio marca el momento.

const INTERVALO_BUHO := Vector2(15.0, 30.0)
const COLOR_LUNA_JUGADOR := Color(0.78, 0.85, 1.0)  ## pálida y algo azulada
const ALTURA_LUNA := 14.0  ## m desde donde cae el foco que acompaña al caballero
const RADIO_LUNA := 7.0  ## m del círculo de luz a sus pies
## Dónde cantan los grillos (en bucle): repartidos por el camino.
const GRILLOS := [Vector2(10, 36), Vector2(24, 22), Vector2(34, 10), Vector2(47, 22), Vector2(62, 31), Vector2(80, 24)]

var ruinas: SecuenciaRuinas  ## para callar el ambiente al morir B
var buhos := 0  ## cuántas veces ha ululado (para las pruebas)
var _t_buho := 0.0
var _viento: Node3D
var _luna: SpotLight3D
var _jugador: Node3D


func _ready() -> void:
	_haces(MapaTutorial.HACES, &"haces_luna")
	_luces_calidas()
	_luna_jugador()
	_fuego()
	_brasas_y_humo()
	_luciernagas()
	_rastro_salida()
	_niebla_arroyo()
	_ambientes()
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


# --- Luz -----------------------------------------------------------------------------------------------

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

func _brasas_y_humo() -> void:
	var hoguera := _en(MapaTutorial.LUCES_CALIDAS[0][1], 0.15)
	var brasas := _particulas(&"Brasas", 26, 2.4, Recursos.obtener(&"atm_brasas_pm", _pm_brasas),
			Recursos.obtener(&"atm_brasa", quad.bind(0.035, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	brasas.position = hoguera
	brasas.add_to_group(&"particulas_atmosfera")
	add_child(brasas)
	var humo := _particulas(&"Humo", 10, 5.0, Recursos.obtener(&"atm_humo_pm", _pm_humo),
			Recursos.obtener(&"atm_humo", quad.bind(0.5, Color(0.32, 0.34, 0.38), 0.0, 0.18)))
	humo.position = hoguera + Vector3.UP * 0.4
	humo.add_to_group(&"particulas_atmosfera")
	add_child(humo)


func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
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
	for i in MapaTutorial.RASTRO_SALIDA.size():
		var p := _particulas(StringName("Rastro%d" % (i + 1)), 8, 6.0,
				Recursos.obtener(&"atm_rastro_pm", _pm_rastro), Recursos.obtener(&"atm_luciernaga_rastro", quad.bind(0.13, Color(0.78, 1.0, 0.35), 5.0, 1.0)))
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


func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p) + alto, p.y)
