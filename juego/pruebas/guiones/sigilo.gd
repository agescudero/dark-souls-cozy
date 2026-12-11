extends "res://pruebas/piloto/piloto.gd"
## Sigilo (tarea sigilo), sobre todo en la cripta: enemigos desprevenidos, detección por vista (cono y columnas) y por
## oído, golpe furtivo (doble de daño), alerta de grupo por zona, vuelta a la calma y vistazos del vigía.
## Con --capturas, fotos de la cripta con los tres zooms (arte/previews/sigilo/).

const PASILLO_CRIPTA := Vector3(-2.8, 0, 7.9)  ## pasillo lateral: no es de ninguna zona
const BOCA_CRIPTA := Vector3(-4.2, 0, 7.9)  ## aún en el pasillo, a 0,2 m de la cripta
const PASILLO_RUINAS := Vector3(0, 0, 8.0)  ## pasillo inicio → ruinas
const ANDAR := 0.4  ## inclinación del stick para andar (= vel_caminar: sin ruido)

var _q: Esqueleto  ## el quieto, de espaldas a la entrada
var _v: Esqueleto  ## el vigía
var _alertas: Array[Dictionary] = []  ## {e, motivo, f (fotograma de física)}
var _furtivos: Array[Enemigo] = []
var _sonidos: Array[StringName] = []


func inicio() -> Vector3:
	return PASILLO_CRIPTA


func guion() -> void:
	Controles.forzado = true
	_q = get_parent().get_node(^"Cripta/Quieto") as Esqueleto
	_v = get_parent().get_node(^"Cripta/Vigia") as Esqueleto
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		e.alertado.connect(func(m: StringName) -> void: _alertas.append({&"e": e, &"motivo": m, &"f": Engine.get_physics_frames()}))
		e.golpe_furtivo.connect(func() -> void: _furtivos.append(e))
	Sonidos.reproducido.connect(func(ev: StringName) -> void: _sonidos.append(ev))
	await _esperar(0.3)
	await _fotos()
	_al_empezar()
	await _pasillos()
	await _vistazos()
	await _por_la_espalda()
	await _calma()
	await _columna()
	await _apartar_vigia()
	await _vista_de_frente()
	await _ruido()
	await _caida_y_bola()
	_terminar()


# --- CA1 -----------------------------------------------------------------------------------

func _al_empezar() -> void:
	var todos := 0
	var desprevenidos := 0
	var ojos_bien := 0
	var con_ojos := 0
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		todos += 1
		desprevenidos += 1 if e.esta_desprevenido() else 0
		if e.brillo_ojos() >= 0.0:
			con_ojos += 1
			ojos_bien += 1 if absf(e.brillo_ojos() - Vigilancia.BRILLO_DESPREVENIDO) < 0.02 else 0
	_comprobar(todos >= 13 and desprevenidos == todos, "sigilo: al empezar, todos los esqueletos de la demo están desprevenidos",
			"%d de %d" % [desprevenidos, todos])
	_comprobar(con_ojos > 0 and ojos_bien == con_ojos, "sigilo: desprevenidos, con los ojos al 25 %",
			"%d de %d" % [ojos_bien, con_ojos])


# --- CA9 -----------------------------------------------------------------------------------

func _pasillos() -> void:
	for sitio: Vector3 in [PASILLO_CRIPTA, BOCA_CRIPTA, PASILLO_RUINAS]:
		_colocar(sitio)
		_alertas.clear()
		# Trotando (hace ruido) de un lado a otro del pasillo, sin salir de él (hacia ±X se entraría en la cripta).
		var ejes := [Vector3.FORWARD, Vector3.BACK, Vector3.FORWARD] if sitio != PASILLO_RUINAS else [Vector3.LEFT, Vector3.RIGHT, Vector3.LEFT]
		for dir: Vector3 in ejes:
			_mover(dir)
			await _esperar(0.25)
		_mover(Vector3.ZERO)
		await _esperar(0.3)
		_comprobar(_alertas.is_empty() and jugador.zona_en(jugador.global_position) == &"",
				"sigilo: trotando en el pasillo (%.1f, %.1f) no se alerta nadie" % [sitio.x, sitio.z],
				"%d alertas, zona «%s»" % [_alertas.size(), jugador.zona_en(jugador.global_position)])


