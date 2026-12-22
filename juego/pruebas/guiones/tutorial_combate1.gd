extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 3: del presagio al desvío (beats ⑥ ⑧ ⑨ ⑩; CA11–CA13).
##   - ⑥ Corriendo por el sendero, el esqueleto del presagio cruza a lo lejos: se ve en el tercio superior de la
##     pantalla (medido con un encuadre de 16:9), no se le puede fijar ni choca, y desaparece al final.
##   - ⑧ Cruzar el umbral alza al esqueleto del claro en 1,5 s; mientras sube no ataca. El encuadre se abre un 15 %.
##   - ⑨ Su tajo se anuncia: preparación como en la demo (≈ 0,4 s), ojos más brillantes y el sonido «aviso_ataque». En cuanto se
##     alza (no antes) sale «Fija al enemigo con {fijar}» hasta que lo fija; entonces «{atacar} Atacar», que se va al primer ataque y no vuelve. Si el caballero se va del claro, vuelve a su sitio con
##     la vida llena. Al matarlo suelta una llamita: con el caballero a menos de 2,5 m vuela hacia él; recogerla suma 1,
##     enseña el contador arriba a la derecha (simétrico a la vida) y el mensaje de la primera vez. No se rearma.
##   - ⑩ La llamita del desvío suma 1 y no repite el mensaje.
## Con --capturas=<carpeta> guarda fotos de cada momento.

const ASPECTO := 16.0 / 9.0  ## encuadre de referencia para medir si algo sale en pantalla (sin ventana mide 64 × 64)

var nivel: NivelTutorial
var combate: TutorialCombate
var interfaz: Interfaz
var m: Mensajes


func inicio() -> Vector3:
	return _en(Vector2(21.5, 24.5))


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()  # de pie y armado
	combate = nivel.combate
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	m = interfaz.mensajes()
	var cont := interfaz.contador_esperanza()
	await _esperar(0.4)
	var esq := combate.esqueleto
	_comprobar(EstadoJuego.esperanza == 0 and cont.texto() == "", "tutorial_combate1: sin esperanza, el contador no se ve")
	_comprobar(esq.esta_dormido() and not esq.modelo.visible and esq.collision_layer == 0 and not esq.esta_vivo(),
			"tutorial_combate1: el esqueleto del claro espera enterrado (invisible, sin colisión, no se le puede fijar)")
	var desvio := combate.get_node_or_null(^"LlamitaDesvio") as LlamaEsperanza
	_comprobar(desvio != null and desvio.valor == 1, "tutorial_combate1: junto al árbol hueco hay una llamita que vale 1")

	await _presagio()
	await _alzarse(esq)
	await _aviso_y_telegrafiado(esq)
	await _correa(esq)
	await _matar_y_recoger(esq, cont)
	await _desvio(desvio, cont)
	_terminar()


# --- ⑥ Presagio -----------------------------------------------------------------------------------

func _presagio() -> void:
	var tramo: PackedVector2Array = [Vector2(21.5, 24.5), Vector2(19.5, 17), Vector2(22.3, 13.8), Vector2(23, 10.5),
			Vector2(29, 8), Vector2(33, 8)]
	var arriba := 0.0  # s en el tercio superior de la pantalla
	var en_pantalla := 0.0
	var visto_fijable := false
	var choca := false
	var foto := false
	for i in range(1, tramo.size()):
		var meta := _en(tramo[i])
		var t := 0.0
		while t < 6.0:
			var d := meta - jugador.global_position
			d.y = 0.0
			if d.length() < 0.35:
				break
			_mover(d.normalized())
			await get_tree().physics_frame
			var dt := get_physics_process_delta_time()
			t += dt
			var p := combate.presagio
			if is_instance_valid(p):
				var s := _pantalla(p.global_position + Vector3.UP * 0.5)
				if absf(s.x) <= 1.0 and absf(s.y) <= 1.0:
					en_pantalla += dt
					if s.y > 1.0 / 3.0:
						arriba += dt
						if not foto and arriba > 1.0:
							foto = true
							await _foto("presagio")
				visto_fijable = visto_fijable or p.esta_vivo()
				choca = choca or p.collision_layer != 0 or p.collision_mask != 0
	_mover(Vector3.ZERO)
	_comprobar(combate.presagio_visto, "tutorial_combate1: cruzar ⑥ hace pasar al esqueleto del presagio")
	_comprobar(arriba >= 2.0, "tutorial_combate1: el presagio se ve al menos 2 s en el tercio superior de la pantalla",
			"%.1f s arriba, %.1f s en pantalla" % [arriba, en_pantalla])
	_comprobar(not visto_fijable and not choca, "tutorial_combate1: al presagio no se le puede fijar ni choca con nada")
	var t := 0.0
	while is_instance_valid(combate.presagio) and t < 4.0:
		await _esperar(0.1)
		t += 0.1
	_comprobar(combate.presagio == null and combate.get_node_or_null(^"Presagio") == null,
			"tutorial_combate1: el presagio desaparece al final de su ruta")


