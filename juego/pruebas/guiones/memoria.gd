extends "res://pruebas/piloto/piloto.gd"
## Memoria y esperas: todo lo que se crea durante el juego (partículas, ondas, bolas de fuego, trozos) se borra
## solo, y la caché de Recursos no crece con cada efecto. Las esperas de los personajes se congelan con la
## pausa. Reiniciar la escena con un esqueleto a medio morir y otro aturdido no da errores.
##
## En Java la memoria la limpia el recolector; en Godot los NODOS no: un nodo que nadie borra con
## queue_free() se queda para siempre (y si además está fuera del árbol, es un «huérfano»).

static var _fase := 0  ## sobrevive a recargar la escena


func guion() -> void:
	match _fase:
		0:
			_fase = 1
			await _efectos_y_proyectiles()
			await _recargar_con_esperas_pendientes()
		_:
			await _esperar(4.0)  # más que las esperas pendientes (rearmarse: 3,5 s)
			_comprobar(true, "memoria: recargar con un esqueleto muriendo y otro aturdido no da errores")
			_terminar()


func _nodos() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))


func _huerfanos() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func _efectos_y_proyectiles() -> void:
	Controles.forzado = true
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		_apartar(e as Enemigo)
	await _esperar(1.0)
	var nodos_antes := _nodos()
	var huerfanos_antes := _huerfanos()
	var nivel := get_parent()
	var p := jugador.global_position
	# Una tanda de cada efecto (como 30 golpes parados, 30 vasijas rotas...).
	for i in 30:
		Efectos.chispas(nivel, p + Vector3.UP)
		Efectos.polvo(nivel, p + Vector3.UP)
		Efectos.humo(nivel, p + Vector3.UP)
		if i % 3 == 0:
			Efectos.onda(nivel, p, 0.75)
			Efectos.destello(jugador.modelo)
		await get_tree().physics_frame
	var recursos_tras_efectos := Recursos.cuantos()
	# Otra tanda igual: la caché no debe crecer (las mallas y materiales se reutilizan).
	for i in 30:
		Efectos.chispas(nivel, p + Vector3.UP)
		Efectos.polvo(nivel, p + Vector3.UP)
	_comprobar(Recursos.cuantos() == recursos_tras_efectos, "memoria: la caché de recursos no crece al repetir efectos",
			"%d → %d" % [recursos_tras_efectos, Recursos.cuantos()])
	# Bolas de fuego al vacío (explotan solas al llegar a su alcance) y vasijas y cajas rotas a la fuerza.
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	for i in 3:
		await _pulsar(&"atacar")
		await _esperar(0.8)
	for d: Node in get_tree().get_nodes_in_group(&"destructibles"):
		(d as Destructible).recibir_golpe(Golpe.new(d.global_position + Vector3.FORWARD, 9.0))
	await _esperar(3.5)  # trozos (≤ 2,4 s), partículas y bolas ya han terminado
	print("memoria: nodos %d → %d, huérfanos %d → %d, recursos en caché %d" % [nodos_antes, _nodos(), huerfanos_antes,
			_huerfanos(), Recursos.cuantos()])
	_comprobar(_nodos() <= nodos_antes, "memoria: tras los efectos, no queda ningún nodo de más",
			"%d nodos antes, %d después" % [nodos_antes, _nodos()])
	_comprobar(_huerfanos() <= huerfanos_antes, "memoria: no quedan nodos huérfanos (creados y nunca borrados)",
			"%d → %d" % [huerfanos_antes, _huerfanos()])
	Controles.forzado = false


## Un esqueleto muere (espera 3,5 s para rearmarse) y otro queda aturdido (espera 2 s).
##   1. Con el juego en pausa, sus esperas no corren (antes, con get_tree().create_timer(), seguían corriendo
##      con el menú abierto y al reanudar el esqueleto se levantaba de golpe).
##   2. Se recarga la escena en mitad de esas esperas: sin errores (la espera muere con el esqueleto).
func _recargar_con_esperas_pendientes() -> void:
	var nivel := get_parent()
	var e1 := nivel.get_node(^"Esqueleto") as Esqueleto
	var e2 := nivel.get_node(^"Esqueleto2") as Esqueleto
	for e: Esqueleto in [e1, e2]:
		e.process_mode = Node.PROCESS_MODE_INHERIT
		e.visible = true
	e1.recibir_golpe(Golpe.new(e1.global_position + Vector3.FORWARD, 1.0, 9))
	await _esperar(0.5)
	get_tree().paused = true
	await _esperar(4.0)  # más que lo que le quedaba para rearmarse
	get_tree().paused = false
	await _esperar(1.0)
	_comprobar(e1.estado == Enemigo.Estado.MUERTO and is_zero_approx(e1.modelo.position.y),
			"memoria: con el juego en pausa, el esqueleto muerto no avanza hacia su rearme",
			"estado %s, hundido %.2f m" % [Enemigo.Estado.keys()[e1.estado], -e1.modelo.position.y])
	e2.aturdir(e2.global_position + Vector3.FORWARD, 2.0, 0.3)
	await _esperar(0.3)
	_comprobar(e1.estado == Enemigo.Estado.MUERTO and e2.estado == Enemigo.Estado.ATURDIDO,
			"memoria: (preparación) uno muriendo y otro aturdido")
	get_tree().reload_current_scene.call_deferred()
