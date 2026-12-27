extends "res://pruebas/piloto/piloto.gd"
## El campo de los troncos (tarea troncos-rodantes, tutorial 05 ⑥): el tronco (calle, caída, rotura), a quién quita qué,
## los turnos de los leñeros, las flechas y sus rocas, y cruzar sin reaccionar. Con --capturas, fotogramas de un salto
## (salto_*) para el GIF.

var nivel: NivelTutorial
var campo: TramoDescensoTroncos
var _golpes: Array = []  ## [quién, resultado] de cada tronco que golpea


func limite_s() -> float:
	return 300.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(11, 176))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) + 0.02, w.y)


func _local(n: Node3D) -> Vector3:
	return campo.to_local(n.global_position)


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	campo = nivel.descenso.troncos
	campo.child_entered_tree.connect(_al_entrar)
	await _esperar(0.8)
	_los_diez()
	await _no_empieza_fuera()
	# Las pruebas del tronco, con el encuentro parado y los enemigos quietos.
	campo.set_physics_process(false)
	for e: Enemigo in campo.enemigos():
		e.set_physics_process(false)
	await _el_tronco()
	await _al_caballero()
	await _a_un_esqueleto()
	for e: Enemigo in campo.enemigos():
		e.set_physics_process(true)
	campo.set_physics_process(true)
	ReinicioMundo.ejecutar(get_tree())
	await _turnos()
	await _cruzar_sin_reaccionar()
	await _flechas()
	await _patrulla()
	_terminar()


func _al_entrar(n: Node) -> void:
	var t := n as TroncoRodante
	if t:
		t.golpeo.connect(func(q: Personaje, r: StringName) -> void: _golpes.append([q, r]))


func _los_diez() -> void:
	var mal: Array[String] = []
	for e: Enemigo in campo.enemigos():
		if e.zona != &"t5_troncos" or not sorteo_de_escena.get(e, false) or e.esta_desprevenido() or e.vida_maxima != 3:
			mal.append("%s: zona %s, sortea %s" % [e.name, e.zona, sorteo_de_escena.get(e, false)])
	_comprobar(mal.is_empty() and campo.enemigos().size() == 10,
			"t5_troncos: diez en el campo, con 3 de vida, sorteando esperanza y sin sigilo (a la espalda, golpe normal)", "; ".join(mal))
	_comprobar(not campo.l1.con_escudo and not campo.l2.con_escudo and campo.arqueros.size() == 4
			and campo.escudos.size() == 4 and campo.escudos.all(func(e: Esqueleto) -> bool: return e.con_escudo and e.carril != null),
			"t5_troncos: dos leñeros sin escudo, cuatro arqueros y cuatro con escudo patrullando")


func _no_empieza_fuera() -> void:
	EstadoJuego.avance = &"ejercito"
	nivel.aplicar_avance()
	await _esperar(1.5)
	_comprobar(not campo.iniciado and jugador.vida == jugador.vida_max(),
			"t5_troncos: «Avanzar → El ejército» aparece fuera del combate", "local %s" % _local(jugador))
	jugador.equipar_atuendo(&"caballero")
	await _esperar(0.8)


func _el_tronco() -> void:
	_colocar(_mundo(Vector2(46, 129)))
	for z: float in [125.0, 120.0]:
		var t := campo._tronco(Vector2(MapaDescenso.X_CALLES, z))
		t.rodar()
		var roto := [false, 0.0]
		t.roto.connect(func() -> void:
			roto[0] = true
			roto[1] = t.position.x)
		var y0 := t.position.y
		var desvio := 0.0
		var peor_suelo := 0.0
		while not roto[0]:
			await get_tree().physics_frame
			if not is_instance_valid(t):
				break
			desvio = maxf(desvio, absf(t.position.z - z))
			if t.position.x > 41.0:  # ya ha caído
				peor_suelo = maxf(peor_suelo, absf(t.position.y - ReglasTronco.RADIO - MapaDescenso.altura(Vector2(t.position.x, z))))
		_comprobar(y0 > 9.0 and desvio < 0.01 and peor_suelo < 0.1 and roto[0] and absf(roto[1] - MapaDescenso.FIN_CALLE) < 0.2,
				"t5_troncos: el tronco de la calle %.0f sale de arriba, cae, sigue el suelo sin salirse y se rompe en x = 57" % z,
				"y0 %.2f, desvío %.2f, suelo %.2f, fin %.1f" % [y0, desvio, peor_suelo, roto[1]])


