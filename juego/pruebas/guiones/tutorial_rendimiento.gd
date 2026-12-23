extends "res://pruebas/piloto/piloto.gd"
## Tutorial: rendimiento (≥ 60 fps a 1080p, del campamento a ⑳). Con ventana (sin --headless) mide 5 s en cada sitio del
## tramo 1 y del santuario, el combate del foso con los magos conjurando y la cámara de la llama (cinco sitios y la pelea
## del mago negro en sus cuatro fases, con los diez en pie en la 1 y la 4): fps medios y el fotograma más lento.
## En la batería (sin ventana, sin tarjeta gráfica) solo comprueba que el guion llega al final: el número de verdad sale
## con ventana:
##   Godot_..._console.exe --path juego --resolution 1920x1080 res://escenas/tutorial.tscn -- --piloto --guion=tutorial_rendimiento
## Con vsync, el máximo es el refresco del monitor: lo que importa es que no baje de 60.
## También la explanada del tramo 5 con los ocho marchando y peleando (`--solo_t5`: solo eso).
## Con `--solo_t3` (tras `--piloto --guion=tutorial_rendimiento`) mide solo la cámara de la llama (≈ 1 min).

const SEGUNDOS := 5.0
## En coordenadas del mundo.
const SITIOS := [[&"campamento", Vector2(13.2, 39.2)], [&"ruinas", Vector2(84, 24.5)], [&"costura", Vector2(86.2, 3)],
		[&"plaza", Vector2(108, -32.5)], [&"escalinata", Vector2(163, -21.5)], [&"foso", Vector2(185, -33)]]
## En coordenadas locales del santuario.
const SITIOS_SANTUARIO := [[&"atrio", Vector2(12.8, 48)], [&"hornacina", Vector2(50.5, 56.5)], [&"D2", Vector2(10.5, 21.5)],
		[&"patio_arquero", Vector2(57, 17)], [&"pasaje", Vector2(71.5, 43.5)], [&"galeria", Vector2(79, 28)],
		[&"terraza", Vector2(88, 13)], [&"antesala", Vector2(100, 20)]]
const COMBATE_MAGOS := Vector2(111.5, 25)
## En coordenadas locales del tramo 3 (la cámara de la llama).
const SITIOS_CAMARA := [[&"pasillo", Vector2(8, 43)], [&"escalinata", Vector2(20, 36.6)], [&"umbral", Vector2(21.4, 25.6)],
		[&"sala", Vector2(20, 19)], [&"salida", Vector2(20, 9)]]
## En coordenadas locales del tramo 4 (el pasillo, la sala del sello y el mirador).
const SITIOS_SELLO := [[&"t4_pasillo", Vector2(20, 45)], [&"t4_relieve", Vector2(20.6, 36.2)], [&"t4_entrada_sala", Vector2(32, 26.5)],
		[&"t4_sala_hilos", Vector2(32, 19.5)], [&"t4_puerta", Vector2(32, 14)]]


func limite_s() -> float:
	return 420.0  # el tramo 1, el santuario, el foso y la cámara de la llama, uno tras otro


func inicio() -> Vector3:
	return _en(SITIOS[0][1])


func _en(p: Vector2) -> Vector3:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


func _local(p: Vector2) -> Vector3:
	return _en(p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z))


func guion() -> void:
	print("tutorial_rendimiento · arranque: %d ms desde que abre el motor" % Time.get_ticks_msec())
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	EstadoJuego.cinematica_ruinas_vista = true  # medir el sitio, no la cinemática
	nivel.santuario.foso.set_physics_process(false)
	jugador.invulnerable_guion = true
	if "--solo_t5" in OS.get_cmdline_user_args():  # para iterar: solo el ejército del descenso
		await _ejercito()
		await _descenso()
		_terminar()
		return
	if "--solo_t4" in OS.get_cmdline_user_args():  # para iterar: solo el tramo 4 y su panorámica
		await _tramo4()
		await _panoramica()
		_terminar()
		return
	if "--solo_t3" in OS.get_cmdline_user_args():  # para iterar: solo la cámara de la llama
		EstadoJuego.cinematica_foso_vista = true
		await _camara_de_la_llama()
		_terminar()
		return
	await _ejercito()  # antes que lo demás: después de la panorámica no llegaban a ponerse en marcha
	await _descenso()
	for sitio: Array in SITIOS:
		await _medir(sitio[0], _en(sitio[1]))
	for sitio: Array in SITIOS_SANTUARIO:
		await _medir(sitio[0], _local(sitio[1]))
	var foso := nivel.santuario.foso
	_colocar(_local(COMBATE_MAGOS))
	EstadoJuego.cinematica_foso_vista = true
	foso._ya_vista()
	var cargas := [0]
	var contar := func() -> void:
		for m in foso.magos:
			if is_instance_valid(m) and m.conjurando():
				cargas[0] += 1
	get_tree().process_frame.connect(contar)
	await _esperar(2.0)
	await _medir(&"combate_magos", _local(COMBATE_MAGOS), 10.0)
	get_tree().process_frame.disconnect(contar)
	_comprobar(cargas[0] > 0, "tutorial_rendimiento: durante la medida del foso, los magos conjuran", str(cargas[0]))
	await _camara_de_la_llama()
	await _tramo4()
	await _panoramica()
	_terminar()


