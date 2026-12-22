extends "res://pruebas/piloto/piloto.gd"
## El vado del tramo 5 (tarea t5-vado): nadie dispara antes de la línea; después, los dos magos por turnos; caer al agua
## rescata sin daño y da un respiro; se cruza saltando y devolviendo bolas; se pasa sin matar a nadie; su fuego hiere al
## del escudo; el del escudo no cruza y, al agua, se desmorona; y al morir el caballero todos vuelven.

var nivel: NivelTutorial
var vado: EncuentroVado
var _reloj := 0.0
var _bolas: Array[BolaFuego] = []
var _lanzadores: Array[EsqueletoMago] = []
var _instantes: PackedFloat32Array = []


func limite_s() -> float:
	return 240.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(45, 80))


func _physics_process(delta: float) -> void:
	_reloj += delta


func _d() -> Vector2:
	return Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)


func _mundo(p: Vector2, y := INF) -> Vector3:
	var w := p + _d()
	return Vector3(w.x, nivel.altura_pisable(w) if y == INF else y, w.y)


## Sobre lo alto de una piedra del vado.
func _piedra(p: Vector2) -> Vector3:
	return _mundo(p, MapaDescenso.ALTURA_VADO + 0.05)


func _local(n: Node3D) -> Vector3:
	return n.global_position - MapaDescenso.DESPLAZAMIENTO


func _sanar() -> void:
	jugador.vida = jugador.vida_max()
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())


## En una pantalla 16:9 (sin ventana, el visor del juego es cuadrado y no vale para esto).
func _en_pantalla(p: Vector3) -> bool:
	var v := jugador.camara.global_transform.affine_inverse() * p
	return absf(v.x) <= jugador.camara.size * 8.0 / 9.0 and absf(v.y) <= jugador.camara.size * 0.5


func _lejos() -> bool:
	return jugador.camara._bloqueos.has(&"vado")


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	vado = nivel.descenso.vado
	for m in vado.magos:
		m.bola_lanzada.connect(func(b: BolaFuego) -> void:
			_bolas.append(b)
			_lanzadores.append(m)
			_instantes.append(_reloj))
	await _esperar(0.5)
	_puestos()
	await _linea_y_turnos()
	await _al_agua()
	await _devolver()
	await _cruzar_y_pasar()
	await _fuego_amigo()
	await _escudo_al_agua()
	await _morir_y_volver()
	_terminar()


func _puestos() -> void:
	var todos: Array[Enemigo] = [vado.magos[0], vado.magos[1], vado.escudo]
	var puestos: Array[Vector2] = [MapaDescenso.VADO_MAGOS[0], MapaDescenso.VADO_MAGOS[1], MapaDescenso.VADO_ESCUDO]
	for i in 3:
		var p := _local(todos[i])
		_comprobar(Vector2(p.x, p.z).distance_to(puestos[i]) < 0.3 and absf(p.y - MapaDescenso.ALTURA_VADO) < 0.2
				and todos[i].zona == &"t5_vado" and not todos[i].sigilo and sorteo_de_escena.get(todos[i], false),
				"t5_vado: %s en su puesto, en la zona, sin sigilo y con sorteo de esperanza" % todos[i].name,
				"%s, %s" % [p, todos[i].zona])
	_comprobar(vado.magos[0].vida == 2 and vado.magos[1].vida == 2 and vado.escudo.vida == 3, "t5_vado: vidas 2, 2 y 3")


func _linea_y_turnos() -> void:
	jugador._t_gracia = 999.0
	_colocar(_mundo(Vector2(45, 76.8)))
	await _esperar(4.0)
	_comprobar(_bolas.is_empty() and not vado.en_marcha() and not _lejos(), "t5_vado: antes de la línea nadie dispara",
			"%d bolas" % _bolas.size())
	var t0 := _reloj
	_colocar(_mundo(Vector2(45.5, 75)))
	await _esperar(10.0)
	_comprobar(vado.en_marcha() and _lejos(), "t5_vado: pasada la línea, combate y cámara de lejos")
	_comprobar(_instantes.size() >= 4 and absf(_instantes[0] - t0 - 1.5) < 0.3,
			"t5_vado: la primera bola sale a 1,0 s + el conjuro", "%s, línea en %.2f" % [_instantes, t0])
	if _instantes.size() >= 4:
		var media := (_instantes[_instantes.size() - 1] - _instantes[0]) / (_instantes.size() - 1)
		var alternan := true
		for i in range(1, _lanzadores.size()):
			alternan = alternan and _lanzadores[i] != _lanzadores[i - 1]
		_comprobar(absf(media - 2.6) < 0.15 and alternan, "t5_vado: una bola cada 2,6 s, alternándose",
				"%.2f s" % media)
	await _foto("turnos")
	for m in vado.magos:
		_comprobar(_en_pantalla(m.global_position) and _en_pantalla(m.global_position + Vector3.UP * 0.9),
				"t5_vado: desde la orilla sur se ve a %s" % m.name, str(jugador.camara.global_transform.affine_inverse() * m.global_position))
	for x: float in [40.8, 49.8]:  # de punta a punta de la línea, el caballero no se sale de la pantalla
		_colocar(_mundo(Vector2(x, 75.8)))
		await _esperar(1.5)
		_comprobar(_en_pantalla(jugador.global_position) and _en_pantalla(jugador.global_position + Vector3.UP * 0.9),
				"t5_vado: en la orilla (x %.1f) el caballero sigue en pantalla" % x,
				str(jugador.camara.global_transform.affine_inverse() * jugador.global_position))


