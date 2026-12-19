extends "res://pruebas/piloto/piloto_camara.gd"
## El corro y la cinemática de la cámara de la llama (tarea t3-ritual-fase1, ④): antes del umbral los nueve y el mago
## están quietos, de espaldas y sin reaccionar; cruzar la línea lanza la cinemática una sola vez, con sus tiempos, sin
## control ni menú; al acabar vuelven el control y la fase 1 y el sello de entrada cierra el paso. El de salida arde desde
## el principio.

var _hitos := {}


func limite_s() -> float:
	return 90.0


func guion() -> void:
	await _preparar()
	_comprobar(combate.estado == CombateMagoNegro.Estado.ESPERA and not EstadoJuego.cinematica_mago_vista, "t3_ritual: antes del umbral, a la espera")
	_comprobar(combate.lacayos.lacayos.size() == 9, "t3_ritual: hay nueve esqueletos")
	var en_su_sitio := true
	var quietos := true
	for i in 9:
		var e := combate.lacayos.lacayos[i]
		var corro: Vector2 = MapaCamara.LACAYOS[i][2]
		if _local(e).distance_to(corro) > 0.3:
			en_su_sitio = false
		if e.estado != Enemigo.Estado.GUION:
			quietos = false
	_comprobar(en_su_sitio, "t3_ritual: los nueve, en los sitios de la tabla")
	_comprobar(quietos, "t3_ritual: en marcha pero sin reaccionar al caballero (de guion)")
	_comprobar(_local(combate.mago).distance_to(MapaCamara.MAGO_CORRO) < 0.3 and combate.mago.objetivo == null,
			"t3_ritual: el mago, en el corro y de espaldas", str(_local(combate.mago).snappedf(0.1)))
	_comprobar(combate.sello_salida.esta_bloqueando(), "t3_ritual: el sello de salida arde desde el principio")
	_comprobar(not combate.sello_entrada.esta_bloqueando(), "t3_ritual: el de entrada, apagado")
	await _esperar(1.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.ESPERA, "t3_ritual: sin cruzar el umbral no pasa nada")
	var vida := jugador.vida
	await _andar_local(Vector2(20, 24.2), 10.0)
	_comprobar(combate.estado == CombateMagoNegro.Estado.CINEMATICA, "t3_ritual: cruzar z = 25 lanza la cinemática",
			"estado %d" % combate.estado)
	_comprobar(not jugador.con_control() and interfaz.menu_bloqueado, "t3_ritual: sin control y sin menú")
	var t0 := _reloj
	var cin := combate.cinematica
	var llama := combate.get_parent().find_child("LlamaPila", true, false) as Node3D
	var visto_llama_apagada := false
	var mago_encara := false
	var mago_se_eleva := false
	var barra := false
	var sello := false
	var t := 0.0
	var ultima_foto := -1.0
	while combate.estado == CombateMagoNegro.Estado.CINEMATICA and t < 20.0:
		await get_tree().physics_frame
		t = _reloj - t0
		if _capturas != "" and t - ultima_foto >= 0.2:  # con --capturas: un fotograma cada 0,2 s para el GIF
			ultima_foto = t
			await _foto("cine")
		if t > cin.t_hilo_llama - 0.2 and not _hitos.has("llama"):
			_hitos["llama"] = true
			_comprobar(llama.visible, "t3_ritual: la llama aún está en la pila antes de entrar al farolillo")
		if t > cin.t_gira - 0.1 and not _hitos.has("antes_giro"):
			_hitos["antes_giro"] = true
			_comprobar(absf(angle_difference(combate.mago.mirada, PI)) < 0.2, "t3_ritual: hasta los 3,4 s sigue de espaldas")
		if t > cin.t_gira + cin.d_gira + 0.3 and not mago_encara:
			mago_encara = absf(angle_difference(combate.mago.mirada, 0.0)) < 0.5
		if t > cin.t_eleva + 0.8 and not mago_se_eleva:
			mago_se_eleva = combate.mago.global_position.y - combate.mago._suelo > 0.5
		if t > cin.t_manotazo + 0.3 and not barra:
			barra = interfaz.barra_jefe().visible
			sello = combate.sello_entrada.esta_bloqueando()
		if t > cin.t_hilo_llama + 1.5 and not llama.visible:
			visto_llama_apagada = true
	_comprobar(visto_llama_apagada, "t3_ritual: la pila se queda a oscuras")
	_comprobar(mago_encara, "t3_ritual: se da la vuelta hacia el caballero")
	_comprobar(mago_se_eleva, "t3_ritual: se despega del suelo")
	_comprobar(barra, "t3_ritual: se llena la barra de vida")
	_comprobar(sello, "t3_ritual: arde el sello de entrada")
	var dura := _reloj - t0
	_comprobar(absf(dura - cin.t_control) < 0.6, "t3_ritual: dura lo que dice la tabla (6,6 s)", "%.2f s" % dura)
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE1 and jugador.con_control() and not interfaz.menu_bloqueado,
			"t3_ritual: al acabar, fase 1, con control y menú")
	_comprobar(EstadoJuego.cinematica_mago_vista, "t3_ritual: queda anotado que ya se vio")
	_comprobar(jugador.vida == vida, "t3_ritual: el caballero no ha perdido vida")
	_comprobar(_local(jugador).distance_to(MapaCamara.PARADA_CINEMATICA) < 0.8, "t3_ritual: se paró a mirar en su sitio",
			str(_local(jugador).snappedf(0.1)))
	# La entrada queda cerrada: no se sale por el sur.
	jugador.invulnerable_guion = true
	await _andar_local(Vector2(20, 28.0), 4.0)
	_comprobar(_local(jugador).y < 26.0, "t3_ritual: el sello de entrada cierra el paso", str(_local(jugador).snappedf(0.1)))
	# Los de a pie pelean ya; arqueros y magos van a su puesto.
	await _esperar(6.0)
	var libres := true
	for i in 9:
		if combate.lacayos.lacayos[i].estado == Enemigo.Estado.GUION:
			libres = false
	_comprobar(libres, "t3_ritual: a los 6 s ninguno sigue de guion: todos peleando")
	for i: int in [5, 6, 7, 8]:
		var p: Vector2 = MapaCamara.LACAYOS[i][3]
		_comprobar(_local(combate.lacayos.lacayos[i]).distance_to(p) < 0.8, "t3_ritual: L%d, en su puesto de combate" % (i + 1))
	_comprobar(combate.mago.global_position.y - combate.mago._suelo < 0.6 and _local(combate.mago).distance_to(MapaCamara.PUESTOS_MAGO[0]) < 1.0,
			"t3_ritual: el mago, a ras de suelo en B1", str(_local(combate.mago).snappedf(0.1)))
	_terminar()
