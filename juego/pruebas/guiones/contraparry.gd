extends "res://pruebas/piloto/piloto.gd"
## Contraparry (tarea mejora-esqueletos): el esqueleto con escudo hace parry a los espadazos de frente mientras prepara
## su tajo; el caballero queda aturdido 1 s y le entra el tajo.
##   - CA1: machacar atacar de frente acaba en parry: el espadazo no le hiere, el caballero queda aturdido (con
##     estrellas) y su tajo le quita 1.
##   - CA2: aturdido 1,0 s; atacar, rodar, saltar, defender y moverse no hacen nada, y al acabar no sale nada del búfer.
##   - CA3: por la espalda, en plena preparación, le hiere y le corta el ataque.
##   - CA4: tras su impacto (recuperación) le entra de frente.
##   - CA5: la estocada en carrera en la ventana le rompe la guardia y no aturde al caballero.
##   - CA6: el ataque en caída (imbloqueable) en la ventana le quita 2.
##   - CA8: sin escudo no hay parry.
##   - CA9: al empezar a atacar brilla el canto del escudo sin sonido (el «tin» se quitó: tarea parry-esqueleto);
##     suenan parry_esqueleto y aturdido.
##   - CA10: la pausa congela el aturdimiento; morir aturdido y reaparecer no deja estrellas ni el estado colgado.

var _sonidos: Array[StringName] = []
var _brillo_visto := false


