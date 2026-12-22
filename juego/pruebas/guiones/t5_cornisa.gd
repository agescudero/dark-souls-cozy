extends "res://pruebas/piloto/piloto.gd"
## Los de las tabas (tarea t5-tabas-vigia, beat ④): trotando por la cornisa no se enteran (distraídos; sin distraer, sí);
## juegan y los huesecillos saltan; saltar a su lado sin atacar les alerta; el ataque en caída desde la cornisa mata a uno
## de un golpe aunque aterrizar haga ruido; el reinicio los devuelve. Con --capturas, fotos y fotogramas de la partida.

const BORDE := 37.6  ## x (local) desde la que se salta

var nivel: NivelTutorial
var enc: EncuentrosDescenso
var _furtivos := 0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(33, 156), MapaDescenso.ALTURA_CORNISA)


func _mundo(p: Vector2, y := INF) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if y == INF else y, w.y)


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	enc = nivel.descenso.encuentros
	for e: Esqueleto in enc.tabas:
		e.golpe_furtivo.connect(func() -> void: _furtivos += 1)
	await _esperar(0.6)
	_al_empezar()
	await _trotar_por_la_cornisa()
	await _partida()
	await _sin_distraer()
	await _saltar_sin_atacar()
	await _caida()
	await _sobre_la_cabeza()
	_terminar()


func _al_empezar() -> void:
	var bien := enc.tabas.size() == 2
	for e: Esqueleto in enc.tabas:
		bien = bien and e.esta_desprevenido() and e.distraido and not e.con_escudo and e.vida == 3 \
				and e.zona == &"t5_corrillo" and sorteo_de_escena[e]
	_comprobar(bien, "t5_cornisa: dos en las tabas, sin escudo, distraídos, desprevenidos y con sorteo de esperanza")


## Devuelve todo a su sitio y espera a que se asiente.
func _reiniciar() -> void:
	_colocar(_mundo(Vector2(33, 156), MapaDescenso.ALTURA_CORNISA))
	jugador.vida = jugador.vida_max()
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.8)


func _trotar() -> void:
	_colocar(_mundo(Vector2(BORDE, 149.6), MapaDescenso.ALTURA_CORNISA))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(BORDE, 156), MapaDescenso.ALTURA_CORNISA), 0.3, 4.0)
	await _ir_a(_mundo(Vector2(BORDE, 150), MapaDescenso.ALTURA_CORNISA), 0.3, 4.0)
	await _esperar(0.4)


func _desprevenidos() -> bool:
	return enc.tabas[0].esta_desprevenido() and enc.tabas[1].esta_desprevenido()


func _trotar_por_la_cornisa() -> void:
	await _trotar()
	_comprobar(_desprevenidos(), "t5_cornisa: trotando por el borde de la cornisa no se enteran")


func _partida() -> void:
	_colocar(_mundo(Vector2(BORDE, 153.4), MapaDescenso.ALTURA_CORNISA))
	var antes := enc.partida.lanzamientos
	var t := 0.0
	while enc.partida.lanzamientos == antes and t < 7.0:
		await _esperar(0.1)
		t += 0.1
	_comprobar(enc.partida.lanzamientos > antes, "t5_cornisa: juegan: alguien lanza en menos de 7 s", "%.1f s" % t)
	_comprobar(enc.tabas.all(func(e: Esqueleto) -> bool: return String(e.anim.accion).begins_with("jugar_tabas")) \
			and enc.partida.armas.all(func(a: ArmasDejadas) -> bool: return a.dejadas),
			"t5_cornisa: juegan sentados y con las armas en el suelo", str(enc.tabas.map(func(e: Esqueleto) -> StringName: return e.anim.accion)))
	var alto := func(e: Esqueleto) -> float:
		return (e.modelo.find_child("cabeza", true, false) as Node3D).global_position.y - e.global_position.y
	var sentados: Array = enc.tabas.map(alto)
	var de_pie: float = alto.call(enc.vigia)
	print("alto de la cabeza: sentados ", sentados, ", de pie ", de_pie)
	_comprobar(sentados.all(func(y: float) -> bool: return y < de_pie - 0.07), "t5_cornisa: sentados, la cabeza queda más baja",
			"%s frente a %.2f" % [str(sentados), de_pie])
	if _capturas != "":
		for i in 18:
			await _foto("tabas")
			await _esperar(0.08)


