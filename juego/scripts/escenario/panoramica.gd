class_name Panoramica
extends Node3D
## El mirador y la panorámica de Lordania (tarea t4-panoramica, cierre del tutorial 04: ⑩ y ⑪). Hija del tramo 4: al cruzar
## la puerta ya abierta, el caballero anda hasta la balaustrada y arranca un plano de cine dentro del mismo escenario: una
## Camera3D en perspectiva barre Lordania de noche (bahía → Catedral), vuelve y baja a las luces del poblado, y devuelve el
## control. «Contemplar» la repite desde que el caballero está asomado. La vista se compone con el bosque real que baja la
## ladera (C1), cuatro telones (`TelonPanoramica`, hoy de siluetas) y el cielo; todo con `visible = false` fuera del plano.
## El tiempo del guion y sus poses son de `GuionPanoramica`; los lugares, de `MapaPanoramica`.
##
## Máquina de estados guiada por `_process` (se congela con la pausa); sin `create_timer`.

signal empezada
signal terminada

enum Estado { INACTIVO, PASEO, ENTRADA, PLANO, LIBRE, SALIDA }

@export_group("Cámara de vista")
@export var fov := 43.0  ## grados verticales (≈ 70° horizontales en 16:9)
@export var altura_ojos := 2.7  ## m sobre los pies del caballero, con la cámara en reposo (mirando al norte, cabeceo_c)
@export var retroceso := 3.8  ## m detrás del caballero: tercera persona cercana, se le ven la cabeza y los hombros
@export var altura_pivote := 1.0  ## m: el punto del caballero alrededor del que orbita la cámara
@export var paralaje := 0.0  ## m de desplazamiento lateral: con la órbita sacaría al caballero del centro
@export var desenfoque_distancia := 1500.0  ## m: el desenfoque lejano del tutorial (40 m) emborronaba todo el fondo; aquí empieza en C3 (1.500 m)
@export var desenfoque_transicion := 3500.0  ## m hasta el desenfoque entero: C2 y C3 nítidas, C4 y C5 con un velo de bruma
@export var desenfoque_cantidad := 0.004  ## 0 = nítido; el del tutorial es 0,05 (a 15 m ya borra el fondo)
@export_group("Guion")
@export var t_asomado := 1.8  ## s: hora de «asomado» (la cámara del juego se abre)
@export var velocidad_paseo := 3.0  ## m/s a los que el caballero anda a la balaustrada (a su paso de caminar, 1,5 m/s, tardaría ≈ 6 s)
@export var t_tope_paseo := 5.0  ## s: tope de espera a que llegue
@export var t_abre := 0.6  ## s que tarda la cámara del juego en abrirse
@export var t_corte := 0.3  ## s del corte suave (fundido a negro)
@export var t_a := 2.4
@export var t_barrido := 7.2  ## de t_a a t_a + t_barrido
@export var t_vuelta := 2.0  ## el rumbo vuelve al poblado
@export var t_fin := 14.0
@export var rumbo_a := -80.0
@export var rumbo_b := 40.0
@export var rumbo_c := -5.0
@export var cabeceo_ab := 11.0  ## con +4° (esquema) y las barras de cine, la luna (a +27°) nunca entraba en el encuadre
@export var cabeceo_c := -14.0
@export var t_ignorar_corte := 0.5  ## s al repetir en que una pulsación no corta (la de «Contemplar»)
@export_group("Vista libre (Contemplar)")
@export var libre_vel_rumbo := 35.0  ## °/s con el stick a fondo
@export var libre_vel_cabeceo := 20.0
@export var libre_respuesta := 8.0  ## 1/s: inercia del giro (más alto = más seco)
@export var libre_cabeceo_min := -14.0  ## el de arriba da el borde superior del arte (+30°) y el de abajo la prolongación (−40°)
@export var libre_cabeceo_max := 8.0
@export var libre_recorte_x := 21.5  ## m (x local del tramo): en la vista libre no se dibuja el suelo al oeste de aquí (la bajada, por donde seguirá el juego)
@export var zoom_abierto := 1.15
@export_group("Mundo")
@export var copas := 7000  ## árboles del bosque que baja la ladera
@export var distancia_precarga := 20.0  ## m al trigger a los que se piden en hilo las texturas del arte (≈ 200 ms de golpe si no)