func guion() -> void:
	Controles.forzado = true
	for n: NodePath in [^"Esqueleto2", ^"Esqueleto3", ^"Arquero"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	Sonidos.reproducido.connect(func(ev: StringName) -> void: _sonidos.append(ev))
	_comprobar(not e._canto_escudo.is_empty(), "contraparry: el esqueleto con escudo tiene un canto de escudo que brilla",
			"%d mallas" % e._canto_escudo.size())
	await _machacar(e)
	await _aturdido_a_mano(e)
	await _golpes_en_ventana(e)
	await _pausa_y_muerte()
	Controles.forzado = false
	_terminar()


# --- CA1 y CA9: machacar de frente ----------------------------------------------------------------------------

func _machacar(e: Esqueleto) -> void:
	var t := 0.0
	while e.estado != Enemigo.Estado.ACECHO and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _ir_a(e.global_position + (jugador.global_position - e.global_position).normalized() * 1.0, 0.1, 1.5)
	var parry := [false, -1, -1, false]  # hecho, vida del esqueleto antes del espadazo, estado del esqueleto, estrellas
	var al_parry := func() -> void:
		parry[0] = true
		parry[2] = e.estado
		parry[3] = jugador.aturdimiento._estrellas.visible
	e.parry_hecho.connect(al_parry)
	var vida_j := jugador.vida
	var vida_e := e.vida
	var vigila_brillo := func() -> void:
		while is_instance_valid(e) and not _brillo_visto:
			for m in e._canto_escudo:
				_brillo_visto = _brillo_visto or m.material_overlay != null
			if _brillo_visto:
				await _esperar(0.05)
				await _foto("aviso_escudo")
			await get_tree().physics_frame
	vigila_brillo.call()
	# Machaca atacar de frente (como un jugador impaciente) hasta que le haga parry.
	t = 0.0
	while not parry[0] and t < 8.0:
		var d := e.global_position - jugador.global_position
		d.y = 0.0
		if d.length() > 1.3:
			_mover(d.normalized() * 0.6)
		else:
			_mover(d.normalized() * 0.15)
		vida_e = e.vida if e.estado != Enemigo.Estado.ATAQUE else vida_e
		Input.action_press(&"atacar")
		await get_tree().physics_frame
		Input.action_release(&"atacar")
		for i in 3:
			await get_tree().physics_frame
		t += 4.0 * get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	print("contraparry: parry a los %.2f s, esqueleto %s, vida %d (antes %d)" % [t, Enemigo.Estado.keys()[parry[2]]
			if parry[2] >= 0 else "-", e.vida, vida_e])
	_comprobar(parry[0], "contraparry: machacar atacar de frente acaba en un parry del esqueleto", "%.1f s" % t)
	_comprobar(parry[2] == Enemigo.Estado.ATAQUE, "contraparry: el parry sale mientras prepara su tajo")
	_comprobar(e.vida == vida_e, "contraparry: el espadazo desviado no le quita vida", "%d → %d" % [vida_e, e.vida])
	_comprobar(jugador.estado == Jugador.Estado.ATURDIDO and parry[3],
			"contraparry: el caballero queda aturdido, con estrellas", Jugador.Estado.keys()[jugador.estado])
	await _foto("aturdido")
	# Su tajo le entra mientras está aturdido.
	var vida_antes := jugador.vida
	var herido_aturdido := false
	t = 0.0
	var n := 0
	while t < 1.2:
		var estaba := jugador.estado == Jugador.Estado.ATURDIDO
		if n % 5 == 0:
			await _foto("tras_parry_%02d" % n)  # solo con --capturas: la secuencia del castigo
		n += 1
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if jugador.vida < vida_antes:
			herido_aturdido = estaba
			break
	print("contraparry: tajo a los %.2f s del parry; vida del caballero %d (empezó con %d)" % [t, jugador.vida, vida_j])
	_comprobar(herido_aturdido and jugador.vida == vida_antes - 1,
			"contraparry: tras el parry, su tajo alcanza al caballero aturdido (−1)", "%.2f s, vida %d → %d" % [t,
			vida_antes, jugador.vida])
	await get_tree().physics_frame  # las estrellas se apagan en el siguiente paso del caballero
	_comprobar(not jugador.aturdimiento._estrellas.visible, "contraparry: herido, se le van las estrellas")
	e.parry_hecho.disconnect(al_parry)
	# CA9: los sonidos y el brillo.
	_comprobar(not (&"aviso_parry" in _sonidos) and not Sonidos.EVENTOS.has(&"aviso_parry") and _brillo_visto,
			"contraparry: al empezar a atacar brilla el canto del escudo, sin «tin»", "brillo %s" % _brillo_visto)
	_comprobar(&"parry_esqueleto" in _sonidos and &"aturdido" in _sonidos,
			"contraparry: suenan «parry_esqueleto» y «aturdido»")
	await _esperar(1.5)


# --- CA2: aturdido a mano, con los botones pulsados ---------------------------------------------------------------

func _aturdido_a_mano(e: Esqueleto) -> void:
	e.ataca = false
	e.reiniciar()
	await _esperar(0.6)
	_colocar(Vector3(0, 0, 3))
	jugador._t_gracia = 0.0
	await _esperar(0.3)
	var desde := jugador.global_position
	jugador.aturdir(desde + Vector3(0, 0, -1), Esqueleto.T_ATURDIDO_PARRY)
	var t := 0.0
	var acciones: Array[StringName] = [&"atacar", &"rodar", &"saltar", &"defender"]
	var i := 0
	var estrellas := true
	var otro_estado := false
	_mover(Vector3(1, 0, 0))
	# Pulsa de todo hasta 3 pasos antes del final: lo pulsado entonces seguiría en el búfer (0,15–0,3 s) al acabar si
	# no se descartara. (Lo pulsado en el último paso se lee en el siguiente: ya sería una pulsación nueva, libre.)
	while jugador.estado == Jugador.Estado.ATURDIDO and t < 2.0:
		var a := acciones[i % acciones.size()]
		var pulsa := t < Esqueleto.T_ATURDIDO_PARRY - 3.0 / 60.0
		if pulsa:
			i += 1
			Input.action_press(a)
		await get_tree().physics_frame
		if pulsa:
			Input.action_release(a)
		t += get_physics_process_delta_time()
		if jugador.estado == Jugador.Estado.ATURDIDO:
			estrellas = estrellas and jugador.aturdimiento._estrellas.visible
	var recorrido := (jugador.global_position - desde) * Vector3(1, 0, 1)
	_mover(Vector3.ZERO)
	print("contraparry: aturdido %.3f s, recorrido %.2f m" % [t, recorrido.length()])
	_comprobar(absf(t - Esqueleto.T_ATURDIDO_PARRY) <= 1.5 / 60.0 + 0.001,
			"contraparry: el aturdimiento dura 1,0 s", "%.3f s" % t)
	_comprobar(estrellas, "contraparry: aturdido, se ven las estrellas")
	_comprobar(recorrido.length() < 0.4 and recorrido.z > 0.2,
			"contraparry: aturdido no anda: solo retrocede 0,3 m", "%s" % recorrido)
	for k in 12:
		if jugador.estado != Jugador.Estado.LIBRE or not jugador.is_on_floor():
			print("contraparry: tras el aturdimiento (última pulsación %s), fotograma %d: %s" % [
					acciones[(i - 1) % acciones.size()], k, Jugador.Estado.keys()[jugador.estado]])
			otro_estado = true
		await get_tree().physics_frame
	_comprobar(not otro_estado and not jugador.aturdimiento._estrellas.visible,
			"contraparry: al acabar vuelve a LIBRE sin estrellas y no sale nada de lo pulsado",
			Jugador.Estado.keys()[jugador.estado])


# --- CA3–CA6 y CA8: golpes durante su preparación -----------------------------------------------------------------

## Pone al esqueleto a 1,3 m delante del caballero, con la paciencia agotada, y espera a que empiece a atacar.
## Devuelve si está en la ventana de parry (o, sin escudo, preparando el tajo).
func _que_ataque(e: Esqueleto) -> bool:
	e.ataca = true
	e.reiniciar()
	_colocar(Vector3(0, 0, 3))
	jugador._t_gracia = 99.0  # que su tajo no le estorbe a la prueba
	e.global_position = jugador.global_position + Vector3(0, 0, -1.3)
	e.mirada = atan2(0.0, 1.0)
	e.reset_physics_interpolation()
	jugador.orientar(Vector3(0, 0, -1))
	await _esperar(0.4)
	e._t_paciencia = 0.0
	e._t_desde_ataque = 99.0
	var t := 0.0
	while not (e.estado == Enemigo.Estado.ATAQUE and e.fotograma_ataque() < 3.0) and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return e.estado == Enemigo.Estado.ATAQUE


func _espadazo(e: Esqueleto, desde: Vector3) -> Golpe:
	var g := Golpe.new(desde, 1.0, 1)
	g.cuerpo_a_cuerpo = true
	g.atacante = jugador
	return g


func _golpes_en_ventana(e: Esqueleto) -> void:
	var frente := func() -> Vector3: return e.global_position + e.frente_visual() * 1.0
	var espalda := func() -> Vector3: return e.global_position - e.frente_visual() * 1.0
	# CA3: por la espalda le hiere y le corta el ataque.
	var listo := await _que_ataque(e)
	var en_ventana := e.en_ventana_parry()
	var vida := e.vida
	var res := e.recibir_golpe(_espadazo(e, espalda.call()))
	_comprobar(listo and en_ventana and res == Golpe.HERIDO and e.vida == vida - 1 and e.estado == Enemigo.Estado.HERIDO
			and jugador.estado != Jugador.Estado.ATURDIDO,
			"contraparry: por la espalda, en plena preparación, le hiere y le corta el ataque",
			"ventana %s, %s, %s" % [en_ventana, res, Enemigo.Estado.keys()[e.estado]])
	# De frente, el mismo espadazo: parry.
	listo = await _que_ataque(e)
	vida = e.vida
	res = e.recibir_golpe(_espadazo(e, frente.call()))
	_comprobar(listo and res == Golpe.PARRY and e.vida == vida and jugador.estado == Jugador.Estado.ATURDIDO,
			"contraparry: de frente, el mismo espadazo es parry y aturde", "%s, %s" % [res,
			Jugador.Estado.keys()[jugador.estado]])
	await _esperar(1.2)
	# CA4: en su recuperación, de frente le entra.
	listo = await _que_ataque(e)
	var t := 0.0
	while not e.en_recuperacion() and t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	vida = e.vida
	res = e.recibir_golpe(_espadazo(e, frente.call()))
	_comprobar(listo and res == Golpe.HERIDO and e.vida == vida - 1,
			"contraparry: tras su impacto (recuperación) le entra de frente", str(res))
	# CA5: la estocada en carrera le rompe la guardia y no aturde al caballero.
	listo = await _que_ataque(e)
	vida = e.vida
	var estocada := _espadazo(e, frente.call())
	estocada.rompe_guardia = true
	estocada.empuje_m = 1.5
	res = e.recibir_golpe(estocada)
	_comprobar(listo and res == Golpe.GUARDIA_ROTA and e.estado == Enemigo.Estado.ATURDIDO and e.vida == vida
			and jugador.estado != Jugador.Estado.ATURDIDO,
			"contraparry: la estocada en carrera en la ventana le rompe la guardia y no aturde al caballero", str(res))
	await _esperar(1.3)
	# CA6: el ataque en caída le quita 2.
	listo = await _que_ataque(e)
	e.vida = e.vida_maxima
	var caida := Golpe.new(frente.call(), 2.0, Jugador.CAIDA_DANO)
	caida.cuerpo_a_cuerpo = true
	caida.atacante = jugador
	caida.imbloqueable = true
	res = e.recibir_golpe(caida)
	_comprobar(listo and res == Golpe.HERIDO and e.vida == e.vida_maxima - 2,
			"contraparry: el ataque en caída en la ventana le quita 2", "%s, vida %d" % [res, e.vida])
	# CA8: sin escudo no hay parry.
	e.con_escudo = false
	listo = await _que_ataque(e)
	vida = e.vida
	res = e.recibir_golpe(_espadazo(e, frente.call()))
	_comprobar(listo and not e.en_ventana_parry() and res == Golpe.HERIDO and e.vida == vida - 1
			and jugador.estado != Jugador.Estado.ATURDIDO,
			"contraparry: sin escudo no hay parry: el espadazo de frente en su preparación le hiere", str(res))
	e.con_escudo = true
	_apartar(e)
	jugador._t_gracia = 0.0


# --- CA10: pausa y muerte durante el aturdimiento ------------------------------------------------------------------

func _pausa_y_muerte() -> void:
	await _esperar(0.5)
	jugador.aturdir(jugador.global_position + Vector3(0, 0, -1), Esqueleto.T_ATURDIDO_PARRY)
	await _esperar(0.3)
	var interfaz := get_tree().get_first_node_in_group(&"interfaz")
	var t_antes := jugador.t_estado
	interfaz.pausar(true)
	await _esperar(1.5)
	var sigue := jugador.estado == Jugador.Estado.ATURDIDO and is_equal_approx(jugador.t_estado, t_antes)
	interfaz.pausar(false)
	await _esperar(0.1)
	_comprobar(sigue and jugador.estado == Jugador.Estado.ATURDIDO,
			"contraparry: la pausa congela el aturdimiento y al quitarla sigue", "%.2f → %.2f" % [t_antes,
			jugador.t_estado])
	await _esperar(1.0)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE, "contraparry: tras la pausa, el aturdimiento acaba")
	# Morir aturdido.
	jugador._t_gracia = 0.0
	jugador.vida = 1
	jugador.aturdir(jugador.global_position + Vector3(0, 0, -1), Esqueleto.T_ATURDIDO_PARRY)
	await get_tree().physics_frame
	var g := Golpe.new(jugador.global_position + Vector3(0, 0, -1), 1.0, 1)
	jugador.recibir_golpe(g)
	var murio := jugador.estado == Jugador.Estado.MUERTO
	var t := 0.0
	while jugador.estado != Jugador.Estado.LIBRE and t < 6.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.2)
	_comprobar(murio and jugador.estado == Jugador.Estado.LIBRE and not jugador.aturdimiento._estrellas.visible
			and is_equal_approx(jugador.anim.ritmo_accion, 1.0),
			"contraparry: muere aturdido y reaparece libre, sin estrellas", "%s, ritmo %.1f" % [
			Jugador.Estado.keys()[jugador.estado], jugador.anim.ritmo_accion])