# --- CA8 -----------------------------------------------------------------------------------

func _vistazos() -> void:
	_colocar(PASILLO_CRIPTA)
	_sonidos.clear()
	var cambios: Array[Dictionary] = []  ## {fase, t}
	var antes := _v.vigilancia.fase_vistazos()
	var t := 0.0
	var en_base: Array[float] = []
	var en_alterna: Array[float] = []
	while t < 13.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var f := _v.vigilancia.fase_vistazos()
		if f != antes:
			cambios.append({&"fase": f, &"t": t, &"avisos": _sonidos.count(&"esqueleto_vigia")})
			antes = f
		var desde_cambio := t - (cambios[-1][&"t"] as float if not cambios.is_empty() else 0.0)
		if desde_cambio > 0.4 and f == ConductaVistazos.Fase.BASE:
			en_base.append(rad_to_deg(angle_difference(_v.modelo.rotation.y, _v.vigilancia.mirada_inicial())))
		if desde_cambio > 0.4 and f == ConductaVistazos.Fase.ALTERNA:
			en_alterna.append(rad_to_deg(angle_difference(_v.modelo.rotation.y, _v.vigilancia.mirada_alterna())))
	var dur := {}  ## fase → duración medida (de un cambio al siguiente)
	for i in range(cambios.size() - 1):
		dur[cambios[i][&"fase"]] = (cambios[i + 1][&"t"] as float) - (cambios[i][&"t"] as float)
	var texto := "base %.2f, aviso %.2f, alterna %.2f" % [dur.get(ConductaVistazos.Fase.BASE, -1.0),
			dur.get(ConductaVistazos.Fase.AVISO, -1.0), dur.get(ConductaVistazos.Fase.ALTERNA, -1.0)]
	print("sigilo: vistazos: ", texto)
	_comprobar(absf(dur.get(ConductaVistazos.Fase.BASE, -1.0) - 4.0) <= 0.1, "sigilo: el vigía mira 4,0 s a la base", texto)
	_comprobar(absf(dur.get(ConductaVistazos.Fase.AVISO, -1.0) - 0.6) <= 0.1, "sigilo: avisa 0,6 s antes de girarse", texto)
	_comprobar(absf(dur.get(ConductaVistazos.Fase.ALTERNA, -1.0) - 2.5) <= 0.1, "sigilo: mira 2,5 s a la entrada", texto)
	# El crujido suena al empezar cada aviso y en ningún otro cambio.
	var bien := true
	var previos := 0
	for c: Dictionary in cambios:
		var nuevos: int = c[&"avisos"] - previos
		previos = c[&"avisos"]
		bien = bien and nuevos == (1 if c[&"fase"] == ConductaVistazos.Fase.AVISO else 0)
	_comprobar(bien and previos >= 1, "sigilo: suena «esqueleto_vigia» solo al empezar el aviso", "%d crujidos" % previos)
	_comprobar(not en_base.is_empty() and _max_abs(en_base) <= 5.0, "sigilo: en la base mira a su orientación inicial",
			"desvío máx. %.1f°" % _max_abs(en_base))
	_comprobar(not en_alterna.is_empty() and _max_abs(en_alterna) <= 5.0, "sigilo: en la alterna mira a la entrada (45°)",
			"desvío máx. %.1f°" % _max_abs(en_alterna))


# --- CA2, CA3, CA4, CA15 --------------------------------------------------------------------

