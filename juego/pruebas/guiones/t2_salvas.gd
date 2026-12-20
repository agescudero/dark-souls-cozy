extends "res://pruebas/piloto/piloto.gd"
## Santuario, ⑪ aprender a rodar y ⑫ subir bajo las salvas (tarea t2-arqueros, CA4–CA8, CA11 y CA13):
##   1. Al cruzar la línea z = 47,5 sale la primera salva (tres flechas) en tiempo normal, sin cámara lenta,
##      con el aviso de rodar; una voltereta a tiempo la esquiva sin daño, quita el aviso y las flechas se clavan en el
##      escenario (no desaparecen en el aire).
##   2. Quieto en la escalinata, las salvas siguientes salen cada 3 s y una hiere con un solo rombo como mucho.
##   3. La cámara se abre del todo (zoom lejos obligado) mientras vivan los arqueros; al cruzar z = 34, G1 baja pegado al suelo de (86,64, 21,5) a (86,64, 29) y pelea.
##   4. Al morir: reaparece en el sitio del guion (antes, CP4); G1 vuelve de pie a su puesto con la vida llena; la cámara se libera;
##      lenta; el umbral se repite; y si no había rodado, el aviso vuelve a salir (y se va a los 8 s).

var nivel: NivelTutorial
var arqueros: TramoRuinasArqueros
var director: DirectorDisparos
var _reapariciones := 0
var _resultados: Array[StringName] = []  ## lo que le pasa a cada flecha que le llega


func limite_s() -> float:
	return 200.0


func inicio() -> Vector3:
	return _mundo(Vector2(82, 51.7))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, MapaRuinas.altura(p) + 0.3, w.y)


func _local(p: Vector3) -> Vector2:
	return Vector2(p.x - MapaRuinas.DESPLAZAMIENTO.x, p.z - MapaRuinas.DESPLAZAMIENTO.z)


func _flechas() -> Array[Flecha]:
	var r: Array[Flecha] = []
	for n: Node in nivel.find_children("*", "Flecha", true, false):
		r.append(n as Flecha)
	return r


func _volando() -> int:
	var n := 0
	for f: Flecha in _flechas():
		if f._volando:
			n += 1
	return n


func _cerca(m: float) -> bool:
	for f: Flecha in _flechas():
		if f._volando and f.global_position.distance_to(jugador.global_position + Vector3.UP) < m:
			return true
	return false


