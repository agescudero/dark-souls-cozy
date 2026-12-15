extends "res://pruebas/piloto/piloto.gd"
## Santuario en greybox (tarea t2-greybox): de la salida de las ruinas del vado a ⑳ andando, sin carga, fundido ni
## atasco, pasando por los desvíos D1, D2 y D3; al final, «Continuará…» y la demo con la esperanza y el oro. Con
## --capturas, una foto desde la cámara de juego por beat.

static var _fase := 0

var nivel: NivelTutorial
var _andado := 0.0  ## s
var _atascos: Array[String] = []
var _caidas: Array[String] = []

## Recorrido en coordenadas locales del santuario; los textos son la foto del beat.
const RUTA := [
	Vector2(12.2, 61), "B01", Vector2(12.5, 54), Vector2(12.5, 49), Vector2(12.5, 46.3), "B02",
	Vector2(14.5, 46.5), Vector2(18, 47), Vector2(23.5, 46.5), Vector2(29, 47), Vector2(34, 47), "B03",
	# D1: la hornacina hundida
	Vector2(38.5, 49), Vector2(40.6, 50.6), Vector2(44, 54.5), Vector2(47.5, 56), Vector2(51, 57), "B04",
	Vector2(47.5, 56), Vector2(44, 54.5), Vector2(40.5, 50.5), Vector2(37, 47), Vector2(33.5, 42),
	Vector2(33, 40), Vector2(33.3, 36), "B05", Vector2(33.5, 32.5), Vector2(31, 28), Vector2(34, 25.5), "B06",
	# D2: la cornisa de las raíces
	Vector2(29, 22), Vector2(26.5, 20.5), Vector2(21, 18), Vector2(15, 18.5), Vector2(11, 21), Vector2(9, 22.5), "B07",
	Vector2(11, 21), Vector2(15, 18.5), Vector2(21, 18), Vector2(26.5, 20.5), Vector2(32, 19), Vector2(40, 17.5),
	Vector2(46, 14.5), "B08", Vector2(53, 15), Vector2(57.5, 18.5), Vector2(62, 25.5), "B09",
	# La rampa del arquero, ida y vuelta
	Vector2(66, 24), Vector2(69, 22), Vector2(69.5, 17.5), Vector2(68.5, 15.8), Vector2(60.3, 15.5),
	Vector2(61.3, 12.5), Vector2(63.5, 11.5), "rampa_arriba", Vector2(61.3, 12.5), Vector2(60.3, 15.5),
	Vector2(68.5, 15.8), Vector2(69.5, 17.5), Vector2(69, 22), Vector2(66.5, 27),
	Vector2(66.5, 31.5), Vector2(68.5, 40.5), Vector2(73.5, 48.5), Vector2(77.5, 50.5), "B10",
	Vector2(80.5, 51.5), Vector2(82, 51.7), Vector2(89, 52), Vector2(89, 47.5), "B11", Vector2(89, 34), "B12",
	Vector2(89, 20), Vector2(89, 16.5), Vector2(87.5, 11), "B14",
	# D3: la galería de los arqueros y su balcón
	Vector2(79, 16.5), Vector2(78.75, 20), Vector2(78.75, 33), "B13", Vector2(78.75, 42.5), "D3_balcon",
	Vector2(78.75, 20), Vector2(79, 16.5), Vector2(92, 13), Vector2(99, 13), Vector2(101.2, 18), Vector2(101.2, 23),
	"B15", Vector2(101.2, 27.5), Vector2(104.5, 27.5), Vector2(105.5, 31.5), "B16", Vector2(111, 30),
	Vector2(111, 21.5), "B17", Vector2(113, 24), "B19", Vector2(113.5, 29), Vector2(117.5, 28.5), Vector2(119.5, 27.5), "B20",
]


func limite_s() -> float:
	return 420.0  ## el santuario entero con sus desvíos son más de tres minutos


func inicio() -> Vector3:
	return Vector3(86, 0.5, 14) if _fase == 0 else Vector3(0, 0, 3)