func _por_la_espalda() -> void:
	_colocar(BOCA_CRIPTA)
	await _esperar_fase(ConductaVistazos.Fase.BASE)  # el vigía acaba de girarse hacia el rincón
	var espalda := _q.global_position - _q.frente_visual() * 0.5  # pegado (los cuerpos no dejan pasar de 0,5 m)
	await _andar_a(espalda)
	await _esperar(0.4)
	var d := ((_q.global_position - jugador.global_position) * Vector3(1, 0, 1)).length()
	_comprobar(d <= 0.6 and _q.esta_desprevenido() and _v.esta_desprevenido(),
			"sigilo: andando hasta tocarle la espalda (≤ 0,6 m), ni el quieto ni el vigía se enteran",
			"a %.2f m; quieto %s, vigía %s" % [d, _q.esta_desprevenido(), _v.esta_desprevenido()])
	_alertas.clear()
	_sonidos.clear()
	_furtivos.clear()
	var f0 := Engine.get_physics_frames()
	# Retroceso: cuánto se aleja del caballero (en la dirección del golpe) en los 0,4 s que siguen al impacto.
	var golpe_dir := ((_q.global_position - jugador.global_position) * Vector3(1, 0, 1)).normalized()
	var retroceso := [0.0]
	var halo := [false]
	var medir := func() -> void:
		var desde := Vector3.INF
		var t_tras := 0.0
		while is_instance_valid(_q) and t_tras < 0.4:
			await get_tree().physics_frame
			if _furtivos.is_empty():
				continue
			if desde == Vector3.INF:
				desde = _q.global_position
				halo[0] = get_parent().find_children("HaloCritico", "Node3D", true, false).size() > 0
			t_tras += get_physics_process_delta_time()
			retroceso[0] = maxf(retroceso[0], (_q.global_position - desde).dot(golpe_dir))
	medir.call()
	var fotografiar := func() -> void:  # con --capturas: el halo abierto, en plena parada de impacto
		while _furtivos.is_empty() and is_instance_valid(_q):
			await get_tree().process_frame
		for i in 4:
			await get_tree().process_frame
		await _foto("golpe_furtivo")
	fotografiar.call()
	await _atacar_hacia(_q.global_position, 1)
	var t := 0.0
	while t < 1.5 and _furtivos.is_empty():  # hasta el impacto del tajo
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.45)  # y lo que tarda en alertarse su grupo
	_comprobar(halo[0], "sigilo: el golpe furtivo saca el halo de crítico")
	_comprobar(retroceso[0] >= 0.45 and retroceso[0] <= 0.65, "sigilo: el golpe furtivo le hace retroceder una posición (0,5 m)",
			"%.2f m" % retroceso[0])
	print("sigilo: el tajo impactó %.2f s después de pulsar" % ((Engine.get_physics_frames() - f0) / 60.0 - 0.45))
	var alerta_q := _alerta_de(_q)
	var alerta_v := _alerta_de(_v)
	_comprobar(_q.vida == 1 and _furtivos == [_q as Enemigo], "sigilo: el golpe furtivo quita 2 (queda con 1) y lo avisa",
			"vida %d, furtivos %d" % [_q.vida, _furtivos.size()])
	_comprobar(not alerta_q.is_empty() and alerta_q[&"motivo"] == Vigilancia.GOLPE, "sigilo: el golpe lo alerta",
			str(alerta_q.get(&"motivo", "nada")))
	var retraso := ((alerta_v.get(&"f", 0) as int) - (alerta_q.get(&"f", 0) as int)) / float(Engine.physics_ticks_per_second)
	_comprobar(not alerta_v.is_empty() and alerta_v[&"motivo"] == Vigilancia.GRUPO and retraso >= 0.25 and retraso <= 0.5,
			"sigilo: el vigía se alerta por su grupo entre 0,25 y 0,5 s después",
			"%s a %.2f s" % [alerta_v.get(&"motivo", "nada"), retraso])
	var de_fuera := 0
	for a: Dictionary in _alertas:
		de_fuera += 0 if (a[&"e"] as Enemigo).zona == &"cripta" else 1
	_comprobar(de_fuera == 0, "sigilo: nadie de otra zona se alerta", "%d de fuera" % de_fuera)
	_comprobar(_sonidos.count(&"esqueleto_alerta") == 1 and _sonidos.count(&"golpe_furtivo") == 1,
			"sigilo: suenan el golpe furtivo y una sola alerta por grupo",
			"alerta %d, furtivo %d" % [_sonidos.count(&"esqueleto_alerta"), _sonidos.count(&"golpe_furtivo")])
	var signos := 0
	for e: Esqueleto in [_q, _v]:
		signos += e.find_children("Exclamacion*", "Label3D", false, false).size()
	_comprobar(signos == 2, "sigilo: sale el «!» sobre los dos", "%d" % signos)
	_comprobar(_q.brillo_ojos() > 0.9 and _v.brillo_ojos() > 0.9, "sigilo: alertados, los ojos se encienden",
			"%.2f / %.2f" % [_q.brillo_ojos(), _v.brillo_ojos()])
	# Alertado, el siguiente golpe (por la espalda) ya no es furtivo.
	var vida := _v.vida
	var g := Golpe.new(_v.global_position - _v.frente_visual(), 1.0, 1)
	g.atacante = jugador
	_v.recibir_golpe(g)
	_comprobar(_v.vida == vida - 1 and _furtivos.size() == 1, "sigilo: alertado, un golpe por la espalda quita 1",
			"vida %d → %d" % [vida, _v.vida])
	await _esperar(1.2)
	signos = 0
	for e: Esqueleto in [_q, _v]:
		signos += e.find_children("Exclamacion*", "Label3D", false, false).size()
	_comprobar(signos == 0, "sigilo: el «!» se va solo", "%d quedan" % signos)