## Lanza un tronco contra el caballero parado en (46, 125) y hace «que» cuando le quedan «a» m. Devuelve la vida perdida.
func _contra_el_caballero(que: StringName, a: float) -> int:
	_colocar(_mundo(Vector2(46, 125)))
	jugador.vida = jugador.vida_max()
	jugador._t_gracia = 0.0
	await _mirar_a(_mundo(Vector2(40, 125)))
	if que == &"escudo":
		Input.action_press(&"defender")
	await _esperar(0.4)
	var vida := jugador.vida
	var t := campo._tronco(Vector2(MapaDescenso.X_CALLES, 125))
	t.rodar()
	var hecho := false
	var i := 0
	while is_instance_valid(t):
		await get_tree().physics_frame
		if not is_instance_valid(t):
			break
		var falta := _local(jugador).x - t.position.x
		if not hecho and falta < a:
			hecho = true
			if que == &"saltar":
				Input.action_press(&"saltar")
			elif que == &"rodar":
				_mover((_mundo(Vector2(40, 125)) - jugador.global_position).normalized())
				Input.action_press(&"rodar")
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_release(&"saltar")
			Input.action_release(&"rodar")
		if que == &"saltar" and absf(falta) < 4.0 and i % 2 == 0:
			await _foto("salto")
		i += 1
		if falta < -3.0:
			break
	_mover(Vector3.ZERO)
	Input.action_release(&"defender")
	await _esperar(0.6)
	return vida - jugador.vida


func _al_caballero() -> void:
	var parado := await _contra_el_caballero(&"nada", 0.0)
	_comprobar(parado == 1, "t5_troncos: parado en la calle, el tronco quita 1", "quita %d" % parado)
	var escudo := await _contra_el_caballero(&"escudo", 0.0)
	_comprobar(escudo == 1, "t5_troncos: con el escudo alzado quita 1 igual", "quita %d" % escudo)
	var salto := await _contra_el_caballero(&"saltar", 1.35)
	_comprobar(salto == 0, "t5_troncos: saltándolo no quita nada", "quita %d" % salto)
	var rodando := await _contra_el_caballero(&"rodar", 1.6)
	_comprobar(rodando == 0, "t5_troncos: rodando no quita nada", "quita %d" % rodando)


func _a_un_esqueleto() -> void:
	var e := campo.escudos[0]
	_colocar(_mundo(Vector2(46, 129)))
	e.global_position = _mundo(Vector2(46, 120))
	e.reset_physics_interpolation()
	e.mirada = -PI * 0.5  # de frente al tronco, con la guardia alzada
	e.modelo.rotation.y = e.mirada
	e.estado = Enemigo.Estado.ACECHO
	e.vida = 3
	await _esperar(0.2)
	var t := campo._tronco(Vector2(MapaDescenso.X_CALLES, 120))
	t.rodar()
	var espera := 0.0
	while e.estado != Enemigo.Estado.ATURDIDO and espera < 4.0:
		await get_tree().physics_frame
		espera += get_physics_process_delta_time()
	_comprobar(e.vida == 1 and e.estado == Enemigo.Estado.ATURDIDO,
			"t5_troncos: a un esqueleto con el escudo de frente le quita 2 y le rompe la guardia",
			"vida %d, %s" % [e.vida, Enemigo.Estado.keys()[e.estado]])
	await _esperar(1.7)
	var aun := e.estado == Enemigo.Estado.ATURDIDO
	await _esperar(0.7)
	_comprobar(aun and e.estado != Enemigo.Estado.ATURDIDO, "t5_troncos: la guardia rota dura 2 s", "a 1,7 s %s" % aun)
	e.estado = Enemigo.Estado.REPOSO