var estado := Estado.INACTIVO
var en_curso := false
var es_primera := false  ## el plano en curso es la primera vez (no se puede cortar)
var guion: GuionPanoramica
var camara_vista: Camera3D
var contemplar: Interactuable
var tg := 0.0  ## tiempo del guion (s)
var telones: Array[TelonPanoramica] = []
var cielo: TelonPanoramica
var bosque: BosquePanoramica  ## C1
var luces: MultiMeshInstance3D  ## las luces lejanas del poblado y de otros lugares (billboards aditivos que titilan)
var aullido: MeshInstance3D  ## el Aullido sobre la Catedral

var _tramo: Tramo
var _jugador: Jugador
var _interfaz: Interfaz
var _t_real := 0.0  ## s desde que empezó el plano actual
var _libre: MiradaLibre  ## la mirada de la vista libre (solo en la repetición)
var _t_salida := 0.0
var _centro := Vector3.ZERO  ## el punto de asomo en el mundo (centro de los telones)
var _base := Vector3.ZERO  ## posición del caballero al asomarse
var _cortado := false
var _fundido_hecho := false
var _construido := false
var _ocultos := {}  ## nodo → visible que tenía antes del plano
var _precarga_pedida := false
var _precarga: Array[String] = []  ## rutas pedidas en hilo al acercarse al mirador (las 5 texturas del arte)
var _texturas: Array[Resource] = []  ## las ya cargadas: se retienen para que `load()` las encuentre en la caché


func _ready() -> void:
	_tramo = get_parent() as Tramo
	name = "Panoramica"
	guion = GuionPanoramica.new()
	_copiar_exportados()

	for capa: StringName in MapaPanoramica.CAPAS:
		var t := TelonPanoramica.new(capa)
		telones.append(t)
		add_child(t)
	cielo = TelonPanoramica.new(&"cielo")
	add_child(cielo)
	contemplar = Interactuable.new()
	contemplar.name = "Contemplar"
	contemplar.texto_clave = &"t4_contemplar"
	contemplar.position = _local3(MapaSello.CONTEMPLAR)
	contemplar.interactuado.connect(func(_quien: Node3D) -> void: repetir())
	add_child(contemplar)


func _exit_tree() -> void:
	if en_curso:
		_restaurar()


## Para los guiones que cruzan el tramo probando otra cosa: sin panorámica ni «Contemplar».
func apagar() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	if contemplar:
		contemplar.activo = false


func _copiar_exportados() -> void:
	guion.t_asomado = t_asomado
	guion.t_a = t_a
	guion.t_b = t_a + t_barrido
	guion.t_c = guion.t_b + t_vuelta
	guion.t_fin = t_fin
	guion.rumbo_a = rumbo_a
	guion.rumbo_b = rumbo_b
	guion.rumbo_c = rumbo_c
	guion.cabeceo_ab = cabeceo_ab
	guion.cabeceo_c = cabeceo_c
	guion.paralaje = paralaje


func _local3(p: Vector2) -> Vector3:
	return Vector3(p.x, _tramo.altura(p), p.y)


# --- Trigger ------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if en_curso or EstadoJuego.panoramica_vista:
		return
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not j or not j.con_control():
		return
	var l := _tramo.to_local(j.global_position)
	var p := Vector2(l.x, l.z)
	_precargar(p)
	if p.distance_to(Geometry2D.get_closest_point_to_segment(p, MapaSello.PANORAMICA_A, MapaSello.PANORAMICA_B)) <= 0.5:
		_empezar(j, true)


