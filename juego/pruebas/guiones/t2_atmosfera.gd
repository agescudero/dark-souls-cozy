extends "res://pruebas/piloto/piloto.gd"
## Santuario de noche (tarea t2-atmosfera): decorado del kit drazgo, luces, niebla por altura, luz de conjuro, fogonazo de
## presagio, emisores de sonido y el silencio al caer el último mago. Con --capturas (y con ventana), además, una foto
## por beat desde la cámara de juego.

## [nombre, sitio del caballero] de las fotos, de ① a ⑮ (antes de la cinemática: la sala a oscuras).
const FOTOS_ANTES := [["B01", Vector2(12.6, 56.4)], ["B02", Vector2(12.8, 46.8)], ["B03", Vector2(34, 47)],
		["B04", Vector2(50.5, 56.5)], ["B05", Vector2(33.3, 36)], ["B06", Vector2(34, 26)], ["D2", Vector2(10.5, 21.5)],
		["B07", Vector2(22, 18.5)], ["B08", Vector2(48, 17.5)], ["B09", Vector2(57, 17)], ["repisa", Vector2(67, 10.5)],
		["B10", Vector2(71.5, 43.5)], ["D3", Vector2(78.75, 40)], ["B11", Vector2(86, 46)], ["B12", Vector2(87, 32)],
		["B13", Vector2(79, 28)], ["B14", Vector2(88, 13)], ["B15", Vector2(100, 20)]]
## Y de ⑯ a ⑳, ya con la sala iluminada.
const FOTOS_DESPUES := [["B16", Vector2(105, 27.5)], ["B17", Vector2(109, 26)], ["B18", Vector2(111.5, 22)],
		["B19", Vector2(114, 30)], ["B20", Vector2(117.6, 27.5)]]
const EMISORES_QUE_SUENAN := ["VientoTerraza", "BrasasBrasero1", "BrasasBrasero2", "BrasasBrasero3", "BrasasBrasero4",
		"BrasasBrasero5", "BrasasAntorcha1", "BrasasAntorcha2"]
const EMISORES_MUDOS := ["GoteoHornacina", "ConjuroMago", "ConjuroTriple", "ArcoTensa", "SalvaFlechas", "FlechaEnMadera",
		"LosaPuerta"]

var nivel: NivelTutorial
var atm: AtmosferaRuinas
var tramo: TramoRuinas


func inicio() -> Vector3:
	return _en(Vector2(12.6, 58.6))


func limite_s() -> float:
	return 420.0


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	tramo = nivel.santuario
	atm = tramo.atmosfera
	nivel.inicio.omitir()
	tramo.combates.apagar()
	tramo.arqueros.apagar()
	tramo.foso.set_physics_process(false)  # sin cinemática: aquí se maneja a mano
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	tramo.fin.process_mode = Node.PROCESS_MODE_DISABLED
	jugador._t_gracia = 999.0
	await _esperar(0.5)
	_decorado()
	_escaleras()
	_guia_del_camino()
	_luces()
	_emisores()
	await _fotografiar(FOTOS_ANTES)
	await _niebla()
	await _conjuro()
	await _presagio()
	await _silencio()
	if _capturas != "" and is_instance_valid(tramo.foso.sombra):
		tramo.foso.sombra.levantar(0.05)
	await _fotografiar(FOTOS_DESPUES)
	_terminar()


func _fotografiar(fotos: Array) -> void:
	if _capturas == "":
		return
	for foto: Array in fotos:
		_colocar(_en(foto[1]))
		await _esperar(1.5)
		if foto[0] == "B14" or foto[0] == "B15":  # en el pico del fogonazo de presagio
			var t := 0.0
			while atm.fogonazo.light_energy < atm.energia_fogonazo * 0.85 and t < 7.0:
				await get_tree().process_frame
				t += get_process_delta_time()
		await _foto(foto[0])
		if foto[0] == "B14" or foto[0] == "B15":
			await _se_ve_el_fogonazo(foto[0])
		if foto[0] == "B18":
			_fondo_del_foso()


