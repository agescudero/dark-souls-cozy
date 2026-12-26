extends "res://pruebas/piloto/piloto.gd"
## Base de los guiones de la medición base (tarea rendimiento-base): mide un punto y escribe una línea JSON.
## Opciones: --punto=<nombre> (sin él, todos los del guion, seguidos), --variante=<nombre>, --salida=<archivo>,
## --pasada=<n>, --segundos=<s> (ventana más corta, para probar) e --inventario=<archivo> (quién proyecta sombra en
## cada punto) y --fotos=<carpeta> (en vez de medir, fotos_sombra.gd). Las variantes de sombra, en variantes_sombra.gd. Los lanza pruebas/rendimiento/lanzar.gd.
## Sin ventana no se mide: solo comprueba que cada punto se monta.
##
## Proceso y física se cronometran con marcas propias (los monitores TIME_PROCESS y TIME_PHYSICS_PROCESS de Godot no
## dan la media y el primero incluye el dibujo):
##   proceso = de SceneTree.process_frame a RenderingServer.frame_pre_draw (_process, animaciones, diferidas, tweens);
##   física  = de SceneTree.physics_frame al tic siguiente o al proceso (_physics_process y el paso del motor).

const Sombras := preload("res://pruebas/piloto/variantes_sombra.gd")
const Fotos := preload("res://pruebas/piloto/fotos_sombra.gd")
const ASIENTO := 3.0  ## s antes de medir: cargas, sombreadores y que la pelea arranque
const TRAS_VARIANTE := 1.0  ## s
const RONDAS := 5
const VENTANA_CICLO := 2.0  ## s
const CADA_CUANTO_VARIANTE := 30  ## fotogramas entre repasos de la variante (el juego puede volver a encender algo)
const VARIANTES: Array[String] = ["base", "sin_personajes", "ocultos", "sin_animar", "sin_sombras", "media_resolucion",
		"sin_lejanos",
		"espera_proceso", "espera_fisica"]  ## las dos últimas validan las marcas
const ESPERA_VALIDACION := 3000  ## µs

var _punto := ""
var _quitados: Array[Node] = []  ## tramos sacados del árbol por «sin_lejanos»
var _variante := "base"
var _salida := ""
var _pasada := 1
var _segundos := 0.0
var _con_ventana := true
var _inventario := ""
var _paseo := 0.0  ## --paseo=<s>: en vez de medir, anda de lado a lado con la variante puesta (para --write-movie)
var _fotos := ""
var _ciclo: PackedStringArray = []  ## --ciclo=<v,v>: variantes alternadas en rondas sobre el punto ya montado

var _midiendo := false
var _t_proceso := 0
var _t_fisica := 0
var _suma_proceso := 0.0
var _suma_fisica := 0.0
var _tics := 0


func limite_s() -> float:
	return 1800.0


## Los puntos del guion: nombre → Callable que lo monta y lo mide llamando a medir().
func puntos() -> Dictionary:
	return {}


## Lo que haga falta antes de cualquier punto.
func preparar() -> void:
	pass


func guion() -> void:
	Controles.forzado = true
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--punto="):
			_punto = a.trim_prefix("--punto=")
		elif a.begins_with("--variante="):
			_variante = a.trim_prefix("--variante=")
		elif a.begins_with("--salida="):
			_salida = a.trim_prefix("--salida=")
		elif a.begins_with("--pasada="):
			_pasada = a.trim_prefix("--pasada=").to_int()
		elif a.begins_with("--segundos="):
			_segundos = a.trim_prefix("--segundos=").to_float()
		elif a.begins_with("--inventario="):
			_inventario = a.trim_prefix("--inventario=")
		elif a.begins_with("--paseo="):
			_paseo = a.trim_prefix("--paseo=").to_float()
		elif a.begins_with("--fotos="):
			_fotos = a.trim_prefix("--fotos=")
		elif a.begins_with("--ciclo="):
			_ciclo = a.trim_prefix("--ciclo=").split(",")
	_con_ventana = DisplayServer.get_name() != "headless"
	if not _con_ventana:
		_segundos = 0.5
	var todos := puntos()
	if not (VARIANTES.has(_variante) or Sombras.NOMBRES.has(_variante)) or (_punto != "" and not todos.has(_punto)):
		_comprobar(false, "medición: existen el punto «%s» y la variante «%s»" % [_punto, _variante])
		_terminar()
		return
	if _con_ventana:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		DisplayServer.window_set_size(Vector2i(1920, 1080))
		DisplayServer.window_set_position(DisplayServer.screen_get_position())
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	jugador.invulnerable_guion = true
	get_tree().process_frame.connect(_marca_proceso)
	get_tree().physics_frame.connect(_marca_fisica)
	RenderingServer.frame_pre_draw.connect(_marca_dibujo)
	await preparar()
	for nombre: String in todos:
		if _punto == "" or _punto == nombre:
			await (todos[nombre] as Callable).call()
	for t: Node in _quitados:
		t.free()
	_terminar()