## Deja quietos (o en marcha) a los de la franja, para mirar otra cosa.
func _franja(quieta: bool) -> void:
	for e: Esqueleto in campo.escudos:
		e.set_physics_process(not quieta)


## Espera al siguiente tronco soltado y devuelve [segundos, calle].
func _siguiente_turno(limite := 8.0) -> Array:
	var n := campo.turnos.size()
	var t := 0.0
	while campo.turnos.size() == n and t < limite:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return [t, campo.turnos[-1] if campo.turnos.size() > n else -1]


func _turnos() -> void:
	jugador.invulnerable_guion = true
	_franja(true)
	_colocar(_mundo(Vector2(46, 125)))
	await _esperar(0.7)
	_comprobar(campo.iniciado and campo.preparados[0] != null and not campo.preparados[0].rodando and campo.l1.brillo_ojos() > 2.0,
			"t5_troncos: antes de soltarlo, el tronco está a la vista y el leñero enciende los ojos")
	var l := campo.l1
	_comprobar(l.anim.accion == &"empujar" and campo.armas[0].dejadas and campo.preparados[0] != null
			and absf(campo.preparados[0].position.x - l.position.x - 0.45) < 0.1,
			"t5_troncos: el leñero empuja sin armas, con las manos en el tronco", "%s" % l.anim.accion)
	var antes: float = (await _siguiente_turno())[0]
	var soltado := l.anim.fotograma()
	_comprobar(absf(soltado - 14.0) < 2.5, "t5_troncos: el tronco sale cuando el clip lo suelta", "fotograma %.1f" % soltado)
	await _esperar(0.7)
	_comprobar(l.anim.accion == &"" and not campo.armas[0].dejadas, "t5_troncos: después recupera la espada")
	_comprobar(antes < 1.0, "t5_troncos: parado en la calle 125, el primero sale enseguida", "%.2f s" % antes)
	# Cada leñero a su ritmo, estés donde estés.
	for donde: float in [125.0, 129.0]:
		_colocar(_mundo(Vector2(46, donde)))
		var salidas: Array = [[], []]
		var t := 0.0
		var n := campo.turnos.size()
		while t < 8.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			while campo.turnos.size() > n:
				salidas[campo.turnos[n]].append(t)
				n += 1
		var huecos: Array = [[], []]
		for i in 2:
			for k in range(1, salidas[i].size()):
				huecos[i].append(snappedf(salidas[i][k] - salidas[i][k - 1], 0.01))
		var bien := huecos.all(func(h: Array) -> bool:
			return h.size() >= 3 and h.all(func(x: float) -> bool: return absf(x - 1.7) < 0.1))
		var desfase := fposmod(salidas[1][0] - salidas[0][0], 1.7) if bien else 0.0
		_comprobar(bien and absf(desfase - 0.85) < 0.15,
				"t5_troncos: en z = %.0f, cada leñero tira cada 1,7 s, a contratiempo" % donde,
				"huecos %s, desfase %.2f" % [huecos, desfase])
	_comprobar(jugador.camara._bloqueos.has(&"t5_troncos"), "t5_troncos: la cámara se pone lejos")
	_colocar(_mundo(Vector2(60, 116)))
	jugador.global_position = _mundo(Vector2(57.3, 110.5))
	var n := campo.turnos.size()
	await _esperar(5.0)
	_comprobar(campo.turnos.size() == n and not campo.director.activo and not jugador.camara._bloqueos.has(&"t5_troncos"),
			"t5_troncos: fuera de la zona no caen troncos ni flechas")
	jugador.invulnerable_guion = false


