extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos) por la senda alta: se sube por las dos rocas y desde su final se cae encima
## de los arqueros con el ataque en caída.


func guion() -> void:
	await _preparar()
	_sin_morir = true
	jugador.equipar_atuendo(&"caballero")
	await _activar(30.0)
	await _el_mago_tira_entre_salvas()
	await _subir()
	await _matar_al_mago()
	await _caer()
	await _reinicio_del_mago()
	_terminar()


func _subir() -> void:
	await _ir_a(_en(Vector2(52.6, 30.4)), 0.2, 5.0)
	await _saltar_a(_en(Vector2(52.2, 28.6), 2.8), 9.0)
	await _esperar(0.3)
	await _ir_a(_en(Vector2(52.9, 29.4), 2.9), 0.2, 2.0)
	await _saltar_a(_en(Vector2(50.9, 25.6), 3.6), 2.9)
	await _esperar(0.3)
	await _saltar_a(_en(Vector2(52.4, 22), 4.4), 3.0)
	await _esperar(0.3)
	_comprobar(absf(jugador.global_position.y - MapaDescenso.ALTURA_SENDA) < 0.15, "t5_muro_senda: por las dos rocas se sube a la senda",
			"en %s, y %.2f" % [_local(jugador.global_position), jugador.global_position.y])
	_comprobar(muro.reglas.estado != FormacionMuro.Estado.ROTO, "t5_muro_senda: estar en la senda no rompe el muro")


func _caer() -> void:
	await _esperar_estado(FormacionMuro.Estado.FIRME, 12.0)
	await _ir_a(_en(Vector2(55.0, 19), 4.4), 0.2, 6.0)
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.FIRME and muro.escudos_vivos() == 3,
			"t5_muro_senda: se llega al final de la senda con el muro entero")
	await _foto("desde_la_senda")
	_mover(Vector3(1, 0, 0))
	await _esperar(0.35)
	await _pulsar(&"saltar")
	await _esperar(0.4)  # ya sobre el vacío
	await _pulsar(&"atacar")
	_mover(Vector3.ZERO)
	await _esperar(1.0)
	await _foto("caida")
	var heridos := muro.arqueros.filter(func(a: Arquero) -> bool: return a.vida <= 1).size()
	print("  cae en %s; arqueros %s" % [_local(jugador.global_position), muro.arqueros.map(func(a: Arquero) -> int: return a.vida)])
	_comprobar(heridos >= 1, "t5_muro_senda: el ataque en caída da a un arquero por arriba")
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.ROTO, "t5_muro_senda: con el caballero detrás, el muro se rompe")
	var ganado: bool = await _vencer_con_espada()
	_comprobar(ganado, "t5_muro_senda: se vence a los siete", "quedan %d y %d" % [muro.escudos_vivos(), muro.arqueros_vivos()])
	print("  senda: %d rombos perdidos" % rombos)
	_comprobar(rombos >= 1, "t5_muro_senda: no sale gratis")


## Arriba, al final de la senda, un mago: su bola sale en el hueco entre las salvas.
func _el_mago_tira_entre_salvas() -> void:
	_comprobar(muro.mago.vida == 2 and absf(muro.mago.global_position.y - MapaDescenso.ALTURA_SENDA) < 0.2,
			"t5_muro_senda: un mago al final de la senda", "%s, y %.2f" % [_local(muro.mago.global_position), muro.mago.global_position.y])
	var bolas: Array[int] = []
	var flechas: Array[int] = []
	var al_lanzar := func(_b: BolaFuego) -> void: bolas.append(Engine.get_physics_frames())
	var al_soltar := func(_a: Enemigo) -> void: flechas.append(Engine.get_physics_frames())
	muro.mago.bola_lanzada.connect(al_lanzar)
	muro.director.tiro_soltado.connect(al_soltar)
	await _esperar(13.0)
	muro.mago.bola_lanzada.disconnect(al_lanzar)
	muro.director.tiro_soltado.disconnect(al_soltar)
	var cerca := INF
	for b in bolas:
		for f in flechas:
			cerca = minf(cerca, absi(b - f) / float(Engine.physics_ticks_per_second))
	_comprobar(bolas.size() >= 2 and flechas.size() >= 8, "t5_muro_senda: el mago tira mientras tiran los arqueros",
			"%d bolas, %d flechas" % [bolas.size(), flechas.size()])
	_comprobar(cerca >= 0.6, "t5_muro_senda: nunca suelta a la vez que las flechas", "%.2f s" % cerca)
	await _foto("mago")
	await _foto_mago()
	await _sus_bolas_llegan_abajo()


