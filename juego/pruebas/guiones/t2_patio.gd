extends "res://pruebas/piloto/piloto.gd"
## Santuario, ③ Patio de las raíces (tarea t2-emboscada, CA3 y CA4):
##   - P1 (con escudo) espera de pie mirando a la entrada; P2 (sin escudo) duerme enterrado, invisible y sin colisión.
##   - Antes de la zona no pasa nada; la primera vez que el caballero entra en t2_patio P2 se alza en 1,5 s (y no
##     ataca mientras sube), solo una vez.
##   - Los dos pelean (P1 acecha o persigue en cuanto se ve) y se les puede matar; sin llamitas ni zoom (solo la plaza).

var nivel: NivelTutorial
var combates: TramoRuinasCombates


func limite_s() -> float:
	return 120.0


func inicio() -> Vector3:
	return _mundo(Vector2(20, 46.8))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, 0.5, w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	combates = nivel.santuario.combates
	jugador._t_gracia = 120.0
	await _esperar(0.5)
	var p1 := combates.p1
	var p2 := combates.p2
	_comprobar(p1.esta_vivo() and p1.con_escudo and p1.zona == &"t2_patio" and p1.collision_layer == Capas.ENEMIGOS,
			"t2_patio: P1, con escudo, espera de pie en su zona")
	_comprobar(not p2.con_escudo and p2.zona == &"t2_patio", "t2_patio: P2 no tiene escudo y es de la zona")
	_comprobar(p2.esta_dormido() and not p2.modelo.visible and p2.collision_layer == 0,
			"t2_patio: P2 duerme enterrado (invisible, sin colisión)")
	var frente := p1.frente_visual()
	var a_entrada := (_mundo(MapaRuinas.PATIO_P1_MIRA) - p1.global_position) * Vector3(1, 0, 1)
	_comprobar(frente.dot(a_entrada.normalized()) > 0.95, "t2_patio: P1 mira a la entrada")
	_comprobar(not combates.patio_activado and p1.estado == Enemigo.Estado.REPOSO,
			"t2_patio: fuera de la zona no se mueve nadie")

	# Entrar en la zona: P2 se alza (se cuenta desde que se activa).
	var t := 0.0
	while not combates.patio_activado and t < 4.0:
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(combates.patio_activado, "t2_patio: al entrar en t2_patio se activa el combate")
	t = 0.0
	var ataco := false
	while p2.esta_dormido() and t < 3.0:
		ataco = ataco or p2.estado == Enemigo.Estado.ATAQUE
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(absf(t - 1.5) < 0.2, "t2_patio: P2 se alza en 1,5 s", "%.2f s" % t)
	_comprobar(not ataco and p2.esta_vivo() and p2.modelo.visible and p2.collision_layer == Capas.ENEMIGOS,
			"t2_patio: mientras sube no ataca; de pie se ve y se le puede golpear")
	await _foto("patio_alzado")

	# Los dos pelean.
	t = 0.0
	while p1.estado == Enemigo.Estado.REPOSO and t < 6.0:
		await _esperar(0.2)
		t += 0.2
	_comprobar(p1.estado != Enemigo.Estado.REPOSO, "t2_patio: P1 reacciona al caballero", "%.1f s" % t)
	await _foto("patio_pelea")
	t = 0.0
	while (p1.estado != Enemigo.Estado.MUERTO or p2.estado != Enemigo.Estado.MUERTO) and t < 60.0:
		jugador._t_gracia = 120.0
		var e := p2 if p2.estado != Enemigo.Estado.MUERTO else p1
		if p2.estado != Enemigo.Estado.MUERTO and p1.estado != Enemigo.Estado.MUERTO:
			e = p2  # primero el que no tiene escudo
		await _acosar(e)
		t += 0.3
	_mover(Vector3.ZERO)
	_comprobar(p1.estado == Enemigo.Estado.MUERTO and p2.estado == Enemigo.Estado.MUERTO,
			"t2_patio: se puede matar a los dos", "%.0f s" % t)
	await _esperar(0.5)
	var llamitas := combates.get_children().filter(func(n: Node) -> bool: return n is LlamaEsperanza)
	_comprobar(llamitas.is_empty(), "t2_patio: el patio no suelta llamitas")
	_comprobar(not combates.combate_activo and is_equal_approx(jugador.camara.factor_zoom, 1.0),
			"t2_patio: sin zoom de emboscada")
	# Una sola vez: salir y volver no repite nada (siguen muertos).
	_colocar(_mundo(Vector2(20, 46.8)))
	await _esperar(0.3)
	_colocar(_mundo(Vector2(26, 46.5)))
	await _esperar(0.5)
	_comprobar(p1.estado == Enemigo.Estado.MUERTO and p2.estado == Enemigo.Estado.MUERTO,
			"t2_patio: volver a entrar no los despierta (siguen muertos)")
	_terminar()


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
