extends "res://pruebas/piloto/piloto.gd"
## Tutorial, muerte tipo Souls (tarea muerte-souls; antes, checkpoints):
##   - Sin memorial formado, morir en el claro reaparece en el inicio del campamento (sin repetir el despertar), con la vida
##     llena y 1 de esperanza; lo que llevaba (2) queda en un montón grande donde cayó. El esqueleto del claro, que se había
##     alzado, vuelve a dormir bajo sus huesos con la vida llena.
##   - Muerto el esqueleto, su llamita fija cae una sola vez: morir otra vez lo devuelve a dormir y, al matarlo de nuevo, no
##     suelta otra. La llamita sin recoger sigue donde cayó (las fijas no se borran).
##   - Morir otra vez sin recoger el montón lo pierde para siempre.
##   - En las ruinas: morir tras la cinemática deja el tiempo a 1 y reaparece en el inicio sin cinemática; B, en su puesto
##     (RONDA_B) con la vida llena, espera mientras el caballero está a más de 6 m y va a por él al acercarse.
## El caballero muere con Jugador._morir() (lo que pasa al quedarse sin vida): lo que se prueba es lo que viene después.

var nivel: NivelTutorial
var _reapariciones := 0


func inicio() -> Vector3:
	return _en(Vector2(26.5, 8.6))


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _escena() -> String:
	return get_tree().current_scene.scene_file_path


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()  # de pie y armado
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	await _esperar(0.3)
	await _claro()
	await _ruinas()
	_terminar()


## Muere y espera a que reaparezca (y a que acabe el fundido de vuelta).
func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_reapariciones > antes, "tutorial_muerte: tras morir, reaparece", "%.1f s" % t)
	await _esperar(0.5)


# --- Claro ---------------------------------------------------------------------------------------

func _claro() -> void:
	var inicio_p := _en(MapaTutorial.BEATS[&"Inicio"])
	_comprobar(not EstadoJuego.memorial_activo_en(_escena()), "tutorial_muerte: al empezar no hay memorial al que volver")
	EstadoJuego.sumar_esperanza(2)
	# Cruza el umbral: el esqueleto se alza. Que no le hiera de verdad.
	jugador._t_gracia = 999.0
	var esq := nivel.combate.esqueleto
	esq.recupera_vida = false
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)
	await _esperar(2.0)
	_comprobar(esq.esta_vivo() and not esq.esta_dormido(), "tutorial_muerte: el esqueleto del claro se ha alzado")
	_comprobar(esq.zona == &"claro" and esq.en_mi_zona(_en(Vector2(42, 8))) and not esq.en_mi_zona(_en(Vector2(30.3, 8))),
			"tutorial_muerte: el esqueleto vive en la zona del claro (el sendero no es suyo)", String(esq.zona))
	# Herido y lejos de su puesto, cuando el caballero cae.
	esq.vida = 1
	esq.global_position = _en(Vector2(38.0, 10.5))
	esq.reset_physics_interpolation()
	var cayo_en := jugador.global_position
	await _morir_y_reaparecer()
	var mira := Vector2(sin(jugador.mirada), cos(jugador.mirada))
	_comprobar(_plano(jugador.global_position, inicio_p) < 0.3 and jugador.vida == jugador.vida_max(),
			"tutorial_muerte: reaparece en el inicio del campamento con la vida llena", "%s" % jugador.global_position)
	_comprobar(not nivel.inicio.get("_despertando") and jugador.con_control(),
			"tutorial_muerte: sin repetir el despertar, con el control")
	_comprobar(mira.length() > 0.5, "tutorial_muerte: mirando a algún lado (hacia B02)")
	_comprobar(EstadoJuego.esperanza == 1, "tutorial_muerte: se reaparece con 1 de esperanza", str(EstadoJuego.esperanza))
	_comprobar(EstadoJuego.hay_monton_en(_escena()) and EstadoJuego.monton["valor"] == 2
			and _plano(EstadoJuego.monton["posicion"], cayo_en) < 1.5,
			"tutorial_muerte: lo que llevaba (2) queda en un montón donde cayó", str(EstadoJuego.monton))
	_comprobar(get_tree().get_nodes_in_group(MontonEsperanza.GRUPO).size() == 1,
			"tutorial_muerte: hay un único nodo de montón en la escena")
	_comprobar(esq.esta_dormido() and esq.vida == esq.vida_maxima and not nivel.combate.umbral_cruzado,
			"tutorial_muerte: el esqueleto del claro vuelve a dormir con la vida llena",
			"estado %d, vida %d" % [esq.estado, esq.vida])
	# Muerto el esqueleto: su llamita fija cae una sola vez.
	_colocar(_en(Vector2(30.0, 8.0)))
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)
	await _esperar(2.0)
	esq.morir_ya()
	await _esperar(1.0)
	var llama := nivel.combate.get_node_or_null(^"LlamitaClaro") as LlamaEsperanza
	_comprobar(llama != null, "tutorial_muerte: el esqueleto suelta su llamita fija")
	var donde := llama.global_position if llama else Vector3.ZERO
	jugador._t_gracia = 0.0
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)  # muere en el claro (lejos de la llamita, sin recogerla)
	await _morir_y_reaparecer()
	_comprobar(is_instance_valid(llama) and llama.global_position.distance_to(donde) < 0.01,
			"tutorial_muerte: la llamita fija sin recoger sigue donde cayó")
	_comprobar(esq.esta_dormido() and esq.vida == esq.vida_maxima,
			"tutorial_muerte: el esqueleto muerto vuelve a dormir")
	_comprobar(EstadoJuego.hay_monton_en(_escena()) and EstadoJuego.monton["valor"] == 3,
			"tutorial_muerte: al volver recogió el montón (1 + 2) y, al morir de nuevo, lo deja todo en uno nuevo", str(EstadoJuego.monton))
	# Segunda vez: la llamita fija no se vuelve a soltar.
	var nuevas := [0]
	var contar := func(n: Node) -> void:
		if n is LlamaEsperanza:
			nuevas[0] += 1
	get_tree().node_added.connect(contar)
	_colocar(_en(Vector2(30.0, 8.0)))
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)
	await _esperar(2.0)
	esq.morir_ya()
	await _esperar(1.5)
	get_tree().node_added.disconnect(contar)
	_comprobar(nuevas[0] == 0, "tutorial_muerte: al matarlo otra vez no suelta otra llamita fija", str(nuevas[0]))


