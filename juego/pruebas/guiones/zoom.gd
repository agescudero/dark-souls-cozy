extends "res://pruebas/piloto/piloto.gd"
## Zoom de la cámara (tarea «zoom»): tres niveles (cerca · normal · lejos) con el stick derecho arriba / abajo.
## Se prueba con el mapeo real (eventos de eje del stick, como un mando de verdad): transición suave, extremos, un
## paso por golpe, eje dominante frente al cambio de fijado, que no cambie el combate, pausa y menú, que el caballero
## siga andando hacia donde apunta el stick, muerte y reinicio. Fotos de los tres niveles en la zona de inicio y en
## la sala del trono.
## La escena se recarga al final (reiniciar) y el guion sigue en la instancia nueva (_fase es estático).

const T_TRANSICION := 0.8  ## s en que la cámara tiene que haber llegado al encuadre del nivel
const RUINAS := Vector3(0, 0, 3)
const INICIO := Vector3(0, 0, 13)
const SALA := Vector3(8.6, 0, -0.6)

static var _fase := 0

var cam: CamaraIso


## Empieza en la zona de inicio (tranquila): en las ruinas los esqueletos lo matarían mientras se prueba el zoom.
func inicio() -> Vector3:
	return INICIO


func guion() -> void:
	cam = jugador.camara
	for a: StringName in [&"zoom_cerca", &"zoom_lejos", &"fijar_izq", &"fijar_der", &"rueda_arriba", &"rueda_abajo", &"equipo"]:
		_restaurar_eventos(a)
	if _fase == 1:
		await _esperar(0.3)
		_comprobar(cam.nivel == CamaraIso.Zoom.NORMAL and absf(cam.size - cam.tamano) < 0.01,
				"zoom: reiniciar vuelve al encuadre normal", "nivel %d, %.2f m" % [cam.nivel, cam.size])
		_terminar()
		return
	await _esperar(0.5)
	await _niveles()
	await _eje_dominante()
	await _sin_ventaja()
	await _pausa_y_menu()
	await _direccion()
	await _fotos()
	await _muerte()
	# Reiniciar recarga la escena: el guion sigue en la instancia nueva (fase 1)
	_fase = 1
	get_tree().reload_current_scene.call_deferred()


## Inclina el stick derecho (x a la derecha, y hacia abajo; como un mando de verdad).
func _stick(x: float, y: float) -> void:
	for par: Array in [[JOY_AXIS_RIGHT_X, x], [JOY_AXIS_RIGHT_Y, y]]:
		var e := InputEventJoypadMotion.new()
		e.axis = par[0]
		e.axis_value = par[1]
		Input.parse_input_event(e)
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().process_frame


## Un golpe de stick: inclinar, esperar «s» y volver al centro.
func _golpe(x: float, y: float, s := 0.1) -> void:
	await _stick(x, y)
	await _esperar(s)
	await _stick(0.0, 0.0)


func _llega(n: CamaraIso.Zoom) -> bool:
	var meta := cam.encuadre(n)
	return absf(cam.size - meta.x) < 0.05 and absf(cam.inclinacion_actual - meta.y) < 0.5 \
			and absf(-cam.rotation_degrees.x - meta.y) < 0.5


