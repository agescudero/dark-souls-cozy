extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos) por la senda alta: se sube por las dos rocas y desde su final se cae encima
## de los arqueros con el ataque en caída.


func guion() -> void:
	await _preparar()
	_sin_morir = true
	jugador.equipar_atuendo(&"caballero")
	await _activar(30.0)
	await _subir()
	await _caer()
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
