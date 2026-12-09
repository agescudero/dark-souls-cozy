extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 1 (greybox): el piloto anda el recorrido de referencia de ① a ⑮ (pruebas/datos/ruta_tutorial.gd)
## sin atascarse, en menos de 3 minutos, sin caer al arroyo y cruzándolo por el puente.
## Con --capturas=<carpeta> (y con ventana, sin --headless), al final saca fotos de cada beat con los tres niveles de
## zoom, para revisar el encuadre: que no se vea vacío tras los límites y que el bosque no tape al caballero.

const Ruta := preload("res://pruebas/datos/ruta_tutorial.gd")


func inicio() -> Vector3:
	return _en(Ruta.RUTA[0])


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	Controles.forzado = true
	(get_parent().get_node(^"Nivel") as NivelTutorial).inicio.omitir()  # de pie y armado: aquí no se prueba el principio
	_sin_combate((get_parent().get_node(^"Nivel") as NivelTutorial).combate)
	# Ni la escena de las ruinas ni el final (lo prueba tutorial_ruinas): aquí solo se recorre el nivel.
	(get_parent().get_node(^"Nivel") as NivelTutorial).ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.5)
	var t0 := Time.get_ticks_msec()
	var atascos: Array[String] = []
	var y_min := INF
	var cruzo_puente := false
	var ruta: PackedVector2Array = Ruta.RUTA
	for i in range(1, ruta.size()):
		var meta := _en(ruta[i])
		var dist := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(ruta[i])
		var t := 0.0
		var limite := dist / 2.0 + 3.0
		while t < limite:
			var d := meta - jugador.global_position
			d.y = 0.0
			if d.length() < 0.35:
				break
			_mover(d.normalized())
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			var p := Vector2(jugador.global_position.x, jugador.global_position.z)
			if MapaTutorial.en_puente(p) > 0.0:
				cruzo_puente = true
			else:
				y_min = minf(y_min, jugador.global_position.y - MapaTutorial.altura(p))
		_mover(Vector3.ZERO)
		var falta := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(ruta[i])
		if falta > 0.6:
			atascos.append("%s (a %.1f m)" % [ruta[i], falta])
			_colocar(meta)  # se sigue desde ahí para ver el resto del recorrido
			await _esperar(0.2)
	var segundos := (Time.get_ticks_msec() - t0) / 1000.0
	_comprobar(atascos.is_empty(), "tutorial_recorrido: llega a cada punto de ① a ⑮ sin atascarse", ", ".join(atascos))
	_comprobar(segundos < 180.0, "tutorial_recorrido: el recorrido se hace en menos de 3 min", "%.0f s" % segundos)
	_comprobar(cruzo_puente, "tutorial_recorrido: cruza el arroyo por el puente")
	_comprobar(y_min > -0.2, "tutorial_recorrido: siempre pisa el terreno (no cae al cauce ni lo atraviesa)",
			"%.2f m por debajo del suelo" % -y_min)
	var p_final := Vector2(jugador.global_position.x, jugador.global_position.z)
	_comprobar(p_final.distance_to(MapaTutorial.BEATS[&"B15"]) < 1.0, "tutorial_recorrido: llega a ⑮, ante el derrumbe")
	await get_tree().process_frame
	var foco := jugador.camara.foco_transparencias
	_comprobar(foco.distance_to(jugador.global_position) < 0.2,
			"tutorial_recorrido: los sombreadores saben dónde está el caballero (para no taparlo)", str(foco))
	var siluetas := 0
	for n: Node in jugador.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.get_surface_override_material_count():
			var m := mi.get_surface_override_material(i) as BaseMaterial3D
			if m and m.stencil_mode != BaseMaterial3D.STENCIL_MODE_DISABLED:
				siluetas += 1
	_comprobar(siluetas == 0, "tutorial_recorrido: el caballero se ve tal cual, sin silueta de rayos X",
			"%d materiales con stencil" % siluetas)
	print("  recorrido: %.0f s" % segundos)
	if _capturas != "":
		await _fotos_de_beats()
	_terminar()


## Una foto por beat y nivel de zoom (cerca, normal, lejos).
func _fotos_de_beats() -> void:
	await _foto_cenital()
	var camara: CamaraIso = jugador.camara
	for b: StringName in MapaTutorial.BEATS:
		if b == &"Inicio":
			continue
		var p: Vector2 = MapaTutorial.BEATS[b]
		var sitio := p
		if MapaTutorial.transitable(p) < 0.3:  # ④ y ⑤ quedan fuera del camino: la foto, desde el camino
			sitio = _transitable_cerca(p)
		_colocar(_en(sitio))
		for n: CamaraIso.Zoom in [CamaraIso.Zoom.CERCA, CamaraIso.Zoom.NORMAL, CamaraIso.Zoom.LEJOS]:
			camara.nivel = n
			await _esperar(0.8)
			await _foto("%s_%s" % [b, CamaraIso.Zoom.keys()[n].to_lower()])
	camara.nivel = CamaraIso.Zoom.NORMAL


func _transitable_cerca(p: Vector2) -> Vector2:
	var mejor := p
	var s := MapaTutorial.transitable(p)
	for r in range(1, 12):
		for k in 16:
			var q := p + Vector2.from_angle(TAU * k / 16.0) * r * 0.5
			var sq := MapaTutorial.transitable(q)
			if sq > 0.5 and sq > s:
				return q
	return mejor


## Vista de pájaro de todo el nivel (para compararla con el mapa de Álvaro): una cámara ortográfica cenital.
func _foto_cenital() -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 56.0
	cam.far = 200.0
	get_parent().add_child(cam)
	cam.global_position = Vector3(50, 60, 25)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	cam.make_current()
	await _esperar(0.3)
	await _foto("cenital")
	jugador.camara.make_current()
	cam.queue_free()


## Aquí no se prueba el combate (lo hace tutorial_combate1): el esqueleto del claro y las llamitas, fuera.
func _sin_combate(c: TutorialCombate) -> void:
	_apartar(c.esqueleto)
	c.process_mode = Node.PROCESS_MODE_DISABLED