## Cinco PNG de 4096 × 1024 cuestan ≈ 200 ms de golpe: se piden en hilo al acercarse (a menos de `distancia_precarga` m del trigger)
## y se recogen según llegan, para que al empezar el plano estén en la caché.
func _precargar(p: Vector2) -> void:
	if not _precarga_pedida:
		var cerca := p.distance_to(Geometry2D.get_closest_point_to_segment(p, MapaSello.PANORAMICA_A, MapaSello.PANORAMICA_B)) <= distancia_precarga
		if not cerca:
			return
		for t in telones:
			_precarga.append(t.ruta_textura())
		_precarga.append(TelonPanoramica.RUTA_AULLIDO)
		_precarga_pedida = true
		for ruta: String in _precarga:
			ResourceLoader.load_threaded_request(ruta)
		return
	for ruta: String in _precarga.duplicate():
		var estado := ResourceLoader.load_threaded_get_status(ruta)
		if estado == ResourceLoader.THREAD_LOAD_LOADED:
			_texturas.append(ResourceLoader.load_threaded_get(ruta))
			_precarga.erase(ruta)
		elif estado != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_precarga.erase(ruta)  # fallo o ruta desconocida: `load()` lo dirá al construir

## «Contemplar»: la repite desde que el caballero está asomado (sin el paseo); no cambia el estado.
func repetir() -> void:
	if en_curso or process_mode == Node.PROCESS_MODE_DISABLED:
		return
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if j:
		_empezar(j, false)


# --- El plano ------------------------------------------------------------------------------------------

func _empezar(j: Jugador, primera: bool) -> void:
	_jugador = j
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	en_curso = true
	es_primera = primera
	_cortado = false
	_fundido_hecho = false
	_t_real = 0.0
	_t_salida = 0.0
	contemplar.activo = false
	if primera:
		EstadoJuego.panoramica_vista = true
	j.tomar_control()
	if not j.murio.is_connected(_al_morir):
		j.murio.connect(_al_morir, CONNECT_ONE_SHOT)
	if _interfaz:
		_interfaz.menu_bloqueado = true
		_interfaz.cine().barras(true)
	_construir()
	if primera:
		tg = 0.0
		estado = Estado.PASEO
		j.guion.caminar_a(_tramo.to_global(_local3(MapaSello.ASOMO)), velocidad_paseo)
	else:
		j.orientar(Vector3(0, 0, -1))
		_entrar()
	empezada.emit()


## Construye las capas la primera vez (durante el paseo, con todo oculto).
func _construir() -> void:
	if _construido:
		return
	_construido = true
	# La cámara de vista se crea aquí y no en _ready: si entrase al árbol antes que la del juego, Godot la haría la actual.
	camara_vista = Camera3D.new()
	camara_vista.name = "CamaraVista"
	camara_vista.projection = Camera3D.PROJECTION_PERSPECTIVE
	camara_vista.fov = fov
	camara_vista.near = 0.1
	camara_vista.far = 6000.0
	var atributos := CameraAttributesPractical.new()  # sustituye a los del tutorial (desenfoque lejano a 40 m) solo en esta cámara
	atributos.dof_blur_far_enabled = desenfoque_cantidad > 0.0
	atributos.dof_blur_far_distance = desenfoque_distancia
	atributos.dof_blur_far_transition = desenfoque_transicion
	atributos.dof_blur_amount = desenfoque_cantidad
	camara_vista.attributes = atributos
	camara_vista.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # se mueve en _process, como CamaraIso
	add_child(camara_vista)
	for t in telones:
		t.construir()
	cielo.construir()
	_construir_bosque()
	_construir_luces()
	_construir_aullido()


func _process(delta: float) -> void:
	match estado:
		Estado.PASEO:
			_t_real += delta
			tg = _t_real
			var llego := _jugador.guion.en_destino()
			if (tg >= t_asomado and llego) or tg >= t_tope_paseo:
				_jugador.orientar(Vector3(0, 0, -1))
				_entrar()
		Estado.ENTRADA:
			tg += delta
			_t_real += delta
			_vigilar_corte()
			if tg >= t_a - t_corte and not _fundido_hecho:
				_fundido_hecho = true
				_fundido(1.0)
			if _fundido_hecho and tg >= t_a - t_corte * 0.5:
				if es_primera:
					estado = Estado.PLANO
				else:
					_empezar_libre()
				_mostrar(true)
				_fundido(0.0)
		Estado.PLANO:
			tg += delta
			_t_real += delta
			_poner_pose(tg)
			_vigilar_corte()
			if tg >= t_fin - t_corte:
				_salir()
		Estado.LIBRE:
			_t_real += delta
			_libre.fijar_limites(_semicampo())
			_libre.actualizar(delta, Controles.mirada())
			_poner_pose_libre()
			_vigilar_corte()
		Estado.SALIDA:
			_t_salida += delta
			if _t_salida >= t_corte * 0.5 and _fundido_hecho:
				_fundido_hecho = false
				_mostrar(false)
				_fundido(0.0)
			if _t_salida >= t_corte:
				_terminar()


