extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 4: de las ruinas al final (beats ⑪ ⑫ ⑬ ⑭ ⑮; CA15–CA18).
##   - CA15: una parada de impacto durante la cámara lenta no devuelve el tiempo a 1 (ni un fogonazo de cámara lenta).
##   - ⑪ Los choques de la pelea se oyen desde el puente y no desde el claro; antes de la escena, A golpea el escudo
##     del aliado una y otra vez.
##   - ⑫ ⑬ Cruzar la entrada de las ruinas: sin control, el caballero anda solo, barras de cine y cámara a la pelea; el
##     aliado hace la defensa perfecta (cámara lenta 0,3×), A se desmorona, el aliado cae y se queda, se acaban los
##     choques, la cámara vuelve, salen las barras y B pasa a la IA. Volver a cruzar no la repite.
##   - ⑭ En el primer ataque de B: 0,1× con el mundo desaturado y «{bloquear} Protegerte» hasta alzar la guardia; tras
##     bloquear, 0,5× y «{atacar} Contraatacar»; el piloto gana a B bloqueando y contraatacando. B suelta una llamita.
##   - ⑮ Cruzar el arco del norte: «Continuará…», y se carga la demo con la esperanza conservada (la escena cambia y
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

func _cinematica() -> void:
	var cam := jugador.camara
	await _ir_a(_en(Vector2(78.0, 25.8)), 0.15, 4.0)
	await get_tree().physics_frame
	_comprobar(EstadoJuego.cinematica_ruinas_vista and ruinas.en_cinematica and not jugador.con_control(),
			"tutorial_ruinas: cruzar la entrada empieza la escena y quita el control")
	await _esperar(0.8)
	_comprobar(interfaz.cine().barras_puestas() > 0.99, "tutorial_ruinas: entran las barras de cine")
	await _esperar(0.5)
	var p := Vector2(jugador.global_position.x, jugador.global_position.z)
	_comprobar(p.distance_to(SecuenciaRuinas.PARADA) < 0.3 and jugador.en_destino(),
			"tutorial_ruinas: el caballero anda solo hasta pararse", "a %.2f m" % p.distance_to(SecuenciaRuinas.PARADA))
	_comprobar(cam.peso_enfoque > 0.99 and cam.factor_zoom < 0.95,
			"tutorial_ruinas: la cámara se desplaza a la pelea con un ligero acercamiento",
			"peso %.2f, zoom %.2f" % [cam.peso_enfoque, cam.factor_zoom])
	await _foto("barras_y_pelea")
	var min_escala := 1.0
	var a_muere_antes := false
	var a_murio := false
	var foto_parry := false
	var foto_caido := false
	var t := 0.0
	while ruinas.en_cinematica and t < 12.0:
		await get_tree().process_frame
		t += get_process_delta_time() / maxf(Engine.time_scale, 0.01)
		min_escala = minf(min_escala, Engine.time_scale) if Engine.time_scale > 0.1 else min_escala
		if not a_murio and ruinas.a.estado == Enemigo.Estado.MUERTO:
			a_murio = true
			a_muere_antes = not ruinas.aliado.muerto
		if not foto_parry and Engine.time_scale < 0.5 and Engine.time_scale > 0.1:
			foto_parry = true
			await _foto("parry_del_aliado")
		if not foto_caido and ruinas.aliado.muerto and ruinas.aliado.anim.ritmo_accion == 0.0:
			foto_caido = true
			await _foto("aliado_caido")
	_comprobar(not ruinas.en_cinematica, "tutorial_ruinas: la escena termina", "%.1f s" % t)
	_comprobar(absf(min_escala - 0.3) < 0.05, "tutorial_ruinas: la defensa perfecta del aliado pone cámara lenta (0,3×)",
			"%.2f" % min_escala)
	_comprobar(a_murio and a_muere_antes, "tutorial_ruinas: A se desmorona antes de que caiga el aliado")
	_comprobar(ruinas.aliado.muerto and ruinas.aliado.visible and ruinas.aliado.anim.accion == &"caer_bocabajo",
			"tutorial_ruinas: el aliado cae y su cuerpo se queda")
	_comprobar(ruinas.emisor.apagado, "tutorial_ruinas: al morir el aliado se acaban los choques")
	_comprobar(cam.peso_enfoque < 0.01 and interfaz.cine().barras_puestas() < 0.01,
			"tutorial_ruinas: la cámara vuelve al caballero y salen las barras")
	_comprobar(jugador.con_control() and ruinas.b.estado != Enemigo.Estado.GUION and ruinas.b.esta_vivo(),
			"tutorial_ruinas: vuelve el control y B pasa a la IA")


