extends "res://pruebas/piloto/piloto.gd"
## Rendimiento de la aldea (tarea kit-poblado; manual, solo con ventana): tres sitios × tres zooms a 1920 × 1080, sin
## vsync ni tope de fps, con los 21 vecinos. Mide ms por fotograma (medio y percentil 99), órdenes de dibujo, triángulos
## (cifra del motor, sombras incluidas) y memoria de vídeo. Si hay nodos del grupo «kit_poblado», mide además, con los
## vecinos quietos, con ellos a la vista y ocultos (lo que cuesta el kit por sí solo). Cada punto se mide PASADAS veces y
## vale la mediana; con el PC libre, el p99 no pasa de P99_MAXIMO en ninguno. Con --etiqueta=<t> guarda la tabla en
## tasks/aligerar-vecinos/recursos/mediciones_<t>.txt; con --capturas=<carpeta>, una foto <t>_<sitio>_<zoom>.png.
##   Godot_..._console.exe --path juego -- --piloto --guion=aldea_rendimiento --etiqueta=antes --capturas=<carpeta>

const SITIOS := [["oeste", Vector3(-15.0, 0, -21.0)], ["centro", Vector3(0.0, 0, -21.0)], ["este", Vector3(13.5, 0, -22.0)]]
const ZOOMS := [["cerca", CamaraIso.Zoom.CERCA], ["normal", CamaraIso.Zoom.NORMAL], ["lejos", CamaraIso.Zoom.LEJOS]]
const SEGUNDOS := 5.0
const SEGUNDOS_SIN_KIT := 2.0
const PAREJAS := 7  ## veces que se alterna con kit y sin kit en cada punto
const MS_DE_MAS := 1.0  ## ms medios que puede añadir el kit (la aldea ya no llega a 60 fps sin él: tarea aparte)
const DRAWS_DE_MAS := 30
const TRIANGULOS_DE_MAS := 40000
const PASADAS := 3  ## veces que se mide cada punto; vale la mediana (tarea aligerar-vecinos)
const P99_MAXIMO := 16.6  ## ms: 60 fps
const DRAWS_QUIETOS := 1550  ## órdenes de dibujo como mucho en el centro, zoom normal, con los vecinos quietos

var _etiqueta := "ahora"


func limite_s() -> float:
	return 900.0  # nueve puntos con tres pasadas y el coste del kit


func inicio() -> Vector3:
	return Vector3(0.0, 0, -21.0)


