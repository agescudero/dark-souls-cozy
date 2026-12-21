extends "res://pruebas/piloto/piloto.gd"
## El tramo 4 en greybox (tarea t4-greybox): no se sale de lo pisable andando, saltando ni rodando; ni troncos, ni paredes
## invisibles, ni árboles dentro de lo que se pisa; el límite invisible del mirador mide 3 m o más; y desde ningún punto del
## pasillo, la sala o el mirador tapa a quien está allí un muro o un árbol, salvo el marco de la puerta al salir al mirador
## (los muros de la sala, que se vuelven transparentes con el sombreador del kit). Con --capturas, fotos del encuadre.

const MARGEN := 0.4  ## m que puede «asomar» el centro del caballero más allá del borde
const VISTA := 35.264  ## grados: lo que baja la cámara de juego
const ALTO_COPA := 7.5  ## m: lo más alto que llega un árbol
const RADIO_COPA := 1.4
const LIMITE_MIRADOR := 3.0  ## m mínimo de los límites invisibles sobre el suelo del mirador
## [desde, hacia] en coordenadas locales del tramo 4.
const BORDES := [
	[Vector2(19, 45), Vector2(14, 45)], [Vector2(19, 41), Vector2(14, 41)], [Vector2(21, 45), Vector2(26, 45)],
	[Vector2(21, 41), Vector2(26, 41)], [Vector2(20, 36), Vector2(16, 32)], [Vector2(25, 34), Vector2(25, 29)],
	[Vector2(31, 30), Vector2(26, 30)], [Vector2(33, 30), Vector2(38, 30)], [Vector2(28, 36), Vector2(28, 41)],
	[Vector2(26, 24), Vector2(26, 30)], [Vector2(25, 20), Vector2(19, 20)], [Vector2(40, 20), Vector2(45, 20)],
	[Vector2(25, 14), Vector2(22, 11)], [Vector2(39, 14), Vector2(42, 11)], [Vector2(27, 13), Vector2(27, 8)],
	[Vector2(37, 13), Vector2(37, 8)], [Vector2(32, 4.5), Vector2(32, -1)], [Vector2(24, 4), Vector2(24, -1)],
	[Vector2(39, 5), Vector2(44, 5)], [Vector2(38, 8), Vector2(41, 11)], [Vector2(18, 4.3), Vector2(18, 0)],
	[Vector2(18, 6.7), Vector2(18, 11)], [Vector2(17.5, 5.5), Vector2(10, 5.5)],
]

var nivel: NivelTutorial


func limite_s() -> float:
	return 240.0


func inicio() -> Vector3:
	return _en(Vector2(20, 45))


func _w(p: Vector2) -> Vector2:
	return p + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := _w(p)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _local(w: Vector2) -> Vector2:
	return (w - Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)).snappedf(0.1)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.sello.apagar()  # aquí no se prueba el final
	await _f9()
	jugador._t_gracia = 999.0
	await _esperar(0.3)
	_nada_dentro()
	_limite_del_mirador()
	_el_marco_se_desvanece()
	await _bordes()
	await _nada_tapa()
	await _fotos_del_encuadre()
	_terminar()


## Ningún tronco, límite invisible ni árbol dentro de lo que se pisa (ni a menos de 1 m).
func _nada_dentro() -> void:
	var troncos: Array[String] = []
	var muros: Array[String] = []
	var arboles: Array[String] = []
	var tramo := nivel.sello
	var d := tramo.desplazamiento()
	for c: Node in tramo.get_node(^"Troncos").get_children():
		var p := Vector2((c as CollisionShape3D).position.x, (c as CollisionShape3D).position.z)
		if nivel.transitable(p + d) > -0.25:
			troncos.append(str(p.snappedf(0.1)))
	var limites := tramo.get_node(^"Limites").get_child(0) as CollisionShape3D
	for v: Vector3 in (limites.shape as ConcavePolygonShape3D).get_faces():
		var p := Vector2(v.x, v.z)
		if nivel.transitable(p + d) > 0.3:
			muros.append(str(p.snappedf(0.1)))
	for p: Vector2 in tramo.copas:
		if nivel.transitable(p + d) > -1.0:
			arboles.append(str(p.snappedf(0.1)))
	_comprobar(troncos.is_empty(), "t4_limites: ningún tronco en lo que se pisa", ", ".join(troncos.slice(0, 5)))
	_comprobar(muros.is_empty(), "t4_limites: ningún límite invisible dentro de lo que se pisa", ", ".join(muros.slice(0, 5)))
	_comprobar(arboles.is_empty(), "t4_limites: ningún árbol en lo que se pisa ni a menos de 1 m", ", ".join(arboles.slice(0, 5)))


