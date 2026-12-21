extends "res://pruebas/piloto/piloto.gd"
## El memorial del tutorial (tarea mecanica-memorial), en las ruinas, con la escena ya vista (aliado tendido, B vivo):
##   - el memorial se monta sobre el aliado en cuanto queda tendido, en el centro de su cuerpo;
##   - CA8 (sin memorial, con B vivo): cruzar la salida no carga la demo: se para, se gira hacia el caído, la cámara va
##     a él y vuelve, «Presenta tus respetos a los caídos», retrocede 1,5 m y recupera el control; los enemigos se
##     congelan mientras (nadie le golpea) y vuelven después;
##   - CA3: el aviso del memorial no sale con B vivo y sí en cuanto muere;
##   - CA4 / CA5: formar: guarda las armas, respetos, arrodillarse, hurgar, negro, el aliado ya no se ve y el túmulo
##     sí (cinta azul noche); panel «Un recuerdo a los caídos.»; vida llena y la esperanza igual;
##   - CA7: en el tutorial formar y descansar no reinician a nadie (B y el del claro siguen muertos);
##   - CA6: tras formarlo, morir hace reaparecer junto a él, mirando lejos del túmulo; sigue formado;
##   - CA13: recargar el nivel sin Reiniciar enseña el túmulo y no el aliado;
##   - CA8 (con memorial): la salida se cruza sin más y «Continuará…» sale al final del tramo 3 (⑩).

static var _fase := 0

var nivel: NivelTutorial
var ruinas: SecuenciaRuinas
var interfaz: Interfaz
var m: Mensajes