## Tramo 5 (tarea t5-atmosfera): un sitio por beat del descenso, con sus luces, vegetación y partículas.
func _descenso() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	for beat: StringName in MapaDescenso.BEATS:  # los marcadores ya cuentan las rocas que se pisan
		await _medir(StringName(String(beat).to_lower()), (nivel.descenso.get_node(NodePath(beat)) as Node3D).global_position)


## Tramo 5 (tarea t5-ejercito): los ocho en pie, marchando, rompiendo filas y rodeando al caballero.
func _ejercito() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var d := Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	await _medir(&"t5_ejercito", _en(Vector2(52, 100.5) + d), 15.0)
	_comprobar(nivel.descenso.ejercito.estado == FormacionMarcha.Estado.SUELTOS and nivel.descenso.ejercito.vivos() == 8,
			"tutorial_rendimiento: medido con los ocho encima", str(nivel.descenso.ejercito.estado))


## Tramo 4 (tarea t4-atmosfera): cinco sitios andando (la sala con los dos cristales, los hilos y el sello encendidos), la apertura de la
## puerta (los dos cristales rotos: hilos que se recogen, sello que se deshace y la losa que se hunde, 10 s) y el mirador.
func _tramo4() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.camara.apagar_combate()
	var d := Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
	for sitio: Array in SITIOS_SELLO:
		await _medir(sitio[0], _en(sitio[1] + d))
	var sala := nivel.sello.sala
	_colocar(_en(Vector2(32, 15.5) + d))
	await _esperar(1.0)
	for c in sala.cristales:
		if is_instance_valid(c):
			c.romper()
	await _medir(&"t4_apertura", _en(Vector2(32, 15.5) + d), 10.0)
	await _medir(&"t4_mirador", _en(Vector2(32, 6) + d), 5.0)


## Tramo 4 (tareas t4-panoramica y contemplar-libre): los fps de la vista libre del mirador («Contemplar»: 10 s girando de un
## extremo a otro, 4 s a la derecha y 6 a la izquierda), con el caballero ya asomado. Con `--solo_t4` se mide solo esto.
func _panoramica() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var pan := nivel.sello.panoramica
	nivel.camara.apagar_combate()
	nivel.sello.puerta.abrir_ya()
	var w := MapaSello.ASOMO + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
	_colocar(_en(w))
	await _esperar(1.0)
	pan.repetir()
	var espera := 0.0
	while pan.estado != Panoramica.Estado.LIBRE and espera < 4.0:  # que se construya todo y se haga el corte a la cámara de vista
		await get_tree().process_frame
		espera += get_process_delta_time()
	await _esperar(0.6)
	var fotogramas := 0
	var peor := 0.0
	var t0 := Time.get_ticks_usec()
	var anterior := t0
	var giro := &"mover_der"
	Input.action_press(giro)
	while pan.en_curso and pan.estado == Panoramica.Estado.LIBRE and (anterior - t0) < 10.0e6:
		await get_tree().process_frame
		if giro == &"mover_der" and (anterior - t0) > 4.0e6:
			Input.action_release(giro)
			giro = &"mover_izq"
			Input.action_press(giro)
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - anterior) / 1000.0)
		anterior = ahora
		fotogramas += 1
	Input.action_release(giro)
	pan._cortado = true  # sale de la vista libre
	await _esperar(0.8)
	var medios := fotogramas / maxf((anterior - t0) / 1e6, 0.001)
	var detalle := "%.0f fps medios, fotograma más lento %.1f ms" % [medios, peor]
	print("tutorial_rendimiento · panoramica: %s" % detalle)
	if DisplayServer.get_name() != "headless":
		_comprobar(medios >= 60.0, "tutorial_rendimiento: ≥ 60 fps durante la panorámica", detalle)
	else:
		_comprobar(fotogramas > 0, "tutorial_rendimiento: la panorámica se recorre (sin ventana no se mide)", detalle)


