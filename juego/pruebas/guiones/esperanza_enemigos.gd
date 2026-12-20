extends "res://pruebas/piloto/piloto.gd"
## Los enemigos sueltan esperanza al morir (tarea esperanza-enemigos), en la demo. El piloto apaga el sorteo de todos los
## enemigos al empezar (azar = guiones intermitentes); aquí se enciende en los que se prueban y se controla con el
## contador (el seguro a punto = premio seguro; probabilidad 0 = dado perdido).
##   - CA4: los 13 enemigos de la demo tienen el sorteo encendido y la probabilidad de su tipo.
##   - CA5: golpe mortal con el seguro a punto: una llamita junto al cuerpo, no antes de 0,8 s, que se recoge y suma 1;
##     revivido y vuelto a matar, vuelve a sortear.
##   - CA3: morir el caballero no toca el contador.
##   - CA6: morir_ya() y el sorteo apagado no sueltan nada ni mueven el contador.
##   - CA7: dos muertes a la vez con el contador en 3 y el dado perdido: la primera no da, la segunda cobra el seguro.
##   - CA8: al foso de las ruinas, empujado vivo o muerto de un golpe: la llamita sale sobre suelo, a ≥ 0,3 m del borde.
##   - CA9: la llamita del arquero y la de un mago quedan sobre su pilar y se pueden recoger.
##   - CA10: un jefe suelta una sola llamita grande que suma 3.
##   - CA11: la primera llamita de la partida saca su mensaje en la demo; la segunda, no.
## Se ejecuta en las ruinas; el caballero espera en la sala de inicio, lejos de todo, salvo cuando recoge.

const ESQUELETO := "res://escenas/esqueleto.tscn"
const SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"
const LEJOS := Vector3(0, 0, 14)
## Los 13 de la demo: ruta desde la escena → probabilidad esperada.
const LOS_13 := {
	"Esqueleto": 0.3, "Esqueleto2": 0.3, "Esqueleto3": 0.3, "Arquero": 0.3,
	"Cripta/Quieto": 0.3, "Cripta/Vigia": 0.3,
	"Arena/SinEscudo1": 0.25, "Arena/SinEscudo2": 0.25, "Arena/SinEscudo3": 0.25, "Arena/SinEscudo4": 0.25,
	"Arena/SinEscudo5": 0.25, "Arena/MagoIzq": 0.5, "Arena/MagoDer": 0.5,
}

var _creados: Array[Node] = []


func limite_s() -> float:
	return 200.0


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()
	await _los_13()
	_encender_sorteo()
	_apartar_los_de_la_escena()
	await _esperar(0.3)
	await _seguro_y_recogida()
	await _sin_sorteo()
	await _dos_a_la_vez()
	await _foso()
	await _pilares()
	await _jefe()
	await _mensaje_primera()
	await _caballero_muere()
	for n: Node in _creados:
		if is_instance_valid(n):
			n.queue_free()
	_terminar()


# --- Utilidades ------------------------------------------------------------------------------------------------

func _nuevo(escena: String, p: Vector3, prob: float, jefe := false) -> Enemigo:
	var e := (load(escena) as PackedScene).instantiate() as Enemigo
	e.suelta_esperanza = true
	e.prob_esperanza = prob
	e.jefe = jefe
	e.sigilo = false
	e.position = p
	get_parent().add_child(e)
	_creados.append(e)
	return e


func _matar(e: Enemigo, desde: Vector3, empuje := -1.0, dano := 9) -> void:
	var g := Golpe.new(desde, 1.0, dano)
	g.empuje_m = empuje
	e.recibir_golpe(g)


func _llamas() -> Array[LlamaEsperanza]:
	var r: Array[LlamaEsperanza] = []
	for n: Node in get_tree().get_nodes_in_group(&"llamas_esperanza"):
		if not n.is_queued_for_deletion() and not (n as LlamaEsperanza).esta_recogida():
			r.append(n as LlamaEsperanza)
	return r


func _borrar_llamas() -> void:
	for l: LlamaEsperanza in _llamas():
		l.queue_free()
	await get_tree().physics_frame