## Cruza el campo andando a paso constante, sin mirar lo que viene: con cualquiera de las dos vestimentas, algún tronco
## le da (con túnica corre más, y el primero tiene que salir pronto).
func _cruzar_sin_reaccionar() -> void:
	jugador.equipo.obtener(Equipo.TUNICA)
	for con: String in ["coraza", "túnica"]:
		jugador.equipar_atuendo(&"caballero" if con == "coraza" else &"hechicero")
		await _esperar(1.0)
		_colocar(_mundo(Vector2(46, 131.5)))  # fuera del campo: entra andando, como en el juego
		ReinicioMundo.ejecutar(get_tree())
		_franja(true)
		campo.director.bloqueado = true
		jugador.vida = jugador.vida_max()
		jugador._t_gracia = 0.0
		_golpes.clear()
		await _esperar(0.3)
		for p: Vector2 in [Vector2(46, 125), Vector2(46, 119), Vector2(55, 115.5), Vector2(57.3, 110.5)]:
			await _ir_a(_mundo(p), 0.3, 8.0)
		var dados := _golpes.filter(func(g: Array) -> bool: return g[0] == jugador and g[1] == Golpe.HERIDO).size()
		var puesta := jugador.equipo.pieza(Equipo.Ranura.VESTIMENTA)
		_comprobar(dados >= 1 and (puesta == Equipo.TUNICA) == (con == "túnica"),
				"t5_troncos: cruzando sin reaccionar con %s, un tronco le alcanza" % con,
				"lleva %s, golpes %d, turnos %s" % [puesta, dados, campo.turnos])
		campo.director.bloqueado = false
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.0)


func _flechas() -> void:
	ReinicioMundo.ejecutar(get_tree())
	_franja(true)
	campo.intervalo = 1000.0
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(46, 123)))
	var sueltas: Array[float] = []
	var cuenta := [0.0]
	var apunta := func(_a: Enemigo) -> void: sueltas.append(cuenta[0])
	campo.director.tiro_soltado.connect(apunta)
	while cuenta[0] < 11.0:
		await get_tree().physics_frame
		cuenta[0] += get_physics_process_delta_time()
	campo.director.tiro_soltado.disconnect(apunta)
	var huecos: Array[float] = []
	for i in range(1, sueltas.size()):
		huecos.append(snappedf(sueltas[i] - sueltas[i - 1], 0.01))
	_comprobar(sueltas.size() >= 8 and huecos.all(func(h: float) -> bool: return absf(h - 1.25) < 0.15),
			"t5_troncos: con los cuatro arqueros, una flecha cada 1,25 s", "%s" % [huecos])
	campo.arqueros[2].morir_ya()
	campo.arqueros[3].morir_ya()
	_comprobar(is_equal_approx(campo.director.intervalo_actual(), 2.5), "t5_troncos: con dos arqueros, una cada 2,5 s",
			"%.2f" % campo.director.intervalo_actual())
	ReinicioMundo.ejecutar(get_tree())
	_franja(true)
	await _esperar(0.3)
	# El extremo este del campo: le llegan. Las rocas tapan a alguno según dónde esté, así que se mira en tres puntos.
	jugador.vida = jugador.vida_max()
	jugador._t_gracia = 0.0
	jugador.invulnerable_guion = false
	var ciegos: Array[String] = ["A1", "A2", "A3", "A4"]
	for p: Vector2 in [Vector2(56, 116), Vector2(56, 123), Vector2(56, 120)]:
		_colocar(_mundo(p))
		await _esperar(0.3)
		for a: Arquero in campo.arqueros:
			if a.a_tiro():
				ciegos.erase(String(a.name))
	var antes := jugador.vida
	await _esperar(5.0)
	_comprobar(ciegos.is_empty() and jugador.vida < antes, "t5_troncos: en el extremo este los cuatro llegan y le dan flechas",
			"sin tiro %s, vida %d → %d" % [ciegos, antes, jugador.vida])
	campo.director.bloqueado = true
	jugador.invulnerable_guion = false
	await _esperar(2.0)
	# Detrás de cada roca, del lado contrario a cada arquero.
	for i in 3:
		var roca: Vector2 = MapaDescenso.ROCAS[i][0]
		var radio: float = MapaDescenso.ROCAS[i][1]
		var mal: Array[String] = []
		for a: Arquero in campo.arqueros:
			var de := Vector2(_local(a).x, _local(a).z)
			_colocar(_mundo(roca + (roca - de).normalized() * (radio * 0.75 + 0.4)))
			jugador.vida = jugador.vida_max()
			jugador._t_gracia = 0.0
			await _esperar(0.3)
			a.tirar(0.0)
			await _esperar(2.8)
			if jugador.vida < jugador.vida_max():
				mal.append(String(a.name))
		_comprobar(mal.is_empty(), "t5_troncos: detrás de la roca %s las flechas no dan" % roca, "dan las de %s" % [mal])
	# Y el control: en campo abierto, la misma flecha sí da.
	_colocar(_mundo(Vector2(46, 123)))
	jugador.vida = jugador.vida_max()
	jugador._t_gracia = 0.0
	await _esperar(0.3)
	campo.a1.tirar(0.0)
	await _esperar(2.8)
	_comprobar(jugador.vida == jugador.vida_max() - 1, "t5_troncos: al descubierto, la flecha da", "vida %d" % jugador.vida)


