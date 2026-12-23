extends "res://pruebas/piloto/piloto_muro.gd"
## El muro de escudos (tarea t5-muro-escudos): cómo se activa y avanza, el tope de la línea, que de frente y a lo loco se
## pierde, y la solución de la estocada en carrera.


func guion() -> void:
	await _preparar()
	await _avance()
	await _tope()
	await _a_lo_loco()
	await _estocadas()
	_terminar()


func _avance() -> void:
	await _esperar(0.5)
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.ESPERA and absf(_local(muro.escudos[1].global_position).y - 16.0) < 0.2,
			"t5_muro_estocada: con el caballero en z = 35, el muro espera al fondo")
	jugador._t_gracia = 999.0
	var salvas: Array[int] = []
	var tambores: Array[float] = []  # en qué fotograma del clip suena cada golpe
	var oir := func(ev: StringName) -> void:
		if ev == &"golpe_escudos":
			tambores.append(muro.escudos[1].anim.fotograma())
	Sonidos.reproducido.connect(oir)
	await _activar()
	_comprobar(muro.escudos.all(func(e: Esqueleto) -> bool: return e.anim.accion == &"golpear_escudo"),
			"t5_muro_estocada: golpean el escudo con su clip")
	await _foto("golpes")
	await _esperar(0.4)
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.AVANCE and absf(muro.reglas.linea - 16.0) < 0.05,
			"t5_muro_estocada: al cruzar z = 32, primero golpea los escudos, quieto")
	await _esperar(2.6)  # antes de la primera salva: los arqueros aún no se han parado a tirar
	Sonidos.reproducido.disconnect(oir)
	_comprobar(tambores.size() == 3 and tambores.all(func(f: float) -> bool: return absf(f - 7.0) < 2.5),
			"t5_muro_estocada: tres golpes de escudo, cada uno al tocar", "fotogramas %s" % [tambores])
	_comprobar(muro.escudos.all(func(e: Esqueleto) -> bool: return e.anim.accion == &""),
			"t5_muro_estocada: al echar a andar, sueltan el gesto")
	var escudo := _local(muro.escudos[1].global_position)
	var arquero := _local(muro.arqueros[1].global_position)
	_comprobar(absf(escudo.y - muro.reglas.linea) < 0.3 and absf(escudo.y - arquero.y - 2.5) < 0.4,
			"t5_muro_estocada: avanzan juntos, con los arqueros a 2,5 m", "escudo %s, arquero %s" % [escudo, arquero])
	await _foto("avance")
	_comprobar(await _esperar_estado(FormacionMuro.Estado.FIRME, 8.0), "t5_muro_estocada: llega a FIRME")
	await _esperar(1.0)
	_comprobar(absf(_local(muro.escudos[1].global_position).y - 21.5) < 0.3 and absf(_local(muro.arqueros[1].global_position).y - 19.0) < 0.4,
			"t5_muro_estocada: firme en la boca (z = 21,5) y los arqueros en z = 19")
	var antes := muro.director.salvas
	await _esperar(6.2)
	_comprobar(muro.director.salvas - antes >= 2 and muro.director.salvas - antes <= 3,
			"t5_muro_estocada: una salva cada 3 s", "%d en 6,2 s" % (muro.director.salvas - antes))
	await _foto("firme")


func _tope() -> void:
	_colocar(_en(Vector2(59.3, 23.5)))
	await _esperar(0.2)
	_mover(Vector3(0, 0, -1))
	await _esperar(0.8)
	await _rodar_hacia(Vector3(0, 0, -1))
	var z := _local(jugador.global_position).y
	_comprobar(z > 21.8, "t5_muro_estocada: con los tres en pie no se cruza la línea andando ni rodando", "z %.2f" % z)
	_mover(Vector3(0, 0, -1))
	await _pulsar(&"saltar")
	await _esperar(0.9)
	_mover(Vector3.ZERO)
	z = _local(jugador.global_position).y
	_comprobar(z > 21.8, "t5_muro_estocada: tampoco saltando", "z %.2f" % z)


func _a_lo_loco() -> void:
	jugador._t_gracia = 0.0
	muro.reiniciar_mundo()
	var muerto := [false]
	jugador.murio.connect(func() -> void: muerto[0] = true, CONNECT_ONE_SHOT)
	await _activar(27.0)
	await _esperar_estado(FormacionMuro.Estado.FIRME, 12.0)
	var t0 := Time.get_ticks_msec()
	while not muerto[0] and Time.get_ticks_msec() - t0 < 45000:
		var e := _mas_cercano()
		var d := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if d.length() > 1.1:
			_mover(d.normalized())
			await get_tree().physics_frame
		else:
			await _tajo(e.global_position)
	_mover(Vector3.ZERO)
	_comprobar(muerto[0] and muro.escudos_vivos() == 3, "t5_muro_estocada: de frente y a lo loco muero sin tumbar ningún escudo",
			"muerto %s, escudos %d" % [muerto[0], muro.escudos_vivos()])
	await jugador.reaparecio
	await _esperar(2.0)
	_comprobar(muro.reglas.estado == FormacionMuro.Estado.ESPERA and muro.escudos_vivos() == 3 and muro.arqueros_vivos() == 4,
			"t5_muro_estocada: tras morir, los siete otra vez a la espera")


func _estocadas() -> void:
	_sin_morir = true
	rombos = 0
	await _activar(27.0)
	await _esperar_estado(FormacionMuro.Estado.FIRME, 12.0)
	_colocar(_en(Vector2(60, 27)))
	await _esperar(0.3)
	var aturdido := [false]
	var mirar := func() -> void: aturdido[0] = aturdido[0] or muro.escudos[1].estado == Enemigo.Estado.ATURDIDO
	get_tree().physics_frame.connect(mirar)
	for i: int in [0, 2]:  # sin los tajos de los vecinos ni flechas: aquí solo se mira la guardia rota (la victoria, después, con todo)
		muro.escudos[i].ataca = false
	muro.director.bloqueado = true
	await _estocada(muro.escudos[1])
	get_tree().physics_frame.disconnect(mirar)
	_comprobar(aturdido[0], "t5_muro_estocada: la estocada le rompe la guardia")
	print("  tras la estocada y sus tajos: vida %d" % muro.escudos[1].vida)
	_comprobar(muro.escudos[1].vida < 3, "t5_muro_estocada: con la guardia rota le entran los tajos")
	await _foto("estocada")
	for i: int in [0, 2]:
		muro.escudos[i].ataca = true
	muro.director.bloqueado = false
	var ganado: bool = await _vencer_con_espada()
	_comprobar(ganado, "t5_muro_estocada: se vence a los siete con la espada",
			"quedan %d escudos y %d arqueros" % [muro.escudos_vivos(), muro.arqueros_vivos()])
	print("  estocada: %d rombos perdidos" % rombos)
	_comprobar(rombos >= 1, "t5_muro_estocada: no sale gratis")
