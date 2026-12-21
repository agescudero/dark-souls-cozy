class_name AtmosferaCamara
extends Atmosfera
## La noche de la cámara de la llama (tarea t3-atmosfera; docs/niveles/tutorial_03_prompt.md §6). La crea TramoCamara, en
## sus coordenadas locales, con los datos de MapaCamaraAtmosfera. Sus luces y partículas van en grupos propios («…_camara»).
##   · haz de luna sobre la pila (con sombra) y haz de la salida, apagado hasta que cae el sello de salida;
##   · braseros P1–P4 (`LuzBrasero1…4`: los busca BraserosCamara) y antorcha del recodo, con un solo brasero con sombra;
##   · la llama blanca de la pila (`LlamaPila`: la mueve y la esconde CombateMagoNegro) y su resplandor, que late despacio y
##     se apaga con ella; las motas blancas sobre la pila siguen a la llama;
##   · luciérnagas tras el arco y los emisores de sonido, con nombre (los que aún no tienen grabación, mudos);
##   · al caer el jefe, los braseros bajan a un naranja débil y el ambiente se calla.
## La niebla volumétrica no se toca: AtmosferaRuinas ya la deja en su densidad más baja a la altura de la cámara.

var luz_pila: OmniLight3D
var luz_escalinata: OmniLight3D  ## el resplandor que se ve desde el pie de la escalinata
var llama_pila: MeshInstance3D
var motas: GPUParticles3D
var haz_pila: SpotLight3D
var haz_salida: SpotLight3D
var _combate: CombateMagoNegro
var _t := 0.0
var _escala_pila := 1.0  ## 0 = apagada, 1 = encendida: la luz sigue a la llama con un suavizado
var _cristal := false  ## el cristal drazgo resurgió sobre la pila: su luz sustituye a la llama blanca (t3-cristal-pila)
var _vel_pila := 2.5  ## 1/s a la que sube o baja la luz de la pila


func _ready() -> void:
	_haces([MapaCamaraAtmosfera.HAZ_PILA, MapaCamaraAtmosfera.HAZ_SALIDA] + MapaCamaraAtmosfera.HACES_PASILLO, &"haces_luna_camara")
	haz_pila = get_node(^"Haces/Haz1") as SpotLight3D
	haz_pila.shadow_enabled = true
	haz_salida = get_node(^"Haces/Haz2") as SpotLight3D
	haz_salida.visible = false
	_luces_calidas()
	_pila()
	_luciernagas()
	_pasillo()
	_sonidos()


## Lo que se enlaza cuando ya existen el sello y el combate: el haz de la salida se enciende al apagarse el sello (⑩) y, al
## caer el jefe, los braseros bajan y el ambiente se calla. Lo llama TramoCamara tras crear el combate.
func vincular(sello_salida: SelloBrasas, combate: CombateMagoNegro) -> void:
	_combate = combate
	sello_salida.apagado.connect(func() -> void: haz_salida.visible = true)
	combate.mago.derrotado.connect(_al_derrotar)


func _process(delta: float) -> void:
	_t += delta
	var encendida := _cristal or (is_instance_valid(llama_pila) and llama_pila.visible)
	_escala_pila = move_toward(_escala_pila, 1.0 if encendida else 0.0, delta * _vel_pila)
	var periodo := MapaCamaraAtmosfera.LATIDO_CRISTAL if _cristal else MapaCamaraAtmosfera.LATIDO_PILA
	var latido := 0.78 + 0.22 * sin(_t * TAU / periodo)
	luz_pila.light_energy = MapaCamaraAtmosfera.ENERGIA_PILA * latido * _escala_pila
	luz_pila.visible = _escala_pila > 0.01
	luz_escalinata.light_energy = float(MapaCamaraAtmosfera.RESPLANDOR_ESCALINATA[2]) * latido * _escala_pila
	luz_escalinata.visible = luz_pila.visible
	motas.emitting = encendida


