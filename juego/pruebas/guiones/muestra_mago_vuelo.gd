extends "res://pruebas/piloto/piloto.gd"
## Escena de muestra del mago negro, ciclo de la fase 2 (tarea mago-negro-jefe, CA2, CA3, CA12): despega a 2,2 m, vuela
## de esquina en esquina sin saltos ni parpadeos de clip, mira siempre al caballero, tiene aro en el suelo, se le puede
## fijar a 15–20 m sin perderlo mientras vuela y un esqueleto sigue a 9 m. Con --capturas=<carpeta> y ventana, deja
## fotogramas seguidos del vuelo (para el GIF).

var _muestra: Node
var _mago: MagoNegro


func inicio() -> Vector3:
	return Vector3(0, 0, 6)


func guion() -> void:
	Controles.forzado = true
	_muestra = get_parent()
	_mago = _muestra.get(&"mago") as MagoNegro
	_comprobar(_mago != null, "muestra_mago_vuelo: la escena trae al mago negro")
	if not _mago:
		_terminar()
		return
	_comprobar(_mago.jefe and _mago.vida_maxima == 40 and not _mago.suelta_esperanza,
			"muestra_mago_vuelo: es jefe de 40 de vida y no suelta esperanza")
	# El alcance de fijado: 20 m el jefe, 9 m el resto (CA3).
	var otro := Enemigo.new()
	_comprobar(is_equal_approx(jugador.fijador.alcance_de(_mago), 20.0) and is_equal_approx(jugador.fijador.alcance_de(otro), 9.0),
			"muestra_mago_vuelo: se fija al jefe a 20 m y al resto a 9 m",
			"%.1f / %.1f" % [jugador.fijador.alcance_de(_mago), jugador.fijador.alcance_de(otro)])
	otro.free()

	await _esperar(0.3)
	# Despega hasta 2,2 m.
	var t := 0.0
	while t < 4.0 and _mago.global_position.y < 2.1:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_mago.global_position.y > 2.0, "muestra_mago_vuelo: se eleva a unos 2,2 m", "%.2f m" % _mago.global_position.y)

	# Medimos 8 s de vuelo: saltos de posición, clips y mirada.
	jugador.fijado = _mago
	var previo := _mago.global_position
	var salto_max := 0.0
	var vel_max := 0.0
	var cambios_clip := 0
	var clip := _mago.anim.accion
	var fijado_siempre := true
	var mira_mal := 0
	var aro_visto := false
	var fotos := 0
	var distancia_max := 0.0
	var tt := 0.0
	var marco_previo := Engine.get_physics_frames()
	var t_foto := 0.0
	while tt < 8.0:
		await get_tree().physics_frame
		var marco := Engine.get_physics_frames()
		var dt := float(maxi(marco - marco_previo, 1)) / Engine.physics_ticks_per_second  # con ventana, guardar la foto salta pasos
		marco_previo = marco
		tt += dt
		var p := _mago.global_position
		var salto := p.distance_to(previo)
		salto_max = maxf(salto_max, salto)
		vel_max = maxf(vel_max, salto / dt)
		previo = p
		if _mago.anim.accion != clip:
			cambios_clip += 1
			clip = _mago.anim.accion
		fijado_siempre = fijado_siempre and jugador.fijado == _mago
		distancia_max = maxf(distancia_max, p.distance_to(jugador.global_position))
		var al_jugador := (jugador.global_position - p) * Vector3(1, 0, 1)
		if al_jugador.length() > 0.5 and _mago.frente_visual().dot(al_jugador.normalized()) < 0.6:
			mira_mal += 1
		var aro := _mago.get_node_or_null(^"AroSuelo") as Node3D
		aro_visto = aro_visto or (aro != null and aro.visible)
		t_foto += dt
		if t_foto >= 0.1 and fotos < 70:
			t_foto = 0.0
			fotos += 1
			await _foto("vuelo")
	_comprobar(salto_max < 0.35, "muestra_mago_vuelo: vuela sin saltos de posición", "mayor salto %.3f m en un paso" % salto_max)
	_comprobar(vel_max < 14.0, "muestra_mago_vuelo: la velocidad máxima es razonable", "%.1f m/s, salto mayor %.3f m" % [vel_max, salto_max])
	_comprobar(cambios_clip <= 14, "muestra_mago_vuelo: el clip no parpadea (≤ 14 cambios en 8 s)", "%d cambios" % cambios_clip)
	_comprobar(fijado_siempre, "muestra_mago_vuelo: lo fijado no se pierde en vuelo (hasta %.1f m)" % distancia_max)
	_comprobar(mira_mal < 30, "muestra_mago_vuelo: mira siempre al caballero", "%d pasos mal encarado" % mira_mal)
	_comprobar(aro_visto, "muestra_mago_vuelo: el aro naranja se ve en el suelo mientras vuela")
	jugador.fijado = null

	# Herido en pleno vuelo (tarea pulido-tutorial): encaja el golpe con el clip `recibir_dano` sin dejar de volar.
	await _esperar(0.3)
	_comprobar(_mago._bucle_libre and _mago.anim.accion != &"recibir_dano", "muestra_mago_vuelo: antes del golpe vuela con un clip de flotar", str(_mago.anim.accion))
	var antes := _mago.global_position
	var golpe := Golpe.new(jugador.global_position, 1.0, 1)
	golpe.tipo = Golpe.TIPO_BOLA_DEVUELTA
	var resultado := _mago.recibir_golpe(golpe)
	await get_tree().physics_frame
	_comprobar(resultado == Golpe.HERIDO and _mago.anim.accion == &"recibir_dano",
			"muestra_mago_vuelo: herido en vuelo reproduce recibir_dano", "%s, clip %s" % [resultado, _mago.anim.accion])
	await _esperar(0.3)
	_comprobar(_mago.en_vuelo and _mago.anim.accion == &"recibir_dano" and _mago.global_position.distance_to(antes) > 0.2,
			"muestra_mago_vuelo: mientras encaja el golpe sigue volando", "a %.2f m" % _mago.global_position.distance_to(antes))
	await _esperar(1.0)
	_comprobar(_mago.anim.accion != &"recibir_dano",
			"muestra_mago_vuelo: acabado el clip, el mago sigue con lo suyo (flotar o lanzar)", str(_mago.anim.accion))
	_terminar()
