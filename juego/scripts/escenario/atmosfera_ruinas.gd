class_name AtmosferaRuinas
extends Atmosfera
## Atmósfera del santuario de Elanda (tarea t2-atmosfera): lo que hace que se lea de noche y que la luz guíe. La crea
## TramoRuinas, en sus coordenadas locales, con los datos de MapaRuinasAtmosfera. Sus luces y partículas van en grupos
## propios («…_ruinas»): los del tramo 1 no se mezclan con ellos.
##   · haces de luna, antorchas y braseros;
##   · luciérnagas, niebla de la hornacina y del foso, brasas de la antesala;
##   · la niebla volumétrica se aclara según sube el caballero (sobre una copia del Environment);
##   · el fogonazo de presagio con su explosión, hasta que se ha visto la cinemática del foso;
##   · los emisores de sonido, con nombre: los que aún no tienen grabación, mudos.

@export var periodo_fogonazo := 3.0  ## s entre fogonazo y fogonazo
@export var t_fogonazo := 0.5  ## s que dura cada uno
@export var energia_fogonazo := 3.0
@export var alcance_fogonazo := 13.0  ## m
@export var suavizado_niebla := 3.0  ## 1/s: en ≈ 1 s recorre el 95 % del cambio

var fogonazos := 0  ## cuántos ha dado (para las pruebas)
var fogonazo: OmniLight3D
var explosiones: Array[AudioStreamPlayer3D] = []
var entorno: Environment  ## la copia sobre la que se aclara la niebla
var _t_fogonazo := 0.0
var _jugador: Node3D
var _luces_sala: Array[LuzParpadeo] = []  ## los braseros de dentro de la sala: apagados mientras esté a oscuras


func _ready() -> void:
	_haces(MapaRuinasAtmosfera.HACES, &"haces_luna_ruinas")
	_luces_calidas()
	_luciernagas()
	_nieblas()
	_brasas_antesala()
	_fogonazo()
	_sonidos()


func _process(delta: float) -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Node3D
	_aclarar_niebla(delta)
	for l in _luces_sala:
		l.visible = EstadoJuego.cinematica_foso_vista
	_latir_fogonazo(delta)


# --- Luz -----------------------------------------------------------------------------------------------

func _luces_calidas() -> void:
	var nodo := Node3D.new()
	nodo.name = "LucesCalidas"
	add_child(nodo)
	for datos: Array in MapaRuinasAtmosfera.FUEGOS:
		var l := LuzParpadeo.new()
		l.name = datos[0]
		l.grupo = &"luces_calidas_ruinas"
		l.energia_base = datos[4]
		l.alcance = datos[5]
		l.sombras = datos[6]
		l.position = _en(datos[1], datos[3])
		nodo.add_child(l)
		# Su luz se saldría de la sombra de la sala y la delataría desde fuera.
		if SombraFoso.oscuridad_en(l.position) > 0.0:
			_luces_sala.append(l)


func _fogonazo() -> void:
	fogonazo = OmniLight3D.new()
	fogonazo.name = "Fogonazo"
	fogonazo.position = MapaRuinasAtmosfera.FOGONAZO
	fogonazo.omni_range = alcance_fogonazo
	fogonazo.light_color = MapaRuinasAtmosfera.COLORES_FOGONAZO[0]
	fogonazo.light_energy = 0.0
	fogonazo.light_volumetric_fog_energy = 2.0
	fogonazo.shadow_enabled = false
	fogonazo.visible = false
	add_child(fogonazo)


## Se decide con el indicador de la partida, no con un booleano propio: tras morir después de la cinemática no vuelve.
func _latir_fogonazo(delta: float) -> void:
	if EstadoJuego.cinematica_foso_vista:
		fogonazo.visible = false
		fogonazo.light_energy = 0.0
		for e in explosiones:
			e.stop()
		_t_fogonazo = 0.0
		return
	var antes := _t_fogonazo
	_t_fogonazo += delta
	if floorf(_t_fogonazo / periodo_fogonazo) > floorf(antes / periodo_fogonazo):
		fogonazo.light_color = MapaRuinasAtmosfera.COLORES_FOGONAZO[fogonazos % 2]
		fogonazos += 1
		for e in explosiones:
			e.play()
	var fase := fmod(_t_fogonazo, periodo_fogonazo) / t_fogonazo
	var encendido := fogonazos > 0 and fase < 1.0
	fogonazo.light_energy = energia_fogonazo * sin(PI * fase) if encendido else 0.0
	fogonazo.visible = fogonazo.light_energy > 0.0


## La densidad que toca con el caballero en «sitio» (coordenadas locales). Fuera del santuario, la de siempre.
static func densidad_en(sitio: Vector3) -> float:
	var abajo := MapaRuinasAtmosfera.NIEBLA_ABAJO
	var arriba := MapaRuinasAtmosfera.NIEBLA_ARRIBA
	if not MapaRuinas.MAPA.has_point(Vector2(sitio.x, sitio.z)):
		return abajo.y
	return lerpf(abajo.y, arriba.y, clampf(inverse_lerp(abajo.x, arriba.x, sitio.y), 0.0, 1.0))


func _aclarar_niebla(delta: float) -> void:
	if not entorno:
		var mundos := get_tree().root.find_children("*", "WorldEnvironment", true, false)
		if mundos.is_empty():
			return
		var mundo := mundos[0] as WorldEnvironment
		entorno = mundo.environment.duplicate() as Environment
		mundo.environment = entorno
	if not _jugador:
		return
	entorno.volumetric_fog_density = lerpf(entorno.volumetric_fog_density, densidad_en(to_local(_jugador.global_position)),
			1.0 - exp(-suavizado_niebla * delta))