## Mide el punto ya montado. «sigue_bien» dice si el montaje es el que toca; se mira antes de aplicar la variante y,
## en «base», también al acabar (con «al_final», si se da otra condición). «cada_fotograma» recibe los segundos
## medidos (para mover la cámara).
func medir(nombre: String, segundos: float, sigue_bien: Callable, al_final := Callable(), cada_fotograma := Callable()) -> void:
	await _esperar(ASIENTO if _con_ventana else 0.5)
	var bien: bool = sigue_bien.call()
	if _inventario != "":
		var f := FileAccess.open("%s_%s.json" % [_inventario, nombre], FileAccess.WRITE)
		f.store_string(JSON.stringify(Sombras.inventario(get_parent(), get_viewport().get_camera_3d()), " "))
		f.close()
	if _paseo > 0.0:
		_aplicar_variante()
		jugador.camara.forzar_nivel(CamaraIso.Zoom.CERCA)
		await _esperar(1.0)
		for accion: StringName in [&"mover_der", &"mover_izq"]:
			Input.action_press(accion)
			await _esperar(_paseo * 0.5)
			Input.action_release(accion)
		return
	if _fotos != "":
		jugador.invulnerable_guion = true
		await Fotos.hacer(nombre, get_parent(), jugador.camara, _fotos, Array(_ciclo) if not _ciclo.is_empty() else Sombras.NOMBRES + ["sin_sombras"])
		return
	if not _ciclo.is_empty():
		await _alternar(nombre, bien)
		return
	_aplicar_variante()
	await _esperar(TRAS_VARIANTE)
	var vida := jugador.vida
	var m := await _ventana(_segundos if _segundos > 0.0 else segundos, cada_fotograma)
	bien = bien and jugador.vida == vida  # herido o muerto a media medida, la escena ya no es la que toca
	if _variante == "base" and _con_ventana and _segundos <= 0.0:  # con la ventana recortada no da tiempo
		bien = bien and (al_final if al_final.is_valid() else sigue_bien).call()
	elif _variante == "base" and _con_ventana:  # ventana corta (presupuesto): vale cÃ³mo estaba o cÃ³mo debe acabar
		bien = bien and (sigue_bien.call() or (al_final.is_valid() and al_final.call()))
	if _con_ventana:
		bien = bien and DisplayServer.window_get_size() == Vector2i(1920, 1080)
	m.merge(_datos(nombre, _pasada, bien))
	print("medicion %s" % JSON.stringify(m))
	_escribir(m)
	_comprobar(bien, "medición: %s montado como toca (%s)" % [nombre, _variante])
	await _guardar_foto("%s_%s" % [nombre, _variante])


## Las variantes del ciclo, una detrás de otra en ventanas cortas y varias rondas (el orden rota): así lo que cambie la
## pelea se reparte entre todas. La primera ronda calienta (sombreadores) y no cuenta.
func _alternar(nombre: String, bien: bool) -> void:
	for ronda in RONDAS + 1:
		for i in _ciclo.size():
			_variante = _ciclo[(i + ronda) % _ciclo.size()]
			jugador.invulnerable_guion = true
			var cambios := Sombras.aplicar_reversible(_variante, get_parent(), get_viewport())
			await _esperar(0.4)
			for f in 6:  # en la integrada 0,4 s son muy pocos fotogramas
				await get_tree().process_frame
			var m := await _ventana(VENTANA_CICLO if _con_ventana else 0.1, Callable())
			Sombras.restaurar(get_viewport(), cambios)
			if ronda > 0:
				m.merge(_datos(nombre, ronda, bien))
				_escribir(m)
		print("ciclo %s: ronda %d" % [nombre, ronda])
	_comprobar(bien, "medición: %s montado como toca (ciclo)" % nombre)


func _datos(nombre: String, pasada: int, bien: bool) -> Dictionary:
	return {"punto": nombre, "variante": _variante, "pasada": pasada, "valida": bien,
			"gpu_nombre": RenderingServer.get_video_adapter_name(), "version": Engine.get_version_info()["string"],
			"depuracion": OS.is_debug_build(), "cpu_nombre": OS.get_processor_name(),
			"controlador": " ".join(OS.get_video_adapter_driver_info())}


