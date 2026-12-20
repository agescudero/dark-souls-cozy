extends "res://pruebas/piloto/piloto_camara.gd"
## Las resurrecciones de la cámara de la llama (tarea t3-ritual-fase1): un esqueleto caído deja un anillo de cuenta
## (desde que cae), huesos (a los 6 s), hilo del bastón (a los 8,5 s) y se alza con la vida llena a los 10 s; herir al
## mago con el hilo conectado lo corta y el esqueleto vuelve a caer; antes del hilo, herirle no lo impide; con 3
## resurrecciones sale el aviso «ve a por él» y herir al mago lo quita. Con --capturas: un fotograma cada 0,2 s de la
## resurrección cortada (para el GIF).

var _lac: Array[Enemigo]
var _lacayos: LacayosMago


func limite_s() -> float:
	return 220.0


func _hilo_de(e: Enemigo) -> HiloResurreccion:
	return _lacayos._hilos.get(e) as HiloResurreccion


## Espera «s» s de juego sacando un fotograma cada 0,2 s si hay --capturas y «con_fotos».
func _pasar(s: float, con_fotos := false) -> void:
	var t := 0.0
	var ult := -1.0
	while t < s:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if con_fotos and _capturas != "" and t - ult >= 0.2:
			ult = t
			await _foto("resu")


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	jugador.invulnerable_guion = true
	combate._siguiente_bola = 9999.0  # sin bolas: aquí solo se prueban las resurrecciones
	_lacayos = combate.lacayos
	_lacayos.t_en_pie_min = 10.0  # duración fija (el juego la sortea entre 6 y 14 s): aquí se miden los tiempos
	_lacayos.t_en_pie_max = 10.0
	_lacayos.director.retrasar(9999.0)  # sin tiros: con fuego amigo, sus bolas matarían a otros esqueletos y las cuentas ya no serían las del guion
	_lac = _lacayos.lacayos
	var cu := _lacayos.cuentas
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE1, "t3_resurreccion: fase 1")
	for e in combate.lacayos.lacayos:
		e.suelta_esperanza = true  # el piloto lo apaga; aquí se deja como lo trae el juego

	var sorteo := true
	for e in _lac:
		if not sorteo_de_escena.get(e, e.suelta_esperanza) or e.prob_esperanza <= 0.0:
			sorteo = false
	_comprobar(sorteo, "t3_resurreccion: los nueve sortean esperanza")
	await _andar_local(Vector2(20, 24), 3.0)
	await _esperar(2.0)
	# 1. Una resurrección completa.
	var e := _lac[0]
	await _matar(e)
	await _pasar(0.5)
	var h := _hilo_de(e)
	_comprobar(cu.tiene(e) and is_instance_valid(h), "t3_resurreccion: al caer, cuenta y anillo en el suelo")
	_comprobar(e.estado == Enemigo.Estado.MUERTO and not h.con_hilo and not h._huesos.visible, "t3_resurreccion: aún sin huesos ni hilo")
	await _pasar(6.1)  # 6,6 s
	_comprobar(h._huesos.visible and not h.con_hilo, "t3_resurreccion: a los 6 s, el montón de huesos", "")
	await _pasar(2.4)  # 9,0 s
	_comprobar(h.con_hilo and e.esta_alzandose(), "t3_resurreccion: a los 8,5 s sale el hilo y se empieza a alzar")
	await _pasar(1.6)  # 10,6 s
	_comprobar(e.estado != Enemigo.Estado.MUERTO and e.vida == e.vida_maxima, "t3_resurreccion: a los 10 s, en pie con la vida llena",
			"estado %d vida %d" % [e.estado, e.vida])
	_comprobar(not is_instance_valid(_hilo_de(e)) and not cu.tiene(e) and _lacayos.levantados >= 1, "t3_resurreccion: sin hilo ni anillo; cuenta una")
	_comprobar(e.suelta_esperanza, "t3_resurreccion: revivido, sigue sorteando esperanza")
	# 2. Herir al mago antes del hilo: la cuenta sigue.
	await _mago_herible()
	var e3 := _lac[2]
	await _matar(e3)
	await _pasar(2.0)
	await _golpear_al_mago()
	_comprobar(cu.tiene(e3) and cu.progreso(e3) < 0.05 and e3.estado == Enemigo.Estado.MUERTO, "t3_resurreccion: antes del hilo, herirle devuelve la cuenta a 0 (no la corta)")
	await _pasar(10.6)
	_comprobar(e3.estado != Enemigo.Estado.MUERTO and e3.estado != Enemigo.Estado.DORMIDO and _lacayos.levantados >= 2, "t3_resurreccion: y se levanta 10 s después de la herida",
			"estado %d, levantados %d" % [e3.estado, _lacayos.levantados])
	# 3. Con el hilo conectado, herir al mago corta la resurrección y vuelve a caer. (Fotos para el GIF.)
	await _mago_herible()
	var e2 := _lac[1]
	await _matar(e2)
	await _pasar(8.8, true)
	var h2 := _hilo_de(e2)
	_comprobar(h2.con_hilo and e2.esta_alzandose(), "t3_resurreccion: el hilo está conectado y se alza")
	await _pasar(0.4, true)
	await _golpear_al_mago()
	await _pasar(0.2, true)
	_comprobar(not e2.esta_alzandose() and e2.estado == Enemigo.Estado.DORMIDO and (not e2.modelo.visible or e2.modelo.position.y < -0.2), "t3_resurreccion: herir al mago lo corta y vuelve a hundirse")
	_comprobar(cu.tiene(e2) and not cu.tiene_hilo(e2) and cu.progreso(e2) < 0.1, "t3_resurreccion: su cuenta vuelve a cero (otros 10 s)")
	await _pasar(1.5, true)
	_comprobar(not is_instance_valid(_hilo_de(e2)) or not _hilo_de(e2).con_hilo or _hilo_de(e2).is_queued_for_deletion(), "t3_resurreccion: el hilo se ha roto")
	await _pasar(3.0)
	_comprobar(e2.estado == Enemigo.Estado.DORMIDO and not e2.esta_alzandose() and _lacayos.levantados >= 2, "t3_resurreccion: y sigue bajo tierra")
	# 4. Aviso: tres resurrecciones seguidas sin herirle.
	await _mago_herible()
	var av := combate.avisos
	for i in 3:
		await _matar(_lac[i])
	await _pasar(11.0)
	_comprobar(_lacayos.levantados >= 5, "t3_resurreccion: se alzan los tres", "levantados %d" % _lacayos.levantados)
	await _pasar(0.5)
	_comprobar(combate.avisos == av + 1, "t3_resurreccion: tras 3 resurrecciones sale «ve a por él»", "avisos %d → %d" % [av, combate.avisos])
	await _golpear_al_mago()
	await _pasar(0.3)
	_comprobar(combate._t_aviso <= 0.0, "t3_resurreccion: herir al mago quita el aviso")
	_terminar()