func guion() -> void:
	Controles.forzado = true
	if _fase == 1:
		await _en_la_demo()
		return
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()  # estos guiones juegan el santuario sin enemigos (los combates, en t2_patio y t2_emboscada)
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED  # la escena del aliado la prueba tutorial_costura
	EstadoJuego.cinematica_ruinas_vista = true
	jugador._t_gracia = 999.0
	EstadoJuego.sumar_esperanza(2)
	EstadoJuego.sumar_oro(7)
	await _esperar(0.3)
	await _andar(_mundo(Vector2(12, 65.5)))
	for paso: Variant in RUTA:
		if paso is Vector2:
			await _andar(_mundo(paso))
		else:
			await _esperar(0.5)  # que la cámara llegue
			await _foto(paso)
	_comprobar(_atascos.is_empty(), "t2_recorrido: llega andando a todos los puntos, hasta ⑳",
			", ".join(_atascos.slice(0, 4)))
	_comprobar(_caidas.is_empty(), "t2_recorrido: siempre con los pies en el suelo del sitio",
			", ".join(_caidas.slice(0, 4)))
	print("t2_recorrido · %.0f s andando, con los tres desvíos" % _andado)
	_comprobar(EstadoJuego.checkpoint_orden == 6, "t2_recorrido: guarda CP3, CP4 y CP5 al pasar",
			"orden %d" % EstadoJuego.checkpoint_orden)
	# ⑱ está en la galería de los magos, adonde no se llega: solo para su foto.
	if _capturas != "":
		var antes := jugador.global_position
		_colocar(_mundo(Vector2(112.5, 15.7)))
		await _esperar(0.5)
		await _foto("B18")
		_colocar(antes)
		await _esperar(0.3)
	var fin := nivel.santuario.fin
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_comprobar(not fin.cruzado and jugador.con_control(), "t2_recorrido: sin fundido ni carga hasta la puerta")
	await _andar_hasta_perder_control(_mundo(Vector2(123, 27.5)))
	await _esperar(0.4)
	_comprobar(fin.cruzado and tr(&"fin_seccion") in interfaz.mensajes().aviso_visible(),
			"t2_recorrido: tras la puerta sale «Continuará…»", interfaz.mensajes().aviso_visible())
	if not fin.cruzado:
		_terminar()
		return
	await _foto("continuara")
	_fase = 1
	# Sin más esperas: al cambiar de escena este nodo desaparece y el guion sigue en la demo.


func _en_la_demo() -> void:
	await _esperar(0.5)
	_fase = 0
	_comprobar(get_tree().current_scene.scene_file_path == "res://escenas/demo.tscn", "t2_recorrido: se carga la demo")
	_comprobar(EstadoJuego.esperanza == 4 and EstadoJuego.oro == 7, "t2_recorrido: con la esperanza (y las dos llamitas) y el oro",
			"%d y %d" % [EstadoJuego.esperanza, EstadoJuego.oro])
	_terminar()


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _andar(destino: Vector3) -> void:
	var antes := Time.get_ticks_msec()
	var tramo := Vector2(destino.x - jugador.global_position.x, destino.z - jugador.global_position.z).length()
	var limite := tramo / 2.0 + 2.0
	var t := 0.0
	while t < limite:
		var d := destino - jugador.global_position
		d.y = 0.0
		if d.length() < 0.3:
			break
		_mover(d.normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var w := Vector2(jugador.global_position.x, jugador.global_position.z)
		var bajo := jugador.global_position.y - nivel.altura_pisable(w)
		if bajo < -0.3 and _caidas.size() < 8:
			_caidas.append("%.2f m bajo el suelo en %s" % [-bajo, _local(w)])
	_mover(Vector3.ZERO)
	_andado += t
	var falta := Vector2(destino.x - jugador.global_position.x, destino.z - jugador.global_position.z).length()
	if falta > 0.5:
		var w := Vector2(destino.x, destino.z)
		_atascos.append("no llega a %s (se queda en %s)" % [_local(w),
				_local(Vector2(jugador.global_position.x, jugador.global_position.z))])
		_colocar(destino)  # para seguir probando el resto
		print("  atasco: %s tras %d ms" % [_atascos[-1], Time.get_ticks_msec() - antes])


func _local(w: Vector2) -> Vector2:
	return (w - Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)).snappedf(0.1)