func _foto_mago() -> void:
	var antes := jugador.global_position
	_colocar(muro.mago.global_position + Vector3(-2.2, 0.1, 1.4))
	await _esperar(1.2)
	await _foto("mago_arriba")
	_colocar(antes)
	await _esperar(0.3)


## Desde arriba su bola no puede quedarse en el borde de su propia cornisa (lo que vio Álvaro jugando): en cada sitio por
## el que se anda, tira una de verdad y tiene que llegar hasta el caballero.
func _sus_bolas_llegan_abajo() -> void:
	var antes := jugador.global_position
	var sin_morir := _sin_morir
	var perdidos := rombos
	_sin_morir = true
	var cortas: Array[String] = []
	var tiradas: Array[BolaFuego] = []
	var al_lanzar := func(b: BolaFuego) -> void: tiradas.append(b)
	# Los del muro, fuera del camino: que las pare uno de ellos es fuego amigo, no la cornisa.
	var otros := muro._todos().filter(func(e: Enemigo) -> bool: return e != muro.mago)
	var capas := otros.map(func(e: Enemigo) -> int: return e.collision_layer)
	for e: Enemigo in otros:
		e.collision_layer = 0
	muro.mago.bola_lanzada.connect(al_lanzar)
	for p: Vector2 in [Vector2(58.5, 29), Vector2(62, 29), Vector2(60, 27), Vector2(58, 25), Vector2(56.5, 27),
			Vector2(62, 24), Vector2(60, 23), Vector2(57.5, 23), Vector2(62.5, 23)]:
		_colocar(_en(p))
		await _esperar(0.3)
		tiradas.clear()
		muro.mago._lanzar_bola()
		var b: BolaFuego = tiradas.back() if not tiradas.is_empty() else null
		var cerca := INF
		var ultimo := Vector3.ZERO
		while is_instance_valid(b) and not b.is_queued_for_deletion():
			ultimo = b.global_position
			cerca = minf(cerca, ultimo.distance_to(jugador.global_position + Vector3.UP * 0.45))
			await get_tree().physics_frame
		if cerca > 0.9:
			cortas.append("desde %s muere en %s, a %.1f m" % [p, _local(ultimo), cerca])
	muro.mago.bola_lanzada.disconnect(al_lanzar)
	for i: int in otros.size():
		(otros[i] as Enemigo).collision_layer = capas[i]
	_comprobar(cortas.is_empty(), "t5_muro_senda: sus bolas llegan abajo", "; ".join(cortas))
	_colocar(antes)
	_sin_morir = sin_morir
	rombos = perdidos
	await _esperar(0.3)


func _matar_al_mago() -> void:
	var t := 0.0
	while muro.mago.esta_vivo() and t < 12.0:
		var d := (muro.mago.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if d.length() > 1.1:
			_mover(d.normalized())
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		else:
			await _tajo(muro.mago.global_position)
			t += 0.3
	_mover(Vector3.ZERO)
	_comprobar(not muro.mago.esta_vivo(), "t5_muro_senda: se sube hasta él y se le mata a espada",
			"vida %d, caballero en %s" % [muro.mago.vida, _local(jugador.global_position)])
	_comprobar(muro.reglas.estado != FormacionMuro.Estado.ROTO, "t5_muro_senda: matar al mago no rompe el muro")
	var bolas := [0]
	var al_lanzar := func(_b: BolaFuego) -> void: bolas[0] += 1
	muro.mago.bola_lanzada.connect(al_lanzar)
	await _esperar(4.0)
	muro.mago.bola_lanzada.disconnect(al_lanzar)
	_comprobar(bolas[0] == 0, "t5_muro_senda: muerto no tira", str(bolas[0]))


func _reinicio_del_mago() -> void:
	muro.reiniciar_mundo()
	await _esperar(0.5)
	_comprobar(muro.mago.esta_vivo() and muro.mago.vida == 2, "t5_muro_senda: el reinicio devuelve al mago")
