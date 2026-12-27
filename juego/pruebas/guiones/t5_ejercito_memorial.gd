extends "res://pruebas/piloto/piloto_ejercito.gd"
## El caído ocre y el fin del ejército (tarea t5-ejercito): el memorial solo se ofrece con los dieciséis caídos; con uno en
## pie vuelven los dieciséis; vencidos no vuelven, con el memorial sin formar o formado; formado, se reaparece en él.


func guion() -> void:
	await _preparar()
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	var mem := ejercito.memorial
	_colocar(_mundo(Vector2(54, 108)))
	await _esperar(0.3)
	_comprobar(mem.zona() == &"t5_ejercito" and not mem.interactuable.activo and not mem.esta_formado(),
			"t5_ejercito_memorial: con el ejército en pie el caído no se puede usar")
	_comprobar(ejercito.caido.tinte_capa == Ejercito.OCRE and mem.color_cinta == Ejercito.OCRE,
			"t5_ejercito_memorial: capa y cinta ocre")
	_comprobar(_capa_de(ejercito.caido).is_equal_approx(Ejercito.OCRE), "t5_ejercito_memorial: la capa del caído se ve ocre",
			str(_capa_de(ejercito.caido)))

	for i in 15:
		ejercito.soldados[i].morir_ya()
	await _esperar(0.3)
	_comprobar(not mem.interactuable.activo and not EstadoJuego.ejercito_vencido,
			"t5_ejercito_memorial: con uno en pie, ni memorial ni vencidos")
	await _morir_y_reaparecer()
	var llenos := true
	for e in ejercito.soldados:
		llenos = llenos and e.vida == 3
	_comprobar(_vivos().size() == 16 and llenos, "t5_ejercito_memorial: con uno en pie, al morir vuelven los dieciséis",
			str(_vivos().size()))

	for e in ejercito.soldados:
		e.morir_ya()
	await _esperar(0.5)
	_comprobar(EstadoJuego.ejercito_vencido and mem.interactuable.activo,
			"t5_ejercito_memorial: al caer el último, vencidos y el memorial se ofrece")
	if _capturas != "":
		await _retratar()
	await _morir_y_reaparecer()
	await _esperar(2.0)
	_comprobar(_vivos().is_empty(), "t5_ejercito_memorial: sin formarlo, al morir no vuelven", str(_vivos().size()))
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(1.0)
	_comprobar(_vivos().is_empty(), "t5_ejercito_memorial: sin formarlo, al descansar tampoco", str(_vivos().size()))
	var otro := Ejercito.new()
	otro.tramo = nivel.descenso
	nivel.descenso.add_child(otro)
	await _esperar(0.3)
	_comprobar(otro.soldados.is_empty(), "t5_ejercito_memorial: vencidos, al cargar no se crean")
	otro.queue_free()

	await _formar(mem)
	_colocar(_mundo(Vector2(46, 75)))
	await _esperar(0.3)
	await _morir_y_reaparecer()
	var d := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(
			Vector2(mem.punto_reaparicion().origin.x, mem.punto_reaparicion().origin.z))
	_comprobar(d < 0.3 and _vivos().is_empty(), "t5_ejercito_memorial: formado, se reaparece en él y los dieciséis no están",
			"%.2f m, %d vivos" % [d, _vivos().size()])
	await _foto("tumulo_ocre")
	_terminar()


## Con --capturas: el caído desde la cámara de juego y de cerca.
func _retratar() -> void:
	_colocar(_mundo(Vector2(47.8, 86.0)))
	await _esperar(1.0)
	await _foto("caido_ocre")
	var cam := get_viewport().get_camera_3d() as CamaraIso
	cam.manual = true
	cam.size = 5.0
	cam.enfocar(ejercito.caido.global_position, 0.01)
	await _esperar(0.5)
	await _foto("caido_cerca")
	cam.volver_al_jugador(0.01)
	cam.manual = false


func _capa_de(cuerpo: CuerpoCaido) -> Color:
	var capa := cuerpo.modelo.find_child("capa_tela", true, false) as MeshInstance3D
	var tinte: Variant = capa.get_instance_shader_parameter(&"tinte_ropa")
	return tinte if tinte is Color else Color()


func _formar(mem: Memorial) -> void:
	_colocar(mem.global_position + mem.global_basis.z * 1.0 + Vector3.UP * 0.1)
	await _esperar(0.6)
	await _mirar_a(mem.global_position)
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	await _boton_mando(JOY_BUTTON_Y)
	var t := await _hasta(func() -> bool: return interfaz.panel_abierto(), 16.0)
	_comprobar(t >= 0.0 and mem.esta_formado(), "t5_ejercito_memorial: el ritual forma el memorial")
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(1.5)
	await _foto("memorial_formado")
