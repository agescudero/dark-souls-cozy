extends "res://pruebas/piloto/piloto.gd"
## Tutorial: cajas con oro y contador de oro (tarea mas-mejoras-tutorial, CA7, CA8 y CA9).
##   - En el campamento hay 4 cajas con oro. Rota una (2 golpes), salen 2 monedas.
##   - No se recogen antes de 0,4 s, aunque el caballero esté encima; después, al pisarlas, el oro sube en 2 y
##     desaparecen. Las de otra caja, sin pisarlas, siguen ahí pasados 10 s.
##   - El contador de oro está oculto al empezar; al recoger aparece subiendo desde abajo, en espejo del de esperanza,
##     y se esconde ~3 s después del último cambio. Con el menú de equipo abierto se ve siempre.
##   - Al morir y reaparecer, el oro se conserva (las monedas del suelo sin recoger se borran con el reinicio del mundo). «Reiniciar» lo pone a 0: lo prueba
##     prueba_estado_juego (recargar la escena aquí añadiría el cierre brusco del renderizado ficticio, ver LEEME).

var nivel: NivelTutorial
var interfaz: Interfaz
var _reapariciones := 0


func inicio() -> Vector3:
	return _en(Vector2(9.85, 33.25))  # junto a la caja 1


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	nivel.inicio.omitir()  # de pie y armado
	await _esperar(0.2)
	_colocar(inicio())  # omitir() lo deja en ①
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	EstadoJuego.reiniciar_partida()
	await _esperar(0.4)
	var cajas := nivel.campamento.get_node(^"CajasOro").get_children()
	_comprobar(cajas.size() == 15, "tutorial_oro: hay 15 cajas con oro (8 en el campamento y 7 camino del carro)", "%d" % cajas.size())
	var todas_con_oro := true
	for c: Node in cajas:
		todas_con_oro = todas_con_oro and c is Destructible and (c as Destructible).oro == 2
	_comprobar(todas_con_oro, "tutorial_oro: cada caja suelta 2 monedas")
	var oro := interfaz.contador_oro()
	_comprobar(not oro.visible and oro.texto() == "", "tutorial_oro: al empezar, el contador de oro está oculto")
	await _romper_y_recoger(cajas[0] as Destructible, oro)
	await _contador(oro)
	await _sin_pisar(cajas[1] as Destructible)
	await _menu_equipo(oro)
	await _morir(oro)
	_terminar()


func _monedas() -> Array[MonedaOro]:
	var l: Array[MonedaOro] = []
	for n: Node in get_tree().get_nodes_in_group(&"monedas"):
		var m := n as MonedaOro
		if m and not m.esta_recogida():
			l.append(m)
	return l


## Rompe la caja a espadazos y espera a que desaparezca. Devuelve las monedas nuevas.
func _romper(caja: Destructible) -> Array[MonedaOro]:
	var antes := _monedas()
	var donde := caja.global_position
	var t := 0.0
	await _mirar_a(donde)
	while is_instance_valid(caja) and not caja.esta_roto() and t < 6.0:
		await _atacar_hacia(donde, 1)
		t += 0.3
	await get_tree().physics_frame
	var nuevas: Array[MonedaOro] = []
	for m in _monedas():
		if not m in antes:
			nuevas.append(m)
	return nuevas


func _romper_y_recoger(caja: Destructible, oro: ContadorOro) -> void:
	var nuevas := await _romper(caja)
	_comprobar(nuevas.size() == 2, "tutorial_oro: rota la caja, salen 2 monedas", "%d" % nuevas.size())
	if nuevas.size() < 2:
		return
	# Encima de una en cuanto sale: no se recoge en el aire ni antes de 0,4 s.
	_colocar(nuevas[0].global_position * Vector3(1, 0, 1) + Vector3.UP * jugador.global_position.y)
	# Quieto a un lado mientras saltan, para medir dónde caen sin recogerlas.
	await _esperar(0.2)
	_comprobar(EstadoJuego.oro == 0 and not nuevas[0].esta_recogida() and not nuevas[1].esta_recogida(),
			"tutorial_oro: las monedas no se recogen antes de 0,4 s (ni en el aire)")
	_colocar(caja_lejos(nuevas))
	await _esperar(0.6)
	var a_ras := true
	var en_suelo := true
	for m in nuevas:
		var p := m.global_position
		en_suelo = en_suelo and m.esta_en_suelo()
		a_ras = a_ras and absf(p.y - MapaTutorial.altura_pisable(Vector2(p.x, p.z))) < 0.1
	await _foto("monedas_en_el_suelo")
	_comprobar(en_suelo, "tutorial_oro: las monedas caen al suelo y se quedan quietas")
	_comprobar(a_ras, "tutorial_oro: las monedas quedan a ras del suelo")
	# Pisarlas (si caen juntas, la primera pisada recoge las dos).
	for m in nuevas:
		if is_instance_valid(m) and not m.esta_recogida():
			await _ir_a(m.global_position, 0.2, 3.0)
			await _esperar(0.2)
	_comprobar(EstadoJuego.oro == 2, "tutorial_oro: al pisarlas, el oro sube en 2", "%d" % EstadoJuego.oro)
	await get_tree().process_frame
	_comprobar(_monedas().is_empty(), "tutorial_oro: y desaparecen")