## Con la sala iluminada, lo que se ve por la boca del foso es casi negro (solo con ventana: hace falta la imagen).
func _fondo_del_foso() -> void:
	var img := get_viewport().get_texture().get_image()
	var cam := get_viewport().get_camera_3d()
	var r := MapaRuinas.FOSO
	var suma := 0.0
	var n := 0
	for i in 40:
		for k in 10:
			# Puntos de la boca, a ras del borde: desde la cámara, detrás de ellos está el interior del foso.
			var p := Vector2(r.position.x + r.size.x * (0.2 + 0.6 * i / 39.0), r.position.y + r.size.y * (0.62 + 0.26 * k / 9.0))
			var w := tramo.to_global(Vector3(p.x, 8.45, p.y))
			var s := cam.unproject_position(w) * Vector2(img.get_size()) / get_viewport().get_visible_rect().size
			if Rect2(Vector2.ZERO, Vector2(img.get_size() - Vector2i.ONE)).has_point(s):
				suma += img.get_pixelv(Vector2i(s)).get_luminance()
				n += 1
	var media := suma / maxi(n, 1)
	_comprobar(n > 40 and media < 0.09, "t2_atmosfera: no se ve el fondo del foso (CA7)", "luminancia media %.3f en %d puntos" % [media, n])



## Que la luz esté encendida no quiere decir que se vea: con la cámara quieta, se compara la imagen sin fogonazo y en su
## pico, y se cuenta qué parte de la pantalla cambia (solo con ventana).
func _se_ve_el_fogonazo(beat: String) -> void:
	atm.set_process(false)
	var imagenes: Array[Image] = []
	for energia: float in [0.0, atm.energia_fogonazo]:
		atm.fogonazo.light_color = MapaRuinasAtmosfera.COLORES_FOGONAZO[0]
		atm.fogonazo.light_energy = energia
		atm.fogonazo.visible = energia > 0.0
		await _esperar(0.6)
		imagenes.append(get_viewport().get_texture().get_image())
	atm.set_process(true)
	var cambian := 0
	var n := 0
	for x in range(0, imagenes[0].get_width(), 8):
		for y in range(0, imagenes[0].get_height(), 8):
			n += 1
			if imagenes[1].get_pixel(x, y).r - imagenes[0].get_pixel(x, y).r > 0.03:
				cambian += 1
	var parte := 100.0 * cambian / n
	print("t2_atmosfera · fogonazo en %s: cambia el %.1f %% de la pantalla" % [beat, parte])
	_comprobar(parte > 8.0, "t2_atmosfera: el fogonazo se ve desde %s (CA6)" % beat, "%.1f %% de la pantalla" % parte)



## Las rampas se ven como escaleras: huellas planas, muchas, ninguna por debajo de la rampa (asomaría el suelo) ni tan por
## encima que se hunda el caballero.
func _escaleras() -> void:
	var mal: Array[String] = []
	for t: Array in EscalerasRuinas.tramos():
		var id: StringName = t[0]
		if not tramo.find_child("Escalera_%s" % id, true, false):
			mal.append("%s: sin nodo" % id)
		var escalones := EscalerasRuinas.escalones(id, t[1], t[2])
		if escalones.size() < 6:
			mal.append("%s: %d escalones" % [id, escalones.size()])
		var hundido := 0.0
		for e: Array in escalones:
			var centro: Vector2 = (e[0] + e[1] + e[2] + e[3]) / 4.0
			var sobra: float = float(e[4]) - MapaRuinas.altura_forma(id, centro)
			if sobra < 0.0:
				mal.append("%s: la rampa asoma en %s" % [id, centro])
				break
			hundido = maxf(hundido, sobra)
		if hundido > 0.16:
			mal.append("%s: escalones %.2f m por encima de la rampa" % [id, hundido])
	_comprobar(mal.is_empty(), "t2_atmosfera: las cuatro rampas llevan escalones de verdad, a ras de lo que se pisa", str(mal))
	_comprobar(tramo.find_child("RuinaContencion", true, false) != null, "t2_atmosfera: el muro de contención tiene su coronación en ruinas")


