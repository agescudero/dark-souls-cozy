extends "res://pruebas/piloto/piloto.gd"
## Santuario, ⑥ la emboscada de la plaza (tarea t2-emboscada, CA2 y CA5–CA11). El caballero, invulnerable, se queda
## quieto tras cruzar la línea z = 27 y se mira lo que hacen F1–F4:
##   - antes del trigger nadie se mueve y F2–F4 duermen en las bocas de las tres salidas (oeste, este, sur); cruzarlo lo
##     dispara una sola vez: F1 sale de su puesto, F2, F3 y F4 empiezan a alzarse a la vez a los 0,6 s y el encuadre se abre
##     un 15 % (tarea pulido-tutorial: cierran las salidas y se estrechan hacia el centro, Esqueleto.ACORRALAR);
##   - ya de pie avanzan despacio (≈ 0,8 m/s) hacia el caballero y se acercan a él;
##   - nunca hay dos atacando a la vez, entre ataques de miembros distintos pasan ≥ 0,9 s y al menos un tajo sale por
##     el lado (> 60° del frente del caballero);
##   - fuera de la zona vuelven a su puesto sin recuperar vida;
##   - se mata a F2, F3 y F4 peleando; F1 cae con morir_ya (su escudo no es lo que se prueba aquí): suelta una llamita,
##     solo él, y el encuadre vuelve al normal.

var nivel: NivelTutorial
var combates: TramoRuinasCombates
var _ataques: Array = []  ## [segundos, nombre, grados desde el frente del caballero]
var _max_atacando := 0
var _t := 0.0


func limite_s() -> float:
	return 200.0


func inicio() -> Vector3:
	return _mundo(Vector2(32, 30))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, 2.5, w.y)