## Al norte del mirador (z < 2,6) las paredes invisibles suben, como poco, 3 m sobre el suelo.
func _limite_del_mirador() -> void:
	var limites := nivel.sello.get_node(^"Limites").get_child(0) as CollisionShape3D
	var alto := 0.0
	var vistos := 0
	for v: Vector3 in (limites.shape as ConcavePolygonShape3D).get_faces():
		var local := Vector2(v.x, v.z)
		if local.y < 3.2 and local.y > 0.0 and local.x > 24.0 and local.x < 38.0:
			vistos += 1
			alto = maxf(alto, v.y - MapaSello.ALTURA_SALA)
	_comprobar(vistos > 0 and alto >= LIMITE_MIRADOR, "t4_limites: el límite invisible del mirador sube %.1f m (≥ %.0f)" % [alto, LIMITE_MIRADOR],
			"%d vértices" % vistos)


## Lo que tapa al caballero al salir de la sala al mirador (los muros de 5 m junto a la puerta) lleva la piedra del kit, que se
## desvanece (no_tapar): es la misma que todo el decorado.
func _el_marco_se_desvanece() -> void:
	# t4-atmosfera: los muros son piezas del kit («Muro…Kit», «MuroMonumental…»), sin cajas de malla; cada malla lleva el material
	# del kit de su superficie (el que se desvanece).
	var cuantos := 0
	var cajas := 0
	var mal: Array[String] = []
	for n: Node in nivel.sello.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Muro"):
			cajas += 1
		if not (String(n.name).begins_with("Muro") and n is Node3D and not n is MeshInstance3D):
			continue
		cuantos += 1
		for m: Node in n.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.material_override != KitDrazgo.material(mi.mesh.surface_get_material(0).resource_name):
				mal.append(String(n.name))
				break
	_comprobar(cuantos > 30 and cajas == 0 and mal.is_empty(), "t4_limites: todos los muros son piezas del kit y se desvanecen si tapan",
			"%d piezas, %d cajas; sin material del kit: %s" % [cuantos, cajas, ", ".join(mal.slice(0, 4))])
	var losa := nivel.sello.puerta.losa.find_children("*", "MeshInstance3D", true, false)
	var kit := true
	for n: Node in losa:
		kit = kit and (n as MeshInstance3D).material_override is ShaderMaterial
	_comprobar(not losa.is_empty() and kit, "t4_limites: la losa de la puerta, con material del kit")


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
	_comprobar(escapes.is_empty(), "t4_limites: no se sale de lo pisable (%d bordes)" % BORDES.size(),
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


## Desde cada punto pisable (cada metro) un rayo hacia la cámara (sureste y hacia arriba, 35°): no choca con un muro ni con un
## tronco, salvo, en el mirador, los muros de la sala junto a la puerta (que se desvanecen), y ningún árbol (con copa) se pone
## entre medias.
func _nada_tapa() -> void:
	await get_tree().physics_frame
	var espacio := jugador.get_world_3d().direct_space_state
	var a := deg_to_rad(VISTA)
	var dir := Vector3(cos(a) * sqrt(0.5), sin(a), cos(a) * sqrt(0.5))
	var tapados: Array[String] = []
	var del_marco := 0
	var con_copa: Array[String] = []
	var arboles := PackedVector3Array()  # mundo: x, z y la altura del suelo del árbol
	for tramo: Tramo in [nivel.camara, nivel.sello]:
		for p: Vector2 in tramo.copas:
			var w := p + tramo.desplazamiento()
			arboles.append(Vector3(w.x, nivel.altura(w), w.y))
	var puntos := 0
	var z := MapaSello.MAPA.position.y
	while z < MapaSello.MAPA.end.y:
		var x := MapaSello.MAPA.position.x
		while x < MapaSello.MAPA.end.x:
			var p := Vector2(x, z)
			if MapaSello.transitable(p) > 0.3:
				puntos += 1
				var w := _w(p)
				var origen := Vector3(w.x, nivel.altura_pisable(w) + 1.2, w.y)
				var q := PhysicsRayQueryParameters3D.create(origen, origen + dir * 30.0, Capas.ESCENARIO)
				var golpe := espacio.intersect_ray(q)
				if golpe and ((golpe.collider as Node).name == &"Muros" or (golpe.collider as Node).name == &"Troncos"):
					var donde := _local(Vector2(golpe.position.x, golpe.position.z))
					if p.y <= 11.2 and donde.y > 10.9 and donde.y < 12.3 and (golpe.collider as Node).name == &"Muros":
						del_marco += 1  # el muro norte de la sala visto desde el mirador: transparente
					else:
						tapados.append("%s (por %s en %s)" % [p, (golpe.collider as Node).name, donde])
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
	print("t4_limites · %d puntos pisables mirados, %d tapados por el marco de la puerta" % [puntos, del_marco])
	_comprobar(puntos > 100, "t4_limites: se han mirado todos los puntos pisables", str(puntos))
	_comprobar(tapados.is_empty(), "t4_limites: ningún muro ni tronco tapa al caballero desde la cámara (salvo el marco de la puerta)",
			"%d puntos: %s" % [tapados.size(), ", ".join(tapados.slice(0, 4))])
	_comprobar(con_copa.is_empty(), "t4_limites: ningún árbol tapa al caballero desde la cámara",
			"%d puntos: %s" % [con_copa.size(), ", ".join(con_copa.slice(0, 4))])


## Fotos (con --capturas): el relieve de frente al subir los peldaños y el marco de la puerta al salir al mirador.
func _fotos_del_encuadre() -> void:
	for par: Array in [["relieve_subiendo_1", Vector2(20, 42)], ["relieve_subiendo_2", Vector2(20, 39)],
			["relieve_subiendo_3", Vector2(20, 37)], ["marco_al_salir_1", Vector2(32, 13)], ["marco_al_salir_2", Vector2(32, 11)],
			["marco_al_salir_3", Vector2(32, 8)]]:
		_colocar(_en(par[1]))
		jugador.camara.saltar_a_objetivo()
		await _esperar(1.0)
		await _foto(par[0])


## La tecla de depuración F9 (solo en builds de depuración): apaga los sellos de la cámara y abre la puerta de la sala. Aquí
## abre el paso para medir el mirador con la puerta abierta; la cerrada la prueba t4_recorrido.
func _f9() -> void:
	_comprobar(OS.is_debug_build(), "t4_limites: (preparación) el piloto corre en un build de depuración")
	_comprobar(nivel.camara.sello_salida.esta_bloqueando() and not nivel.sello.puerta.esta_abierta,
			"t4_limites: antes de F9 los sellos arden y la puerta está cerrada")
	var tecla := InputEventKey.new()
	tecla.keycode = KEY_F9
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await _esperar(0.3)
	_comprobar(not nivel.camara.sello_salida.esta_bloqueando() and not nivel.camara.sello_entrada.esta_bloqueando()
			and nivel.sello.puerta.esta_abierta, "t4_limites: F9 apaga los sellos de la cámara y abre la puerta")
