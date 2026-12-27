extends "res://pruebas/piloto/piloto.gd"
## El combate de la sala del foso y su cierre (tarea t2-sala-foso, CA3–CA10), con la cinemática dada por vista:
##   - la puerta cerrada no se pasa;
##   - turnos: un mago cada vez, con su intervalo; la bola quita 1; tras una columna no le llega ninguna;
##   - avisos: «t2_devolver» se va solo a los 10 s, y el recordatorio sale a la cuarta bola parada;
##   - devolviendo con defensa perfecta caen los tres, desde el borde y desde la altura de las columnas;
##   - con el último: silencio, llamita que cruza y se recoge, puerta que se hunde; después, el memorial de K;
##   - con la puerta abierta se sale al pasillo del tramo 3 sin carga (el «Continuará…» está al final del tramo 3: t3_recorrido).

const LLEGADA_PASILLO := 127.0  ## x local del tramo 2 (13 en el tramo 3): ya dentro del pasillo, pasada la costura

var nivel: NivelTutorial
var foso: SecuenciaFoso
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
var _bolas: Array[BolaFuego] = []
var _lanzadores: Array[EsqueletoMago] = []
var _instantes: PackedFloat32Array = []
var _reloj := 0.0
var _max_conjurando := 0


func limite_s() -> float:
	return 240.0


func inicio() -> Vector3:
	return _en(Vector2(101.2, 23))


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + _o
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _physics_process(delta: float) -> void:
	_reloj += delta
	if foso and not foso.magos.is_empty():
		var n := 0
		for m in foso.magos:
			if is_instance_valid(m) and m.tirando():
				n += 1
		_max_conjurando = maxi(_max_conjurando, n)


func _interfaz() -> Interfaz:
	return get_tree().get_first_node_in_group(&"interfaz") as Interfaz


func _aviso() -> String:
	return _interfaz().mensajes().aviso_visible()


func _vivos() -> int:
	return foso.combate.director.vivos()


func _sanar() -> void:
	jugador.vida = jugador.vida_max()
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())
	jugador._t_gracia = 0.0


## Espera a la siguiente bola de mago y la devuelve (nodo), o null si no sale en «limite» s. Mientras, mantiene sano al
## caballero si «sano».
func _siguiente_bola(limite: float, sano := true) -> BolaFuego:
	var antes := _bolas.size()
	var t := 0.0
	while t < limite:
		if sano and jugador.vida < 2:
			_sanar()
		if _bolas.size() > antes:
			return _bolas.back()
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return null


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.8)
	foso = nivel.santuario.foso
	await _puerta_cerrada()
	# La sala tal como queda al terminar la cinemática, con el caballero en su marca.
	EstadoJuego.cinematica_foso_vista = true
	foso.k.yacer()
	foso.magos[SecuenciaFoso.M3].queue_free()
	foso.magos[SecuenciaFoso.M3] = null
	for m in foso.magos:
		if m:
			m.bola_lanzada.connect(func(b: BolaFuego) -> void:
				_bolas.append(b)
				_lanzadores.append(m)
				_instantes.append(_reloj))
	_colocar(_en(MapaRuinas.FOSO_PARADA))
	await _esperar(0.3)
	foso.call(&"_empezar_combate", true)
	await _primera_bola_y_dano()
	await _turnos_y_columna()
	await _avisos()
	await _calma()
	await _devolver_las_tres()
	await _cierre()
	await _memorial()
	await _salida()
	_terminar()


func _puerta_cerrada() -> void:
	var puerta := nivel.santuario.puerta
	_comprobar(not puerta.esta_abierta, "t2_foso_devolver: la puerta empieza cerrada")
	EstadoJuego.cinematica_foso_vista = true  # que ir hasta la puerta no lance la escena
	_colocar(_en(Vector2(117.6, 27.5)))
	await _esperar(0.3)
	var t := 0.0
	while t < 3.0:
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(1.0)
	await _foto("puerta_cerrada")
	var x := jugador.global_position.x - _o.x
	_comprobar(x < MapaRuinas.PUERTA[0].x, "t2_foso_devolver: con la puerta cerrada no se pasa", "x %.2f" % x)
	_comprobar(not nivel.descenso.fin.cruzado, "t2_foso_devolver: ni sale el «Continuará…»")