func guion() -> void:
	Controles.forzado = true
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--etiqueta="):
			_etiqueta = a.trim_prefix("--etiqueta=")
	if DisplayServer.get_name() == "headless":
		print("aldea_rendimiento: sin ventana no se mide")
		_terminar()
		return
	seed(1234)  # los vecinos hacen lo mismo en cada pasada
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--muestra="):  # solo tres fotos (una por zoom) con el caballero en «x,z»; no mide
			var xz := a.trim_prefix("--muestra=").split(",")
			await _muestra(Vector3(float(xz[0]), 0, float(xz[1])))
			_terminar()
			return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_position(DisplayServer.screen_get_position())
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _esperar(3.0)  # que carguen las texturas y los vecinos echen a andar
	var lineas: Array[String] = ["ventana %s · %s · %s" % [DisplayServer.window_get_size(), RenderingServer.get_video_adapter_name(),
			Time.get_date_string_from_system()],
			"sitio   zoom    ms_medio  ms_p99  draws  triangulos  video_MB | lo que cuesta el kit: ms draws triangulos || sin vecinos: draws triangulos"]
	var coste := [0.0, 0, 0]  # lo máximo que añade el kit: ms, órdenes de dibujo y triángulos
	var lentos: Array[String] = []  # puntos cuyo p99 no llega a 60 fps
	for sitio: Array in SITIOS:
		for zoom: Array in ZOOMS:
			_colocar(sitio[1])
			jugador.camara.forzar_nivel(zoom[1])
			await _esperar(1.5)
			var m := await _medir_mediana()
			if m["p99"] > P99_MAXIMO:
				lentos.append("%s %s %.1f ms" % [sitio[0], zoom[0], m["p99"]])
			var linea := "%-7s %-7s %8.2f %7.2f %6d %11d %9.1f" % [sitio[0], zoom[0], m["medio"], m["p99"], m["draws"],
					m["triangulos"], m["video"]]
			await _guardar_foto("%s_%s_%s" % [_etiqueta, sitio[0], zoom[0]])
			var kit := get_tree().get_nodes_in_group(&"kit_poblado")
			if not kit.is_empty():
				# con los vecinos quietos, lo único que cambia entre las dos medidas es el kit
				var vecinos := get_parent().get_node(^"Aldeanos")
				vecinos.process_mode = Node.PROCESS_MODE_DISABLED
				# alternando varias veces y quedándose con la diferencia del medio: un tirón del PC no decide
				var diferencias: Array[float] = []
				var con := {}
				var sin := {}
				for _vez in PAREJAS:
					con = await _medir(1.0)
					for n: Node in kit:
						(n as Node3D).visible = false
					sin = await _medir(1.0)
					for n: Node in kit:
						(n as Node3D).visible = true
					diferencias.append(con["medio"] - sin["medio"])
				vecinos.process_mode = Node.PROCESS_MODE_INHERIT
				diferencias.sort()
				var d_ms: float = diferencias[PAREJAS / 2]
				var d_draws: int = con["draws"] - sin["draws"]
				var d_tri: int = con["triangulos"] - sin["triangulos"]
				linea += " | %+6.2f %+5d %+7d" % [d_ms, d_draws, d_tri]
				coste = [maxf(coste[0], d_ms), maxi(coste[1], d_draws), maxi(coste[2], d_tri)]
			# sin los vecinos (se mueven y tapan la diferencia): la aldea de antes y la de después, comparables
			var gente := get_parent().get_node(^"Aldeanos") as Node3D
			gente.visible = false
			var solos := await _medir(1.0)
			gente.visible = true
			linea += " || %6d %11d" % [solos["draws"], solos["triangulos"]]
			lineas.append(linea)
			print(linea)
	await _desglose(lineas)
	var carpeta := ProjectSettings.globalize_path("res://tasks/aligerar-vecinos/recursos")
	DirAccess.make_dir_recursive_absolute(carpeta)
	var f := FileAccess.open("%s/mediciones_%s.txt" % [carpeta, _etiqueta], FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()
	_comprobar(coste[0] <= MS_DE_MAS and coste[1] <= DRAWS_DE_MAS and coste[2] <= TRIANGULOS_DE_MAS,
			"aldea_rendimiento: el kit añade como mucho 1 ms, 30 órdenes de dibujo y 40.000 triángulos",
			"%.2f ms, %d, %d" % coste)
	_comprobar(lentos.is_empty(), "aldea_rendimiento: p99 ≤ 16,6 ms en los tres sitios y zooms", ", ".join(lentos))
	_colocar(SITIOS[1][1])
	jugador.camara.forzar_nivel(CamaraIso.Zoom.NORMAL)
	get_parent().get_node(^"Aldeanos").process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(1.5)
	var quietos: int = (await _medir(1.0))["draws"]
	_comprobar(quietos <= DRAWS_QUIETOS,
			"aldea_rendimiento: en el centro, con los vecinos quietos, ≤ %d órdenes de dibujo" % DRAWS_QUIETOS, "%d" % quietos)
	_terminar()


## PASADAS medidas seguidas: la mediana de los ms medios y del p99 (un tirón del PC no decide).
func _medir_mediana() -> Dictionary:
	var medios: Array[float] = []
	var p99: Array[float] = []
	var m := {}
	for _i in PASADAS:
		m = await _medir(SEGUNDOS)
		medios.append(m["medio"])
		p99.append(m["p99"])
	medios.sort()
	p99.sort()
	m["medio"] = medios[PASADAS / 2]
	m["p99"] = p99[PASADAS / 2]
	return m


func _muestra(donde: Vector3) -> void:
	_colocar(donde)
	await _esperar(4.0)
	for zoom: Array in ZOOMS:
		jugador.camara.forzar_nivel(zoom[1])
		await _esperar(1.2)
		await _guardar_foto("%s_%s" % [_etiqueta, zoom[0]])


## De dónde sale el coste, en el centro con el zoom normal: se quita cada cosa y se vuelve a medir.
func _desglose(lineas: Array[String]) -> void:
	_colocar(SITIOS[1][1])
	jugador.camara.forzar_nivel(CamaraIso.Zoom.NORMAL)
	await _esperar(1.5)
	lineas.append("desglose (centro, normal):  ms_medio  draws  triangulos")
	var escena := get_parent()
	var sol := escena.get_node(^"Sol") as DirectionalLight3D
	var casos := [["todo", []], ["sin vecinos", [escena.get_node(^"Aldeanos")]],
			["sin PobladoAldea", [escena.get_node(^"PobladoAldea")]], ["sin sombra del sol", []]]
	for caso: Array in casos:
		for n: Node3D in caso[1]:
			n.visible = false
		sol.shadow_enabled = caso[0] != "sin sombra del sol"
		var m := await _medir(SEGUNDOS_SIN_KIT)
		for n: Node3D in caso[1]:
			n.visible = true
		var linea := "  %-24s %8.2f %6d %11d" % [caso[0], m["medio"], m["draws"], m["triangulos"]]
		lineas.append(linea)
		print(linea)
	sol.shadow_enabled = true


func _medir(segundos: float) -> Dictionary:
	await get_tree().process_frame
	var tiempos := PackedFloat32Array()
	var draws := 0.0
	var triangulos := 0.0
	var antes := Time.get_ticks_usec()
	var fin := antes + int(segundos * 1e6)
	while antes < fin:
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		tiempos.append((ahora - antes) / 1000.0)
		antes = ahora
		draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		triangulos += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var n := tiempos.size()
	var total := 0.0
	for t: float in tiempos:
		total += t
	tiempos.sort()
	return {"medio": total / n, "p99": tiempos[mini(n - 1, int(n * 0.99))], "draws": roundi(draws / n),
			"triangulos": roundi(triangulos / n),
			"video": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0}


func _guardar_foto(nombre: String) -> void:
	if _capturas == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_capturas, nombre])
