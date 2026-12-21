class_name AtmosferaSello
extends Atmosfera
## La noche del tramo 4, «El sello drazgo» (tarea t4-atmosfera; docs/niveles/tutorial_04_prompt.md §6). La crea TramoSello, en sus
## coordenadas locales, con los datos de MapaSelloAtmosfera. Sus luces y partículas van en grupos propios («…_sello»).
##   · haz de luna de la escalinata (sin sombra) y de la sala (la ÚNICA luz con sombra del tramo);
##   · la antorcha del pasillo (`LuzAntorcha`, `LuzParpadeo`) con sus chispas;
##   · el resplandor cálido del valle, bajo la balaustrada del mirador;
##   · polvo en los haces y en la puerta, y luciérnagas hacia la bajada;
##   · los emisores de sonido, con nombre (los que aún no tienen grabación, mudos).
## Las luces de los cristales y del sello son de `CristalDrazgo` y `SelloPuerta`; las motas de los hilos, de `HiloLuz`; el brillo
## turquesa del oratorio, de `ArcanoCamara` (tramo 3). La niebla volumétrica no se toca (la de `AtmosferaRuinas`).

var haz_sala: SpotLight3D  ## la luna de la sala, la única con sombra
var haz_escalinata: SpotLight3D
var luz_valle: OmniLight3D
var luz_antorcha: LuzParpadeo


func _ready() -> void:
	_haces(MapaSelloAtmosfera.HACES, &"haces_luna_sello")
	haz_escalinata = get_node(^"Haces/Haz1") as SpotLight3D
	haz_sala = get_node(NodePath("Haces/Haz%d" % (MapaSelloAtmosfera.HAZ_SOMBRA + 1))) as SpotLight3D
	haz_sala.shadow_enabled = true
	_luces_calidas()
	_valle()
	_polvo()
	_antorcha()
	_luciernagas()
	_sonidos()


func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaSello.altura(p) + alto, p.y)


# --- Luz -----------------------------------------------------------------------------------------------

func _luces_calidas() -> void:
	var nodo := Node3D.new()
	nodo.name = "LucesCalidas"
	add_child(nodo)
	for datos: Array in MapaSelloAtmosfera.FUEGOS:
		var l := LuzParpadeo.new()
		l.name = datos[0]
		l.grupo = &"luces_calidas_sello"
		l.energia_base = datos[3]
		l.alcance = datos[4]
		l.sombras = datos[5]
		l.position = _en(datos[1], datos[2])
		nodo.add_child(l)
		if datos[0] == "LuzAntorcha":
			luz_antorcha = l


## El pueblo, muy abajo: un resplandor cálido muy tenue que sube por detrás de la balaustrada.
func _valle() -> void:
	var d: Array = MapaSelloAtmosfera.VALLE
	luz_valle = OmniLight3D.new()
	luz_valle.name = "ResplandorValle"
	luz_valle.light_color = d[4]
	luz_valle.light_energy = d[2]
	luz_valle.omni_range = d[3]
	luz_valle.shadow_enabled = false
	luz_valle.position = _en(d[0], d[1])
	add_child(luz_valle)


# --- Partículas ----------------------------------------------------------------------------------------

## Polvo en los haces de luna (la escalinata y la sala) y el que cae de la puerta.
func _polvo() -> void:
	for i in MapaSelloAtmosfera.POLVO.size():
		var d: Array = MapaSelloAtmosfera.POLVO[i]
		var polvo := _particulas(StringName("Polvo%d" % (i + 1)), d[1], 7.0,
				Recursos.obtener(StringName("atm_polvo_sello_pm_%d" % roundi(float(d[2]) * 10.0)), _pm_polvo.bind(float(d[2]))),
				Recursos.obtener(&"atm_polvo_sello", quad.bind(0.04, Color(0.8, 0.88, 1.0), 2.5, 1.0)))
		polvo.position = _en(d[0], 1.4)
		polvo.preprocess = 7.0
		polvo.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 6, 8))
		add_child(polvo)
	var p: Array = MapaSelloAtmosfera.POLVO_PUERTA
	var caida := _particulas(&"PolvoPuerta", p[1], 6.0,
			Recursos.obtener(&"atm_polvo_puerta_pm", _pm_polvo_puerta.bind(float(p[2]))),
			Recursos.obtener(&"atm_polvo_puerta", quad.bind(0.035, Color(0.74, 0.76, 0.82), 1.5, 1.0)))
	caida.position = _en(p[0], 3.2)
	caida.preprocess = 6.0
	caida.visibility_aabb = AABB(Vector3(-4, -4, -3), Vector3(8, 6, 6))
	add_child(caida)


## Como el del haz, pero cae muy despacio, a lo ancho de la puerta.
static func _pm_polvo_puerta(mitad: float) -> ParticleProcessMaterial:
	var m := _pm_polvo(mitad)
	m.emission_box_extents = Vector3(mitad, 1.0, 0.3)
	m.gravity = Vector3(0, -0.04, 0)
	return m


## Las chispas de la antorcha del pasillo.
func _antorcha() -> void:
	var chispas := _particulas(&"ChispasAntorcha", MapaSelloAtmosfera.BRASAS_ANTORCHA, 3.0,
			Recursos.obtener(&"atm_brasas_antorcha_pm", _pm_brasas),
			Recursos.obtener(&"atm_brasa_antorcha", quad.bind(0.045, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	chispas.position = _en(MapaSelloAtmosfera.ANTORCHA, 1.55)
	chispas.preprocess = 3.0
	add_child(chispas)


func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaSelloAtmosfera.LUCIERNAGAS.size():
		var datos: Array = MapaSelloAtmosfera.LUCIERNAGAS[i]
		var p := _particulas(StringName("Luciernagas%d" % (i + 1)), datos[1], 7.0,
				Recursos.obtener(&"atm_luciernagas_pm", _pm_luciernagas), dibujo)
		p.position = _en(datos[0], 1.0)
		p.preprocess = 7.0  # ya revoloteando al llegar
		p.add_to_group(&"luciernagas_sello")
		add_child(p)


# --- Sonido --------------------------------------------------------------------------------------------

func _sonidos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Sonido"
	add_child(nodo)
	for datos: Array in MapaSelloAtmosfera.EMISORES:
		_emisor(nodo, datos[0], datos[3], _en(datos[1], datos[2]), datos[4], datos[5])
	for datos: Array in MapaSelloAtmosfera.EMISORES_MUDOS:
		var e := AudioStreamPlayer3D.new()
		e.name = datos[0]
		e.position = _en(datos[1], datos[2])
		nodo.add_child(e)
