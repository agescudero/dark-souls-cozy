extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 5: checkpoints y muerte (CA20).
##   - Pasar por CP1 lo guarda. Morir en el claro reaparece en CP1, mirando al claro, con la vida llena; el esqueleto,
##     que seguía en pie, vuelve a su puesto con la vida llena. La esperanza se conserva.
##   - Muerto el esqueleto, morir otra vez: sigue muerto y su llamita sin recoger sigue donde cayó.
##   - En las ruinas: pasar por CP2 lo guarda. Morir en plena lección de bloqueo devuelve el tiempo a 1 antes del
##     fundido. Reaparece en CP2 sin cinemática; B, en su puesto (RONDA_B) con la vida llena, espera mientras el
##     caballero está a más de 6 m y va a por él al acercarse. La lección se rearma (no estaba superada).
## El caballero muere con Jugador._morir() (lo que pasa al quedarse sin vida): lo que se prueba es lo que viene después.

var nivel: NivelTutorial
var _reapariciones := 0


func inicio() -> Vector3:
	return _en(Vector2(26.5, 8.6))


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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


# --- Claro (CP1) ---------------------------------------------------------------------------------

func _claro() -> void:
	var cp1 := nivel.get_node(^"Marcadores/CP1") as Checkpoint
	_comprobar(not EstadoJuego.hay_checkpoint and not cp1.activo(), "tutorial_muerte: al empezar no hay checkpoint")
	await _ir_a(_en(Vector2(31.5, 8.0)), 0.3, 4.0)
	_comprobar(cp1.activo() and _plano(EstadoJuego.checkpoint.origin, _en(MapaTutorial.BEATS[&"CP1"])) < 0.01,
			"tutorial_muerte: pasar por CP1 lo guarda")
	EstadoJuego.sumar_esperanza(2)
	# Cruza el umbral: el esqueleto se alza. Que no le hiera de verdad.
	jugador._t_gracia = 999.0
	var esq := nivel.combate.esqueleto
	esq.recupera_vida = false  # así, si vuelve sano a su sitio, es por el reinicio y no por la correa
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)
	await _esperar(2.0)
	_comprobar(esq.esta_vivo(), "tutorial_muerte: el esqueleto del claro se ha alzado")
	_comprobar(esq.zona == &"claro" and esq.en_mi_zona(_en(Vector2(42, 8))) and not esq.en_mi_zona(_en(Vector2(30.3, 8))),
			"tutorial_muerte: el esqueleto vive en la zona del claro (el sendero no es suyo)", String(esq.zona))
	# Herido y lejos de su puesto, cuando el caballero cae.
	esq.vida = 1
	esq.global_position = _en(Vector2(38.0, 10.5))
	esq.reset_physics_interpolation()
	await _morir_y_reaparecer()
	var mira := Vector2(sin(jugador.mirada), cos(jugador.mirada))
	_comprobar(_plano(jugador.global_position, cp1.global_position) < 0.3 and mira.dot(Vector2(1, 0)) > 0.95,
			"tutorial_muerte: reaparece en CP1 mirando al claro (CA20)",
			"%s, mira %s" % [jugador.global_position, mira])
	_comprobar(jugador.vida == jugador.vida_max(), "tutorial_muerte: con la vida llena")
	_comprobar(_plano(esq.global_position, _en(TutorialCombate.PUESTO)) < 0.6 and esq.vida == esq.vida_maxima
			and esq.esta_vivo(), "tutorial_muerte: el esqueleto, que seguía en pie, vuelve a su puesto con la vida llena (CA20)",
			"%s, vida %d" % [esq.global_position, esq.vida])
	_comprobar(EstadoJuego.esperanza == 2, "tutorial_muerte: la esperanza se conserva al morir (CA20)",
			str(EstadoJuego.esperanza))
	# Muerto el esqueleto, morir otra vez: sigue muerto; su llamita, donde cayó.
	esq.morir_ya()
	await _esperar(1.0)
	var llama := nivel.combate.get_node_or_null(^"LlamitaClaro") as LlamaEsperanza
	_comprobar(llama != null, "tutorial_muerte: el esqueleto suelta su llamita")
	var donde := llama.global_position if llama else Vector3.ZERO
	await _ir_a(_en(Vector2(38.5, 8.0)), 0.3, 4.0)  # muere en el claro (lejos de la llamita, sin recogerla)
	_comprobar(nivel.zona_en(jugador.global_position) == &"claro" and is_instance_valid(llama),
			"tutorial_muerte: vuelve al claro sin recoger la llamita")
	await _morir_y_reaparecer()
	_comprobar(esq.estado == Enemigo.Estado.MUERTO and not esq.modelo.visible,
			"tutorial_muerte: un esqueleto muerto sigue muerto al reaparecer")
	_comprobar(is_instance_valid(llama) and llama.global_position.distance_to(donde) < 0.01,
			"tutorial_muerte: la llamita sin recoger sigue donde cayó")
	_comprobar(EstadoJuego.checkpoint_orden == 1, "tutorial_muerte: sigue en CP1")


