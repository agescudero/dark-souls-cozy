extends "res://pruebas/piloto/piloto_camara.gd"
## El cristal de la pila (tarea t3-cristal-pila, tutorial 04 ①–③; CA1–CA9): tras vencer al mago resurge el cristal drazgo (×1,25, centro a 1,3 m,
## fijable a 12 m, pila a cobalto, sin llama blanca); antes del sombrero, examinarlo o golpearlo da el mensaje, gira al caballero y lleva la cámara al
## sombrero (sin control, con enfriamiento de 6 s); tras el sombrero, mensaje al examinarlo y aviso del acero al golpearlo; al cerrar el panel NO se
## apagan los sellos y sale `t4_atuendo`; los bloqueos de z = 10,9 y z = 25,7 (sin texto con el cristal entero); la pista; el primer fuego
## con su gesto; y la bola rompe el cristal: la onda apaga primero el sello de salida (≈ 0,8 s) y luego el de entrada (≈ 1,2 s).
## Con `--capturas=<carpeta>` guarda los fotogramas del estallido y la onda (`grab_NNNN.png`) para montar el GIF.

var _llego := false
var _lista_al_llegar := true
var _fijable_al_llegar := true
var _golpe_al_llegar: StringName = &""
var _t_rotura := -1.0
var _t_salida := -1.0
var _t_entrada := -1.0
var _roto_antes_de := false
var _roto_visto := false
var _peso_salida := 0.0  ## lo más que se ha desplazado la cámara hacia la salida tras el estallido
var _sin_control_cam := 0  ## fotogramas sin control desde el estallido
var _enfoque_salida := Vector3.ZERO  ## adónde miraba la cámara cuando estaba del todo en la salida


func limite_s() -> float:
	return 170.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _t_rotura >= 0.0 and combate:
		if _t_salida < 0.0 and not combate.sello_salida.arde:
			_t_salida = _reloj - _t_rotura
		if _t_entrada < 0.0 and not combate.sello_entrada.arde:
			_t_entrada = _reloj - _t_rotura
		var cam := combate.camara
		if cam and _reloj - _t_rotura < 4.5:
			if cam.peso_enfoque > _peso_salida:
				_peso_salida = cam.peso_enfoque
				if _peso_salida > 0.95:
					_enfoque_salida = cam.get(&"_enfoque")
			if not jugador.con_control():
				_sin_control_cam += 1


func _tajo(c: CristalDrazgo, tipo := Golpe.TIPO_TAJO) -> StringName:
	var g := Golpe.new(c.global_position + Vector3(0, 0, 2), 1.0, 1)
	g.tipo = tipo
	return c.recibir_golpe(g)


func _atuendo_visible() -> bool:
	return IconosEntrada.formatear(tr(&"t4_atuendo")) in interfaz.mensajes().aviso_visible()


