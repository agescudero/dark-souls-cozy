extends Node
## Autoload «Controles»: registra el mapa de entrada (teclado + mando) por código y lee el movimiento.
## Es como un @Component singleton: Godot lo crea al arrancar y es accesible desde cualquier script
## por su nombre (Controles.movimiento()).
##
## Mando (nombres Xbox; en PlayStation: A=✕, B=◯, X=▢, LB=L1, LT=L2):
##   stick izquierdo mover · A saltar · B rodar · X o RB atacar · RT defender · R3 (pulsar stick derecho)
##   fijar enemigo · stick derecho a un lado cambiar de enemigo fijado · cruceta ← → cambiar de atuendo · cruceta ↓ guardar o sacar las
##   armas · stick derecho arriba / abajo
##   acercar / alejar la cámara · Y interactuar (si hay algo delante) o curarse · A confirmar en los paneles ·
##   Start menú de equipo · Back / Select pausa (reiniciar no está en el mando: se hace desde la pausa)
## Teclado: ← → cambiar de atuendo · ↓ guardar o sacar las armas · Re Pág / Av Pág acercan y alejan la cámara · la rueda del
##   ratón cambia de enemigo fijado si hay uno (y si no, acerca y aleja la cámara) ·
##   E interactuar · F curarse · I o Tab equipo ·
##   Esc o P pausa · R reiniciar.
## En la vista libre del mirador (`Contemplar`), `mirada()` lee el stick izquierdo / WASD y el stick derecho; B (Retroceso, Mayús) sale.

## El piloto automático (capturas de vídeo) puede imponer una dirección en coordenadas de mundo.
var forzado := false
var movimiento_forzado := Vector3.ZERO

const ZONA_MUERTA := 0.18


func _ready() -> void:
	_accion(&"mover_izq", [_tecla(KEY_A), _eje(JOY_AXIS_LEFT_X, -1.0)])
	_accion(&"mover_der", [_tecla(KEY_D), _eje(JOY_AXIS_LEFT_X, 1.0)])
	_accion(&"mover_arriba", [_tecla(KEY_W), _eje(JOY_AXIS_LEFT_Y, -1.0)])
	_accion(&"mover_abajo", [_tecla(KEY_S), _eje(JOY_AXIS_LEFT_Y, 1.0)])
	_accion(&"caminar", [_tecla(KEY_CTRL)])
	_accion(&"saltar", [_tecla(KEY_SPACE), _boton(JOY_BUTTON_A)])
	_accion(&"rodar", [_tecla(KEY_SHIFT), _boton(JOY_BUTTON_B)])
	_accion(&"atacar", [_tecla(KEY_J), _raton(MOUSE_BUTTON_LEFT), _boton(JOY_BUTTON_X),
			_boton(JOY_BUTTON_RIGHT_SHOULDER)])
	_accion(&"defender", [_tecla(KEY_K), _raton(MOUSE_BUTTON_RIGHT), _eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)], 0.4)
	_accion(&"fijar", [_tecla(KEY_Q), _raton(MOUSE_BUTTON_MIDDLE), _boton(JOY_BUTTON_RIGHT_STICK)])
	# Cambiar de enemigo fijado: solo el stick derecho a un lado (la rueda del ratón, con un enemigo fijado, va por
	# rueda_arriba / rueda_abajo). Con el stick, cada golpe a un lado cambia una vez: hay que pasar de media carrera
	# (zona muerta 0,5) y volver al centro para cambiar otra vez.
	_accion(&"fijar_izq", [_eje(JOY_AXIS_RIGHT_X, -1.0)], 0.5)
	_accion(&"fijar_der", [_eje(JOY_AXIS_RIGHT_X, 1.0)], 0.5)
	# Cambio rápido de atuendo (ver RuletaAtuendos): cruceta ← → y flechas ← → del teclado.
	_accion(&"atuendo_ant", [_tecla(KEY_LEFT), _boton(JOY_BUTTON_DPAD_LEFT)])
	_accion(&"atuendo_sig", [_tecla(KEY_RIGHT), _boton(JOY_BUTTON_DPAD_RIGHT)])
	# La rueda del ratón: con un enemigo fijado cambia de objetivo (Jugador), si no hace zoom (CamaraIso). Se lee como
	# evento: pulsar y soltar llegan a la vez.
	_accion(&"rueda_arriba", [_raton(MOUSE_BUTTON_WHEEL_UP)])
	_accion(&"rueda_abajo", [_raton(MOUSE_BUTTON_WHEEL_DOWN)])
	# Guardar o sacar las armas (a la espalda): cruceta abajo y flecha ↓, la pareja de las de cambiar de fijado.
	_accion(&"guardar_armas", [_tecla(KEY_DOWN), _boton(JOY_BUTTON_DPAD_DOWN)])
	# Zoom de la cámara (tres niveles, ver CamaraIso): como con el fijado, un golpe de stick = un paso.
	_accion(&"zoom_cerca", [_tecla(KEY_PAGEUP), _eje(JOY_AXIS_RIGHT_Y, -1.0)], 0.5)
	_accion(&"zoom_lejos", [_tecla(KEY_PAGEDOWN), _eje(JOY_AXIS_RIGHT_Y, 1.0)], 0.5)
	_accion(&"volver", [_tecla(KEY_BACKSPACE), _boton(JOY_BUTTON_B)])  # cerrar menús (círculo / B)
	# Reiniciar solo con R: en el mando se hace desde el menú de pausa (así no se reinicia sin querer).
	_accion(&"reiniciar", [_tecla(KEY_R)])
	# Pausa: Back en Xbox = Select = Share / Create en PlayStation (mismo botón físico).
	_accion(&"pausa", [_tecla(KEY_ESCAPE), _tecla(KEY_P), _boton(JOY_BUTTON_BACK)])
	# Menú de equipo: Start en Xbox = Options en PlayStation.
	_accion(&"equipo", [_tecla(KEY_I), _tecla(KEY_TAB), _boton(JOY_BUTTON_START)])
	# Interactuar (recoger, leer) y curarse comparten Y (Triángulo en PlayStation): si hay algo delante con su aviso,
	# Y interactúa y no cura (lo resuelve Interfaz). En teclado son teclas distintas: E interactúa y F cura.
	_accion(&"interactuar", [_tecla(KEY_E), _boton(JOY_BUTTON_Y)])
	_accion(&"curar", [_tecla(KEY_F), _boton(JOY_BUTTON_Y)])
	# Confirmar: solo en los paneles que pausan el juego (el pergamino). A, Espacio o Intro.
	_accion(&"confirmar", [_tecla(KEY_SPACE), _tecla(KEY_ENTER), _tecla(KEY_KP_ENTER), _boton(JOY_BUTTON_A)])


