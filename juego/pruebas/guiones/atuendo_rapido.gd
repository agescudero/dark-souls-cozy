extends "res://pruebas/piloto/piloto.gd"
## Cambio rápido de atuendo (tarea atuendo-rapido), en la demo (empieza con todo: ruleta de dos):
##   - CA5/CA6: la cruceta alterna caballero y hechicero en 0,35 s, con la señal atuendo_cambiado una vez; vida con la
##     regla única (se conserva el daño, mínimo 1, sin curarse al alternar) y maná conservado.
##   - CA7: en el aire, atacando, rodando, aturdido o sin control la pulsación se ignora.
##   - CA9: la cruceta ya no cambia de fijado; la rueda cambia de objetivo con enemigo fijado y hace zoom sin fijado.
##   - CA10: el destello es cálido (no blanco).
## El tutorial lo cubre tutorial_atuendo.

var _cambios: Array[StringName] = []
var _e1: Esqueleto
var _e2: Esqueleto


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()
	_apartar(get_parent().get_node(^"Esqueleto3") as Enemigo)
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	for n: String in ["Cripta/Quieto", "Cripta/Vigia"]:
		_apartar(get_parent().get_node(NodePath(n)) as Enemigo)
	_e1 = get_parent().get_node(^"Esqueleto") as Esqueleto
	_e2 = get_parent().get_node(^"Esqueleto2") as Esqueleto
	for e: Esqueleto in [_e1, _e2]:
		e.ataca = false
		e.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
		e.process_mode = Node.PROCESS_MODE_DISABLED
	_e1.global_position = Vector3(0.6, 0, 2.2)
	_e2.global_position = Vector3(0.6, 0, 3.8)
	jugador.global_position = Vector3(-2.6, 0, 2.2)
	jugador.reset_physics_interpolation()
	jugador.atuendo_cambiado.connect(func(id: StringName) -> void: _cambios.append(id))
	await _esperar(0.8)
	await _alternar()
	await _vida_y_mana()
	await _no_se_puede()
	await _fijado_y_rueda()
	_comprobar(CambioAtuendo.COLOR_DESTELLO.r > CambioAtuendo.COLOR_DESTELLO.b + 0.3 and CambioAtuendo.COLOR_DESTELLO.a < 0.9,
			"atuendo_rapido: el destello es cálido, nada blanco", str(CambioAtuendo.COLOR_DESTELLO))
	_terminar()


## Pulsa la acción y espera a que acabe el cambio. Devuelve cuánto duró (0 si no llegó a empezar).
func _cambiar(accion: StringName) -> float:
	await _pulsar(accion)
	var t := 0.0
	var dur := 0.0
	while t < 1.0:
		if jugador.estado == Jugador.Estado.ATUENDO:
			dur = jugador.t_estado
		elif dur > 0.0:
			break
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.1)
	return dur


func _txt_equipo(que: String) -> String:
	return "%s: %s/%s/%s" % [que, jugador.equipo.vestimenta, jugador.equipo.arma, jugador.equipo.defensa]


func _alternar() -> void:
	_comprobar(jugador.equipo.vestimenta == Equipo.CORAZA and jugador.vida == 4, "atuendo_rapido: empieza de caballero con 4/4")
	await _pulsar(&"atuendo_sig")
	await get_tree().physics_frame
	_comprobar(jugador.estado == Jugador.Estado.ATUENDO, "atuendo_rapido: la cruceta → empieza el cambio")
	await _foto("atuendo_pico")
	await _esperar(0.3)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE, "atuendo_rapido: el cambio acaba y vuelve el control")
	_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA and jugador.equipo.arma == Equipo.BASTON
			and jugador.equipo.defensa == Equipo.NADA, "atuendo_rapido: → pone el hechicero (túnica y bastón)", _txt_equipo("equipo"))
	_comprobar(jugador.vida == 3 and jugador.vida_max() == 3 and jugador._mana_max() == 3,
			"atuendo_rapido: hechicero con 3/3 y maná 3", "vida %d/%d" % [jugador.vida, jugador.vida_max()])
	_comprobar(_cambios.size() == 1 and _cambios[0] == &"hechicero", "atuendo_rapido: atuendo_cambiado emitida una vez", str(_cambios))
	var dur := await _cambiar(&"atuendo_ant")
	_comprobar(jugador.equipo.vestimenta == Equipo.CORAZA and jugador.equipo.arma == Equipo.ESPADA
			and jugador.equipo.defensa == Equipo.ESCUDO, "atuendo_rapido: ← con dos atuendos vuelve al caballero", _txt_equipo("equipo"))
	_comprobar(absf(dur - CambioAtuendo.DURACION) < 0.05, "atuendo_rapido: el cambio dura 0,35 s", "%.3f s" % dur)
	_comprobar(_cambios.size() == 2 and _cambios[1] == &"caballero", "atuendo_rapido: segunda señal, caballero", str(_cambios))
	# Durante el cambio no se ataca
	await _pulsar(&"atuendo_sig")
	await get_tree().physics_frame
	await _pulsar(&"atacar")
	_comprobar(jugador.estado == Jugador.Estado.ATUENDO, "atuendo_rapido: durante el cambio no se ataca", str(jugador.estado))
	await _esperar(0.5)
	await _cambiar(&"atuendo_sig")  # ← vuelve a caballero (a hechicero y de nuevo)
	_comprobar(jugador.equipo.vestimenta == Equipo.CORAZA, "atuendo_rapido: con dos, → de hechicero vuelve al caballero", _txt_equipo("equipo"))