func inicio() -> Vector3:
	return _en(Vector2(86.0, 18.0))  # en la plaza, fuera de la entrada que lanza la escena


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	ruinas = nivel.ruinas
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	m = interfaz.mensajes()
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	if _fase == 1:
		await _tras_recargar()
		return
	EstadoJuego.cinematica_ruinas_vista = true
	if is_instance_valid(ruinas.a):
		ruinas._ya_vista()
	jugador._t_gracia = 999.0  # que B no le hiera mientras tanto
	var t := 0.0
	while not ruinas.memorial and t < 3.0:
		await _esperar(0.1)
		t += 0.1
	_comprobar(ruinas.memorial != null, "tutorial_memorial: el memorial se monta sobre el aliado tendido")
	if not ruinas.memorial:
		_terminar()
		return
	var mem := ruinas.memorial
	_comprobar(_plano(mem.global_position, ruinas.aliado.centro_tendido()) < 0.05,
			"tutorial_memorial: en el centro del cuerpo tendido")

	await _salida_sin_memorial()

	# --- CA3 --------------------------------------------------------------------------------------------------------
	ruinas.b.objetivo = null
	# Desde arriba a la izquierda en pantalla (el caso que Álvaro vio mal: el escudo miraba al norte).
	var arriba := _arriba_pantalla()
	var derecha := arriba.cross(Vector3.UP)
	_colocar(mem.global_position + (arriba - derecha).normalized() * 1.3)
	await _mirar_a(mem.global_position)
	await _esperar(0.1)
	_comprobar(ruinas.b.esta_vivo() and not mem.interactuable.activo,
			"tutorial_memorial: con B vivo, el aviso de presentar respetos no sale")
	# Que su llamita caiga lejos del camino al puesto (si no, se recoge y la esperanza no se puede comparar).
	ruinas.b.global_position = mem.global_position - arriba * 5.0
	ruinas.b.reset_physics_interpolation()
	ruinas.b.morir_ya()
	await _esperar(0.2)
	_comprobar(mem.interactuable.activo, "tutorial_memorial: en cuanto B muere, sale el aviso")
	var claro: Enemigo = nivel.combate.esqueleto
	if claro:
		claro.morir_ya()

	# --- CA4 / CA5 / CA7: formar ------------------------------------------------------------------------------------
	await _esperar(1.0)
	jugador._t_gracia = 0.0
	jugador.vida = 1
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())
	EstadoJuego.esperanza = 3
	var fases := {}
	var vigilar := func() -> void:
		var tt := 0.0
		while tt < 20.0 and not interfaz.panel_abierto():
			await get_tree().process_frame
			tt += get_process_delta_time()
			if mem.fase != &"" and not fases.has(mem.fase):
				fases[mem.fase] = tt
	vigilar.call()
	await _foto("aviso_respetos")
	var fotos := func() -> void:  # con --capturas: un momento de cada fase
		for f: StringName in [&"respetos", &"arrodillarse", &"hurgar", &"subida", &"panel"]:
			var tt := 0.0
			while mem.fase != f and tt < 20.0:
				await get_tree().process_frame
				tt += get_process_delta_time()
			await _esperar(0.55 if f != &"panel" else 0.2)
			await _foto("ritual_" + f)
	fotos.call()
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.FUERA, "tutorial_memorial: llega con las armas en la mano")
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(mem.en_ritual, "tutorial_memorial: Y empieza el ritual")
	t = 0.0
	while not interfaz.panel_abierto() and t < 16.0:
		await _esperar(0.05)
		t += 0.05
	_comprobar(interfaz.panel_abierto() and tr(&"memorial_recuerdo") in m.texto_panel(),
			"tutorial_memorial: el ritual acaba en el panel «Un recuerdo a los caídos.»", m.texto_panel())
	var orden := [&"andar", &"respetos", &"arrodillarse", &"hurgar", &"fundido", &"negro", &"subida", &"incorporarse"]
	var todas := true
	for f: StringName in orden:
		todas = todas and fases.has(f)
	_comprobar(todas, "tutorial_memorial: respetos, arrodillarse, hurgar, negro e incorporarse", str(fases))
	if todas:
		_comprobar(absf(fases[&"subida"] - fases[&"negro"] - 2.0) < 0.1, "tutorial_memorial: 2,0 s en negro", str(fases))
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS, "tutorial_memorial: armas a la espalda")
	_comprobar(ruinas.aliado.enterrado and not ruinas.aliado.is_visible_in_tree() and mem.esta_formado()
			and mem.tumulo.is_visible_in_tree(), "tutorial_memorial: el aliado ya no se ve y el túmulo sí")
	_comprobar(not is_instance_valid(ruinas.aliado.cuerpo_solido), "tutorial_memorial: la caja del cuerpo se quita")
	_comprobar(mem.color_cinta == Aliado.AZUL_NOCHE, "tutorial_memorial: la cinta es azul noche")
	var frente := mem.global_basis.z
	_comprobar(frente.dot(arriba) < -0.3 and frente.dot(derecha) < -0.3,
			"tutorial_memorial: formado desde arriba a la izquierda, el escudo mira abajo a la izquierda en pantalla",
			"arriba %.2f, derecha %.2f" % [frente.dot(arriba), frente.dot(derecha)])
	_comprobar(is_equal_approx(EstadoJuego.giro_memorial(get_tree().current_scene.scene_file_path, SecuenciaRuinas.ID_MEMORIAL),
			mem.global_rotation.y), "tutorial_memorial: el giro del túmulo queda guardado")
	var mat_cinta: ShaderMaterial = null
	for n: Node in mem.tumulo.find_children("memorial_cinta*", "MeshInstance3D", true, false):
		mat_cinta = (n as MeshInstance3D).material_override as ShaderMaterial
	_comprobar(mat_cinta != null and mat_cinta.shader == Memorial.CINTA
			and mat_cinta.get_shader_parameter(&"largo") as float > 0.15
			and (mat_cinta.get_shader_parameter(&"color") as Color).is_equal_approx(Aliado.AZUL_NOCHE),
			"tutorial_memorial: la cinta ondea (sombreador de la cinta, azul noche)")
	_comprobar(jugador.vida == jugador.vida_max() and EstadoJuego.esperanza == 3,
			"tutorial_memorial: formar llena la vida y no toca la esperanza",
			"vida %d/%d, esperanza %d" % [jugador.vida, jugador.vida_max(), EstadoJuego.esperanza])
	_comprobar(ruinas.b.estado == Enemigo.Estado.MUERTO and (not claro or claro.estado == Enemigo.Estado.DORMIDO),
			"tutorial_memorial: formar reinicia el mundo salvo la zona del memorial: B sigue muerto y el del claro vuelve a dormir")
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.3)
	_comprobar(jugador.con_control() and not interfaz.panel_abierto(), "tutorial_memorial: A cierra el panel")
	await _esperar(0.9)
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.FUERA,
			"tutorial_memorial: las llevaba en la mano: al acabar, vuelve a sacarlas")
	var junto_a := jugador.global_position
	_colocar(mem.global_position + mem.global_basis.z * 2.2 + mem.global_basis.x * 1.2)
	await _esperar(0.6)
	await _foto("tumulo")
	if _capturas != "":  # de cerca, la cinta en cuatro momentos de su vaivén
		var cam := get_viewport().get_camera_3d() as CamaraIso
		cam.manual = true
		cam.size = 1.6
		cam.enfocar(mem.global_position + Vector3.UP * 0.1, 0.01)
		await _esperar(0.5)
		for i in 4:
			await _foto("cinta_%d" % i)
			await _esperar(0.45)
		cam.volver_al_jugador(0.01)
		cam.manual = false
	_colocar(junto_a)
	await _esperar(0.2)

	# --- CA7 (descansar) ------------------------------------------------------------------------------------------
	await _mirar_a(mem.global_position)
	jugador.funda.aparecer(true)  # esta vez llega con las armas a la espalda
	await _boton_mando(JOY_BUTTON_Y)
	t = 0.0
	while not interfaz.panel_abierto() and t < 10.0:
		await _esperar(0.05)
		t += 0.05
	_comprobar(interfaz.panel_abierto() and ruinas.b.estado == Enemigo.Estado.MUERTO,
			"tutorial_memorial: descansar tampoco reinicia a B")
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(1.2)
	_comprobar(jugador.con_control() and jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS,
			"tutorial_memorial: las llevaba guardadas: al acabar, siguen guardadas")

	# --- CA6: morir -> junto al memorial --------------------------------------------------------------------------
	_colocar(_en(Vector2(86.0, 18.0)))
	var vueltas := [0]
	jugador.reaparecio.connect(func(_r: bool) -> void: vueltas[0] += 1)
	jugador._morir()
	t = 0.0
	while vueltas[0] == 0 and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.6)
	var rp := mem.punto_reaparicion()
	_comprobar(_plano(jugador.global_position, rp.origin) < 0.25, "tutorial_memorial: al morir reaparece junto al memorial",
			"%.2f m" % _plano(jugador.global_position, rp.origin))
	_comprobar(jugador._frente().dot(mem.global_basis.z) > 0.9, "tutorial_memorial: mirando lejos del túmulo")
	_comprobar(mem.esta_formado() and EstadoJuego.memorial_formado(get_tree().current_scene.scene_file_path,
			SecuenciaRuinas.ID_MEMORIAL), "tutorial_memorial: tras morir sigue formado")

	# --- CA13: recargar sin Reiniciar --------------------------------------------------------------------------------
	_fase = 1
	get_tree().reload_current_scene()


