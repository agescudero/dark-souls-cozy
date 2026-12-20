extends "res://pruebas/piloto/piloto.gd"
## El memorial en la demo (tarea mecanica-memorial), en la zona de inicio:
##   - CA1: el caído de la demo es sólido;
##   - CA12: con un enemigo vivo en la zona del memorial no sale el aviso;
##   - CA4 / CA5: formar (Y de verdad): guarda las armas, anda al puesto, respetos, arrodillarse, hurgar, fundido de
##     0,6 s, 2,0 s en negro y subida de 0,6 s; el cuerpo ya no está y el túmulo sí; incorporarse y panel «Un recuerdo
##     a los caídos.» que se cierra con A; vida llena y la esperanza igual;
##   - CA9: un esqueleto muerto sigue muerto pasados 10 s (ya no se rearman solos);
##   - CA10: descansar devuelve a todos los enemigos a su puesto con la vida llena (muertos, a mitad de desmoronarse y
##     vivos lejos de casa), salvo los jefes, y borra los proyectiles en vuelo;
##   - CA11: morir los reinicia igual y, con el memorial formado, reaparece junto a él mirando lejos del túmulo y sale «Siempre queda un rayo de esperanza»;
##   - CA17: con túnica y bastón también (descansar).

const JUNTO := Vector3(2.2, 0, 12.4)  ## en la zona de inicio, del lado del comienzo del caído

var nivel: Node3D
var m: Memorial
var interfaz: Interfaz
var _fases := {}  ## fase del ritual → s desde que se pulsó Y
var _t_ritual := 0.0
var _negro_max := 0.0  ## opacidad máxima del negro durante el ritual


func inicio() -> Vector3:
	return JUNTO


func _ruinas() -> Array[Enemigo]:
	var lista: Array[Enemigo] = []
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if e and e.zona == &"ruinas":
			lista.append(e)
	return lista


