extends "res://pruebas/piloto/piloto.gd"
## La pantalla de carga de verdad (tarea menu-inicio). Menú → tutorial (parpadeo, campanada, fundido, «Cargando...», la
## barra y el nivel construido tramo a tramo, que queda como cargado de golpe), menú → «Avanzar», y menú → demo →
## «Reiniciar»; acaba cerrando a media carga. El guion se cuelga de la raíz para sobrevivir a los cambios de escena.

const MENU := "res://escenas/menu_inicio.tscn"

var _sonidos: Array[StringName] = []
var _pasos: Array[float] = []
var _t_pulsar := 0
var _t_negro := -1
var _motivo := ""  ## qué se ha procesado, movido o sonado durante la carga («» = nada)
var _donde := Vector3.INF
var _cargando := false
var _foto_hecha := false


## Las lecturas en segundo plano van por el reloj del PC y aquí los fotogramas corren sueltos: en tiempo simulado
## el guion «dura» mucho más de lo que tarda.
func limite_s() -> float:
	return 3000.0


func guion() -> void:
	await _esperar(0.5)
	var de_golpe := _huella()
	var alturas_de_golpe := _alturas()
	var escena := get_tree().current_scene
	var raiz := get_tree().root
	escena.remove_child(self)
	raiz.add_child(self)
	Transicion.real = true
	Sonidos.reproducido.connect(func(e: StringName) -> void:
		_sonidos.append(e)
		var s := get_tree().current_scene
		if _cargando and e != &"empezar_partida" and s and s.process_mode == Node.PROCESS_MODE_DISABLED:
			_motivo = "suena %s durante la carga" % e)
	Transicion.negro_completo.connect(func() -> void:
		_t_negro = Recursos.ahora_ms()
		_cargando = true)
	Transicion.terminada.connect(func() -> void: _cargando = false)
	Transicion.paso.connect(_al_paso)

	# --- Menú → Tutorial -------------------------------------------------------------------------
	EstadoJuego.reiniciar_partida()  # el despertar solo sale una vez por partida
	var menu := await _ir_al_menu()
	var boton := menu.get_node(^"Caja/Tutorial") as Button
	var demo := menu.get_node(^"Caja/Demo") as Button
	_sonidos.clear()
	_t_pulsar = Recursos.ahora_ms()
	_pulsar_accion(&"ui_accept")  # Intro / A con el foco en «Tutorial»
	await get_tree().process_frame
	await get_tree().process_frame
	_comprobar(_sonidos.has(&"empezar_partida"), "carga: al elegir suena «empezar_partida» al momento")
	_comprobar(Transicion.activa, "carga: al elegir empieza la transición")
	var brillo := 0.0
	for i in 12:
		await get_tree().process_frame
		brillo = maxf(brillo, boton.modulate.r)
	_comprobar(brillo > 1.3, "carga: el botón elegido destella", "modulate %.2f" % brillo)
	await _foto("menu_parpadeo")
	demo.pressed.emit()  # una segunda elección no cuenta
	await _esperar(0.4)
	_comprobar(demo.modulate.a < 0.05, "carga: los demás botones se desvanecen", "alfa %.2f" % demo.modulate.a)
	await Transicion.terminada
	var hasta_negro := (_t_negro - _t_pulsar) / 1000.0
	_comprobar(hasta_negro >= 1.0 and hasta_negro <= 2.0, "carga: negro entre 1 y 2 s después de pulsar", "%.2f s" % hasta_negro)
	_comprobar(_sonidos.count(&"empezar_partida") == 1, "carga: la campanada suena una sola vez")
	_comprobar(get_tree().current_scene.scene_file_path == "res://escenas/tutorial.tscn", "carga: se llega al tutorial (la segunda elección no cuenta)")
	_comprobar(_distintos().size() >= NivelTutorial.TRAMOS + 1, "carga: la barra pasa por la lectura y por cada tramo", str(_distintos()))
	_comprobar(_creciente() and not _pasos.is_empty() and is_equal_approx(_pasos[-1], 1.0), "carga: la barra no retrocede y acaba al 100 %", str(_pasos))
	_comprobar(_motivo == "", "carga: durante la carga la escena está parada, el caballero quieto y el nivel callado", _motivo)
	var nivel := get_tree().current_scene.get_node(^"Nivel") as NivelTutorial
	_comprobar(nivel.tramos.size() == NivelTutorial.TRAMOS and nivel.tramos.all(func(t: Tramo) -> bool: return t.is_inside_tree()),
			"carga: los %d tramos están montados (NivelTutorial.TRAMOS)" % NivelTutorial.TRAMOS)
	var por_partes := _huella()
	_comprobar(por_partes == de_golpe, "carga: el nivel por partes queda igual que cargado de golpe", "%s / %s" % [por_partes, de_golpe])
	_comprobar_alturas(alturas_de_golpe)
	jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	await _esperar(1.0)
	_comprobar(not jugador.con_control() and (get_tree().current_scene.get_node(^"Interfaz") as Interfaz).cine().barras_puestas(),
			"carga: el despertar arranca (sin control y con barras de cine)")
	_comprobar(get_tree().current_scene.process_mode == Node.PROCESS_MODE_INHERIT
			and (get_tree().current_scene.get_node(^"Interfaz")).process_mode == Node.PROCESS_MODE_ALWAYS,
			"carga: al acabar la escena se procesa y la interfaz sigue activa en pausa")

	# --- Menú → Avanzar ---------------------------------------------------------------------------
	menu = await _ir_al_menu()
	(menu.get_node(^"Caja/Avanzar") as Button).pressed.emit()
	_pasos.clear()
	(menu.get_node(^"Avances/AvanceSala") as Button).pressed.emit()
	await Transicion.terminada
	await _esperar(0.6)
	jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	var local := Vector2(jugador.global_position.x - MapaSello.DESPLAZAMIENTO.x, jugador.global_position.z - MapaSello.DESPLAZAMIENTO.z)
	_comprobar(local.distance_to(MapaSello.AVANCE_SALA) < 0.6 and EstadoJuego.avance == &"", "carga: «Avanzar» se aplica con el nivel entero", "en %s" % local)

	# --- Menú → Demo → Reiniciar ------------------------------------------------------------------
	menu = await _ir_al_menu()
	_pasos.clear()
	(menu.get_node(^"Caja/Demo") as Button).pressed.emit()
	await Transicion.terminada
	_comprobar(get_tree().current_scene.scene_file_path == "res://escenas/demo.tscn" and _creciente() and is_equal_approx(_pasos[-1], 1.0),
			"carga: la demo carga con la barra hasta el 100 %")
	await _esperar(0.3)
	var antes := get_tree().current_scene.get_instance_id()
	EstadoJuego.sumar_oro(7)
	get_tree().paused = true
	_sonidos.clear()
	_pulsar_sin_esperar(KEY_F12)  # sin efecto: comprueba que la pausa no estorba
	Transicion.reiniciar()
	_comprobar(Transicion.activa, "carga: «Reiniciar» pasa por la pantalla de carga")
	await Transicion.negro_completo
	_pulsar_accion(&"pausa")  # pulsaciones durante la carga: se descartan
	_pulsar_accion(&"equipo")
	_pulsar_accion(&"reiniciar")
	await Transicion.terminada
	await _esperar(0.5)
	_comprobar(get_tree().current_scene.get_instance_id() != antes, "carga: «Reiniciar» recarga la escena")
	_comprobar(EstadoJuego.oro == 0 and not get_tree().paused, "carga: tras reiniciar, partida a cero y sin pausa (las pulsaciones de la carga no cuentan)",
			"oro %d, pausa %s" % [EstadoJuego.oro, get_tree().paused])
	_comprobar(not Transicion.activa and not get_tree().root.has_node(^"PantallaCarga"), "carga: la pantalla de carga se quita")
	_comprobar(not _sonidos.has(&"empezar_partida"), "carga: «Reiniciar» no toca la campanada")

	# --- Cerrar la ventana a media carga (entre tramos) -------------------------------------------
	menu = await _ir_al_menu()
	_pasos.clear()
	(menu.get_node(^"Caja/Tutorial") as Button).pressed.emit()
	while _pasos.is_empty() or _pasos[-1] < 0.45:
		await get_tree().process_frame
	# Como al cerrar la ventana (no Sonidos.salir): cualquier ERROR o fuga de este cierre lo caza la batería.
	_terminado = true
	print("RESULTADO %s: %d bien, %d fallos" % [_nombre_guion, _bien, _fallos.size()])
	# La campanada aún suena: se corta y se da un respiro al hilo de audio, que no es lo que se prueba.
	Sonidos.callar()
	await get_tree().process_frame
	OS.delay_msec(300)
	get_tree().quit(1 if not _fallos.is_empty() else 0)


