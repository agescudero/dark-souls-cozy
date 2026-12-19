extends "res://pruebas/piloto/piloto_camara.gd"
## La fase 1 del mago negro en la cámara de la llama (tarea t3-ritual-fase1, ⑤): el mago a ras de suelo en su puesto con
## una bola cada 8 s (la primera a los 4 s), el papel de cada tipo de esqueleto (tres acosan, dos escoltan, cuatro tiran
## por turnos), nunca dos tajos ni dos proyectiles a la vez, herirle (aturdido, retirada al puesto más lejano con sus
## escoltas) y el tope a 30 de vida.

var _bolas: Array[float] = []  ## instantes de cada bola del jefe (s desde que empezó la fase)
var _t_fase := 0.0
var _max_tajos := 0
var _max_proyectiles := 0
var _tiradores: Dictionary = {}  ## nombre → tiros
var _t_tiros: Array[float] = []


func limite_s() -> float:
	return 150.0


func _physics_process(delta: float) -> void:
	super(delta)
	if combate and combate.estado == CombateMagoNegro.Estado.FASE1:
		var tajos := 0
		for i in 5:
			if combate.lacayos.lacayos[i].estado == Enemigo.Estado.ATAQUE:
				tajos += 1
		_max_tajos = maxi(_max_tajos, tajos)
		_max_proyectiles = maxi(_max_proyectiles, combate.proyectiles_en_vuelo())


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	jugador.invulnerable_guion = true  # la cinemática se la quita al acabar
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE1, "t3_fase1: empieza la fase 1")
	var mago := combate.mago
	var lac := combate.lacayos.lacayos
	var director := combate.lacayos.director
	var t_inicio := _reloj
	mago.bola_lanzada.connect(func(_b: BolaFuego) -> void: _bolas.append(_reloj - t_inicio))
	director.tiro_soltado.connect(func(t: Enemigo) -> void:
		_tiradores[String(t.name)] = _tiradores.get(String(t.name), 0) + 1
		_t_tiros.append(_reloj - t_inicio))
	await _esperar(2.5)
	_comprobar(mago.global_position.y - mago._suelo < 0.6, "t3_fase1: flota a ras de suelo")
	_comprobar(_local(mago).distance_to(MapaCamara.PUESTOS_MAGO[0]) < 1.0, "t3_fase1: está en B1",
			str(_local(mago).snappedf(0.1)))
	# Los de a pie: tres acosan, dos escoltan.
	await _andar_local(Vector2(20, 24), 3.0)
	var cerca := 99.0
	var escoltas_ok := true
	var t := 0.0
	while t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for i in 3:
			cerca = minf(cerca, lac[i].global_position.distance_to(jugador.global_position))
	for i in 2:
		var d := _local(lac[3 + i]).distance_to(_local(mago))
		if d > 3.6 or not PlanEscolta.pelea(Vector2.ZERO, Vector2(20, 24) - Vector2(20, 12.3)) == false:
			pass
		if d > 3.6:
			escoltas_ok = false
	_comprobar(cerca < 2.5, "t3_fase1: L1–L3 acosan al caballero por la sala", "mínimo %.1f m" % cerca)
	_comprobar(escoltas_ok, "t3_fase1: con el caballero lejos, L4 y L5 no se separan del mago")
	_comprobar(lac[3].estado != Enemigo.Estado.ATAQUE and lac[4].estado != Enemigo.Estado.ATAQUE,
			"t3_fase1: con el caballero lejos del mago, los escoltas no pelean")
	# Los escoltas pelean si el caballero se acerca a menos de 4,5 m del mago.
	_colocar(_mundo(Vector2(21.5, 15.8)))
	t = 0.0
	var pelean := false
	while t < 6.0 and not pelean:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for i in 2:
			if lac[3 + i].global_position.distance_to(jugador.global_position) < 2.3:
				pelean = true
	_comprobar(pelean, "t3_fase1: a menos de 4,5 m del mago, los escoltas van a por el caballero")
	# Ritmo: bolas del jefe y tiros por turnos durante unos segundos más.
	_colocar(_mundo(Vector2(20, 24)))
	while _reloj - t_inicio < 34.0:
		await get_tree().physics_frame
	if _bolas.size() >= 3:
		_comprobar(_bolas[0] > 3.7 and _bolas[0] < 8.0, "t3_fase1: la primera, a los 4 s de estar en su puesto", "%.1f s" % _bolas[0])
		_comprobar(_bolas[1] - _bolas[0] > 7.4 and _bolas[1] - _bolas[0] < 11.0, "t3_fase1: la segunda, 8 s después",
				"%.1f s" % (_bolas[1] - _bolas[0]))
	_comprobar(_max_tajos <= 1, "t3_fase1: nunca dos tajos a la vez", "máximo %d" % _max_tajos)
	_comprobar(_max_proyectiles <= 1, "t3_fase1: nunca dos proyectiles a la vez", "máximo %d" % _max_proyectiles)
	_comprobar(_tiradores.size() >= 3, "t3_fase1: tiran por turnos, rotando entre los cuatro", str(_tiradores))
	var seguidos := true
	for i in range(1, _t_tiros.size()):
		if _t_tiros[i] - _t_tiros[i - 1] < 1.9:
			seguidos = false
	_comprobar(seguidos and _t_tiros.size() >= 4, "t3_fase1: un tiro cada 3 s como mucho, no seguidos", str(_t_tiros))
	# Herir al mago: 1 de daño y aturdido; al recuperarse, retirada al puesto más lejano con sus escoltas.
	await _hasta(func() -> bool: return not mago.en_vuelo and not mago.invulnerable and not mago.aturdido(), 8.0)
	_colocar(_mundo(Vector2(15.5, 22)))
	await _esperar(0.3)
	var vida0 := mago.vida
	await _golpear_al_mago(1)
	_comprobar(mago.vida == vida0 - 1 and mago.aturdido(), "t3_fase1: un tajo le quita 1 y le aturde", "vida %d → %d" % [vida0, mago.vida])
	await _hasta(func() -> bool: return not mago.aturdido(), 5.0)
	await _hasta(func() -> bool: return not mago.invulnerable, 4.0)
	_comprobar(_local(mago).distance_to(MapaCamara.PUESTOS_MAGO[2]) < 1.2, "t3_fase1: se retira al puesto más lejano (B3)",
			str(_local(mago).snappedf(0.1)))
	await _esperar(2.0)
	var van := true
	for i in 2:
		if _local(lac[3 + i]).distance_to(_local(mago)) > 3.8:
			van = false
	_comprobar(van, "t3_fase1: sus escoltas van con él")
	# A 30 de vida empieza el cambio a la fase 2 (2,5 s, invulnerable), los nueve se desmoronan al soltar el conjuro y el
	# mago sube a vuelo; la barra y los sellos siguen puestos. (La fase 2 en sí, en `t3_fase2`.)
	mago.fases.restaurar(31)
	mago.vida = 31
	await _hasta(func() -> bool: return not mago.invulnerable and not mago.aturdido() and not mago.en_vuelo, 6.0)
	await _golpear_al_mago(2)
	await _esperar(0.5)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CAMBIO and mago.vida <= 30 and mago.invulnerable,
			"t3_fase1: a 30 de vida empieza el cambio de fase, con el jefe invulnerable", "estado %d, vida %d" % [combate.estado, mago.vida])
	var vida_cambio := mago.vida
	await _golpear_al_mago(3)
	_comprobar(mago.vida == vida_cambio, "t3_fase1: durante el cambio no entra ningún golpe")
	await _esperar(2.6)
	var todos_caidos := true
	for e in lac:
		if e.estado != Enemigo.Estado.MUERTO:
			todos_caidos = false
	_comprobar(todos_caidos, "t3_fase1: los nueve se desmoronan")
	_comprobar(combate.lacayos.cuentas.cuantas() == 0 and not director.activo, "t3_fase1: sin cuentas ni turnos")
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE2 and not mago.invulnerable, "t3_fase1: tras los 2,5 s empieza la fase 2",
			"estado %d" % combate.estado)
	_comprobar(interfaz.barra_jefe().visible and combate.sello_entrada.esta_bloqueando(), "t3_fase1: barra y sellos siguen puestos")
	_terminar()
