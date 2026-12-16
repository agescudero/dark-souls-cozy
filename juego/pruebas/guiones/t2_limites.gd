extends "res://pruebas/piloto/piloto.gd"
## Santuario en greybox (tarea t2-greybox): no se sale de lo pisable andando, saltando ni rodando; caer al foso devuelve
## a la plataforma lejos del borde con un rombo menos; las flechas salen de la galería y llegan a toda la escalinata (los
## límites invisibles no las paran); ni troncos ni paredes invisibles en lo que se pisa.

const MARGEN := 0.4  ## m que puede «asomar» el centro del caballero más allá del borde
## [desde, hacia] en coordenadas locales del santuario.
const BORDES := [
	[Vector2(8, 49), Vector2(2, 49)], [Vector2(29, 52), Vector2(27, 58)], [Vector2(48, 56), Vector2(46, 60)],
	[Vector2(37, 42), Vector2(42, 37)], [Vector2(34, 17), Vector2(34, 11)], [Vector2(28.5, 25), Vector2(22, 27)],
	[Vector2(8.5, 22.5), Vector2(3, 23)], [Vector2(50, 15), Vector2(49, 9)], [Vector2(57, 29), Vector2(51, 33)],
	[Vector2(63, 24), Vector2(63, 12)], [Vector2(64, 15.6), Vector2(64, 21)], [Vector2(64, 15.6), Vector2(64, 9)],
	[Vector2(69.3, 19), Vector2(74, 19)], [Vector2(68, 10), Vector2(74, 7)], [Vector2(74, 49), Vector2(72, 55)],
	[Vector2(86, 40), Vector2(80, 40)], [Vector2(86, 22), Vector2(80, 22)], [Vector2(88.5, 34), Vector2(94, 34)],
	[Vector2(80, 30), Vector2(87, 30)], [Vector2(77.5, 30), Vector2(72, 30)], [Vector2(78.75, 43.5), Vector2(78.75, 50)],
	[Vector2(90, 7), Vector2(90, 1)], [Vector2(97, 12), Vector2(103, 9)], [Vector2(101.2, 22), Vector2(106, 22)],
	[Vector2(111, 32), Vector2(111, 38)], [Vector2(117, 23), Vector2(123, 22)], [Vector2(123, 27.5), Vector2(123, 34)],
]

var nivel: NivelTutorial
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)


func inicio() -> Vector3:
	return _en(BORDES[0][0])


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + _o
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.santuario.fin.process_mode = Node.PROCESS_MODE_DISABLED  # aquí no se prueba el final
	await _esperar(0.3)
	_nada_dentro()
	await _bordes()
	await _foso()
	await _camara_del_foso()
	await _flechas()
	_terminar()


func _bordes() -> void:
	var escapes: Array[String] = []
	for par: Array in BORDES:
		var desde: Vector2 = par[0]
		var hacia: Vector2 = par[1]
		_colocar(_en(desde))
		await _esperar(0.2)
		var dir := Vector3(hacia.x - desde.x, 0, hacia.y - desde.y).normalized()
		# (en una lista: las lambdas de GDScript copian las variables locales y no se vería lo que escriben)
		var peor := [INF, INF]  # lo más fuera que llega y lo más hundido bajo el suelo
		await _empujar(dir, 2.6, func() -> void:
			var w := Vector2(jugador.global_position.x, jugador.global_position.z)
			peor[0] = minf(peor[0], nivel.transitable(w))
			if jugador.is_on_floor():
				peor[1] = minf(peor[1], jugador.global_position.y - nivel.altura_pisable(w)))
		if peor[0] == INF:
			escapes.append("de %s hacia %s: no se ha medido nada" % [desde, hacia])
		elif peor[0] < -MARGEN or peor[1] < -0.35:
			escapes.append("de %s hacia %s: %.2f m fuera, %.2f m bajo el suelo" % [desde, hacia, -peor[0], -peor[1]])
	_comprobar(escapes.is_empty(), "t2_limites: no se sale de lo pisable (%d bordes)" % BORDES.size(),
			"; ".join(escapes.slice(0, 4)))


## Empuja en «dir» corriendo, saltando y rodando, y mira cada fotograma.
func _empujar(dir: Vector3, segundos: float, mirar: Callable) -> void:
	var t := 0.0
	var accion := 0
	while t < segundos:
		_mover(dir)
		if fmod(t, 0.6) < get_physics_process_delta_time():
			Input.action_press(&"saltar" if accion % 2 == 0 else &"rodar")
			accion += 1
		elif fmod(t, 0.6) > 0.1:
			Input.action_release(&"saltar")
			Input.action_release(&"rodar")
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		mirar.call()
	_mover(Vector3.ZERO)
	Input.action_release(&"saltar")
	Input.action_release(&"rodar")
	await _esperar(0.3)