func _ventana(segundos: float, cada_fotograma: Callable) -> Dictionary:
	await get_tree().process_frame
	await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid()
	var tiempos := PackedFloat32Array()
	var suma := {"render_cpu": 0.0, "gpu": 0.0, "draws": 0.0, "triangulos": 0.0}
	_suma_proceso = 0.0
	_suma_fisica = 0.0
	_tics = 0
	_t_proceso = 0
	_t_fisica = 0
	_midiendo = true
	var inicio_us := Time.get_ticks_usec()
	var antes := inicio_us
	while antes - inicio_us < int(segundos * 1e6):
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		suma["render_cpu"] += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		suma["gpu"] += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		suma["draws"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		suma["triangulos"] += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		if _ciclo.is_empty() and tiempos.size() % CADA_CUANTO_VARIANTE == 0:  # en el ciclo, reaplicar da tirones
			_aplicar_variante()
		if cada_fotograma.is_valid():
			cada_fotograma.call((ahora - inicio_us) / 1e6)
	_midiendo = false
	var n := tiempos.size()
	var total := 0.0
	for t: float in tiempos:
		total += t
	tiempos.sort()
	for k: String in suma:
		suma[k] /= n
	suma.merge({"ms": total / n, "p99": tiempos[mini(n - 1, int(n * 0.99))], "fotogramas": n,
			"proceso": _suma_proceso / n, "fisica": _suma_fisica / n, "fisica_tic": _suma_fisica / maxi(_tics, 1)})
	return suma


func _marca_fisica() -> void:
	var ahora := Time.get_ticks_usec()
	if _midiendo and _t_fisica > 0:  # otro tic en el mismo fotograma: cierra el anterior
		_suma_fisica += (ahora - _t_fisica) / 1000.0
		_tics += 1
	_t_fisica = ahora


func _marca_proceso() -> void:
	var ahora := Time.get_ticks_usec()
	if _midiendo and _t_fisica > 0:
		_suma_fisica += (ahora - _t_fisica) / 1000.0
		_tics += 1
	_t_fisica = 0
	_t_proceso = ahora


func _marca_dibujo() -> void:
	if _midiendo and _t_proceso > 0:
		_suma_proceso += (Time.get_ticks_usec() - _t_proceso) / 1000.0
		_t_proceso = 0


func _process(_delta: float) -> void:
	if _variante == "espera_proceso":
		_esperar_activo()


func _physics_process(_delta: float) -> void:
	if _variante == "espera_fisica":
		_esperar_activo()


func _esperar_activo() -> void:
	var fin := Time.get_ticks_usec() + ESPERA_VALIDACION
	while Time.get_ticks_usec() < fin:
		pass


func _aplicar_variante() -> void:
	jugador.invulnerable_guion = true  # las escenas lo apagan al acabar (p. ej. la entrada del mago negro)
	var escena := get_parent()
	match _variante:
		"sin_personajes", "ocultos":
			for p: Node3D in _personajes(escena):
				p.visible = false
				if _variante == "sin_personajes":
					p.process_mode = Node.PROCESS_MODE_DISABLED
		"sin_animar":
			for p: Node3D in _personajes(escena):
				for m: AnimationMixer in p.find_children("*", "AnimationMixer", true, false):
					m.active = false
		"sin_lejanos":
			_quitar_lejanos(escena)
		"media_resolucion":
			get_viewport().scaling_3d_scale = 0.5
		_:
			Sombras.aplicar(_variante, escena, get_viewport())


## Los tramos a más de DORMIR_TRAMO del caballero, fuera del árbol: el punto como si el mundo no los tuviera.
func _quitar_lejanos(escena: Node) -> void:
	var nivel := escena.get_node_or_null(^"Nivel") as NivelPorTramos
	if nivel == null or not _quitados.is_empty():
		return
	var p := Vector2(jugador.global_position.x, jugador.global_position.z)
	for t: Tramo in nivel.tramos:
		var r := Rect2(t.mapa().position + t.desplazamiento(), t.mapa().size)
		if ReglasActivacion.distancia_a_rect(p, r) > ReglasActivacion.DORMIR_TRAMO:
			_quitados.append(t)
			nivel.remove_child(t)
			print("sin_lejanos: fuera %s" % t.name)


## Caballero, enemigos y NPC (los que respiran quietos son «Figurante»).
func _personajes(raiz: Node) -> Array[Node3D]:
	var r: Array[Node3D] = []
	for n: Node in raiz.find_children("*", "CollisionObject3D", true, false):
		if n is Personaje or n is Figurante:
			r.append(n as Node3D)
	return r


func _escribir(m: Dictionary) -> void:
	if _salida == "":
		return
	var f := FileAccess.open(_salida, FileAccess.READ_WRITE) if FileAccess.file_exists(_salida) \
			else FileAccess.open(_salida, FileAccess.WRITE)
	if f == null:
		_comprobar(false, "medición: se puede escribir en %s" % _salida)
		return
	f.seek_end()
	f.store_line(JSON.stringify(m))
	f.close()


func _guardar_foto(nombre: String) -> void:
	if _capturas == "" or not _con_ventana:
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_capturas, nombre])