## La pila con el cristal drazgo (①): luz, resplandor y motas pasan a cobalto en `segundos` y laten con el cristal.
func pila_cobalto(segundos: float) -> void:
	_cristal = true
	_vel_pila = 1.0 / maxf(segundos, 0.01)
	var t := create_tween().set_parallel()
	t.tween_property(luz_pila, "light_color", MapaCamaraAtmosfera.COLOR_PILA_COBALTO, segundos)
	t.tween_property(luz_escalinata, "light_color", MapaCamaraAtmosfera.COLOR_PILA_COBALTO, segundos)
	motas.draw_pass_1 = Recursos.obtener(&"atm_mota_pila_cobalto", quad.bind(0.05, MapaCamaraAtmosfera.COLOR_PILA_COBALTO, 3.0, 1.0))


## El cristal se rompió: la pila se queda vacía y a oscuras (en `segundos`).
func pila_apagada(segundos: float) -> void:
	_cristal = false
	_vel_pila = 1.0 / maxf(segundos, 0.01)
	if is_instance_valid(llama_pila):
		llama_pila.visible = false


func esta_pila_cobalto() -> bool:
	return _cristal


func _al_derrotar() -> void:
	callar_ambiente()
	if _combate and _combate.vuelo and _combate.vuelo.braseros:
		_combate.vuelo.braseros.bajar(MapaCamaraAtmosfera.T_BAJAR, MapaCamaraAtmosfera.ENERGIA_BAJA)


# --- Luz -----------------------------------------------------------------------------------------------

func _luces_calidas() -> void:
	var nodo := Node3D.new()
	nodo.name = "LucesCalidas"
	add_child(nodo)
	for datos: Array in MapaCamaraAtmosfera.FUEGOS:
		var l := LuzParpadeo.new()
		l.name = datos[0]
		l.grupo = &"luces_calidas_camara"
		l.energia_base = datos[3]
		l.alcance = datos[4]
		l.sombras = datos[5]
		l.position = _en(datos[1], datos[2])
		nodo.add_child(l)


## La llama blanca y su resplandor, azulado (el blanco puro es de la esperanza), más las motas que suben de ella.
func _pila() -> void:
	var pos := Vector3(MapaCamara.PILA.x, MapaCamara.ALTURA_CAMARA + MapaCamara.ALTO_PILA + MapaCamaraAtmosfera.ALTO_LLAMA_PILA,
			MapaCamara.PILA.y)
	llama_pila = MeshInstance3D.new()
	llama_pila.name = "LlamaPila"
	llama_pila.mesh = Recursos.obtener(&"camara_llama_pila", func() -> SphereMesh:
		var s := SphereMesh.new()
		s.radius = 0.22
		s.height = 0.5
		return s)
	llama_pila.material_override = Recursos.obtener(&"camara_llama_pila_mat", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color.WHITE
		return m)
	llama_pila.position = pos
	add_child(llama_pila)
	luz_pila = OmniLight3D.new()
	luz_pila.name = "LuzPila"
	luz_pila.light_color = MapaCamaraAtmosfera.COLOR_PILA
	luz_pila.light_energy = MapaCamaraAtmosfera.ENERGIA_PILA
	luz_pila.omni_range = MapaCamaraAtmosfera.ALCANCE_PILA
	luz_pila.light_volumetric_fog_energy = 1.5
	luz_pila.position = pos + Vector3(0, 0.3, 0)
	add_child(luz_pila)
	var r: Array = MapaCamaraAtmosfera.RESPLANDOR_ESCALINATA
	luz_escalinata = OmniLight3D.new()
	luz_escalinata.name = "ResplandorPila"
	luz_escalinata.light_color = MapaCamaraAtmosfera.COLOR_PILA
	luz_escalinata.light_energy = r[2]
	luz_escalinata.omni_range = r[3]
	luz_escalinata.light_volumetric_fog_energy = 2.0
	luz_escalinata.position = _en(r[0], r[1])
	add_child(luz_escalinata)
	_escala_pila = 1.0
	motas = _particulas(&"MotasPila", MapaCamaraAtmosfera.MOTAS_PILA, 4.0, Recursos.obtener(&"atm_motas_pila_pm", _pm_motas),
			Recursos.obtener(&"atm_mota_pila", quad.bind(0.05, MapaCamaraAtmosfera.COLOR_PILA, 3.0, 1.0)))
	motas.position = pos
	motas.preprocess = 4.0
	add_child(motas)