# --- Ruinas (CP2) --------------------------------------------------------------------------------

func _ruinas() -> void:
	var ruinas := nivel.ruinas
	var cp2 := nivel.get_node(^"Marcadores/CP2") as Checkpoint
	_colocar(_en(Vector2(72.0, 27.0)))
	await _esperar(0.3)
	await _ir_a(_en(Vector2(75.0, 26.2)), 0.3, 4.0)
	_comprobar(cp2.activo(), "tutorial_muerte: pasar por CP2 lo guarda")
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
	# En su primer ataque, la lección (0,1×). El caballero cae en ese momento.
	jugador._t_gracia = 999.0
	t = 0.0
	while ruinas.fase != SecuenciaRuinas.Fase.PROTEGER and t < 12.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(ruinas.fase == SecuenciaRuinas.Fase.PROTEGER and Engine.time_scale < 0.2,
			"tutorial_muerte: en el primer ataque de B, la lección a cámara lenta")
	b.vida = 1
	var antes := _reapariciones
	jugador._morir()
	await get_tree().physics_frame
	_comprobar(is_equal_approx(Engine.time_scale, 1.0) and ruinas.fase == SecuenciaRuinas.Fase.ESPERA,
			"tutorial_muerte: al morir en la lección, el tiempo vuelve a 1 antes del fundido", "%.2f" % Engine.time_scale)
	t = 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.3)
	var ronda := _en(SecuenciaRuinas.RONDA_B)
	_comprobar(_plano(jugador.global_position, cp2.global_position) < 0.3 and jugador.con_control()
			and not ruinas.en_cinematica, "tutorial_muerte: reaparece en CP2, sin cinemática (CA20)",
			str(jugador.global_position))
	_comprobar(_plano(b.global_position, ronda) < 0.3 and b.vida == b.vida_maxima and ruinas.b_esperando,
			"tutorial_muerte: B espera en su puesto con la vida llena (CA20)", "%s, vida %d" % [b.global_position, b.vida])
	_comprobar(ruinas.intentos == 1 + ruinas.repeticiones, "tutorial_muerte: la lección de bloqueo se rearma")
	_comprobar(EstadoJuego.esperanza == 2, "tutorial_muerte: la esperanza se conserva", str(EstadoJuego.esperanza))
	await _esperar(2.5)
	_comprobar(_plano(b.global_position, ronda) < 0.5 and ruinas.b_esperando,
			"tutorial_muerte: con el caballero a más de 6 m, B no se mueve", "%.2f m" % _plano(b.global_position, ronda))
	# Al acercarse a menos de 6 m, B va a por él.
	await _ir_a(_en(Vector2(79.0, 24.5)), 0.3, 4.0)
	_mover(Vector3.ZERO)
	var d0 := _plano(b.global_position, jugador.global_position)
	await _esperar(1.2)
	var d1 := _plano(b.global_position, jugador.global_position)
	_comprobar(not ruinas.b_esperando and (d1 < d0 - 0.3 or d1 < 1.6),
			"tutorial_muerte: a menos de 6 m, B va a por él (CA20)", "de %.2f a %.2f m" % [d0, d1])