## CA2 (llega en < 0,8 s y sin saltos), CA3 (extremos) y CA4 (mantener = un solo paso).
func _niveles() -> void:
	_comprobar(cam.nivel == CamaraIso.Zoom.NORMAL and _llega(CamaraIso.Zoom.NORMAL),
			"zoom: empieza en el encuadre normal", "%.2f m, %.1f°" % [cam.size, cam.inclinacion_actual])
	for paso: Array in [[-1.0, CamaraIso.Zoom.CERCA, "acercar"], [1.0, CamaraIso.Zoom.NORMAL, "volver al normal"],
			[1.0, CamaraIso.Zoom.LEJOS, "alejar"], [-1.0, CamaraIso.Zoom.NORMAL, "volver al normal"]]:
		var desde := cam.size
		var recorrido := absf(cam.encuadre(paso[1]).x - desde)
		var salto := 0.0
		var t := 0.0
		await _stick(0.0, paso[0])  # y mantenido 1 s: tiene que dar un solo paso
		var antes := cam.size
		var avance := absf(cam.size - desde) / recorrido  # 2-3 fotogramas después de inclinar: a medio camino
		while t < T_TRANSICION:
			await get_tree().process_frame
			t += get_process_delta_time()
			salto = maxf(salto, absf(cam.size - antes))
			antes = cam.size
		_comprobar(cam.nivel == paso[1] and _llega(paso[1]),
				"zoom: %s deja la cámara en su encuadre en menos de %.1f s" % [paso[2], T_TRANSICION],
				"nivel %d, %.2f m, %.1f°" % [cam.nivel, cam.size, cam.inclinacion_actual])
		_comprobar(avance < 0.6 and salto <= 0.4 * recorrido, "zoom: %s es una transición suave" % paso[2],
				"al empezar %d %%, salto máximo %.2f m de %.2f" % [roundi(avance * 100), salto, recorrido])
		await _esperar(0.3)
		_comprobar(cam.nivel == paso[1], "zoom: mantener el stick no encadena pasos (%s)" % paso[2], "nivel %d" % cam.nivel)
		await _stick(0.0, 0.0)
	# Extremos: de «cerca» no se acerca más y de «lejos» no se aleja más
	await _golpe(0.0, -1.0)
	await _golpe(0.0, -1.0)
	_comprobar(cam.nivel == CamaraIso.Zoom.CERCA, "zoom: en «cerca», acercar no hace nada", "nivel %d" % cam.nivel)
	await _golpe(0.0, 1.0)
	await _golpe(0.0, 1.0)
	await _golpe(0.0, 1.0)
	_comprobar(cam.nivel == CamaraIso.Zoom.LEJOS, "zoom: en «lejos», alejar no hace nada", "nivel %d" % cam.nivel)
	await _golpe(0.0, -1.0)
	# Teclado: Re Pág / Av Pág y la rueda del ratón, un paso cada uno (la rueda, en medio: un doble paso se notaría)
	await _tecla(KEY_PAGEUP)
	var con_tecla := cam.nivel
	var rueda := InputEventMouseButton.new()
	rueda.button_index = MOUSE_BUTTON_WHEEL_DOWN
	rueda.pressed = true
	Input.parse_input_event(rueda)
	var suelta := rueda.duplicate() as InputEventMouseButton
	suelta.pressed = false
	Input.parse_input_event(suelta)
	await get_tree().process_frame
	await get_tree().process_frame
	var con_rueda := cam.nivel
	await _tecla(KEY_PAGEDOWN)
	_comprobar(con_tecla == CamaraIso.Zoom.CERCA and con_rueda == CamaraIso.Zoom.NORMAL
			and cam.nivel == CamaraIso.Zoom.LEJOS,
			"zoom: Re Pág acerca, y la rueda y Av Pág alejan un paso cada uno",
			"%d → %d → %d" % [con_tecla, con_rueda, cam.nivel])
	await _tecla(KEY_PAGEUP)
	await _esperar(T_TRANSICION)


## CA5: un golpe en diagonal solo cuenta para su eje dominante.
func _eje_dominante() -> void:
	# Los esqueletos de las ruinas se quedan quietos (siguen en el grupo «enemigos» para poder fijarlos)
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		e.process_mode = Node.PROCESS_MODE_DISABLED
	_colocar(RUINAS)
	await _esperar(0.4)
	# Fijar no es lo que se prueba aquí: se fija directamente al más cercano.
	jugador.fijado = jugador.fijador.mas_cercano()
	await _esperar(0.1)
	var primero := jugador.fijado
	_comprobar(primero != null, "zoom: hay un esqueleto fijado para probar el stick derecho")
	if primero == null:
		return
	var cambio := false
	for x: float in [0.9, -0.9]:
		var antes := jugador.fijado
		await _golpe(x, -0.6)  # más horizontal que vertical
		cambio = cambio or jugador.fijado != antes
	_comprobar(cambio and cam.nivel == CamaraIso.Zoom.NORMAL,
			"zoom: el golpe en diagonal más horizontal cambia de fijado y no hace zoom",
			"cambió el fijado: %s, nivel %d" % [cambio, cam.nivel])
	var fijado := jugador.fijado
	await _golpe(0.6, -0.9)  # más vertical que horizontal
	_comprobar(jugador.fijado == fijado and cam.nivel == CamaraIso.Zoom.CERCA,
			"zoom: el golpe en diagonal más vertical hace zoom y no cambia de fijado",
			"mismo fijado: %s, nivel %d" % [jugador.fijado == fijado, cam.nivel])
	jugador.fijado = null
	await _golpe(0.0, 1.0)
	await _esperar(T_TRANSICION)