static func _pm_motas() -> ParticleProcessMaterial:
	var m := _pm_brasas()
	m.emission_sphere_radius = 0.5
	m.spread = 60.0
	m.initial_velocity_min = 0.1
	m.initial_velocity_max = 0.35
	m.gravity = Vector3(0, 0.12, 0)
	m.turbulence_noise_strength = 0.3
	return m


# --- Partículas ----------------------------------------------------------------------------------------

func _luciernagas() -> void:
	var dibujo: Mesh = Recursos.obtener(&"atm_luciernaga", quad.bind(0.09, Color(0.78, 1.0, 0.35), 4.0, 1.0))
	for i in MapaCamaraAtmosfera.LUCIERNAGAS.size():
		var datos: Array = MapaCamaraAtmosfera.LUCIERNAGAS[i]
		var p := _particulas(StringName("Luciernagas%d" % (i + 1)), datos[1], 7.0,
				Recursos.obtener(&"atm_luciernagas_pm", _pm_luciernagas), dibujo)
		p.position = _en(datos[0], 1.0)
		p.preprocess = 7.0  # ya revoloteando al llegar
		p.add_to_group(&"luciernagas_camara")
		add_child(p)


# --- Sonido --------------------------------------------------------------------------------------------

func _sonidos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Sonido"
	add_child(nodo)
	for datos: Array in MapaCamaraAtmosfera.EMISORES:
		_emisor(nodo, datos[0], datos[3], _en(datos[1], datos[2]), datos[4], datos[5])
	for datos: Array in MapaCamaraAtmosfera.EMISORES_MUDOS:
		var e := AudioStreamPlayer3D.new()
		e.name = datos[0]
		e.position = _en(datos[1], datos[2])
		nodo.add_child(e)


func _en(p: Vector2, alto: float) -> Vector3:
	return Vector3(p.x, MapaCamara.altura(p) + alto, p.y)


# --- El pasillo ------------------------------------------------------------------------------------------

## Polvo en la luna del pasillo y chispas de la antorcha del recodo (el valle tranquilo entre las explosiones y el cántico).
func _pasillo() -> void:
	var d: Array = MapaCamaraAtmosfera.POLVO_PASILLO
	var polvo := _particulas(&"PolvoPasillo", d[1], 7.0, Recursos.obtener(&"atm_polvo_pasillo_pm", _pm_polvo.bind(float(d[2]))),
			Recursos.obtener(&"atm_polvo_pasillo", quad.bind(0.04, Color(0.8, 0.88, 1.0), 2.5, 1.0)))
	polvo.position = _en(d[0], 1.4)
	polvo.preprocess = 7.0
	polvo.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 6, 8))
	add_child(polvo)
	var chispas := _particulas(&"ChispasAntorcha", MapaCamaraAtmosfera.BRASAS_ANTORCHA, 3.0,
			Recursos.obtener(&"atm_brasas_antorcha_pm", _pm_brasas),
			Recursos.obtener(&"atm_brasa_antorcha", quad.bind(0.045, Color(1.0, 0.45, 0.12), 4.0, 1.0)))
	chispas.position = _en(MapaCamara.ANTORCHA, 1.55)
	chispas.preprocess = 3.0
	add_child(chispas)


static func _pm_polvo(mitad: float) -> ParticleProcessMaterial:
	var m := _pm_motas()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(mitad, 0.8, mitad * 0.5)
	m.gravity = Vector3(0, 0.0, 0)
	return m
