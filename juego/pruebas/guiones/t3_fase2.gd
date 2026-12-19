extends "res://pruebas/piloto/piloto_camara.gd"
## La fase 2 del mago negro en la cámara de la llama (tarea t3-fases-vuelo, ⑥): a 30 de vida, cambio de 2,5 s (invulnerable, sin
## fuego; al soltar el conjuro los esqueletos se desmoronan y él sube a 2,2 m) y luego vuela de brasero en brasero en orden
## (la primera, la más alejada del caballero), una bola por esquina cada 3,6 s; se salta la esquina que tenga al caballero a menos
## de 4 m; el brasero de destino llamea 0,5 s antes de que llegue; una bola devuelta de verdad le llega aunque eche a volar y le quita 2;
## y tras 4 paradas sin devolver sale el recordatorio de devolver.

var _bolas: Array[float] = []  ## instantes de cada bola del jefe
var _llegadas: Array[float] = []  ## instantes en que acaba cada vuelo
var _llameos: Array[float] = []
var _esquinas: Array[int] = []
var _t0 := 0.0
var _bolas_en_cambio := 0
var _llameos_vistos := 0
var _ultima_bola: BolaFuego


func limite_s() -> float:
	return 150.0


func _physics_process(delta: float) -> void:
	super(delta)
	if combate and combate.vuelo and combate.vuelo.braseros.llameos > _llameos_vistos:
		_llameos_vistos = combate.vuelo.braseros.llameos
		_llameos.append(_reloj)


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	var mago := combate.mago
	var vuelo := combate.vuelo
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(18, 21)))  # lejos de todas las esquinas: la más alejada es P2
	await _esperar(0.3)
	mago.bola_lanzada.connect(func(_b: BolaFuego) -> void:
		_bolas.append(_reloj)
		_ultima_bola = _b
		if combate.estado == CombateMagoNegro.Estado.CAMBIO:
			_bolas_en_cambio += 1)
	mago.ha_llegado.connect(func() -> void: _llegadas.append(_reloj))
	vuelo.esquina_elegida.connect(func(i: int) -> void: _esquinas.append(i))

	# 1. El cambio a la fase 2: 2,5 s, invulnerable y sin fuego; los nueve se desmoronan y sube a 2,2 m.
	await _cruzar_a(2)
	var t_cambio := _reloj
	await _esperar(0.3)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CAMBIO and mago.invulnerable, "t3_fase2: a 30 de vida empieza el cambio, con el jefe invulnerable",
			"estado %d" % combate.estado)
	var vida_c := mago.vida
	await _golpear_al_mago(2)
	_comprobar(mago.vida == vida_c, "t3_fase2: durante el cambio los golpes rebotan")
	await _hasta_estado(CombateMagoNegro.Estado.FASE2, 6.0)
	var dur := _reloj - t_cambio
	_comprobar(absf(dur - 2.5) < 0.45, "t3_fase2: el cambio dura 2,5 s", "%.2f s" % dur)
	_comprobar(_bolas_en_cambio == 0 and _bolas.is_empty(), "t3_fase2: sin fuego durante el cambio")
	var todos := true
	for e in combate.lacayos.lacayos:
		todos = todos and e.estado == Enemigo.Estado.MUERTO
	_comprobar(todos, "t3_fase2: los esqueletos se desmoronan")
	_t0 = _reloj
	var alto_max := 0.0
	var tt := 0.0
	while tt < 3.0:
		await get_tree().physics_frame
		tt += get_physics_process_delta_time()
		alto_max = maxf(alto_max, mago.global_position.y - combate.to_global(Vector3(0, MapaCamara.ALTURA_CAMARA, 0)).y)
	_comprobar(alto_max > 2.0, "t3_fase2: vuela a 2,2 m", "%.2f m" % alto_max)

	# 2. Orden de esquinas, una bola por esquina y ciclo de 3,6 s.
	var n0 := _bolas.size()
	await _hasta(func() -> bool: return _bolas.size() >= n0 + 4, 30.0)
	var hist := vuelo.historial
	_comprobar(hist.size() >= 4 and hist[0] == 1, "t3_fase2: la primera esquina es la más alejada del caballero (P2)", str(hist))
	var orden := true
	for i in range(1, mini(hist.size(), 6)):
		orden = orden and hist[i] == (hist[i - 1] + 1) % 4
	_comprobar(orden, "t3_fase2: P1 → P2 → P3 → P4 en orden", str(hist))
	var ciclos_ok := _bolas.size() >= 3
	var maxd := 0.0
	for i in range(1, _bolas.size()):
		maxd = maxf(maxd, absf((_bolas[i] - _bolas[i - 1]) - 3.6))
	ciclos_ok = ciclos_ok and maxd < 0.35
	_comprobar(ciclos_ok, "t3_fase2: una bola cada 3,6 s (una por esquina)", "desvío máximo %.2f s sobre %d bolas" % [maxd, _bolas.size()])
	var por_esquina := vuelo.disparos
	_comprobar(por_esquina == hist.size() or por_esquina == hist.size() - 1, "t3_fase2: una bola por esquina", "%d bolas, %d esquinas" % [por_esquina, hist.size()])

	# 3. El brasero de destino llamea 0,5 s antes de llegar.
	var buenos := 0
	var ultimo_ok := false
	for i in range(_llameos.size()):
		for l in _llegadas:
			if l > _llameos[i] and l - _llameos[i] < 1.0:
				buenos += 1
				ultimo_ok = absf((l - _llameos[i]) - 0.5) < 0.15
				break
	_comprobar(buenos >= 3 and ultimo_ok, "t3_fase2: el brasero llamea 0,5 s antes de que llegue", "%d llameos con su llegada" % buenos)

	# 4. Salto de esquina: con el caballero junto a la esquina que toca, se la salta.
	await _hasta(func() -> bool: return not mago.en_vuelo, 6.0)
	var actual := vuelo.esquina
	var toca := (actual + 1) % 4
	var salto_a := (actual + 2) % 4
	var p: Vector2 = MapaCamara.BRASEROS[toca]
	_colocar(_mundo(p.move_toward(MapaCamara.CENTRO_SALA, 1.5)))
	var n_esq := _esquinas.size()
	await _hasta(func() -> bool: return _esquinas.size() > n_esq, 8.0)
	_comprobar(_esquinas.size() > n_esq and _esquinas[n_esq] == salto_a, "t3_fase2: se salta la esquina que tiene al caballero a menos de 4 m",
			"tocaba %d, fue a %d" % [toca, _esquinas[n_esq] if _esquinas.size() > n_esq else -1])
	_colocar(_mundo(Vector2(18, 21)))

	# 5. Recordatorio: cuatro bolas paradas sin devolver ninguna.
	jugador.invulnerable_guion = false
	_guardia_contra_el_jefe()
	var rec0 := combate.recordatorios
	await _hasta(func() -> bool:
		_guardia_contra_el_jefe_vida()
		return combate.recordatorios > rec0, 40.0)
	_comprobar(combate.recordatorios == rec0 + 1, "t3_fase2: tras 4 bolas paradas sin devolver, sale el recordatorio de devolver", str(combate.recordatorios))
	_comprobar(not combate.recordatorio.toca() and combate.recordatorio.paradas == 0, "t3_fase2: y las cuentas vuelven a cero")

	# 6. Una bola devuelta de verdad le llega si se está cerca de él (no le persigue), y le quita 2.
	_pegarse_al_jefe(3.0)
	_ultima_bola = null
	await _hasta(func() -> bool: return _ultima_bola != null, 8.0)
	var bola := _ultima_bola
	var vida0 := mago.vida
	await _esperar_cerca(bola, 1.5)
	var t_parry := _reloj
	await _pulsar(&"atacar")
	var t_impacto := -1.0
	var tt2 := 0.0
	while tt2 < 6.0 and mago.vida == vida0:
		await get_tree().physics_frame
		tt2 += get_physics_process_delta_time()
	if mago.vida < vida0:
		t_impacto = _reloj
	_comprobar(mago.vida == vida0 - 2, "t3_fase2: la bola devuelta le llega y le quita 2", "vida %d → %d" % [vida0, mago.vida])
	_comprobar(t_impacto > 0.0 and t_impacto - t_parry < 3.0, "t3_fase2: le llega a tiempo (se mide el tiempo desde el parry)",
			"%.2f s" % (t_impacto - t_parry))
	print("t3_fase2 · devuelta: %.2f s del parry al impacto" % (t_impacto - t_parry))
	Input.action_release(&"defender")
	_terminar()


func _guardia_contra_el_jefe_vida() -> void:
	jugador.vida = jugador.vida_max()
