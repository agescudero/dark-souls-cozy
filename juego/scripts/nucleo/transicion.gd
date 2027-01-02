extends Node
## Autoload «Transicion»: cambiar de escena con fundido a negro, «Cargando...» y barra (tarea menu-inicio). Lo usan el
## menú de inicio y «Reiniciar». Sobrevive al cambio de escena.
##
## La lectura de recursos va en segundo plano. La construcción del nivel no puede (toca el árbol), así que un nivel por
## tramos (NivelPorTramos) se construye de tramo en tramo, uno por fotograma: la escena entra sin sus tramos y parada
## (nadie cae, ninguna cinemática avanza) y arranca cuando están todos. Entre tramo y tramo la barra avanza.
##
## Con el piloto, «Reiniciar» y el menú cambian de escena de golpe, como siempre (la batería no se alarga), salvo que
## el guion ponga «real» a true.

const RETARDO_MENU := 0.4  ## s de parpadeo antes de empezar a fundir
const FUNDIDO_MENU := 1.2  ## s hasta el negro
const FUNDIDO_REINICIAR := 0.4
const FUNDIDO_ENTRADA := 0.5  ## s desde negro, con la escena ya en marcha
const MINIMO_CARGANDO := 0.6  ## s que como poco se ve «Cargando...»
const IGNORAR_AL_ENTRAR := 0.2  ## s sin botones para el caballero al aparecer

signal negro_completo  ## la pantalla está en negro (aún no se ha cargado nada)
signal paso(progreso: float)  ## la barra avanza
signal terminada  ## la pantalla de carga se ha quitado

var real := true  ## falso con el piloto: cambios de escena directos
var activa := false
var pantalla: PantallaCarga

# Lo que aún no está en el árbol: si se cierra a media carga, hay que borrarlo a mano.
var _escena: Node
var _tramos: Array[Tramo] = []  ## los que se montan antes de jugar
var _leyendo := ""  ## ruta que se está leyendo en segundo plano


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	real = not "--piloto" in OS.get_cmdline_user_args()


func _exit_tree() -> void:
	# Cerrar con la lectura a medias deja errores de carga: se espera a que acabe.
	if _leyendo != "":
		ResourceLoader.load_threaded_get(_leyendo)
		_leyendo = ""
	_tramos.clear()
	if is_instance_valid(_escena) and _escena.get_parent() == null:
		_escena.free()


## Del menú a la partida: espera al parpadeo, funde y carga «ruta».
func empezar(ruta: String) -> void:
	if activa:
		return
	if not real:
		get_tree().change_scene_to_file.call_deferred(ruta)
		return
	_cambiar(ruta, RETARDO_MENU, FUNDIDO_MENU, false)


## «Reiniciar» (pausa o R): la partida a cero y la escena otra vez. En el menú de inicio, sin pantalla de carga.
func reiniciar() -> void:
	if activa:
		return
	var actual := get_tree().current_scene
	if not real or actual == null or actual is MenuInicio:
		EstadoJuego.reiniciar_partida()
		# Aplazado: recargar en mitad del manejo de la pulsación saca del árbol a quien la está atendiendo.
		get_tree().paused = false
		get_tree().reload_current_scene.call_deferred()
		return
	actual.process_mode = Node.PROCESS_MODE_DISABLED
	_parar_siempre_activos(actual)
	get_tree().paused = false
	_cambiar(actual.scene_file_path, 0.0, FUNDIDO_REINICIAR, true)