func _vida_y_mana() -> void:
	jugador.vida = 3  # caballero 3/4: daño 1
	await _cambiar(&"atuendo_sig")
	_comprobar(jugador.vida == 2 and jugador.vida_max() == 3, "atuendo_rapido: 3/4 → 2/3 (se conserva el daño)", "%d/%d" % [jugador.vida, jugador.vida_max()])
	await _cambiar(&"atuendo_ant")
	_comprobar(jugador.vida == 3 and jugador.vida_max() == 4, "atuendo_rapido: 2/3 → 3/4", "%d/%d" % [jugador.vida, jugador.vida_max()])
	jugador.vida = 1  # daño 3
	await _cambiar(&"atuendo_sig")
	_comprobar(jugador.vida == 1, "atuendo_rapido: 1/4 → 1/3 (nunca baja de 1)", "%d" % jugador.vida)
	await _cambiar(&"atuendo_ant")
	_comprobar(jugador.vida == 1, "atuendo_rapido: alternar no cura: 1/4 → 1/3 → 1/4", "%d" % jugador.vida)
	jugador.vida = 4
	jugador.mana = 1
	await _cambiar(&"atuendo_sig")
	_comprobar(jugador.mana == 1, "atuendo_rapido: el maná se conserva al ponerse la túnica", "%d" % jugador.mana)
	await _cambiar(&"atuendo_ant")
	await _cambiar(&"atuendo_sig")
	_comprobar(jugador.mana <= 2, "atuendo_rapido: cambiar de ropa no recarga maná", "%d" % jugador.mana)
	await _cambiar(&"atuendo_ant")
	jugador.vida = 4


## Cada caso: la pulsación se ignora (sin estado ATUENDO, sin señal, mismo equipo).
func _ignorada(que: String) -> void:
	var antes := _cambios.size()
	var equipo_antes := jugador.equipo.vestimenta
	await _pulsar(&"atuendo_sig")
	await get_tree().physics_frame
	var empezo := jugador.estado == Jugador.Estado.ATUENDO
	await _esperar(0.5)
	_comprobar(not empezo and _cambios.size() == antes and jugador.equipo.vestimenta == equipo_antes,
			"atuendo_rapido: %s: la pulsación se ignora" % que, "estado %d, señales %d→%d" % [jugador.estado, antes, _cambios.size()])