func _primera_bola_y_dano() -> void:
	var t0 := _reloj
	_colocar(_en(Vector2(111, 24)))
	await _esperar(0.45)
	_comprobar(tr(&"t2_devolver").get_slice("{", 0) in _aviso(), "t2_foso_devolver: al empezar sale «t2_devolver»", _aviso())
	await _foto("aviso_devolver")
	_sanar()
	var b := await _siguiente_bola(5.0, false)
	_comprobar(b != null and absf(_reloj - t0 - 1.5) < 0.35, "t2_foso_devolver: la primera bola sale a los 1,5 s",
			"%.2f s" % (_reloj - t0))
	if not b:
		return
	var vida := jugador.vida
	var t := 0.0
	while t < 4.0 and jugador.vida == vida:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(vida - jugador.vida == 1, "t2_foso_devolver: la bola del tutorial quita 1", "%d → %d" % [vida, jugador.vida])


func _turnos_y_columna() -> void:
	_sanar()
	await _esperar(1.2)  # que se le pase el empujón de la bola anterior
	_sanar()
	# Detrás de la columna del oeste, respecto a los magos.
	_colocar(_en(Vector2(107.0, 27.25)))
	await _esperar(0.2)
	_max_conjurando = 0
	_instantes.clear()
	var vida := jugador.vida
	var t := 0.0
	while t < 12.5:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_instantes.size() >= 4, "t2_foso_devolver: los magos siguen tirando por turnos", str(_instantes))
	_comprobar(_max_conjurando == 1, "t2_foso_devolver: nunca conjuran dos a la vez", str(_max_conjurando))
	if _instantes.size() >= 4:
		var media := (_instantes[_instantes.size() - 1] - _instantes[0]) / (_instantes.size() - 1)
		_comprobar(absf(media - 2.4) < 0.25, "t2_foso_devolver: con tres magos, una bola cada 2,4 s", "%.2f s" % media)
	_comprobar(jugador.vida == vida, "t2_foso_devolver: tras la columna no le llega ninguna", "%d → %d" % [vida, jugador.vida])
	jugador.vida = 1
	EstadoJuego.esperanza = 3
	_restaurar_eventos(&"curar")
	await _boton_mando(JOY_BUTTON_Y)
	t = 0.0
	while t < 3.0 and jugador.vida == 1:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(jugador.vida > 1, "t2_foso_devolver: y puede curarse", "vida %d" % jugador.vida)
	await _esperar(1.0)


func _avisos() -> void:
	# Ya han pasado más de 10 s sin devolver ninguna: el primer aviso se ha ido solo.
	_comprobar(foso.combate.aviso != &"t2_devolver", "t2_foso_devolver: «t2_devolver» se va a los 10 s sin devolver")
	var combate := foso.combate
	combate.recordatorio.reiniciar()
	for i in 3:
		combate.call(&"_al_resolver", Golpe.BLOQUEADO)
	await _esperar(0.3)
	_comprobar(combate.recordatorios == 0, "t2_foso_devolver: con tres paradas aún no hay recordatorio")
	combate.call(&"_al_resolver", Golpe.BLOQUEADO)
	await _esperar(0.6)
	_comprobar(combate.recordatorios == 1 and combate.aviso == &"t2_devolver_recordatorio"
			and tr(&"t2_devolver_recordatorio").get_slice("{", 0) in _aviso(),
			"t2_foso_devolver: a la cuarta, sale el recordatorio", _aviso())
	await _esperar(4.8)