## Las luciérnagas marcan el camino principal, no el desvío de la cornisa, y ningún árbol tapa la columna que lo señala.
func _guia_del_camino() -> void:
	var fuera: Array[Vector2] = []
	for p in MapaRuinasAtmosfera.RASTRO:
		if p.distance_to(MapaRuinas.PLAZA) > 8.0 and Geometria.distancia_polilinea(p, MapaRuinas.PASO_ARQUERO) > 2.0:
			fuera.append(p)
	_comprobar(fuera.is_empty() and MapaRuinasAtmosfera.RASTRO.size() >= 4, "t2_atmosfera: el rastro de luciérnagas sigue el camino del arquero", str(fuera))
	var en_desvio: Array[Vector2] = []
	for p: Vector2 in MapaRuinasAtmosfera.LUCIERNAGAS.map(func(l: Array) -> Vector2: return l[0]) + Array(MapaRuinasAtmosfera.RASTRO):
		if p.distance_to(MapaRuinas.BALCON_RAICES) < 7.0:
			en_desvio.append(p)
	_comprobar(en_desvio.is_empty(), "t2_atmosfera: el desvío de la cornisa no tiene luciérnagas", str(en_desvio))
	var hacia_camara := Vector2.ONE.normalized()
	_comprobar(MapaRuinas.tapa_desvio(MapaRuinas.SENAL_CAMINO + hacia_camara * 2.0) and MapaRuinas.tapa_desvio(MapaRuinas.SENAL_CAMINO + hacia_camara * 4.5),
			"t2_atmosfera: no se plantan árboles entre la cámara y la columna del camino principal")



func _decorado() -> void:
	var faltan: Array[String] = []
	var esperados: Array[String] = ["Arco", "MuroAtrio0", "MuroAtrio1", "Relieve", "Columna0", "Columna1", "Brasero1",
			"Brasero2", "Brasero3", "Brasero4", "Brasero5"]
	for n in MapaRuinas.PILARES.size():
		esperados.append("Pilar%d" % n)
	for n in MapaRuinas.MUROS_FOSO.size():
		esperados.append("MuroFoso%dPieza0" % n)
	for nombre in esperados:
		if not _es_del_kit(tramo.get_node_or_null(NodePath(nombre))):
			faltan.append(nombre)
	_comprobar(faltan.is_empty(), "t2_atmosfera: muros, arco, pilares, columnas, relieve y braseros son del kit (CA2)", str(faltan))
	_comprobar(_es_del_kit(tramo.puerta.losa.get_child(0) if tramo.puerta.losa.get_child_count() > 0 else null)
			and tramo.puerta.losa.mesh == null, "t2_atmosfera: la losa de la puerta es la del kit (CA2)")
	var lisos: Array[String] = []
	for nodo: Node in tramo.get_children():
		var mi := nodo as MeshInstance3D
		var mat := mi.material_override as ShaderMaterial if mi else null
		if mat and mat.shader and mat.shader.resource_path.ends_with("/liso.gdshader"):
			lisos.append(String(nodo.name))
	_comprobar(lisos.is_empty(), "t2_atmosfera: no queda ninguna primitiva lisa de greybox (CA2)", str(lisos))
	var mal: Array[String] = []
	for n in 5:
		var e := tramo.get_node(NodePath("Desvios/E%d" % (n + 1)))
		var quiere := "rota" if n == 1 or n == 2 else "musgo"
		if e.scene_file_path != "res://escenas/estatua_elanda_%s.tscn" % quiere:
			mal.append("E%d" % (n + 1))
	_comprobar(mal.is_empty(), "t2_atmosfera: E1, E4 y E5 con musgo; E2 y E3 rotas (CA2)", str(mal))


func _es_del_kit(nodo: Node) -> bool:
	if nodo == null:
		return false
	for n: Node in nodo.find_children("*", "MeshInstance3D", true, false):
		var mat := (n as MeshInstance3D).material_override as ShaderMaterial
		if mat and mat.shader and mat.shader.resource_path.ends_with("/piedra_tallada.gdshader"):
			return true
	return false


func _luces() -> void:
	var haces := get_tree().get_nodes_in_group(&"haces_luna_ruinas")
	var bien := haces.size() == 5
	for i in haces.size():
		var h := haces[i] as SpotLight3D
		var dato: Array = MapaRuinasAtmosfera.HACES[i]
		bien = bien and not h.shadow_enabled and Vector2(h.position.x, h.position.z).distance_to(dato[0]) < 0.01 \
				and absf(tan(deg_to_rad(h.spot_angle)) * Atmosfera.ALTURA_HAZ - float(dato[1])) < 0.05
	_comprobar(bien, "t2_atmosfera: los cinco haces de luna, en su sitio, con su radio y sin sombra (CA4)", str(haces.size()))
	var calidas := get_tree().get_nodes_in_group(&"luces_calidas_ruinas")
	_comprobar(calidas.size() == 7, "t2_atmosfera: siete luces cálidas (CA4)", str(calidas.size()))
	var con_sombra: Array[String] = []
	var blancas: Array[String] = []
	for n: Node in atm.find_children("*", "Light3D", true, false) + tramo.foso.find_children("LuzConjuro", "Light3D", true, false):
		var l := n as Light3D
		if l.shadow_enabled:
			con_sombra.append(String(l.name))
		if l.light_color.s < 0.15:
			blancas.append(String(l.name))
	con_sombra.sort()
	_comprobar(con_sombra == ["Brasero2", "Brasero3"], "t2_atmosfera: de las luces nuevas, solo tienen sombra los dos braseros de la escalinata (CA4)", str(con_sombra))
	_comprobar(blancas.is_empty(), "t2_atmosfera: ninguna luz nueva es blanca (CA4)", str(blancas))