## Un punto a 2 m de las monedas, del lado contrario (para no pisarlas mientras caen).
func caja_lejos(monedas: Array[MonedaOro]) -> Vector3:
	var c := Vector3.ZERO
	for m in monedas:
		c += m.global_position / monedas.size()
	var fuera := (jugador.global_position - c) * Vector3(1, 0, 1)
	fuera = fuera.normalized() if fuera.length() > 0.05 else Vector3.LEFT
	return Vector3(c.x, jugador.global_position.y, c.z) + fuera * 2.0


func _contador(oro: ContadorOro) -> void:
	_comprobar(oro.visible and oro.texto() == "2", "tutorial_oro: al recoger, el contador enseña el oro", oro.texto())
	var esp := interfaz.contador_esperanza()
	var tam := get_viewport().get_visible_rect().size
	var c_oro := oro.centro_icono()
	var c_esp := esp.centro_icono()
	_comprobar(absf(c_oro.x - c_esp.x) < 1.0 and absf((tam.y - c_oro.y) - c_esp.y) < 1.0,
			"tutorial_oro: el contador de oro está abajo a la derecha, en espejo del de esperanza",
			"oro %s · esperanza %s" % [c_oro, c_esp])
	_comprobar(oro.bajada() < 1.0, "tutorial_oro: el contador ha subido a su sitio", "%.1f px" % oro.bajada())
	await _foto("contador_de_oro")
	await _esperar(3.2)
	_comprobar(oro.texto() == "" or oro.bajada() > 10.0, "tutorial_oro: ~3 s después del último cambio se esconde",
			"%.1f px" % oro.bajada())
	await _esperar(0.5)
	_comprobar(not oro.visible, "tutorial_oro: y queda oculto")
	# Aparece subiendo desde abajo.
	EstadoJuego.sumar_oro(1)
	await get_tree().process_frame
	await get_tree().process_frame
	var b := oro.bajada()
	_comprobar(oro.visible and b > 5.0, "tutorial_oro: al cambiar, aparece desde abajo", "%.1f px" % b)
	await _esperar(0.5)
	_comprobar(oro.bajada() < 1.0 and oro.texto() == "3", "tutorial_oro: sube a su sitio con el total", oro.texto())
	await _esperar(3.8)


func _sin_pisar(caja: Destructible) -> void:
	_colocar(caja.global_position + Vector3(-1.2, 0, 0))
	await _esperar(0.2)
	var nuevas := await _romper(caja)
	_comprobar(nuevas.size() == 2, "tutorial_oro: la segunda caja también suelta 2", "%d" % nuevas.size())
	_colocar(caja.global_position + Vector3(-4.0, 0, 0) if not caja.esta_roto() else jugador.global_position + Vector3(-3, 0, 0))
	await _esperar(10.0)
	var siguen := 0
	for m in nuevas:
		siguen += 1 if is_instance_valid(m) and not m.esta_recogida() else 0
	_comprobar(siguen == 2, "tutorial_oro: sin pisarlas, siguen ahí pasados 10 s", "%d" % siguen)


func _menu_equipo(oro: ContadorOro) -> void:
	_comprobar(not oro.visible, "tutorial_oro: antes de abrir el menú, el contador está oculto")
	interfaz.abrir_equipo(true)
	await _esperar(0.6)
	await _foto("menu_equipo_con_oro")
	_comprobar(oro.texto() == "3" and oro.bajada() < 1.0, "tutorial_oro: con el menú de equipo abierto se ve el oro",
			oro.texto())
	await _esperar(4.0)
	_comprobar(oro.texto() == "3", "tutorial_oro: y se sigue viendo mientras está abierto")
	interfaz.abrir_equipo(false)
	await _esperar(0.6)
	_comprobar(not oro.visible, "tutorial_oro: al cerrar el menú se esconde")


func _morir(oro: ContadorOro) -> void:
	var monedas := _monedas().size()
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.5)
	_comprobar(_reapariciones > antes and EstadoJuego.oro == 3, "tutorial_oro: al morir y reaparecer, el oro se conserva",
			"%d" % EstadoJuego.oro)
	_comprobar(monedas == 0 or _monedas().is_empty(), "tutorial_oro: y las monedas del suelo sin recoger se borran con el reinicio del mundo", "%d de %d" % [_monedas().size(), monedas])
	_comprobar(not oro.visible, "tutorial_oro: morir no enseña el contador")
