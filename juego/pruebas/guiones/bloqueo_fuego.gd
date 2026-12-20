extends "res://pruebas/piloto/piloto.gd"
## Devolver bolas de fuego con el escudo (tarea bloqueo-fuego), en la arena. Las bolas se lanzan por código desde el
## mago quieto (o desde un punto sin enemigos) para controlar los tiempos:
##   - guardia alzada de antes y sin pulsar: bloqueo normal, estalla, sin daño (CA3) y un solo golpe (CA8);
##   - ventana de parry (atacar con la guardia alzada justo antes): sale devuelta, sin contraataque ni «tac» (CA2);
##   - con un enemigo fijado lejos y otro más cerca en el cono, va al fijado; sin fijado, al cercano (CA5);
##   - defensa perfecta (alzar el escudo justo antes): sale devuelta y mata al mago; el caballero ni se mueve (CA1);
##   - sin nadie delante: rebota a 45° del frente, en horizontal, a 9 m/s, y rompe una vasija en esa línea (CA4, CA6);
##   - por la espalda hiere; sin escudo (túnica) hiere (CA7).

const VEL_ESPERADA := 20.25  ## la devuelta va un 50 % más rápida que los 13,5 m/s de antes (9 × 2,25)

var _arena: Node
var _mago: EsqueletoMago
var _devueltas := 0
var _fallidos := 0
var _golpes: Array[StringName] = []
var _frente_al_devolver := Vector3.ZERO


func inicio() -> Vector3:
	return Vector3(-1.6, 0, -37.6)


func _al_devolver() -> void:
	_devueltas += 1
	_frente_al_devolver = jugador.frente_visual()


func _al_fallar() -> void:
	_fallidos += 1


func _al_golpe(res: StringName) -> void:
	_golpes.append(res)


## Bola hostil desde «desde» contra el pecho del caballero.
func _bola(desde: Vector3, lanzador: Node3D) -> BolaFuego:
	var b := BolaFuego.new()
	_arena.add_child(b)
	b.lanzar_hostil(desde, jugador.global_position + Vector3.UP * 0.45 - desde, lanzador)
	return b


func _viva(b: Variant) -> bool:
	return is_instance_valid(b) and not (b as Node).is_queued_for_deletion()


## Espera a que la bola, aún hostil, esté a «d» m (en horizontal) del centro del caballero.
func _esperar_cerca(b: Variant, d: float, limite := 4.0) -> void:
	var t := 0.0
	while t < limite and _viva(b) and not b.devuelta:
		var v: Vector3 = (b as Node3D).global_position - jugador.global_position
		v.y = 0.0
		if v.length() <= d:
			return
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


## Espera a que la bola estalle. Devuelve si salió devuelta, su dirección y velocidad horizontales tras devolverse
## (medidas entre 0,1 y 0,25 s de juego después), si el caballero llegó a atacar y dónde terminó.
func _esperar_fin(b: Variant, limite := 4.0) -> Dictionary:
	var info := {&"devuelta": false, &"dir": Vector3.ZERO, &"vel": 0.0, &"ataco": false, &"fin": Vector3.ZERO}
	var t := 0.0
	var t_dev := 0.0
	var p0 := Vector3.INF
	var p1 := Vector3.INF
	var t0 := 0.0
	var t1 := 0.0
	while t < limite and _viva(b):
		var p: Vector3 = (b as Node3D).global_position
		info[&"fin"] = p
		info[&"ataco"] = info[&"ataco"] or jugador.estado == Jugador.Estado.ATAQUE
		if b.devuelta:
			info[&"devuelta"] = true
			if t_dev >= 0.04 and p0 == Vector3.INF:
				p0 = p
				t0 = t_dev
			elif t_dev >= 0.12 and p1 == Vector3.INF:
				p1 = p
				t1 = t_dev
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		t += dt
		if _viva(b) and b.devuelta:
			t_dev += dt
	if p0 != Vector3.INF and p1 != Vector3.INF:
		var v := (p1 - p0) * Vector3(1, 0, 1)
		info[&"dir"] = v.normalized()
		info[&"vel"] = v.length() / (t1 - t0)
	return info