## Caer al agua: a la orilla, sin daño, sin que le puedan herir por el camino y con 1,5 s de respiro.
func _al_agua() -> void:
	jugador._t_gracia = 0.0
	_sanar()
	for b in get_tree().get_nodes_in_group(&"proyectiles"):
		b.queue_free()
	var vida := jugador.vida
	var vuelta := [-1.0]
	var al_volver := func(_revivido: bool) -> void: vuelta[0] = _reloj
	jugador.reaparecio.connect(al_volver)
	jugador.global_position = _mundo(Vector2(48.5, 68), 2.6)
	jugador.velocity = Vector3.ZERO
	var t := 0.0
	while t < 2.0 and jugador.estado != Jugador.Estado.BLOQUEADO:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var golpe := Golpe.new(jugador.global_position + Vector3(0, 0, -1), 1.0, 2)
	_comprobar(jugador.recibir_golpe(golpe) == Golpe.ESQUIVADO, "t5_vado: durante el rescate no se le puede herir")
	t = 0.0
	while t < 3.0 and vuelta[0] < 0.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	jugador._t_gracia = 999.0
	var antes := _bolas.size()
	var p := _local(jugador)
	_comprobar(vuelta[0] >= 0.0 and jugador.vida == vida and p.y > 2.5 and (p.z > 72.0 or p.z < 64.5),
			"t5_vado: caer al agua devuelve a la orilla sin daño", "en %s, vida %d→%d" % [p, vida, jugador.vida])
	while _bolas.size() == antes and _reloj - vuelta[0] < 6.0:
		await get_tree().physics_frame
	# 1,5 s de respiro y el conjuro (0,5 s).
	_comprobar(_bolas.size() > antes and absf(_reloj - vuelta[0] - 2.0) < 0.3, "t5_vado: tras el rescate, 1,5 s sin conjurar",
			"%.2f s" % (_reloj - vuelta[0]))
	jugador.reaparecio.disconnect(al_volver)


## Desde la segunda piedra, parry a una bola: vuelve y mata al mago fijado.
func _devolver() -> void:
	var piedra := Vector2(46.4, 68.4)
	var muerto := false
	for intento in 4:
		for b in get_tree().get_nodes_in_group(&"proyectiles"):
			b.queue_free()
		_colocar(_piedra(piedra))
		if intento == 0 and _capturas != "":
			jugador._t_gracia = 999.0
			await _esperar(1.5)
			await _foto("piedra")
		_sanar()
		jugador._t_gracia = 0.0
		var antes := _bolas.size()
		var t := 0.0
		while t < 6.0 and _bolas.size() == antes:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		if _bolas.size() == antes:
			break
		var b := _bolas[-1]
		var mago := _lanzadores[-1]
		jugador.fijado = mago
		t = 0.0
		while t < 4.0 and is_instance_valid(b) and (b.global_position - jugador.global_position).slide(Vector3.UP).length() > 1.0:
			jugador.orientar(mago.global_position - jugador.global_position)
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		Input.action_press(&"defender")
		t = 0.0
		while t < 3.0 and mago.esta_vivo():
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		Input.action_release(&"defender")
		jugador.fijado = null
		if not mago.esta_vivo():
			muerto = true
			break
	_comprobar(muerto, "t5_vado: la bola devuelta desde una piedra mata a quien la tiró")
	await _esperar(0.5)
	_comprobar(vado.director.vivos() == 1, "t5_vado: queda un mago")
	jugador._t_gracia = 999.0
	_instantes.clear()
	await _esperar(8.5)
	if _instantes.size() >= 3:
		var media := (_instantes[_instantes.size() - 1] - _instantes[0]) / (_instantes.size() - 1)
		_comprobar(absf(media - 2.6) < 0.15, "t5_vado: con un mago sigue siendo una bola cada 2,6 s", "%.2f s" % media)
	else:
		_comprobar(false, "t5_vado: con un mago sigue siendo una bola cada 2,6 s", str(_instantes))