# --- CA10 ----------------------------------------------------------------------------------

func _calma() -> void:
	await _ir_a(PASILLO_CRIPTA, 0.2, 4.0)
	var calmos := await _esperar_calma([_q, _v], 12.0)
	await _esperar(1.5)
	var giro_q := absf(rad_to_deg(angle_difference(_q.modelo.rotation.y, _q.vigilancia.mirada_inicial())))
	var en_casa := _q.global_position.distance_to(_q._casa) < 0.35 and _v.global_position.distance_to(_v._casa) < 0.35
	_comprobar(calmos and en_casa, "sigilo: fuera de la cripta, los dos vuelven a su puesto y se calman",
			"calmos %s, en casa %s" % [calmos, en_casa])
	_comprobar(giro_q <= 5.0, "sigilo: el quieto vuelve a mirar hacia donde miraba (±5°)", "%.1f°" % giro_q)
	_comprobar(absf(_q.brillo_ojos() - Vigilancia.BRILLO_DESPREVENIDO) < 0.02, "sigilo: calmado, ojos al 25 %",
			"%.2f" % _q.brillo_ojos())
	var fase := _v.vigilancia.fase_vistazos()
	var cambia := false
	var t := 0.0
	while t < 5.0 and not cambia:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		cambia = _v.vigilancia.fase_vistazos() != fase
	_comprobar(cambia, "sigilo: el vigía retoma sus vistazos")


# --- CA7 -----------------------------------------------------------------------------------

func _columna() -> void:
	await _esperar_fase(ConductaVistazos.Fase.ALTERNA)
	await _esperar(0.2)
	var ojo := _v.global_position
	var col := Vector3(-7.6, 0, 5.6)  # centro de columna_cripta_1
	var hacia := (col - ojo).normalized()
	_alertas.clear()
	_colocar(ojo + hacia * 4.5)  # justo detrás de la columna, dentro del cono
	await _esperar(0.5)
	_comprobar(_v.esta_desprevenido() and _alertas.is_empty(), "sigilo: tras la columna, el vigía no le ve",
			"%d alertas" % _alertas.size())
	var a := _v.vigilancia.mirada_alterna() + deg_to_rad(5.0)
	_colocar(ojo + Vector3(sin(a), 0, cos(a)) * 4.5)  # un paso al lado: a la vista
	await _esperar(0.3)
	var alerta := _alerta_de(_v)
	_comprobar(not alerta.is_empty() and alerta[&"motivo"] == Vigilancia.VISTA, "sigilo: al salir de detrás, le ve",
			str(alerta.get(&"motivo", "nada")))
	await _ir_a(PASILLO_CRIPTA, 0.2, 5.0)
	await _esperar_calma([_q, _v], 12.0)


func _apartar_vigia() -> void:
	_apartar(_v)  # desde aquí, solo el quieto (el vigía vería lo que se prueba con el quieto)
	await _esperar(0.1)


# --- CA6 -----------------------------------------------------------------------------------