## Posición en pantalla de un punto: x e y de −1 a 1 (y hacia arriba), con un encuadre de 16:9.
func _pantalla(p: Vector3) -> Vector2:
	var cam := jugador.camara
	var local := cam.global_transform.affine_inverse() * p
	var medio := cam.size * 0.5
	return Vector2(local.x / (medio * ASPECTO), local.y / medio)


# --- ⑧ El esqueleto se alza ------------------------------------------------------------------------

func _alzarse(esq: Esqueleto) -> void:
	# Pegado al montón de huesos: si atacase antes de estar de pie, le daría seguro.
	_colocar(_en(TutorialCombate.PUESTO + Vector2(-1.3, 0.0)))
	jugador.orientar(esq.global_position - jugador.global_position)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_comprobar(combate.umbral_cruzado and not esq.esta_vivo(), "tutorial_combate1: cruzar el umbral ⑧ empieza a alzarlo")
	var vida0 := jugador.vida
	var ataco := false
	var aviso_pronto := false  # el aviso de atacar, antes de que esté de pie
	var t := 0.0
	var foto := false
	while esq.esta_dormido() and t < 3.0:
		ataco = ataco or esq.estado == Enemigo.Estado.ATAQUE
		aviso_pronto = aviso_pronto or _aviso_atacar() or _aviso_fijar()
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not foto and t > 0.8:
			foto = true
			await _foto("alzandose")
	_comprobar(absf(t - 1.5) < 0.15, "tutorial_combate1: se alza en 1,5 s", "%.2f s" % t)
	_comprobar(not ataco and jugador.vida == vida0, "tutorial_combate1: mientras se alza no ataca")
	_comprobar(esq.esta_vivo() and esq.modelo.visible and esq.collision_layer == Capas.ENEMIGOS,
			"tutorial_combate1: ya de pie, se ve, se le puede golpear y pelea")
	_comprobar(combate.combate_activo and is_equal_approx(jugador.camara.factor_zoom, combate.zoom_combate),
			"tutorial_combate1: durante el combate el encuadre se abre un 15 %", "factor %.3f" % jugador.camara.factor_zoom)
	await _esperar(0.1)  # el aviso entra con un fundido: con el equipo cargado, un solo tic de física no llega a pintarlo
	_comprobar(not aviso_pronto and _aviso_fijar() and not _aviso_atacar(),
			"tutorial_combate1: en cuanto está de pie (no antes) sale «Fija al enemigo con {fijar}» (R3), y todavía no «Atacar»", m.aviso_visible())
	esq.ataca = false  # que no ataque mientras se prueba el aviso de fijar (el telegrafiado se mide en el paso siguiente)
	await _foto("aviso_fijar")
	await _esperar(1.0)
	_comprobar(_aviso_fijar() and jugador.fijado == null, "tutorial_combate1: sin fijarlo, el aviso de fijar se queda")
	await _pulsar(&"fijar")
	await _esperar(0.7)
	_comprobar(jugador.fijado == esq and not _aviso_fijar() and _aviso_atacar() and EstadoJuego.fijar_visto,
			"tutorial_combate1: en cuanto lo fija, se va el aviso de fijar y sale «{atacar} Atacar»", m.aviso_visible())
	await _foto("aviso_atacar")
	esq.ataca = true


# --- ⑨ Telegrafiado y aviso de atacar ---------------------------------------------------------------

