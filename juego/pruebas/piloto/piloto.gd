extends Node
## Piloto automático: juega la demo sin nadie a los mandos para las pruebas de juego, vídeos y capturas.
## No vive en la escena del juego: lo añade el autoload Arranque solo si se lanza con  -- --piloto
## (opciones: --guion=<nombre>, por defecto «recorrido»; --capturas=<carpeta> para guardar fotos).
##
## Cada guion es un archivo de pruebas/guiones/<nombre>.gd que extiende esta clase e implementa guion().
## Aquí están las utilidades comunes: moverse, saltar, atacar, pulsar botones, comprobar y terminar.
## La batería (pruebas/ejecutar.gd) lanza un proceso por guion y lee las líneas «✓ / ✗ / RESULTADO».

var jugador: Jugador

var _capturas := ""
var _n := 0

## Resultados de las comprobaciones (estáticos: sobreviven a recargar la escena en el guion «reinicio»).
static var _bien := 0
static var _fallos: Array[String] = []
static var _nombre_guion := "recorrido"
static var _vigilando := false
static var _terminado := false  ## el guion ya acabó: el cierre puede tardar más (en tiempo simulado) que el límite

var _eventos_reales := {}  ## acción → eventos de teclado y mando que tenía antes de que el piloto los quitara
var sorteo_de_escena := {}  ## Enemigo → si la escena lo traía con el sorteo de esperanza encendido (ver _arrancar)


func _ready() -> void:
	jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	# Con el piloto a los mandos se ignoran teclado y mando reales: la ventana del juego coge el foco y
	# cualquier tecla pulsada en el PC (p. ej. R = reiniciar) estropearía la grabación.
	for accion: StringName in InputMap.get_actions():
		if not String(accion).begins_with("ui_"):
			_eventos_reales[accion] = InputMap.action_get_events(accion)
			InputMap.action_erase_events(accion)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--guion="):
			_nombre_guion = a.trim_prefix("--guion=")
		if a.begins_with("--capturas="):
			_capturas = a.trim_prefix("--capturas=")
			DirAccess.make_dir_recursive_absolute(_capturas)
	if not _vigilando:
		# Seguro contra cuelgues: si un guion no termina en 4 minutos, falla y cierra (la batería no se queda
		# esperando). Una sola vez por proceso (el guion «reinicio» recarga la escena y este nodo con ella).
		_vigilando = true
		get_tree().create_timer(limite_s(), true, false, true).timeout.connect(_tiempo_agotado.bind(get_tree()))
	_colocar(inicio())
	_arrancar.call_deferred()


## Apaga el sorteo de esperanza de los enemigos (con azar, los guiones serían intermitentes: matan esqueletos y algunos
## afirman cuánta esperanza hay) y lanza el guion. «sorteo_de_escena» guarda cómo lo tenía cada enemigo la escena.
func _arrancar() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		sorteo_de_escena[e] = e.suelta_esperanza
		e.suelta_esperanza = false
	# El gesto del primer fuego (0,9 s) alargaría los guiones que disparan: solo lo ven t4_cristal_pila y la prueba del gesto, que lo ponen a falso.
	EstadoJuego.primer_fuego_visto = true
	guion()


## Enciende el sorteo de esperanza (los guiones que lo prueban): en todos los enemigos que la escena lo traía encendido.
func _encender_sorteo() -> void:
	for e: Enemigo in sorteo_de_escena:
		if is_instance_valid(e) and sorteo_de_escena[e]:
			e.suelta_esperanza = true


## Segundos tras los que el guion se da por colgado (un recorrido largo pide más).
func limite_s() -> float:
	return 240.0


## Dónde empieza el caballero en este guion. Por defecto, la entrada de las ruinas (la sala original, donde
## empezaba antes de crear la zona de inicio): los guiones de combate y movimiento se escribieron desde ahí.
func inicio() -> Vector3:
	return Vector3(0, 0, 3)


## Pone al caballero en un punto (y la cámara con él).
func _colocar(p: Vector3) -> void:
	jugador.global_position = p
	jugador.punto_seguro = p
	jugador.reset_physics_interpolation()
	if jugador.camara:
		jugador.camara.saltar_a_objetivo()


## Lo implementa cada guion.
func guion() -> void:
	_comprobar(false, "el guion «%s» implementa guion()" % _nombre_guion)
	_terminar()


static func _tiempo_agotado(arbol: SceneTree) -> void:
	if _terminado:
		return
	_fallos.append("el guion terminó a tiempo")
	print("  ✗ el guion terminó a tiempo (se pasó del límite)")
	print("RESULTADO %s: %d bien, %d fallos" % [_nombre_guion, _bien, _fallos.size()])
	arbol.quit(1)


## Anota una comprobación: «✓ que» o «✗ que (detalle)». La batería de pruebas (pruebas/ejecutar.gd) lee estas líneas.
func _comprobar(condicion: bool, que: String, detalle := "") -> void:
	if condicion:
		_bien += 1
		print("  ✓ %s" % que)
	else:
		_fallos.append(que)
		print("  ✗ %s%s" % [que, (" (%s)" % detalle) if detalle != "" else ""])