## El caballero ya está en la balaustrada: la cámara del juego sube y se abre, y se prepara el corte.
func _entrar() -> void:
	estado = Estado.ENTRADA
	tg = t_asomado
	_base = _jugador.global_position
	_centro = _base + Vector3(0, altura_ojos, retroceso)
	for t in telones:
		t.global_position = _centro
	cielo.global_position = _centro
	luces.global_position = _centro
	aullido.global_position = _centro
	var cam := _jugador.camara
	if cam:
		cam.forzar_lejos(&"panoramica", true)
		cam.ajustar_zoom(zoom_abierto, t_abre)


func _vigilar_corte() -> void:
	if _cortado and estado != Estado.SALIDA:
		_salir()


func _salir() -> void:
	estado = Estado.SALIDA
	_ocultar_pista()
	_t_salida = 0.0
	_fundido_hecho = true
	_fundido(1.0)


func _fundido(opacidad: float) -> void:
	if _interfaz:
		_interfaz.fundido(opacidad, t_corte * 0.5)


func _poner_pose(t: float) -> void:
	var p := guion.pose(t)
	_colocar_camara(p["rumbo"] as float, p["cabeceo"] as float, p["lateral"] as float)


## Tercera persona cercana: la cámara rodea al caballero (`GuionPanoramica.orbita()`) y él se vuelve hacia donde se mira,
## así que siempre se le ve el cogote.
func _colocar_camara(rumbo: float, cabeceo: float, lateral: float) -> void:
	var dir := GuionPanoramica.direccion(rumbo, cabeceo)
	var base := Basis.looking_at(dir, Vector3.UP)
	var pos := GuionPanoramica.orbita(_base, rumbo, cabeceo, altura_ojos, retroceso, altura_pivote, cabeceo_c)
	camara_vista.global_transform = Transform3D(base, pos + base.x * lateral)
	if is_instance_valid(_jugador):
		_jugador.orientar(Vector3(dir.x, 0.0, dir.z))


## La vista libre: arranca donde acaba el plano (poblado, rumbo_c / cabeceo_c) y deja la pista a la vista.
func _empezar_libre() -> void:
	estado = Estado.LIBRE
	_libre = MiradaLibre.new(rumbo_c, cabeceo_c)
	_libre.vel_max_rumbo = libre_vel_rumbo
	_libre.vel_max_cabeceo = libre_vel_cabeceo
	_libre.respuesta = libre_respuesta
	_libre.cabeceo_min = libre_cabeceo_min
	_libre.cabeceo_max = libre_cabeceo_max
	_libre.paralaje = paralaje
	_libre.fijar_limites(_semicampo())
	_t_real = 0.0
	if _interfaz:
		_interfaz.mostrar_aviso(tr(&"t4_contemplar_pista"), 3600.0)  # hasta que se salga (`_ocultar_pista()`)


## Semicampo horizontal (°) de la cámara de vista con la ventana actual.
func _semicampo() -> float:
	var v := get_viewport().get_visible_rect().size
	return MiradaLibre.semicampo(fov, v.x / maxf(v.y, 1.0))


func _poner_pose_libre() -> void:
	_colocar_camara(_libre.rumbo, _libre.cabeceo, _libre.lateral())


func _ocultar_pista() -> void:
	if _interfaz and is_instance_valid(_interfaz) and _interfaz.is_inside_tree():
		_interfaz.ocultar_aviso()