func _todos() -> Array[Esqueleto]:
	return [combates.f1, combates.f2, combates.f3, combates.f4]


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	combates = nivel.santuario.combates
	jugador._t_gracia = 300.0
	await _esperar(0.5)
	for e: Esqueleto in _todos():
		e.ataque_empezado.connect(_al_empezar_ataque.bind(e))
	var f1 := combates.f1
	var f2 := combates.f2
	var f3 := combates.f3
	var f4 := combates.f4
	var puesto1 := f1.global_position

	# --- Antes del trigger ---
	_comprobar(f1.con_escudo and not f2.con_escudo and not f3.con_escudo and not f4.con_escudo,
			"t2_emboscada: F1 lleva escudo; F2, F3 y F4 no")
	_comprobar(f1.esta_vivo() and f2.esta_dormido() and f3.esta_dormido() and f4.esta_dormido(),
			"t2_emboscada: F1 espera de pie y F2, F3 y F4 duermen")
	_comprobar(f2.grupo_ataque == &"t2_plaza" and f2.tactica == Esqueleto.Tactica.ACORRALAR
			and f3.tactica == Esqueleto.Tactica.ACORRALAR and f4.tactica == Esqueleto.Tactica.ACORRALAR
			and f1.tactica == Esqueleto.Tactica.NINGUNA, "t2_emboscada: F2, F3 y F4 acorralan; F1 no")
	for i in 3:
		var e: Esqueleto = [f2, f3, f4][i]
		var casa := Vector2(e._casa.x, e._casa.z) - Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
		_comprobar(casa.distance_to(MapaRuinas.PLAZA_SALIDAS[i]) < 0.05, "t2_emboscada: %s duerme en la boca de su salida" % e.name, str(casa))
	await _esperar(1.0)
	_comprobar(not combates.plaza_activada and f1.estado == Enemigo.Estado.REPOSO
			and f1.global_position.distance_to(puesto1) < 0.1 and not combates.combate_activo,
			"t2_emboscada: sin cruzar la línea no pasa nada (F1 quieto, sin zoom)")

	# --- El trigger ---
	var t := 0.0
	while not combates.plaza_activada and t < 6.0:
		_mover(Vector3(0.0, 0.0, -0.7) + Vector3(0.0, 0.0, 0.0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	var x_cruce := jugador.global_position.x - MapaRuinas.DESPLAZAMIENTO.x
	_comprobar(combates.plaza_activada and x_cruce >= 28.0 and x_cruce <= 40.0,
			"t2_emboscada: cruzar la línea z = 27 dispara la emboscada", "x %.1f" % x_cruce)
	_t = 0.0
	var f1_salio := false
	var t_alzan := {&"F2": -1.0, &"F3": -1.0, &"F4": -1.0}
	var en_salida := {&"F2": 9.0, &"F3": 9.0, &"F4": 9.0}
	var zoom_ok := false
	var dist_inicial := {}
	var p_antes := {}
	var vel_marcha := {&"F2": 0.0, &"F3": 0.0, &"F4": 0.0}
	while _t < 8.0:
		await get_tree().physics_frame
		_t += get_physics_process_delta_time()
		jugador._t_gracia = 300.0
		f1_salio = f1_salio or f1.estado == Enemigo.Estado.GUION
		for i in 3:
			var e: Esqueleto = [f2, f3, f4][i]
			if t_alzan[e.name] < 0.0 and e.modelo.visible:
				t_alzan[e.name] = _t
				var c := Vector2(e.global_position.x, e.global_position.z) - Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
				en_salida[e.name] = c.distance_to(MapaRuinas.PLAZA_SALIDAS[i])
			# marcha: lo que se mueve en 1 s, de pie y persiguiendo (antes de acechar)
			if _t > 2.2 and _t < 3.2:
				if not p_antes.has(e.name):
					p_antes[e.name] = e.global_position
				if e.estado == Enemigo.Estado.PERSEGUIR:
					vel_marcha[e.name] = maxf(vel_marcha[e.name], e.global_position.distance_to(p_antes[e.name]) / (_t - 2.2 + 0.001))
			if _t > 2.2 and not dist_inicial.has(e.name):
				dist_inicial[e.name] = e.global_position.distance_to(jugador.global_position)
		zoom_ok = zoom_ok or is_equal_approx(jugador.camara.factor_zoom, combates.zoom_emboscada)
		_contar_atacando()
		if _t > 1.2 and not _foto_hecha:
			_foto_hecha = true
			await _foto("emboscada_alzandose")
	_comprobar(f1_salio, "t2_emboscada: F1 sale de su puesto por su recorrido")
	_comprobar(absf(t_alzan[&"F2"] - 0.6) < 0.15 and absf(t_alzan[&"F3"] - 0.6) < 0.15 and absf(t_alzan[&"F4"] - 0.6) < 0.15,
			"t2_emboscada: F2, F3 y F4 empiezan a alzarse a la vez, a los 0,6 s",
			"F2 %.2f s, F3 %.2f s, F4 %.2f s" % [t_alzan[&"F2"], t_alzan[&"F3"], t_alzan[&"F4"]])
	_comprobar(en_salida[&"F2"] < 0.5 and en_salida[&"F3"] < 0.5 and en_salida[&"F4"] < 0.5,
			"t2_emboscada: se alzan en la boca de su salida (oeste, este y sur)",
			"F2 %.2f m, F3 %.2f m, F4 %.2f m" % [en_salida[&"F2"], en_salida[&"F3"], en_salida[&"F4"]])
	_comprobar(zoom_ok and combates.combate_activo, "t2_emboscada: el encuadre se abre un 15 % durante el combate",
			"factor %.3f" % jugador.camara.factor_zoom)
	_comprobar(f2.esta_vivo() and f3.esta_vivo() and f4.esta_vivo() and f2.collision_layer == Capas.ENEMIGOS,
			"t2_emboscada: ya de pie, F2, F3 y F4 pelean")
	var marcha_ok := true
	for e: Esqueleto in [f2, f3, f4]:
		if vel_marcha[e.name] > 0.0:
			marcha_ok = marcha_ok and vel_marcha[e.name] < 1.1
	_comprobar(marcha_ok and (vel_marcha[&"F2"] > 0.3 or vel_marcha[&"F3"] > 0.3),
			"t2_emboscada: avanzan despacio hacia el caballero (≈ 0,8 m/s, no a la carrera de 2,3)",
			"F2 %.2f, F3 %.2f, F4 %.2f m/s" % [vel_marcha[&"F2"], vel_marcha[&"F3"], vel_marcha[&"F4"]])
	var mas_cerca := 0
	for e: Esqueleto in [f2, f3, f4]:
		if e.global_position.distance_to(jugador.global_position) < float(dist_inicial[e.name]) - 0.5:
			mas_cerca += 1
	_comprobar(mas_cerca >= 2, "t2_emboscada: el cerco se cierra (≥ 2 de los 3 están más cerca que al alzarse)", "%d" % mas_cerca)
	await _foto("emboscada_cerco")

	# --- Los tajos, con el caballero quieto ---
	var antes := jugador.global_position
	_comprobar(f4.esta_vivo() and f4.grupo_ataque == &"t2_plaza" and f4.zona == &"t2_plaza",
			"t2_emboscada: F4, ya de pie, es de la plaza y del grupo")
	await _foto("emboscada_f4")
	t = 0.0
	while t < 14.0 and _ataques.size() < 6:
		jugador._t_gracia = 300.0
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		_contar_atacando()
	_comprobar(_ataques.size() >= 4, "t2_emboscada: la emboscada ataca (≥ 4 tajos en total)", "%d" % _ataques.size())
	_comprobar(_max_atacando <= 1, "t2_emboscada: nunca hay dos atacando a la vez", "máx. %d" % _max_atacando)
	var rapido := 99.0
	for i in range(1, _ataques.size()):
		if _ataques[i][1] != _ataques[i - 1][1]:
			rapido = minf(rapido, _ataques[i][0] - _ataques[i - 1][0])
	_comprobar(rapido >= 0.85, "t2_emboscada: entre tajos de miembros distintos pasan ≥ 0,9 s", "mín. %.2f s" % rapido)
	var lateral := _ataques.any(func(a: Array) -> bool: return a[2] > 60.0 and a[1] != &"F1")
	_comprobar(lateral, "t2_emboscada: al menos un tajo sale por el lado (> 60° del frente del caballero)",
			str(_ataques.map(func(a: Array) -> String: return "%s %.0f°" % [a[1], a[2]])))
	_comprobar(antes.distance_to(jugador.global_position) < 3.0, "t2_emboscada: nadie le ha empujado lejos (invulnerable)")

	# --- Salir de la zona: vuelven a su puesto sin recuperar vida ---
	f2.vida = 2
	f3.vida = 2
	_colocar(_mundo(Vector2(33.5, 34.5)))
	await _esperar(10.0)
	var en_puesto := true
	for e: Esqueleto in [f2, f3, f4]:
		var casa := Vector2(e._casa.x, e._casa.z)
		en_puesto = en_puesto and Vector2(e.global_position.x, e.global_position.z).distance_to(casa) < 1.0
	_comprobar(en_puesto, "t2_emboscada: fuera de la zona vuelven a su puesto", ", ".join([f2, f3, f4].map(func(e: Esqueleto) -> String: return "%s a %.1f m" % [e.name, Vector2(e.global_position.x - e._casa.x, e.global_position.z - e._casa.z).length()])))
	_comprobar(f2.vida == 2 and f3.vida == 2, "t2_emboscada: y no recuperan vida", "F2 %d, F3 %d" % [f2.vida, f3.vida])
	var casa4 := Vector2(f4._casa.x, f4._casa.z) - Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	_comprobar(casa4.distance_to(MapaRuinas.PLAZA_SALIDAS[2]) < 0.05, "t2_emboscada: el puesto de F4 es la salida sur", str(casa4))

	# --- Matarlos: peleando los de sin escudo; F1, con morir_ya ---
	_colocar(_mundo(Vector2(34, 27.5)))
	t = 0.0
	while t < 50.0 and (f2.estado != Enemigo.Estado.MUERTO or f3.estado != Enemigo.Estado.MUERTO
			or f4.estado != Enemigo.Estado.MUERTO):
		jugador._t_gracia = 300.0
		var cerca: Esqueleto = null
		for e: Esqueleto in [f2, f3, f4]:
			if e.estado != Enemigo.Estado.MUERTO and (cerca == null
					or e.global_position.distance_to(jugador.global_position)
					< cerca.global_position.distance_to(jugador.global_position)):
				cerca = e
		await _acosar(cerca)
		t += 0.3
	_mover(Vector3.ZERO)
	_comprobar(f2.estado == Enemigo.Estado.MUERTO and f3.estado == Enemigo.Estado.MUERTO
			and f4.estado == Enemigo.Estado.MUERTO, "t2_emboscada: se puede matar a F2, F3 y F4 peleando", "%.0f s" % t)
	await _esperar(0.3)
	_comprobar(combates.combate_activo, "t2_emboscada: con F1 vivo el encuadre sigue abierto")
	var antes_llamitas := _llamitas()
	_comprobar(antes_llamitas.is_empty(), "t2_emboscada: F2, F3 y F4 no sueltan llamita")
	var donde := Vector2(f1.global_position.x, f1.global_position.z)
	f1.morir_ya()
	await _esperar(1.0)
	var llamitas := _llamitas()
	_comprobar(llamitas.size() == 1 and llamitas[0].name == &"LlamitaF1" and llamitas[0].valor == 1
			and Vector2(llamitas[0].global_position.x, llamitas[0].global_position.z).distance_to(donde) < 1.0,
			"t2_emboscada: F1 suelta una llamita (vale 1), donde cae", str(llamitas.size()))
	_comprobar(not combates.combate_activo and is_equal_approx(jugador.camara.factor_zoom, 1.0),
			"t2_emboscada: muertos todos, el encuadre vuelve al normal", "factor %.3f" % jugador.camara.factor_zoom)
	_terminar()


var _foto_hecha := false


func _llamitas() -> Array:
	return combates.get_children().filter(func(n: Node) -> bool: return n is LlamaEsperanza)


func _contar_atacando() -> void:
	var n := 0
	for e: Esqueleto in _todos():
		if e.estado == Enemigo.Estado.ATAQUE:
			n += 1
	_max_atacando = maxi(_max_atacando, n)


func _al_empezar_ataque(e: Esqueleto) -> void:
	var a := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
	var grados := rad_to_deg(acos(clampf(a.normalized().dot(jugador.frente_visual()), -1.0, 1.0)))
	_ataques.append([float(Engine.get_physics_frames()) / Engine.physics_ticks_per_second, e.name, grados])
	print("  tajo de %s a %.0f° del frente del caballero" % [e.name, grados])


func _acosar(e: Esqueleto) -> void:
	var d := e.global_position - jugador.global_position
	d.y = 0.0
	if d.length() > 1.1:
		_mover(d.normalized())
		await _esperar(0.3)
	else:
		_mover(d.normalized() * 0.15)
		await _pulsar(&"atacar")
		_mover(Vector3.ZERO)
		await _esperar(0.25)
