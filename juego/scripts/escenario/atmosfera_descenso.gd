class_name AtmosferaDescenso
extends Atmosfera
## La noche del tramo 5 (tarea t5-atmosfera): haces de luna, los tres braseros, la luz ambiente que sube según se baja,
## luciérnagas, chispas de la antorcha, niebla baja en el vado y los emisores de sonido (los que aún no tienen grabación,
## mudos). La crea TramoDescenso, en sus coordenadas, con los datos de MapaDescensoAtmosfera. La densidad de la niebla
## volumétrica no la toca: la gobierna AtmosferaRuinas. El polvo de los troncos y las chispas de las zarzas los emiten
## ellos.

var haces: Array[SpotLight3D] = []
var braseros: Array[LuzParpadeo] = []
var mudos: Array[AudioStreamPlayer3D] = []
var _jugador: Node3D
var _mundo: WorldEnvironment
var _ambiente_base := -1.0  ## la de fuera del tramo; < 0: no la estamos tocando


func _ready() -> void:
	_haces(MapaDescensoAtmosfera.HACES, &"haces_luna_descenso")
	for n: Node in get_node(^"Haces").get_children():
		haces.append(n as SpotLight3D)
	haces[MapaDescensoAtmosfera.HAZ_SOMBRA].shadow_enabled = true
	_fuegos()
	_luciernagas()
	_chispas()
	_niebla_vado()
	_sonidos()


func _process(_delta: float) -> void:
	_aclarar()


## El factor de la luz ambiente con el caballero a la altura «y» del tramo: 1 arriba del todo, AMBIENTE_ABAJO abajo.
static func factor_ambiente(y: float) -> float:
	var bajado := clampf((MapaDescenso.ALTURA_ENTRADA - y) / (MapaDescenso.ALTURA_ENTRADA - MapaDescenso.ALTURA_FIN), 0.0, 1.0)
	return lerpf(1.0, MapaDescensoAtmosfera.AMBIENTE_ABAJO, bajado)


func _aclarar() -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Node3D
		return
	if not is_instance_valid(_mundo):
		var mundos := get_tree().root.find_children("*", "WorldEnvironment", true, false)
		if mundos.is_empty():
			return
		_mundo = mundos[0] as WorldEnvironment
	var p := to_local(_jugador.global_position)
	if MapaDescenso.MAPA.has_point(Vector2(p.x, p.z)):
		if _ambiente_base < 0.0:
			_ambiente_base = _mundo.environment.ambient_light_energy
		_mundo.environment.ambient_light_energy = _ambiente_base * factor_ambiente(p.y)
	elif _ambiente_base >= 0.0:
		_mundo.environment.ambient_light_energy = _ambiente_base
		_ambiente_base = -1.0


# --- Luz -----------------------------------------------------------------------------------------------

func _fuegos() -> void:
	var nodo := Node3D.new()
	nodo.name = "LucesCalidas"
	add_child(nodo)
	for i in MapaDescensoAtmosfera.BRASEROS.size():
		var l := LuzParpadeo.new()
		l.name = "LuzBrasero%d" % (i + 1)
		l.grupo = &"luces_descenso"
		l.energia_base = MapaDescensoAtmosfera.ENERGIA_BRASERO
		l.alcance = MapaDescensoAtmosfera.ALCANCE_BRASERO
		l.position = _en(MapaDescensoAtmosfera.BRASEROS[i], MapaDescensoAtmosfera.ALTO_BRASERO)
		nodo.add_child(l)
		braseros.append(l)


# --- Partículas y niebla -------------------------------------------------------------------------------

func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaDescensoAtmosfera.LUCIERNAGAS.size():
		var datos: Array = MapaDescensoAtmosfera.LUCIERNAGAS[i]
		var p := _particulas(StringName("Luciernagas%d" % (i + 1)), datos[1], 7.0,
				Recursos.obtener(&"atm_luciernagas_pm", _pm_luciernagas), dibujo)
		p.position = _en(datos[0], 1.0)
		p.preprocess = 7.0  # ya revoloteando al llegar
		p.add_to_group(&"luciernagas_descenso")
		add_child(p)


func _chispas() -> void:
	var chispas := _particulas(&"ChispasAntorcha", MapaDescensoAtmosfera.CHISPAS, 3.0,
			Recursos.obtener(&"atm_brasas_antorcha_pm", _pm_brasas),
			Recursos.obtener(&"atm_brasa_antorcha", quad.bind(0.045, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	chispas.position = _en(MapaDescenso.ANTORCHA, 1.45)
	chispas.preprocess = 3.0
	add_child(chispas)


func _niebla_vado() -> void:
	var niebla := FogVolume.new()
	niebla.name = "NieblaVado"
	niebla.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	niebla.size = MapaDescensoAtmosfera.NIEBLA_VADO
	niebla.material = Recursos.obtener(&"atm_niebla_vado", _mat_fog.bind(0.45, Color(0.5, 0.6, 0.72)))
	var c := MapaDescenso.AGUA_VADO.get_center()
	niebla.position = Vector3(c.x, MapaDescenso.ALTURA_AGUA_VADO + niebla.size.y * 0.5, c.y)
	add_child(niebla)


# --- Sonido --------------------------------------------------------------------------------------------

func _sonidos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Sonido"
	add_child(nodo)
	for d: Array in MapaDescensoAtmosfera.EMISORES:
		_emisor(nodo, d[0], d[1], _en(d[2], d[3]), d[4], d[5])
	for i in MapaDescensoAtmosfera.BRASEROS.size():
		_emisor(nodo, "BrasasBrasero%d" % (i + 1), &"brasas", _en(MapaDescensoAtmosfera.BRASEROS[i], 1.2), 2.0, 55.0)
	_emisor(nodo, "BrasasAntorcha", &"brasas", _en(MapaDescenso.ANTORCHA, 1.3), -4.0, 45.0)
	for d: Array in MapaDescensoAtmosfera.EMISORES_MUDOS:
		var e := AudioStreamPlayer3D.new()
		e.name = d[0]
		e.set_meta(&"evento", d[1])
		e.volume_db = d[4]
		e.max_distance = d[5]
		e.position = _en(d[2], d[3])
		nodo.add_child(e)
		mudos.append(e)


func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaDescenso.altura(p) + alto, p.y)
