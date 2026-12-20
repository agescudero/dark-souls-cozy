extends "res://pruebas/piloto/piloto.gd"
## Santuario, ⑬ la galería de los arqueros (tarea t2-arqueros, CA9 y CA10). Con el caballero invulnerable:
##   - desde la terraza (donde nadie dispara) se entra por el extremo norte: A1–A3 se reagrupan en una línea sin tirar;
##   - con el caballero lejos de la línea, turnos: un disparo cada 2,0 s en total, rotando; si se acerca (< 9 m), salvas;
##   - al acercarse a la línea, G3 (con escudo) se alza unos metros detrás del caballero;
##   - al morir, todo vuelve a su sitio (arqueros, G3) y se repite; G2 espera en (78,5, 27,2) mirando al norte;
##   - si un esqueleto tapa la línea, ese arquero espera; en cuanto se aparta, tira;
##   - al caer el último arquero, `grupo_derrotado` y se acaban los tiros; se llega al balcón D3.

var nivel: NivelTutorial
var arqueros: TramoRuinasArqueros
var director: DirectorDisparos
var _tiros: Array = []  ## [segundos, nombre, cuánto mira al caballero (coseno)]
var _derrotado := false
var _t0 := 0.0


func limite_s() -> float:
	return 170.0


func inicio() -> Vector3:
	return _mundo(Vector2(87, 12))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, MapaRuinas.altura(p) + 0.3, w.y)


func _mundo3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x + MapaRuinas.DESPLAZAMIENTO.x, y, p.y + MapaRuinas.DESPLAZAMIENTO.z)


func _local(p: Vector3) -> Vector2:
	return Vector2(p.x - MapaRuinas.DESPLAZAMIENTO.x, p.z - MapaRuinas.DESPLAZAMIENTO.z)


func _ahora() -> float:
	return Time.get_ticks_msec() / 1000.0 - _t0