## Fin del guion: resumen y salida con código 1 si algo falló (así lo detecta la batería).
func _terminar() -> void:
	_terminado = true
	Controles.forzado = false
	print("RESULTADO %s: %d bien, %d fallos" % [_nombre_guion, _bien, _fallos.size()])
	Sonidos.salir(1 if not _fallos.is_empty() else 0)


func _esperar(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout


func _mover(dir: Vector3) -> void:
	dir.y = 0.0
	Controles.movimiento_forzado = dir.limit_length(1.0)


func _ir_a(p: Vector3, tolerancia := 0.15, limite := 5.0) -> void:
	var t := 0.0
	while t < limite:
		var d := p - jugador.global_position
		d.y = 0.0
		if d.length() < tolerancia:
			break
		_mover(d.normalized() * clampf(d.length() * 2.0, 0.25, 1.0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


## Corre hacia p y salta cuando le quedan menos de «despegue» m (carrerilla); termina al aterrizar.
func _saltar_a(p: Vector3, despegue := 99.0) -> void:
	var t := 0.0
	var saltado := false
	while t < 4.0:
		var d := p - jugador.global_position
		d.y = 0.0
		_mover(d.normalized() if d.length() > 0.1 else Vector3.ZERO)
		var listo := d.length() < despegue
		if not saltado and listo and jugador.is_on_floor():
			Input.action_press(&"saltar")
			saltado = true
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_release(&"saltar")
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if saltado and t > 0.25 and jugador.is_on_floor():
			break
	await _ir_a(p, 0.2, 1.0)


func _atacar_hacia(p: Vector3, golpes: int) -> void:
	var d := p - jugador.global_position
	d.y = 0.0
	_mover(d.normalized() * 0.2)
	for i in golpes:
		Input.action_press(&"atacar")
		await get_tree().physics_frame
		Input.action_release(&"atacar")
		_mover(Vector3.ZERO)
		await _esperar(0.3)


func _rodar_hacia(dir: Vector3) -> void:
	_mover(dir)
	await get_tree().physics_frame
	Input.action_press(&"rodar")
	await get_tree().physics_frame
	Input.action_release(&"rodar")
	await _esperar(0.9)
	_mover(Vector3.ZERO)


func _foto(nombre: String) -> void:
	if _capturas == "":
		return
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [_capturas, _n, nombre])


func _estado_esq(e: Esqueleto, que: String) -> void:
	print("  %s: esqueleto %s, sin guardia %.2f s, dist %.2f, ángulo %.0f°" % [que, Enemigo.Estado.keys()[e.estado],
			e._t_sin_guardia, e.global_position.distance_to(jugador.global_position),
			rad_to_deg(acos(clampf((jugador.global_position - e.global_position).normalized().dot(e.frente_visual()), -1, 1)))])


## Corre en una dirección desde «sitio» y devuelve la velocidad horizontal media de la última parte (m/s).
func _medir_velocidad(sitio: Vector3, dir: Vector3, guardia: bool, foto := false) -> float:
	jugador.global_position = sitio
	jugador.velocity = Vector3.ZERO
	jugador.reset_physics_interpolation()
	await _esperar(0.3)
	if guardia:
		Input.action_press(&"defender")
	_mover(dir)
	await _esperar(0.35)  # acelerar
	var suma := 0.0
	var n := 0
	for i in 8:
		await get_tree().physics_frame
		suma += Vector2(jugador.velocity.x, jugador.velocity.z).length()
		n += 1
	if foto:
		await _foto("paso_lateral")
	_mover(Vector3.ZERO)
	Input.action_release(&"defender")
	await _esperar(0.3)
	return suma / n


func _boton_mando(b: JoyButton) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await get_tree().process_frame


func _tecla(k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await get_tree().process_frame


## Quita el sigilo a todos los enemigos (tarea sigilo): alerta para siempre, como antes de la tarea. Para los guiones
## que colocan enemigos a mano y no prueban la detección (si no, sus golpes serían furtivos, de doble daño).
func _quitar_sigilo() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		(n as Enemigo).vigilancia.desactivar()


## Saca a un enemigo de la prueba: lo desactiva y lo esconde.
func _apartar(e: Enemigo) -> void:
	e.process_mode = Node.PROCESS_MODE_DISABLED
	e.visible = false
	e.collision_layer = 0
	e.remove_from_group(&"enemigos")
	e.remove_from_group(&"fijables")


func _pulsar(accion: StringName) -> void:
	Input.action_press(accion)
	await get_tree().physics_frame
	Input.action_release(accion)
	await get_tree().physics_frame


## Espera a que el esqueleto llegue al fotograma «f» de su tajo (la preparación va de 0 a 5, el impacto en 9).
## Si ya está a mitad de un tajo pasado ese fotograma, espera al siguiente tajo (antes se daba por bueno el que
## ya iba tarde y el parry fallaba de vez en cuando).
func _esperar_ataque(e: Esqueleto, f: float, limite := 8.0) -> void:
	var t := 0.0
	while t < limite and e.fotograma_ataque() >= f:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	while t < limite and e.fotograma_ataque() < f:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


func _mirar_a(p: Vector3) -> void:
	var d := p - jugador.global_position
	d.y = 0.0
	_mover(d.normalized() * 0.12)
	await _esperar(0.12)
	_mover(Vector3.ZERO)
	await _esperar(0.15)


# --- Guion «equipo»: menú, reglas de equipo, maná y bola de fuego --------------------------------

func _eq(que: String) -> void:
	var e: Equipo = jugador.equipo
	print("equipo: %s -> [%s | %s | %s] vida %d/%d maná %d estado %s" % [que, e.vestimenta, e.arma, e.defensa,
			jugador.vida, jugador.vida_max(), jugador.mana, Jugador.Estado.keys()[jugador.estado]])


func _destructibles() -> int:
	var n := 0
	for c: Node in get_tree().get_nodes_in_group(&"destructibles"):
		if not c.is_queued_for_deletion():
			n += 1
	return n


func _pulsar_sin_esperar(k: Key) -> void:
	for pulsada: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.pressed = pulsada
		Input.parse_input_event(e)


## Devuelve a una acción sus teclas y botones reales (los que registró Controles), para probar el mapeo de verdad.
func _restaurar_eventos(accion: StringName) -> void:
	for ev: InputEvent in _eventos_reales.get(accion, []):
		InputMap.action_add_event(accion, ev)


## Saca las armas si están guardadas (tarea guardar-armas: en las zonas pobladas, aldea y sala del trono, se guardan
## solas al entrar o al aparecer dentro). Los guiones que pelean allí la llaman tras colocar al caballero.
func _sacar_armas() -> void:
	await get_tree().physics_frame
	if jugador.funda.guardadas():
		await _pulsar(&"guardar_armas")
		await _esperar(EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.05)


## Anda hacia p solo mientras el caballero tenga el control: se para en cuanto una secuencia se lo quita.
func _andar_hasta_perder_control(p: Vector3, limite := 5.0) -> void:
	var t := 0.0
	while t < limite and jugador.con_control():
		var d := p - jugador.global_position
		d.y = 0.0
		if d.length() < 0.15:
			break
		_mover(d.normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


# --- Sin saltos (solo-lo-que-se-ve) ---------------------------------------------------------------
var _vistos_dormidos: Array[String] = []  ## lo que se ha visto dormido o abaratado estando en pantalla
var _seguidos: Dictionary = {}  ## qué → fotogramas seguidos fallando (uno solo es el salto de un teletransporte)
var _fotogramas_mirados := 0


## Desde ahora, en cada fotograma: ningún tramo del suelo que se ve está dormido y ningún personaje en pantalla va
## quieto ni a saltos. Se cierra con _comprobar_sin_saltos().
func _vigilar_saltos() -> void:
	get_tree().process_frame.connect(_mirar_saltos)


func _mirar_saltos() -> void:
	var vista := get_viewport()
	var camara := vista.get_camera_3d() as CamaraIso
	var nivel := get_parent().get_node_or_null(^"Nivel")
	if camara == null or nivel == null:
		return
	_fotogramas_mirados += 1
	var mal: Array[String] = []
	var tramos := nivel as NivelPorTramos
	if tramos:
		var tam := vista.get_visible_rect().size
		var suelo := Plane(Vector3.UP, jugador.global_position.y)
		for i in 5:
			for j in 5:
				var s := tam * Vector2(i, j) / 4.0
				var p: Variant = suelo.intersects_ray(camara.project_ray_origin(s), camara.project_ray_normal(s))
				if p == null:
					continue
				var q := Vector2((p as Vector3).x, (p as Vector3).z)
				for t: Tramo in tramos.tramos:
					if t.mapa().has_point(q - t.desplazamiento()) \
							and (not t.visible or not t.can_process()):
						mal.append("tramo %s dormido a la vista" % t.name)
	for n: Node in get_tree().get_nodes_in_group(&"personajes"):
		var p := n as Personaje
		if p != jugador and p.is_visible_in_tree() and p.anim and p.en_pantalla() \
				and p.ritmo != ReglasActivacion.Ritmo.COMPLETO:
			mal.append("%s a ritmo reducido en pantalla" % p.name)
	for que: String in _seguidos.keys():
		if not que in mal:
			_seguidos.erase(que)
	for que in mal:
		_seguidos[que] = int(_seguidos.get(que, 0)) + 1
		if _seguidos[que] == 3 and not que in _vistos_dormidos:
			_vistos_dormidos.append(que)


func _comprobar_sin_saltos(guion_: String) -> void:
	get_tree().process_frame.disconnect(_mirar_saltos)
	_comprobar(_fotogramas_mirados > 100 and _vistos_dormidos.is_empty(), "%s: nada dormido ni a saltos a la vista" % guion_,
			"%d fotogramas; %s" % [_fotogramas_mirados, ", ".join(_vistos_dormidos)])
