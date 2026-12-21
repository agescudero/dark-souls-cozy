extends "res://pruebas/piloto/piloto_camara.gd"
## Recargar la escena con el jefe vencido (tarea t3-derrota-sombrero, §5.9; CA12 y CA13). Tres pasadas, la escena recargándose entre
## ellas (`EstadoJuego` conserva los indicadores):
##   0  sin indicadores: pelea normal. Se vence al mago de verdad y el caballero muere antes de inspeccionar: reaparece, la sala NO
##      empieza otra vez y la entrada queda abierta (si no, no podría volver al sombrero). Se recarga.
##   1  `mago_negro_vencido` sin `sombrero_inspeccionado`: sin mago ni esqueletos, la pila encendida, el sombrero en (20, 19,7) con aviso y
##      brillo, la salida ardiendo y la entrada abierta. Se inspecciona y se recarga.
##   2  los dos indicadores: sombrero sin aviso ni brillo, túnica y bastón obtenidos (no equipados); con el cristal entero la salida sigue ardiendo
##      (t3-cristal-pila). Se recarga.
##   3  `cristal_pila_roto`: sellos apagados, sin bloqueos y la pila vacía y a oscuras. Se cierra.

static var _fase := 0
var _reapariciones := 0


func limite_s() -> float:
	return 170.0


func guion() -> void:
	await _preparar()
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	match _fase:
		0:
			await _pasada_0()
		1:
			await _pasada_1()
		2:
			await _pasada_2()
		_:
			await _pasada_3()


func _sombrero_en_sala() -> Node3D:
	return combate.get_node_or_null(^"SombreroCaido") as Node3D


func _pasada_0() -> void:
	var eq := jugador.equipo
	_comprobar(not EstadoJuego.mago_negro_vencido and not EstadoJuego.sombrero_inspeccionado and combate.estado == CombateMagoNegro.Estado.ESPERA
			and is_instance_valid(combate.mago) and combate.lacayos.lacayos.size() == 9,
			"t3_recarga: sin indicadores, la sala es la de siempre (corro de nueve y el jefe a la espera)")
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"avance", Transform3D(Basis.IDENTITY, _mundo(Vector2(20, 31.0))))
	await _vencer_al_mago()
	_comprobar(EstadoJuego.mago_negro_vencido and not EstadoJuego.sombrero_inspeccionado, "t3_recarga: vencido y sin inspeccionar")
	_comprobar(combate.sello_entrada.esta_bloqueando(), "t3_recarga: (preparación) la entrada arde mientras no se inspecciona")
	# CA13: morir ahora no reinicia la sala y deja la entrada abierta para volver.
	jugador.invulnerable_guion = false
	jugador._morir()
	await _hasta(func() -> bool: return _reapariciones > 0, 10.0)
	await _esperar(1.0)
	var sombrero := combate.mago.sombrero()
	_comprobar(_reapariciones > 0, "t3_recarga: el caballero reaparece")
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA and sombrero != null and combate.derrota.sombrero_listo and combate.mago.estado == Enemigo.Estado.MUERTO,
			"t3_recarga: morir tras vencer no reinicia la sala (el jefe sigue caído y el sombrero, ahí)", "estado %d" % combate.estado)
	_comprobar(not combate.sello_entrada.esta_bloqueando() and combate.sello_salida.esta_bloqueando(),
			"t3_recarga: la entrada queda abierta para volver y la salida sigue ardiendo")
	_comprobar(not eq.tiene(Equipo.TUNICA), "t3_recarga: la túnica sigue sin tenerse")
	_fase = 1
	get_tree().reload_current_scene()