func _aviso_y_telegrafiado(esq: Esqueleto) -> void:
	jugador._t_gracia = 12.0  # que sus tajos no le hieran: aquí se prueban el telegrafiado y el aviso
	var t := 0.0  # desde que está de pie
	while esq.estado != Enemigo.Estado.ATAQUE and t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(esq.estado == Enemigo.Estado.ATAQUE, "tutorial_combate1: ya de pie, ataca", "%.1f s" % t)
	_comprobar(_sonando(&"aviso_ataque"), "tutorial_combate1: al preparar el tajo suena «aviso_ataque»")
	var t_prep := 0.0
	var brillo := 0.0
	while esq.fotograma_ataque() >= 0.0 and esq.fotograma_ataque() < float(Esqueleto.ATAQUE[1]) and t_prep < 2.0:
		await get_tree().physics_frame
		t_prep += get_physics_process_delta_time()
		brillo = maxf(brillo, esq._ojos[0].emission_energy_multiplier / esq._brillo_base)
	t += t_prep
	var t_demo := float(Esqueleto.ATAQUE[1]) / Esqueleto.FPS / 0.5  # el ritmo de los esqueletos de la demo
	_comprobar(absf(t_prep - t_demo) < 0.1, "tutorial_combate1: la preparación del tajo dura como en la demo (≈ 0,4 s)",
			"%.2f s" % t_prep)
	_comprobar(brillo > 5.0, "tutorial_combate1: los ojos se encienden más que en los demás esqueletos (×6)",
			"×%.1f" % brillo)
	_comprobar(_aviso_atacar(), "tutorial_combate1: sin haber atacado, el aviso sigue a la vista", m.aviso_visible())


## El aviso «Fija al enemigo con {fijar}» a la vista (con el icono de R3 de Xbox).
func _aviso_fijar() -> bool:
	return tr(&"tut_fijar").get_slice(" con ", 0) in m.aviso_visible() and "xbox/r3.svg" in m.aviso_visible()


## El aviso «{atacar} Atacar» a la vista (con el icono de X de Xbox).
func _aviso_atacar() -> bool:
	return "xbox/x.svg" in m.aviso_visible() and tr(&"tut_atacar").get_slice(" ", 1) in m.aviso_visible()


func _sonando(evento: StringName) -> bool:
	var banco: Array = Sonidos._bancos[evento]
	for v: AudioStreamPlayer in Sonidos._voces:
		if v.playing and v.stream in banco:
			return true
	return false


# --- ⑨ Correa ---------------------------------------------------------------------------------------

func _correa(esq: Esqueleto) -> void:
	var t := 0.0
	while esq.vida == esq.vida_maxima and t < 6.0:
		await _acosar(esq)
		t += 0.3
	_comprobar(esq.vida == esq.vida_maxima - 1, "tutorial_combate1: un golpe le quita una vida", "vida %d" % esq.vida)
	await _esperar(0.5)  # lo que tarda en desvanecerse
	_comprobar(combate.ha_atacado and not _aviso_atacar(), "tutorial_combate1: al primer ataque el aviso se va",
			m.aviso_visible())
	# Huye del claro: más allá de la correa (9 m del centro) deja de perseguirle.
	await _ir_a(_en(Vector2(31.0, 8.0)), 0.3, 8.0)
	await _esperar(0.3)
	_comprobar(not combate.combate_activo, "tutorial_combate1: fuera de la correa el combate se da por acabado")
	t = 0.0
	var puesto := TutorialCombate.en(TutorialCombate.PUESTO)
	while (esq.global_position.distance_to(puesto) > 0.4 or esq.vida < esq.vida_maxima) and t < 15.0:
		await _esperar(0.2)
		t += 0.2
	_comprobar(esq.global_position.distance_to(puesto) <= 0.4 and esq.vida == esq.vida_maxima,
			"tutorial_combate1: si el caballero se va, vuelve a su sitio con la vida llena",
			"a %.2f m, vida %d, %.1f s" % [esq.global_position.distance_to(puesto), esq.vida, t])
	_comprobar(is_equal_approx(jugador.camara.factor_zoom, 1.0), "tutorial_combate1: y el encuadre vuelve al normal",
			"factor %.3f" % jugador.camara.factor_zoom)


## Se acerca al esqueleto y, si está a tiro, ataca (0,3 s por llamada).
func _acosar(esq: Esqueleto) -> void:
	var d := esq.global_position - jugador.global_position
	d.y = 0.0
	if d.length() > 1.1:
		_mover(d.normalized())
		await _esperar(0.3)
	else:
		_mover(d.normalized() * 0.15)
		await _pulsar(&"atacar")
		_mover(Vector3.ZERO)
		await _esperar(0.25)


# --- ⑨ Matarlo y la primera llamita --------------------------------------------------------------------