func _ir_al_menu() -> Control:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU)
	await get_tree().scene_changed
	await get_tree().process_frame
	return get_tree().current_scene as Control


func _pulsar_accion(accion: StringName) -> void:
	for pulsada: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = accion
		e.pressed = pulsada
		Input.parse_input_event(e)


func _al_paso(progreso: float) -> void:
	_pasos.append(progreso)
	var escena := get_tree().current_scene
	var raiz := get_tree().root
	if escena == null or escena.scene_file_path != "res://escenas/tutorial.tscn":
		return
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if j == null:
		return
	if _donde == Vector3.INF:
		_donde = j.global_position
	var mal := ""
	if j.can_process() or (escena.get_node(^"Interfaz")).can_process():
		mal = "se procesa"
	elif not j.global_position.is_equal_approx(_donde):
		mal = "el caballero se ha movido de %s a %s" % [_donde, j.global_position]
	for n: Node in escena.find_children("*", "AudioStreamPlayer3D", true, false):
		var a := n as AudioStreamPlayer3D
		if a.playing and a.can_process():  # parado, ni siquiera llega a arrancar
			mal = "suena %s" % a.get_path()
	if mal != "" and _motivo == "":
		_motivo = mal
	if progreso > 0.6 and not _foto_hecha:
		_foto_hecha = true
		_foto("cargando")


