extends "res://pruebas/piloto/piloto_camara.gd"
## El sombrero del mago negro y la salida (tarea t3-derrota-sombrero, ⑨ y ⑩; CA6–CA10): hasta que se inspecciona no se sale. El
## sombrero brilla y avisa solo desde el fotograma 84; el bloqueo suave de z = 10,9 devuelve al caballero con su aviso; «Continuará…»
## no salta con los sellos ardiendo aunque se esté en la línea; el ritual (arrodillarse, hurgar, incorporarse y panel) concede la túnica
## y el bastón sin equiparlos; al cerrar el panel los sellos NO se apagan (tarea t3-cristal-pila: se apagan al romper el cristal de la pila) y no se sale.


func limite_s() -> float:
	return 120.0


func guion() -> void:
	await _preparar()
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	var eq := jugador.equipo
	var der := combate.derrota
	var ins := der.inspeccion
	_comprobar(not eq.tiene(Equipo.TUNICA) and not eq.tiene(Equipo.BASTON) and eq.tiene(Equipo.ESPADA) and eq.tiene(Equipo.ESCUDO),
			"t3_sombrero: (preparación) en el tutorial solo se tienen coraza, espada y escudo")
	await _empezar_combate()
	var mago := combate.mago
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	await _mago_herible()
	mago.fases.restaurar(1)
	mago.vida = 1
	await _esperar(0.2)
	await _golpear_al_mago(1)
	await _esperar(1.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA and not is_instance_valid(ins.interactuable),
			"t3_sombrero: durante la caída aún no hay sombrero que inspeccionar (CA6)")
	await _hasta(func() -> bool: return der.sombrero_listo, 8.0)
	await _esperar(2.0)
	var sombrero := mago.sombrero()
	_comprobar(sombrero != null and is_instance_valid(ins.interactuable) and ins.interactuable.activo, "t3_sombrero: en el fotograma 84 el sombrero ya se puede inspeccionar")
	_comprobar(ins.interactuable.texto_clave == &"t3_inspeccionar" and tr(&"t3_inspeccionar") != "t3_inspeccionar" and "Inspeccionar" in tr(&"t3_inspeccionar"),
			"t3_sombrero: su aviso es «{interactuar} Inspeccionar»")
	_comprobar(sombrero.get_node_or_null(^"Brillo") is BrilloUsable, "t3_sombrero: el sombrero lleva BrilloUsable («lo que brilla se puede usar»)")
	_comprobar(der.bloqueos_camara.activos() and combate.sello_salida.esta_bloqueando() and combate.sello_entrada.esta_bloqueando(),
			"t3_sombrero: los sellos arden y el bloqueo suave está en pie")

	# 1. Con el sello ardiendo la salida de la cámara está cerrada («Continuará…» es del tramo 4: ya no depende de él).
	_comprobar(combate.sello_salida.esta_bloqueando(), "t3_sombrero: el sello de salida arde y bloquea (CA10)")
	_colocar(_mundo(Vector2(20, 14.5)))
	await _esperar(0.4)

	# 2. Bloqueo suave: aviso, empujón hacia atrás y sin repetirse antes de 3 s.
	var m := interfaz.mensajes()
	var antes := der.bloqueos_camara.bloqueos
	var t := 0.0
	while t < 5.0 and der.bloqueos_camara.bloqueos == antes:
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(der.bloqueos_camara.bloqueos == antes + 1, "t3_sombrero: al cruzar z = 10,9 salta el bloqueo suave (CA7)", "%d" % (der.bloqueos_camara.bloqueos - antes))
	await get_tree().physics_frame
	_comprobar(tr(&"t3_bloqueo_salida") in m.aviso_visible() and tr(&"t3_bloqueo_salida") != "t3_bloqueo_salida",
			"t3_sombrero: sale «Algo arde todavía bajo el sombrero.»", m.aviso_visible())
	_mover(Vector3.ZERO)
	await _esperar(0.7)
	_comprobar(_local(jugador).y > 11.2, "t3_sombrero: y el caballero retrocede ≈ 1 m", "z %.2f" % _local(jugador).y)
	_comprobar(_local(jugador).y > combate.sello_salida.position.z + 0.5, "t3_sombrero: sin pasar nunca del sello")
	for i in 60:  # 1 s empujando otra vez hacia el norte: no repite el aviso antes de 3 s
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
	_mover(Vector3.ZERO)
	_comprobar(der.bloqueos_camara.bloqueos == antes + 1, "t3_sombrero: no se repite el aviso antes de 3 s", "%d veces" % (der.bloqueos_camara.bloqueos - antes))

	# 3. Inspeccionar: arrodillarse, hurgar, incorporarse y el panel; las piezas se dan al cerrarlo.
	var sp := _local(sombrero)
	var yo := _local(jugador)
	var dir := (yo - sp).normalized()
	await _andar_local(sp + dir * 1.2, 6.0)
	await _esperar(0.2)
	_comprobar(jugador.interaccion.elegido == ins.interactuable, "t3_sombrero: junto al sombrero, el caballero lo tiene elegido")
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(ins.en_ritual, "t3_sombrero: Y empieza la inspección")
	var vistas: Array[StringName] = []
	t = 0.0
	while t < 14.0 and not interfaz.panel_abierto():
		if ins.fase != &"" and (vistas.is_empty() or vistas[-1] != ins.fase):
			vistas.append(ins.fase)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(interfaz.panel_abierto() and tr(&"t3_tunica") in m.texto_panel(),
			"t3_sombrero: acaba en el panel «Has obtenido la túnica y el bastón de mago.» (CA8)", m.texto_panel())
	_comprobar(vistas == ([&"andar", &"arrodillarse", &"hurgar", &"incorporarse"] as Array[StringName]), "t3_sombrero: andar, arrodillarse, hurgar e incorporarse, en ese orden", str(vistas))
	_comprobar(not eq.tiene(Equipo.TUNICA) and not eq.tiene(Equipo.BASTON), "t3_sombrero: con el panel abierto aún no se tienen (se dan al cerrarlo)")
	_comprobar(combate.sello_salida.esta_bloqueando(), "t3_sombrero: no se apagan los sellos antes de cerrar el panel")
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.3)
	_comprobar(not interfaz.panel_abierto() and jugador.con_control(), "t3_sombrero: A cierra el panel y devuelve el control")
	_comprobar(eq.tiene(Equipo.TUNICA) and eq.tiene(Equipo.BASTON), "t3_sombrero: tiene la túnica y el bastón")
	_comprobar(eq.vestimenta == Equipo.CORAZA and eq.arma == Equipo.ESPADA and eq.defensa == Equipo.ESCUDO,
			"t3_sombrero: siguen puestos la coraza, la espada y el escudo (obtenidos, no equipados)", "%s, %s, %s" % [eq.vestimenta, eq.arma, eq.defensa])
	_comprobar(eq.siguiente(Equipo.Ranura.VESTIMENTA, 1) == Equipo.TUNICA, "t3_sombrero: el menú de equipo ofrece la túnica")
	var e2 := Equipo.new()
	e2.obtenidas = eq.obtenidas.duplicate()
	e2.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	_comprobar(e2.siguiente(Equipo.Ranura.ARMA, 1) == Equipo.BASTON, "t3_sombrero: y, con la túnica, el bastón (solo con túnica, como siempre)")
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.FUERA or jugador.funda.estado.estado == EstadoFunda.Estado.SACANDO,
			"t3_sombrero: las armas, que llevaba en la mano, vuelven a sacarse")
	_comprobar(EstadoJuego.sombrero_inspeccionado, "t3_sombrero: queda anotado `sombrero_inspeccionado` (CA9)")
	_comprobar(not is_instance_valid(ins.interactuable) and sombrero.get_node_or_null(^"Brillo") == null,
			"t3_sombrero: el sombrero ya no avisa ni brilla")
	# 4. Los sellos ya NO se apagan al cerrar el panel (t3-cristal-pila): arden hasta que se rompe el cristal de la pila.
	_comprobar(combate.sello_salida.arde and combate.sello_entrada.arde and combate.sello_salida.esta_bloqueando() and combate.sello_entrada.esta_bloqueando(),
			"t3_sombrero: al cerrar el panel los dos sellos siguen ardiendo")
	await _esperar(1.6)
	_comprobar(combate.sello_salida.intensidad > 0.9 and combate.sello_entrada.intensidad > 0.9 and combate.sello_salida.esta_bloqueando(),
			"t3_sombrero: y siguen ardiendo del todo pasado el tiempo en que antes se apagaban", "%.2f %.2f" % [combate.sello_salida.intensidad, combate.sello_entrada.intensidad])
	_comprobar(not EstadoJuego.cristal_pila_roto and is_instance_valid(der.cristal_pila.cristal), "t3_sombrero: el cristal de la pila sigue entero")
	# 5. Salir: sigue cerrado. El caballero no pasa de la línea de salida (bloqueo suave con el cristal pendiente, y el sello detrás).
	_colocar(_mundo(Vector2(20, 12.5)))
	await _esperar(0.3)
	await _andar_local(Vector2(20, 4.4), 4.0)
	await _hasta(func() -> bool: return jugador.con_control(), 3.0)  # que acabe el paso atrás del bloqueo antes de cerrar
	var local := Vector2(jugador.global_position.x, jugador.global_position.z) - Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	_comprobar(local.y > 9.9 and jugador.con_control(), "t3_sombrero: con el cristal entero no se sale de la cámara (CA10)", str(local))
	_terminar()
