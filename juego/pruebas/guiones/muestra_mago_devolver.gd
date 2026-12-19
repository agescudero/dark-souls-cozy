extends "res://pruebas/piloto/piloto.gd"
## Devolver las bolas del mago negro (tarea mago-negro-jefe, CA4, CA5, CA6; §7 del prompt del tutorial 3):
##   - una bola devuelta sale recta hacia donde estaba el mago: si ya vuela a otra esquina FALLA (no le persigue); si está quieto, le quita 2;
##   - una ráfaga de tres sale con 0,65 s de separación y las tres se devuelven seguidas: quitan 2, 1 y 1;
##   - la devuelta atraviesa a un esqueleto que se le cruza, le hiere (2) y sigue hasta el mago.
## El ciclo de la muestra se para: aquí el mago hace solo lo que manda el guion.

var _muestra: Node
var _mago: MagoNegro
var _bolas: Array[BolaFuego] = []
var _devueltas := 0
var _esqueleto: Esqueleto
var _vida_esq_al_devolver := -1


func inicio() -> Vector3:
	return Vector3(0, 0, 6)


func _viva(b: Variant) -> bool:
	return is_instance_valid(b) and not (b as Node).is_queued_for_deletion()


## Deja al mago en el aire en (x, z), quieto y sin ciclo.
func _poner_mago(x: float, z: float) -> void:
	_mago.cancelar()
	_mago.volar_a(Vector3(x, 0, z), 2.2, 0.6)
	await _mago.ha_llegado
	await _esperar(0.2)


## Espera a que la bola, aún hostil, esté a «d» m del caballero en horizontal.
func _esperar_cerca(b: BolaFuego, d: float, limite := 5.0) -> void:
	var t := 0.0
	while t < limite and _viva(b) and not b.devuelta:
		var v := b.global_position - jugador.global_position
		v.y = 0.0
		if v.length() <= d:
			return
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


## Espera a que la bola desaparezca (explota). Devuelve si llegó a salir devuelta.
func _esperar_fin(b: Variant, limite := 6.0) -> bool:
	var devuelta := false
	var t := 0.0
	while t < limite and _viva(b):
		devuelta = devuelta or b.devuelta
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return devuelta


func _al_lanzar(b: BolaFuego) -> void:
	_bolas.append(b)


var _crear_esqueleto := false  ## la bola de la parte 3 ya no pasa por el esqueleto al venir (fuego amigo): se le pone delante al devolverla


func _al_devolver() -> void:
	_devueltas += 1
	if _crear_esqueleto and not _bolas.is_empty() and _viva(_bolas[0]):
		_crear_esqueleto = false
		_esqueleto = (load("res://escenas/esqueleto.tscn") as PackedScene).instantiate() as Esqueleto
		_esqueleto.suelta_esperanza = false
		_esqueleto.position = Vector3(0, 0, _bolas[0].global_position.z - 1.5)  # delante de la devuelta (que va hacia el mago)
		_muestra.add_child(_esqueleto)
		_esqueleto.set_physics_process(false)
		_esqueleto.vigilancia.desactivar()  # alerta: si no, el golpe furtivo del caballero duplicaría el daño
	if _esqueleto != null and _viva(_esqueleto) and _vida_esq_al_devolver < 0:
		_vida_esq_al_devolver = _esqueleto.vida