## Lo que no cambia al jugar, por tramo: choques y enemigos.
func _huella() -> Array[String]:
	var r: Array[String] = []
	var nivel := get_tree().current_scene.get_node(^"Nivel") as NivelTutorial
	for t: Tramo in nivel.tramos:
		var enemigos := get_tree().get_nodes_in_group(&"enemigos").filter(func(e: Node) -> bool: return t.is_ancestor_of(e)).size()
		r.append("%s: %d choques, %d enemigos" % [t.name, t.find_children("*", "CollisionShape3D", true, false).size(), enemigos])
	return r


## Nadie queda hundido ni en el aire por haberse montado con la escena parada (error-jefe: el mago negro acababa 10 m
## bajo su sala, porque el suelo aún no estaba en la física).
func _comprobar_alturas(de_golpe: Dictionary) -> void:
	var por_partes := _alturas()
	var mal: Array[String] = []
	for ruta: String in de_golpe:
		var antes: Array = de_golpe[ruta]
		var ahora: Array = por_partes.get(ruta, [])
		var igual := antes.size() == ahora.size()
		for i: int in antes.size() if igual else 0:
			igual = igual and absf((ahora[i] as float) - (antes[i] as float)) <= 0.5
		if not igual:
			mal.append("%s: %s (de golpe %s)" % [ruta, ahora, antes])
	_comprobar(mal.is_empty(), "carga: por partes, todos los personajes quedan a la misma altura que de golpe", str(mal))
	var mago := get_tree().current_scene.get_node_or_null(^"Nivel/Tramo3/Combate/MagoNegro") as Node3D
	_comprobar(mago != null and absf(mago.global_position.y - MapaCamara.ALTURA_CAMARA) < 0.5,
			"carga: desde el menú, el mago negro está en el suelo de su cámara", "y = %s" % (mago.global_position.y if mago else "sin mago"))


## Las alturas de cada personaje, por su ruta. Los nombres automáticos («@Node3D@1477») cambian de una carga a otra: se
## igualan, y quienes comparten ruta se comparan ordenados.
func _alturas() -> Dictionary:
	var r := {}
	var escena := get_tree().current_scene
	var automatico := RegEx.create_from_string("@[^/]*")
	for n: Node in get_tree().get_nodes_in_group(&"personajes"):
		if n is Node3D and not n is Jugador and escena.is_ancestor_of(n):
			var ruta := automatico.sub(str(escena.get_path_to(n)), "*", true)
			if not r.has(ruta):
				r[ruta] = []
			(r[ruta] as Array).append((n as Node3D).global_position.y)
	for alturas: Array in r.values():
		alturas.sort()
	return r


func _distintos() -> Array[float]:
	var r: Array[float] = []
	for p in _pasos:
		if r.is_empty() or p > r[-1] + 0.001:
			r.append(p)
	return r


func _creciente() -> bool:
	for i in range(1, _pasos.size()):
		if _pasos[i] < _pasos[i - 1] - 0.0001:
			return false
	return true