## Prepara una prueba: contador a «sin_premio», sin esperanza, sin llamitas, el caballero lejos.
func _preparar(sin_premio := 0) -> void:
	EstadoJuego.reiniciar_partida()
	EstadoJuego.muertes_sin_esperanza = sin_premio
	await _borrar_llamas()
	_colocar(LEJOS)
	_mover(Vector3.ZERO)
	await _esperar(0.2)


## Segundos hasta que aparece una llamita (−1 si no sale en «limite»).
func _hasta_llama(limite := 4.0) -> float:
	var t := 0.0
	while t < limite:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not _llamas().is_empty():
			return t
	return -1.0


## Foto de la llamita desde la cámara de juego, con el caballero a unos 4 m (fuera del imán). Solo con --capturas.
func _foto_llama(l: LlamaEsperanza, nombre: String) -> void:
	if not l or not is_instance_valid(l):
		return
	EstadoJuego.esperanza_vista = true  # sin el mensaje tapando la foto
	_colocar(l.global_position + Vector3(2.0, 0, 2.0) + Vector3.DOWN * l.global_position.y)
	await _esperar(0.5)
	await _foto(nombre)


## El caballero se planta junto a la llamita y espera a que la recoja. Devuelve si se recogió.
func _recoger(l: LlamaEsperanza, desde := Vector3(1.2, 0, 0)) -> bool:
	var p := l.global_position
	_colocar(Vector3(p.x, p.y, p.z) + desde)
	var t := 0.0
	while is_instance_valid(l) and not l.esta_recogida() and t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return not is_instance_valid(l) or l.esta_recogida()


func _apartar_los_de_la_escena() -> void:
	for ruta: String in LOS_13:
		var e := get_parent().get_node(ruta) as Enemigo
		_apartar(e)


# --- CA4 ------------------------------------------------------------------------------------------------------

func _los_13() -> void:
	var encendidos := 0
	for e: Enemigo in sorteo_de_escena:
		if sorteo_de_escena[e]:
			encendidos += 1
	_comprobar(encendidos == 13, "esperanza_enemigos: los 13 enemigos de la demo traen el sorteo encendido", str(encendidos))
	_comprobar(sorteo_de_escena.size() == 13, "esperanza_enemigos: y no hay más enemigos en la demo", str(sorteo_de_escena.size()))
	for ruta: String in LOS_13:
		var e := get_parent().get_node(ruta) as Enemigo
		_comprobar(sorteo_de_escena.get(e, false) == true and is_equal_approx(e.prob_esperanza, LOS_13[ruta]),
				"esperanza_enemigos: %s sortea con la probabilidad de su tipo (%s)" % [ruta, LOS_13[ruta]],
				"%s / %.2f" % [sorteo_de_escena.get(e, false), e.prob_esperanza])
		_comprobar(e.cantidad_esperanza == 1 and not e.jefe, "esperanza_enemigos: %s suelta 1 y no es jefe" % ruta)


# --- CA5 ------------------------------------------------------------------------------------------------------