## Pasa a la cámara de vista (visible = true en todo lo suyo) o vuelve a la del juego.
func _mostrar(vista: bool) -> void:
	camara_vista.current = vista
	_transparencias(not vista)
	for t in telones:
		t.visible = vista
	cielo.visible = vista
	if bosque:
		bosque.visible = vista
		luces.visible = vista
		aullido.visible = vista
	_ocultar_otros_tramos(vista)
	if vista:
		if estado == Estado.LIBRE:
			_poner_pose_libre()
		else:
			_poner_pose(tg)
	else:
		var cam := _jugador.camara if is_instance_valid(_jugador) else null
		if cam:
			cam.make_current()
			cam.saltar_a_objetivo()


## El efecto de «no tapar al caballero» es de la cámara del juego: en la de vista agujerearía el pretil.
func _transparencias(si: bool) -> void:
	if is_instance_valid(_jugador) and _jugador.camara:
		_jugador.camara.sin_transparencias = not si


## Mientras dura, los demás tramos no se ven (la perspectiva enseñaría las ruinas y la cámara de la llama).
func _ocultar_otros_tramos(ocultar: bool) -> void:
	_recortar_bajada(ocultar and estado == Estado.LIBRE)
	if ocultar:
		for n in _tramo.get_parent().get_children():
			if n is Node3D and n != _tramo and n is Tramo:
				_ocultos[n] = (n as Node3D).visible
				(n as Node3D).visible = false
		# De lo que va con el caballero se queda su luz (se le tiene que leer) y se va el viento.
		for n in _tramo.get_parent().get_children():
			if n is AcompanaCaballero and (n as AcompanaCaballero).viento:
				_ocultos[(n as AcompanaCaballero).viento] = (n as AcompanaCaballero).viento.visible
				(n as AcompanaCaballero).viento.visible = false
		# Y los árboles reales de este tramo: la perspectiva los enseñaría enormes; el bosque de la vista es C1.
		for n in _tramo.get_children():
			if n is Node3D and String(n.name).begins_with("Arboles"):
				_ocultos[n] = (n as Node3D).visible
				(n as Node3D).visible = false
	else:
		for n: Node3D in _ocultos:
			if is_instance_valid(n):
				n.visible = _ocultos[n] as bool
		_ocultos.clear()


## La vista libre quita el suelo de la bajada (el camino al oeste del mirador): así se ve el arte entero, el pueblo pesquero incluido.
func _recortar_bajada(si: bool) -> void:
	var terreno := _tramo.get_node_or_null(^"Terreno") as MeshInstance3D
	var m := terreno.material_override as ShaderMaterial if terreno else null
	if m:
		m.set_shader_parameter(&"recorte_oeste", _tramo.to_global(Vector3(libre_recorte_x, 0.0, 0.0)).x if si else -1.0e9)

func _terminar() -> void:
	_restaurar()
	if is_instance_valid(_jugador) and _jugador.murio.is_connected(_al_morir):
		_jugador.murio.disconnect(_al_morir)
	if is_instance_valid(_jugador):
		_jugador.devolver_control()
	terminada.emit()


## Deja todo como estaba: cámara del juego, barras, menú, visibilidades e interactuable.
func _restaurar() -> void:
	en_curso = false
	estado = Estado.INACTIVO
	_ocultar_pista()
	_mostrar_fuera()
	if is_instance_valid(_jugador):
		_jugador.orientar(Vector3(0, 0, -1))
	if is_instance_valid(_jugador) and _jugador.camara:
		_jugador.camara.forzar_lejos(&"panoramica", false)
		_jugador.camara.ajustar_zoom(1.0, 0.4)
	if _interfaz and is_instance_valid(_interfaz) and _interfaz.is_inside_tree():
		_interfaz.menu_bloqueado = false
		_interfaz.cine().barras(false)
		_interfaz.fundido(0.0, 0.0)
	if is_instance_valid(contemplar):
		contemplar.activo = true


