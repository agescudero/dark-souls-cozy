extends "res://pruebas/piloto/piloto.gd"
## Opción «Avanzar» del menú (tareas mago-negro-jefe y t4-greybox): el botón abre un submenú con tres saltos («Batalla del
## mago negro», «Sala del sello», «Mirador» y los cuatro del descenso) y «Volver»; al aplicar cada avance el caballero aparece en su sitio, de pie, con
## espada y escudo, 5 de esperanza y ese punto como sitio de reaparición; el avance se consume. Los dos del tramo 4 llegan con
## los sellos de la cámara apagados (el del mirador, además, con la puerta de la sala abierta).


func guion() -> void:
	Controles.forzado = true
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	await _menu()
	await _avance(nivel, &"camara", Vector2(20, 29.5), MapaCamara.DESPLAZAMIENTO, "ante la cámara", "arriba de la escalinata")
	_comprobar(nivel.camara.sello_salida.esta_bloqueando(), "tutorial_avance: «camara» deja los sellos como estaban (ardiendo)")
	_comprobar(not nivel.sello.puerta.esta_abierta, "tutorial_avance: «camara» deja cerrada la puerta de la sala del sello")
	await _avance(nivel, &"tras_mago", Vector2(20, 24.0), MapaCamara.DESPLAZAMIENTO, "mirando al norte", "dentro de la cámara")
	var cp := nivel.camara.combate.derrota.cristal_pila
	_comprobar(EstadoJuego.mago_negro_vencido and not EstadoJuego.sombrero_inspeccionado and not EstadoJuego.cristal_pila_roto and is_instance_valid(cp.cristal) and cp.cristal.lista,
			"tutorial_avance: «tras_mago» llega con el jefe vencido, el sombrero sin inspeccionar y el cristal de la pila flotando")
	_comprobar(nivel.camara.sello_salida.esta_bloqueando() and not nivel.camara.sello_entrada.esta_bloqueando() and is_instance_valid(nivel.camara.combate.derrota.inspeccion.interactuable),
			"tutorial_avance: «tras_mago»: la salida arde, la entrada está abierta y el sombrero se puede inspeccionar")
	await _avance(nivel, &"sala_sello", MapaSello.AVANCE_SALA, MapaSello.DESPLAZAMIENTO, "ante la puerta", "en la sala del sello")
	_comprobar(not nivel.camara.sello_salida.esta_bloqueando() and not nivel.camara.sello_entrada.esta_bloqueando(),
			"tutorial_avance: «sala_sello» llega con los sellos de la cámara apagados")
	_comprobar(EstadoJuego.cristal_pila_roto and EstadoJuego.sombrero_inspeccionado, "tutorial_avance: «sala_sello» deja anotados el sombrero y el cristal roto (recarga coherente)")
	_comprobar(not nivel.sello.puerta.esta_abierta and not EstadoJuego.cristal_sello_oeste_roto and not EstadoJuego.cristal_sello_este_roto and nivel.sello.sala.cristales[0] != null and nivel.sello.sala.cristales[1] != null,
			"tutorial_avance: «sala_sello» llega con la puerta cerrada y los dos cristales enteros")
	# Los cuatro del descenso, con la túnica y el bastón.
	for salto: Array in [[&"descenso", Vector2(11, 176)], [&"ejercito", Vector2(57.3, 110.5)], [&"vado", Vector2(42, 82)], [&"muro", Vector2(61, 40)]]:
		await _avance(nivel, salto[0], salto[1], MapaDescenso.DESPLAZAMIENTO, "al norte", "en el descenso")
	EstadoJuego.panoramica_vista = false  # el descenso la da por vista
	await _avance(nivel, &"mirador", MapaSello.AVANCE_MIRADOR, MapaSello.DESPLAZAMIENTO, "en el mirador", "en el mirador")
	_comprobar(nivel.sello.puerta.esta_abierta and EstadoJuego.cristal_sello_oeste_roto and EstadoJuego.cristal_sello_este_roto and EstadoJuego.puerta_sello_abierta
			and nivel.sello.sala.cristales[0] == null and nivel.sello.sala.cristales[1] == null, "tutorial_avance: «mirador» llega con la puerta abierta y los dos cristales rotos")
	# El atajo deja al caballero justo tras la puerta: un paso al norte y salta la panorámica (t4-panoramica).
	_comprobar(not nivel.sello.panoramica.en_curso and not EstadoJuego.panoramica_vista, "tutorial_avance: «mirador» llega sin la panorámica vista")
	await _andar_hasta_perder_control(jugador.global_position + Vector3(0, 0, -3.0), 3.0)
	await _esperar(0.3)
	_comprobar(nivel.sello.panoramica.en_curso and EstadoJuego.panoramica_vista and not jugador.con_control(),
			"tutorial_avance: desde el atajo «mirador», al avanzar salta la panorámica")
	_terminar()