# --- Ruinas --------------------------------------------------------------------------------------

func _ruinas() -> void:
	var inicio_p := _en(MapaTutorial.BEATS[&"Inicio"])
	var ruinas := nivel.ruinas
	_colocar(_en(Vector2(72.0, 27.0)))
	await _esperar(0.3)
	# Cruza la entrada: la cinemática, una vez.
	await _ir_a(_en(Vector2(78.2, 25.6)), 0.3, 4.0)
	var t := 0.0
	while not EstadoJuego.cinematica_ruinas_vista and t < 3.0:
		await _esperar(0.1)
		t += 0.1
	_mover(Vector3.ZERO)
	await ruinas.cinematica_terminada
	var b := ruinas.b
	_comprobar(b.zona == &"ruinas", "tutorial_muerte: B vive en la zona de las ruinas", String(b.zona))
	# Tras la cinemática, B pelea. El caballero cae.
	await _esperar(0.5)
	b.vida = 1
	var antes := _reapariciones
	jugador._morir()
	await get_tree().physics_frame
	_comprobar(is_equal_approx(Engine.time_scale, 1.0),
			"tutorial_muerte: al morir en las ruinas, el tiempo va a 1", "%.2f" % Engine.time_scale)
	t = 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.3)
	var ronda := _en(SecuenciaRuinas.RONDA_B)
	_comprobar(_plano(jugador.global_position, inicio_p) < 0.3 and jugador.con_control()
			and not ruinas.en_cinematica, "tutorial_muerte: reaparece en el inicio, sin cinemática",
			str(jugador.global_position))
	_comprobar(_plano(b.global_position, ronda) < 0.3 and b.vida == b.vida_maxima and ruinas.b_esperando,
			"tutorial_muerte: B espera en su puesto con la vida llena", "%s, vida %d" % [b.global_position, b.vida])
	await _esperar(2.5)
	_comprobar(_plano(b.global_position, ronda) < 0.5 and ruinas.b_esperando,
			"tutorial_muerte: con el caballero a más de 6 m, B no se mueve", "%.2f m" % _plano(b.global_position, ronda))
	# Al acercarse a menos de 6 m, B va a por él.
	_colocar(_en(Vector2(72.0, 27.0)))
	await _ir_a(_en(Vector2(79.0, 24.5)), 0.3, 6.0)
	_mover(Vector3.ZERO)
	var d0 := _plano(b.global_position, jugador.global_position)
	await _esperar(1.2)
	var d1 := _plano(b.global_position, jugador.global_position)
	_comprobar(not ruinas.b_esperando and (d1 < d0 - 0.3 or d1 < 1.6),
			"tutorial_muerte: a menos de 6 m, B va a por él", "de %.2f a %.2f m" % [d0, d1])
