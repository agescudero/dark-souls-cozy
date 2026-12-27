extends "res://pruebas/piloto/piloto_ejercito.gd"
## El ejército de la explanada con coraza, espada y escudo (tarea t5-ejercito): la espera en bloque, el aviso y la
## marcha, la rotura de filas, el cerco y los dos atacantes, la huida y la vuelta a formar, morir y
## vencerlos a tajos. Con --capturas, los fotogramas de la marcha (el GIF).

var _ataques := 0
var _a_la_vez := 0
var _angulo_minimo := 180.0  ## grados entre dos que atacan a la vez (el menor visto)
var _t_minimo := INF  ## s entre el inicio de dos tajos (el menor visto)
var _golpes_sonados := 0


func limite_s() -> float:
	return 600.0


func guion() -> void:
	await _preparar()
	await _espera()
	await _herir_antes_de_la_linea()
	await _marcha()
	await _cerco()
	await _anillos()
	await _huida()
	await _muerte()
	await _a_espada()
	_terminar()


func _espera() -> void:
	_comprobar(ejercito.soldados.size() == 16 and ejercito.estado == E.ESPERA, "t5_ejercito_espada: dieciséis esperando",
			"%d, %s" % [ejercito.soldados.size(), E.keys()[ejercito.estado]])
	var sep := _separacion_minima()
	_comprobar(absf(sep - 1.2) < 0.1, "t5_ejercito_espada: en bloque, a 1,2 m", "%.2f m" % sep)
	var mal := ""
	for e in ejercito.soldados:
		if not (e.vida_maxima == 3 and not e.con_escudo and e.zona == &"t5_ejercito" and e.vista == 22.0
				and e.correa == 22.0 and sorteo_de_escena.get(e, false)):
			mal = e.name
	_comprobar(mal == "", "t5_ejercito_espada: vida 3, sin escudo, vista y correa de 22 y sueltan esperanza", mal)
	for e in ejercito.soldados:
		e.ataque_empezado.connect(func() -> void: _ataques += 1)
	_colocar(_mundo(ANTES_DE_LA_LINEA))
	var sitios: Array[Vector2] = []
	for e in ejercito.soldados:
		sitios.append(_local(e))
	await _esperar(1.5)
	var movido := 0.0
	for i in 16:
		movido = maxf(movido, _local(ejercito.soldados[i]).distance_to(sitios[i]))
	_comprobar(ejercito.estado == E.ESPERA and movido < 0.05 and not ejercito.abierto,
			"t5_ejercito_espada: antes de la línea z = 101 no se mueven", "%s, %.2f m" % [E.keys()[ejercito.estado], movido])
	await _foto("en_espera")


func _herir_antes_de_la_linea() -> void:
	var golpe := Golpe.new(jugador.global_position)
	ejercito.soldados[5].recibir_golpe(golpe)
	await _esperar(0.2)
	_comprobar(ejercito.estado == E.SUELTOS, "t5_ejercito_espada: herir a uno antes de la línea les hace romper filas",
			E.keys()[ejercito.estado])
	ejercito.reiniciar_mundo()
	await _esperar(0.5)
	_comprobar(ejercito.estado == E.ESPERA and _vivos().size() == 16 and ejercito.soldados[5].vida == 3,
			"t5_ejercito_espada: el reinicio los devuelve a su puesto con la vida llena")