func _sin_distraer() -> void:
	for e: Esqueleto in enc.tabas:
		e.distraido = false
	await _trotar()
	_comprobar(not _desprevenidos(), "t5_cornisa: sin estar distraídos, le oyen trotar")
	var antes := enc.partida.lanzamientos
	await _esperar(5.5)
	_comprobar(enc.partida.lanzamientos == antes, "t5_cornisa: alertados, se acaba la partida")
	_comprobar(enc.partida.armas.all(func(a: ArmasDejadas) -> bool: return not a.dejadas) and enc.tabas.all(
			func(e: Esqueleto) -> bool: return not String(e.anim.accion).begins_with("jugar_tabas")),
			"t5_cornisa: alertados, se levantan y recuperan las armas")
	for e: Esqueleto in enc.tabas:
		e.distraido = true
	await _reiniciar()
	_comprobar(_desprevenidos() and enc.partida.jugando(), "t5_cornisa: el reinicio del mundo los devuelve a jugar")


## Corre desde la cornisa hacia «destino», salta en el borde y, si «atacando», alza la espada en el aire.
func _saltar_abajo(destino: Vector2, atacando: bool) -> void:
	var desde := Vector2(35.0, destino.y)
	_colocar(_mundo(desde, MapaDescenso.ALTURA_CORNISA))
	await _esperar(0.4)
	var hacia := _mundo(destino) - jugador.global_position
	hacia.y = 0.0
	var x_borde := _mundo(Vector2(BORDE, desde.y), 0.0).x
	var t := 0.0
	while jugador.global_position.x < x_borde - 0.25 and t < 3.0:
		_mover(hacia.normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_press(&"saltar")
	for i in 10:
		await get_tree().physics_frame
	Input.action_release(&"saltar")
	if atacando:
		Input.action_press(&"atacar")
		await get_tree().physics_frame
		Input.action_release(&"atacar")
	t = 0.0
	while not jugador.is_on_floor() and t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(0.8)


func _saltar_sin_atacar() -> void:
	await _saltar_abajo(MapaDescenso.TABA_1, false)
	await _esperar(0.4)
	_comprobar(not _desprevenidos(), "t5_cornisa: saltar a su lado sin atacar les alerta", _donde())
	await _reiniciar()


func _donde() -> String:
	var j := jugador.global_position - Vector3(MapaDescenso.DESPLAZAMIENTO.x, 0, MapaDescenso.DESPLAZAMIENTO.z)
	var t: Array[String] = []
	for e: Esqueleto in enc.tabas:
		t.append("%s vida %d a %.2f m" % [e.name, e.vida, Vector2(e.global_position.x - jugador.global_position.x,
				e.global_position.z - jugador.global_position.z).length()])
	return "caballero en (%.1f, %.1f) y %.2f; %s; furtivos %d" % [j.x, j.z, j.y, ", ".join(t), _furtivos]


func _caida() -> void:
	_furtivos = 0
	await _saltar_abajo(MapaDescenso.TABA_1, true)
	await _foto("tabas_tras_la_caida")
	var muertos := enc.tabas.filter(func(e: Esqueleto) -> bool: return e.estado == Enemigo.Estado.MUERTO).size()
	_comprobar(muertos >= 1 and _furtivos >= 1, "t5_cornisa: el ataque en caída desde la cornisa mata a uno de un golpe furtivo",
			_donde())
	await _reiniciar()
	_comprobar(_desprevenidos() and enc.tabas[0].vida == 3 and enc.tabas[1].vida == 3,
			"t5_cornisa: el reinicio revive al que murió")


## Desde el pilar, justo encima de la cabeza de uno: acierta y nadie se queda subido en nadie.
func _sobre_la_cabeza() -> void:
	_furtivos = 0
	var taba := enc.tabas[0]
	_colocar(_mundo(Vector2(40.4, 152.0), 7.85))
	await _esperar(0.4)
	_mover((taba.global_position - jugador.global_position) * Vector3(1, 0, 1) * 0.6)
	Input.action_press(&"saltar")
	for i in 10:
		await get_tree().physics_frame
	Input.action_release(&"saltar")
	Input.action_press(&"atacar")
	await get_tree().physics_frame
	Input.action_release(&"atacar")
	_mover(Vector3.ZERO)
	await _esperar(1.4)
	_comprobar(_furtivos >= 1 and taba.estado == Enemigo.Estado.MUERTO
			and absf(jugador.global_position.y - _mundo(MapaDescenso.TABA_1).y) < 0.15,
			"t5_cornisa: cayendo encima de su cabeza también acierta, y acaba en el suelo", _donde())
	await _reiniciar()