## Espera a una bola y la devuelve con defensa perfecta (alzando el escudo cuando está a 1 m). Devuelve si murió quien
## la tiró.
func _devolver_una(sitio: Vector2) -> bool:
	for intento in 4:
		_sanar()
		_colocar(_en(sitio))
		var b := await _siguiente_bola(9.0)
		if not b:
			return false
		var mago: EsqueletoMago = _lanzadores.back()
		var salida := _reloj
		jugador.fijado = mago
		var t := 0.0
		while t < 6.0 and is_instance_valid(b) and not b.devuelta:
			var v := b.global_position - jugador.global_position
			v.y = 0.0
			if v.length() <= 1.0:
				break
			jugador.orientar(mago.global_position - jugador.global_position)
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		if not is_instance_valid(b):
			continue
		print("t2_foso_devolver: desde %s la bola tarda %.2f s en ponerse a 1 m" % [sitio, _reloj - salida])
		Input.action_press(&"defender")
		t = 0.0
		while t < 5.0 and is_instance_valid(mago) and mago.esta_vivo():
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if not is_instance_valid(b) and t > 1.0:
				break
		Input.action_release(&"defender")
		if not is_instance_valid(mago) or not mago.esta_vivo():
			jugador.fijado = null
			return true
	return false


func _devolver_las_tres() -> void:
	_comprobar(_vivos() == 3, "t2_foso_devolver: empiezan tres magos", str(_vivos()))
	var murio := await _devolver_una(Vector2(110.5, 21.3))
	_comprobar(murio and _vivos() == 2, "t2_foso_devolver: devolver desde el borde mata a quien la tiró", str(_vivos()))
	_comprobar(is_equal_approx(foso.combate.director.intervalo_actual(), 2.0), "t2_foso_devolver: con dos, cada 2,0 s",
			str(foso.combate.director.intervalo_actual()))
	murio = await _devolver_una(Vector2(111.5, 26.3))
	_comprobar(murio and _vivos() == 1, "t2_foso_devolver: desde la altura de las columnas también", str(_vivos()))
	_comprobar(is_equal_approx(foso.combate.director.intervalo_actual(), 1.8), "t2_foso_devolver: con uno, cada 1,8 s",
			str(foso.combate.director.intervalo_actual()))
	_comprobar(foso.memorial != null and not foso.memorial.interactuable.activo,
			"t2_foso_devolver: con un mago en pie, el memorial de K no se ofrece")
	murio = await _devolver_una(Vector2(111, 23.5))
	_comprobar(murio and _vivos() == 0, "t2_foso_devolver: y cae el tercero", str(_vivos()))


func _cierre() -> void:
	var esperanza := EstadoJuego.esperanza
	var puerta := nivel.santuario.puerta
	var t := 0.0
	while t < 8.0 and not is_instance_valid(foso.llamita):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(absf(t - 2.5) < 0.6, "t2_foso_devolver: 2,5 s de silencio antes de la llamita", "%.2f s" % t)
	_comprobar(puerta.abriendose and not puerta.esta_abierta, "t2_foso_devolver: la puerta empieza a hundirse con ella")
	await _esperar(1.25)
	_comprobar(is_instance_valid(foso.llamita), "t2_foso_devolver: a mitad de vuelo la llamita sigue en el aire")
	await _foto("llamita_cruzando")
	await _esperar(2.2)
	_comprobar(not is_instance_valid(foso.llamita) and EstadoJuego.esperanza == esperanza + 1,
			"t2_foso_devolver: llega sola y suma 1 de esperanza", "%d → %d" % [esperanza, EstadoJuego.esperanza])
	await _esperar(0.6)
	_comprobar(puerta.esta_abierta, "t2_foso_devolver: a los 3 s la puerta está abierta")
	_colocar(_en(Vector2(117.3, 27.5)))
	await _esperar(1.5)
	await _foto("puerta_abierta")