func _preparar() -> void:
	jugador.vida = jugador.vida_max()
	jugador._t_gracia = 0.0
	_golpes.clear()


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()  # coloca enemigos a mano y no prueba la detección (ver guion sigilo)
	_arena = get_parent().get_node(^"Arena")
	_mago = _arena.get_node(^"MagoIzq") as EsqueletoMago
	_apartar(_arena.get_node(^"MagoDer") as Enemigo)
	for i in range(2, 6):
		_apartar(_arena.get_node(NodePath("SinEscudo%d" % i)) as Enemigo)
	var s1 := _arena.get_node(^"SinEscudo1") as Esqueleto
	s1.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE  # quieto pero con colisión (si no, la bola lo atraviesa)
	s1.process_mode = Node.PROCESS_MODE_DISABLED
	s1.global_position = Vector3(4.0, 0.0, -33.0)  # a la espalda del caballero: no cuenta hasta el caso del fijado
	s1.reset_physics_interpolation()
	_mago.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
	_mago.process_mode = Node.PROCESS_MODE_DISABLED  # quieto: las bolas las lanza el guion
	jugador.proyectil_devuelto.connect(_al_devolver)
	jugador.parry_fallido.connect(_al_fallar)
	jugador.golpe_recibido.connect(_al_golpe)
	await _esperar(0.3)
	await _mirar_a(_mago.global_position)

	# 1. Guardia alzada desde antes, sin pulsar: bloqueo normal (CA3) y un solo golpe (CA8)
	_preparar()
	Input.action_press(&"defender")
	await _esperar(0.6)
	var vida := jugador.vida
	var info := await _esperar_fin(_bola(_mago.punto_conjuro(), _mago))
	_comprobar(not info[&"devuelta"] and _devueltas == 0 and jugador.vida == vida,
			"bloqueo_fuego: con la guardia alzada de antes, la bola se bloquea y estalla sin daño ni devolución",
			"devuelta %s, señales %d, vida %d → %d" % [info[&"devuelta"], _devueltas, vida, jugador.vida])
	_comprobar(_un_golpe(Golpe.BLOQUEADO), "bloqueo_fuego: una bola bloqueada golpea una sola vez al caballero",
			str(_golpes))
	await _esperar(0.6)

	# 2. Ventana de parry: atacar con la guardia alzada ≈ 0,2 s antes del impacto (CA2)
	_preparar()
	_mago.vida = 99  # que aguante: aquí solo se mira que le llega
	var b := _bola(_mago.punto_conjuro(), _mago)
	await _esperar_cerca(b, 1.5)
	await _pulsar(&"atacar")
	info = await _esperar_fin(b)
	_comprobar(info[&"devuelta"] and _devueltas == 1 and _mago.vida == 97,
			"bloqueo_fuego: con la ventana de parry, la bola sale devuelta y alcanza al mago",
			"devuelta %s, señales %d, vida del mago %d" % [info[&"devuelta"], _devueltas, _mago.vida])
	_comprobar(not info[&"ataco"] and _fallidos == 0, "bloqueo_fuego: devolver con el parry no contraataca ni da «tac»",
			"atacó %s, fallidos %d" % [info[&"ataco"], _fallidos])
	_comprobar(_un_golpe(Golpe.PARRY), "bloqueo_fuego: una bola devuelta golpea una sola vez al caballero", str(_golpes))
	Input.action_release(&"defender")
	await _esperar(0.6)

	# 3. Fijado: el mago fijado (lejos) gana al esqueleto más cercano dentro del cono; sin fijado, el cercano (CA5)
	var hacia_mago := (_mago.global_position - jugador.global_position) * Vector3(1, 0, 1)
	s1.global_position = jugador.global_position + hacia_mago.normalized().rotated(Vector3.UP, deg_to_rad(35.0)) * 2.0
	s1.reset_physics_interpolation()
	await _esperar(0.1)
	for con_fijado: bool in [true, false]:
		_preparar()
		jugador.fijado = _mago if con_fijado else null
		var vida_mago := _mago.vida
		var vida_s1 := s1.vida
		b = _bola(_mago.punto_conjuro(), _mago)
		await _esperar_cerca(b, 1.0)
		Input.action_press(&"defender")
		info = await _esperar_fin(b)
		Input.action_release(&"defender")
		if con_fijado:
			_comprobar(info[&"devuelta"] and _mago.vida < vida_mago and s1.vida == vida_s1,
					"bloqueo_fuego: con el mago fijado, la bola va a por él y no al esqueleto más cercano",
					"mago %d → %d, esqueleto %d → %d" % [vida_mago, _mago.vida, vida_s1, s1.vida])
		else:
			_comprobar(info[&"devuelta"] and s1.vida < vida_s1 and _mago.vida == vida_mago,
					"bloqueo_fuego: sin fijado, va al enemigo más cercano dentro del cono",
					"mago %d → %d, esqueleto %d → %d" % [vida_mago, _mago.vida, vida_s1, s1.vida])
		await _esperar(0.6)
	jugador.fijado = null
	_apartar(s1)

	# 4. Defensa perfecta: alzar el escudo ≈ 0,12 s antes del impacto; la devuelta mata al mago (CA1)
	_preparar()
	_mago.vida = 2
	_devueltas = 0
	vida = jugador.vida
	b = _bola(_mago.punto_conjuro(), _mago)
	await _esperar_cerca(b, 1.0)
	var sitio := jugador.global_position
	Input.action_press(&"defender")
	var t_foto := 0.0
	while t_foto < 0.5 and _viva(b) and not b.devuelta:
		await get_tree().physics_frame
		t_foto += get_physics_process_delta_time()
	await get_tree().create_timer(0.15, true, true).timeout
	await _foto("devuelta_al_mago")  # en vuelo hacia el mago, ya blanco dorada
	info = await _esperar_fin(b)
	var movido := (jugador.global_position - sitio).length()
	Input.action_release(&"defender")
	await _esperar(0.3)
	_comprobar(info[&"devuelta"] and _devueltas == 1, "bloqueo_fuego: con la defensa perfecta, la bola sale devuelta",
			"devuelta %s, señales %d" % [info[&"devuelta"], _devueltas])
	_comprobar(_mago.vida == 0 and _mago.estado == Enemigo.Estado.MUERTO and "MagoIzq:herido" in BolaFuego.registro,
			"bloqueo_fuego: su propia bola mata al mago de un golpe",
			"vida %d, %s, registro %s" % [_mago.vida, Enemigo.Estado.keys()[_mago.estado], BolaFuego.registro])
	_comprobar(jugador.vida == vida and movido < 0.1, "bloqueo_fuego: el caballero ni pierde vida ni retrocede al devolverla",
			"vida %d → %d, movido %.2f m" % [vida, jugador.vida, movido])

	# 5. Sin nadie delante: rebote a 45° del frente, horizontal, a 9 m/s; rompe una vasija en esa línea (CA4, CA6)
	_colocar(Vector3(-1.0, 0.0, -38.5))
	await _esperar(0.2)
	await _mirar_a(jugador.global_position + Vector3.RIGHT)
	await _esperar(0.2)
	var f := jugador.frente_visual()
	var der := f.cross(Vector3.UP)
	# La bola llega desde la derecha del caballero (+Z): debe salir por su izquierda (−Z), como una pelota y una pala.
	var esperado := (f - der).normalized()
	var vasija := Destructible.new()
	_arena.add_child(vasija)
	vasija.global_position = jugador.global_position + esperado * 3.5
	_preparar()
	_devueltas = 0
	vida = jugador.vida
	b = _bola(jugador.global_position + f * 4.0 + der * 1.2 + Vector3.UP * 0.5, null)
	await _esperar_cerca(b, 1.5)
	Input.action_press(&"defender")
	await get_tree().create_timer(0.15, true, true).timeout
	await _foto("rebote")
	info = await _esperar_fin(b)
	Input.action_release(&"defender")
	var esperado_real := (_frente_al_devolver - _frente_al_devolver.cross(Vector3.UP)).normalized()
	var angulo := rad_to_deg((info[&"dir"] as Vector3).angle_to(esperado_real))
	var angulo_frente := rad_to_deg((info[&"dir"] as Vector3).angle_to(_frente_al_devolver))
	print("bloqueo_fuego: rebote dir %s, esperado %s, %.1f° del esperado, %.1f° del frente, %.2f m/s" % [info[&"dir"],
			esperado_real, angulo, angulo_frente, info[&"vel"]])
	_comprobar(info[&"devuelta"] and angulo <= 2.0 and absf(angulo_frente - 45.0) <= 2.0,
			"bloqueo_fuego: sin nadie delante, rebota a 45° del frente hacia el lado del reflejo",
			"%.1f° del esperado, %.1f° del frente" % [angulo, angulo_frente])
	_comprobar(absf(float(info[&"vel"]) - VEL_ESPERADA) < 0.5, "bloqueo_fuego: la bola devuelta va a 20,25 m/s",
			"%.2f m/s" % info[&"vel"])
	_comprobar(not _viva_vasija(vasija), "bloqueo_fuego: la bola rebotada rompe la vasija que hay en su línea",
			"fin en %s" % info[&"fin"])
	_comprobar(jugador.vida == vida and _un_golpe(Golpe.PARRY),
			"bloqueo_fuego: la bola devuelta no hiere al caballero", "vida %d → %d, golpes %s" % [vida, jugador.vida, _golpes])
	await _esperar(0.6)

	# 6. Por la espalda hiere aunque la guardia esté alzada justo a tiempo (CA7)
	_preparar()
	_devueltas = 0
	vida = jugador.vida
	b = _bola(jugador.global_position - f * 3.0 + Vector3.UP * 0.5, null)
	await _esperar_cerca(b, 1.0)
	Input.action_press(&"defender")
	info = await _esperar_fin(b)
	Input.action_release(&"defender")
	_comprobar(not info[&"devuelta"] and jugador.vida == vida - 2 and _un_golpe(Golpe.HERIDO),
			"bloqueo_fuego: por la espalda no se devuelve: hiere (2)",
			"devuelta %s, vida %d → %d, golpes %s" % [info[&"devuelta"], vida, jugador.vida, _golpes])
	await _esperar(1.2)

	# 7. Con la túnica (sin escudo) no hay guardia: hiere (CA7)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	await _esperar(0.2)
	_preparar()
	vida = jugador.vida
	b = _bola(jugador.global_position + f * 4.0 + Vector3.UP * 0.5, null)
	await _esperar_cerca(b, 1.0)
	Input.action_press(&"defender")
	info = await _esperar_fin(b)
	Input.action_release(&"defender")
	_comprobar(jugador.equipo.defensa != Equipo.ESCUDO and not info[&"devuelta"] and jugador.vida == vida - 2,
			"bloqueo_fuego: sin escudo no se devuelve: hiere (2)",
			"defensa %s, devuelta %s, vida %d → %d" % [jugador.equipo.defensa, info[&"devuelta"], vida, jugador.vida])
	_terminar()


func _viva_vasija(v: Variant) -> bool:
	return is_instance_valid(v) and not (v as Node).is_queued_for_deletion() and not ((v is Destructible) and (v as Destructible).esta_roto())


## El caballero ha recibido exactamente un golpe desde _preparar(), con ese resultado.
func _un_golpe(res: StringName) -> bool:
	return _golpes.size() == 1 and _golpes[0] == res
