extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 4: de las ruinas al final (beats ⑪ ⑫ ⑬ ⑭ ⑮; CA15–CA18).
##   - CA15: una parada de impacto durante la cámara lenta no devuelve el tiempo a 1 (ni un fogonazo de cámara lenta).
##   - ⑪ Los choques de la pelea se oyen desde el puente y no desde el claro; antes de la escena, A golpea el escudo
##     del aliado una y otra vez.
##   - ⑫ ⑬ Cruzar la entrada de las ruinas: sin control, el caballero anda solo, barras de cine y cámara a la pelea; el
##     aliado, en medio de los dos esqueletos, hace un parry de ataque (un tajo; cámara lenta 0,3× durante 0,5 s reales)
##     que manda a A hacia atrás, y acto seguido B lo mata por la espalda; A se desmorona, el cuerpo del aliado se queda,
##     se acaban los choques, la cámara vuelve, salen las barras y B pasa a la IA. Volver a cruzar no la repite.
##   - ⑭ Combate con B, normal (tarea curar-tutorial-esperanza-menus): desde que vuelve el control, ni cámara lenta, ni
##     desaturado, ni avisos salvo la lección del parry, que sale en cuanto termina la secuencia (no con el primer tajo de B)
##     y se queda hasta que B cae o hay un parry; el piloto gana a B bloqueando y contraatacando. B suelta una llamita.
##   - ⑮ Cruzar el arco del norte y el derrumbe, y la línea del tramo 3 (⑩): «Continuará…», y se carga la demo con la esperanza conservada (la escena cambia y
##     el guion sigue en la demo: _fase es estática, como en «reinicio»).
## Con --capturas=<carpeta> guarda fotos de cada momento.

static var _fase := 0
static var _esperanza := -1

var nivel: NivelTutorial
var ruinas: SecuenciaRuinas
var interfaz: Interfaz
var m: Mensajes


func inicio() -> Vector3:
	return Vector3(0, 0, 3) if _fase == 1 else _en(Vector2(73.5, 25.6))


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func _en_santuario(p: Vector2) -> Vector3:
	return Vector3(p.x, nivel.altura_pisable(p), p.y)


func guion() -> void:
	if _fase == 1:
		await _en_la_demo()
		return
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	ruinas = nivel.ruinas
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	m = interfaz.mensajes()
	await _esperar(0.3)
	await _escala_de_tiempo()
	await _llamada()
	await _cinematica()
	await _leccion_y_combate()
	await _no_se_repite()
	await _fin()


# --- CA15 ---------------------------------------------------------------------------------------------

func _escala_de_tiempo() -> void:
	Efectos.poner_escala(0.5)
	Efectos.parada(get_tree(), 0.05)
	_comprobar(Engine.time_scale < 0.1, "tutorial_ruinas: la parada de impacto congela también en cámara lenta",
			"%.2f" % Engine.time_scale)
	await _esperar(0.3)
	_comprobar(is_equal_approx(Engine.time_scale, 0.5), "tutorial_ruinas: al acabar la parada vuelve la cámara lenta, no 1 (CA15)",
			"%.2f" % Engine.time_scale)
	Efectos.camara_lenta(get_tree(), 0.3, 0.1)
	await _esperar(0.3)
	_comprobar(is_equal_approx(Engine.time_scale, 0.5), "tutorial_ruinas: un fogonazo de cámara lenta vuelve a la escala anterior",
			"%.2f" % Engine.time_scale)
	Efectos.poner_escala(1.0)
	await get_tree().physics_frame
	_comprobar(is_equal_approx(Engine.time_scale, 1.0), "tutorial_ruinas: la escala vuelve a 1")


# --- ⑪ Llamada ---------------------------------------------------------------------------------------

func _llamada() -> void:
	var e := ruinas.emisor
	_comprobar(e.audible_desde(_en(MapaTutorial.PUENTE)) and not e.audible_desde(_en(Vector2(42, 8))),
			"tutorial_ruinas: los choques se oyen desde el puente y no desde el claro")
	var golpes := 0
	var paradas := 0
	var choques0 := e.choques
	var t := 0.0
	var antes := &""
	var antes_ali := &""
	while t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if ruinas.a.anim.accion == Esqueleto.ATAQUE[0] and antes != Esqueleto.ATAQUE[0]:
			golpes += 1
		if ruinas.aliado.anim.accion == &"bloquear" and antes_ali != &"bloquear":
			paradas += 1
		antes = ruinas.a.anim.accion
		antes_ali = ruinas.aliado.anim.accion
	await _foto("pelea_desde_la_entrada")
	_comprobar(e.choques - choques0 >= 2 and golpes >= 2 and paradas >= 2,
			"tutorial_ruinas: antes de la escena, A golpea el escudo del aliado a la vez que suenan los choques",
			"%d choques, %d golpes de A, %d paradas" % [e.choques - choques0, golpes, paradas])


