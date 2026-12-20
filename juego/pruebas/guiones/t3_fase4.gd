extends "res://pruebas/piloto/piloto_camara.gd"
## La fase 4 del mago negro en la cámara de la llama (tarea t3-fases-vuelo, ⑧) y su final: a 10 de vida, cambio de 2,5 s en que los
## nueve se alzan en el corro del ritual; L1–L5 acosan (L4 y L5 ya no escoltan), L6–L9 tiran solo en el hueco entre ráfaga y ráfaga
## (nunca dos fuegos a la vez), las resurrecciones vuelven y herir al jefe pone las cuentas a cero. A 0 de vida: clip de derrota, los
## esqueletos desmoronados y fin del duelo de cámara. (De paso se salta de la fase 1 a la 4 de un golpe: los cambios 1→2 y 2→3 están
## en `t3_fase2` y `t3_fase3`.)

var _tiros := 0
var _tiros_fuera_de_hueco := 0
var _info_fuera := ""
var _t_cierre_hueco := -9.0
var _hueco_antes := false
var _conflictos := 0
var _fotogramas_fase4 := 0
var _bolas_jefe := 0
var _sombrero := false
var _en_corro_bien := false


func limite_s() -> float:
	return 170.0


func _physics_process(delta: float) -> void:
	super(delta)
	if not combate or not combate.vuelo:
		return
	var hueco := combate.vuelo.hueco_de_tiro
	if _hueco_antes and not hueco:
		_t_cierre_hueco = _reloj
	_hueco_antes = hueco
	if combate.estado != CombateMagoNegro.Estado.FASE4:
		return
	_fotogramas_fase4 += 1
	# Dos fuegos a la vez: una bola del jefe en el aire y, a la vez, algo de los lacayos (flecha en vuelo o bola de un mago).
	var del_jefe := not combate.bolas_del_jefe_resueltas()
	if del_jefe:
		for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
			if n is Flecha and (n as Flecha).en_vuelo():
				_conflictos += 1
			elif n is BolaFuego and not (n as BolaFuego).es_de(combate.mago) and not (n as BolaFuego).devuelta:
				_conflictos += 1


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	var mago := combate.mago
	var vuelo := combate.vuelo
	var lac := combate.lacayos
	lac.t_en_pie_min = 10.0  # duración fija (el juego la sortea entre 6 y 14 s; en la fase 4, ×1,6 = 16 s)
	lac.t_en_pie_max = 10.0
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	mago.derrotado.connect(func() -> void: pass)
	mago.sombrero_caido.connect(func() -> void: _sombrero = true)
	lac.director.tiro_soltado.connect(func(_t: Enemigo) -> void:
		_tiros += 1
		if not vuelo.hueco_de_tiro and _reloj - _t_cierre_hueco > 0.15:
			_tiros_fuera_de_hueco += 1
			_info_fuera += "[t=%.1f estado %d, hueco cerrado hace %.2f s, bolas jefe resueltas %s, en_vuelo %s] " % [_reloj, combate.estado, _reloj - _t_cierre_hueco, combate.bolas_del_jefe_resueltas(), mago.en_vuelo])

	lac.alzados_en_corro.connect(func() -> void:
		_en_corro_bien = true
		for i in lac.lacayos.size():
			var corro: Vector2 = MapaCamara.LACAYOS[i][2]
			if _local(lac.lacayos[i]).distance_to(corro) > 0.6:
				_en_corro_bien = false)

	# 1. El cambio a la fase 4: 2,5 s, los nueve se alzan en el corro.
	await _cruzar_a(4)
	var t_cambio := _reloj
	await _esperar(0.3)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CAMBIO and mago.invulnerable, "t3_fase4: a 10 de vida empieza el cambio, con el jefe invulnerable",
			"estado %d" % combate.estado)
	await _hasta_estado(CombateMagoNegro.Estado.FASE4, 6.0)
	_comprobar(absf((_reloj - t_cambio) - 2.5) < 0.45, "t3_fase4: el cambio dura 2,5 s", "%.2f s" % (_reloj - t_cambio))
	await _esperar(0.2)
	_comprobar(_en_corro_bien, "t3_fase4: los nueve se alzan en el corro, en los sitios del ritual")
	var en_pie := 0
	for e in lac.lacayos:
		if e.estado != Enemigo.Estado.MUERTO and e.estado != Enemigo.Estado.DORMIDO:
			en_pie += 1
	_comprobar(en_pie == 9, "t3_fase4: los nueve están en pie", str(en_pie))
	_comprobar(not lac.escoltas[0].activo and not lac.escoltas[1].activo, "t3_fase4: L4 y L5 ya no escoltan")

	# 2. Acosan: L1–L5 se van a por el caballero; L6–L9 en sus puestos.
	await _esperar(7.0)
	var cerca := 0
	for i in 5:
		if lac.lacayos[i].global_position.distance_to(jugador.global_position) < 4.0:
			cerca += 1
	_comprobar(cerca >= 4, "t3_fase4: L1–L5 acosan al caballero (L4 y L5 también)", "%d de 5 a menos de 4 m" % cerca)
	var en_puesto := 0
	for i: int in [5, 6, 7, 8]:
		var p: Vector2 = MapaCamara.LACAYOS[i][3]
		if _local(lac.lacayos[i]).distance_to(p) < 1.0:
			en_puesto += 1
	_comprobar(en_puesto == 4, "t3_fase4: los arqueros y los magos, en su puesto", str(en_puesto))

	# 3. El jefe vuela y suelta ráfagas; los demás tiran solo en el hueco, nunca dos fuegos a la vez.
	var d0 := vuelo.disparos
	var t0 := _tiros
	await _hasta(func() -> bool: return vuelo.disparos >= d0 + 4 and _tiros >= t0 + 2, 50.0)
	_comprobar(vuelo.disparos >= d0 + 4, "t3_fase4: el jefe suelta ráfagas una tras otra", "%d ráfagas" % (vuelo.disparos - d0))
	_comprobar(_tiros >= t0 + 2, "t3_fase4: arqueros y magos tiran en los huecos", "%d tiros" % (_tiros - t0))
	_comprobar(_tiros_fuera_de_hueco == 0, "t3_fase4: ningún tiro de L6–L9 fuera del hueco entre ráfagas", "%d %s" % [_tiros_fuera_de_hueco, _info_fuera])
	_comprobar(_conflictos == 0, "t3_fase4: nunca dos fuegos a la vez (bola del jefe y tiro de un lacayo)", "%d fotogramas" % _conflictos)
	_comprobar(is_equal_approx(mago.vel_bola, 10.5), "t3_fase4: sus bolas van a 10,5 m/s")

	# 4. Resurrecciones: el caído vuelve a los 10 s y herir al jefe pone las cuentas a cero.
	# Un lacayo en pie y sin cuenta (el fuego amigo ya pudo tumbar a alguno en el apartado anterior).
	lac.director.retrasar(9999.0)
	var e1 := lac.lacayos[0]
	for c in lac.lacayos:
		if is_instance_valid(c) and not lac.cuentas.tiene(c) and c.estado != Enemigo.Estado.MUERTO and c.estado != Enemigo.Estado.DORMIDO:
			e1 = c
			break
	await _matar(e1)
	await _esperar(0.3)
	_comprobar(lac.cuentas.tiene(e1), "t3_fase4: el que cae empieza su cuenta de resurrección")
	await _esperar(4.0)
	await _golpear_al_mago(1)
	_comprobar(lac.cuentas.tiene(e1) and lac.cuentas.progreso(e1) < 0.1, "t3_fase4: herir al jefe devuelve la cuenta a cero",
			"%.2f" % lac.cuentas.progreso(e1))
	await _esperar(14.0)  # 14 s después de herir al jefe: con la cuenta de 10 s ya estaría alzándose; ahora aún no
	_comprobar(e1.estado == Enemigo.Estado.MUERTO, "t3_fase4: sigue caído pasados 14 s (la cuenta de la fase 4 es de 16 s)", "estado %d" % e1.estado)
	await _esperar(3.0)
	_comprobar(e1.estado != Enemigo.Estado.MUERTO and e1.estado != Enemigo.Estado.DORMIDO, "t3_fase4: y se levanta a los 16 s (más que en la fase 1)",
			"estado %d" % e1.estado)

	# 5. A 0 de vida: derrota, esqueletos desmoronados, fin del duelo.
	mago.fases.restaurar(1)
	mago.vida = 1
	await _hasta(func() -> bool: return not mago.invulnerable and not mago.en_vuelo, 8.0)
	var antes := _local(mago)
	await _golpear_al_mago(1)
	await _esperar(0.3)
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA, "t3_fase4: a 0 de vida, estado de derrota", "estado %d" % combate.estado)
	var todos := true
	for e in lac.lacayos:
		todos = todos and e.estado == Enemigo.Estado.MUERTO
	_comprobar(todos, "t3_fase4: todos los esqueletos se desmoronan a la vez")
	_comprobar(not jugador.camara.en_duelo(), "t3_fase4: termina el duelo de cámara")
	await _hasta(func() -> bool: return _sombrero, 6.0)
	_comprobar(_sombrero, "t3_fase4: el clip de derrota acaba en el sombrero (84 fotogramas)")
	var cae := _local(mago)
	var esperado := Vector2.ZERO
	var mejor := INF
	for p in MapaCamara.BRASEROS:
		var d := p.distance_to(antes)
		if d < mejor:
			mejor = d
			esperado = p.move_toward(MapaCamara.CENTRO_SALA, 2.0)
	_comprobar(cae.distance_to(esperado) < 0.5, "t3_fase4: cae a 2 m hacia el centro desde la esquina más cercana", "%s contra %s" % [cae.snappedf(0.1), esperado.snappedf(0.1)])
	_terminar()
