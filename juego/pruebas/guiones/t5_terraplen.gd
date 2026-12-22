extends "res://pruebas/piloto/piloto.gd"
## Tomar la altura (tarea troncos-rodantes, tutorial 05 ⑦): subir por las tres rocas, los leñeros sacan la espada, el
## tronco del caballero con su cuña (tres golpes), el fuego que lo quema y el reinicio. Con --capturas, fotogramas del
## atropello (atropello_*) para el GIF.

var nivel: NivelTutorial
var campo: TramoDescensoTroncos


func limite_s() -> float:
	return 300.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(11, 176))


func _mundo(p: Vector2, y := INF) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) + 0.02 if y == INF else y, w.y)


func _local(n: Node3D) -> Vector3:
	return campo.to_local(n.global_position)


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	campo = nivel.descenso.troncos
	await _esperar(0.8)
	for con: String in ["coraza", "túnica"]:
		jugador.equipar_atuendo(&"caballero" if con == "coraza" else &"hechicero")
		await _esperar(1.0)
		await _subir(con)
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.0)
	await _herir_a_un_lenero()
	await _atropello()
	await _fuego()
	await _reinicio()
	_terminar()


func _subir(con: String) -> void:
	ReinicioMundo.ejecutar(get_tree())
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(45.6, 112.4)))
	await _esperar(0.5)
	var quietos := not campo.armados[0] and not campo.armados[1]
	for salto: Array in [[Vector2(43, 110.4), 6.8, 2.3], [Vector2(40.2, 109.4), 7.7, 2.3], [Vector2(37.3, 109.8), 8.5, 2.3],
			[Vector2(35.8, 113.4), 9.0, 3.0]]:
		await _saltar_a(_mundo(salto[0], salto[1]), salto[2])
		await _esperar(0.25)
	var p := _local(jugador)
	_comprobar(absf(p.y - 9.0) < 0.15 and p.x < 37.0 and p.z > 112.0, "t5_terraplen: con %s se sube por las tres rocas" % con,
			"%s" % p)
	_comprobar(quietos and campo.armados[0] and campo.armados[1],
			"t5_terraplen: al pisar el terraplén los dos leñeros sacan la espada (%s)" % con)
	var n := campo.turnos.size()
	await _esperar(6.0)
	var pelean := [campo.l1, campo.l2].any(func(l: Esqueleto) -> bool:
		return l.estado in [Enemigo.Estado.PERSEGUIR, Enemigo.Estado.ACECHO, Enemigo.Estado.ATAQUE])
	_comprobar(campo.turnos.size() == n and campo.preparado == null and pelean,
			"t5_terraplen: ya no tiran troncos y pelean (%s)" % con,
			"turnos %d → %d, %s y %s" % [n, campo.turnos.size(), Enemigo.Estado.keys()[campo.l1.estado], Enemigo.Estado.keys()[campo.l2.estado]])
	jugador.invulnerable_guion = false


func _herir_a_un_lenero() -> void:
	ReinicioMundo.ejecutar(get_tree())
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(46, 129)))
	await _esperar(0.3)
	campo.l1.recibir_golpe(Golpe.new(campo.l1.global_position + Vector3.RIGHT, 1.0, 1))
	await _esperar(0.8)
	_comprobar(campo.armados[0] and not campo.armados[1], "t5_terraplen: herir a un leñero le arma solo a él")
	jugador.invulnerable_guion = false