# --- ⑫ ⑬ La escena -----------------------------------------------------------------------------------

var _t_lento_real := 0.0  ## s reales con la escala base a ≈ 0,3× (el fogonazo; incluye la parada de impacto que cae dentro)


func _medir_fogonazo() -> void:
	if Recursos.escala_tiempo > 0.1 and Recursos.escala_tiempo < 0.5 and Engine.time_scale > 0.0:
		_t_lento_real += get_process_delta_time() / Engine.time_scale


func _cinematica() -> void:
	var cam := jugador.camara
	# Hacia dentro hasta que salta la escena (desde ahí el caballero anda solo: no se espera a llegar a ningún punto).
	var meta := _en(Vector2(78.5, 25.8))
	var espera := 0.0
	while not ruinas.en_cinematica and espera < 4.0:
		var d := meta - jugador.global_position
		d.y = 0.0
		_mover(d.normalized())
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await get_tree().physics_frame
	# Composición: el aliado en el centro, A delante y B a su espalda, en línea y de través en la pantalla.
	var pa := ruinas.a.global_position - ruinas.aliado.global_position
	var pb := ruinas.b.global_position - ruinas.aliado.global_position
	pa.y = 0.0
	pb.y = 0.0
	var frente := ruinas.aliado.modelo.global_basis.z  # gira el modelo, no el cuerpo
	frente.y = 0.0
	var derecha_pantalla := cam.global_basis.x
	derecha_pantalla.y = 0.0
	_comprobar(pa.normalized().dot(pb.normalized()) < -0.97 and frente.normalized().dot(pa.normalized()) > 0.97
			and absf(pa.normalized().dot(derecha_pantalla.normalized())) > 0.97 and pa.length() < 2.0 and pb.length() < 2.0,
			"tutorial_ruinas: el aliado pelea en medio, A delante y B a su espalda, en línea de través en la pantalla",
			"A %s, B %s, frente %s" % [pa, pb, frente])
	_comprobar(EstadoJuego.cinematica_ruinas_vista and ruinas.en_cinematica and not jugador.con_control(),
			"tutorial_ruinas: cruzar la entrada empieza la escena y quita el control")
	await _esperar(0.8)
	_comprobar(interfaz.cine().barras_puestas() > 0.99, "tutorial_ruinas: entran las barras de cine")
	var llega := 0.0
	while not jugador.guion.en_destino() and llega < 2.0:  # anda unos 2 m desde la entrada
		await get_tree().physics_frame
		llega += get_physics_process_delta_time()
	var p := Vector2(jugador.global_position.x, jugador.global_position.z)
	_comprobar(p.distance_to(SecuenciaRuinas.PARADA) < 0.3 and jugador.guion.en_destino(),
			"tutorial_ruinas: el caballero anda solo hasta pararse", "a %.2f m" % p.distance_to(SecuenciaRuinas.PARADA))
	_comprobar(cam.peso_enfoque > 0.99 and cam.factor_zoom < 0.95,
			"tutorial_ruinas: la cámara se desplaza a la pelea con un ligero acercamiento",
			"peso %.2f, zoom %.2f" % [cam.peso_enfoque, cam.factor_zoom])
	await _foto("barras_y_pelea")
	var min_escala := 1.0

	_t_lento_real = 0.0
	get_tree().process_frame.connect(_medir_fogonazo)  # aparte del bucle: las fotos no se saltan fotogramas de la medida
	var a_murio := false
	var foto_parry := false
	var foto_caido := false
	var t_juego := 0.0  # tiempo de juego (escalado): el de la tabla de la escena
	var t_parry := -1.0
	var t_muere_aliado := -1.0
	var t_muere_a := -1.0
	var a_en_parry := Vector3.ZERO
	var retroceso_a := 0.0
	var tajo_antes_de_morir := false
	var t := 0.0
	while ruinas.en_cinematica and t < 12.0:
		await get_tree().process_frame
		t += get_process_delta_time() / maxf(Engine.time_scale, 0.01)
		min_escala = minf(min_escala, Engine.time_scale) if Engine.time_scale > 0.1 else min_escala
		t_juego += get_process_delta_time()
		if ruinas.aliado.anim.accion == Aliado.TAJO_PARRY and not ruinas.aliado.muerto:
			tajo_antes_de_morir = true
		if t_parry < 0.0 and Engine.time_scale < 0.5 and Engine.time_scale > 0.1:
			t_parry = t_juego
			a_en_parry = ruinas.a.global_position
		if t_parry >= 0.0 and ruinas.a.estado != Enemigo.Estado.MUERTO:
			retroceso_a = maxf(retroceso_a, (ruinas.a.global_position - a_en_parry).length())
		if t_muere_aliado < 0.0 and ruinas.aliado.muerto:
			t_muere_aliado = t_juego
		if not a_murio and ruinas.a.estado == Enemigo.Estado.MUERTO:
			t_muere_a = t_juego
			a_murio = true
		if not foto_parry and Engine.time_scale < 0.5 and Engine.time_scale > 0.1:
			foto_parry = true
			await _foto("parry_del_aliado")
		if not foto_caido and ruinas.aliado.muerto and ruinas.aliado.anim.ritmo_accion == 0.0:
			foto_caido = true
			await _foto("aliado_caido")
	get_tree().process_frame.disconnect(_medir_fogonazo)
	_comprobar(not ruinas.en_cinematica, "tutorial_ruinas: la escena termina", "%.1f s" % t)
	_comprobar(absf(min_escala - 0.3) < 0.05, "tutorial_ruinas: el parry del aliado pone cámara lenta (0,3×)",
			"%.2f" % min_escala)
	if _capturas == "":
		_comprobar(absf(_t_lento_real - 0.5) < 0.06, "tutorial_ruinas: el fogonazo del parry dura 0,5 s reales",
				"%.2f s" % _t_lento_real)
	else:  # guardar la foto del parry para el juego en mitad del fogonazo (su temporizador es de tiempo real)
		print("tutorial_ruinas: con --capturas no se mide el fogonazo (%.2f s medidos)" % _t_lento_real)
	_comprobar(tajo_antes_de_morir, "tutorial_ruinas: el parry del aliado es un tajo (parry de ataque), no un bloqueo")
	_comprobar(retroceso_a > 0.6, "tutorial_ruinas: el parry manda a A hacia atrás", "%.2f m" % retroceso_a)
	_comprobar(t_parry >= 0.0 and t_muere_aliado > t_parry and t_muere_aliado - t_parry < 1.0,
			"tutorial_ruinas: acto seguido, B mata al aliado (menos de 1 s tras el parry)",
			"%.2f s" % (t_muere_aliado - t_parry))
	_comprobar(a_murio, "tutorial_ruinas: A, malherido, se desmorona")
	# Tarea mas-mejoras-tutorial: A cae tras un traspié corto y ANTES que el aliado (antes parecía que morían a la vez).
	_comprobar(t_muere_a >= 0.0 and t_muere_a - t_parry >= 0.2 and t_muere_a - t_parry <= 0.4,
			"tutorial_ruinas: A cae entre 0,2 y 0,4 s de juego después del parry", "%.2f s" % (t_muere_a - t_parry))
	_comprobar(t_muere_a >= 0.0 and t_muere_a < t_muere_aliado, "tutorial_ruinas: A cae antes que el aliado",
			"A %.2f s · aliado %.2f s" % [t_muere_a, t_muere_aliado])
	_comprobar(ruinas.aliado.muerto and ruinas.aliado.visible and ruinas.aliado.anim.accion == &"caer_bocabajo",
			"tutorial_ruinas: el aliado cae y su cuerpo se queda")
	_comprobar(ruinas.emisor.apagado, "tutorial_ruinas: al morir el aliado se acaban los choques")
	_comprobar(cam.peso_enfoque < 0.01 and interfaz.cine().barras_puestas() < 0.01,
			"tutorial_ruinas: la cámara vuelve al caballero y salen las barras")
	_comprobar(jugador.con_control() and ruinas.b.estado != Enemigo.Estado.GUION and ruinas.b.esta_vivo(),
			"tutorial_ruinas: vuelve el control y B pasa a la IA")