## Por las tres piedras hasta la otra orilla y fuera del vado, sin tocar a nadie.
func _cruzar_y_pasar() -> void:
	vado.reiniciar_mundo()
	jugador._t_gracia = 999.0
	_colocar(_mundo(Vector2(45, 73.5)))
	await _esperar(0.4)
	for p: Vector2 in [Vector2(45, 70.8), Vector2(46.4, 68.4), Vector2(44.8, 66.1)]:
		await _saltar_a(_piedra(p), 1.9)
		await _esperar(0.15)
	await _saltar_a(_mundo(Vector2(44.5, 63.6)), 1.9)
	var p := _local(jugador)
	_comprobar(p.z < 64.5 and p.y > 2.6, "t5_vado: se cruza saltando por las piedras", str(p))
	await _foto("orilla_norte")
	for q: Vector2 in [Vector2(53, 61), Vector2(57, 58), Vector2(59, 56)]:
		await _ir_a(_mundo(q), 0.4, 6.0)
	await _esperar(1.0)
	var antes := _bolas.size()
	await _esperar(5.0)
	_comprobar(jugador.zona_en(jugador.global_position) != &"t5_vado" and _bolas.size() == antes and not vado.en_marcha() and not _lejos()
			and not jugador.camara.enfocando(),
			"t5_vado: fuera del vado dejan de disparar y la cámara vuelve",
			"en %s, %d bolas nuevas" % [_local(jugador), _bolas.size() - antes])
	# Por el camino sus propias bolas pueden quemar a los suyos; el caballero no tiene que matar a nadie para pasar.
	_comprobar(jugador.esta_vivo() and _local(jugador).z < 58.0, "t5_vado: se llega al zarzal corriendo, sin atacar",
			str(_local(jugador)))


## El del escudo, sujeto en mitad de la línea del único mago que queda: el turno no se salta y la bola le quema.
func _fuego_amigo() -> void:
	vado.reiniciar_mundo()
	vado.magos[1].morir_ya()
	vado.escudo.set_physics_process(false)
	var sitio := Vector2(52, 62)
	vado.escudo.global_position = _mundo((MapaDescenso.VADO_MAGOS[0] + sitio) * 0.5, MapaDescenso.ALTURA_VADO)
	vado.escudo.reset_physics_interpolation()
	jugador._t_gracia = 999.0
	_colocar(_mundo(sitio))
	var t := 0.0
	while t < 6.0 and vado.escudo.vida == 3:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(vado.escudo.vida == 1, "t5_vado: la bola de su mago quita 2 al del escudo cuando está en medio",
			"vida %d tras %.1f s" % [vado.escudo.vida, t])
	vado.escudo.set_physics_process(true)


## No cruza; y, empujado al agua, se desmorona y deja su llamita en la orilla.
func _escudo_al_agua() -> void:
	vado.reiniciar_mundo()
	jugador._t_gracia = 999.0
	_colocar(_mundo(Vector2(45.5, 72.8)))
	var minimo := INF
	var sur := 0.0
	var t := 0.0
	while t < 6.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		minimo = minf(minimo, _local(vado.escudo).y)
		sur = maxf(sur, _local(vado.escudo).z)
	_comprobar(vado.escudo.esta_vivo() and minimo > 2.6 and sur < 65.0, "t5_vado: el del escudo se acerca y no cruza",
			"y mínima %.2f, z máxima %.2f" % [minimo, sur])
	vado.escudo.suelta_esperanza = true  # el piloto lo apaga al empezar
	EstadoJuego.muertes_sin_esperanza = 100
	await _esperar(0.3)  # que anote el suelo de la orilla, como en el juego
	vado.escudo.global_position = _mundo(Vector2(48.5, 67), 2.6)
	vado.escudo.reset_physics_interpolation()
	await _esperar(3.0)
	_comprobar(not vado.escudo.esta_vivo(), "t5_vado: al agua, se desmorona", "y %.2f" % _local(vado.escudo).y)
	var llamas := vado.get_children().filter(func(n: Node) -> bool: return n is LlamaEsperanza)
	var donde := _local(llamas[0] as Node3D) if not llamas.is_empty() else Vector3.ZERO
	_comprobar(llamas.size() == 1 and donde.y > 2.6 and nivel.suelo_seguro(donde + MapaDescenso.DESPLAZAMIENTO)
			and MapaDescenso.transitable(Vector2(donde.x, donde.z)) >= 0.0,
			"t5_vado: y su llamita queda en la orilla", "%d en %s" % [llamas.size(), donde])


func _morir_y_volver() -> void:
	vado.magos[0].morir_ya()
	_colocar(_mundo(Vector2(45.5, 74)))
	await _esperar(0.5)
	jugador._t_gracia = 0.0
	jugador.vida = 0
	jugador.call(&"_morir")
	await _esperar(6.0)
	var bien := vado.escudo.esta_vivo() and vado.magos[0].esta_vivo() and vado.magos[1].esta_vivo()
	_comprobar(bien and vado.escudo.vida == 3 and _local(vado.escudo).distance_to(Vector3(46, 2.8, 62)) < 0.5,
			"t5_vado: tras morir el caballero, los tres vuelven a su puesto")
	_comprobar(not vado.en_marcha() and not _lejos(), "t5_vado: y el combate espera a que se cruce la línea")