## En la sala del foso la cámara se abre sola y no deja acercarse; al salir vuelve el zoom del jugador, salvo que el
## combate la sostenga (magos vivos).
func _camara_del_foso() -> void:
	var cam := jugador.camara
	var encuadre := nivel.santuario.encuadre_foso
	cam.nivel = CamaraIso.Zoom.NORMAL
	_colocar(_en(Vector2(101.2, 23)))
	await _esperar(1.0)
	_comprobar(not cam.zoom_bloqueado() and absf(cam.size - cam.tamano) < 0.1,
			"t2_limites: en la antesala, el zoom es el del jugador", "%.2f m" % cam.size)
	_colocar(_en(Vector2(108, 27.5)))
	await _esperar(1.0)
	_comprobar(cam.zoom_bloqueado() and absf(cam.size - CamaraIso.ZOOM_LEJOS.x) < 0.1,
			"t2_limites: en la sala del foso, la cámara se abre sola", "%.2f m" % cam.size)
	await _tecla(KEY_PAGEDOWN)
	cam.acercar()
	await _esperar(1.0)
	_comprobar(absf(cam.size - CamaraIso.ZOOM_LEJOS.x) < 0.1, "t2_limites: allí no se puede acercar", "%.2f m" % cam.size)
	_colocar(_en(Vector2(101.2, 23)))
	await _esperar(1.0)
	_comprobar(not cam.zoom_bloqueado() and cam.nivel == CamaraIso.Zoom.NORMAL and absf(cam.size - cam.tamano) < 0.1,
			"t2_limites: al salir vuelve el zoom que había", "%.2f m" % cam.size)
	encuadre.sostener(true)
	await _esperar(1.0)
	_comprobar(cam.zoom_bloqueado() and absf(cam.size - CamaraIso.ZOOM_LEJOS.x) < 0.1,
			"t2_limites: sostenido por el combate, sigue abierta aunque se aleje", "%.2f m" % cam.size)
	encuadre.sostener(false)
	await _esperar(1.0)
	_comprobar(not cam.zoom_bloqueado() and absf(cam.size - cam.tamano) < 0.1,
			"t2_limites: al acabar el combate se suelta", "%.2f m" % cam.size)


## Andando, saltando y rodando al foso desde la plataforma: se vuelve a ella.
func _foso() -> void:
	var filo := MapaRuinas.FOSO.end.y
	for caso: Array in [[&"", 0.0, "andando"], [&"saltar", 0.9, "saltando"], [&"saltar", 0.1, "saltando desde el filo"],
			[&"rodar", 0.9, "rodando"]]:
		var modo: StringName = caso[0]
		jugador.vida = jugador.vida_max()  # cada caída quita un rombo: que no le maten entre todas
		_colocar(_en(Vector2(111, 23)))
		await _esperar(0.3)
		var caidas := [0]
		jugador.reaparecio.connect(func(_r: bool) -> void: caidas[0] += 1, CONNECT_ONE_SHOT)
		var y_orilla := -INF  # lo más alto que pasa por el borde de enfrente (cayendo, se cuela por debajo)
		var t := 0.0
		var pulsado := false
		while t < 6.0 and caidas[0] == 0:
			_mover(Vector3(0, 0, -1) if jugador.con_control() else Vector3.ZERO)
			var local := Vector2(jugador.global_position.x, jugador.global_position.z) - _o
			if local.y < MapaRuinas.FOSO.position.y + 0.7:
				y_orilla = maxf(y_orilla, jugador.global_position.y)
			if modo != &"" and not pulsado and local.y < filo + float(caso[1]):
				pulsado = true
				Input.action_press(modo)
			elif pulsado:
				Input.action_release(modo)
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		_mover(Vector3.ZERO)
		await _esperar(1.5)
		var p := Vector2(jugador.global_position.x, jugador.global_position.z) - _o
		var como: String = caso[2]
		_comprobar(caidas[0] == 1 and y_orilla < 7.5, "t2_limites: %s al foso se cae, sin cruzarlo" % como,
				"%d caídas, en la otra orilla a Y %.1f" % [caidas[0], y_orilla])
		_comprobar(jugador.is_on_floor() and absf(jugador.global_position.y - 8.5) < 0.1 and MapaRuinas.en_foso(p) < -0.9
				and jugador.con_control(), "t2_limites: %s, vuelve a la plataforma lejos del borde" % como,
				"en %s, Y %.2f" % [p.snappedf(0.1), jugador.global_position.y])
		_comprobar(jugador.vida == jugador.vida_max() - 1, "t2_limites: %s, la caída quita un rombo" % como,
				"%d de %d" % [jugador.vida, jugador.vida_max()])