## El menú: «Avanzar» no lleva a ningún sitio, abre el submenú; «Volver» regresa.
func _menu() -> void:
	var tics: Array[StringName] = []
	var oir := func(e: StringName) -> void:
		if e == &"menu_mover":
			tics.append(e)
	Sonidos.reproducido.connect(oir)
	var menu := (load("res://escenas/menu_inicio.tscn") as PackedScene).instantiate()
	add_child(menu)
	var avanzar := menu.get_node(^"Caja/Avanzar") as Button
	_comprobar(avanzar.text == "menu_avanzar" and not avanzar.has_meta(&"escena"),
			"tutorial_avance: el botón «Avanzar» del menú no carga nada: abre el submenú")
	var avances := menu.get_node(^"Avances") as Control
	_comprobar(not avances.visible and (menu.get_node(^"Caja") as Control).visible, "tutorial_avance: el submenú empieza cerrado")
	_comprobar(tics.is_empty(), "tutorial_avance: el menú se abre sin «tic»")
	(menu.get_node(^"Caja/Demo") as Button).grab_focus()
	avanzar.grab_focus()
	_comprobar(tics.size() == 2, "tutorial_avance: cada paso de una opción a otra suena un «tic»", str(tics.size()))
	avanzar.pressed.emit()
	_comprobar(tics.size() == 2, "tutorial_avance: abrir el submenú no suena como un paso", str(tics.size()))
	_comprobar(avances.visible and not (menu.get_node(^"Caja") as Control).visible, "tutorial_avance: «Avanzar» abre el submenú")
	var esperados := {&"AvanceCamara": "camara", &"AvanceTrasMago": "tras_mago", &"AvanceSala": "sala_sello", &"AvanceMirador": "mirador",
			&"AvanceDescenso": "descenso", &"AvanceEjercito": "ejercito", &"AvanceVado": "vado", &"AvanceMuro": "muro"}
	for nombre: StringName in esperados:
		var b := avances.get_node_or_null(NodePath(String(nombre))) as Button
		_comprobar(b != null and String(b.get_meta(&"avance", "")) == esperados[nombre]
				and String(b.get_meta(&"escena", "")) == "res://escenas/tutorial.tscn",
				"tutorial_avance: el submenú tiene el salto «%s»" % esperados[nombre])
	_comprobar((avances.get_node(^"AvanceCamara") as Button).text == "menu_avance_camara"
			and tr(&"menu_avance_camara") == "Batalla del mago negro" and tr(&"menu_avance_tras_mago") == "Tras el mago negro" and tr(&"menu_avance_sala") == "Sala del sello"
			and tr(&"menu_avance_mirador") == "Mirador" and tr(&"menu_volver") == "Volver",
			"tutorial_avance: los textos de los saltos están traducidos")
	(avances.get_node(^"Volver") as Button).pressed.emit()
	_comprobar(not avances.visible and (menu.get_node(^"Caja") as Control).visible, "tutorial_avance: «Volver» regresa al menú principal")
	Sonidos.reproducido.disconnect(oir)
	menu.queue_free()
	await get_tree().process_frame


func _avance(nivel: NivelTutorial, id: StringName, local: Vector2, desp: Vector3, mira: String, sitio: String) -> void:
	EstadoJuego.avance = id
	var esperanza_antes := EstadoJuego.esperanza
	nivel.aplicar_avance()
	await _esperar(0.6)
	var d := Vector2(desp.x, desp.z)
	var en := Vector2(jugador.global_position.x, jugador.global_position.z) - d
	_comprobar(en.distance_to(local) < 0.6, "tutorial_avance: «%s» aparece %s" % [id, sitio], "en %s" % en)
	_comprobar(absf(jugador.global_position.y - nivel.altura_pisable(en + d)) < 0.5, "tutorial_avance: «%s», con los pies en el suelo" % id,
			"y %.2f, suelo %.2f" % [jugador.global_position.y, nivel.altura_pisable(en + d)])
	_comprobar(jugador.con_control() and jugador.esta_vivo(), "tutorial_avance: «%s», de pie y con el control" % id)
	if id in NivelTutorial.AVANCES_TRAS_EL_JEFE:  # la sala del sello se prueba de hechicero (t4-sala-sello)
		_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA and jugador.equipo.arma == Equipo.BASTON and jugador.equipo.tiene(Equipo.BASTON),
				"tutorial_avance: «%s», con la túnica puesta y el bastón en la mano" % id)
	else:
		_comprobar(jugador.equipo.arma == Equipo.ESPADA and jugador.equipo.defensa == Equipo.ESCUDO,
				"tutorial_avance: «%s», con la espada y el escudo" % id)
	_comprobar(EstadoJuego.esperanza == esperanza_antes + 5, "tutorial_avance: «%s», 5 de esperanza" % id,
			"%d → %d" % [esperanza_antes, EstadoJuego.esperanza])
	_comprobar(EstadoJuego.memorial_activo_en(get_tree().current_scene.scene_file_path)
			and (EstadoJuego.memorial_activo["transform"] as Transform3D).origin.distance_to(jugador.global_position) < 0.5,
			"tutorial_avance: «%s», el punto es el de reaparición" % id)
	_comprobar(EstadoJuego.avance == &"", "tutorial_avance: «%s», el avance se consume" % id)
	_comprobar(mira != "", "tutorial_avance: «%s» mira %s" % [id, mira])
	await _foto("avance_" + String(id))