func guion() -> void:
	Controles.forzado = true
	_muestra = get_parent()
	_mago = _muestra.get(&"mago") as MagoNegro
	_comprobar(_mago != null, "muestra_mago_devolver: la escena trae al mago negro")
	if not _mago:
		_terminar()
		return
	_muestra.set(&"_token", 99999)  # se acabó el ciclo de la muestra
	_mago.bola_lanzada.connect(_al_lanzar)
	jugador.proyectil_devuelto.connect(_al_devolver)
	jugador.vida = jugador.vida_max()
	Input.action_press(&"defender")  # guardia alzada: atacar justo antes del impacto es el parry
	await _poner_mago(0, -5)

	# 1. Una bola devuelta no persigue: si el mago ya se va a otra esquina, falla (hay que devolverla antes de que se mueva)
	var vida0 := _mago.vida
	_mago.lanzar_bola()
	while _bolas.is_empty():
		await get_tree().physics_frame
	var b := _bolas[0]
	await _esperar_cerca(b, 2.25)
	await _pulsar(&"atacar")
	var f := _mago.global_position.y
	_mago.volar_a(Vector3(5, 0, -3.6), 2.2, 1.7)  # se va a otra esquina mientras la bola vuelve
	var salio_devuelta := await _esperar_fin(b)
	_comprobar(salio_devuelta and _devueltas == 1, "muestra_mago_devolver: la bola de un jefe se puede devolver con el parry",
			"devuelta %s, señales %d" % [salio_devuelta, _devueltas])
	_comprobar(_mago.vida == vida0, "muestra_mago_devolver: la devuelta no persigue: si se mueve, falla",
			"vida %d → %d (altura %.2f)" % [vida0, _mago.vida, f])
	jugador.vida = jugador.vida_max()
	await _esperar(1.0)

	# 2. Ráfaga de tres: las tres se devuelven seguidas, 2 + 1 + 1 (CA5)
	_bolas.clear()
	_devueltas = 0
	await _poner_mago(0, -5)
	vida0 = _mago.vida
	jugador.vida = jugador.vida_max()
	_mago.lanzar_rafaga(3)
	var vidas_jugador := jugador.vida
	var tiempos := []
	for i in 3:
		while _bolas.size() <= i:  # cada bola se atiende en cuanto sale: la primera llega antes de que salgan las tres
			await get_tree().physics_frame
		if not _viva(_bolas[i]):
			tiempos.append("bola %d ya liberada, vida %d, devueltas %d" % [i, jugador.vida, _devueltas])
			break
		await _esperar_cerca(_bolas[i], 2.25)
		tiempos.append(snappedf(Time.get_ticks_msec() / 1000.0, 0.01))
		await _pulsar(&"atacar")
	for bola in _bolas:
		await _esperar_fin(bola)
	_comprobar(_devueltas == 3 and jugador.vida == vidas_jugador,
			"muestra_mago_devolver: las tres bolas de la ráfaga se devuelven seguidas sin herir al caballero",
			"devueltas %d, vida %d → %d, instantes %s" % [_devueltas, vidas_jugador, jugador.vida, tiempos])
	_comprobar(_mago.vida == vida0 - 4, "muestra_mago_devolver: las devueltas de la ráfaga quitan 2, 1 y 1",
			"vida %d → %d" % [vida0, _mago.vida])
	await _esperar(1.0)

	# 3. La devuelta atraviesa a un esqueleto que se le cruza y le hiere (CA6)
	_bolas.clear()
	_devueltas = 0
	await _poner_mago(0, -5)
	vida0 = _mago.vida
	jugador.vida = jugador.vida_max()
	_crear_esqueleto = true
	_mago.lanzar_bola()
	while _bolas.is_empty():
		await get_tree().physics_frame
	b = _bolas[0]
	await _esperar_cerca(b, 2.25)
	await _pulsar(&"atacar")
	await _esperar_fin(b)
	_comprobar(_vida_esq_al_devolver > 0 and _esqueleto.vida == _vida_esq_al_devolver - 2,
			"muestra_mago_devolver: la devuelta hiere (2) al esqueleto que se le cruza",
			"vida del esqueleto %d → %d" % [_vida_esq_al_devolver, _esqueleto.vida])
	_comprobar(_mago.vida == vida0 - 2, "muestra_mago_devolver: y sigue hasta el mago (la atraviesa)",
			"vida del mago %d → %d" % [vida0, _mago.vida])

	# 4. Tras devolver una bola el escudo se recobra y baja deprisa (levantar-bajar-levantar ágil para devolver una ráfaga)
	_bolas.clear()
	_devueltas = 0
	_esqueleto.queue_free()
	await _poner_mago(0, -5)
	jugador.vida = jugador.vida_max()
	_mago.lanzar_bola()
	while _bolas.is_empty():
		await get_tree().physics_frame
	await _esperar_cerca(_bolas[0], 2.25)
	await _pulsar(&"atacar")
	var t_esp := 0.0
	while _devueltas < 1 and t_esp < 2.0:
		await get_tree().physics_frame
		t_esp += get_physics_process_delta_time()
	if _viva(_bolas[0]):  # velocidad de la devuelta: un 50 % más que los 9 m/s de siempre
		var p0 := (_bolas[0] as BolaFuego).global_position
		var tv := 0.0
		for i in 4:
			await get_tree().physics_frame
			tv += get_physics_process_delta_time()
		if _viva(_bolas[0]):
			var vel := (_bolas[0] as BolaFuego).global_position.distance_to(p0) / tv
			_comprobar(absf(vel - 20.25) < 1.5, "muestra_mago_devolver: la devuelta sale un 50 % más rápida (20,25 m/s)", "%.1f m/s" % vel)
	Input.action_release(&"defender")
	var t_baja := 0.0
	while jugador.guardia_alta and t_baja < 2.0:
		await get_tree().physics_frame
		t_baja += get_physics_process_delta_time()
	_comprobar(_devueltas == 1 and t_baja < 0.3, "muestra_mago_devolver: tras devolver, el escudo baja en menos de 0,3 s (listo para la siguiente bola)",
			"devueltas %d, bajó en %.2f s" % [_devueltas, t_baja])
	Input.action_press(&"defender")

	# 5. Fuego amigo: la bola del jefe hiere (2) al esqueleto que se le cruza y estalla ahí, sin llegar al caballero
	_bolas.clear()
	_devueltas = 0
	await _poner_mago(0, -5)
	jugador.vida = jugador.vida_max()
	var interpuesto := (load("res://escenas/esqueleto.tscn") as PackedScene).instantiate() as Esqueleto
	interpuesto.suelta_esperanza = false
	interpuesto.position = Vector3(0, 0, 3.5)  # entre el mago y el caballero, ya con la bola baja
	_muestra.add_child(interpuesto)
	interpuesto.set_physics_process(false)
	interpuesto.vigilancia.desactivar()
	var vida_e := interpuesto.vida
	var vida_j := jugador.vida
	_mago.lanzar_bola()
	while _bolas.is_empty():
		await get_tree().physics_frame
	var ult := Vector3.ZERO
	var tt := 0.0
	while _viva(_bolas[0]) and tt < 6.0:
		ult = (_bolas[0] as BolaFuego).global_position
		await get_tree().physics_frame
		tt += get_physics_process_delta_time()
	_comprobar(interpuesto.vida == vida_e - 2, "muestra_mago_devolver: fuego amigo: la bola del jefe quita 2 al esqueleto que se cruza",
			"vida del esqueleto %d → %d" % [vida_e, interpuesto.vida])
	_comprobar(jugador.vida == vida_j and _devueltas == 0 and ult.z < 4.5, "muestra_mago_devolver: y estalla en él, sin llegar al caballero", "vida %d → %d, la bola acabó en z = %.1f" % [vida_j, jugador.vida, ult.z])
	interpuesto.queue_free()
	Input.action_release(&"defender")
	_terminar()
