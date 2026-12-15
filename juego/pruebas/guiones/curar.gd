extends "res://pruebas/piloto/piloto.gd"
## Curarse con esperanza (tarea curar-tutorial-esperanza-menus):
##   - CA7: con vida 1 y 2 esperanzas, Y empieza el gesto «curar»; en el fotograma 8 la vida se llena (cura 4; la demo
##     empieza con coraza: máximo 4) y la esperanza pasa a
##     1; durante el gesto no ataca ni rueda y anda al 30 % de la velocidad del equipo.
##   - CA8: un golpe antes del fotograma 8 corta el gesto sin curar ni gastar; uno después no deshace la cura.
##   - CA9: con la vida llena o sin esperanza, Y no hace nada (sin gesto ni gasto); sin esperanza, el contador parpadea
##     y se ve un momento.
##   - CA10: F (teclado) cura igual que Y; con el menú de pausa abierto, Y no cura.
## En el pasillo central de la sala del trono, sin la corte ni enemigos (como «carrera»).

const SALIDA := Vector3(8.6, 0, 15.0)

var _cont: ContadorEsperanza


func inicio() -> Vector3:
	return SALIDA


func guion() -> void:
	Controles.forzado = true
	for n: Node in get_tree().get_nodes_in_group(&"deambulantes"):
		var c := n as CharacterBody3D
		c.process_mode = Node.PROCESS_MODE_DISABLED
		c.visible = false
		c.collision_layer = 0
	for n: NodePath in [^"Esqueleto", ^"Esqueleto2", ^"Esqueleto3", ^"Arquero"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	_cont = (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).contador_esperanza()
	_restaurar_eventos(&"curar")
	_restaurar_eventos(&"interactuar")
	await _esperar(0.3)
	await _cura_normal()
	await _golpe_antes()
	await _golpe_despues()
	await _sin_efecto()
	await _teclado_y_pausa()
	await _aviso_una_vez()
	_terminar()


func _preparar(vida: int, esperanza: int) -> void:
	EstadoJuego.reiniciar_partida()
	EstadoJuego.sumar_esperanza(esperanza)
	jugador.vida = vida
	jugador.vida_cambiada.emit(vida, jugador.vida_max())
	_mover(Vector3.ZERO)
	await _esperar(1.0)  # que pase la invulnerabilidad de un golpe anterior y se asiente


## Espera a que el gesto llegue al fotograma «f» (o a que deje de curarse). Devuelve si sigue curándose.
func _hasta_fotograma(f: float) -> bool:
	var t := 0.0
	while jugador.estado == Jugador.Estado.CURAR and jugador.t_estado * Jugador.FPS < f and t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return jugador.estado == Jugador.Estado.CURAR


# --- CA7 ------------------------------------------------------------------------------------------------

func _cura_normal() -> void:
	await _preparar(1, 2)
	_comprobar("Cúrate" in _interfaz().mensajes().aviso_visible() and EstadoJuego.curar_visto,
			"curar: con 1 rombo sale «Cúrate con Y» la primera vez", _interfaz().mensajes().aviso_visible())
	await _boton_mando(JOY_BUTTON_Y)
	await get_tree().physics_frame
	_comprobar(jugador.estado == Jugador.Estado.CURAR and jugador.anim.accion == &"curar",
			"curar: Y empieza el gesto «curar»", "estado %s, clip %s" % [Jugador.Estado.keys()[jugador.estado], jugador.anim.accion])
	# Durante el gesto: atacar y rodar no hacen nada; se anda despacio.
	await _pulsar(&"atacar")
	await _pulsar(&"rodar")
	_mover(Vector3(1, 0, 0))
	await _hasta_fotograma(6.0)
	var v := Vector2(jugador.velocity.x, jugador.velocity.z).length()
	_comprobar(jugador.estado == Jugador.Estado.CURAR, "curar: durante el gesto, atacar y rodar no lo cortan",
			Jugador.Estado.keys()[jugador.estado])
	_comprobar(absf(v - jugador.vel_correr * Curarse.FACTOR_VEL) < 0.1, "curar: durante el gesto anda al 30 %",
			"%.2f m/s (esperado %.2f)" % [v, jugador.vel_correr * Curarse.FACTOR_VEL])
	_comprobar(jugador.vida == 1 and EstadoJuego.esperanza == 2, "curar: antes del fotograma 8 aún no cura ni gasta",
			"vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])
	await _foto("curar_recogimiento")
	await _hasta_fotograma(Curarse.EFECTO + 0.5)
	_mover(Vector3.ZERO)
	_comprobar(jugador.vida == jugador.vida_max() and EstadoJuego.esperanza == 1,
			"curar: en el fotograma 8 la vida se llena (cura 4, hasta el máximo) y la esperanza pasa a 1",
			"vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])
	_comprobar(jugador.find_child("DestelloEsperanza", false, false) != null, "curar: el caballero se ilumina de blanco")
	await _foto("curar_efecto")
	await _hasta_fotograma(Curarse.FIN + 1.0)
	await _esperar(0.1)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE and EstadoJuego.esperanza == 1,
			"curar: el gesto acaba, vuelve a LIBRE y no sale un ataque ni una voltereta pulsados durante él",
			Jugador.Estado.keys()[jugador.estado])
	await _esperar(0.6)  # el aviso se desvanece en 0,4 s
	_comprobar(_interfaz().mensajes().aviso_visible() == "", "curar: al curarse, el aviso «Cúrate» se quita",
			_interfaz().mensajes().aviso_visible())


# --- CA8 ------------------------------------------------------------------------------------------------

func _golpear() -> void:
	var g := Golpe.new(jugador.global_position + Vector3(0, 0, -1.0), 1.0, 1)
	jugador.recibir_golpe(g)


func _golpe_antes() -> void:
	await _preparar(2, 2)
	await _boton_mando(JOY_BUTTON_Y)
	await _hasta_fotograma(4.0)
	_golpear()
	await get_tree().physics_frame
	_comprobar(jugador.estado == Jugador.Estado.HERIDO, "curar: un golpe en el fotograma 4 corta el gesto",
			Jugador.Estado.keys()[jugador.estado])
	await _esperar(1.0)
	_comprobar(jugador.vida == 1 and EstadoJuego.esperanza == 2, "curar: cortado antes del fotograma 8, no cura ni gasta",
			"vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])


func _golpe_despues() -> void:
	await _preparar(1, 2)
	await _boton_mando(JOY_BUTTON_Y)
	await _hasta_fotograma(Curarse.EFECTO + 2.0)
	_golpear()
	await _esperar(1.0)
	_comprobar(jugador.vida == jugador.vida_max() - 1 and EstadoJuego.esperanza == 1,
			"curar: un golpe después del fotograma 8 no deshace la cura (máximo − 1)",
			"vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])


# --- CA9 ------------------------------------------------------------------------------------------------

func _sin_efecto() -> void:
	await _preparar(jugador.vida_max(), 2)
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar(0.2)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE and EstadoJuego.esperanza == 2 and jugador.vida == jugador.vida_max(),
			"curar: con la vida llena, Y no hace nada (ni gesto ni gasto)", Jugador.Estado.keys()[jugador.estado])
	await _preparar(1, 0)
	var parpadeos := _cont.parpadeos
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar(0.15)
	_comprobar(jugador.estado == Jugador.Estado.LIBRE and jugador.vida == 1 and EstadoJuego.esperanza == 0,
			"curar: sin esperanza, Y no hace nada", Jugador.Estado.keys()[jugador.estado])
	_comprobar(_cont.parpadeos == parpadeos + 1 and _cont.texto() == "0",
			"curar: sin esperanza, el contador parpadea y se ve un momento con el 0", "«%s»" % _cont.texto())
	await _foto("curar_sin_esperanza")
	await _esperar(1.5)
	_comprobar(_cont.texto() == "", "curar: después vuelve a ocultarse", "«%s»" % _cont.texto())


# --- CA10 -----------------------------------------------------------------------------------------------

func _teclado_y_pausa() -> void:
	await _preparar(1, 1)
	await _tecla(KEY_F)
	await _hasta_fotograma(Curarse.FIN + 1.0)
	await _esperar(0.1)
	_comprobar(jugador.vida == jugador.vida_max() and EstadoJuego.esperanza == 0, "curar: F (teclado) cura igual que Y",
			"vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])
	await _preparar(1, 1)
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	interfaz.pausar(true)
	await _boton_mando(JOY_BUTTON_Y)
	interfaz.pausar(false)
	await _esperar(0.6)
	_comprobar(jugador.vida == 1 and EstadoJuego.esperanza == 1 and jugador.estado == Jugador.Estado.LIBRE,
			"curar: con la pausa abierta, Y no cura", "vida %d, esperanza %d" % [jugador.vida, EstadoJuego.esperanza])


func _interfaz() -> Interfaz:
	return get_tree().get_first_node_in_group(&"interfaz") as Interfaz


## «Cúrate con Y» solo sale la primera vez: con 1 rombo otra vez (ya visto) no vuelve; con 3 rombos no sale nunca.
func _aviso_una_vez() -> void:
	await _preparar(3, 1)
	_comprobar(not EstadoJuego.curar_visto, "curar: con 3 rombos no sale el aviso")
	_interfaz().mensajes().ocultar_aviso()  # el de una prueba anterior aún podría verse
	await _esperar(0.6)
	EstadoJuego.curar_visto = true
	jugador.vida = 1
	jugador.vida_cambiada.emit(1, jugador.vida_max())
	await _esperar(0.5)
	_comprobar(_interfaz().mensajes().aviso_visible() == "", "curar: ya visto, con poca vida no vuelve a salir")