# --- Partículas y nieblas locales ----------------------------------------------------------------------

func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaRuinasAtmosfera.LUCIERNAGAS.size():
		var datos: Array = MapaRuinasAtmosfera.LUCIERNAGAS[i]
		var p := _particulas(StringName("Luciernagas%d" % (i + 1)), datos[1], 7.0,
				Recursos.obtener(&"atm_luciernagas_pm", _pm_luciernagas), dibujo)
		p.position = _en(datos[0], 1.0)
		p.preprocess = 7.0  # ya revoloteando al llegar
		p.add_to_group(&"luciernagas_ruinas")
		add_child(p)
	var rastro: Mesh = Recursos.obtener(&"atm_luciernaga_rastro", quad.bind(0.13, Color(0.78, 1.0, 0.35), 5.0, 1.0))
	var sitios := Array(MapaRuinasAtmosfera.RASTRO) + Array(MapaRuinasAtmosfera.RASTRO_ESCALINATA)
	sitios.append(MapaRuinasAtmosfera.ENJAMBRE_D3)
	for i in sitios.size():
		var p := _particulas(StringName("Rastro%d" % (i + 1)), 8, 6.0, Recursos.obtener(&"atm_rastro_pm", _pm_rastro), rastro)
		p.position = _en(sitios[i], 0.8)
		p.preprocess = 6.0
		p.add_to_group(&"rastro_ruinas")
		add_child(p)


func _nieblas() -> void:
	var hornacina := FogVolume.new()
	hornacina.name = "NieblaHornacina"
	hornacina.shape = RenderingServer.FOG_VOLUME_SHAPE_CYLINDER
	hornacina.size = MapaRuinasAtmosfera.NIEBLA_HORNACINA
	hornacina.material = Recursos.obtener(&"atm_niebla_hornacina", _mat_fog.bind(0.7, Color(0.55, 0.62, 0.72)))
	hornacina.position = _en(MapaRuinasAtmosfera.HORNACINA, MapaRuinasAtmosfera.NIEBLA_HORNACINA.y * 0.5)
	add_child(hornacina)
	var r := MapaRuinas.FOSO
	var alto := MapaRuinasAtmosfera.NIEBLA_FOSO_ALTO
	var foso := FogVolume.new()
	foso.name = "NieblaFoso"
	foso.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	foso.size = Vector3(r.size.x, alto.x - alto.y, r.size.y)
	foso.material = Recursos.obtener(&"atm_niebla_foso", _mat_fog.bind(3.0, Color(0.03, 0.025, 0.05)))
	foso.position = Vector3(r.get_center().x, (alto.x + alto.y) * 0.5, r.get_center().y)
	add_child(foso)
	var tapa := MeshInstance3D.new()
	tapa.name = "TapaFoso"
	var plano := PlaneMesh.new()
	plano.size = r.size
	var negro := StandardMaterial3D.new()
	negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	negro.albedo_color = Color(0.012, 0.01, 0.02)
	negro.disable_fog = true
	plano.material = negro
	tapa.mesh = plano
	tapa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tapa.position = Vector3(r.get_center().x, MapaRuinasAtmosfera.TAPA_FOSO, r.get_center().y)
	add_child(tapa)


static func _mat_fog(densidad: float, color: Color) -> FogMaterial:
	var m := FogMaterial.new()
	m.density = densidad
	m.albedo = color
	m.edge_fade = 0.3
	return m


func _brasas_antesala() -> void:
	var r := MapaRuinasAtmosfera.BRASAS_ANTESALA
	var p := _particulas(&"BrasasAntesala", 22, 6.0, Recursos.obtener(&"atm_antesala_pm", _pm_antesala.bind(r.size)),
			Recursos.obtener(&"atm_brasa_antesala", quad.bind(0.05, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	p.position = _en(r.get_center(), 0.3)
	p.preprocess = 6.0
	p.visibility_aabb = AABB(Vector3(-r.size.x, -1, -r.size.y), Vector3(r.size.x * 2.0, 6, r.size.y * 2.0))
	add_child(p)


static func _pm_antesala(tam: Vector2) -> ParticleProcessMaterial:
	var m := _pm_brasas()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(tam.x * 0.5, 0.2, tam.y * 0.5)
	m.initial_velocity_min = 0.15
	m.initial_velocity_max = 0.4
	m.gravity = Vector3(0, 0.05, 0)
	return m


# --- Sonido --------------------------------------------------------------------------------------------

func _sonidos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Sonido"
	add_child(nodo)
	_emisor(nodo, "VientoTerraza", &"viento", _en(MapaRuinasAtmosfera.VIENTO, 3.0), 0.0, 40.0)
	for datos: Array in MapaRuinasAtmosfera.FUEGOS:
		var brasero: bool = datos[2] == &"brasero"
		_emisor(nodo, "Brasas" + String(datos[0]), &"brasas", _en(datos[1], datos[3]), 2.0 if brasero else -4.0,
				16.0 if brasero else 10.0)
	for datos: Array in MapaRuinasAtmosfera.EXPLOSIONES:
		var e := Sonidos.crear_emisor(&"fuego_explota", nodo, datos[2], datos[3])
		e.name = datos[0]
		e.position = _en(datos[1], 1.5)
		explosiones.append(e)
	for datos: Array in MapaRuinasAtmosfera.EMISORES_MUDOS:
		var e := AudioStreamPlayer3D.new()
		e.name = datos[0]
		e.position = _en(datos[1], datos[2])
		nodo.add_child(e)


func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaRuinas.altura(p) + alto, p.y)
