extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos) con el tronco: la cuña está delante (cuesta abajo) y tres tajos desde el
## norte lo sueltan; cruje 0,6 s antes de rodar, arrolla al que se queda quieto y no al que salta. Da 2 a los tres
## escudos, les rompe la guardia y revienta sin llegar a los arqueros. El fuego lo quema (también desde el sur), y huir o
## morir lo reponen.


func guion() -> void:
	await _preparar()
	_sin_morir = true
	jugador.equipar_atuendo(&"caballero")
	await _reposiciones()
	await _fuego_desde_el_sur()
	await _desde_detras()
	await _quieto_y_saltando()
	await _tronco_contra_el_muro()
	_terminar()


func _troncos() -> Array:
	return muro.get_children().filter(func(n: Node) -> bool: return n is TroncoRodante and not n.is_queued_for_deletion())


## Delante de la cuña (entre el tronco y el muro), mirando al sur, y tajos hasta que salga (u ocho: las flechas cortan alguno).
func _soltar_la_cuna() -> int:
	var tajos := 0
	while not muro.cuna.gastado and tajos < 8:
		_colocar(_en(Vector2(60, 29.5)))
		_mover(Vector3(0, 0, 0.12))
		await _esperar(0.12)
		_mover(Vector3.ZERO)
		await _pulsar(&"atacar")
		var t := 0.0
		while t < 0.7 and not muro.cuna.gastado:  # en cuanto salta la cuña hay que reaccionar: cruje poco
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		tajos += 1
	return tajos


## Una bola de verdad lanzada desde el otro lado del tronco llega a la cuña.
func _fuego_desde_el_sur() -> void:
	muro.reiniciar_mundo()
	await _esperar(0.3)
	_equipar(true)
	_colocar(_en(Vector2(60, 34)))
	_mover(Vector3(0, 0, -0.12))
	await _esperar(0.2)
	_mover(Vector3.ZERO)
	await _pulsar(&"atacar")
	var quemada := false
	for i in 24:  # fuera de la zona, a los 1,5 s se repone
		await _esperar(0.05)
		quemada = quemada or muro.cuna.gastado
	_comprobar(quemada and _troncos().is_empty(), "t5_muro_tronco: una bola desde el sur quema la cuña")
	_equipar(false)
	muro.reiniciar_mundo()
	await _esperar(0.5)


## Tres tajos desde el sur no le hacen nada.
func _desde_detras() -> void:
	for i in 3:
		_colocar(_en(Vector2(60, 31.7)))
		_mover(Vector3(0, 0, -0.12))
		await _esperar(0.12)
		_mover(Vector3.ZERO)
		await _pulsar(&"atacar")
		await _esperar(0.7)
	_comprobar(muro.cuna.dados == 0 and not muro.cuna.gastado, "t5_muro_tronco: desde detrás del tronco no se rompe",
			"%d golpes" % muro.cuna.dados)
	muro.reiniciar_mundo()
	await _esperar(0.5)


func _foto_cuna() -> void:
	_colocar(_en(Vector2(61.8, 28.6)))
	await _esperar(1.0)
	await _foto("cuna_delante")


func _quieto_y_saltando() -> void:
	rombos = 0
	await _foto_cuna()
	var de_una: int = await _soltar_la_cuna()
	_comprobar(de_una == 3, "t5_muro_tronco: tres tajos desde delante sueltan el tronco", "%d" % de_una)
	var t := _troncos()[0] as TroncoRodante
	await _esperar(0.4)
	_comprobar(t.recorrido == 0.0, "t5_muro_tronco: cruje antes de rodar", "%.2f m" % t.recorrido)
	await _esperar(0.9)
	_comprobar(rombos == 1, "t5_muro_tronco: quieto delante, te arrolla", "%d rombos" % rombos)
	muro.reiniciar_mundo()
	await _esperar(1.2)
	rombos = 0
	await _soltar_la_cuna()
	await _esperar(0.55)
	Input.action_press(&"saltar")
	await _esperar(0.45)
	Input.action_release(&"saltar")
	await _esperar(0.6)
	_comprobar(rombos == 0, "t5_muro_tronco: saltando no te pilla", "%d rombos" % rombos)
	muro.reiniciar_mundo()
	await _esperar(0.5)


func _reposiciones() -> void:
	await _activar(29.0)
	var bola := Golpe.new(jugador.global_position)
	bola.tipo = Golpe.TIPO_BOLA
	muro.cuna.recibir_golpe(bola)
	await _esperar(0.3)
	_comprobar(muro.cuna.gastado and _troncos().is_empty(), "t5_muro_tronco: el fuego quema el tronco, sin soltarlo")
	muro.escudos[1].danar_a_traves(1)
	_colocar(_en(Vector2(60, 40)))
	await _esperar(2.0)
	_comprobar(not muro.cuna.gastado and muro.escudos[1].vida == 3, "t5_muro_tronco: al huir se reponen el tronco y la vida",
			"gastado %s, vida %d" % [muro.cuna.gastado, muro.escudos[1].vida])
	await _esperar(6.0)
	await _activar(29.0)
	await _soltar_la_cuna()
	muro.reiniciar_mundo()
	await _esperar(0.5)
	_comprobar(not muro.cuna.gastado and _troncos().is_empty() and muro.escudos_vivos() == 3,
			"t5_muro_tronco: el reinicio repone la cuña y quita el tronco que rodaba")


func _tronco_contra_el_muro() -> void:
	_colocar(_en(Vector2(60, 40)))
	await _esperar(2.0)
	await _activar(29.0)
	await _esperar_estado(FormacionMuro.Estado.FIRME, 14.0)
	rombos = 0
	var tajos: int = await _soltar_la_cuna()
	_comprobar(muro.cuna.gastado, "t5_muro_tronco: con el muro encima, se suelta desde delante", "%d tajos" % tajos)
	await _foto("tronco_sale")
	var aturdidos := [0]
	var mirar := func() -> void:
		aturdidos[0] = maxi(aturdidos[0], muro.escudos.filter(
				func(e: Esqueleto) -> bool: return e.estado == Enemigo.Estado.ATURDIDO).size())
	get_tree().physics_frame.connect(mirar)
	var t := 0.0  # se corre detrás del tronco: la guardia rota dura poco
	while t < 3.0 and not _troncos().is_empty():
		_mover(Vector3(0, 0, -1) if _local(jugador.global_position).y > 22.3 else Vector3.ZERO)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.1)
	get_tree().physics_frame.disconnect(mirar)
	await _foto("tronco_revienta")
	var vidas := muro.escudos.map(func(e: Esqueleto) -> int: return e.vida)
	_comprobar(vidas == [1, 1, 1], "t5_muro_tronco: 2 de daño a los tres escudos", str(vidas))
	_comprobar(aturdidos[0] == 3, "t5_muro_tronco: los tres con la guardia rota", "%d" % aturdidos[0])
	_comprobar(_troncos().is_empty() and muro.arqueros.all(func(a: Arquero) -> bool: return a.vida == 3),
			"t5_muro_tronco: revienta en el muro y ningún arquero sale herido")
	var ganado: bool = await _vencer_con_espada()
	_comprobar(ganado, "t5_muro_tronco: se vence a los siete", "quedan %d y %d" % [muro.escudos_vivos(), muro.arqueros_vivos()])
	print("  tronco: %d rombos perdidos" % rombos)
	_comprobar(rombos >= 1, "t5_muro_tronco: no sale gratis")