func _atropello() -> void:
	ReinicioMundo.ejecutar(get_tree())
	jugador.invulnerable_guion = true
	# Los leñeros y los arqueros, fuera: aquí se mira la cuña y el del escudo.
	for e: Enemigo in [campo.l1, campo.l2, campo.a1, campo.a2]:
		e.morir_ya()
	_colocar(_mundo(Vector2(35.6, 115.5)))
	campo.iniciado = true  # en una partida se llega aquí con el campo ya cruzado: encuadre lejos
	await _sacar_armas()
	await _esperar(1.0)
	var e := campo.escudo
	var en_su_puesto := Vector2(_local(e).x, _local(e).z).distance_to(MapaDescenso.ESCUDO_TRONCOS) < 0.5
	var soltado := [false]
	campo.cuna.soltado.connect(func() -> void: soltado[0] = true, CONNECT_ONE_SHOT)
	var golpes := 0
	var dados: Array[int] = []
	while not soltado[0] and golpes < 6:
		await _mirar_a(_mundo(Vector2(38, 115.5)))
		_colocar(_mundo(Vector2(35.6, 115.5)))
		await _atacar_hacia(_mundo(Vector2(38, 115.5)), 1)
		await _esperar(0.9)
		golpes += 1
		dados.append(campo.cuna.dados)
	_comprobar(soltado[0] and golpes == 3 and dados == ([1, 2, 3] as Array[int]),
			"t5_terraplen: tres tajos a la cuña sueltan el tronco", "golpes %d, cuña %s" % [golpes, dados])
	var t := 0.0
	var i := 0
	while e.vida == 3 and t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if i % 3 == 0:
			await _foto("atropello")
		i += 1
	for k in 16:
		await _esperar(0.05)
		await _foto("atropello")
	_comprobar(en_su_puesto and e.vida == 1 and e.estado == Enemigo.Estado.ATURDIDO,
			"t5_terraplen: el tronco arrolla al del escudo en su puesto",
			"en su puesto %s, vida %d, %s" % [en_su_puesto, e.vida, Enemigo.Estado.keys()[e.estado]])
	jugador.invulnerable_guion = false


func _troncos_sueltos() -> int:
	return campo.get_children().filter(func(n: Node) -> bool: return n is TroncoRodante and not n.is_queued_for_deletion()).size()


func _fuego() -> void:
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.2)
	campo.cuna.recibir_golpe(Golpe.new(campo.cuna.global_position, Golpe.ROMPE_DE_UNA, 1))
	_comprobar(campo.cuna.dados == 2 and not campo.cuna.gastado, "t5_terraplen: un golpe fuerte vale por dos")
	jugador.invulnerable_guion = true
	ReinicioMundo.ejecutar(get_tree())
	for e: Enemigo in campo.enemigos():
		e.morir_ya()
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar_atuendo(&"hechicero")
	_colocar(_mundo(Vector2(33, 115.5)))
	await _sacar_armas()
	await _esperar(1.0)
	var quemado := [false]
	campo.cuna.quemado.connect(func() -> void: quemado[0] = true, CONNECT_ONE_SHOT)
	await _mirar_a(_mundo(Vector2(38, 115.5)))
	await _atacar_hacia(_mundo(Vector2(38, 115.5)), 1)
	await _esperar(1.5)
	_comprobar(quemado[0] and campo.cuna.gastado and _troncos_sueltos() == 0, "t5_terraplen: la bola de fuego lo quema sin que ruede",
			"quemado %s, troncos %d" % [quemado[0], _troncos_sueltos()])
	jugador.equipar_atuendo(&"caballero")
	jugador.invulnerable_guion = false
	await _esperar(1.0)


func _reinicio() -> void:
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(46, 125)))
	await _esperar(1.0)  # hay un tronco a medio gesto
	for e: Enemigo in campo.enemigos():
		e.morir_ya()
	_colocar(_mundo(Vector2(11, 176)))
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.5)
	var mal: Array[String] = []
	var puestos: Array[Vector2] = [MapaDescenso.LENEROS[0], MapaDescenso.LENEROS[1], MapaDescenso.ARQUEROS_TRONCOS[0],
			MapaDescenso.ARQUEROS_TRONCOS[1], MapaDescenso.ESCUDO_TRONCOS]
	for i in 5:
		var e := campo.enemigos()[i]
		var p := Vector2(_local(e).x, _local(e).z)
		if e.estado == Enemigo.Estado.MUERTO or e.vida != 3 or p.distance_to(puestos[i]) > 0.3:
			mal.append("%s en %s, vida %d" % [e.name, p, e.vida])
	_comprobar(mal.is_empty(), "t5_terraplen: al reiniciar el mundo los cinco vuelven a su puesto", "; ".join(mal))
	_comprobar(not campo.cuna.gastado and campo.cuna.dados == 0 and _troncos_sueltos() == 0 and not campo.iniciado
			and not campo.armados[0] and campo.l1.vista == 0.0,
			"t5_terraplen: la cuña y su tronco vuelven, sin troncos rodando y los leñeros a lo suyo")
	jugador.invulnerable_guion = false