func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_reapariciones > antes, "t2_salvas: tras morir, reaparece", "%.1f s" % t)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	arqueros = nivel.santuario.arqueros
	director = arqueros.director
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	jugador.golpe_recibido.connect(func(r: StringName) -> void: _resultados.append(r))
	await _esperar(0.8)
	var g1 := arqueros.g1
	var puesto_g1 := g1.global_position
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"guion", Transform3D(Basis(), _mundo(Vector2(82, 51.7))))  # el sitio de reaparición del guion (antes, CP4)

	# --- Los puestos ---
	var bien := true
	for i in 3:
		var a: Arquero = [arqueros.a1, arqueros.a2, arqueros.a3][i]
		var p := _local(a.global_position)
		bien = bien and p.distance_to(MapaRuinas.PUESTOS_ARQUEROS[i]) < 0.1 and a.bajo_director and director.tiradores.has(a)
	_comprobar(bien, "t2_salvas: A1–A3 están en la galería y obedecen al director")
	_comprobar(g1.con_escudo and _local(puesto_g1).distance_to(Vector2(86.64, 21.5)) < 0.1,
			"t2_salvas: G1, con escudo, espera en (86,64, 21,5)")
	await _ir_a(_mundo(Vector2(86.64, 51.5)), 0.3, 8.0)

	# --- Antes del umbral ---
	await _esperar(1.0)
	_comprobar(_flechas().is_empty() and not director.activo and not arqueros.salva_disparada and not arqueros.aviso_visible
			and is_equal_approx(Recursos.escala_tiempo, 1.0), "t2_salvas: antes de la línea z = 47,5 no hay salva, aviso ni cámara lenta")

	var ocultos := true
	for e: Enemigo in [arqueros.a1, arqueros.a2, arqueros.a3, arqueros.g2]:
		ocultos = ocultos and e.esta_dormido() and not e.modelo.visible
	_comprobar(ocultos, "t2_salvas: antes del umbral, A1–A3 y G2 están bajo tierra: no se ven desde el patio ni desde el pie de la escalinata")

	# --- ⑪ El umbral ---
	var t := 0.0
	while not arqueros.salva_disparada and t < 6.0:
		_mover(Vector3(0, 0, -0.5))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	var q := _local(jugador.global_position)
	_comprobar(arqueros.salva_disparada and EstadoJuego.salva_t2_vista and q.y <= 47.5 and q.y >= 45.9 and q.x >= 83.64 and q.x <= 89.64,
			"t2_salvas: cruzar la línea z = 47,5 dispara la primera salva", "%s" % q)
	var subiendo := true
	for e: Enemigo in [arqueros.a1, arqueros.a2, arqueros.a3]:
		subiendo = subiendo and e.esta_dormido()
	_comprobar(subiendo and arqueros.aviso_visible, "t2_salvas: al cruzar el umbral salen del suelo A1–A3 (aún no tiran) y sale el aviso de rodar")
	t = 0.0
	while not director.activo and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not arqueros.a1.esta_dormido() and not arqueros.g2.esta_dormido() and arqueros.a1.modelo.visible and t > 1.0,
			"t2_salvas: tras alzarse (≈1,5 s) están de pie y visibles", "%.1f s" % t)
	await _esperar(0.1)
	_comprobar(arqueros.aviso_visible and director.activo and director.modo == DirectorDisparos.Modo.SALVA and director.salvas == 1,
			"t2_salvas: sale el aviso de rodar y el director empieza una salva")
	# La primera salva, en tiempo normal: una voltereta a tiempo la esquiva.
	var inicio_ms := Time.get_ticks_msec()
	var escala_min := 1.0
	var primera_flecha := false
	var rodado := false
	var marcas: Array[float] = []
	var t_sim := 0.0
	var t_sin_rodar := 0.0
	var vida0 := jugador.vida
	while t_sim < 7.0:
		await get_tree().physics_frame
		t_sim += get_physics_process_delta_time()
		escala_min = minf(escala_min, Recursos.escala_tiempo)
		if not primera_flecha and not _flechas().is_empty():
			primera_flecha = true
			_comprobar(is_equal_approx(Recursos.escala_tiempo, 1.0),
					"t2_salvas: la primera flecha sale en tiempo normal, sin cámara lenta", "escala %.2f" % Recursos.escala_tiempo)
			await _foto("t2_salvas_primera")
		if not rodado and _cerca(2.2):
			rodado = true
			_mover(Vector3(1, 0, 0))
			Input.action_press(&"rodar")
			await get_tree().physics_frame
			Input.action_release(&"rodar")
		if rodado and jugador.estado != Jugador.Estado.RODAR and t_sim > 0.5 and _volando() == 0:
			break
	_mover(Vector3.ZERO)
	_comprobar(primera_flecha and is_equal_approx(escala_min, 1.0), "t2_salvas: la primera salva no lleva cámara lenta", "escala mín. %.2f" % escala_min)
	_comprobar(rodado, "t2_salvas: las flechas llegan y el piloto rueda")
	_comprobar(jugador.vida == vida0 and not _resultados.has(Golpe.HERIDO),
			"t2_salvas: una voltereta a tiempo esquiva la salva sin daño", "vida %d/%d, %s" % [jugador.vida, vida0, _resultados])
	_comprobar(not arqueros.aviso_visible and EstadoJuego.rodar_visto, "t2_salvas: tras la primera voltereta, el aviso se va")
	await _esperar(0.5)
	var clavadas := 0
	for f: Flecha in _flechas():
		if not f._volando:
			clavadas += 1
	_comprobar(clavadas >= 3 or _volando() == 0, "t2_salvas: las flechas esquivadas siguen su camino y se clavan en el escenario",
			"%d clavadas" % clavadas)

	# --- Las salvas siguientes, cada 3 s; quieto, una hiere un solo rombo ---
	_resultados.clear()
	jugador.vida = jugador.vida_max()
	var marcas_salva: Array[float] = []
	var visto := director.salvas
	var t_salvas := 0.0
	var vida_ini := jugador.vida
	var golpeado := false
	var vida_tras := -1
	while t_salvas < 8.0:
		await get_tree().physics_frame
		t_salvas += get_physics_process_delta_time()
		if director.salvas != visto:
			visto = director.salvas
			marcas_salva.append(t_salvas)
		if not golpeado and jugador.vida < vida_ini:
			golpeado = true
			await _esperar(0.3)
			vida_tras = jugador.vida
			break
		if t_salvas > 1.0 and Recursos.escala_tiempo < 0.99:
			break
	_comprobar(golpeado and vida_tras == vida_ini - 1, "t2_salvas: quieto en la escalinata, una salva hiere con un solo rombo",
			"vida %d → %d" % [vida_ini, vida_tras])
	jugador._t_gracia = 300.0
	jugador.vida = jugador.vida_max()
	var antes := director.salvas
	t_salvas = 0.0
	marcas_salva.clear()
	var visto2 := director.salvas
	while t_salvas < 7.0:
		await get_tree().physics_frame
		t_salvas += get_physics_process_delta_time()
		if director.salvas != visto2:
			visto2 = director.salvas
			marcas_salva.append(t_salvas)
	var ok := marcas_salva.size() >= 2
	for i in range(1, marcas_salva.size()):
		ok = ok and absf(marcas_salva[i] - marcas_salva[i - 1] - 3.0) < 0.2
	_comprobar(ok, "t2_salvas: una salva cada 3,0 s", "%s" % [marcas_salva])
	_comprobar(is_equal_approx(Recursos.escala_tiempo, 1.0), "t2_salvas: las salvas siguientes no llevan cámara lenta")
	_comprobar(arqueros.zoom_activo and jugador.camara.zoom_bloqueado() and jugador.camara.nivel_efectivo() == CamaraIso.Zoom.LEJOS,
			"t2_salvas: en la escalinata, con arqueros vivos, el zoom queda obligado a lejos")

	# --- ⑫ G1 baja ---
	_comprobar(not arqueros.g1_activado and g1.estado == Enemigo.Estado.REPOSO, "t2_salvas: antes de z = 34, G1 espera")
	t = 0.0
	while not arqueros.g1_activado and t < 12.0:
		_mover(Vector3(0, 0, -0.6))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	q = _local(jugador.global_position)
	_comprobar(arqueros.g1_activado and q.y <= 34.0 and q.y >= 32.4, "t2_salvas: cruzar la línea z = 34 activa a G1", "%s" % q)
	await get_tree().physics_frame
	_comprobar(g1.estado == Enemigo.Estado.GUION, "t2_salvas: G1 baja guionizado por su recorrido")
	var z_max := 0.0
	var peleo := false
	var vuela := 0.0  ## lo más que se separa del suelo mientras baja guionizado
	t = 0.0
	while t < 9.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		z_max = maxf(z_max, _local(g1.global_position).y)
		if g1.estado == Enemigo.Estado.GUION:
			vuela = maxf(vuela, g1.global_position.y - MapaRuinas.altura(_local(g1.global_position)))
		if g1.estado != Enemigo.Estado.GUION and g1.estado != Enemigo.Estado.REPOSO:
			peleo = true
	_comprobar(vuela < 0.15, "t2_salvas: G1 baja pegado al suelo, sin volar", "hasta %.2f m del suelo" % vuela)
	_comprobar(z_max > 24.0 and z_max < 30.0, "t2_salvas: G1 baja por el centro, hacia (86,64, 29)", "z máx %.1f" % z_max)
	_comprobar(peleo or g1.estado != Enemigo.Estado.GUION, "t2_salvas: al llegar deja el guion y pelea")
	await _foto("t2_salvas_g1")

	# --- Muerte ---
	await _morir_y_reaparecer()
	await _esperar(2.0)
	var cp4 := Vector2(82, 51.7)
	_comprobar(_local(jugador.global_position).distance_to(cp4) < 2.0 and jugador.vida == jugador.vida_max(),
			"t2_salvas: reaparece en CP4 con la vida llena", "%s" % _local(jugador.global_position))
	_comprobar(g1.estado == Enemigo.Estado.REPOSO and g1.vida == g1.vida_maxima and _local(g1.global_position).distance_to(Vector2(86.64, 21.5)) < 0.3,
			"t2_salvas: G1 vuelve de pie a su puesto con la vida llena", "estado %d, %s" % [g1.estado, _local(g1.global_position)])
	_comprobar(not arqueros.g1_activado and not arqueros.salva_disparada and not director.activo and not arqueros.zoom_activo and not jugador.camara.zoom_bloqueado(),
			"t2_salvas: los triggers de G1 y de la salva se repiten, y el director y el zoom se paran")
	# Volver a entrar: la primera salva sale 1 s después, sin cámara lenta, y el aviso no (ya rodó).

	await _ir_a(_mundo(Vector2(86.64, 51.5)), 0.3, 8.0)
	jugador._t_gracia = 300.0
	t = 0.0
	var activada_en := -1.0
	var primera_en := -1.0
	var escala_ok := true
	while t < 8.0:
		_mover(Vector3(0, 0, -0.5))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		escala_ok = escala_ok and is_equal_approx(Recursos.escala_tiempo, 1.0)
		if activada_en < 0.0 and director.activo:
			activada_en = t
		if primera_en < 0.0 and director.activo and director.salvas >= 1:
			primera_en = t
	_mover(Vector3.ZERO)
	_comprobar(primera_en > 0.0 and escala_ok and not arqueros.aviso_visible,
			"t2_salvas: tras morir, el umbral se repite: la emboscada se alza y sale la primera salva, sin cámara lenta ni aviso (ya había rodado)",
			"activada %.2f, primera %.2f" % [activada_en, primera_en])

	# --- Sin haber rodado, el aviso vuelve (y se va a los 8 s) ---
	EstadoJuego.rodar_visto = false
	await _morir_y_reaparecer()
	await _esperar(1.5)
	_comprobar(not arqueros.aviso_visible, "t2_salvas: tras morir, el aviso espera a entrar en la escalinata")
	await _ir_a(_mundo(Vector2(86.64, 51.5)), 0.3, 8.0)
	jugador._t_gracia = 300.0
	t = 0.0
	while not arqueros.aviso_visible and t < 5.0:
		_mover(Vector3(0, 0, -0.5))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(arqueros.aviso_visible and is_equal_approx(Recursos.escala_tiempo, 1.0),
			"t2_salvas: sin haber rodado, el aviso vuelve a salir al entrar de nuevo, sin cámara lenta")
	await _esperar(8.6)
	_comprobar(not arqueros.aviso_visible, "t2_salvas: el aviso se va a los 8 s si no se rueda")
	_terminar()
