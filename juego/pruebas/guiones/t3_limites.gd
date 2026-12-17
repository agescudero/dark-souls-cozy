extends "res://pruebas/piloto/piloto.gd"
## La cámara de la llama en greybox (tarea t3-greybox): no se sale de lo pisable andando, saltando ni rodando; ni troncos,
## ni paredes invisibles, ni árboles dentro de lo que se pisa; desde ningún punto de la cámara, el pasillo o la salida
## tapa a quien está allí un muro o un árbol; y con el encuadre de combate de tutorial_03_vistas.png (14,3 m de alto
## visible, 40° de inclinación, foco 40 % caballero + 40 % jefe + 20 % centro) se ven las cuatro esquinas. Con
## --capturas, fotos de las cuatro esquinas.

const MARGEN := 0.4  ## m que puede «asomar» el centro del caballero más allá del borde
const VISTA := 35.264  ## grados: lo que baja la cámara de juego
const ALTO_VISIBLE := 14.3  ## m: el encuadre de combate (×1,3 sobre «lejos»)
const INCLINACION_COMBATE := 40.0  ## grados
const CENTRO := Vector2(20, 18)
## [desde, hacia] en coordenadas locales del tramo 3.
const BORDES := [
	[Vector2(13, 18), Vector2(8, 18)], [Vector2(13.5, 14), Vector2(9, 10)], [Vector2(15, 11), Vector2(15, 6)],
	[Vector2(24, 11), Vector2(24, 6)], [Vector2(27, 14), Vector2(32, 10)], [Vector2(27, 18), Vector2(33, 18)],
	[Vector2(27, 23), Vector2(31, 27)], [Vector2(24, 25), Vector2(24, 30)], [Vector2(16, 25), Vector2(16, 30)],
	[Vector2(13.5, 23), Vector2(9, 27)], [Vector2(19, 31), Vector2(14, 31)], [Vector2(21, 31), Vector2(27, 31)],
	[Vector2(19, 38), Vector2(14, 38)], [Vector2(21, 38), Vector2(27, 38)], [Vector2(14, 42), Vector2(14, 37)],
	[Vector2(14, 44), Vector2(14, 49)], [Vector2(21, 44), Vector2(26, 48)], [Vector2(19, 7), Vector2(14, 7)],
	[Vector2(21, 7), Vector2(27, 7)], [Vector2(20, 3), Vector2(20, -3)],
]
## Los puestos de los cuatro braseros-percha y, enfrente de cada uno, donde estaría el jefe.
const ESQUINAS := [
	[Vector2(15.2, 13.2), Vector2(26, 24)], [Vector2(24.8, 13.2), Vector2(14, 24)],
	[Vector2(24.8, 22.8), Vector2(14, 12)], [Vector2(15.2, 22.8), Vector2(26, 12)],
]
const NOMBRES_ESQUINAS := ["P1", "P2", "P3", "P4"]
const ALTO_COPA := 7.5  ## m: lo más alto que llega un árbol
const RADIO_COPA := 1.4
const ASPECTO := 16.0 / 9.0
const BARRA := 0.1  ## fracción de la altura que se deja libre abajo para la barra de vida
const MARCO_3 := Rect2(MapaCamara.DESPLAZAMIENTO.x + MapaCamara.MAPA.position.x, MapaCamara.DESPLAZAMIENTO.z + MapaCamara.MAPA.position.y, MapaCamara.MAPA.size.x, MapaCamara.MAPA.size.y)

var nivel: NivelTutorial


func limite_s() -> float:
	return 240.0


func inicio() -> Vector3:
	return _en(Vector2(20, 18))


func _w(p: Vector2) -> Vector2:
	return p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := _w(p)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.camara.apagar()  # aquí no se prueba el final
	jugador._t_gracia = 999.0
	await _esperar(0.3)
	_nada_dentro()
	await _bordes()
	await _nada_tapa()
	await _encuadre_de_combate()
	_terminar()