func _vista_de_frente() -> void:
	var p := _q.global_position
	var base := _q.vigilancia.mirada_inicial()
	_alertas.clear()
	var a61 := base - deg_to_rad(61.0)
	_colocar(p + Vector3(sin(a61), 0, cos(a61)) * 1.5)
	await _esperar(0.5)
	_comprobar(_q.esta_desprevenido(), "sigilo: a 61° de su frente (y quieto), no le ve")
	var a59 := base - deg_to_rad(59.0)
	_colocar(p + Vector3(sin(a59), 0, cos(a59)) * 1.5)
	await _esperar(0.2)
	var alerta := _alerta_de(_q)
	_comprobar(not alerta.is_empty() and alerta[&"motivo"] == Vigilancia.VISTA, "sigilo: a 59°, le ve",
			str(alerta.get(&"motivo", "nada")))
	await _ir_a(PASILLO_CRIPTA, 0.2, 5.0)
	await _esperar_calma([_q], 12.0)
	# De frente, andando hacia él desde la pared del fondo (4 m): se alerta en cuanto entra en su vista.
	_alertas.clear()
	_colocar(p + Vector3(sin(base), 0, cos(base)) * 4.0)
	await _esperar(0.2)
	alerta = _alerta_de(_q)
	_comprobar(not alerta.is_empty() and alerta[&"motivo"] == Vigilancia.VISTA, "sigilo: de frente a 4 m, le ve",
			str(alerta.get(&"motivo", "nada")))
	await _ir_a(PASILLO_CRIPTA, 0.2, 5.0)
	await _esperar_calma([_q], 12.0)


# --- CA5 -----------------------------------------------------------------------------------

