extends SceneTree
## Capturas de las estatuas de Elanda (la original y sus variantes) en Godot, con su sombreador: las vistas de Blender
## no llevan ni la veta de la piedra ni el musgo. Monta un estudio de día y la noche del santuario, coloca una estatua
## cada vez y fotografía con la misma cámara ortográfica que el juego.
## Uso (con ventana):  godot --path juego -s res://utilidades/hoja_estatuas.gd -- <carpeta de salida> [original]
## Con «original» solo saca las vistas de la original (para comparar antes y después de tocar el sombreador).

const ESTATUAS := [["original", "res://escenas/estatua_diosa.tscn"],
		["musgo", "res://escenas/estatua_elanda_musgo.tscn"], ["rota", "res://escenas/estatua_elanda_rota.tscn"]]
const CELDA := Vector2i(600, 600)
## m de alto de una celda: 600 px a 4,72 m es la escala del juego a 1080p con el zoom normal (8,5 m de alto).
const ALTO_JUEGO := 4.72
## [nombre, azimut de la cámara, inclinación, alto visible (m), punto al que mira, giro de la estatua, noche]
const VISTAS := [
	["frente", 0.0, 5.0, 4.6, Vector3(0, 1.65, 0), 0.0, false],
	["juego_sur", 45.0, 35.264, ALTO_JUEGO, Vector3(0, 1.4, 0), 0.0, false],
	["juego_sureste", 45.0, 35.264, ALTO_JUEGO, Vector3(0, 1.4, 0), 45.0, false],
	["lejos_sureste", 45.0, 40.0, 6.11, Vector3(0, 1.4, 0), 45.0, false],
	["noche_sur", 45.0, 35.264, ALTO_JUEGO, Vector3(0, 1.4, 0), 0.0, true],
	["noche_sureste", 45.0, 35.264, ALTO_JUEGO, Vector3(0, 1.4, 0), 45.0, true],
	["cintura", 30.0, 38.0, 2.6, Vector3(0, 2.1, 0), 0.0, false],
	["cintura_arriba", 45.0, 55.0, 2.6, Vector3(0, 2.1, 0), 0.0, false],
	["rostro", 25.0, 30.0, 1.1, Vector3(0, 2.6, 0), 0.0, false],
]
## En la rota, el rostro está en el suelo.
const ROSTRO_CAIDO := ["rostro", 25.0, 50.0, 1.1, Vector3(0.42, 0.25, 1.22), 0.0, false]

var _vista: SubViewport
var _camara: Camera3D
var _entorno: WorldEnvironment
var _dia: Node3D
var _noche: Node3D
var _rotulo: Label


func _init() -> void:
	_sacar.call_deferred()


func _sacar() -> void:
	var args := OS.get_cmdline_user_args()
	var salida: String = args[0]
	var solo_original := args.size() > 1 and args[1] == "original"
	DirAccess.make_dir_recursive_absolute(salida)
	_montar()
	var columnas := 1 if solo_original else ESTATUAS.size()
	var hoja := Image.create(CELDA.x * columnas, CELDA.y * VISTAS.size(), false, Image.FORMAT_RGB8)
	for c in columnas:
		if not ResourceLoader.exists(ESTATUAS[c][1]):
			continue
		var estatua := (load(ESTATUAS[c][1]) as PackedScene).instantiate() as Node3D
		_vista.add_child(estatua)
		for f in VISTAS.size():
			var vista: Array = ROSTRO_CAIDO if ESTATUAS[c][0] == "rota" and VISTAS[f][0] == "rostro" else VISTAS[f]
			var img := await _foto(estatua, vista)
			_rotulo.text = "%s · %s" % [ESTATUAS[c][0], VISTAS[f][0]]
			await _fotogramas(2)
			var rotulada := _vista.get_texture().get_image()
			rotulada.convert(Image.FORMAT_RGB8)
			img.save_png("%s/%s_%s.png" % [salida, ESTATUAS[c][0], VISTAS[f][0]])
			hoja.blit_rect(rotulada, Rect2i(Vector2i.ZERO, CELDA), Vector2i(c * CELDA.x, f * CELDA.y))
		estatua.free()
	hoja.save_png("%s/hoja.png" % salida)
	print("HOJA ", salida)
	quit()


