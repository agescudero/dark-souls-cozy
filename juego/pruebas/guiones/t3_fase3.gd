extends "res://pruebas/piloto/piloto_camara.gd"
## La fase 3 del mago negro en la cámara de la llama (tarea t3-fases-vuelo, ⑦): a 20 de vida, cambio de 2,5 s con temblor de cámara
## y los cuatro braseros a violeta; luego vuela a una esquina al azar sin repetir (con diagonales) y suelta una ráfaga de tres
## bolas a 10,5 m/s con 0,65 s entre una y otra; las tres se pueden devolver seguidas y le quitan 2, 1 y 1.

var _bolas: Array[BolaFuego] = []
var _t_bolas: Array[float] = []
var _bolas_en_cambio := 0
var _temblor_max := 0.0
var _en_cambio := false


func limite_s() -> float:
	return 150.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _en_cambio and jugador and jugador.camara:
		_temblor_max = maxf(_temblor_max, absf(jugador.camara.h_offset) + absf(jugador.camara.v_offset))


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	var mago := combate.mago
	var vuelo := combate.vuelo
	vuelo.azar.seed = 5  # 3, 1, 3, 0, 2, 3, 1, 3, 2: pasa por las cuatro y con diagonales
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 18.5)))
	await _esperar(0.3)
	mago.bola_lanzada.connect(func(b: BolaFuego) -> void:
		_bolas.append(b)
		_t_bolas.append(_reloj)
		if combate.estado == CombateMagoNegro.Estado.CAMBIO:
			_bolas_en_cambio += 1)
	# Fase 2 (de paso), y a 20 de vida el cambio a la 3.
	await _cruzar_a(2)
	await _hasta_estado(CombateMagoNegro.Estado.FASE2, 6.0)
	await _esperar(0.5)
	_bolas.clear()
	_t_bolas.clear()
	_bolas_en_cambio = 0
	await _cruzar_a(3)
	_en_cambio = true
	var t_cambio := _reloj
	await _esperar(0.3)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CAMBIO and mago.invulnerable, "t3_fase3: a 20 de vida empieza el cambio, con el jefe invulnerable",
			"estado %d" % combate.estado)
	await _hasta_estado(CombateMagoNegro.Estado.FASE3, 6.0)
	_en_cambio = false
	_comprobar(absf((_reloj - t_cambio) - 2.5) < 0.45, "t3_fase3: el cambio dura 2,5 s", "%.2f s" % (_reloj - t_cambio))
	_comprobar(_bolas_en_cambio == 0, "t3_fase3: sin fuego durante el cambio")
	_comprobar(_temblor_max > 0.005, "t3_fase3: tiembla la cámara", "%.4f" % _temblor_max)
	await _esperar(1.0)
	var violeta := true
	for l in vuelo.braseros.luces:
		violeta = violeta and absf(l.light_color.r - BraserosCamara.VIOLETA.r) + absf(l.light_color.g - BraserosCamara.VIOLETA.g) + absf(l.light_color.b - BraserosCamara.VIOLETA.b) < 0.3
	_comprobar(violeta and vuelo.braseros.violeta, "t3_fase3: los cuatro braseros pasan a violeta")
	_comprobar(is_equal_approx(mago.vel_bola, 10.5), "t3_fase3: sus bolas van a 10,5 m/s", str(mago.vel_bola))

	# Vuelos al azar sin repetir, con diagonales; ráfagas de tres con 0,65 s.
	vuelo.historial.clear()
	_bolas.clear()
	_t_bolas.clear()
	var d0 := vuelo.disparos
	await _hasta(func() -> bool: return vuelo.disparos >= d0 + 8, 60.0)
	var h := vuelo.historial
	var repite := false
	var diagonales := 0
	var lados := 0
	for i in range(1, h.size()):
		if h[i] == h[i - 1]:
			repite = true
		if PlanEsquinas.es_diagonal(h[i - 1], h[i]):
			diagonales += 1
		else:
			lados += 1
	_comprobar(h.size() >= 7 and not repite, "t3_fase3: nunca repite esquina", str(h))
	_comprobar(diagonales >= 1 and lados >= 1, "t3_fase3: vuela por los lados y en diagonal", "%d diagonales, %d lados" % [diagonales, lados])
	var ok_rafaga := _bolas.size() >= 6
	var desv := 0.0
	for i in range(0, _bolas.size() - 2, 3):
		desv = maxf(desv, maxf(absf((_t_bolas[i + 1] - _t_bolas[i]) - 0.65), absf((_t_bolas[i + 2] - _t_bolas[i + 1]) - 0.65)))
	_comprobar(ok_rafaga and desv < 0.12, "t3_fase3: ráfagas de tres con 0,65 s entre bolas", "%d bolas, desvío %.2f s" % [_bolas.size(), desv])
	var tandas := _t_bolas.size() / 3
	var ciclo_ok := tandas >= 2
	var maxc := 0.0
	for i in range(1, tandas):
		maxc = maxf(maxc, absf((_t_bolas[i * 3] - _t_bolas[(i - 1) * 3]) - 4.0))
	_comprobar(ciclo_ok and maxc < 1.0, "t3_fase3: ciclo de unos 4 s por ráfaga", "desvío máximo %.2f s" % maxc)

	# Las tres de una ráfaga se devuelven seguidas: 2, 1 y 1.
	jugador.invulnerable_guion = false
	_guardia_contra_el_jefe()
	await _hasta(func() -> bool: return mago.en_vuelo, 8.0)  # ya vuela a la siguiente esquina: la próxima ráfaga es la que se devuelve
	_pegarse_al_jefe(3.0)
	_bolas.clear()
	var vida0 := mago.vida
	var devueltas := 0
	jugador.proyectil_devuelto.connect(func() -> void: devueltas += 1)
	for i in 3:
		await _hasta(func() -> bool: return _bolas.size() > i, 10.0)
		await _esperar_cerca(_bolas[i], 1.5)
		await _pulsar(&"atacar")
	await _esperar(3.5)
	_comprobar(mago.vida == vida0 - 4, "t3_fase3: las tres devueltas le llegan y quitan 2, 1 y 1", "vida %d → %d, devueltas %d" % [vida0, mago.vida, devueltas])
	Input.action_release(&"defender")
	_terminar()