## CA6: alejar la vista no da más alcance para refijar.
func _sin_ventaja() -> void:
	var normal := jugador.fijador.radio_refijar()
	await _golpe(0.0, 1.0)
	await _esperar(T_TRANSICION)
	var lejos := jugador.fijador.radio_refijar()
	_comprobar(cam.nivel == CamaraIso.Zoom.LEJOS and is_equal_approx(lejos, normal),
			"zoom: en «lejos» el radio para refijar es el del normal", "%.2f m frente a %.2f" % [lejos, normal])
	await _golpe(0.0, -1.0)
	await _esperar(T_TRANSICION)


## CA7: en pausa y con el menú de equipo abierto el zoom no responde (ni queda un paso pendiente al salir).
func _pausa_y_menu() -> void:
	get_tree().paused = true
	await _golpe(0.0, -1.0)
	get_tree().paused = false
	await _esperar(0.2)
	_comprobar(cam.nivel == CamaraIso.Zoom.NORMAL, "zoom: en pausa no cambia", "nivel %d" % cam.nivel)
	await _tecla(KEY_I)
	var abierto := get_tree().paused
	await _golpe(0.0, 1.0)
	await _tecla(KEY_I)
	await _esperar(0.2)
	_comprobar(abierto and not get_tree().paused and cam.nivel == CamaraIso.Zoom.NORMAL,
			"zoom: con el menú de equipo abierto no cambia", "menú abierto: %s, nivel %d" % [abierto, cam.nivel])


## CA9: con la cámara inclinada, el caballero anda hacia donde apunta el stick (misma dirección en los tres).
func _direccion() -> void:
	var dirs: Array[Vector3] = []
	for n: CamaraIso.Zoom in [CamaraIso.Zoom.CERCA, CamaraIso.Zoom.NORMAL, CamaraIso.Zoom.LEJOS]:
		cam.nivel = n
		_colocar(INICIO)
		await _esperar(T_TRANSICION)
		var desde := jugador.global_position
		Input.action_press(&"mover_arriba", 0.6)
		Input.action_press(&"mover_der", 0.6)
		await _esperar(0.5)
		Input.action_release(&"mover_arriba")
		Input.action_release(&"mover_der")
		var d := jugador.global_position - desde
		d.y = 0.0
		dirs.append(d.normalized())
	var peor := maxf(rad_to_deg(dirs[0].angle_to(dirs[1])), rad_to_deg(dirs[2].angle_to(dirs[1])))
	_comprobar(dirs[1].length() > 0.5 and peor < 3.0,
			"zoom: el caballero anda hacia la misma dirección con los tres encuadres", "diferencia %.1f°" % peor)
	cam.nivel = CamaraIso.Zoom.NORMAL


## CA10: fotos de los tres niveles en la zona de inicio y en la sala del trono.
func _fotos() -> void:
	for sitio: Array in [[INICIO, "inicio"], [SALA, "sala"]]:
		for n: Array in [[CamaraIso.Zoom.CERCA, "cerca"], [CamaraIso.Zoom.NORMAL, "normal"],
				[CamaraIso.Zoom.LEJOS, "lejos"]]:
			cam.nivel = n[0]
			_colocar(sitio[0])
			await _esperar(1.2)
			var en_pantalla := cam.get_viewport().get_visible_rect().has_point(
					cam.unproject_position(jugador.global_position + Vector3.UP * 0.5))
			_comprobar(en_pantalla, "zoom: el caballero se ve en «%s» (%s)" % [n[1], sitio[1]])
			await _foto("%s_%s" % [sitio[1], n[1]])
	cam.nivel = CamaraIso.Zoom.NORMAL


## CA8: morir y reaparecer conserva el nivel de zoom.
func _muerte() -> void:
	_colocar(INICIO)
	await _golpe(0.0, 1.0)
	jugador._morir()
	await _esperar(4.5)
	_comprobar(cam.nivel == CamaraIso.Zoom.LEJOS and jugador.vida == jugador.vida_max(),
			"zoom: morir y reaparecer conserva el nivel", "nivel %d, vida %d" % [cam.nivel, jugador.vida])