func _cambiar(ruta: String, retardo: float, fundido: float, a_cero: bool) -> void:
	activa = true
	pantalla = PantallaCarga.new()
	get_tree().root.add_child(pantalla)
	if retardo > 0.0:
		await _esperar(retardo)
	await pantalla.fundir(1.0, fundido)
	pantalla.mostrar_carga()
	var desde := Recursos.ahora_ms()
	negro_completo.emit()
	await _dibujar()
	if a_cero:
		EstadoJuego.reiniciar_partida()
	var escena := await _leer(ruta)
	if escena == null:
		return
	_escena = escena.instantiate()
	var nivel := _nivel_por_tramos(_escena)
	_tramos.clear()
	if nivel:
		_tramos.assign(nivel.separar_tramos())
	_avanzar(1.0, 0, _tramos.size())
	await _dibujar()
	_escena.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().change_scene_to_node(_escena)
	await get_tree().scene_changed
	var parados := _parar_siempre_activos(_escena)
	for i in _tramos.size():
		if _cerrando():
			return
		nivel.anadir_tramo(_tramos[i])
		await get_tree().process_frame  # lo aplazado del tramo (los ambientes en bucle) ya está creado
		if _cerrando():
			return
		_avanzar(1.0, i + 1, _tramos.size())
		await _dibujar()
	if _cerrando():
		return
	var falta := MINIMO_CARGANDO - (Recursos.ahora_ms() - desde) / 1000.0
	if falta > 0.0:
		await _esperar(falta)
	_escena.process_mode = Node.PROCESS_MODE_INHERIT
	for n: Node in parados:
		n.process_mode = Node.PROCESS_MODE_ALWAYS
	if nivel:
		nivel.completar()
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if jugador:
		jugador.ignorar_entrada(IGNORAR_AL_ENTRAR)
	_escena = null
	_tramos.clear()
	await pantalla.fundir(0.0, FUNDIDO_ENTRADA)
	pantalla.queue_free()
	pantalla = null
	activa = false
	terminada.emit()


## La escena leída en segundo plano, moviendo la barra; null (con error) si no se puede.
func _leer(ruta: String) -> PackedScene:
	if ResourceLoader.load_threaded_request(ruta) == OK:
		_leyendo = ruta
		var avance: Array = []
		while ResourceLoader.load_threaded_get_status(ruta, avance) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_avanzar(avance[0] as float if not avance.is_empty() else 0.0, 0, _tramos_de(ruta))
			await get_tree().process_frame
		if _leyendo == "":
			return null  # se está cerrando: ya la recogió _exit_tree
		var escena := ResourceLoader.load_threaded_get(ruta) as PackedScene
		_leyendo = ""
		if escena:
			return escena
	push_error("Transicion: no se puede cargar %s" % ruta)
	pantalla.queue_free()
	pantalla = null
	activa = false
	return null


## Cuántos tramos se montarán, para que la lectura solo llene su parte de la barra (antes de instanciar la escena no se
## puede preguntar al nivel; si luego son más, la barra espera en vez de retroceder).
func _tramos_de(ruta: String) -> int:
	if not ruta.ends_with("/tutorial.tscn"):
		return 0
	return 1 if EstadoJuego.carga_gradual else NivelTutorial.TRAMOS


func _avanzar(lectura: float, hechos: int, total: int) -> void:
	pantalla.poner(maxf(pantalla.progreso(), ReglasCarga.progreso(lectura, hechos, total)))
	paso.emit(pantalla.progreso())


## Dos fotogramas: entre ellos el motor dibuja lo que haya cambiado antes de que lo siguiente lo congele.
func _dibujar() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _esperar(segundos: float) -> void:
	var t := create_tween()
	t.tween_interval(segundos)
	await t.finished


func _cerrando() -> bool:
	return Sonidos.saliendo() or not is_instance_valid(_escena)


func _nivel_por_tramos(escena: Node) -> NivelPorTramos:
	for n: Node in escena.get_children():
		if n is NivelPorTramos:
			return n as NivelPorTramos
	return null


## Los hijos que se procesan siempre (la interfaz, para la pausa) se saltarían el parón de la escena. Devuelve los que
## ha parado.
func _parar_siempre_activos(escena: Node) -> Array[Node]:
	var parados: Array[Node] = []
	for n: Node in escena.get_children():
		if n.process_mode == Node.PROCESS_MODE_ALWAYS:
			n.process_mode = Node.PROCESS_MODE_DISABLED
			parados.append(n)
	return parados