func _seguro_y_recogida() -> void:
	await _preparar(4)
	var e := _nuevo(ESQUELETO, Vector3(0, 0, 1.0), 0.0)
	await _esperar(0.3)
	_matar(e, Vector3(0, 0, 2.0))
	_comprobar(EstadoJuego.muertes_sin_esperanza == 0, "esperanza_enemigos: con el seguro a punto, la muerte lo cobra y el contador vuelve a 0")
	await get_tree().physics_frame
	_comprobar(_llamas().is_empty(), "esperanza_enemigos: la llamita no sale en el golpe mortal")
	var t := await _hasta_llama()
	_comprobar(t >= 0.75, "esperanza_enemigos: la llamita sale a los ≥ 0,8 s del golpe", "%.2f s" % t)
	var llamas := _llamas()
	_comprobar(llamas.size() == 1, "esperanza_enemigos: sale una sola llamita", str(llamas.size()))
	if llamas.is_empty():
		return
	var l := llamas[0]
	var d := Vector2(l.global_position.x - e.global_position.x, l.global_position.z - e.global_position.z).length()
	_comprobar(d < 1.5, "esperanza_enemigos: sale junto al cuerpo", "%.2f m" % d)
	_comprobar(l.valor == 1 and is_equal_approx(l.escala_base, 1.0), "esperanza_enemigos: la normal vale 1 y no es grande")
	await _foto_llama(l, "llamita_de_esqueleto")
	var ok := await _recoger(l)
	_comprobar(ok and EstadoJuego.esperanza == 1, "esperanza_enemigos: se recoge y suma 1", "esperanza %d" % EstadoJuego.esperanza)
	# Revivido y vuelto a matar: sortea otra vez (dado perdido: el contador sube a 1).
	_colocar(LEJOS)
	e.revivir()
	await _esperar(0.3)
	_matar(e, Vector3(0, 0, 2.0))
	_comprobar(EstadoJuego.muertes_sin_esperanza == 1, "esperanza_enemigos: revivido y muerto de nuevo, vuelve a sortear",
			"contador %d" % EstadoJuego.muertes_sin_esperanza)
	await _esperar(3.0)
	_comprobar(_llamas().is_empty(), "esperanza_enemigos: con el dado perdido (y sin seguro) no sale llamita")
	# Revivido antes de que salga su llamita: sale igual, junto al cuerpo muerto, no en su puesto.
	await _preparar(4)
	e.revivir()
	await _esperar(0.3)
	e.global_position = Vector3(1.5, 0, -0.5)
	e.cambiar_puesto(Vector3(-3, 0, 1.0))
	_matar(e, Vector3(1.5, 0, 0.5))
	await get_tree().physics_frame
	e.revivir()  # el memorial lo devuelve a su puesto antes de que salga la llamita
	t = await _hasta_llama()
	llamas = _llamas()
	_comprobar(t >= 0.0 and llamas.size() == 1 and llamas[0].global_position.distance_to(Vector3(1.5, 0, -0.5)) < 1.5,
			"esperanza_enemigos: revivido antes de que salga, la llamita sale donde cayó el cuerpo, no en su puesto",
			"%.2f s, %s" % [t, llamas[0].global_position if not llamas.is_empty() else "ninguna"])
	await _borrar_llamas()


# --- CA6 ------------------------------------------------------------------------------------------------------

func _sin_sorteo() -> void:
	await _preparar(4)
	var guion_ := _nuevo(ESQUELETO, Vector3(0, 0, 1.0), 1.0)
	guion_.morir_ya()
	var apagado := _nuevo(ESQUELETO, Vector3(2, 0, 1.0), 1.0)
	apagado.suelta_esperanza = false
	_matar(apagado, Vector3(2, 0, 2.0))
	await _esperar(3.0)
	_comprobar(_llamas().is_empty(), "esperanza_enemigos: morir_ya() y el sorteo apagado no sueltan llamita")
	_comprobar(EstadoJuego.muertes_sin_esperanza == 4, "esperanza_enemigos: ni mueven el contador (con el seguro a punto)",
			str(EstadoJuego.muertes_sin_esperanza))


# --- CA7 ------------------------------------------------------------------------------------------------------

func _dos_a_la_vez() -> void:
	await _preparar(3)
	var a := _nuevo(SIN_ESCUDO, Vector3(-1.0, 0, 1.0), 0.0)
	var b := _nuevo(SIN_ESCUDO, Vector3(1.0, 0, 1.0), 0.0)
	await _esperar(0.3)
	_matar(a, Vector3(-1.0, 0, 2.0))
	_comprobar(EstadoJuego.muertes_sin_esperanza == 4, "esperanza_enemigos: la primera muerte (dado perdido) deja el contador en 4",
			str(EstadoJuego.muertes_sin_esperanza))
	_matar(b, Vector3(1.0, 0, 2.0))
	_comprobar(EstadoJuego.muertes_sin_esperanza == 0, "esperanza_enemigos: la segunda, en el mismo fotograma, cobra el seguro",
			str(EstadoJuego.muertes_sin_esperanza))
	await _esperar(3.0)
	var llamas := _llamas()
	_comprobar(llamas.size() == 1, "esperanza_enemigos: solo sale una llamita de las dos muertes", str(llamas.size()))
	if not llamas.is_empty():
		_comprobar(llamas[0].global_position.x > 0.0, "esperanza_enemigos: y es la del segundo, que cobró el seguro",
				str(llamas[0].global_position))
	await _borrar_llamas()


# --- CA8 ------------------------------------------------------------------------------------------------------