# --- ⑭ Combate con B, sin ayudas ------------------------------------------------------------------------

var _escala_alterada := 0.0  ## la escala base más lejos de 1 vista durante el combate
var _desaturado_max := 0.0
var _avisos := ""  ## avisos que han salido durante el combate, fuera de la lección del parry
var _leccion_vista := false
var _leccion_antes_del_tajo := false
var _b_ha_atacado := false
var _t_hasta_leccion := -1.0  ## s desde que se devuelve el control hasta que sale la lección del parry
var _t_desde_control := 0.0


func _vigilar_combate() -> void:
	_escala_alterada = maxf(_escala_alterada, absf(Recursos.escala_tiempo - 1.0))
	_desaturado_max = maxf(_desaturado_max, interfaz.cine().desaturado())
	var aviso := m.aviso_visible()
	_b_ha_atacado = _b_ha_atacado or ruinas.b.estado == Enemigo.Estado.ATAQUE
	_t_desde_control += get_process_delta_time()
	if "Cúbrete con" in aviso and "para contraatacar" in aviso:
		if not _leccion_vista:
			_t_hasta_leccion = _t_desde_control
		_leccion_vista = true
		_leccion_antes_del_tajo = _leccion_antes_del_tajo or not _b_ha_atacado
	elif aviso != "" and not aviso in _avisos:
		_avisos += "«%s» " % aviso