func _marcha() -> void:
	var sonido := func(ev: StringName) -> void:
		if ev == &"bloqueo_espada":
			_golpes_sonados += 1
	var al_golpear: Array[float] = []
	var oir := func(ev: StringName) -> void:
		if ev == &"bloqueo_espada":
			al_golpear.append(ejercito.soldados[0].anim.fotograma())
	Sonidos.reproducido.connect(oir)
	Sonidos.reproducido.connect(sonido)
	_colocar(_mundo(PASADA_LA_LINEA))
	var t := await _hasta_estado(E.AVISO, 1.0)
	await _esperar(0.3)
	var ojos := ejercito.soldados[0].brillo_ojos()
	_comprobar(t >= 0.0 and ojos > 2.0, "t5_ejercito_espada: al cruzar la línea se encienden los ojos", "brillo %.1f" % ojos)
	_comprobar(ejercito.soldados.all(func(e: Enemigo) -> bool: return (e as Esqueleto).anim.accion == &"golpear_suelo"),
			"t5_ejercito_espada: golpean el suelo con su clip")
	await _foto("aviso")
	await _hasta_estado(E.MARCHA, 2.0)
	_comprobar(_golpes_sonados == 1, "t5_ejercito_espada: un solo golpe contra el suelo", str(_golpes_sonados))
	Sonidos.reproducido.disconnect(oir)
	_comprobar(al_golpear.size() == 1 and absf(al_golpear[0] - 8.0) < 2.5,
			"t5_ejercito_espada: el golpe suena cuando la espada toca el suelo", "fotogramas %s" % [al_golpear])
	Sonidos.reproducido.disconnect(sonido)
	await _esperar(0.3)
	var antes := ejercito.centro
	var rumbo := ejercito.rumbo
	var t_medido := 0.0
	var error := 0.0
	var gira := 0.0
	var foto := 0.0
	var zoom_max := 1.0
	var ultimo := Engine.get_physics_frames()
	while ejercito.estado == E.MARCHA and t_medido < 8.0:
		await get_tree().physics_frame
		# Por fotogramas de física y no por vueltas: guardar la foto se salta alguno.
		var d := (Engine.get_physics_frames() - ultimo) / float(Engine.physics_ticks_per_second)
		ultimo = Engine.get_physics_frames()
		t_medido += d
		foto += d
		gira = maxf(gira, rad_to_deg(absf(angle_difference(rumbo, ejercito.rumbo))) / d)
		rumbo = ejercito.rumbo
		zoom_max = maxf(zoom_max, jugador.camara.factor_zoom)
		if ejercito.estado == E.MARCHA:
			for i in 16:
				error = maxf(error, ejercito._puesto_de(i).distance_to(ejercito.soldados[i].global_position))
		if foto >= 0.1:
			foto = 0.0
			await _foto("marcha")
	var vel := ejercito.centro.distance_to(antes) / maxf(t_medido, 0.01)
	var cerca := INF
	for e in _vivos():
		cerca = minf(cerca, e.vector_al_objetivo().length())
	_comprobar(t_medido > 3.0 and absf(vel - 1.6) < 0.15, "t5_ejercito_espada: marchan en bloque a 1,6 m/s",
			"%.2f m/s durante %.1f s" % [vel, t_medido])
	_comprobar(gira <= 41.0 and error <= 0.3, "t5_ejercito_espada: giran a 40°/s como mucho sin perder el puesto",
			"%.0f°/s, error %.2f m" % [gira, error])
	_comprobar(ejercito.estado == E.SUELTOS and cerca > 5.4 and cerca <= 6.05, "t5_ejercito_espada: rompen filas a 6 m",
			"%s, el más cercano a %.2f m" % [E.keys()[ejercito.estado], cerca])
	_comprobar(ejercito.abierto and zoom_max > 1.3, "t5_ejercito_espada: encuadre lejos ×1,35", "%.2f" % zoom_max)


func _anillos() -> void:
	_colocar(_mundo(Vector2(46, 95)))
	_ataques = 0
	var sep := INF
	var parado := {}
	var peor_parado := 0.0
	var t := 0.0
	var t_primero := -1.0
	var en_6s := 0
	while t < 11.0:
		await get_tree().physics_frame
		var d := get_physics_process_delta_time()
		t += d
		_curar()
		if t_primero < 0.0 and _ataques > 0:
			t_primero = t
		if t_primero >= 0.0 and t - t_primero <= 6.0:
			en_6s = _ataques
		var atacando := 0
		for e in _vivos():
			if e.estado == Enemigo.Estado.ATAQUE:
				atacando += 1
			var fuera := e.vector_al_objetivo().length() > e.dist_acecho + 1.0
			var quieto := Vector2(e.velocity.x, e.velocity.z).length() < 0.1
			parado[e] = (parado.get(e, 0.0) as float) + d if fuera and quieto and t > 3.0 else 0.0
			peor_parado = maxf(peor_parado, parado[e])
		_a_la_vez = maxi(_a_la_vez, atacando)
		_medir_los_dos()
		if _separacion_minima() < minf(sep, 0.48):
			print("  juntos %.2f m en t %.1f: %s" % [_separacion_minima(), t,
					_vivos().map(func(e: Esqueleto) -> String: return "%s %s" % [_local(e).snappedf(0.1), Enemigo.Estado.keys()[e.estado]])])
		sep = minf(sep, _separacion_minima())
	await _foto("anillos")
	_comprobar(_a_la_vez == 2, "t5_ejercito_espada: atacan de dos en dos, nunca tres", str(_a_la_vez))
	_comprobar(_angulo_minimo >= 70.0, "t5_ejercito_espada: el segundo, desde otro lado", "%.0f°" % _angulo_minimo)
	_comprobar(_t_minimo >= 0.45, "t5_ejercito_espada: nunca los dos a la vez de salida", "%.2f s" % _t_minimo)
	_comprobar(en_6s >= 4, "t5_ejercito_espada: con el caballero quieto, los tajos se encadenan", "%d en 6 s" % en_6s)
	_comprobar(sep >= 0.45, "t5_ejercito_espada: no se amontonan", "%.2f m" % sep)
	_comprobar(peor_parado <= 2.0, "t5_ejercito_espada: ninguno se queda parado lejos", "%.1f s" % peor_parado)
	var dentro := 0
	var lejos := 0
	for e in _vivos():
		if is_equal_approx(e.dist_acecho, 1.4):
			dentro += 1
		elif e.vector_al_objetivo().length() > 1.9:
			lejos += 1
	_comprobar(dentro == 4 and lejos >= 3, "t5_ejercito_espada: cuatro cerca y el resto más atrás",
			"%d dentro, %d fuera" % [dentro, lejos])
	for e in _vivos():
		if is_equal_approx(e.dist_acecho, 1.4):
			e.morir_ya()
			break
	await _esperar(0.3)
	dentro = 0
	for e in _vivos():
		if is_equal_approx(e.dist_acecho, 1.4):
			dentro += 1
	_comprobar(dentro == 4, "t5_ejercito_espada: al caer uno de dentro, otro ocupa su sitio", str(dentro))