func _mostrar_fuera() -> void:
	if is_instance_valid(camara_vista) and camara_vista.is_inside_tree():
		camara_vista.current = false
	for t in telones:
		t.visible = false
	cielo.visible = false
	if bosque:
		bosque.visible = false
		luces.visible = false
		aullido.visible = false
	_transparencias(true)
	_ocultar_otros_tramos(false)
	if is_instance_valid(_jugador) and _jugador.camara and _jugador.camara.is_inside_tree():
		_jugador.camara.make_current()
		_jugador.camara.saltar_a_objetivo()


## Muerte en pleno plano (solo depuración: en el tramo 4 no hay peligro): se cancela y se restaura todo.
func _al_morir() -> void:
	if en_curso:
		_restaurar()


func _input(evento: InputEvent) -> void:
	if not en_curso or es_primera or estado == Estado.SALIDA or _t_real < t_ignorar_corte:
		return
	# Solo se sale con B (o Mayús / Retroceso): saltar y atacar ya no cortan, para no salir sin querer.
	for a: StringName in [&"volver", &"rodar"]:
		if evento.is_action_pressed(a):
			_cortado = true
			get_viewport().set_input_as_handled()
			return


# --- C1: las copas del bosque que baja la ladera -------------------------------------------------------

func _construir_bosque() -> void:
	var asomo := _local3(MapaSello.ASOMO)
	bosque = BosquePanoramica.new()
	bosque.name = "CopasC1"
	bosque.visible = false
	add_child(bosque)
	bosque.position = Vector3.ZERO  # las copas están en locales del tramo (el padre de este nodo)
	bosque.construir(MapaPanoramica.copas(asomo, asomo + Vector3(0.0, altura_ojos, retroceso), copas))

# --- Luces lejanas y Aullido ---------------------------------------------------------------------------------

func _construir_luces() -> void:
	var datos := MapaPanoramica.luces()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Recursos.obtener(&"panoramica_quad_luz", _malla_luz) as QuadMesh
	mm.instance_count = datos.size()
	for i in datos.size():
		var l: Dictionary = datos[i]
		var radio := (MapaPanoramica.DISTANCIAS[l["capa"]] as float) * 0.995
		var pos := GuionPanoramica.direccion(l["rumbo"] as float, l["elevacion"] as float) * radio
		var escala := Vector3(deg_to_rad(l["ancho"] as float) * radio, deg_to_rad(l["alto"] as float) * radio, 1.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(escala), pos))
		mm.set_instance_color(i, l["color"] as Color)
		mm.set_instance_custom_data(i, Color(l["fase"] as float, l["frecuencia"] as float, 0.0, 0.0))
	luces = MultiMeshInstance3D.new()
	luces.name = "LucesLejanas"
	luces.multimesh = mm
	luces.material_override = Recursos.obtener(&"panoramica_luces_mat", _material_luces) as ShaderMaterial
	luces.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	luces.visible = false
	add_child(luces)


func _malla_luz() -> QuadMesh:
	var m := QuadMesh.new()
	m.size = Vector2.ONE
	return m


func _material_luces() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/luces_lejanas.gdshader") as Shader
	m.render_priority = 10  # sobre todos los telones
	return m


## El Aullido: la malla del sector del arte (`TelonPanoramica` de la capa `&"aullido"`, justo delante de C3) con la forma de
## `aullido.png` y el ruido que la anima.
func _construir_aullido() -> void:
	var telon := TelonPanoramica.new(&"aullido")
	telon.name = "Aullido"
	telon.construir()
	telon.material_override = Recursos.obtener(&"panoramica_aullido_mat", _material_aullido) as ShaderMaterial
	telon.visible = false
	aullido = telon
	add_child(aullido)


func _material_aullido() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/aullido.gdshader") as Shader
	m.render_priority = 5
	var ruido := FastNoiseLite.new()
	ruido.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido.frequency = 0.03
	var tex := NoiseTexture2D.new()
	tex.width = 128
	tex.height = 128
	tex.seamless = true
	tex.noise = ruido
	m.set_shader_parameter(&"ruido", tex)
	m.set_shader_parameter(&"forma", load(TelonPanoramica.RUTA_AULLIDO) as Texture2D)
	return m