## Vector del stick o del teclado (x = derecha, y = abajo en pantalla). Longitud 0..1: el stick es analógico.
func movimiento() -> Vector2:
	var v := Input.get_vector(&"mover_izq", &"mover_der", &"mover_arriba", &"mover_abajo", ZONA_MUERTA)
	if Input.is_action_pressed(&"caminar"):
		v = v.limit_length(0.4)
	return v


## La mirada de la vista libre del mirador (`contemplar-libre`): x = derecha, y = arriba, longitud 0..1. Suma el stick
## izquierdo / WASD (`mover_*`) y el stick derecho (ejes crudos: ahí no hay jugador que cambie de fijado ni haga zoom).
func mirada() -> Vector2:
	var v := Input.get_vector(&"mover_izq", &"mover_der", &"mover_abajo", &"mover_arriba", ZONA_MUERTA)
	for dispositivo: int in Input.get_connected_joypads():
		var d := Vector2(Input.get_joy_axis(dispositivo, JOY_AXIS_RIGHT_X), -Input.get_joy_axis(dispositivo, JOY_AXIS_RIGHT_Y))
		if d.length() > ZONA_MUERTA:
			v += d
	return v.limit_length(1.0)


## El stick derecho hace dos cosas: a los lados cambia de fijado y arriba / abajo hace zoom. Un golpe en diagonal
## solo cuenta para su eje dominante: true si ahora mismo pesa más el vertical (zoom) que el horizontal (fijado).
func derecho_vertical() -> bool:
	var y := maxf(Input.get_action_raw_strength(&"zoom_cerca"), Input.get_action_raw_strength(&"zoom_lejos"))
	var x := maxf(Input.get_action_raw_strength(&"fijar_izq"), Input.get_action_raw_strength(&"fijar_der"))
	return y > x


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"reiniciar"):
		EstadoJuego.reiniciar_partida()  # reiniciar es empezar la partida de cero (esperanza incluida)
		get_tree().reload_current_scene.call_deferred()


# --- Construcción del mapa ---------------------------------------------------

func _accion(nombre: StringName, eventos: Array, zona_muerta := 0.2) -> void:
	if InputMap.has_action(nombre):
		InputMap.erase_action(nombre)
	InputMap.add_action(nombre, zona_muerta)
	for e: InputEvent in eventos:
		InputMap.action_add_event(nombre, e)


func _tecla(k: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k  # posición física: funciona igual en teclado español
	return e


func _boton(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.device = -1  # cualquier mando
	return e


func _eje(a: JoyAxis, signo: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = signo
	e.device = -1
	return e


func _raton(b: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = b
	return e