func _tras_recargar() -> void:
	await _esperar(0.6)
	var mem := ruinas.memorial
	_comprobar(mem != null and mem.esta_formado() and not ruinas.aliado.is_visible_in_tree(),
			"tutorial_memorial: al recargar sin Reiniciar está el túmulo y no el aliado (CA13)")
	if mem:
		_comprobar(is_equal_approx(mem.global_rotation.y, EstadoJuego.giro_memorial(get_tree().current_scene.scene_file_path,
				SecuenciaRuinas.ID_MEMORIAL)) and mem.global_basis.z.dot(_arriba_pantalla()) < -0.3,
				"tutorial_memorial: al recargar, el túmulo sigue girado como se formó (escudo hacia abajo)")
	# --- CA8 con memorial: «Continuará…» ---------------------------------------------------------------------------
	jugador._t_gracia = 999.0
	_colocar(_en(Vector2(86.0, 14.5)))
	await _esperar(0.2)
	await _ir_a(_en(Vector2(86.0, 12.0)), 0.15, 3.0)
	await _esperar(0.4)
	_comprobar(not nivel.sello.fin.cruzado and not ruinas.en_salida_cerrada and jugador.con_control(),
			"tutorial_memorial: con el memorial formado, la salida norte se cruza sin más")
	_colocar(Vector3(86.3, 0.5, 2.0))
	await _esperar(0.2)
	await _ir_a(Vector3(86.4, 0.5, -0.8), 0.25, 6.0)
	# El santuario lo anda t2_recorrido y la cámara de la llama t3_recorrido: aquí, a la línea del «Continuará…» del tramo 4.
	var linea := Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z) + (MapaSello.FIN_A + MapaSello.FIN_B) * 0.5
	nivel.santuario.foso.apagar()  # aquí se prueba el final, no la sala del foso
	nivel.camara.apagar_combate()  # ni el combate del jefe
	nivel.sello.puerta.abrir_ya()  # «Continuará…» solo salta con la puerta de la sala del sello abierta (t4-greybox)
	EstadoJuego.panoramica_vista = true  # y con la panorámica vista (t4-panoramica): aquí se salta el mirador
	_colocar(_en_santuario(linea + Vector2(2.5, 0)))
	await _esperar(0.2)
	await _andar_hasta_perder_control(_en_santuario(linea + Vector2(-2.0, 0)))
	await _esperar(0.4)
	_comprobar(nivel.sello.fin.cruzado and tr(&"fin_seccion") in m.aviso_visible(),
			"tutorial_memorial: tras la puerta del santuario sale «Continuará…»", m.aviso_visible())
	_fase = 0
	_terminar()