func _no_se_puede() -> void:
	# En el aire
	await _pulsar(&"saltar")
	await _esperar(0.12)
	_comprobar(not jugador.is_on_floor(), "atuendo_rapido: (preparación) está en el aire")
	var antes := _cambios.size()
	await _pulsar(&"atuendo_sig")
	_comprobar(jugador.estado != Jugador.Estado.ATUENDO and _cambios.size() == antes, "atuendo_rapido: en el aire, se ignora")
	await _esperar(1.0)
	# Atacando
	Input.action_press(&"atacar")
	await get_tree().physics_frame
	Input.action_release(&"atacar")
	await _esperar(0.08)
	_comprobar(jugador.estado == Jugador.Estado.ATAQUE, "atuendo_rapido: (preparación) está atacando", str(jugador.estado))
	antes = _cambios.size()
	await _pulsar(&"atuendo_sig")
	_comprobar(jugador.estado != Jugador.Estado.ATUENDO and _cambios.size() == antes, "atuendo_rapido: atacando, se ignora")
	await _esperar(1.0)
	# Rodando
	await _pulsar(&"rodar")
	await _esperar(0.1)
	_comprobar(jugador.estado == Jugador.Estado.RODAR, "atuendo_rapido: (preparación) está rodando", str(jugador.estado))
	antes = _cambios.size()
	await _pulsar(&"atuendo_sig")
	_comprobar(jugador.estado != Jugador.Estado.ATUENDO and _cambios.size() == antes, "atuendo_rapido: rodando, se ignora")
	await _esperar(1.0)
	# Aturdido
	jugador.aturdir(jugador.global_position + Vector3(1, 0, 0), 1.0)
	await _esperar(0.1)
	_comprobar(jugador.estado == Jugador.Estado.ATURDIDO, "atuendo_rapido: (preparación) está aturdido", str(jugador.estado))
	antes = _cambios.size()
	await _pulsar(&"atuendo_sig")
	_comprobar(jugador.estado == Jugador.Estado.ATURDIDO and _cambios.size() == antes, "atuendo_rapido: aturdido, se ignora")
	await _esperar(1.5)
	# Sin control (cinemática)
	jugador._cambiar(Jugador.Estado.GUION)
	await _ignorada("sin control (cinemática)")
	jugador.devolver_control()
	await _esperar(0.5)
	_comprobar(jugador.equipo.vestimenta == Equipo.CORAZA and _cambios.size() == antes, "atuendo_rapido: tras ignorar todo, sigue de caballero", _txt_equipo("equipo"))


func _rueda(abajo: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_DOWN if abajo else MOUSE_BUTTON_WHEEL_UP
	ev.pressed = true
	Input.parse_input_event(ev)
	var suelta := ev.duplicate() as InputEventMouseButton
	suelta.pressed = false
	Input.parse_input_event(suelta)
	await get_tree().process_frame
	await get_tree().process_frame


func _fijado_y_rueda() -> void:
	for a: StringName in [&"rueda_arriba", &"rueda_abajo", &"atuendo_sig", &"atuendo_ant", &"fijar_izq", &"fijar_der"]:
		_restaurar_eventos(a)
	await _esperar(0.2)
	jugador.global_position = Vector3(-2.6, 0, 3.0)
	await _esperar(0.3)
	await _pulsar(&"fijar")
	await _esperar(0.3)
	var f1 := jugador.fijado
	_comprobar(f1 != null, "atuendo_rapido: (preparación) hay un enemigo fijado")
	# La cruceta → cambia de atuendo y NO de fijado
	await _boton_mando(JOY_BUTTON_DPAD_RIGHT)
	await _esperar(0.6)
	_comprobar(jugador.fijado == f1, "atuendo_rapido: la cruceta ya no cambia de fijado")
	_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA, "atuendo_rapido: la cruceta → cambió de atuendo con un enemigo fijado", _txt_equipo("equipo"))
	await _boton_mando(JOY_BUTTON_DPAD_LEFT)
	await _esperar(0.6)
	# La rueda cambia de objetivo y no hace zoom
	var cam := jugador.camara
	var nivel := cam.nivel
	await _rueda(true)
	var tras_abajo := jugador.fijado
	var zoom_abajo := cam.nivel
	await _rueda(false)
	var tras_arriba := jugador.fijado
	_comprobar(tras_abajo != f1 or tras_arriba != f1 or tras_abajo != tras_arriba,
			"atuendo_rapido: con enemigo fijado, la rueda cambia de objetivo", "%s / %s" % [tras_abajo, tras_arriba])
	_comprobar(zoom_abajo == nivel and cam.nivel == nivel, "atuendo_rapido: con enemigo fijado, la rueda no hace zoom", "%d → %d → %d" % [nivel, zoom_abajo, cam.nivel])
	# Sin fijado, la rueda hace zoom
	await _pulsar(&"fijar")
	await _esperar(0.2)
	_comprobar(jugador.fijado == null, "atuendo_rapido: (preparación) sin enemigo fijado")
	nivel = cam.nivel
	await _rueda(nivel != CamaraIso.Zoom.LEJOS)
	_comprobar(cam.nivel != nivel, "atuendo_rapido: sin fijado, la rueda hace zoom", "%d → %d" % [nivel, cam.nivel])