## ¿Está la llamita sobre suelo, a ≥ 0,3 m del borde?
func _sobre_suelo(l: LlamaEsperanza) -> bool:
	return AparicionEsperanza.es_pisable(get_viewport().world_3d, Vector3(l.global_position.x, 0, l.global_position.z), 0.0, null)


func _foso() -> void:
	for caso: String in ["empujado vivo", "muerto que resbala"]:
		await _preparar(4)
		var e := _nuevo(ESQUELETO, Vector3(0, 0, -1.4), 0.0)
		await _esperar(0.3)
		if caso == "empujado vivo":
			_matar(e, Vector3(0, 0, -0.4), 1.5, 1)
		else:
			_matar(e, Vector3(0, 0, -0.4), 1.5, 9)
		var t := await _hasta_llama(6.0)
		var llamas := _llamas()
		_comprobar(t >= 0.0 and llamas.size() == 1, "esperanza_enemigos: foso, %s: sale una llamita" % caso, "%.2f s" % t)
		if llamas.is_empty():
			continue
		var p := llamas[0].global_position
		_comprobar(_sobre_suelo(llamas[0]), "esperanza_enemigos: foso, %s: la llamita está sobre suelo pisable a ≥ 0,3 m del borde" % caso,
				str(p))
		_comprobar(absf(p.z - (-3.0)) > 0.8, "esperanza_enemigos: foso, %s: no queda sobre el vacío del foso (z %.2f)" % [caso, p.z])
		await _foto_llama(llamas[0], "llamita_foso_" + caso.replace(" ", "_"))
		var ok := await _recoger(llamas[0])
		_comprobar(ok, "esperanza_enemigos: foso, %s: se puede recoger" % caso)
		await _borrar_llamas()


# --- CA9 ------------------------------------------------------------------------------------------------------

func _pilares() -> void:
	for ruta: String in ["Arquero", "Arena/MagoIzq"]:
		await _preparar(4)
		var e := get_parent().get_node(ruta) as Enemigo
		e.process_mode = Node.PROCESS_MODE_INHERIT
		e.visible = true
		e.suelta_esperanza = true
		e.prob_esperanza = 0.0
		var alto := e.global_position.y
		_matar(e, e.global_position + Vector3(1, 0, 1))
		var t := await _hasta_llama(6.0)
		var llamas := _llamas()
		_comprobar(t >= 0.0 and llamas.size() == 1, "esperanza_enemigos: %s sobre su pilar suelta una llamita" % ruta, "%.2f s" % t)
		if llamas.is_empty():
			continue
		var l := llamas[0]
		_comprobar(absf(l.global_position.y - alto) < 0.6, "esperanza_enemigos: %s: la llamita queda arriba, en su pilar" % ruta,
				"%.2f frente a %.2f" % [l.global_position.y, alto])
		var ok := await _recoger(l, Vector3(0.9, 0, 0))
		_comprobar(ok and EstadoJuego.esperanza == 1, "esperanza_enemigos: %s: desde el pilar se recoge" % ruta, str(EstadoJuego.esperanza))
		await _borrar_llamas()
	# El imán desde el pie del pilar (sin subir): se mide y se anota; la llamita no tiene que ser una trampa.
	await _preparar(4)
	var a := get_parent().get_node("Arquero") as Enemigo
	a.revivir()
	await _esperar(0.3)
	var pie := Vector3(a.global_position.x + 1.0, 0, a.global_position.z)
	_matar(a, a.global_position + Vector3(1, 0, 1))
	await _hasta_llama(6.0)
	var ll := _llamas()
	if not ll.is_empty():
		_colocar(pie)
		await _esperar(4.0)
		_comprobar(EstadoJuego.esperanza == 0, "esperanza_enemigos: desde el pie del pilar el imán no la coge (hay que subir)", "esperanza %d" % EstadoJuego.esperanza)
	await _borrar_llamas()


# --- CA10 -----------------------------------------------------------------------------------------------------

