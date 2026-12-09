extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 2: del despertar al pergamino (beats ① ② ③ ⑦).
##   - Empieza tendido y sin armas; se levanta con un movimiento, o solo a los 4 s; sale «{mover} Moverse» y se va al
##     andar 2 m. Desarmado, atacar y defender no hacen nada.
##   - Cruzar la salida ③ desarmado le hace retroceder y avisa. Y sin nada delante abre el menú, que solo ofrece lo
##     obtenido; Y delante de las armas las recoge (y no abre el menú): espada y escudo visibles y obtenidos; ③ libre.
##   - El pergamino (con E) pausa, enseña el icono de X y no se cierra antes de 0,8 s.
## Con --capturas=<carpeta> guarda fotos de cada momento.

var nivel: NivelTutorial
var inicio_t: TutorialInicio
var interfaz: Interfaz


func inicio() -> Vector3:
	return _en(MapaTutorial.BEATS[&"B01"])


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	inicio_t = nivel.inicio
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	var m := interfaz.mensajes()
	await _esperar(0.6)
	await _foto("01_despertar_toma")
	var e: Equipo = jugador.equipo
	_comprobar(jugador.guion.esta_tendido() and not jugador.con_control(), "tutorial_inicio: empieza tendido y sin control")
	_comprobar(e.arma == Equipo.NADA and e.defensa == Equipo.NADA and e.obtenidas.size() == 1 and e.tiene(Equipo.CORAZA),
			"tutorial_inicio: empieza con la coraza, sin arma ni escudo", "%s %s %s" % [e.arma, e.defensa, e.obtenidas])
	_comprobar(not _pieza_visible(Equipo.ESPADA) and not _pieza_visible(Equipo.ESCUDO),
			"tutorial_inicio: no se ven la espada ni el escudo")
	_comprobar(jugador.camara.en_toma(), "tutorial_inicio: la cámara hace la toma de despertar")

	# 1. Se levanta con el primer movimiento
	_mover(Vector3(1, 0, -0.7))
	await _esperar(0.25)
	_mover(Vector3.ZERO)
	_comprobar(jugador.guion.levantando, "tutorial_inicio: con el primer movimiento se levanta")
	await _foto("02_levantandose")
	await _esperar_control(4.0)
	_comprobar(jugador.con_control() and not jugador.guion.esta_tendido(), "tutorial_inicio: al levantarse recupera el control")
	await _esperar(0.3)
	_comprobar("stick.svg" in m.aviso_visible(), "tutorial_inicio: sale «{mover} Moverse» con el icono del stick",
			m.aviso_visible())
	var pantalla := get_viewport().get_visible_rect()
	var r_aviso := m._aviso.get_global_rect()
	# Sin ventana la pantalla mide 64 × 64: se comprueba la colocación relativa, no que quepa.
	_comprobar(m.size.is_equal_approx(pantalla.size) and is_equal_approx(r_aviso.end.y, pantalla.size.y - 130.0)
			and is_equal_approx(r_aviso.size.x, pantalla.size.x),
			"tutorial_inicio: los textos cubren la pantalla y el aviso va anclado abajo", "%s en %s" % [r_aviso, pantalla])
	await _foto("03_aviso_mover")
	var desde := jugador.global_position
	_mover(Vector3(-1, 0, 0))
	while jugador.global_position.distance_to(desde) < 2.2:
		await get_tree().physics_frame
	_mover(Vector3.ZERO)
	await _esperar(0.6)
	_comprobar(m.aviso_visible() == "", "tutorial_inicio: andados 2 m, el aviso de mover se va")

	# 2. Y si nadie toca nada, se levanta solo a los 4 s
	jugador.guion.tumbar()
	inicio_t._despertando = true
	inicio_t._t_despertar = 0.0
	await _esperar(3.5)
	_comprobar(jugador.guion.esta_tendido() and not jugador.guion.levantando, "tutorial_inicio: sin tocar nada sigue tendido a los 3,5 s")
	await _esperar(0.8)
	_comprobar(jugador.guion.levantando, "tutorial_inicio: sin tocar nada se levanta solo a los 4 s")
	await _esperar_control(4.0)

	# 3. Desarmado, atacar y defender no hacen nada
	await _pulsar(&"atacar")
	await _esperar(0.2)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE and jugador.anim.accion == &"",
			"tutorial_inicio: desarmado, atacar no hace nada (ni animación)")
	Input.action_press(&"defender")
	await _esperar(0.3)
	_comprobar(not jugador.guardia_alta, "tutorial_inicio: desarmado, defender no alza nada")
	Input.action_release(&"defender")

	# 4. Salir desarmado: retrocede y avisa
	var b03: Vector2 = MapaTutorial.BEATS[&"B03"]
	_colocar(_en(b03 - TutorialInicio.direccion_salida() * 3.0))
	await _esperar(0.2)
	var dir := TutorialInicio.direccion_salida()
	_mover(Vector3(dir.x, 0, dir.y))
	await _esperar(2.0)
	_mover(Vector3.ZERO)
	await _esperar(0.6)
	var avance := (Vector2(jugador.global_position.x, jugador.global_position.z) - b03).dot(dir)
	_comprobar(avance < -0.5, "tutorial_inicio: desarmado no pasa de la salida ③ (retrocede)", "%.2f m pasada la línea" % avance)
	_comprobar(tr(&"tut_desarmado") in m.aviso_visible(), "tutorial_inicio: avisa «No puedo seguir desarmado.»",
			m.aviso_visible())
	await _foto("04_desarmado")

	# 5. Start abre el menú, que solo ofrece lo obtenido (antes era Y; curar-tutorial-esperanza-menus)
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"equipo")
	_restaurar_eventos(&"curar")
	await _boton_mando(JOY_BUTTON_START)
	_comprobar(interfaz._equipo.visible and get_tree().paused, "tutorial_inicio: Start abre el menú de equipo")
	_comprobar(e.siguiente(Equipo.Ranura.ARMA, 1) == Equipo.NADA and e.siguiente(Equipo.Ranura.DEFENSA, 1) == Equipo.NADA
			and e.siguiente(Equipo.Ranura.VESTIMENTA, 1) == Equipo.CORAZA,
			"tutorial_inicio: el menú solo ofrece lo obtenido (la coraza)")
	await _foto("05_menu_sin_armas")
	await _boton_mando(JOY_BUTTON_START)
	_comprobar(not interfaz._equipo.visible and not get_tree().paused, "tutorial_inicio: Start lo vuelve a cerrar")
	await _esperar(0.3)

	# 6. Recoger: delante de las armas, Y recoge y no abre el menú ni cura (aunque falte vida y haya esperanza)
	var armas := TutorialInicio.ARMAS
	_colocar(_en(armas + Vector2(-1.1, 0.6)))
	await _mirar_a(_en(armas))
	await _esperar(0.2)
	var elegido := jugador.interaccion.elegido
	_comprobar(elegido != null and elegido.texto_clave == &"tut_recoger", "tutorial_inicio: delante de las armas, se elige «Recoger»")
	_comprobar("xbox/y.svg" in m.flotante_visible(), "tutorial_inicio: el aviso flotante enseña el icono de Y",
			m.flotante_visible())
	await _foto("06_recoger")
	jugador.vida = 1
	EstadoJuego.sumar_esperanza(1)
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(not interfaz._equipo.visible and not get_tree().paused, "tutorial_inicio: con algo delante, Y no abre el menú")
	_comprobar(not jugador.con_control(), "tutorial_inicio: al recoger se pierde el control un momento")
	await _esperar(0.45)
	await _foto("07_guardia_tras_recoger")
	await _esperar_control(2.0)
	_comprobar(jugador.vida == 1 and EstadoJuego.esperanza == 1,
			"tutorial_inicio: con algo delante, Y interactúa y no cura", "vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])
	jugador.vida = jugador.vida_max()
	EstadoJuego.reiniciar_partida()
	_comprobar(e.arma == Equipo.ESPADA and e.defensa == Equipo.ESCUDO and e.tiene(Equipo.ESPADA) and e.tiene(Equipo.ESCUDO),
			"tutorial_inicio: recoger equipa y obtiene espada y escudo", "%s %s %s" % [e.arma, e.defensa, e.obtenidas])
	_comprobar(_pieza_visible(Equipo.ESPADA) and _pieza_visible(Equipo.ESCUDO), "tutorial_inicio: se ven la espada y el escudo")
	_comprobar(nivel.find_child("ArmasDelCuerpo", true, false) == null, "tutorial_inicio: las armas del suelo desaparecen")
	await _esperar(0.3)  # el aviso tarda 0,25 s en aparecer
	_comprobar(tr(&"tut_equipado") in m.aviso_visible(), "tutorial_inicio: avisa «Espada y escudo equipados»")
	await _foto("08_equipado")

	# 7. Armado, la salida ③ ya no para
	_colocar(_en(b03 - dir * 3.0))
	await _esperar(0.2)
	_mover(Vector3(dir.x, 0, dir.y))
	await _esperar(2.4)
	_mover(Vector3.ZERO)
	avance = (Vector2(jugador.global_position.x, jugador.global_position.z) - b03).dot(dir)
	_comprobar(avance > 2.0, "tutorial_inicio: armado, sale del campamento", "%.2f m pasada la línea" % avance)

	# 8. Pergamino: E lo abre, pausa, enseña el icono de X; no se cierra antes de 0,8 s
	var perg := TutorialInicio.PERGAMINO
	_colocar(_en(perg + Vector2(-1.2, -0.3)))
	await _mirar_a(_en(perg))
	await _esperar(0.2)
	await _tecla(KEY_E)
	_comprobar(interfaz.panel_abierto() and get_tree().paused, "tutorial_inicio: E delante del pergamino abre el panel y pausa")
	_comprobar("xbox/x.svg" in m.texto_panel() and "xbox/a.svg" in m._pie_panel.text,
			"tutorial_inicio: el pergamino enseña el icono de X (y A para cerrar)", m.texto_panel())
	var r_fondo := m._panel_fondo.get_global_rect()
	_comprobar(r_fondo.size.is_equal_approx(pantalla.size) and r_fondo.position.is_zero_approx(),
			"tutorial_inicio: el panel tiene detrás un fondo que cubre la pantalla (y lo centra)", str(r_fondo))
	await _foto("09_pergamino")
	_restaurar_eventos(&"confirmar")
	await _esperar(0.3)
	await _tecla(KEY_SPACE)
	_comprobar(interfaz.panel_abierto(), "tutorial_inicio: el panel no se cierra antes de 0,8 s")
	await _esperar(0.7)
	await _tecla(KEY_SPACE)
	_comprobar(not interfaz.panel_abierto() and not get_tree().paused and inicio_t.pergamino_leido,
			"tutorial_inicio: después sí se cierra con confirmar y el juego sigue")
	await _esperar(0.3)
	_comprobar(jugador.is_on_floor() and jugador.velocity.y <= 0.01, "tutorial_inicio: cerrar con Espacio no hace saltar")
	_terminar()


func _pieza_visible(p: StringName) -> bool:
	for mi: MeshInstance3D in jugador.apariencia._piezas[p]:
		if mi.is_visible_in_tree():
			return true
	return false


func _esperar_control(limite: float) -> void:
	var t := 0.0
	while not jugador.con_control() and t < limite:
		await _esperar(0.1)
		t += 0.1