func _huida() -> void:
	var herido := _vivos()[0]
	herido.recibir_golpe(Golpe.new(jugador.global_position))
	await _esperar(0.6)
	var vida := herido.vida
	_colocar(_mundo(PASO))
	_curar()
	await _esperar(1.0)
	var antes := ejercito.estado
	await _esperar(0.8)
	_comprobar(antes == E.SUELTOS and ejercito.estado == E.REGRESO and not ejercito.abierto,
			"t5_ejercito_espada: tras 1,5 s fuera vuelven a formar y el encuadre se cierra",
			"%s → %s" % [E.keys()[antes], E.keys()[ejercito.estado]])
	var t := await _hasta_estado(E.ESPERA, 20.0)
	var delante := 0
	var detras := 0
	for e in _vivos():
		var local := (_local(e) - MapaDescenso.EJERCITO_CENTRO).dot(FormacionMarcha.frente(MapaDescenso.EJERCITO_RUMBO))
		if local > 0.0:
			delante += 1
		else:
			detras += 1
	_comprobar(t >= 0.0 and delante == 8 and detras == 7 and herido.vida == vida,
			"t5_ejercito_espada: se recompactan (8 y 7) con el daño que llevaban",
			"%.1f s, %d y %d, vida %d" % [t, delante, detras, herido.vida])
	await _foto("recompactados")
	_colocar(_mundo(PASADA_LA_LINEA))
	t = await _hasta_estado(E.MARCHA, 3.0)
	_comprobar(t >= 0.0, "t5_ejercito_espada: al volver, repiten el aviso y la marcha")


func _muerte() -> void:
	await _hasta_estado(E.SUELTOS, 8.0)
	var v := _vivos()
	for i in v.size() - 1:
		v[i].morir_ya()
	await _esperar(0.3)
	_comprobar(_vivos().size() == 1 and not ejercito.abierto, "t5_ejercito_espada: con uno solo en pie el encuadre vuelve a su sitio",
			"%d en pie, abierto %s" % [_vivos().size(), ejercito.abierto])
	await _morir_y_reaparecer()
	var llenos := true
	for e in ejercito.soldados:
		llenos = llenos and e.vida == 3
	_comprobar(ejercito.estado == E.ESPERA and _vivos().size() == 16 and llenos and not ejercito.abierto
			and jugador.camara.factor_zoom < 1.05, "t5_ejercito_espada: al morir vuelven los dieciséis y el encuadre se cierra",
			"%s, %d, zoom %.2f" % [E.keys()[ejercito.estado], _vivos().size(), jugador.camara.factor_zoom])