## La fila de la franja: va y viene sin salirse; con el caballero al lado pelean sin salir de ella y después vuelven.
func _patrulla() -> void:
	campo.director.bloqueado = true
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(46, 129)))
	ReinicioMundo.ejecutar(get_tree())
	_franja(false)
	var minimo := INF
	var maximo := -INF
	var ancho := 0.0
	var recorrido := [INF, -INF]
	var t := 0.0
	while t < 10.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for e: Esqueleto in campo.escudos:
			var p := _local(e)
			minimo = minf(minimo, p.x)
			maximo = maxf(maximo, p.x)
			ancho = maxf(ancho, absf(p.z - 115.5))
		var x := _local(campo.escudos[0]).x
		recorrido = [minf(recorrido[0], x), maxf(recorrido[1], x)]
	_comprobar(recorrido[1] - recorrido[0] > 2.5 and minimo > 44.0 and maximo < 54.0 and ancho < 0.3,
			"t5_troncos: los cuatro patrullan su franja sin salirse",
			"x %.1f–%.1f, recorre %.1f, ancho %.2f" % [minimo, maximo, recorrido[1] - recorrido[0], ancho])
	# A 3 m al sur del segundo: fuera de la franja.
	_colocar(_mundo(Vector2(_local(campo.escudos[1]).x, 118.5)))
	ancho = 0.0
	var pelean := 0
	t = 0.0
	while t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		pelean = maxi(pelean, campo.escudos.filter(func(e: Esqueleto) -> bool: return e.carril.peleando).size())
		for e: Esqueleto in campo.escudos:
			ancho = maxf(ancho, absf(_local(e).z - 115.5))
	var cerca := _local(campo.escudos[1]).z
	_comprobar(pelean >= 2 and ancho <= 0.85 and cerca > 115.9,
			"t5_troncos: con el caballero al lado se le arriman sin salir de la franja",
			"pelean %d, ancho %.2f, z %.2f" % [pelean, ancho, cerca])
	_colocar(_mundo(Vector2(46, 129)))
	await _esperar(5.0)
	# Junto al del oeste y lejos del del este: si uno le ve, van los cuatro.
	ReinicioMundo.ejecutar(get_tree())
	_franja(false)
	var este := _local(campo.escudos[3]).x
	_colocar(_mundo(Vector2(_local(campo.escudos[0]).x - 3.0, 117.0)))
	var lejos: float = campo.escudos[3].distancia_vista()
	await _esperar(3.0)
	var van := campo.escudos.filter(func(e: Esqueleto) -> bool: return e.carril.peleando).size()
	_comprobar(lejos > 5.0 and van == 4 and este - _local(campo.escudos[3]).x > 2.0,
			"t5_troncos: si uno le ve, vienen los cuatro",
			"el del este a %.1f m, van %d, avanza %.1f" % [lejos, van, este - _local(campo.escudos[3]).x])
	_colocar(_mundo(Vector2(46, 129)))
	await _esperar(6.0)
	var mal: Array[String] = []
	for e: Esqueleto in campo.escudos:
		if e.carril.peleando or absf(_local(e).z - 115.5) > 0.2 or absf(e.global_position.x - e.carril.sitio().x) > 0.5:
			mal.append("%s en %s" % [e.name, _local(e)])
	_comprobar(mal.is_empty(), "t5_troncos: al alejarse vuelven a la fila", "; ".join(mal))
	campo.director.bloqueado = false
	jugador.invulnerable_guion = false

