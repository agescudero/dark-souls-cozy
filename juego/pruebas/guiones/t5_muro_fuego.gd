extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos) con la túnica: tres bolas al centro, la explosión no llega a los arqueros y
## cada bola trae su salva; el encuadre; y la huida (se curan, los muertos siguen muertos) y el reinicio.


func guion() -> void:
	await _preparar()
	await _huida()
	await _fuego()
	_terminar()


func _bola() -> void:
	_mover(Vector3(0, 0, -0.12))
	await _esperar(0.12)
	_mover(Vector3.ZERO)
	await _pulsar(&"atacar")
	await _esperar(0.8)


func _huida() -> void:
	jugador._t_gracia = 999.0
	var conSorteo := muro._todos().all(func(e: Enemigo) -> bool: return sorteo_de_escena[e])
	_comprobar(conSorteo and muro._todos().size() == 8, "t5_muro_fuego: los ocho (con el mago) sueltan esperanza")
	await _activar()
	await _esperar(3.0)
	_comprobar(absf(jugador.camara.factor_zoom - 1.15) < 0.02 and jugador.camara.zoom_bloqueado(),
			"t5_muro_fuego: encuadre lejos ×1,15", "factor %.2f" % jugador.camara.factor_zoom)
	muro.escudos[0].morir_ya()
	muro.escudos[1].danar_a_traves(2)
	await _esperar(1.6)
	var a := _local(muro.escudos[1].global_position).x
	var b := _local(muro.escudos[2].global_position).x
	_comprobar(absf(a - 59.3) < 0.2 and absf(b - 60.7) < 0.2, "t5_muro_fuego: al caer uno, los otros cierran filas",
			"%.2f y %.2f" % [a, b])
	_colocar(_en(Vector2(60, 40)))
	await _esperar(1.0)
	_comprobar(muro.escudos[1].vida == 1, "t5_muro_fuego: 1 s fuera aún no es huir")
	await _esperar(1.0)
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.ESPERA and muro.escudos[1].vida == 3 and muro.escudos_vivos() == 2,
			"t5_muro_fuego: al huir los vivos se curan y vuelven; el muerto sigue muerto",
			"vida %d, %d escudos" % [muro.escudos[1].vida, muro.escudos_vivos()])
	await _esperar(6.0)
	_comprobar(absf(_local(muro.escudos[1].global_position).y - 16.0) < 0.3 and absf(jugador.camara.factor_zoom - 1.0) < 0.02,
			"t5_muro_fuego: vuelven andando a su puesto y se suelta el encuadre")
	muro.reiniciar_mundo()
	await _esperar(0.3)
	_comprobar(muro.escudos_vivos() == 3 and muro.arqueros_vivos() == 4, "t5_muro_fuego: el reinicio devuelve a todos")


func _fuego() -> void:
	_equipar(true)
	await _esperar(1.0)
	jugador.mana = jugador.equipo.mana_max()  # con la coraza estaba a cero
	jugador._t_gracia = 0.0
	_sin_morir = true
	rombos = 0
	muro.mago.morir_ya()  # su bola cae justo en el hueco en que se conjura; aquí se mide el fuego contra el muro
	await _activar(29.0)
	await _tras_la_salva()  # se empieza entre salvas: una flecha corta el conjuro
	var respuestas := 0
	for i in 3:
		var antes := muro.director.salvas
		_colocar(_en(Vector2(60, 27.0)))  # las flechas le mueven: que las tres vayan al centro, fijando al del medio
		if jugador.fijado != muro.escudos[1]:
			await _pulsar(&"fijar")
			print("    fijado %s" % [jugador.fijado])
		await _esperar(0.1)
		await _bola()
		await _foto("bola_%d" % (i + 1))
		await _esperar(0.3)
		respuestas += 1 if muro.director.salvas > antes else 0
		print("  bola %d: escudos %s, salvas %d" % [i + 1, muro.escudos.map(func(e: Esqueleto) -> int: return e.vida), muro.director.salvas])
	await _esperar(1.5)  # la última bola aún vuela (12 m a 9 m/s)
	_comprobar(muro.escudos_vivos() == 0, "t5_muro_fuego: tres bolas al centro tumban los tres escudos",
			str(muro.escudos.map(func(e: Esqueleto) -> int: return e.vida)))
	_comprobar(muro.arqueros.all(func(x: Arquero) -> bool: return x.vida == 3), "t5_muro_fuego: la explosión no llega a los arqueros")
	_comprobar(respuestas >= 2, "t5_muro_fuego: cada bola contra el muro trae su salva", "%d de 3" % respuestas)
	print("  solo las tres bolas: %d rombos" % rombos)
	await _esperar(2.0)
	_equipar(false)
	await _esperar(1.0)
	var ganado: bool = await _vencer_con_espada()
	_comprobar(ganado, "t5_muro_fuego: sin escudos, se remata a los arqueros")
	print("  fuego: %d rombos perdidos" % rombos)
	_comprobar(rombos >= 1, "t5_muro_fuego: no sale gratis")
	await _esperar(1.0)
	_comprobar(not jugador.camara.zoom_bloqueado(), "t5_muro_fuego: limpio el muro, se suelta el encuadre")
