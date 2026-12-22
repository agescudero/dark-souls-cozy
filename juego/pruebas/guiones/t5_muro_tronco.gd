extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos) con el tronco: tres tajos a la cuña desde detrás lo sueltan, da 2 a los tres
## escudos, les rompe la guardia y revienta sin llegar a los arqueros. El fuego lo quema, y huir o morir lo reponen.


func guion() -> void:
	await _preparar()
	_sin_morir = true
	jugador.equipar_atuendo(&"caballero")
	await _reposiciones()
	await _tronco_contra_el_muro()
	_terminar()


func _troncos() -> Array:
	return muro.get_children().filter(func(n: Node) -> bool: return n is TroncoRodante and not n.is_queued_for_deletion())


## Detrás de la cuña, mirando al norte, y tajos hasta que salga (o cinco).
func _soltar_la_cuna() -> int:
	var tajos := 0
	while not muro.cuna.gastado and tajos < 5:
		_colocar(_en(Vector2(60, 31.9)))
		_mover(Vector3(0, 0, -0.12))
		await _esperar(0.12)
		_mover(Vector3.ZERO)
		await _pulsar(&"atacar")
		await _esperar(0.7)
		tajos += 1
	return tajos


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
	_comprobar(tajos == 3, "t5_muro_tronco: tres tajos desde detrás sueltan el tronco", "%d" % tajos)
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