func _ruido() -> void:
	# Ruido del caballero según lo que hace (Jugador.ruido_radio)
	_colocar(PASILLO_RUINAS)
	await _esperar(0.2)
	_mover(Vector3.LEFT * ANDAR)
	await _esperar(0.5)
	var andar := jugador.ruido_radio()
	_mover(Vector3.LEFT)
	await _esperar(0.4)
	var trotar := jugador.ruido_radio()
	_mover(Vector3.RIGHT)
	Input.action_press(&"rodar")  # mantener: correr
	await _esperar(0.6)
	var correr := jugador.ruido_radio()
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	await _esperar(0.6)
	_mover(Vector3.LEFT)
	await _esperar(0.05)
	Input.action_press(&"rodar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"rodar")
	await _esperar(0.25)
	var rodar := jugador.ruido_radio() if jugador.estado == Jugador.Estado.RODAR else -1
	_mover(Vector3.ZERO)
	await _esperar(1.0)
	Input.action_press(&"defender")
	_mover(Vector3.RIGHT)
	await _esperar(0.5)
	var guardia := jugador.ruido_radio()
	Input.action_release(&"defender")
	_mover(Vector3.ZERO)
	await _esperar(0.4)
	Input.action_press(&"saltar")
	await _esperar(0.15)
	Input.action_release(&"saltar")
	var aire := -1
	var aterrizar := -1
	var t := 0.0
	var estuvo_en_el_aire := false
	while t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not jugador.is_on_floor():
			estuvo_en_el_aire = true
			aire = jugador.ruido_radio()
		elif estuvo_en_el_aire:
			aterrizar = jugador.ruido_radio()
			break
	var texto := "andar %d, guardia %d, trotar %d, rodar %d, correr %d, en el aire %d, aterrizar %d" % [andar, guardia,
			trotar, rodar, correr, aire, aterrizar]
	print("sigilo: ruido: ", texto)
	_comprobar(andar == 0 and guardia == 0 and trotar == 8 and rodar == 8 and correr == 12 and aire == 0 and aterrizar == 8,
			"sigilo: ruido del caballero: andar y guardia 0, trotar, rodar y aterrizar 8, correr 12", texto)
	await _esperar(0.5)
	# Trotando hacia el quieto por detrás (fuera de su cono): se alerta al entrar en 4,25 m, no antes.
	var p := _q.global_position
	var a100 := _q.vigilancia.mirada_inicial() - deg_to_rad(100.0)  # a 100° de su frente, hacia el norte: fuera del cono
	var lejos := p + Vector3(sin(a100), 0, cos(a100)) * 5.6
	_colocar(lejos)
	await _esperar(0.3)
	_alertas.clear()
	var a_que := -1.0
	var a_5 := false
	t = 0.0
	while t < 3.0 and _alertas.is_empty():
		_mover((p - jugador.global_position) * Vector3(1, 0, 1))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var d := ((p - jugador.global_position) * Vector3(1, 0, 1)).length()
		if not _alertas.is_empty():
			a_que = d
		elif d < 5.0:
			a_5 = true  # pasó de 5 m sin alertarle
	_mover(Vector3.ZERO)
	var alerta := _alerta_de(_q)
	_comprobar(a_5 and not alerta.is_empty() and alerta[&"motivo"] == Vigilancia.RUIDO and a_que >= 4.0 and a_que <= 4.3,
			"sigilo: trotando por detrás, le oye a 4,25 m y no a 5", "%s a %.2f m" % [alerta.get(&"motivo", "nada"), a_que])
	await _ir_a(PASILLO_CRIPTA, 0.2, 5.0)
	await _esperar_calma([_q], 12.0)
	# Corriendo, a 5,5 m (más allá de lo que se oye trotando), le oye.
	_colocar(lejos)
	await _esperar(0.3)
	_alertas.clear()
	_mover((p - jugador.global_position) * Vector3(1, 0, 1))
	Input.action_press(&"rodar")
	t = 0.0
	a_que = -1.0
	while t < 2.0 and _alertas.is_empty():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not _alertas.is_empty():
			a_que = ((p - jugador.global_position) * Vector3(1, 0, 1)).length()
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	alerta = _alerta_de(_q)
	_comprobar(not alerta.is_empty() and alerta[&"motivo"] == Vigilancia.RUIDO and a_que > 4.6,
			"sigilo: corriendo, le oye desde más lejos que trotando", "%s a %.2f m" % [alerta.get(&"motivo", "nada"), a_que])
	await _ir_a(PASILLO_CRIPTA, 0.2, 5.0)
	await _esperar_calma([_q], 12.0)


# --- CA11 ----------------------------------------------------------------------------------

func _caida_y_bola() -> void:
	var raiz := get_parent()
	_apartar(raiz.get_node(^"Esqueleto3") as Enemigo)  # al otro lado del foso: verían lo que pasa
	_apartar(raiz.get_node(^"Arquero") as Enemigo)
	var e1 := raiz.get_node(^"Esqueleto") as Esqueleto
	var e2 := raiz.get_node(^"Esqueleto2") as Esqueleto
	e2.rearmarse = true  # desde mecanica-memorial no se rearman solos; aquí se prueba cómo vuelven si se rearman
	_colocar(PASILLO_RUINAS)  # fuera de toda zona: nadie le detecta
	await _esperar(0.2)
	# El ataque en caída (su golpe real: Jugador._golpe_espada con CAIDA_DANO) a un desprevenido: 4, lo mata.
	_alertas.clear()
	_furtivos.clear()
	e2.recibir_golpe(jugador._golpe_espada(2.0, Jugador.CAIDA_DANO))
	await _esperar(0.5)
	_comprobar(e2.vida == 3 - 2 * Jugador.CAIDA_DANO and e2.estado == Enemigo.Estado.MUERTO and _furtivos == [e2 as Enemigo],
			"sigilo: el ataque en caída furtivo hace 4 (lo mata)", "vida %d" % e2.vida)
	var a1 := _alerta_de(e1)
	_comprobar(not a1.is_empty() and a1[&"motivo"] == Vigilancia.GRUPO, "sigilo: y alerta a su grupo igualmente",
			str(a1.get(&"motivo", "nada")))
	await _esperar_calma([e1], 12.0)
	await _esperar(e2.t_rearmarse + 2.0)
	_comprobar(e2.esta_vivo() and e2.esta_desprevenido(), "sigilo: rearmado sin nadie alerta en su zona, vuelve desprevenido",
			"%s, desprevenido %s" % [Enemigo.Estado.keys()[e2.estado], e2.esta_desprevenido()])
	# La explosión de una bola del caballero se oye (radio 8): contra el suelo a 3 m de e2, sin alcanzar a nadie.
	_alertas.clear()
	var junto := e2.global_position + Vector3(-1.0, 0, 2.8)
	var b := BolaFuego.new()
	raiz.add_child(b)
	b.lanzar(junto + Vector3.UP * 0.6, Vector3.DOWN, null, junto + Vector3.UP * 0.6, NAN, jugador)
	await _esperar(0.3)
	var a2 := _alerta_de(e2)
	_comprobar(not a2.is_empty() and a2[&"motivo"] == Vigilancia.RUIDO and e2.vida == 3,
			"sigilo: la explosión de la bola alerta por ruido a quien está a menos de 4,25 m",
			"%s, vida %d" % [a2.get(&"motivo", "nada"), e2.vida])
	await _esperar_calma([e1, e2], 12.0)
	# La bola furtiva: 2 → 4 (mata a uno de 3).
	_furtivos.clear()
	var detras := e1.global_position - e1.frente_visual() * 1.2 + Vector3.UP * 0.45
	b = BolaFuego.new()
	raiz.add_child(b)
	b.lanzar(detras, e1.global_position + Vector3.UP * 0.45 - detras, null, detras, NAN, jugador)
	await _esperar(0.5)
	_comprobar(e1.vida == 3 - 2 * BolaFuego.DANO and _furtivos.has(e1), "sigilo: la bola de fuego furtiva hace 4",
			"vida %d" % e1.vida)


# --- Fotos (CA14) --------------------------------------------------------------------------

func _fotos() -> void:
	if _capturas == "":
		return
	# Desde la boca del pasillo y pegado a la espalda del quieto mientras el vigía mira al rincón (sin que le detecten:
	# las comprobaciones de después necesitan a todos desprevenidos).
	var cam := jugador.camara
	for nombre: String in ["boca", "espalda"]:
		if nombre == "boca":
			_colocar(BOCA_CRIPTA)
		else:
			await _esperar_fase(ConductaVistazos.Fase.VUELTA)
			_colocar(_q.global_position - _q.frente_visual() * 0.55)
		for nivel: CamaraIso.Zoom in [CamaraIso.Zoom.NORMAL, CamaraIso.Zoom.CERCA, CamaraIso.Zoom.LEJOS]:
			cam.nivel = nivel
			await _esperar(0.8)
			await _foto("cripta_%s_%s" % [nombre, CamaraIso.Zoom.keys()[nivel].to_lower()])
		cam.nivel = CamaraIso.Zoom.NORMAL
		_colocar(PASILLO_CRIPTA)
	await _esperar(1.0)


# --- Utilidades ----------------------------------------------------------------------------

## Anda (sin ruido) hasta «p».
func _andar_a(p: Vector3, limite := 6.0) -> void:
	var t := 0.0
	while t < limite:
		var d := (p - jugador.global_position) * Vector3(1, 0, 1)
		if d.length() < 0.06:
			break
		_mover(d.normalized() * minf(ANDAR, maxf(d.length() * 1.5, 0.1)))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


## Espera a que el vigía ENTRE en esa fase.
func _esperar_fase(fase: ConductaVistazos.Fase, limite := 12.0) -> void:
	var t := 0.0
	while t < limite and _v.vigilancia.fase_vistazos() == fase:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	while t < limite and _v.vigilancia.fase_vistazos() != fase:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


## Espera a que todos los de la lista estén desprevenidos otra vez. Devuelve si lo consiguieron a tiempo.
func _esperar_calma(lista: Array, limite: float) -> bool:
	var t := 0.0
	while t < limite:
		var todos := true
		for e: Enemigo in lista:
			todos = todos and e.esta_desprevenido()
		if todos:
			return true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return false


## La primera alerta anotada de ese enemigo ({} si ninguna).
func _alerta_de(e: Enemigo) -> Dictionary:
	for a: Dictionary in _alertas:
		if a[&"e"] == e:
			return a
	return {}


func _max_abs(lista: Array[float]) -> float:
	var m := 0.0
	for x in lista:
		m = maxf(m, absf(x))
	return m
