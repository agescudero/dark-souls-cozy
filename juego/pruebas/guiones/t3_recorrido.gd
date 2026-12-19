extends "res://pruebas/piloto/piloto.gd"
## La cámara de la llama en greybox (tarea t3-greybox): con la puerta del foso abierta, del final de la sala del foso a ⑩
## y a la línea del «Continuará…» andando, sin carga, fundido ni atasco y siempre con los pies en el suelo; los diez
## Marker3D de los beats; al final, «Continuará…» y la demo con la esperanza y el oro. Con --capturas, una foto por beat.

static var _fase := 0

const ESPERANZA := 3
const ORO := 7
## Recorrido en coordenadas locales del tramo 3; los textos son la foto del beat. Las fotos de ④, ⑥, ⑦ y ⑧ se hacen a un
## paso de donde dice el beat: ahí están la pila y los braseros.
const RUTA := [
	Vector2(8, 43), "B01", Vector2(14, 43), Vector2(20, 42.5), Vector2(20, 39), Vector2(20, 36.6), "B02",
	Vector2(20, 32), Vector2(20, 28), Vector2(20, 26.5), Vector2(21.4, 25), "B03", Vector2(20, 22), Vector2(20, 18.4), "B04",
	Vector2(22.6, 16.5), Vector2(22.4, 14.4), Vector2(20, 12.3), "B05", Vector2(24.5, 13), Vector2(25.3, 12.7), "B06",
	Vector2(25.3, 18), Vector2(25.3, 23.3), "B07", Vector2(20, 24), Vector2(15, 24.4), Vector2(14.7, 23.3), "B08",
	Vector2(15.4, 22.6), "B09", Vector2(18, 20), Vector2(17.6, 14.6), Vector2(20, 11), Vector2(20, 8.8), Vector2(20, 7.6), "B10",
	Vector2(20, 7.2),
]

var nivel: NivelTutorial
var _andado := 0.0  ## s
var _atascos: Array[String] = []
var _caidas: Array[String] = []


func limite_s() -> float:
	return 240.0


func inicio() -> Vector3:
	return _mundo(Vector2(2.5, 43)) if _fase == 0 else Vector3(0, 0, 3)


func guion() -> void:
	Controles.forzado = true
	if _fase == 1:
		await _en_la_demo()
		return
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()  # sin actores y con la puerta abierta
	nivel.camara.apagar_combate()  # sin jefe ni sellos: aquí solo se prueba el recorrido
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	jugador._t_gracia = 999.0
	EstadoJuego.sumar_esperanza(ESPERANZA)
	EstadoJuego.sumar_oro(ORO)
	_colocar(_mundo(Vector2(2.5, 43)))
	await _esperar(0.3)
	_comprobar(nivel.santuario.puerta.esta_abierta, "t3_recorrido: la puerta del foso está abierta")
	_marcadores()
	var escena := get_tree().current_scene
	var orden := EstadoJuego.checkpoint_orden
	for paso: Variant in RUTA:
		if paso is Vector2:
			await _andar(_mundo(paso))
		else:
			await _esperar(0.5)  # que la cámara llegue
			await _foto(paso)
	_comprobar(_atascos.is_empty(), "t3_recorrido: llega andando a todos los puntos, de la puerta a ⑩",
			", ".join(_atascos.slice(0, 4)))
	_comprobar(_caidas.is_empty(), "t3_recorrido: siempre con los pies en el suelo del sitio", ", ".join(_caidas.slice(0, 4)))
	print("t3_recorrido · %.0f s andando" % _andado)
	_comprobar(get_tree().current_scene == escena and jugador.con_control() and not nivel.camara.fin.cruzado,
			"t3_recorrido: sin carga, fundido ni «Continuará…» hasta ⑩")
	_comprobar(EstadoJuego.checkpoint_orden == orden, "t3_recorrido: no hay checkpoint nuevo", "%d → %d" % [orden, EstadoJuego.checkpoint_orden])
	# Detrás del arco, hasta la línea del «Continuará…» (z = 5, de x = 18 a x = 22).
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	await _andar_hasta_perder_control(_mundo(Vector2(20, 3.5)))
	await _esperar(0.4)
	_comprobar(nivel.camara.fin.cruzado and tr(&"fin_seccion") in interfaz.mensajes().aviso_visible(),
			"t3_recorrido: tras el arco sale «Continuará…»", interfaz.mensajes().aviso_visible())
	if not nivel.camara.fin.cruzado:
		_terminar()
		return
	await _foto("continuara")
	_fase = 1
	# Sin más esperas: al cambiar de escena este nodo desaparece y el guion sigue en la demo.


func _en_la_demo() -> void:
	await _esperar(0.5)
	_fase = 0
	_comprobar(get_tree().current_scene.scene_file_path == "res://escenas/demo.tscn", "t3_recorrido: se carga la demo")
	_comprobar(EstadoJuego.esperanza == ESPERANZA and EstadoJuego.oro == ORO, "t3_recorrido: con la esperanza y el oro",
			"%d y %d" % [EstadoJuego.esperanza, EstadoJuego.oro])
	_terminar()


## Los diez Marker3D están donde dice el diseño, a la altura del suelo.
func _marcadores() -> void:
	var tramo := nivel.camara
	for nombre: StringName in MapaCamara.BEATS:
		var m := tramo.get_node_or_null(NodePath(String(nombre))) as Marker3D
		if not m:
			_comprobar(false, "t3_recorrido: existe el marcador %s" % nombre)
			continue
		var p: Vector2 = MapaCamara.BEATS[nombre]
		var w := p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
		var bien := Vector2(m.global_position.x, m.global_position.z).distance_to(w) < 0.01 \
				and absf(m.global_position.y - nivel.altura_pisable(w)) < 0.1
		_comprobar(bien, "t3_recorrido: %s está en %s, a ras de suelo" % [nombre, p], str(m.global_position))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if nivel else 8.5, w.y)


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
	return (w - Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)).snappedf(0.1)