func _pasada_1() -> void:
	var eq := jugador.equipo
	var der := combate.derrota
	var ins := der.inspeccion
	var sombrero := _sombrero_en_sala()
	_comprobar(EstadoJuego.mago_negro_vencido and not EstadoJuego.sombrero_inspeccionado, "t3_recarga: los indicadores sobreviven a la recarga")
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA and not is_instance_valid(combate.mago) and not is_instance_valid(combate.lacayos),
			"t3_recarga: sin jefe ni esqueletos", "estado %d" % combate.estado)
	_comprobar(sombrero != null and _local(sombrero).distance_to(MapaCamara.SOMBRERO_RECARGA) < 0.05,
			"t3_recarga: el sombrero está en (20, 19,7)", str(_local(sombrero).snappedf(0.01)) if sombrero else "no hay")
	_comprobar(is_instance_valid(ins.interactuable) and ins.interactuable.activo and sombrero != null and sombrero.get_node_or_null(^"Brillo") is BrilloUsable,
			"t3_recarga: con aviso y brillo")
	_comprobar(is_instance_valid(der.cristal_pila.cristal) and der.cristal_pila.cristal.lista and nivel.camara.atmosfera.esta_pila_cobalto() and not combate._llama_pila.visible
			and not interfaz.barra_jefe().visible and not jugador.camara.en_duelo(),
			"t3_recarga: el cristal flota ya surgido sobre la pila cobalto (sin llama blanca); sin barra ni cámara de duelo")
	_comprobar(combate.sello_salida.esta_bloqueando() and not combate.sello_entrada.esta_bloqueando() and der.bloqueos_camara.activos(),
			"t3_recarga: la salida arde, la entrada está abierta y los bloqueos suaves, en pie (antes del sombrero)")
	_comprobar(not eq.tiene(Equipo.TUNICA) and not eq.tiene(Equipo.BASTON), "t3_recarga: aún sin túnica ni bastón")
	# Inspeccionarlo desde aquí.
	var sp := _local(sombrero)
	await _andar_local(sp + Vector2(0, 1.2), 8.0)
	await _esperar(0.2)
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(ins.en_ritual, "t3_recarga: Y inspecciona el sombrero recargado")
	await _hasta(func() -> bool: return interfaz.panel_abierto(), 14.0)
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.4)
	_comprobar(EstadoJuego.sombrero_inspeccionado and eq.tiene(Equipo.TUNICA) and eq.tiene(Equipo.BASTON), "t3_recarga: se obtienen la túnica y el bastón")
	_fase = 2
	get_tree().reload_current_scene()


func _pasada_2() -> void:
	var eq := jugador.equipo
	var der := combate.derrota
	var sombrero := _sombrero_en_sala()
	_comprobar(EstadoJuego.mago_negro_vencido and EstadoJuego.sombrero_inspeccionado, "t3_recarga: los dos indicadores sobreviven a la recarga")
	_comprobar(sombrero != null and not is_instance_valid(der.inspeccion.interactuable) and sombrero.get_node_or_null(^"Brillo") == null,
			"t3_recarga: el sombrero, en su sitio, sin aviso ni brillo")
	_comprobar(combate.sello_salida.esta_bloqueando() and not combate.sello_entrada.esta_bloqueando() and der.bloqueos_camara.activos(),
			"t3_recarga: con el cristal entero la salida sigue ardiendo, la entrada abierta y el bloqueo suave, en pie (sombrero hecho)")
	_comprobar(is_instance_valid(der.cristal_pila.cristal) and der.cristal_pila.cristal.lista and not EstadoJuego.cristal_pila_roto,
			"t3_recarga: el cristal sigue entero y flotando")
	_comprobar(eq.tiene(Equipo.TUNICA) and eq.tiene(Equipo.BASTON), "t3_recarga: la túnica y el bastón se tienen otra vez (el Equipo no sobrevive a la escena)")
	_comprobar(eq.vestimenta == Equipo.CORAZA and eq.arma == Equipo.ESPADA and eq.defensa == Equipo.ESCUDO, "t3_recarga: sigue con coraza, espada y escudo",
			"%s, %s, %s" % [eq.vestimenta, eq.arma, eq.defensa])
	EstadoJuego.cristal_pila_roto = true
	_fase = 3
	get_tree().reload_current_scene()


func _pasada_3() -> void:
	var der := combate.derrota
	var atm := nivel.camara.atmosfera
	_comprobar(EstadoJuego.cristal_pila_roto and EstadoJuego.sombrero_inspeccionado, "t3_recarga: los tres indicadores sobreviven a la recarga")
	_comprobar(not combate.sello_salida.esta_bloqueando() and not combate.sello_entrada.esta_bloqueando() and not der.bloqueos_camara.activos(),
			"t3_recarga: con el cristal roto, sellos apagados y sin bloqueo suave")
	await _esperar(1.0)
	_comprobar(not is_instance_valid(der.cristal_pila.cristal) and not atm.esta_pila_cobalto() and atm.luz_pila.light_energy < 0.05 and not atm.motas.emitting,
			"t3_recarga: la pila, vacía y a oscuras", "%.2f" % atm.luz_pila.light_energy)
	EstadoJuego.reiniciar_partida()
	_comprobar(not EstadoJuego.mago_negro_vencido and not EstadoJuego.sombrero_inspeccionado and not EstadoJuego.cristal_pila_roto and not EstadoJuego.primer_fuego_visto,
			"t3_recarga: «Reiniciar» pone los indicadores a cero")
	_fase = 0
	_terminar()