func _leccion_y_combate() -> void:
	var b := ruinas.b
	get_tree().process_frame.connect(_vigilar_combate)
	await _pulsar(&"fijar")
	_comprobar(jugador.fijado == b, "tutorial_ruinas: se puede fijar a B")
	# Guardia alzada; cuando le para el tajo, contraataca.
	var t := 0.0
	while b.estado != Enemigo.Estado.MUERTO and t < 40.0:
		Input.action_press(&"defender")
		var bloqueado := false
		await get_tree().physics_frame  # cada vuelta espera al menos un fotograma (si no, el bucle podría no soltar nunca)
		t += get_physics_process_delta_time()
		while t < 40.0 and not (b.en_recuperacion() and b.estado != Enemigo.Estado.HERIDO):
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			bloqueado = true
		Input.action_release(&"defender")
		if bloqueado and b.estado != Enemigo.Estado.MUERTO:
			var d := b.global_position.distance_to(jugador.global_position)
			if d > 1.3:
				await _ir_a(b.global_position + (jugador.global_position - b.global_position).normalized() * 1.0, 0.15, 0.3)
			await _atacar_hacia(b.global_position, 2)
	get_tree().process_frame.disconnect(_vigilar_combate)
	_comprobar(b.estado == Enemigo.Estado.MUERTO, "tutorial_ruinas: el piloto gana a B bloqueando y contraatacando",
			"vida de B %d, del caballero %d, %.0f s" % [b.vida, jugador.vida, t])
	_comprobar(_escala_alterada < 0.001, "tutorial_ruinas: en el combate con B el tiempo nunca se ralentiza",
			"escala hasta %.2f" % (1.0 - _escala_alterada))
	_comprobar(_desaturado_max < 0.01, "tutorial_ruinas: en el combate con B el mundo no se desatura", "%.2f" % _desaturado_max)
	_comprobar(_avisos == "", "tutorial_ruinas: en el combate con B no sale más aviso que la lección del parry", _avisos)
	_comprobar(_leccion_vista and _leccion_antes_del_tajo and _t_hasta_leccion >= 0.0 and _t_hasta_leccion < 1.0,
			"tutorial_ruinas: la lección del parry sale en cuanto termina la secuencia, antes del primer tajo de B",
			"a los %.2f s" % _t_hasta_leccion)
	_comprobar(jugador.esta_vivo(), "tutorial_ruinas: el caballero sigue vivo", "vida %d" % jugador.vida)
	await _esperar(0.5)
	var llama := ruinas.combate.get_node_or_null(^"LlamitaRuinas") as LlamaEsperanza
	_comprobar(llama != null, "tutorial_ruinas: B suelta una llamita")
	_comprobar(not "Cúbrete con" in m.aviso_visible(), "tutorial_ruinas: caído B, la lección del parry se quita",
			m.aviso_visible())
	if llama:
		await _ir_a(llama.global_position, 0.3, 4.0)
		await _esperar(1.5)
	_comprobar(EstadoJuego.esperanza >= 1, "tutorial_ruinas: se recoge la llamita de B", "esperanza %d" % EstadoJuego.esperanza)


# --- Volver a cruzar ---------------------------------------------------------------------------------

func _no_se_repite() -> void:
	_colocar(_en(Vector2(76.0, 26.0)))
	await _esperar(0.2)
	await _ir_a(_en(Vector2(79.0, 26.0)), 0.2, 3.0)
	await _esperar(0.3)
	_comprobar(not ruinas.en_cinematica and jugador.con_control() and interfaz.cine().barras_puestas() < 0.01,
			"tutorial_ruinas: volver a cruzar la entrada no repite la escena")


# --- ⑮ Fin ---------------------------------------------------------------------------------------------