func _al_tirar(a: Arquero) -> void:
	var mira := a.frente_visual().dot(a.vector_al_objetivo().normalized())
	_tiros.append([_ahora(), String(a.name), mira])


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	arqueros = nivel.santuario.arqueros
	director = arqueros.director
	_t0 = Time.get_ticks_msec() / 1000.0
	director.tiro_soltado.connect(_al_tirar)
	director.grupo_derrotado.connect(func() -> void: _derrotado = true)
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(82, 51.7)))  # activa CP4 (a donde se reaparece al morir)
	await _esperar(0.6)
	# El guion se salta el umbral (z = 47,5), que es lo que alza a la emboscada: la alza él.
	for e: Enemigo in [arqueros.a1, arqueros.a2, arqueros.a3, arqueros.g2]:
		e.alzarse()
	await arqueros.g2.alzado
	_colocar(_mundo(Vector2(87, 12)))
	await _esperar(0.6)
	var g2 := arqueros.g2
	_comprobar(not g2.con_escudo and _local(g2.global_position).distance_to(Vector2(78.5, 27.2)) < 0.1
			and g2.frente_visual().z < -0.9, "t2_galeria: G2, sin escudo, espera en (78,5, 27,2) mirando al norte")

	# --- La terraza: nadie dispara ---
	await _esperar(3.0)
	_comprobar(not director.activo and _tiros.is_empty(), "t2_galeria: en la terraza no dispara nadie")

	_comprobar(is_equal_approx(arqueros.g1.correa, arqueros.correa), "t2_galeria: fuera de la galería, G1 conserva su correa")
	# --- Entrar por el extremo norte: los arqueros se reagrupan en una línea y, hasta llegar, no tiran ---
	_colocar(_mundo(Vector2(78.5, 15.5)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(78.7, 20.5)), 0.3, 6.0)
	await _esperar(0.3)
	_comprobar(not director.activo and not arqueros.agrupados and arqueros._agrupando,
			"t2_galeria: al entrar, los arqueros echan a andar hacia su línea y el director espera")
	var guionizados := 0
	for a: Arquero in [arqueros.a1, arqueros.a2, arqueros.a3]:
		if a.estado == Enemigo.Estado.GUION:
			guionizados += 1
	_comprobar(guionizados >= 1 and arqueros.a3.estado == Enemigo.Estado.GUION, "t2_galeria: los arqueros marchan guionizados hacia la línea (A3, el más lejano, aún en camino)", "%d" % guionizados)
	_comprobar(is_equal_approx(arqueros.g1.correa, 0.0), "t2_galeria: con el caballero en la galería, G1 (al otro lado del muro) deja de perseguirle")
	await _foto("t2_galeria_marcha")
	var t := 0.0
	while not arqueros.agrupados and t < 9.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(arqueros.agrupados and _tiros.is_empty(), "t2_galeria: se agrupan sin haber tirado", "%.1f s, %d tiros" % [t, _tiros.size()])
	await _esperar(0.8)
	var en_linea := true
	var detalle := ""
	for i in 3:
		var a: Arquero = [arqueros.a1, arqueros.a2, arqueros.a3][i]
		detalle += " %s:%s/%d/%.2f" % [a.name, _local(a.global_position), a.estado, a.frente_visual().z]
		en_linea = en_linea and _local(a.global_position).distance_to(MapaRuinas.GALERIA_LINEA[i]) < 0.15 \
				and a.estado != Enemigo.Estado.GUION and a.frente_visual().z < -0.9
	_comprobar(en_linea, "t2_galeria: A1–A3 quedan en línea, de lado a lado del pasillo y de cara al norte", detalle)
	await _esperar(0.3)
	_comprobar(director.activo and director.modo == DirectorDisparos.Modo.TURNOS,
			"t2_galeria: con el caballero lejos de la línea, el director tira por turnos")
	_comprobar(arqueros.zoom_activo and jugador.camara.zoom_bloqueado(), "t2_galeria: con arqueros vivos, la cámara queda abierta del todo también en la galería")
	await _foto("t2_galeria_entrada")

	# --- Turnos, uno cada 2 s en total ---
	arqueros.g3_alzado = true  # (G3 se prueba después)
	g2.set_physics_process(false)  # quieto y fuera de las líneas de tiro (no pelea en esta parte)
	g2.global_position = _mundo3(Vector2(78.5, 19.0), g2.global_position.y)
	_colocar(_mundo(Vector2(78.7, 20.5)))
	_tiros.clear()
	await _esperar(11.0)
	var n := _tiros.size()
	_comprobar(n >= 4 and n <= 6, "t2_galeria: un disparo cada 2 s en total (≈ 5 en 11 s)", "%d tiros" % n)
	var ok := n >= 2
	var nombres := {}
	var mira_ok := true
	for i in n:
		nombres[_tiros[i][1]] = true
		mira_ok = mira_ok and float(_tiros[i][2]) > 0.8
		if i > 0:
			var dt: float = float(_tiros[i][0]) - float(_tiros[i - 1][0])
			ok = ok and dt > 1.6 and dt < 2.5
	_comprobar(ok, "t2_galeria: entre un tiro y el siguiente pasan ≈ 2,0 s", "%s" % [_tiros])
	_comprobar(nombres.size() >= 2 and _tiros[0][1] != _tiros[1][1], "t2_galeria: rotan entre los arqueros", "%s" % [nombres.keys()])
	_comprobar(mira_ok, "t2_galeria: quien tira se gira hacia el caballero")
	await _foto("t2_galeria_turnos")

	# --- El caballero se acerca a la línea: pasan a salvas ---
	_colocar(_mundo(Vector2(78.7, 29.0)))
	_tiros.clear()
	await _esperar(1.5)
	_comprobar(director.modo == DirectorDisparos.Modo.SALVA, "t2_galeria: al acercarse a menos de 9 m de la línea, el director pasa a salvas")
	await _esperar(7.0)
	var salva_ok := _tiros.size() >= 6
	if _tiros.size() >= 3:
		salva_ok = salva_ok and float(_tiros[2][0]) - float(_tiros[0][0]) < 0.6 and _tiros[0][1] != _tiros[1][1]
	_comprobar(salva_ok, "t2_galeria: en salvas tiran los tres casi a la vez, cada 3 s", "%s" % [_tiros])
	await _foto("t2_galeria_acoso")
	_colocar(_mundo(Vector2(78.7, 20.5)))
	await _esperar(1.5)
	_comprobar(director.modo == DirectorDisparos.Modo.TURNOS, "t2_galeria: al alejarse, vuelven los turnos")

	# --- G3 se alza detrás del caballero ---
	arqueros.g3_alzado = false
	var g3 := arqueros.g3
	_comprobar(g3.esta_dormido() and g3.con_escudo, "t2_galeria: antes de acercarse, G3 (con escudo) duerme bajo tierra")
	_colocar(_mundo(Vector2(78.7, 24.0)))  # a 12 m de la línea: aún no (se alza a 9 m)
	await _esperar(0.5)
	_comprobar(g3.esta_dormido() and not arqueros.g3_alzado, "t2_galeria: a 12 m de la línea, G3 sigue bajo tierra")
	_colocar(_mundo(Vector2(78.7, 27.2)))
	await _esperar(0.3)
	var pg3 := _local(g3.global_position)
	_comprobar(arqueros.g3_alzado and pg3.distance_to(Vector2(78.75, 21.2)) < 0.3 and pg3.y < _local(jugador.global_position).y - 4.0,
			"t2_galeria: al acercarse a la línea, G3 se alza a unos metros detrás del caballero", "%s" % pg3)
	await _esperar(3.5)
	_comprobar(not g3.esta_dormido() and g3.esta_vivo(), "t2_galeria: G3 termina de alzarse y va a por el caballero",
			"estado %d" % g3.estado)
	await _foto("t2_galeria_g3")

	# --- Muerte: todo vuelve a su sitio ---
	var reapariciones := [0]
	jugador.reaparecio.connect(func(_r: bool) -> void: reapariciones[0] += 1)
	jugador._morir()
	t = 0.0
	while reapariciones[0] == 0 and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(1.0)
	var en_puestos := true
	var detalle_p := ""
	for i in 3:
		var a: Arquero = [arqueros.a1, arqueros.a2, arqueros.a3][i]
		detalle_p += " %s:%s/%d" % [a.name, _local(a.global_position), a.estado]
		en_puestos = en_puestos and _local(a.global_position).distance_to(MapaRuinas.PUESTOS_ARQUEROS[i]) < 0.15 and a.estado == Enemigo.Estado.DORMIDO
	_comprobar(en_puestos and not arqueros.agrupados and not director.activo,
			"t2_galeria: al morir, los arqueros vuelven a sus puestos, dormidos bajo tierra, y se pausa el director", "%d%s agrupados %s, director %s, caballero %s" % [reapariciones[0], detalle_p, arqueros.agrupados, director.activo, _local(jugador.global_position)])
	_comprobar(g3.esta_dormido() and not arqueros.g3_alzado, "t2_galeria: y G3 vuelve bajo tierra, para alzarse otra vez")
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(78.5, 15.5)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(78.7, 20.5)), 0.3, 6.0)
	t = 0.0
	while not arqueros.agrupados and t < 9.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(arqueros.agrupados, "t2_galeria: al volver a entrar, se reagrupan de nuevo", "%.1f s" % t)
	arqueros.g3_alzado = true  # (ya se probó)
	# Teletransportado a la línea sin pasar por el umbral, G2 sigue bajo tierra: se le alza a mano.
	if g2.esta_dormido():
		g2.alzarse()
		await g2.alzado
	await _esperar(1.5)

	# --- Un esqueleto tapa la línea ---
	arqueros.a2.morir_ya()
	arqueros.a3.morir_ya()
	await _esperar(2.5)
	_comprobar(not _derrotado and director.vivos() == 1, "t2_galeria: queda A1 vivo")
	var llama := arqueros.get_node_or_null("LlamitaA2") as LlamaEsperanza
	_comprobar(llama != null and llama.valor == 1 and arqueros.get_node_or_null("LlamitaA3") == null,
			"t2_galeria: al caer A2 suelta una llamita de esperanza (A3, nada)")
	var a1 := arqueros.a1
	var medio := (a1.global_position + jugador.global_position) * 0.5
	g2.global_position = Vector3(medio.x, a1.global_position.y, medio.z)
	g2.set_physics_process(false)  # tras el reinicio G2 se alza y va a por el caballero: aquí se queda donde tapa
	await _esperar(0.4)
	var antes := _tiros.size()
	await _esperar(5.0)
	_comprobar(_tiros.size() == antes, "t2_galeria: con un esqueleto tapando la línea, el arquero espera", "%d tiros" % (_tiros.size() - antes))
	g2.set_physics_process(true)
	g2.global_position = _mundo3(Vector2(76.8, 28.0), a1.global_position.y)
	await _esperar(3.0)
	_comprobar(_tiros.size() > antes, "t2_galeria: al apartarse el esqueleto, tira")

	# --- Último arquero ---
	a1.morir_ya()
	await _esperar(0.3)
	_comprobar(_derrotado and not director.activo, "t2_galeria: al caer el último arquero, grupo_derrotado y el director se para")
	_comprobar(not arqueros.zoom_activo and not jugador.camara.zoom_bloqueado(), "t2_galeria: y la cámara se libera")
	var tras := _tiros.size()
	await _esperar(4.0)
	_comprobar(_tiros.size() == tras, "t2_galeria: ya no hay tiros")

	# --- El balcón D3 ---
	_colocar(_mundo(Vector2(78.8, 33.0)))
	await _ir_a(_mundo(Vector2(78.8, 42.2)), 0.4, 6.0)
	var forma: StringName = MapaRuinas.forma_en(_local(jugador.global_position))[0]
	_comprobar(forma == &"d3", "t2_galeria: se llega al balcón D3", "forma %s en %s" % [forma, _local(jugador.global_position)])
	await _foto("t2_galeria_balcon")
	_terminar()
