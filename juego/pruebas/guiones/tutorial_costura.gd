extends "res://pruebas/piloto/piloto.gd"
## Mundo continuo (tarea t2-mundo-continuo): con el memorial del aliado formado, se sale por el arco roto, se cruza el
## derrumbe entre las rocas y se sigue andando por el camino del tramo 2 sin teletransporte, fundido, cambio de escena,
## caída ni atasco, y el camino sigue hacia el santuario (el «Continuará…» está ahora al final del tramo 3, ⑩: t3_recorrido).
## De paso: ningún tronco ni límite invisible dentro de lo que se pisa. Con --capturas, fotos de la costura.

var nivel: NivelTutorial


func inicio() -> Vector3:
	return Vector3(86, 0.5, 18)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	var ruinas := nivel.ruinas
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	EstadoJuego.cinematica_ruinas_vista = true
	ruinas._ya_vista()
	jugador._t_gracia = 999.0
	var t := 0.0
	while not ruinas.memorial and t < 3.0:
		await _esperar(0.1)
		t += 0.1
	_apartar(ruinas.b)
	_comprobar(ruinas.memorial != null, "tutorial_costura: el memorial está sobre el aliado")
	_nada_dentro_del_camino()
	if not ruinas.memorial:
		_terminar()
		return
	_restaurar_eventos(&"confirmar")
	await _esperar(0.2)
	ruinas.memorial.usar()
	t = 0.0
	while not interfaz.panel_abierto() and t < 16.0:
		await _esperar(0.1)
		t += 0.1
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.3)
	_comprobar(ruinas.memorial.esta_formado() and EstadoJuego.checkpoint_orden == SecuenciaRuinas.ORDEN_MEMORIAL,
			"tutorial_costura: memorial formado, con su orden", "%d" % EstadoJuego.checkpoint_orden)
	# A pie, de la plaza al otro lado.
	var y_min := INF
	var y_max := -INF
	for p: Vector2 in [Vector2(86, 16), Vector2(86, 12), Vector2(86.1, 8), Vector2(86.2, 4), Vector2(86.3, 2)]:
		var destino := Vector3(p.x, 0.5, p.y)
		await _ir_a(destino, 0.25, 6.0)
		var falta := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(p)
		_comprobar(falta < 0.4, "tutorial_costura: llega andando a %s" % p, "le faltan %.2f m" % falta)
		y_min = minf(y_min, jugador.global_position.y)
		y_max = maxf(y_max, jugador.global_position.y)
		if p.y < 13.0:
			await _foto("costura")
	_comprobar(y_min > 0.4 and y_max < 0.6, "tutorial_costura: sin caídas ni escalones", "Y de %.2f a %.2f" % [y_min, y_max])
	await _ir_a(Vector3(86.4, 0.5, -0.8), 0.25, 6.0)
	await _esperar(0.4)
	var llega := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(Vector2(86.4, -0.8))
	_comprobar(llega < 0.4 and not nivel.camara.fin.cruzado and jugador.con_control() and not ruinas.en_salida_cerrada,
			"tutorial_costura: cruza el derrumbe y sigue hacia el santuario, sin fundido, carga ni «Continuará…»",
			"le faltan %.2f m" % llega)
	await _foto("santuario")
	_terminar()


## Ni troncos ni paredes invisibles metidos en lo que se pisa de cualquiera de los tramos.
func _nada_dentro_del_camino() -> void:
	var fijos := MapaTutorial.arboles_sentados()
	var troncos: Array[String] = []
	var muros: Array[String] = []
	for tramo in nivel.tramos:
		var d := tramo.desplazamiento()
		for c: Node in tramo.get_node(^"Troncos").get_children():
			var p := Vector2((c as CollisionShape3D).position.x, (c as CollisionShape3D).position.z)
			if nivel.transitable(p + d) > -0.25 and not p in fijos:
				troncos.append("%s en %s" % [tramo.name, p + d])
		var limites := tramo.get_node(^"Limites").get_child(0) as CollisionShape3D
		for v: Vector3 in (limites.shape as ConcavePolygonShape3D).get_faces():
			var w := Vector2(v.x, v.z) + d
			if nivel.transitable(w) > 0.3:
				muros.append("%s en %s" % [tramo.name, w])
	_comprobar(troncos.is_empty(), "tutorial_costura: ningún tronco en lo que se pisa", ", ".join(troncos.slice(0, 5)))
	_comprobar(muros.is_empty(), "tutorial_costura: ningún límite invisible dentro de lo que se pisa",
			", ".join(muros.slice(0, 5)))