func _emisores() -> void:
	var sonido := atm.get_node(^"Sonido")
	var mal: Array[String] = []
	for nombre: String in EMISORES_QUE_SUENAN:
		var n := sonido.get_node_or_null(NodePath(nombre))
		var e := n.get_child(0) as AudioStreamPlayer3D if n and n.get_child_count() > 0 else null
		if e == null or e.stream == null or not e.playing:
			mal.append(nombre)
	for nombre: String in ["ExplosionesLejanas", "ExplosionesCercanas"]:
		var e := sonido.get_node_or_null(NodePath(nombre)) as AudioStreamPlayer3D
		if e == null or e.stream == null:
			mal.append(nombre)
	_comprobar(mal.is_empty(), "t2_atmosfera: viento, brasas y explosiones tienen su emisor con sonido (CA9)", str(mal))
	var mudos: Array[String] = []
	for nombre: String in EMISORES_MUDOS:
		var e := sonido.get_node_or_null(NodePath(nombre)) as AudioStreamPlayer3D
		if e == null or e.stream != null:
			mudos.append(nombre)
	_comprobar(mudos.is_empty(), "t2_atmosfera: los emisores pendientes existen y están mudos (CA9)", str(mudos))


func _niebla() -> void:
	var escena := (load("res://escenas/tutorial.tscn") as PackedScene).get_state()
	var original: Environment = null
	for i in escena.get_node_count():
		if escena.get_node_name(i) == &"Entorno":
			for k in escena.get_node_property_count(i):
				if escena.get_node_property_name(i, k) == &"environment":
					original = escena.get_node_property_value(i, k) as Environment
	_colocar(_en(Vector2(12.5, 50)))
	await _esperar(2.5)
	var abajo := atm.entorno.volumetric_fog_density
	_comprobar(absf(abajo - 0.012) < 0.0006, "t2_atmosfera: abajo, niebla volumétrica de 0,012 (CA8)", "%.4f" % abajo)
	_colocar(_en(Vector2(88, 13)))
	await _esperar(2.5)
	var arriba := atm.entorno.volumetric_fog_density
	_comprobar(absf(arriba - 0.006) < 0.0006, "t2_atmosfera: en la terraza, 0,006 (CA8)", "%.4f" % arriba)
	_comprobar(original != null and original != atm.entorno and is_equal_approx(original.volumetric_fog_density, 0.012),
			"t2_atmosfera: el Environment de la escena no se toca, se aclara una copia (CA8)",
			"%.4f" % (original.volumetric_fog_density if original else -1.0))


func _conjuro() -> void:
	_colocar(_en(Vector2(12.5, 50)))
	var m := tramo.foso.magos[0]
	var luz := m.get_node(^"LuzConjuro") as LuzConjuro
	_comprobar(is_zero_approx(luz.light_energy), "t2_atmosfera: la luz de un mago en reposo está a 0 (CA5)")
	m.guion_conjurar(1.0)
	await _esperar(0.7)
	_comprobar(luz.light_energy > 0.6, "t2_atmosfera: sube con el conjuro de la cinemática (CA5)", "%.2f" % luz.light_energy)
	await _esperar(0.9)
	_comprobar(is_zero_approx(luz.light_energy), "t2_atmosfera: y se apaga al soltar (CA5)", "%.2f" % luz.light_energy)
	await _esperar(1.0)
	m.desguionizar()
	m.bajo_director = true
	m.tirar(0.0)
	await _esperar(0.25)
	_comprobar(luz.light_energy > 0.2, "t2_atmosfera: sube con un conjuro de combate (CA5)", "%.2f" % luz.light_energy)
	m.cancelar_tiro()
	await _esperar(0.5)
	_comprobar(is_zero_approx(luz.light_energy), "t2_atmosfera: se apaga si el conjuro se corta (CA5)", "%.2f" % luz.light_energy)
	m.tirar(0.0)
	await _esperar(0.25)
	var antes := luz.light_energy
	m.morir_ya()
	m._lanzada = false  # muerto a mitad de la carga: la luz no puede depender de que llegara a soltar
	await _esperar(0.5)
	_comprobar(antes > 0.2 and is_zero_approx(luz.light_energy), "t2_atmosfera: se apaga si el mago muere conjurando (CA5)",
			"%.2f → %.2f" % [antes, luz.light_energy])