func _memorial() -> void:
	var mem := foso.memorial
	_colocar(mem.punto_reaparicion().origin + Vector3.UP * 0.05)
	await _esperar(0.6)
	_comprobar(mem.interactuable.activo, "t2_foso_devolver: sin magos, el memorial de K se ofrece")
	_comprobar(mem.id == &"foso" and mem.color_cinta.is_equal_approx(Color("7a2e2e")),
			"t2_foso_devolver: con id foso y cinta burdeos")
	mem.usar()
	var t := 0.0
	while t < 20.0 and not _interfaz().panel_abierto():
		await _esperar(0.1)
		t += 0.1
	_comprobar(mem.esta_formado(), "t2_foso_devolver: se forma")
	await _esperar(1.0)
	_restaurar_eventos(&"confirmar")
	await _boton_mando(JOY_BUTTON_A)
	t = 0.0
	while t < 6.0 and (mem.en_ritual or not jugador.con_control()):
		await _esperar(0.1)
		t += 0.1
	await _foto("memorial_k")
	await _esquina_del_tumulo()
	jugador.vida = 0
	jugador.call(&"_morir")
	await _esperar(6.5)
	var lejos := (jugador.global_position - mem.punto_reaparicion().origin) * Vector3(1, 0, 1)
	_comprobar(jugador.esta_vivo() and lejos.length() < 1.0, "t2_foso_devolver: y es donde se reaparece",
			"a %.2f m; en %s, punto %s" % [lejos.length(), jugador.global_position - Vector3(_o.x, 0, _o.y), mem.punto_reaparicion().origin - Vector3(_o.x, 0, _o.y)])


## Regresión: en este punto exacto, rozando el suelo y el canto derecho del túmulo, Godot Physics dejaba clavado al
## caballero, sin poder andar ni saltar (Personaje.mover_sin_atascarse). El punto es global y depende de la precisión:
## si se mueve el memorial de K, hay que volver a buscarlo.
func _esquina_del_tumulo() -> void:
	const PUNTO := Vector3(185.77211, 8.500942, -34.88765)
	jugador.global_position = PUNTO
	jugador.velocity = Vector3.ZERO
	await get_tree().physics_frame
	var t := 0.0
	while t < 0.4:
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	var andado := ((jugador.global_position - PUNTO) * Vector3(1, 0, 1)).length()
	_comprobar(andado > 0.5, "t2_foso_devolver: rozando la esquina del túmulo no se queda clavado", "anda %.2f m" % andado)


func _salida() -> void:
	_colocar(_en(Vector2(117.6, 27.5)))
	await _esperar(0.3)
	var t := 0.0
	while t < 10.0 and jugador.global_position.x - _o.x < LLEGADA_PASILLO:
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(jugador.global_position.x - _o.x >= LLEGADA_PASILLO and jugador.con_control() and not nivel.descenso.fin.cruzado,
			"t2_foso_devolver: con la puerta abierta se sale al pasillo del tramo 3, sin carga ni «Continuará…»",
			"en %s, estado %s, puerta %s" % [jugador.global_position - Vector3(_o.x, 0, _o.y), Jugador.Estado.keys()[jugador.estado], nivel.santuario.puerta.esta_abierta])


## Devolver regala un segundo de calma, también si otro conjuro ya había empezado: se deshace.
func _calma() -> void:
	_colocar(_en(Vector2(107.0, 27.25)))
	_sanar()
	var t := 0.0
	while t < 6.0 and not _alguno_conjurando():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_alguno_conjurando(), "t2_foso_devolver: hay un conjuro a medias")
	var antes := _bolas.size()
	foso.combate.call(&"_al_resolver", Golpe.PARRY)
	await _esperar(1.3)
	_comprobar(_bolas.size() == antes, "t2_foso_devolver: tras devolver, ni el conjuro a medias suelta su bola",
			"%d bolas nuevas" % (_bolas.size() - antes))
	_sanar()


func _alguno_conjurando() -> bool:
	for m in foso.magos:
		if is_instance_valid(m) and m.tirando():
			return true
	return false