## Flechas de verdad desde los tres puestos de arquero a una rejilla de blancos de la escalinata, y la del presagio.
func _flechas() -> void:
	_colocar(Vector3(13.2, 0.0, 39.2))  # el caballero, lejos: que no las pare él
	await _esperar(0.3)
	var blancos: PackedVector2Array = []
	for z in range(20, 50, 2):
		for x: float in [84.2, 85.5, 86.64, 87.8, 89.0]:
			blancos.append(Vector2(x, z))
	for n in MapaRuinas.PUESTOS_ARQUEROS.size():
		var alcanzados := await _disparar(MapaRuinas.PUESTOS_ARQUEROS[n], 8.5, blancos, func(b: Vector2) -> float:
			return MapaRuinas.altura_escalinata(b.y) + 0.5)
		var parte := float(alcanzados) / blancos.size()
		_comprobar(parte >= 0.9, "t2_limites: A%d alcanza la escalinata (%.0f %%)" % [n + 1, parte * 100.0])
	var llega := await _disparar(Vector2(66, 11), 5.5, PackedVector2Array([MapaRuinas.POSTE]),
			func(_b: Vector2) -> float: return 3.5)
	_comprobar(llega == 1, "t2_limites: la flecha del presagio llega al poste")


# Cuántos blancos alcanza (la flecha pasa a menos de 0,4 m) apuntando como lo hace el arquero.
func _disparar(desde: Vector2, suelo: float, blancos: PackedVector2Array, alto: Callable) -> int:
	var flechas: Array[Flecha] = []
	var metas: Array[Vector3] = []
	var cerca := PackedFloat32Array()
	for b in blancos:
		var meta := Vector3(b.x + _o.x, alto.call(b), b.y + _o.y)
		var inicio := Vector3(desde.x + _o.x, suelo + 0.55, desde.y + _o.y)
		inicio += ((meta - inicio) * Vector3(1, 0, 1)).normalized() * 0.25
		var vuelo := Vector2(meta.x - inicio.x, meta.z - inicio.z).length() / 13.0
		var mira := meta + Vector3.UP * (0.5 * 4.0 * vuelo * vuelo)
		var f := Flecha.new()
		nivel.add_child(f)
		f.lanzar(inicio, (mira - inicio).normalized() * 13.0, 4.0, null)
		flechas.append(f)
		metas.append(meta)
		cerca.append(INF)
	var t := 0.0
	while t < 2.5:
		var antes: Array[Vector3] = []
		for f in flechas:
			antes.append(f.global_position if is_instance_valid(f) else Vector3.INF)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for i in flechas.size():
			if is_instance_valid(flechas[i]) and antes[i] != Vector3.INF:
				var q := Geometry3D.get_closest_point_to_segment(metas[i], antes[i], flechas[i].global_position)
				cerca[i] = minf(cerca[i], q.distance_to(metas[i]))
	var n := 0
	for i in flechas.size():
		n += 1 if cerca[i] < 0.4 else 0
		if is_instance_valid(flechas[i]):
			flechas[i].queue_free()
	return n


## Ni troncos ni paredes invisibles metidos en lo que se pisa del santuario.
func _nada_dentro() -> void:
	var tramo := nivel.santuario
	var troncos: Array[String] = []
	var muros: Array[String] = []
	for c: Node in tramo.get_node(^"Troncos").get_children():
		var p := Vector2((c as CollisionShape3D).position.x, (c as CollisionShape3D).position.z)
		if nivel.transitable(p + _o) > -0.25:
			troncos.append(str(p.snappedf(0.1)))
	var limites := tramo.get_node(^"Limites").get_child(0) as CollisionShape3D
	for v: Vector3 in (limites.shape as ConcavePolygonShape3D).get_faces():
		var p := Vector2(v.x, v.z)
		if nivel.transitable(p + _o) > 0.3 and MapaRuinas.en_foso(p) < -0.5:
			muros.append(str(p.snappedf(0.1)))
	_comprobar(troncos.is_empty(), "t2_limites: ningún tronco en lo que se pisa", ", ".join(troncos.slice(0, 5)))
	_comprobar(muros.is_empty(), "t2_limites: ningún límite invisible dentro de lo que se pisa",
			", ".join(muros.slice(0, 5)))
