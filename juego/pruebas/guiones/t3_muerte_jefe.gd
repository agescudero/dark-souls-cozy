extends "res://pruebas/piloto/piloto_camara.gd"
## Morir contra el mago negro (tarea t3-ritual-fase1): al reaparecer, la cámara de la llama vuelve entera al principio
## (los nueve en pie en el corro, el jefe de espaldas con la vida llena, sin barra, sin aviso, sin proyectiles, sin cuentas,
## el sello de entrada abierto y el de salida ardiendo) y al volver a cruzar el umbral solo hay entrada corta (sin
## cinemática). Vale en plena fase 1, en pleno cambio de fase y en las fases 2, 3 y 4 (vuelo).

var _reapariciones := 0


func limite_s() -> float:
	return 330.0


func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 10.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_reapariciones > antes, "t3_muerte_jefe: tras morir, reaparece", "%.1f s" % t)
	await _esperar(0.5)


func _comprobar_reinicio(cual: String) -> void:
	var mago := combate.mago
	var en_corro := true
	for i in 9:
		var e := combate.lacayos.lacayos[i]
		if e.estado != Enemigo.Estado.GUION or _local(e).distance_to(MapaCamara.LACAYOS[i][2]) > 0.4 or e.vida != e.vida_maxima:
			en_corro = false
	_comprobar(combate.estado == CombateMagoNegro.Estado.ESPERA, "t3_muerte_jefe (%s): la sala vuelve a la espera" % cual,
			"estado %d" % combate.estado)
	_comprobar(en_corro, "t3_muerte_jefe (%s): los nueve, en pie en el corro con la vida llena" % cual)
	_comprobar(mago.vida == mago.vida_maxima and mago.objetivo == null and mago.invulnerable
			and _local(mago).distance_to(MapaCamara.MAGO_CORRO) < 0.4, "t3_muerte_jefe (%s): el jefe, con la vida llena, de espaldas en el corro" % cual,
			"vida %d, en %s" % [mago.vida, str(_local(mago).snappedf(0.1))])
	_comprobar(not interfaz.barra_jefe().visible, "t3_muerte_jefe (%s): sin barra de jefe" % cual)
	_comprobar(combate.proyectiles_en_vuelo() == 0 and combate.lacayos.cuentas.cuantas() == 0, "t3_muerte_jefe (%s): sin proyectiles ni cuentas" % cual)
	_comprobar(not combate.sello_entrada.esta_bloqueando() and combate.sello_salida.esta_bloqueando(),
			"t3_muerte_jefe (%s): entrada abierta y salida ardiendo" % cual)
	_comprobar(not combate.lacayos.director.activo, "t3_muerte_jefe (%s): el director de tiros, parado" % cual)
	_comprobar(_local(jugador).y > 27.0, "t3_muerte_jefe (%s): el caballero reaparece fuera de la sala" % cual)
	_comprobar(EstadoJuego.cinematica_mago_vista, "t3_muerte_jefe (%s): la cinemática sigue contando como vista" % cual)
	var vuelo := combate.vuelo
	_comprobar(not jugador.camara.en_duelo() and vuelo.fase == 0 and not vuelo.braseros.violeta and is_equal_approx(mago.vel_bola, 9.0),
			"t3_muerte_jefe (%s): sin cámara de duelo, braseros naranja y bolas a 9 m/s" % cual)
	var naranja := true
	for l in vuelo.braseros.luces:
		naranja = naranja and absf(l.light_color.r - LuzParpadeo.COLOR.r) + absf(l.light_color.g - LuzParpadeo.COLOR.g) + absf(l.light_color.b - LuzParpadeo.COLOR.b) < 0.1
	_comprobar(naranja, "t3_muerte_jefe (%s): las luces de los braseros, otra vez naranjas" % cual)


func guion() -> void:
	await _preparar()
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"avance", Transform3D(Basis.IDENTITY, _mundo(Vector2(20, 31.0))))
	await _empezar_combate()  # primera vez: cinemática entera
	var mago := combate.mago
	var lac := combate.lacayos.lacayos
	combate._siguiente_bola = 3.0
	# 1. Morir en plena fase 1, con caídos, el mago herido y una bola en camino.
	await _matar(lac[0])
	await _matar(lac[1])
	await _mago_herible()
	await _golpear_al_mago()
	_comprobar(mago.vida < mago.vida_maxima, "t3_muerte_jefe: (preparación) el mago está herido")
	await _esperar(1.0)
	await _morir_y_reaparecer()
	await _comprobar_reinicio("fase 1")
	# 2. Volver a cruzar: entrada corta, sin cinemática.
	jugador.invulnerable_guion = false
	await _andar_local(Vector2(20, 24.2), 10.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.ENTRADA or combate.estado == CombateMagoNegro.Estado.FASE1,
			"t3_muerte_jefe: al volver, entrada corta y no cinemática", "estado %d" % combate.estado)
	await _hasta(func() -> bool: return combate.estado == CombateMagoNegro.Estado.FASE1, 4.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE1 and jugador.con_control(), "t3_muerte_jefe: la fase 1 arranca enseguida, con control")
	_comprobar(mago.vida == mago.vida_maxima and interfaz.barra_jefe().visible and combate.sello_entrada.esta_bloqueando(),
			"t3_muerte_jefe: barra llena y sello de entrada ardiendo otra vez")
	# 3. Morir en pleno cambio de fase (a 30 de vida).
	jugador.invulnerable_guion = true
	await _mago_herible()
	mago.vida = 31
	mago.fases.restaurar(31)
	await _golpear_al_mago(2)
	await _esperar(1.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CAMBIO, "t3_muerte_jefe: (preparación) en pleno cambio a la fase 2 (a 30)", "estado %d" % combate.estado)
	jugador.invulnerable_guion = false
	await _morir_y_reaparecer()
	await _comprobar_reinicio("cambio a 30")
	# 4–6. Morir en las fases de vuelo: la cámara de duelo se acaba, los braseros vuelven a naranja y el jefe, al suelo y a 9 m/s.
	for f: int in [2, 3, 4]:
		jugador.invulnerable_guion = false
		await _andar_local(Vector2(20, 24.2), 10.0)
		await _hasta_estado(CombateMagoNegro.Estado.FASE1, 6.0)
		jugador.invulnerable_guion = true
		await _cruzar_a(f)
		await _hasta_estado((CombateMagoNegro.Estado.FASE2 + f - 2) as CombateMagoNegro.Estado, 8.0)
		await _esperar(1.5)
		_comprobar(combate.estado == (CombateMagoNegro.Estado.FASE2 + f - 2) and combate.vuelo.fase == f,
				"t3_muerte_jefe: (preparación) en pleno vuelo de la fase %d" % f, "estado %d" % combate.estado)
		jugador.invulnerable_guion = false
		await _morir_y_reaparecer()
		await _comprobar_reinicio("fase %d" % f)
	_terminar()