func _en_santuario(p: Vector2) -> Vector3:
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


## CA8: sin memorial y con B vivo, la salida no se cruza.
func _salida_sin_memorial() -> void:
	var b := ruinas.b
	_colocar(_en(Vector2(86.0, 14.5)))
	await _esperar(0.2)
	var t0 := 0.0
	while not ruinas.en_salida_cerrada and t0 < 3.0:  # anda al norte hasta que salta la escena
		_mover(Vector3(0, 0, -1))
		await get_tree().physics_frame
		t0 += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(ruinas.en_salida_cerrada and not nivel.sello.fin.cruzado and not jugador.con_control(),
			"tutorial_memorial: sin memorial, cruzar la salida no acaba la sección: escena de los caídos")
	_comprobar(b.process_mode == Node.PROCESS_MODE_DISABLED, "tutorial_memorial: con B vivo, los enemigos se congelan")
	var caido := ruinas.memorial.global_position
	await _esperar(ruinas.t_giro_salida)
	var hacia := (caido - jugador.global_position) * Vector3(1, 0, 1)
	_comprobar(jugador._frente().dot(hacia.normalized()) > 0.9, "tutorial_memorial: se vuelve hacia el caído")
	await _esperar(ruinas.t_camara_al_caido + 0.3)
	_comprobar(jugador.camara.peso_enfoque > 0.99 and _plano(jugador.camara._enfoque, caido) < 0.05,
			"tutorial_memorial: la cámara se centra en el caído", "peso %.2f, enfoque %s, caído %s" % [jugador.camara.peso_enfoque,
			jugador.camara._enfoque, caido])
	var y_antes := jugador.global_position.z
	var t := 0.0
	var aviso := ""
	while ruinas.en_salida_cerrada and t < 8.0:
		await _esperar(0.05)
		t += 0.05
		if tr(&"memorial_aviso") in m.aviso_visible():
			aviso = m.aviso_visible()
	_comprobar(aviso != "", "tutorial_memorial: aviso «Presenta tus respetos a los caídos»")
	_comprobar(not ruinas.en_salida_cerrada and jugador.con_control() and jugador.camara.peso_enfoque < 0.01,
			"tutorial_memorial: la cámara vuelve y recupera el control")
	_comprobar(jugador.global_position.z - y_antes > 1.3, "tutorial_memorial: retrocede 1,5 m, fuera del paso",
			"%.2f m" % (jugador.global_position.z - y_antes))
	_comprobar(b.process_mode != Node.PROCESS_MODE_DISABLED and b.esta_vivo() and jugador.esta_vivo(),
			"tutorial_memorial: los enemigos vuelven a moverse y nadie le ha herido")
	var escena := get_tree().current_scene.scene_file_path
	_comprobar(escena == "res://escenas/tutorial.tscn", "tutorial_memorial: no se carga la demo")


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## La dirección del suelo que sube en la pantalla (la de la cámara del juego).
func _arriba_pantalla() -> Vector3:
	var u := -get_viewport().get_camera_3d().global_basis.z
	return Vector3(u.x, 0.0, u.z).normalized()