## Tramo 3 (tarea t3-atmosfera): cinco sitios andando y la pelea entera, con los diez en pie (fase 1 y fase 4) y en las
## fases de vuelo, siempre con toda la luz puesta (luna con sombra, un brasero con sombra, pila, vegetación y partículas).
func _camara_de_la_llama() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var tramo := nivel.camara
	var combate := tramo.combate
	for sitio: Array in SITIOS_CAMARA:
		await _medir(StringName("t3_" + String(sitio[0])), _camara(sitio[1]))
	jugador.invulnerable_guion = true
	EstadoJuego.cinematica_mago_vista = true  # la entrada corta de 1 s: se mide la pelea, no la cinemática
	_colocar(_camara(Vector2(20, 28)))
	await _esperar(0.5)
	_colocar(_camara(Vector2(21, 24.3)))
	var t := 0.0
	while combate.estado != CombateMagoNegro.Estado.FASE1 and t < 10.0:
		await _esperar(0.1)
		t += 0.1
	_comprobar(combate.estado == CombateMagoNegro.Estado.FASE1, "tutorial_rendimiento: empieza la fase 1 de la cámara", "estado %d" % combate.estado)
	await _esperar(1.0)
	var vivos := 0
	for e: Enemigo in combate.lacayos.lacayos:
		if is_instance_valid(e) and e.estado != Enemigo.Estado.MUERTO:
			vivos += 1
	_comprobar(vivos == 9, "tutorial_rendimiento: los nueve esqueletos y el jefe, en pie", "%d" % vivos)
	await _medir(&"t3_pelea_fase1", _camara(Vector2(20, 21)), 8.0)
	for fase: int in [2, 3, 4]:
		await _cruzar_t3(combate, fase)
		await _esperar(2.0)
		await _medir(StringName("t3_pelea_fase%d" % fase), _camara(Vector2(20, 21)), 8.0)
	vivos = 0
	for e: Enemigo in combate.lacayos.lacayos:
		if is_instance_valid(e) and e.estado != Enemigo.Estado.MUERTO:
			vivos += 1
	_comprobar(vivos == 9, "tutorial_rendimiento: en la fase 4 vuelven los nueve", "%d" % vivos)


## Lleva la vida del jefe justo debajo de la marca de la fase «fase» y le da el tajo que la cruza.
func _cruzar_t3(combate: CombateMagoNegro, fase: int) -> void:
	var mago := combate.mago
	var t := 0.0
	while (mago.invulnerable or mago.aturdido() or mago.en_vuelo) and t < 8.0:
		await _esperar(0.1)
		t += 0.1
	var v := 41 - 10 * (fase - 1)
	mago.fases.restaurar(v)
	mago.vida = v
	var g := Golpe.new(mago.global_position + Vector3(0, 0, 1), 1.0, 1)
	g.tipo = Golpe.TIPO_TAJO
	mago.recibir_golpe(g)
	var estado := (CombateMagoNegro.Estado.FASE2 + fase - 2) as CombateMagoNegro.Estado
	t = 0.0
	while combate.estado != estado and t < 10.0:
		await _esperar(0.1)
		t += 0.1


func _camara(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	return _en(w)


func _medir(nombre: StringName, sitio: Vector3, segundos := SEGUNDOS) -> void:
	_colocar(sitio)
	await _esperar(1.0)  # que se asienten la cámara y los sombreadores
	var fotogramas := 0
	var peor := 0.0
	var t0 := Time.get_ticks_usec()
	var anterior := t0
	while Time.get_ticks_usec() - t0 < int(segundos * 1e6):
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - anterior) / 1000.0)
		anterior = ahora
		fotogramas += 1
	var medios := fotogramas / ((anterior - t0) / 1e6)
	var tam := get_viewport().get_visible_rect().size
	var detalle := "%.0f fps medios, fotograma más lento %.1f ms, %dx%d" % [medios, peor, tam.x, tam.y]
	print("tutorial_rendimiento · %s: %s" % [nombre, detalle])
	if DisplayServer.get_name() != "headless":
		_comprobar(medios >= 60.0, "tutorial_rendimiento: ≥ 60 fps en %s" % nombre, detalle)
	else:
		_comprobar(fotogramas > 0, "tutorial_rendimiento: %s se recorre (sin ventana no se mide)" % nombre, detalle)