# --- ⑭ Lección y combate 2 -----------------------------------------------------------------------------

func _leccion_y_combate() -> void:
	var b := ruinas.b
	await _pulsar(&"fijar")
	_comprobar(jugador.fijado == b, "tutorial_ruinas: se puede fijar a B")
	var t := 0.0
	while ruinas.fase != SecuenciaRuinas.Fase.PROTEGER and t < 12.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.03)  # 0,3 s reales a 0,1×
	_comprobar(ruinas.fase == SecuenciaRuinas.Fase.PROTEGER and is_equal_approx(Engine.time_scale, 0.1),
			"tutorial_ruinas: en el primer ataque de B, cámara lenta a 0,1×", "%.2f" % Engine.time_scale)
	_comprobar("Protegerte" in m.aviso_visible() and "xbox/rt.svg" in m.aviso_visible(),
			"tutorial_ruinas: aviso «{bloquear} Protegerte» con el icono de RT", m.aviso_visible())
	_comprobar(m._aviso.modulate.a > 0.95, "tutorial_ruinas: el aviso se ve entero aunque el juego vaya a 0,1× (fundido en tiempo real)",
			"opacidad %.2f" % m._aviso.modulate.a)
	_comprobar(absf(interfaz.cine().desaturado() - 0.5) < 0.05, "tutorial_ruinas: el mundo se desatura un 50 %",
			"%.2f" % interfaz.cine().desaturado())
	_comprobar(b.estado == Enemigo.Estado.ATAQUE and b.fotograma_ataque() < float(Esqueleto.ATAQUE[1]),
			"tutorial_ruinas: la cámara lenta espera en su preparación", "fotograma %.1f" % b.fotograma_ataque())
	await _foto("leccion_proteger")
	Input.action_press(&"defender")
	await _esperar(0.25)
	_comprobar(ruinas.fase != SecuenciaRuinas.Fase.PROTEGER and Engine.time_scale > 0.9 or ruinas.fase == SecuenciaRuinas.Fase.CONTRAATACAR,
			"tutorial_ruinas: al alzar la guardia vuelve el tiempo normal", "escala %.2f" % Engine.time_scale)
	t = 0.0
	while ruinas.fase != SecuenciaRuinas.Fase.CONTRAATACAR and t < 3.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(ruinas.fase == SecuenciaRuinas.Fase.CONTRAATACAR and is_equal_approx(Recursos.escala_tiempo, 0.5)
			and "Contraatacar" in m.aviso_visible(),
			"tutorial_ruinas: tras bloquear, 0,5× y «{atacar} Contraatacar»",
			"fase %s, escala %.2f, aviso «%s»" % [SecuenciaRuinas.Fase.keys()[ruinas.fase], Recursos.escala_tiempo, m.aviso_visible()])
	await _foto("leccion_contraatacar")
	Input.action_release(&"defender")
	var vida_b := b.vida
	await _atacar_hacia(b.global_position, 2)
	_comprobar(b.vida < vida_b, "tutorial_ruinas: el contraataque en su recuperación le hiere",
			"vida %d (antes %d)" % [b.vida, vida_b])
	_comprobar(EstadoJuego.leccion_bloqueo and ruinas.fase == SecuenciaRuinas.Fase.SUPERADA and is_equal_approx(Engine.time_scale, 1.0),
			"tutorial_ruinas: lección superada y el tiempo, normal")
	# El resto del combate: guardia alzada; cuando le para el tajo, contraataca.
	t = 0.0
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
	_comprobar(b.estado == Enemigo.Estado.MUERTO, "tutorial_ruinas: el piloto gana a B bloqueando y contraatacando",
			"vida de B %d, del caballero %d, %.0f s" % [b.vida, jugador.vida, t])
	_comprobar(jugador.esta_vivo(), "tutorial_ruinas: el caballero sigue vivo", "vida %d" % jugador.vida)
	await _esperar(0.5)
	var llama := ruinas.combate.get_node_or_null(^"LlamitaRuinas") as LlamaEsperanza
	_comprobar(llama != null, "tutorial_ruinas: B suelta una llamita")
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
	await _ir_a(_en(Vector2(86.0, 14.0)), 0.25, 8.0)
	_esperanza = EstadoJuego.esperanza
	await _ir_a(_en(Vector2(86.0, 12.0)), 0.15, 3.0)
	await _esperar(0.5)
	_comprobar(ruinas.fin_cruzado and not jugador.con_control(), "tutorial_ruinas: cruzar el arco del norte acaba la sección")
	_comprobar(tr(&"fin_seccion") in m.aviso_visible(), "tutorial_ruinas: sale «Continuará…»", m.aviso_visible())
	if not ruinas.fin_cruzado:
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