func _fin() -> void:
	# Sin el memorial del aliado formado no se sale (tarea mecanica-memorial; lo prueba tutorial_memorial): se forma.
	var mem := ruinas.memorial
	_comprobar(mem != null and mem.interactuable.activo, "tutorial_ruinas: con B muerto, el memorial del aliado se puede formar")
	if mem:
		mem.usar()
		var t := 0.0
		while not interfaz.panel_abierto() and t < 16.0:
			await _esperar(0.1)
			t += 0.1
		_restaurar_eventos(&"confirmar")
		await _esperar(0.9)
		await _boton_mando(JOY_BUTTON_A)
		await _esperar(0.3)
		_comprobar(mem.esta_formado() and jugador.con_control(), "tutorial_ruinas: el memorial queda formado")
	_comprobar(not EstadoJuego.rotulo_drazgas_visto and interfaz.rotulo_zona().texto_visible() == "",
			"tutorial_ruinas: antes de cruzar el arco no sale «Ruinas Drazgas»")
	var sonados: Array[StringName] = []
	var oir := func(e: StringName) -> void: sonados.append(e)
	Sonidos.reproducido.connect(oir)
	await _ir_a(_en(Vector2(86.0, 14.0)), 0.25, 8.0)
	_esperanza = EstadoJuego.esperanza
	await _ir_a(_en(Vector2(86.0, 12.0)), 0.15, 3.0)
	await _esperar(0.3)
	var fin := nivel.descenso.fin
	_comprobar(not fin.cruzado and not ruinas.en_salida_cerrada and jugador.con_control(),
			"tutorial_ruinas: con el memorial formado, el arco del norte se cruza sin más")
	await _esperar(1.6)
	_comprobar(tr(&"zona_ruinas_drazgas") in interfaz.rotulo_zona().texto_visible(),
			"tutorial_ruinas: tras el memorial, cruzar el arco saca «Ruinas Drazgas»", interfaz.rotulo_zona().texto_visible())
	_comprobar(sonados.count(&"zona_nueva") == 1, "tutorial_ruinas: el rótulo suena, una vez", str(sonados.count(&"zona_nueva")))
	Sonidos.reproducido.disconnect(oir)
	# Por el derrumbe hasta el final del camino de entrada; el santuario lo anda t2_recorrido: de ahí, a la línea del tramo 5.
	await _ir_a(_en(Vector2(86.1, 8.0)), 0.3, 6.0)
	await _ir_a(Vector3(86.3, 0.5, 2.0), 0.3, 6.0)
	await _ir_a(Vector3(86.4, 0.5, -0.8), 0.25, 6.0)
	var linea := Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z) + (MapaDescenso.FIN_A + MapaDescenso.FIN_B) * 0.5
	nivel.santuario.foso.apagar()  # aquí se prueba el final, no la sala del foso
	nivel.camara.apagar_combate()  # ni el combate del jefe
	nivel.sello.panoramica.apagar()
	_colocar(_en_santuario(linea + Vector2(0, 2.5)))
	await _esperar(0.2)
	nivel.descenso.remate.t_viaje = 0.05  # aquí solo se mira el «Continuará…»; el remate, en t5_recorrido
	nivel.descenso.remate.t_quieta = 0.05
	await _andar_hasta_perder_control(_en_santuario(linea + Vector2(0, -2.0)))
	await _esperar(0.4)
	_comprobar(fin.cruzado and not jugador.con_control(), "tutorial_ruinas: la línea del tramo 5 acaba la sección")
	_comprobar(tr(&"fin_seccion") in m.aviso_visible(), "tutorial_ruinas: sale «Continuará…»", m.aviso_visible())
	if not fin.cruzado:
		_terminar()  # no habrá cambio de escena: que el guion no se quede esperando hasta el límite
		return
	await _foto("continuara")
	_fase = 1
	# Sin más esperas: al cambiar de escena este nodo desaparece y el guion sigue en la demo (_en_la_demo).


func _en_la_demo() -> void:
	await _esperar(0.5)
	var escena := get_tree().current_scene
	_comprobar(escena != null and escena.scene_file_path == "res://escenas/demo.tscn",
			"tutorial_ruinas: tras «Continuará…» se carga la demo")
	_comprobar(EstadoJuego.esperanza == _esperanza and _esperanza >= 1,
			"tutorial_ruinas: la esperanza se conserva al pasar a la demo", "%d (antes %d)" % [EstadoJuego.esperanza, _esperanza])
	var cont := (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).contador_esperanza()
	_comprobar(cont.texto() == str(_esperanza), "tutorial_ruinas: en la demo, el contador enseña la esperanza", cont.texto())
	_comprobar(is_equal_approx(Engine.time_scale, 1.0), "tutorial_ruinas: en la demo el tiempo va normal")
	_terminar()