func guion() -> void:
	await _preparar()
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	var der := combate.derrota
	var cp := der.cristal_pila
	var bl := der.bloqueos_camara
	var ins := der.inspeccion
	var cam := combate.camara
	var m := interfaz.mensajes()
	var atm := nivel.camara.atmosfera
	EstadoJuego.primer_fuego_visto = false
	_comprobar(not EstadoJuego.cristal_pila_roto and not is_instance_valid(cp.cristal), "t4_cristal_pila: (preparación) aún no hay cristal ni está roto")

	# 1. Vencer al mago: en el fotograma 54 la tercera llamita llega a la pila y de ella resurge el cristal.
	await _empezar_combate()
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	await _mago_herible()
	combate.mago.fases.restaurar(1)
	combate.mago.vida = 1
	combate.llama_llego.connect(func() -> void: _llego = true)
	await _esperar(0.2)
	await _golpear_al_mago(1)
	await _hasta(func() -> bool: return _llego, 8.0)
	await get_tree().physics_frame
	var c := cp.cristal
	_comprobar(is_instance_valid(c), "t4_cristal_pila: la llamita llega a la pila y resurge el cristal (CA1)")
	if not is_instance_valid(c):
		_terminar()
		return
	c.roto.connect(func() -> void: _roto_visto = true)
	_lista_al_llegar = c.lista
	_fijable_al_llegar = c.se_puede_fijar()
	_golpe_al_llegar = _tajo(c)
	_comprobar(not _lista_al_llegar and not _fijable_al_llegar and _golpe_al_llegar == Golpe.ESQUIVADO,
			"t4_cristal_pila: mientras sube no se puede golpear ni fijar (CA2)", "lista %s, fijable %s, golpe %s" % [_lista_al_llegar, _fijable_al_llegar, _golpe_al_llegar])
	_comprobar(not combate._llama_pila.visible, "t4_cristal_pila: la llama blanca no se enciende (CA1)")
	_comprobar(is_equal_approx(c.escala, 1.25) and is_equal_approx(c.altura_centro, 1.3) and is_equal_approx(c.alcance_fijado, 12.0)
			and c.interactuable and c.texto_clave == &"t4_examinar" and is_equal_approx(c.periodo_pulso, 2.0),
			"t4_cristal_pila: ×1,25, centro a 1,3 m, alcance de fijado 12 m, interactuable con `t4_examinar`, latido de 2,0 s (CA1)")
	_comprobar(c.is_in_group(&"fijables") and tr(&"t4_examinar") != "t4_examinar" and "Examinar" in tr(&"t4_examinar"), "t4_cristal_pila: es fijable y su aviso es «{interactuar} Examinar»")
	await _hasta(func() -> bool: return c.lista, 3.0)
	_comprobar(c.lista and c.se_puede_fijar(), "t4_cristal_pila: tras subir (1,2 s) ya se puede fijar y golpear (CA2)")
	await _esperar(0.3)
	var cobalto := MapaCamaraAtmosfera.COLOR_PILA_COBALTO
	_comprobar(atm.esta_pila_cobalto() and atm.luz_pila.light_color.is_equal_approx(cobalto) and atm.luz_escalinata.light_color.is_equal_approx(cobalto) and atm.motas.emitting,
			"t4_cristal_pila: LuzPila, ResplandorPila y MotasPila pasan a cobalto (CA1)", str(atm.luz_pila.light_color))
	_comprobar(cobalto.b > cobalto.r * 2.0 and cobalto.b > cobalto.g, "t4_cristal_pila: el cobalto es azul y nada blanco")
	_comprobar(atm.luz_pila.visible and atm.luz_pila.light_energy > 0.3, "t4_cristal_pila: la pila ilumina con la luz del cristal", "%.2f" % atm.luz_pila.light_energy)
	await _hasta(func() -> bool: return der.sombrero_listo, 8.0)
	await _esperar(2.0)
	_comprobar(combate.sello_salida.esta_bloqueando() and combate.sello_entrada.esta_bloqueando(),
			"t4_cristal_pila: los sellos siguen ardiendo")

	# 2. Antes del sombrero: examinarlo da el mensaje, gira al caballero y lleva la cámara al sombrero y vuelta, sin control.
	var vueltas0 := cp.vueltas
	c.examinado.emit(jugador)
	await get_tree().physics_frame
	_comprobar(tr(&"t3_bloqueo_salida") in m.narrativo_visible() and tr(&"t3_bloqueo_salida") != "t3_bloqueo_salida",
			"t4_cristal_pila: antes del sombrero, examinarlo saca «Algo arde todavía bajo el sombrero.» (CA4)", m.narrativo_visible())
	_comprobar(cp.vueltas == vueltas0 + 1 and not jugador.con_control(), "t4_cristal_pila: y el caballero pierde el control (CA4)")
	await _esperar(0.9)
	_comprobar(cam.enfocando() and not jugador.con_control(), "t4_cristal_pila: la cámara va al sombrero, sin control (CA4)", "enfoque %.2f" % cam.peso_enfoque)
	var sombrero := combate.mago.sombrero()
	var hacia := (sombrero.global_position - jugador.global_position) * Vector3(1, 0, 1)
	_comprobar(absf(angle_difference(jugador.mirada, atan2(hacia.x, hacia.z))) < 0.35, "t4_cristal_pila: el caballero se gira hacia el sombrero (CA4)",
			"%.2f rad" % absf(angle_difference(jugador.mirada, atan2(hacia.x, hacia.z))))
	await _hasta(func() -> bool: return jugador.con_control(), 5.0)
	_comprobar(jugador.con_control() and not cam.enfocando(), "t4_cristal_pila: tras la vuelta (2,6 s) vuelve el control y la cámara (CA4)")
	var msg0 := cp.mensajes_vuelta
	c.examinado.emit(jugador)
	await get_tree().physics_frame
	_comprobar(cp.vueltas == vueltas0 + 1 and cp.mensajes_vuelta == msg0 + 1 and jugador.con_control(),
			"t4_cristal_pila: repetido antes de 6 s, solo sale el mensaje (CA4)", "vueltas %d, mensajes %d" % [cp.vueltas - vueltas0, cp.mensajes_vuelta - msg0])
	var golpe := _tajo(c)
	_comprobar(golpe == Golpe.BLOQUEADO and not c.esta_roto() and cp.vueltas == vueltas0 + 1, "t4_cristal_pila: un tajo rebota, no le hace nada y tampoco repite la vuelta", str(golpe))
	await _esperar(6.2)
	golpe = _tajo(c, Golpe.TIPO_CAIDA)
	await get_tree().physics_frame
	_comprobar(cp.vueltas == vueltas0 + 2 and not jugador.con_control(), "t4_cristal_pila: pasados 6 s, también un golpe de caída (cuerpo a cuerpo) da otra vuelta (CA4)")
	await _hasta(func() -> bool: return jugador.con_control(), 5.0)

	# 3. Inspeccionar el sombrero: al cerrar el panel no se apagan los sellos y sale `t4_atuendo`.
	var sp := _local(sombrero)
	var yo := _local(jugador)
	await _andar_local(sp + (yo - sp).normalized() * 1.2, 6.0)
	await _esperar(0.2)
	await _boton_mando(JOY_BUTTON_Y)
	await _hasta(func() -> bool: return interfaz.panel_abierto(), 14.0)
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.4)
	_comprobar(EstadoJuego.sombrero_inspeccionado and jugador.equipo.tiene(Equipo.TUNICA) and jugador.equipo.tiene(Equipo.BASTON), "t4_cristal_pila: (sombrero) inspeccionado, con túnica y bastón")
	_comprobar(combate.sello_salida.esta_bloqueando() and combate.sello_entrada.esta_bloqueando() and combate.sello_salida.arde and combate.sello_entrada.arde,
			"t4_cristal_pila: al cerrar el panel NO se apagan los sellos (CA3)")
	await _esperar(0.6)
	_comprobar(_atuendo_visible() and tr(&"t4_atuendo") != "t4_atuendo", "t4_cristal_pila: sale el aviso «{atuendo} Cambiar de atuendo» (CA3)", m.aviso_visible())
	_comprobar(is_equal_approx(cp.pista.segundos, 30.0) and is_equal_approx(cp.t_pista, 30.0), "t4_cristal_pila: la pista cuenta 30 s desde el panel (CA8)")

	# 4. Después del sombrero: mensaje al examinar, aviso del acero al golpear (máx. una vez cada 4 s) y nunca se rompe con la espada.
	c.examinado.emit(jugador)
	await get_tree().physics_frame
	await _esperar(0.3)
	_comprobar(tr(&"t4_cristal_examinar") in m.narrativo_visible() and "energía" in tr(&"t4_cristal_examinar"), "t4_cristal_pila: tras el sombrero, examinarlo saca «Una energía fluye de él…» (CA5)", m.narrativo_visible())
	var aceros0 := cp.avisos_acero
	golpe = _tajo(c)
	await get_tree().physics_frame
	_comprobar(golpe == Golpe.BLOQUEADO and not c.esta_roto() and cp.avisos_acero == aceros0 + 1 and tr(&"t4_cristal_acero") in m.aviso_visible(),
			"t4_cristal_pila: la espada rebota y sale «El acero no lo dañará.» (CA5)", m.aviso_visible())
	await _esperar(1.0)
	_tajo(c)
	_comprobar(cp.avisos_acero == aceros0 + 1, "t4_cristal_pila: el aviso del acero no se repite antes de 4 s (CA5)")
	await _esperar(3.2)
	golpe = _tajo(c, Golpe.TIPO_CAIDA)
	_comprobar(golpe == Golpe.BLOQUEADO and not c.esta_roto() and cp.avisos_acero == aceros0 + 2, "t4_cristal_pila: pasados 4 s, un golpe de caída da el aviso otra vez y tampoco lo rompe (CA5)")

	# 5. Bloqueos suaves con el cristal entero: paso atrás sin texto, el cristal late fuerte (máx. una vez cada 5 s). Salida y entrada.
	await _esperar(5.0)
	_colocar(_mundo(Vector2(20, 13.5)))
	await _esperar(0.4)
	var pasos0 := bl.pasos
	var reac0 := bl.reacciones
	var aviso0 := bl.bloqueos
	var t := 0.0
	while t < 5.0 and bl.pasos == pasos0:
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await get_tree().physics_frame
	_comprobar(bl.pasos == pasos0 + 1 and bl.reacciones == reac0 + 1 and bl.bloqueos == aviso0, "t4_cristal_pila: al cruzar z = 10,9 con el cristal entero, paso atrás y reacción del cristal sin aviso del sombrero (CA7)")
	_comprobar(c.late_fuerte() and c.zumbido_db() >= CristalDrazgo.DB_FIJADO - 0.01 and c.brillo_base() >= 2.0, "t4_cristal_pila: el cristal late fuerte y su zumbido crece (CA7)",
			"%.1f dB, brillo %.1f" % [c.zumbido_db(), c.brillo_base()])
	_comprobar(not (tr(&"t3_bloqueo_salida") in m.aviso_visible()), "t4_cristal_pila: sin texto (CA7)", m.aviso_visible())
	await _esperar(0.8)
	_comprobar(_local(jugador).y > 11.2, "t4_cristal_pila: el caballero retrocede ≈ 1 m (CA7)", "z %.2f" % _local(jugador).y)
	for i in 60:
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
	_mover(Vector3.ZERO)
	_comprobar(bl.reacciones == reac0 + 1 and bl.pasos >= pasos0 + 1, "t4_cristal_pila: la reacción del cristal no se repite antes de 5 s (pero el paso atrás sí) (CA7)", "%d reacciones, %d pasos" % [bl.reacciones - reac0, bl.pasos - pasos0])
	await _esperar(5.2)
	_colocar(_mundo(Vector2(20, 24.3)))
	await _esperar(0.4)
	pasos0 = bl.pasos
	reac0 = bl.reacciones
	t = 0.0
	while t < 5.0 and bl.pasos == pasos0:
		_mover(Vector3(0, 0, 1))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(1.6)
	_comprobar(bl.pasos == pasos0 + 1 and bl.reacciones == reac0 + 1 and _local(jugador).y < 25.2, "t4_cristal_pila: lo mismo en la entrada, z = 25,7 (CA7)", "pasos %d, z %.2f" % [bl.pasos - pasos0, _local(jugador).y])
	await _hasta(func() -> bool: return jugador.con_control(), 3.0)

	# 6. La pista: solo cuenta dentro de la cámara y sin pisar un ConjuntoArcano.
	cp.pista.reiniciar()
	cp.pista.segundos = PistaCristal.SEGUNDOS
	_colocar(_mundo(Vector2(20, 20)))
	await _esperar(3.0)
	_comprobar(cp.pista.transcurrido > 2.5 and cp.pista.transcurrido < 3.5, "t4_cristal_pila: la cuenta avanza con el caballero en la cámara (CA8)", "%.1f s" % cp.pista.transcurrido)
	var antes := cp.pista.transcurrido
	_colocar(_mundo(Vector2(20, 33)))
	await _esperar(2.0)
	_comprobar(absf(cp.pista.transcurrido - antes) < 0.2, "t4_cristal_pila: en el pasillo, fuera de la cámara, se para (CA8)", "%.1f → %.1f" % [antes, cp.pista.transcurrido])
	_colocar(_mundo(Vector2(20, 20)))
	var falso := FalsoArcano.new()
	falso.add_to_group(&"arcanos")
	falso.pisado = true
	add_child(falso)
	antes = cp.pista.transcurrido
	await _esperar(2.0)
	_comprobar(absf(cp.pista.transcurrido - antes) < 0.2, "t4_cristal_pila: sobre un ConjuntoArcano se para (CA8)", "%.1f → %.1f" % [antes, cp.pista.transcurrido])
	falso.queue_free()
	await _esperar(0.2)
	var pistas0 := cp.avisos_pista
	cp.pista.segundos = cp.pista.transcurrido + 2.0
	await _esperar(2.6)
	_comprobar(cp.avisos_pista == pistas0 + 1 and cp.tipo_pista == PistaCristal.PISTA_ATUENDO and _atuendo_visible(),
			"t4_cristal_pila: a los 30 s, sin haber cambiado de atuendo, vuelve a salir `t4_atuendo` (CA8)", "%s, %s" % [cp.tipo_pista, m.aviso_visible()])
	await _esperar(2.0)
	_comprobar(cp.avisos_pista == pistas0 + 1, "t4_cristal_pila: la pista toca una sola vez (CA8)")

	# 7. Cambiar de atuendo (cruceta): el aviso se va; y la pista siguiente es `t4_fijar`.
	jugador.invulnerable_guion = false
	_colocar(_mundo(Vector2(20, 21.5)))
	await _esperar(0.3)
	await _pulsar(&"atuendo_sig")
	await _esperar(0.8)
	_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA and jugador.equipo.arma == Equipo.BASTON and cp.cambio_atuendo_visto,
			"t4_cristal_pila: la cruceta pone la túnica y el bastón")
	_comprobar(not _atuendo_visible(), "t4_cristal_pila: el aviso `t4_atuendo` se va con el primer cambio (CA3)", m.aviso_visible())
	await _hasta(func() -> bool: return jugador.con_control(), 6.0)  # estrenar la túnica: cinemática de la zona mágica
	_comprobar(jugador.con_control() and nivel.camara.arcano.derivas == 1, "t4_cristal_pila: estrenar la túnica enseña el puente y devuelve el control (zonas-magicas)")
	cp.pista.reiniciar()
	cp.pista.segundos = 2.0
	await _esperar(2.6)
	_comprobar(cp.tipo_pista == PistaCristal.PISTA_FIJAR and IconosEntrada.formatear(tr(&"t4_fijar")) in m.aviso_visible() and "fijar" in tr(&"t4_fijar"),
			"t4_cristal_pila: con el atuendo ya cambiado, la pista es «Puedes fijar objetivos con {fijar}.» (CA8)", "%s, %s" % [cp.tipo_pista, m.aviso_visible()])

	# 8. Primer fuego: el gesto de 0,9 s con `mirar_baston`, el cristal del bastón se enciende y la bola sale al acabar el clip.
	_colocar(_mundo(Vector2(20, 21.5)))
	jugador.mana = 3
	jugador.fijado = null
	jugador.orientar(Vector3(0, 0, -1))
	await _esperar(0.4)
	_comprobar(not EstadoJuego.primer_fuego_visto and not jugador.apariencia.cristal_encendido(), "t4_cristal_pila: (primer fuego) aún no se ha visto y el cristal del bastón está apagado")
	var bolas0 := get_tree().get_nodes_in_group(&"proyectiles").size()
	_grabar()
	var t_pulso := _reloj
	await _pulsar(&"atacar")
	await get_tree().physics_frame
	_comprobar(jugador.estado == Jugador.Estado.LANZAR and jugador.anim.accion == PrimerFuego.CLIP and EstadoJuego.primer_fuego_visto,
			"t4_cristal_pila: el primer disparo empieza con el gesto `mirar_baston` (CA9)", "%s, %s" % [jugador.estado, jugador.anim.accion])
	await _esperar(0.2)
	_comprobar(not jugador.apariencia.cristal_encendido(), "t4_cristal_pila: antes del fotograma 8 el cristal sigue apagado (CA9)")
	await _esperar(0.35)
	_comprobar(jugador.apariencia.cristal_encendido(), "t4_cristal_pila: en el fotograma 8 el cristal del bastón se enciende (CA9)")
	_comprobar(get_tree().get_nodes_in_group(&"proyectiles").size() == bolas0, "t4_cristal_pila: la bola aún no ha salido (CA9)")
	await _hasta(func() -> bool: return get_tree().get_nodes_in_group(&"proyectiles").size() > bolas0 or _roto_visto, 3.0)
	var t_bola := _reloj - t_pulso
	_comprobar(t_bola > 0.95 and t_bola < 1.3, "t4_cristal_pila: la bola sale al acabar el clip (≈ 0,92 s + 0,13 s de lanzar) (CA9)", "%.2f s" % t_bola)

	# 9. La bola rompe el cristal y la onda apaga los sellos: primero el de salida.
	await _hasta(func() -> bool: return _roto_visto, 3.0)
	_t_rotura = _reloj
	_roto_antes_de = EstadoJuego.cristal_pila_roto
	await get_tree().physics_frame
	_comprobar(EstadoJuego.cristal_pila_roto, "t4_cristal_pila: la bola rompe el cristal y queda anotado `cristal_pila_roto` (CA6)")
	await get_tree().physics_frame
	_comprobar(is_instance_valid(cp.onda), "t4_cristal_pila: nace la onda cobalto en la pila (CA6)")
	if is_instance_valid(cp.onda):
		await _esperar(0.5)
		_comprobar(is_instance_valid(cp.onda) and absf(cp.onda.radio - 4.0) < 1.0 and cp.onda.velocidad == 8.0, "t4_cristal_pila: corre a 8 m/s (a los 0,5 s, ≈ 4 m) (CA6)", "%.1f m" % cp.onda.radio if is_instance_valid(cp.onda) else "borrada")
	await _hasta(func() -> bool: return _t_entrada >= 0.0, 4.0)
	_comprobar(_t_salida > 0.55 and _t_salida < 1.1, "t4_cristal_pila: el sello de salida se apaga al llegarle la onda (≈ 0,8 s) (CA6)", "%.2f s" % _t_salida)
	_comprobar(_t_entrada > 0.95 and _t_entrada < 1.5 and _t_entrada > _t_salida + 0.2, "t4_cristal_pila: el de entrada, después (≈ 1,2 s) (CA6)", "%.2f s (salida %.2f)" % [_t_entrada, _t_salida])
	await _esperar(1.6)
	_grabando = false
	_comprobar(combate.sello_salida.intensidad <= 0.01 and combate.sello_entrada.intensidad <= 0.01 and not combate.sello_salida.esta_bloqueando() and not combate.sello_entrada.esta_bloqueando(),
			"t4_cristal_pila: los dos sellos apagados del todo (CA6)", "%.2f %.2f" % [combate.sello_salida.intensidad, combate.sello_entrada.intensidad])
	_comprobar(nivel.camara.atmosfera.haz_salida.visible and not atm.esta_pila_cobalto(), "t4_cristal_pila: se enciende el haz de luna de la salida y la pila queda a oscuras (CA6)")
	await _esperar(1.0)
	_comprobar(atm.luz_pila.light_energy < 0.05 and not atm.motas.emitting, "t4_cristal_pila: pila a oscuras y sin motas", "%.2f" % atm.luz_pila.light_energy)
	_comprobar(_peso_salida > 0.95 and _enfoque_salida.distance_to(combate.sello_salida.global_position + Vector3.UP * 0.45) < 0.1,
			"t4_cristal_pila: al estallar, la cámara se centra en las llamas de la salida (CA6)", "peso %.2f, a %.2f m" % [_peso_salida, _enfoque_salida.distance_to(combate.sello_salida.global_position)])
	_comprobar(not cam.enfocando() and _sin_control_cam == 0, "t4_cristal_pila: tras verlas retirarse la cámara vuelve al caballero, que no pierde el control (CA6)", "peso %.2f, %d fotogramas sin control" % [cam.peso_enfoque, _sin_control_cam])
	_comprobar(not is_instance_valid(cp.cristal) and not is_instance_valid(cp.onda), "t4_cristal_pila: no quedan restos del cristal ni de la onda")
	var aviso_pos := bl.pasos
	_colocar(_mundo(Vector2(20, 13.5)))
	await _esperar(0.3)
	await _andar_local(Vector2(20, 4.4), 12.0)
	_comprobar(_local(jugador).y < 5.0 and bl.pasos == aviso_pos, "t4_cristal_pila: con el cristal roto no hay bloqueo y se sale de la cámara andando (CA7)", "z %.2f, pasos %d" % [_local(jugador).y, bl.pasos - aviso_pos])
	_terminar()


## Con `--capturas=<carpeta>`: los fotogramas del primer fuego, el estallido y la onda, para montar el GIF (`grab_NNNN.png`).
var _grabando := false


func _grabar() -> void:
	if _capturas == "":
		return
	_grabando = true
	var n := 0
	while _grabando:
		await RenderingServer.frame_post_draw
		n += 1
		var img := get_viewport().get_texture().get_image()
		img.resize(640, 360, Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/grab_%04d.png" % [_capturas, n])


## Un conjunto arcano de mentira (el grupo `&"arcanos"` que usará `vista-arcana`): solo lo que la pista le pregunta.
class FalsoArcano extends Node:
	var pisado := false

	func pisa(_quien: Node3D) -> bool:
		return pisado
