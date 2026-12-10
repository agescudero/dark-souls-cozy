extends "res://pruebas/piloto/piloto.gd"
## Caída: ataque en caída (salto propio, altura, imbloqueable, onda de radio 1, no con el bastón).


## Pone al caballero en «desde», espera, salta (si «saltar») moviéndose hacia «dir» y pulsa atacar la primera vez
## que se cumple «cuando» (se le pasa la altura sobre el suelo). Devuelve qué pasó en el aire y dónde aterrizó.
func _probar_caida(desde: Vector3, dir: Vector3, saltar: bool, cuando: Callable, fotos := false) -> Dictionary:
	jugador.global_position = desde
	jugador.velocity = Vector3.ZERO
	jugador.mirada = atan2(dir.x, dir.z)
	jugador.reset_physics_interpolation()
	await _esperar(0.5)
	var r := {"caida": false, "pulsado_a": -1.0, "altura_max": 0.0, "impacto": false, "aterriza": Vector3.ZERO}
	_mover(dir)
	if saltar:
		await _esperar(0.05)
		Input.action_press(&"saltar")
	var t := 0.0
	var en_aire := false
	while t < 3.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var h := jugador.altura_sobre_suelo()
		if not jugador.is_on_floor():
			en_aire = true
			if h < 50.0:
				r["altura_max"] = maxf(r["altura_max"], h)
			if r["pulsado_a"] < 0.0 and cuando.call(h):
				r["pulsado_a"] = h
				await _pulsar(&"atacar")
		if jugador.estado == Jugador.Estado.CAIDA:
			if fotos and not r["caida"]:
				await _esperar(0.12)
				await _foto("caida_alzada")
			r["caida"] = true
			if jugador.anim.fotograma() >= Jugador.CAIDA_IMPACTO and not r["impacto"]:
				r["impacto"] = true
				if fotos:
					await _foto("caida_impacto")
		if en_aire and jugador.is_on_floor() and r["aterriza"] == Vector3.ZERO:
			r["aterriza"] = jugador.global_position
			_mover(Vector3.ZERO)
		if en_aire and jugador.is_on_floor() and jugador.estado != Jugador.Estado.CAIDA and t > 0.3:
			break
	Input.action_release(&"saltar")
	_mover(Vector3.ZERO)
	await _esperar(0.6)
	return r


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()  # coloca enemigos a mano y no prueba la detección (ver guion sigilo)
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	var lado := get_parent().get_node(^"Esqueleto2") as Esqueleto
	var lejos := get_parent().get_node(^"Esqueleto3") as Esqueleto
	for k: Esqueleto in [e, lado, lejos]:
		k.ataca = false
		k.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE  # quietos, pero reciben golpes
		k.process_mode = Node.PROCESS_MODE_DISABLED
	e.global_position = Vector3(-2.5, 0, 3.0)  # lejos, de momento
	lado.global_position = Vector3(-1.5, 0, 3.0)
	lejos.global_position = Vector3(-0.5, 0, 3.0)
	const BORDE := Vector3(1.5, 2.05, -9.65)  # borde sur del pilar 4 (el más alto): delante, suelo a 2,05 m
	const SUR := Vector3(0, 0, 1)
	var alto := func(h: float) -> bool: return h >= 1.2
	# 1. Caer por el borde (sin saltar) y atacar en el aire: no vale
	var r := await _probar_caida(BORDE, SUR, false, alto)
	_comprobar(r["pulsado_a"] > 0.0 and not r["caida"], "caida: cayendo por un borde (sin saltar) no hay ataque en caída",
			"pulsó a %.2f m, caída %s" % [r["pulsado_a"], r["caida"]])
	# 2. Saltar desde el pilar y atacar a más de la altura del personaje: ataque en caída con impacto
	r = await _probar_caida(BORDE, SUR, true, alto)
	_comprobar(r["caida"] and r["impacto"], "caida: saltando desde alto, el ataque en caída sale y golpea al aterrizar",
			"pulsó a %.2f m, caída %s, impacto %s" % [r["pulsado_a"], r["caida"], r["impacto"]])
	var aterriza: Vector3 = r["aterriza"]
	# 3. Con esqueletos alrededor del aterrizaje:
	#    - delante, en guardia y de cara (un golpe normal lo pararía): el ataque en caída es imbloqueable;
	#    - al costado y algo detrás, pegado (radio 1, fuera del alcance del mandoble): le alcanza la onda;
	#    - al otro costado a 1,1 m (un hueco de más de medio personaje: fuera de radio 1): no le alcanza.
	e.global_position = aterriza + SUR * 0.7
	lado.global_position = aterriza + Vector3(0.5, 0, -0.3)
	lejos.global_position = aterriza + Vector3(-1.1, 0, 0)
	for k: Esqueleto in [e, lado, lejos]:
		k.vida = 3
		k.reset_physics_interpolation()
	e.modelo.rotation.y = atan2(-SUR.x, -SUR.z)  # mira hacia el caballero
	e.estado = Enemigo.Estado.ACECHO  # en guardia (no depende de dónde empezase el caballero)
	var se_cubre := e.recibir_golpe(Golpe.new(aterriza, 0.0, 0)) == Golpe.BLOQUEADO  # sin daño: solo comprueba que se cubre
	_comprobar(se_cubre, "caida: (preparación) el esqueleto de delante está en guardia y para un golpe normal")
	var vida_j := jugador.vida
	r = await _probar_caida(BORDE, SUR, true, alto, true)
	_comprobar(e.vida == 3 - Jugador.CAIDA_DANO, "caida: imbloqueable: el esqueleto en guardia recibe los 2 de daño",
			"vida %d (aterrizó en %s)" % [e.vida, r["aterriza"]])
	var d_lado: float = (lado.global_position - r["aterriza"]).length()
	var d_lejos: float = (lejos.global_position - r["aterriza"]).length()
	_comprobar(lado.vida == 3 - Jugador.CAIDA_DANO, "caida: la onda (radio 1) alcanza al esqueleto pegado al costado",
			"vida %d a %.2f m" % [lado.vida, d_lado])
	_comprobar(lejos.vida == 3, "caida: la onda no alcanza al que está fuera de radio 1", "vida %d a %.2f m" % [lejos.vida, d_lejos])
	_comprobar(jugador.vida == vida_j, "caida: el caballero no se hace daño")
	for k: Esqueleto in [e, lado, lejos]:
		_apartar(k)
	# 4. Salto normal en llano: pulsar por debajo de la altura del personaje no hace nada
	r = await _probar_caida(Vector3(0, 0, 2.5), Vector3.ZERO, true,
			func(h: float) -> bool: return h < 0.6 and jugador.velocity.y < 0.0)
	_comprobar(r["pulsado_a"] > 0.0 and not r["caida"], "caida: en un salto normal, por debajo de 0,95 m no hay ataque en caída",
			"pulsó a %.2f m bajando, caída %s" % [r["pulsado_a"], r["caida"]])
	_comprobar(r["altura_max"] < Jugador.ALTURA_PERSONAJE, "caida: desde el llano no se puede (el salto no llega a la altura del personaje)",
			"un salto en llano sube %.2f m; umbral %.2f m" % [r["altura_max"], Jugador.ALTURA_PERSONAJE])
	# 5. Con el bastón (no es arma cuerpo a cuerpo) no hay ataque en caída
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	r = await _probar_caida(BORDE, SUR, true, alto)
	_comprobar(not r["caida"], "caida: con el bastón no hay ataque en caída")
	_terminar()