func _jefe() -> void:
	await _preparar(0)
	var j := _nuevo(ESQUELETO, Vector3(0, 0, 1.0), 0.0, true)
	await _esperar(0.3)
	_matar(j, Vector3(0, 0, 2.0))
	_comprobar(EstadoJuego.muertes_sin_esperanza == 0, "esperanza_enemigos: el jefe da seguro y deja el contador a 0")
	var t := await _hasta_llama()
	var llamas := _llamas()
	_comprobar(t >= 0.0 and llamas.size() == 1, "esperanza_enemigos: un jefe suelta una sola llamita", str(llamas.size()))
	if llamas.is_empty():
		return
	var l := llamas[0]
	_comprobar(l.valor == 3 and l.escala_base > 1.5 and l.alcance_luz > 4.0 and l.energia_luz > 1.5,
			"esperanza_enemigos: es una llamita grande que vale 3", "valor %d, escala %.2f" % [l.valor, l.escala_base])
	var normal := LlamaEsperanza.soltar(get_parent(), l.position + Vector3(0.9, 0, -0.5), 1)
	await _foto_llama(l, "llamita_grande_y_normal")
	normal.queue_free()
	await get_tree().physics_frame
	var ok := await _recoger(l)
	_comprobar(ok and EstadoJuego.esperanza == 3, "esperanza_enemigos: al cogerla, la esperanza sube 3", str(EstadoJuego.esperanza))


# --- CA11 -----------------------------------------------------------------------------------------------------

func _mensaje_primera() -> void:
	await _esperar(4.8)  # que se vaya el mensaje de la llamita anterior (el del jefe)
	await _preparar(4)
	var m := (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).mensajes()
	var e := _nuevo(ESQUELETO, Vector3(0, 0, 1.0), 0.0)
	await _esperar(0.3)
	_comprobar(not EstadoJuego.esperanza_vista and m.narrativo_visible() == "", "esperanza_enemigos: sin llamitas, no hay mensaje")
	_matar(e, Vector3(0, 0, 2.0))
	await _hasta_llama()
	var llamas := _llamas()
	if llamas.is_empty():
		_comprobar(false, "esperanza_enemigos: sale la primera llamita")
		return
	await _recoger(llamas[0])
	await _esperar(1.0)
	_comprobar(tr(&"esperanza_01") in m.narrativo_visible() and EstadoJuego.esperanza_vista,
			"esperanza_enemigos: la primera llamita, también en la demo, saca su mensaje", m.narrativo_visible())
	await _esperar(5.0)
	_comprobar(m.narrativo_visible() == "", "esperanza_enemigos: el mensaje se va solo")
	# La segunda ya no lo repite.
	EstadoJuego.muertes_sin_esperanza = 4
	_colocar(LEJOS)
	e.revivir()
	await _esperar(0.3)
	_matar(e, Vector3(0, 0, 2.0))
	await _hasta_llama()
	llamas = _llamas()
	if not llamas.is_empty():
		await _recoger(llamas[0])
	await _esperar(1.0)
	_comprobar(EstadoJuego.esperanza == 2 and m.narrativo_visible() == "",
			"esperanza_enemigos: la segunda llamita no repite el mensaje", "esperanza %d, «%s», estado %d, vida %d, montón %s, llamas %d" % [EstadoJuego.esperanza, m.narrativo_visible(), jugador.estado, jugador.vida, str(EstadoJuego.monton), _llamas().size()])


# --- CA3 ------------------------------------------------------------------------------------------------------

func _caballero_muere() -> void:
	await _preparar(3)
	EstadoJuego.muertes_sin_esperanza = 3
	jugador.recibir_golpe(Golpe.new(jugador.global_position + Vector3(1, 0, 0), 1.0, 99))
	var t := 0.0
	var apariciones: Array[bool] = []
	jugador.reaparecio.connect(func(revivir: bool) -> void: apariciones.append(revivir))
	while t < 14.0 and apariciones.is_empty():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not apariciones.is_empty(), "esperanza_enemigos: el caballero muere y reaparece", "%.1f s" % t)
	_comprobar(EstadoJuego.muertes_sin_esperanza == 3, "esperanza_enemigos: morir el caballero no toca el contador",
			str(EstadoJuego.muertes_sin_esperanza))
	EstadoJuego.reiniciar_partida()
	_comprobar(EstadoJuego.muertes_sin_esperanza == 0, "esperanza_enemigos: «Reiniciar» lo pone a 0")