func guion() -> void:
	nivel = get_parent().get_node(^"Nivel") as Node3D
	m = get_parent().get_node(^"MemorialInicio") as Memorial
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"confirmar")
	await _esperar(0.3)
	var cuerpo := get_parent().get_node(^"CaidoInicio") as CuerpoCaido

	# --- CA1: el caído es sólido -----------------------------------------------------------------------------------
	_comprobar(cuerpo.colision != null and cuerpo.colision.collision_layer == Capas.ESCENARIO,
			"memorial: el caído de la demo tiene colisión en ESCENARIO")
	var c := cuerpo.colision.global_position * Vector3(1, 0, 1)
	var lado := m.global_basis.z
	_colocar(c + lado * 1.3)
	await _esperar(0.1)
	_mover(-lado)
	await _esperar(1.2)
	_mover(Vector3.ZERO)
	var pasado := (jugador.global_position - c).dot(lado)
	_comprobar(pasado > 0.15, "memorial: andando contra el caído no se atraviesa", "%.2f m del centro" % pasado)

	var esq := _ruinas()
	var muerto := esq[0]

	# --- CA12: con un enemigo vivo en la zona no sale el aviso ---------------------------------------------------
	var junto := m.global_position + m.global_basis.z * 1.3
	_colocar(junto)
	await _mirar_a(m.global_position)
	var intruso := esq[1]
	intruso.zona = &"inicio"
	await get_tree().physics_frame
	await get_tree().physics_frame
	_comprobar(not m.interactuable.activo and m.vivos_en_zona() == 1,
			"memorial: con un enemigo vivo en su zona, el aviso no sale", "vivos %d" % m.vivos_en_zona())
	intruso.zona = &"ruinas"
	await get_tree().physics_frame
	await get_tree().physics_frame
	_comprobar(m.interactuable.activo, "memorial: con la zona en calma, el aviso sale")
	var elegido := Interactuable.elegir(jugador.global_position, jugador._frente(),
			get_tree().get_nodes_in_group(&"interactuables"))
	_comprobar(elegido == m.interactuable, "memorial: junto al caído, el elegido es el memorial")

	# --- CA4 / CA5: formar ------------------------------------------------------------------------------------------
	jugador.vida = 1
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())
	EstadoJuego.esperanza = 2
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.FUERA, "memorial: antes de formar, armas en la mano")
	_vigilar_ritual()
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(m.en_ritual and not jugador.con_control(), "memorial: Y empieza el ritual y le quita el control")
	_comprobar(jugador.invulnerable_guion and interfaz.menu_bloqueado,
			"memorial: durante el ritual es invulnerable y el menú está bloqueado")
	await _esperar_panel(16.0)
	if not interfaz.panel_abierto():
		_terminar()
		return
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS, "memorial: las armas quedan a la espalda")
	var puesto := ReglasMemorial.puesto(m.global_position, m.global_basis.z, junto, m.dist_puesto).origin
	_comprobar(_plano(jugador.global_position, puesto) < 0.15, "memorial: se arrodilla en el puesto (0,9 m)",
			"%.2f m" % _plano(jugador.global_position, puesto))
	var orden := [&"andar", &"respetos", &"arrodillarse", &"hurgar", &"fundido", &"negro", &"subida",
			&"incorporarse", &"panel"]
	var todas := true
	for f: StringName in orden:
		todas = todas and _fases.has(f)
	_comprobar(todas, "memorial: el ritual pasa por todas las fases", str(_fases))
	if todas:
		_comprobar(_cerca(_fases[&"arrodillarse"] - _fases[&"respetos"], 1.5)
				and _cerca(_fases[&"hurgar"] - _fases[&"arrodillarse"], 1.0)
				and _cerca(_fases[&"fundido"] - _fases[&"hurgar"], 1.5),
				"memorial: respetos 1,5 s, arrodillarse 1,0 s y hurgar 1,5 s", str(_fases))
		_comprobar(_cerca(_fases[&"negro"] - _fases[&"fundido"], 0.6) and _cerca(_fases[&"subida"] - _fases[&"negro"], 2.0)
				and _cerca(_fases[&"incorporarse"] - _fases[&"subida"], 0.6)
				and _cerca(_fases[&"panel"] - _fases[&"incorporarse"], 0.75),
				"memorial: fundido 0,6 s, 2,0 s en negro, subida 0,6 s e incorporarse 0,75 s", str(_fases))
	_comprobar(_negro_max > 0.99, "memorial: la pantalla llega a negro", "%.2f" % _negro_max)
	_comprobar(not is_instance_valid(cuerpo) and m.esta_formado() and m.tumulo.is_visible_in_tree(),
			"memorial: el cuerpo ya no está y el túmulo sí")
	_comprobar(m.esta_formado() and m.tumulo.find_child("LuzCandil", true, false) is LuzParpadeo, "memorial: el candil tiene luz que parpadea")
	_comprobar(interfaz.panel_abierto() and tr(&"memorial_recuerdo") in interfaz.mensajes().texto_panel()
			and get_tree().paused, "memorial: panel «Un recuerdo a los caídos.» que pausa",
			interfaz.mensajes().texto_panel())
	_comprobar(jugador.vida == jugador.vida_max() and EstadoJuego.esperanza == 2,
			"memorial: formar llena la vida y no toca la esperanza", "vida %d esperanza %d" % [jugador.vida,
			EstadoJuego.esperanza])
	var escena := get_tree().current_scene.scene_file_path
	_comprobar(EstadoJuego.memorial_formado(escena, &"inicio") and EstadoJuego.memorial_activo_en(escena)
			and EstadoJuego.memorial_activo["id"] == m.id, "memorial: queda formado y es el punto de reaparición")
	await _cerrar_panel()
	_comprobar(not interfaz.panel_abierto() and jugador.con_control() and not jugador.invulnerable_guion
			and not interfaz.menu_bloqueado, "memorial: A cierra el panel y vuelve el control")

	# --- CA9: el muerto sigue muerto pasados 10 s ---------------------------------------------------------------
	# (Se mata ahora: formar, en la demo, acaba de reiniciar a todos.)
	muerto.morir_ya()
	var t_muerte := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_muerte < 10500:
		await _esperar(0.25)
	_comprobar(muerto.estado == Enemigo.Estado.MUERTO,
			"memorial: un esqueleto muerto sigue muerto pasados 10 s (sin rearme)", Enemigo.Estado.keys()[muerto.estado])

	# --- CA10: descansar reinicia a todos, menos al jefe, y borra los proyectiles -------------------------------
	var jefe := esq[1]
	jefe.jefe = true
	# Sigilo: alerta a los vivos y gira a uno; revividos tienen que volver desprevenidos y a su mirada inicial.
	for e: Enemigo in esq:
		if e.esta_vivo() and e.sigilo:
			e.alertar(Vigilancia.GOLPE)
	jefe.morir_ya()
	var a_medias := esq[2]
	a_medias.mirada += 1.5
	a_medias.modelo.rotation.y = a_medias.mirada
	a_medias.morir_ya()
	var lejos := esq[3] if esq.size() > 3 else null
	var casa_lejos := Vector3.ZERO
	if lejos:
		casa_lejos = lejos._casa
		lejos.global_position = casa_lejos + Vector3(1.0, 0, 0.5)
		lejos.vida = 1
	var flecha := Node3D.new()
	flecha.add_to_group(&"proyectiles")
	get_parent().add_child(flecha)
	await _esperar(0.3)  # «a_medias» aún se está desmoronando
	await _mirar_a(m.global_position)
	_vigilar_ritual()
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar_panel(10.0)
	_comprobar(not _fases.has(&"respetos") and not _fases.has(&"hurgar") and _fases.has(&"arrodillarse")
			and _fases.has(&"negro"), "memorial: descansar no repite respetos ni hurgar", str(_fases))
	if _fases.has(&"negro") and _fases.has(&"subida"):
		_comprobar(_cerca(_fases[&"subida"] - _fases[&"negro"], 1.0), "memorial: descansar, 1,0 s en negro", str(_fases))
	await _cerrar_panel()
	await _esperar(0.5)  # que una corrutina de muerte anulada no lo hunda después
	for e: Enemigo in [muerto, a_medias]:
		_comprobar(e.esta_vivo() and e.vida == e.vida_maxima and e.modelo.visible and e.modelo.position.y > -0.05
				and e.collision_layer == Capas.ENEMIGOS and _plano(e.global_position, e._casa) < 0.3,
				"memorial: descansar devuelve a %s a su puesto con la vida llena" % e.name,
				"%s vida %d y %.2f" % [Enemigo.Estado.keys()[e.estado], e.vida, e.modelo.position.y])
		if e.sigilo:
			_comprobar(e.esta_desprevenido() and e.brillo_ojos() < 0.5
					and absf(angle_difference(e.modelo.rotation.y, e.vigilancia.mirada_inicial())) < 0.05,
					"memorial: %s revive desprevenido, con los ojos bajos y mirando como al empezar" % e.name,
					"desprevenido %s, ojos %.2f, giro %.2f" % [e.esta_desprevenido(), e.brillo_ojos(),
						angle_difference(e.modelo.rotation.y, e.vigilancia.mirada_inicial())])
	if lejos:
		_comprobar(lejos.vida == lejos.vida_maxima and _plano(lejos.global_position, casa_lejos) < 0.3,
				"memorial: al vivo lejos de casa lo devuelve a su puesto con la vida llena")
	_comprobar(jefe.estado == Enemigo.Estado.MUERTO, "memorial: el jefe no se reinicia")
	_comprobar(not is_instance_valid(flecha) or flecha.is_queued_for_deletion(), "memorial: se borran los proyectiles")

	# --- CA11: morir reinicia y reaparece junto al memorial --------------------------------------------------------
	jefe.jefe = false
	a_medias.morir_ya()
	await _esperar(0.2)
	_colocar(Vector3(0, 0, 15.5))
	var reapariciones := [0]
	jugador.reaparecio.connect(func(_r: bool) -> void: reapariciones[0] += 1)
	jugador._morir()
	var t := 0.0
	while reapariciones[0] == 0 and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.6)
	var rp := m.punto_reaparicion()
	_comprobar(_plano(jugador.global_position, rp.origin) < 0.2, "memorial: al morir reaparece junto al memorial",
			"%.2f m" % _plano(jugador.global_position, rp.origin))
	var frente := jugador._frente()
	_comprobar(frente.dot(m.global_basis.z) > 0.9, "memorial: reaparece mirando lejos del túmulo")
	_comprobar(a_medias.esta_vivo() and jefe.esta_vivo(), "memorial: morir reinicia a los enemigos")
	_comprobar(tr(&"esperanza_rayo") in interfaz.mensajes().narrativo_visible(),
			"memorial: al revivir en un memorial sale «Siempre queda un rayo de esperanza»", interfaz.mensajes().narrativo_visible())

	# --- CA17: con túnica y bastón ---------------------------------------------------------------------------------
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	await _esperar(0.3)
	jugador.vida = 1
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())
	jugador.orientar(m.global_position - jugador.global_position)  # reaparece de espaldas: media vuelta
	jugador.modelo.rotation.y = jugador.mirada
	await _esperar(0.2)
	_vigilar_ritual()
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar_panel(10.0)
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS and jugador.vida == jugador.vida_max(),
			"memorial: con túnica y bastón, guarda el bastón y cura")
	await _cerrar_panel()
	_terminar()