func _presagio() -> void:
	_comprobar(SombraFoso.oscuridad_en(atm.fogonazo.position) == 0.0, "t2_atmosfera: el fogonazo está fuera de la sombra de la sala (CA6)")
	var luces_sala := atm.get_node(^"LucesCalidas")
	_comprobar(not (luces_sala.get_node(^"Brasero4") as Light3D).visible and not (luces_sala.get_node(^"Brasero5") as Light3D).visible,
			"t2_atmosfera: antes de la cinemática, los braseros de la sala no alumbran (CA6)")
	var tiempos: Array[float] = []
	var colores: Array[Color] = []
	var pico := 0.0
	var con_explosion := true
	var vistos := atm.fogonazos
	var t := 0.0
	while t < 10.0 and tiempos.size() < 3:
		await get_tree().process_frame
		t += get_process_delta_time()
		pico = maxf(pico, atm.fogonazo.light_energy)
		if atm.fogonazos > vistos:
			vistos = atm.fogonazos
			tiempos.append(t)
			colores.append(atm.fogonazo.light_color)
			for e in atm.explosiones:
				con_explosion = con_explosion and e.playing
	_comprobar(tiempos.size() == 3 and absf(tiempos[2] - tiempos[1] - 3.0) < 0.25,
			"t2_atmosfera: antes de la cinemática, un fogonazo cada 3 s (CA6)", str(tiempos))
	_comprobar(colores.size() == 3 and colores[0] != colores[1] and colores[0] == colores[2],
			"t2_atmosfera: alterna naranja y violeta (CA6)", str(colores))
	_comprobar(pico > 2.0, "t2_atmosfera: el fogonazo se ve (CA6)", "%.2f" % pico)
	_comprobar(con_explosion, "t2_atmosfera: cada fogonazo suena en los dos emisores (CA6)")
	EstadoJuego.cinematica_foso_vista = true
	await _esperar(0.3)
	var parados := atm.explosiones.all(func(e: AudioStreamPlayer3D) -> bool: return not e.playing)
	_comprobar(not atm.fogonazo.visible and parados, "t2_atmosfera: al empezar la cinemática se apagan fogonazo y explosiones (CA6)")
	_comprobar((luces_sala.get_node(^"Brasero4") as Light3D).visible, "t2_atmosfera: y se encienden los braseros de la sala (CA6)")
	jugador._t_gracia = 0.0
	jugador.vida = 0
	jugador.call(&"_morir")
	await _esperar(6.5)
	var n := atm.fogonazos
	await _esperar(3.5)
	_comprobar(jugador.esta_vivo() and atm.fogonazos == n and not atm.fogonazo.visible,
			"t2_atmosfera: tras morir después de la cinemática, no vuelven (CA6)")
	jugador._t_gracia = 999.0


func _silencio() -> void:
	_comprobar(not atm.silenciado and atm.emisores.size() == 8, "t2_atmosfera: ocho bucles sonando antes del silencio (CA10)", str(atm.emisores.size()))
	tramo.foso.magos_derrotados.emit()
	await _esperar(0.6)
	_comprobar(atm.silenciado and _bajados() == atm.emisores.size(), "t2_atmosfera: al caer el último mago, los bucles callan (CA10)", str(_bajados()))
	await _esperar(1.8)
	_comprobar(atm.silenciado, "t2_atmosfera: siguen callados a los 2,4 s (CA10)")
	await _esperar(2.6)
	_comprobar(not atm.silenciado and _bajados() == 0, "t2_atmosfera: y vuelven (CA10)")


func _bajados() -> int:
	var c := 0
	for e in atm.emisores:
		if e.volume_db < float(e.get_meta(&"base_db")) - 20.0:
			c += 1
	return c
