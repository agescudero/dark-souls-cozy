extends "res://pruebas/piloto/piloto.gd"
## Ajustes: menú de pausa con eventos de teclado, salto de foco al morir el fijado, foco al caer y machacar parry.


func guion() -> void:
	Controles.forzado = true
	# El piloto borró los eventos: se restauran los de teclado necesarios para probar el menú de verdad.
	for par: Array in [[&"pausa", KEY_P], [&"atacar", KEY_J], [&"saltar", KEY_SPACE]]:
		var ev := InputEventKey.new()
		ev.physical_keycode = par[1]
		InputMap.action_add_event(par[0], ev)
	var abajo := InputEventKey.new()
	abajo.physical_keycode = KEY_DOWN
	InputMap.action_add_event(&"ui_down", abajo)
	_apartar(get_parent().get_node(^"Esqueleto3") as Enemigo)
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	var e1 := get_parent().get_node(^"Esqueleto") as Esqueleto
	var e2 := get_parent().get_node(^"Esqueleto2") as Esqueleto
	e1.ataca = false
	e2.ataca = false
	await _esperar(0.5)
	# 1. Pausa: P abre; bajar hasta «Salir» y P de nuevo reanuda (no sale)
	await _tecla(KEY_P)
	var foco := get_viewport().gui_get_focus_owner()
	print("ajustes: P -> pausado %s, foco en %s" % [get_tree().paused, (foco as Button).text if foco else "-"])
	_comprobar(get_tree().paused and foco != null and (foco as Button).text == "Continuar", "ajustes: P pausa con el foco en Continuar")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_DOWN)
	foco = get_viewport().gui_get_focus_owner()
	await _foto("pausa_salir")
	await _tecla(KEY_P)
	print("ajustes: con el foco en %s, P -> pausado %s" % [(foco as Button).text if foco else "-", get_tree().paused])
	_comprobar(not get_tree().paused, "ajustes: P desde «Salir» reanuda (no sale)")
	# 2. Atacar (J) elige la opción: «Continuar» reanuda y el caballero no ataca
	await _esperar(0.3)
	await _tecla(KEY_P)
	await _tecla(KEY_J)
	await _esperar(0.1)
	print("ajustes: J sobre Continuar -> pausado %s, caballero %s" % [get_tree().paused, Jugador.Estado.keys()[jugador.estado]])
	_comprobar(not get_tree().paused and jugador.estado == Jugador.Estado.LIBRE, "ajustes: atacar elige Continuar sin atacar")
	# 3. Saltar (Espacio) también elige
	await _tecla(KEY_P)
	await _tecla(KEY_SPACE)
	await _esperar(0.1)
	print("ajustes: Espacio sobre Continuar -> pausado %s, en el suelo %s" % [get_tree().paused, jugador.is_on_floor()])
	_comprobar(not get_tree().paused and jugador.is_on_floor(), "ajustes: saltar elige Continuar sin saltar")
	# 4. Foco: fijar a e1, matarlo; el foco salta a e2 si está a menos de la mitad del campo visual
	await _pulsar(&"fijar")
	await _esperar(0.2)
	var fijado_antes := jugador.fijado
	var otro := e2 if fijado_antes == e1 else e1
	var d := otro.global_position.distance_to(jugador.global_position)
	fijado_antes.recibir_golpe(Golpe.new(fijado_antes.global_position - fijado_antes.frente_visual(), 1.0, 9))  # por la espalda: sin escudo
	await _esperar(0.1)
	print("ajustes: muere %s; el otro está a %.2f m (radio %.2f) -> nuevo foco: %s" % [fijado_antes.name, d,
			jugador.fijador.radio_refijar(), jugador.fijado.name if jugador.fijado else "ninguno"])
	_comprobar(jugador.fijado == otro, "ajustes: al morir el fijado, el foco salta al otro cercano")
	await _foto("refijado")
	# 5. Machacar atacar con la guardia alzada: nunca ataca, y el tajo enemigo que llega en medio solo se
	#    bloquea (el segundo toque desactiva el parry 0,75 s, y cada toque más reinicia la cuenta). Antes la ventana
	#    se reabría cada 0,8 s y el golpe acababa cayendo en una: parry y combo entero.
	Input.action_press(&"defender")
	await _esperar(0.3)
	var fallos: Array[int] = [0]  # avisos de parry_fallido (un Array: la lambda no puede reasignar locales)
	jugador.parry_fallido.connect(func() -> void: fallos[0] += 1)
	var abierta := 0.0
	var total := 0.0
	var ataco := false
	while total < 3.2:
		if fmod(total, 0.1) < get_physics_process_delta_time():
			Input.action_press(&"atacar")
		else:
			Input.action_release(&"atacar")
		if jugador._t_parry > 0.0:
			abierta += get_physics_process_delta_time()
		ataco = ataco or jugador.estado == jugador.Estado.ATAQUE
		await get_tree().physics_frame
		total += get_physics_process_delta_time()
	var tajo := Golpe.new(jugador.global_position + jugador.frente_visual())
	tajo.cuerpo_a_cuerpo = true
	tajo.atacante = otro
	var res := jugador.recibir_golpe(tajo)
	Input.action_release(&"atacar")
	print("ajustes: machacando atacar 10 veces/s con la guardia: ventana abierta el %.0f %%, atacó %s, el tajo -> %s"
			% [100.0 * abierta / total, ataco, res])
	_comprobar(not ataco, "ajustes: con la guardia alzada, machacar atacar nunca ataca")
	_comprobar(abierta / total < 0.15, "ajustes: machacar atacar desactiva el parry",
			"ventana abierta el %.0f %%" % (100.0 * abierta / total))
	_comprobar(res == Golpe.BLOQUEADO, "ajustes: machacando, el tajo enemigo solo se bloquea (sin parry)", str(res))
	_comprobar(fallos[0] <= 1, "ajustes: machacando, el aviso de parry fallido no suena en cada pulsación",
			"%d avisos" % fallos[0])
	# Parry fallido (tarea revisa-parry): un toque solo y la ventana (0,3 s) se agota en vacío: un aviso, y el parry
	# queda desactivado 0,75 s. A los 0,6 s del cierre aún solo se bloquea; pasados los 0,75 s, un toque a tiempo
	# vuelve a hacer parry (antes eran 2 s y se perdía también el tajo siguiente).
	await _esperar(1.0)  # que pase la desactivación del machaque
	fallos[0] = 0
	Input.action_press(&"atacar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"atacar")
	var abrio := jugador._t_parry > 0.0
	await _esperar(0.35)  # la ventana se cierra a los 0,3 s del toque
	_comprobar(abrio and fallos[0] == 1, "ajustes: un toque fuera de tiempo avisa una vez del parry fallido",
			"ventana abierta %s, %d avisos" % [abrio, fallos[0]])
	# Sin pulsar, un tajo cubierto se bloquea siempre: lo que se mide es que un toque «a tiempo» no haga parry.
	await _esperar(0.55)  # ≈ 0,6 s desde que se cerró la ventana
	var res_pronto := await _toque_y_tajo(tajo)
	_comprobar(res_pronto == Golpe.BLOQUEADO, "ajustes: 0,6 s después del fallo el parry sigue desactivado",
			str(res_pronto))
	# Ese toque, con el parry desactivado, reinicia la cuenta: 0,6 s después (1,2 s desde el fallo) aún no hay parry.
	await _esperar(0.6)
	var res_reinicio := await _toque_y_tajo(tajo)
	_comprobar(res_reinicio == Golpe.BLOQUEADO, "ajustes: pulsar con el parry desactivado reinicia la cuenta",
			str(res_reinicio))
	await _esperar(0.9)  # 0,9 s sin pulsar: la desactivación (0,75 s) ya pasó
	var res2 := await _toque_y_tajo(tajo)
	_comprobar(res2 == Golpe.PARRY, "ajustes: 0,9 s sin pulsar tras el fallo, un solo toque a tiempo vuelve a hacer parry",
			str(res2))
	_comprobar(fallos[0] == 1, "ajustes: el parry con éxito no avisa de fallo", "%d avisos" % fallos[0])
	# El contraataque del parry es un solo tajo: seguir machacando no encadena el combo.
	var max_golpe := 0
	for i in 60:
		if i % 6 == 0:
			Input.action_press(&"atacar")
		elif i % 6 == 1:
			Input.action_release(&"atacar")
		if jugador.estado == jugador.Estado.ATAQUE:
			max_golpe = maxi(max_golpe, jugador._golpe)
		await get_tree().physics_frame
	Input.action_release(&"atacar")
	Input.action_release(&"defender")
	_comprobar(max_golpe == 3, "ajustes: tras el parry, un único contraataque (no sigue el combo)",
			"llegó al golpe %d del combo" % (max_golpe + 1))
	await _esperar(1.0)
	# 6. Al caer el caballero se quita el foco
	if not jugador.fijado:
		await _pulsar(&"fijar")
	await _esperar(0.2)
	var habia := jugador.fijado != null
	jugador.vida = 1
	jugador._t_gracia = 0.0
	jugador.recibir_golpe(Golpe.new(jugador.global_position - jugador.frente_visual()))
	await _esperar(0.3)
	print("ajustes: fijado antes de caer %s; tras caer: %s" % [habia, jugador.fijado])
	_comprobar(habia and jugador.fijado == null, "ajustes: al caer el caballero se suelta el foco")
	await _esperar(3.5)
	Controles.forzado = false
	_terminar()


## Un toque de atacar (dos fotogramas de física, con la guardia alzada) y, justo después, el tajo cubierto.
func _toque_y_tajo(tajo: Golpe) -> StringName:
	Input.action_press(&"atacar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"atacar")
	return jugador.recibir_golpe(tajo)