func _foto(estatua: Node3D, v: Array) -> Image:
	_rotulo.text = ""
	var noche: bool = v[6]
	_dia.visible = not noche
	_noche.visible = noche
	_entorno.environment = _entorno_noche() if noche else _entorno_dia()
	estatua.rotation.y = deg_to_rad(v[5])
	_camara.size = v[3]
	_camara.rotation_degrees = Vector3(-v[2], v[1], 0.0)
	_camara.position = v[4] + _camara.basis.z * 30.0
	await _fotogramas(24)
	var img := _vista.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _fotogramas(n: int) -> void:
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func _montar() -> void:
	_vista = SubViewport.new()
	_vista.size = CELDA
	_vista.own_world_3d = true
	_vista.msaa_3d = Viewport.MSAA_4X
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vista)
	_camara = Camera3D.new()
	_camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	_vista.add_child(_camara)
	_entorno = WorldEnvironment.new()
	_vista.add_child(_entorno)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(60, 60)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("4a4a42")
	mat.roughness = 1.0
	plano.material = mat
	suelo.mesh = plano
	_vista.add_child(suelo)
	# Día: el sol y el relleno de la demo. Noche: la luna del tutorial y un haz frío sobre la estatua.
	_dia = Node3D.new()
	_dia.add_child(_direccional(Vector3(-0.95, -0.35, 0), Color(1, 0.84, 0.64), 1.4, true))
	_dia.add_child(_direccional(Vector3(-0.6, 2.6, 0), Color(0.5, 0.58, 0.72), 0.22, false))
	_vista.add_child(_dia)
	_noche = Node3D.new()
	_noche.add_child(_direccional(Vector3(-0.9, -2.36, 0), Color(0.62, 0.72, 1), 1.25, true))
	var haz := SpotLight3D.new()
	haz.light_color = Color(0.62, 0.74, 1.0)
	haz.light_energy = 3.0
	haz.position = Vector3(0, 9, 0)
	haz.rotation.x = -PI / 2.0
	haz.spot_range = 13.0
	haz.spot_attenuation = 0.0
	haz.spot_angle = rad_to_deg(atan(2.2 / 9.0))
	haz.spot_angle_attenuation = 0.5
	_noche.add_child(haz)
	_vista.add_child(_noche)
	_rotulo = Label.new()
	_rotulo.position = Vector2(12, 8)
	_rotulo.add_theme_font_size_override(&"font_size", 22)
	_vista.add_child(_rotulo)
	# El sombreador de la piedra trama lo que tapa al caballero: aquí no hay caballero, lejos y bajo el suelo.
	RenderingServer.global_shader_parameter_set(&"jugador_pos", Vector3(0, 1000, 0))


func _direccional(rot: Vector3, color: Color, energia: float, sombra: bool) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation = rot
	l.light_color = color
	l.light_energy = energia
	l.shadow_enabled = sombra
	l.shadow_blur = 1.2
	l.directional_shadow_max_distance = 40.0
	return l


func _entorno_dia() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.12, 0.13, 0.15)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.5, 0.55, 0.64)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 5.0
	e.ssao_enabled = true
	e.ssao_radius = 0.9
	e.ssao_intensity = 2.8
	return e


func _entorno_noche() -> Environment:
	var e := _entorno_dia()
	e.background_color = Color(0.018, 0.026, 0.045)
	e.ambient_light_color = Color(0.34, 0.42, 0.64)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_white = 6.0
	e.ssao_intensity = 2.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.1
	e.adjustment_saturation = 0.8
	return e