## Retrocede y rueda cuando viene un tajo; si no, va al más cercano y le da dos.
func _a_espada() -> void:
	_colocar(_mundo(PASADA_LA_LINEA))
	await _hasta_estado(E.SUELTOS, 10.0)
	var golpes := [0]
	var muertes := _reapariciones
	jugador.vida_cambiada.connect(func(v: int, m: int) -> void:
		if v < m:
			golpes[0] += 1)
	var t := 0.0
	var avisado := -1
	var centro := _mundo(Vector2(46, 93))
	while not _vivos().is_empty() and t < 320.0:
		var antes := Engine.get_physics_frames()
		if jugador.vida <= 2:  # una tanda de tajos puede quitar dos antes de la siguiente vuelta
			_curar()
		var cerca: Esqueleto = null
		var tajo: Esqueleto = null
		for e in _vivos():
			var d := e.vector_al_objetivo().length()
			if not cerca or d < cerca.vector_al_objetivo().length():
				cerca = e
			if e.estado == Enemigo.Estado.ATAQUE and d < 2.4 and e.fotograma_ataque() >= 4.0 and e.fotograma_ataque() < 8.0:
				tajo = e
		if MapaDescenso.zona_en(_local(jugador)) != &"t5_ejercito" or _local(jugador).distance_to(Vector2(46, 93)) > 7.0:
			await _ir_a(centro, 1.0, 1.5)
		elif tajo:
			var fuera := (jugador.global_position - tajo.global_position) * Vector3(1, 0, 1)
			await _rodar_hacia(fuera.normalized())
		elif cerca.vector_al_objetivo().length() > 1.3:
			await _ir_a(cerca.global_position, 1.2, 0.3)
		else:
			await _atacar_hacia(cerca.global_position, 2)
		await get_tree().physics_frame
		t += (Engine.get_physics_frames() - antes) / float(Engine.physics_ticks_per_second)
		if int(t / 10.0) != avisado:
			avisado = int(t / 10.0)
			print("  a espada %.0f s: vidas %s, caballero %s" % [t,
					ejercito.soldados.map(func(e: Esqueleto) -> int: return e.vida), _local(jugador).snappedf(0.1)])
	print("  a espada: %.0f s, %d golpes recibidos" % [t, golpes[0]])
	_comprobar(_reapariciones == muertes, "t5_ejercito_espada: el piloto no muere peleando", str(_reapariciones - muertes))
	_comprobar(_vivos().is_empty(), "t5_ejercito_espada: se les vence a espada retrocediendo y rodando",
			"quedan %d" % _vivos().size())
	_comprobar(EstadoJuego.ejercito_vencido, "t5_ejercito_espada: vencidos")


## Con dos en el aire: a qué ángulo están entre sí (vistos desde el caballero) y cuánto separa sus inicios.
func _medir_los_dos() -> void:
	var v := _vivos().filter(func(e: Esqueleto) -> bool: return e.estado == Enemigo.Estado.ATAQUE)
	if v.size() < 2:
		return
	var a: Esqueleto = v[0]
	var b: Esqueleto = v[1]
	_t_minimo = minf(_t_minimo, absf(a._t_desde_ataque - b._t_desde_ataque))
	# Al empezar el segundo (luego los dos se acercan y el caballero se mueve con los golpes).
	if minf(a._t_desde_ataque, b._t_desde_ataque) < 0.03:
		var j := Vector2(jugador.global_position.x, jugador.global_position.z)
		var pa := Vector2(a.global_position.x, a.global_position.z)
		var pb := Vector2(b.global_position.x, b.global_position.z)
		_angulo_minimo = minf(_angulo_minimo, rad_to_deg(absf((pa - j).angle_to(pb - j))))


## Con el caballero quieto, las puntas le rodean por fuera: en 6 s hay gente a ambos lados y detrás.
func _cerco() -> void:
	ejercito.reiniciar_mundo()
	await _esperar(0.5)
	_colocar(_mundo(Vector2(48, 98)))
	await _hasta_estado(E.SUELTOS, 10.0)
	var puntas: Array[Esqueleto] = []
	for i in ejercito.soldados.size():
		if ejercito._papel[i] != 0:
			puntas.append(ejercito.soldados[i])
	_comprobar(puntas.size() == 8, "t5_ejercito_espada: cuatro y cuatro en las puntas", str(puntas.size()))
	var cerca := INF
	var t := 0.0
	var cerrado := -1.0
	while t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		_curar()
		jugador._t_gracia = 1.0  # quieto de verdad: los golpes le moverían
		var j := Vector2(_local(jugador).x, _local(jugador).y)
		var frente := ejercito._eje
		var izq := 0
		var der := 0
		var detras := 0
		for e in _vivos():
			var mundo := Vector2(jugador.global_position.x, jugador.global_position.z)
			var a := rad_to_deg(TacticaCerco.angulo(mundo, Vector2(e.global_position.x, e.global_position.z), frente))
			if a < -70.0:
				izq += 1
			elif a > 70.0:
				der += 1
			if absf(a) > 135.0:
				detras += 1
			if e in puntas and e._t_desde_ataque > 30.0:  # su viaje hasta el primer tajo
				cerca = minf(cerca, _local(e).distance_to(j))
		if cerrado < 0.0 and izq >= 2 and der >= 2 and detras >= 2:
			cerrado = t
	await _foto("cerco")
	_comprobar(cerrado >= 0.0 and cerrado <= 6.0, "t5_ejercito_espada: quieto, en 6 s está rodeado", "%.1f s" % cerrado)
	_comprobar(cerca >= 1.1, "t5_ejercito_espada: las puntas rodean sin pasarle por encima", "%.2f m" % cerca)
	ejercito.reiniciar_mundo()
	_curar()
	_colocar(_mundo(PASADA_LA_LINEA))
	await _hasta_estado(E.MARCHA, 3.0)