## Anota cuándo empieza cada fase del ritual y la opacidad máxima del negro (en paralelo).
func _vigilar_ritual() -> void:
	_fases = {}
	_t_ritual = 0.0
	_negro_max = 0.0
	var vigilar := func() -> void:
		while _t_ritual < 20.0:
			await get_tree().process_frame
			_t_ritual += get_process_delta_time()
			if m.fase != &"" and not _fases.has(m.fase):
				_fases[m.fase] = _t_ritual
			_negro_max = maxf(_negro_max, interfaz._negro.color.a)
			if m.fase == &"panel":
				return
	vigilar.call()


func _esperar_panel(limite: float) -> void:
	var t := 0.0
	while not interfaz.panel_abierto() and t < limite:
		await _esperar(0.05)
		t += 0.05
	await get_tree().process_frame  # que el vigilante del ritual apunte la fase «panel» (se abre en ese mismo fotograma)
	_comprobar(interfaz.panel_abierto(), "memorial: el ritual termina con el panel", "fase %s" % m.fase)


func _cerrar_panel() -> void:
	await _esperar(0.9)  # el panel no se cierra antes de 0,8 s
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.3)


func _cerca(a: float, b: float) -> bool:
	return absf(a - b) <= 1.0 / 24.0 + 0.04


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