func _matar_y_recoger(esq: Esqueleto, cont: ContadorEsperanza) -> void:
	jugador._t_gracia = 30.0
	await _ir_a(_en(Vector2(39.5, 8.0)), 0.3, 6.0)
	await _esperar(0.2)
	_comprobar(combate.combate_activo and not _aviso_atacar(),
			"tutorial_combate1: al volver al claro, el aviso no vuelve (ya sabe atacar)", m.aviso_visible())
	var t := 0.0
	while esq.estado != Enemigo.Estado.MUERTO and t < 25.0:
		await _acosar(esq)
		t += 0.3
	_mover(Vector3.ZERO)
	_comprobar(esq.estado == Enemigo.Estado.MUERTO, "tutorial_combate1: se le puede matar", "%.0f s" % t)
	await _esperar(0.2)
	var llama := combate.get_node_or_null(^"LlamitaClaro") as LlamaEsperanza
	var donde := Vector2(esq.global_position.x, esq.global_position.z)
	_comprobar(llama != null and llama.valor == 1 and Vector2(llama.global_position.x, llama.global_position.z)
			.distance_to(donde) < 1.0, "tutorial_combate1: al morir suelta una llamita (vale 1), donde cae")
	_comprobar(llama != null and not llama._volando, "tutorial_combate1: recién soltada, aún no vuela hacia él (se ve antes)")
	_comprobar(EstadoJuego.esperanza == 0 and cont.texto() == "", "tutorial_combate1: hasta recogerla, el contador no sale")
	if not llama:
		return
	# Imán: a 2,9 m no se mueve; a 2,2 m vuela hacia él y se recoge sin que dé un paso.
	var junto := Vector2(llama.global_position.x, llama.global_position.z)
	_colocar(_en(junto + Vector2(-2.9, 0.0)))
	await _esperar(0.8)
	_comprobar(not combate.combate_activo and is_equal_approx(jugador.camara.factor_zoom, 1.0),
			"tutorial_combate1: muerto el esqueleto, el encuadre vuelve al normal")
	await _foto("llamita")
	await _esperar(0.5)
	_comprobar(is_instance_valid(llama) and not llama._volando, "tutorial_combate1: a 2,9 m la llamita no se mueve")
	_colocar(_en(junto + Vector2(-2.2, 0.0)))
	t = 0.0
	while is_instance_valid(llama) and t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not is_instance_valid(llama) and EstadoJuego.esperanza == 1,
			"tutorial_combate1: a 2,2 m vuela hacia él y al recogerla la esperanza es 1", "%.2f s" % t)
	_comprobar(jugador.has_node(^"DestelloEsperanza"), "tutorial_combate1: al recogerla, el caballero se ilumina")
	await _esperar(0.6)
	_comprobar(cont.texto() == "1", "tutorial_combate1: el contador aparece con un 1", "«%s»" % cont.texto())
	var pantalla := get_viewport().get_visible_rect().size
	var rombo := (interfaz._pips[0].get_parent() as Node2D).position
	var icono := cont.centro_icono()
	_comprobar(icono.is_equal_approx(Vector2(pantalla.x - rombo.x, rombo.y)),
			"tutorial_combate1: el contador va arriba a la derecha, simétrico a la vida", "%s frente a %s" % [icono, rombo])
	_comprobar(tr(&"esperanza_01") in m.narrativo_visible(), "tutorial_combate1: sale «Recoge esperanza para un mundo mejor»",
			m.narrativo_visible())
	_comprobar(EstadoJuego.esperanza_vista, "tutorial_combate1: el mensaje queda marcado como visto")
	await _foto("contador_y_mensaje")
	await _esperar(3.5)
	_comprobar(esq.estado == Enemigo.Estado.MUERTO and not esq.modelo.visible,
			"tutorial_combate1: el esqueleto del claro no se rearma")


# --- ⑩ Desvío ---------------------------------------------------------------------------------------

func _desvio(desvio: LlamaEsperanza, cont: ContadorEsperanza) -> void:
	await _esperar(1.5)  # que acabe el mensaje de la primera llamita
	_comprobar(m.narrativo_visible() == "", "tutorial_combate1: el mensaje se va solo")
	if not is_instance_valid(desvio):
		_comprobar(false, "tutorial_combate1: la llamita del desvío sigue ahí")
		return
	var junto := Vector2(desvio.global_position.x, desvio.global_position.z)
	_colocar(_en(TutorialCombate.LLAMITA_DESVIO + Vector2(3.0, -1.2)))
	await _foto("desvio")
	await _ir_a(_en(junto + Vector2(1.6, -0.6)), 0.3, 3.0)
	var t := 0.0
	var repite := false
	while t < 1.5:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		repite = repite or m.narrativo_visible() != ""
	_comprobar(not is_instance_valid(desvio) and EstadoJuego.esperanza == 2,
			"tutorial_combate1: la llamita del desvío suma 1 (total 2)", "esperanza %d" % EstadoJuego.esperanza)
	_comprobar(not repite, "tutorial_combate1: la segunda llamita no repite el mensaje")
	await _esperar(0.3)
	_comprobar(cont.texto() == "2", "tutorial_combate1: el contador marca 2", "«%s»" % cont.texto())