## Ningún tronco, límite invisible ni árbol dentro de lo que se pisa (ni a menos de 1 m), de ninguno de los dos tramos.
func _nada_dentro() -> void:
	var troncos: Array[String] = []
	var muros: Array[String] = []
	var arboles: Array[String] = []
	for tramo: Tramo in [nivel.santuario, nivel.camara]:
		var d := tramo.desplazamiento()
		for c: Node in tramo.get_node(^"Troncos").get_children():
			var p := Vector2((c as CollisionShape3D).position.x, (c as CollisionShape3D).position.z)
			if nivel.transitable(p + d) > -0.25:
				troncos.append(str(p.snappedf(0.1)))
		var limites := tramo.get_node(^"Limites").get_child(0) as CollisionShape3D
		for v: Vector3 in (limites.shape as ConcavePolygonShape3D).get_faces():
			var p := Vector2(v.x, v.z)
			if nivel.transitable(p + d) > 0.3 and (tramo != nivel.santuario or MapaRuinas.en_foso(p) < -0.5):
				muros.append(str(p.snappedf(0.1)))
		for p: Vector2 in tramo.copas:
			var del_tramo_3 := tramo == nivel.camara or MARCO_3.has_point(p + d)  # del tramo 2, solo los que caen en el tramo 3
			if del_tramo_3 and nivel.transitable(p + d) > -1.0:
				arboles.append(str(p.snappedf(0.1)))
	_comprobar(troncos.is_empty(), "t3_limites: ningún tronco en lo que se pisa", ", ".join(troncos.slice(0, 5)))
	_comprobar(muros.is_empty(), "t3_limites: ningún límite invisible dentro de lo que se pisa", ", ".join(muros.slice(0, 5)))
	_comprobar(arboles.is_empty(), "t3_limites: ningún árbol en lo que se pisa ni a menos de 1 m", ", ".join(arboles.slice(0, 5)))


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
	_comprobar(escapes.is_empty(), "t3_limites: no se sale de lo pisable (%d bordes)" % BORDES.size(),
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


## Desde cada punto pisable (cada metro) un rayo hacia la cámara (sureste y hacia arriba, 35°): no choca con un muro ni
## con un tronco (las columnas, la pila y los braseros se desvanecen o son bajos a propósito), y ningún árbol (con copa) se
## pone entre medias.
func _nada_tapa() -> void:
	await get_tree().physics_frame
	var espacio := jugador.get_world_3d().direct_space_state
	var a := deg_to_rad(VISTA)
	var dir := Vector3(cos(a) * sqrt(0.5), sin(a), cos(a) * sqrt(0.5))
	var tapados: Array[String] = []
	var con_copa: Array[String] = []
	var arboles := PackedVector3Array()  # mundo: x, z y la altura del suelo del árbol
	for tramo: Tramo in [nivel.santuario, nivel.camara]:
		for p: Vector2 in tramo.copas:
			var w := p + tramo.desplazamiento()
			arboles.append(Vector3(w.x, nivel.altura(w), w.y))
	var puntos := 0
	var z := MapaCamara.MAPA.position.y
	while z < MapaCamara.MAPA.end.y:
		var x := MapaCamara.MAPA.position.x
		while x < MapaCamara.MAPA.end.x:
			var p := Vector2(x, z)
			if MapaCamara.transitable(p) > 0.3 and p.y > MapaCamara.ARCO.y + 0.6:  # la salida queda tras los muros del norte
				puntos += 1
				var w := _w(p)
				var origen := Vector3(w.x, nivel.altura_pisable(w) + 1.2, w.y)
				var q := PhysicsRayQueryParameters3D.create(origen, origen + dir * 30.0, Capas.ESCENARIO)
				var golpe := espacio.intersect_ray(q)
				if golpe and ((golpe.collider as Node).name == &"Muros" or (golpe.collider as Node).name == &"Troncos"):
					tapados.append("%s (por %s en %s)" % [p, (golpe.collider as Node).name, _local(Vector2(golpe.position.x, golpe.position.z))])
				for t: Vector3 in arboles:
					var v := Vector2(t.x - w.x, t.z - w.y)
					var along := v.dot(Vector2(1, 1).normalized())
					if along < 0.2 or along > 30.0:
						continue
					var perp := (v - Vector2(1, 1).normalized() * along).length()
					var rayo_y := origen.y + along * tan(a)
					if perp < RADIO_COPA and rayo_y > t.y + 1.2 and rayo_y < t.y + ALTO_COPA:
						con_copa.append("%s (árbol en %s)" % [p, _local(Vector2(t.x, t.z))])
						break
			x += 1.0
		z += 1.0
	print("t3_limites · %d puntos pisables mirados" % puntos)
	_comprobar(puntos > 100, "t3_limites: se han mirado todos los puntos pisables", str(puntos))
	_comprobar(tapados.is_empty(), "t3_limites: ningún muro ni tronco tapa al caballero desde la cámara",
			"%d puntos: %s" % [tapados.size(), ", ".join(tapados.slice(0, 4))])
	_comprobar(con_copa.is_empty(), "t3_limites: ningún árbol tapa al caballero desde la cámara",
			"%d puntos: %s" % [con_copa.size(), ", ".join(con_copa.slice(0, 4))])


## El encuadre de combate: 14,3 m de alto visible, 40° y el foco mezclado. En cada esquina se ven el caballero, su brasero
## y las llamas de los otros tres, y el jefe en la de enfrente, sin pisar el 10 % de abajo (la barra de vida).
func _encuadre_de_combate() -> void:
	var cam := jugador.camara
	cam.manual = true
	cam.size = ALTO_VISIBLE
	cam.inclinacion_actual = INCLINACION_COMBATE
	cam.rotation_degrees = Vector3(-INCLINACION_COMBATE, cam.azimut, 0.0)
	var fuera: Array[String] = []
	for n in ESQUINAS.size():
		var yo: Vector2 = ESQUINAS[n][0]
		var jefe: Vector2 = ESQUINAS[n][1]
		_colocar(_en(yo))
		var foco := yo * 0.4 + jefe * 0.4 + CENTRO * 0.2
		cam.enfocar(_en(foco), 0.01)
		cam.peso_enfoque = 1.0
		await _esperar(0.6)
		var cosas := {"el caballero": _en(yo), "el jefe": _en(jefe)}
		for k in MapaCamara.BRASEROS.size():
			cosas["P%d" % (k + 1)] = _en(MapaCamara.BRASEROS[k]) + Vector3(0, 1.2, 0)  # su llama
		for que: String in cosas:
			# (a mano: la ventana sin pantalla de las pruebas es de 64 × 64; la del juego, 16:9)
			var r: Vector3 = (cosas[que] as Vector3) - cam.global_position
			var sx := r.dot(cam.global_basis.x)
			var sy := r.dot(cam.global_basis.y)
			if absf(sx) > ALTO_VISIBLE * ASPECTO * 0.5 or sy < -ALTO_VISIBLE * 0.5 + ALTO_VISIBLE * BARRA or sy > ALTO_VISIBLE * 0.5:
				fuera.append("%s en %s se ve fuera (a %.1f m de la mitad, a %.1f m de la altura)" % [que, NOMBRES_ESQUINAS[n], sx, sy])
		await _foto("esquina_" + NOMBRES_ESQUINAS[n])
	_comprobar(fuera.is_empty(), "t3_limites: con el encuadre de combate se ven las cuatro esquinas, desde cada una",
			"; ".join(fuera.slice(0, 4)))
	cam.peso_enfoque = 0.0
	cam.manual = false


func _local(w: Vector2) -> Vector2:
	return (w - Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)).snappedf(0.1)
