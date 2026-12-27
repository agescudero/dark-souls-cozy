extends "res://pruebas/piloto/piloto.gd"
## Base de los guiones t5_muro_*: el muro de escudos del tramo 5 (tarea t5-muro-escudos). Coordenadas locales del tramo.
## Para medir lo que cuesta cada solución sin que el piloto tenga que sobrevivir, «_sin_morir» repone la vida perdida y
## la cuenta en «rombos».

var nivel: NivelTutorial
var muro: MuroEscudos
var rombos := 0  ## perdidos (y repuestos) desde que se activó «_sin_morir»
var _sin_morir := false


func limite_s() -> float:
	return 300.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _en(Vector2(60, 35))


func _en(p: Vector2, y := INF) -> Vector3:
	return Vector3(p.x + MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.altura(p) if y == INF else y, p.y + MapaDescenso.DESPLAZAMIENTO.z)


func _local(q: Vector3) -> Vector2:
	return Vector2(q.x - MapaDescenso.DESPLAZAMIENTO.x, q.z - MapaDescenso.DESPLAZAMIENTO.z)


## Todo lo demás del tutorial, fuera; el muro, en marcha. El «Continuará…», apagado.
func _preparar() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	muro = nivel.descenso.muro
	await _esperar(0.3)


func _physics_process(_delta: float) -> void:
	if _sin_morir and jugador.esta_vivo() and jugador.vida < jugador.vida_max():
		rombos += jugador.vida_max() - jugador.vida
		jugador.vida = jugador.vida_max()


## Túnica y bastón, o coraza, espada y escudo (dándoselos, que en el tutorial hay que haberlos obtenido).
func _equipar(mago: bool) -> void:
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar_atuendo(&"hechicero" if mago else &"caballero")


## Entra en el rellano y deja el muro activado.
func _activar(z := 30.0) -> void:
	_colocar(_en(Vector2(57.5, 32.4)))  # al lado del tronco, que corta el paso por el centro
	await _esperar(0.3)
	await _ir_a(_en(Vector2(57.5, 31.8)), 0.15, 2.0)  # cruza la línea
	_colocar(_en(Vector2(60, z)))  # y ya pasado el tronco


func _esperar_estado(estado: FormacionMuro.Estado, limite: float) -> bool:
	var t := 0.0
	while t < limite and muro.reglas.estado != estado:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return muro.reglas.estado == estado


func _mas_cercano() -> Enemigo:
	var mejor: Enemigo = null
	var d := INF
	for e: Enemigo in muro._todos():
		if e is EsqueletoMago:  # arriba: se le busca aposta (t5_muro_senda)
			continue
		if e.esta_vivo() and e.global_position.distance_to(jugador.global_position) < d:
			d = e.global_position.distance_to(jugador.global_position)
			mejor = e
	return mejor


## Ataca sin más hacia un punto, sin esperar a que acabe el golpe (para encadenar).
func _tajo(p: Vector3) -> void:
	var d := (p - jugador.global_position) * Vector3(1, 0, 1)
	_mover(d.normalized() * 0.2)
	await _pulsar(&"atacar")
	await _esperar(0.22)


## Espera a que pase la salva que viene (o a que no haya arqueros que las tiren).
func _tras_la_salva() -> void:
	var antes := muro.director.salvas
	var t := 0.0
	while t < 3.5 and muro.director.activo and muro.director.salvas == antes:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(1.7)  # la salva: 0,45 s de desfase, 0,6 s de tensar y el vuelo


## Corre hacia el enemigo y le da la estocada en carrera.
func _estocada(e: Enemigo) -> void:
	if muro.director.activo and muro.director.modo == DirectorDisparos.Modo.SALVA:
		await _tras_la_salva()
	Input.action_press(&"rodar")
	var t := 0.0
	var corriendo := 0.0
	while t < 3.0 and e.esta_vivo():
		var d := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
		_mover(d.normalized())
		if jugador.carrera.corriendo:
			corriendo += get_physics_process_delta_time()
		if d.length() < 1.6 and corriendo > 0.35:
			break
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _pulsar(&"atacar")
	Input.action_release(&"rodar")
	await _rematar(e)


## Tras la estocada: se le sigue (desde el fotograma 16 el movimiento la corta) y tajos mientras no vuelva a cubrirse.
func _rematar(e: Enemigo) -> void:
	await _esperar(0.3)
	var t := 0.0
	while t < 1.6 and e.esta_vivo() and jugador.esta_vivo():
		var d := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
		if d.length() > 1.0:
			_mover(d.normalized())
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		else:
			_mover(d.normalized() * 0.2)
			await _pulsar(&"atacar")
			await _esperar(0.12)
			t += 0.15
	_mover(Vector3.ZERO)


func escudos_vivos_en_guardia() -> int:
	return muro.escudos.filter(func(e: Esqueleto) -> bool:
		return e.esta_vivo() and e.estado != Enemigo.Estado.ATURDIDO and e.estado != Enemigo.Estado.HERIDO).size()


## Con espada: acaba con los que queden. A un escudo se le rodea a la carrera (en guardia gira despacio) y se le pega por
## la espalda. El piloto no esquiva ni bloquea: primero se deja pegar (no sale gratis) y luego remata sin que le alcancen,
## para que el resultado no dependa de la suerte. Si es fácil o difícil se juzga jugando.
func _vencer_con_espada(limite := 90.0) -> bool:
	var espera := 0.0
	while rombos == 0 and espera < 8.0 and _mas_cercano():
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()
	jugador._t_gracia = 9999.0
	var fin := Engine.get_physics_frames() + int(limite * Engine.physics_ticks_per_second)
	while _mas_cercano() and jugador.esta_vivo() and Engine.get_physics_frames() < fin:
		var e := _mas_cercano()
		var d := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
		var cubierto := e is Esqueleto and e.cubre(jugador.global_position, 100.0)
		# Con los tres en guardia no se les puede rodear (el tope de la línea): primero se abre hueco con la estocada.
		if cubierto and escudos_vivos_en_guardia() == 3 and muro.reglas.estado != FormacionMuro.Estado.ROTO:
			await _estocada(e)
		elif d.length() > 1.1:
			_mover(d.normalized())
			await get_tree().physics_frame
		elif cubierto:
			_mover(d.normalized().rotated(Vector3.UP, PI / 2.0))
			await get_tree().physics_frame
		else:
			await _tajo(e.global_position)
	_mover(Vector3.ZERO)
	jugador._t_gracia = 0.0
	return _mas_cercano() == null
