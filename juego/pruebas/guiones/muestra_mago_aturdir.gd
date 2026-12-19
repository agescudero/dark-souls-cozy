extends "res://pruebas/piloto/piloto.gd"
## Ciclo de la fase 1 del mago negro (tarea mago-negro-jefe, CA9): a ras de suelo se le puede pegar; el primer tajo le
## aturde 3 s (le entra todo, hasta 5 golpes), el quinto le despide y corta el aturdimiento; al recuperarse es
## invulnerable y se retira en 1,2 s al puesto más alejado del caballero. Sin bolas (la primera se aplaza para el guion).

var _muestra: Node
var _mago: MagoNegro
var _heridas := 0
var _t := 0.0  ## reloj del guion, en s (pasos de física)
var _t_recuperado := -1.0
var _t_llegada := -1.0
var _t_herida := -1.0  ## instante de la primera herida


func inicio() -> Vector3:
	return Vector3(0, 0, 6)


func _process(_delta: float) -> void:
	_t = Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)


func _frente_a(punto: Vector3) -> void:
	_colocar(punto + Vector3(0, 0, 1.3))
	jugador.orientar(Vector3(0, 0, -1))
	jugador.modelo.rotation.y = jugador.mirada
	await _esperar(0.3)


func _golpear(n: int, pausa := 0.35) -> void:
	for i in n:
		Input.action_press(&"atacar")
		await get_tree().physics_frame
		Input.action_release(&"atacar")
		await _esperar(pausa)


func guion() -> void:
	Controles.forzado = true
	_muestra = get_parent()
	_mago = _muestra.get(&"mago") as MagoNegro
	_comprobar(_mago != null, "muestra_mago_aturdir: la escena trae al mago negro")
	if not _mago:
		_terminar()
		return
	_muestra.set(&"ciclo", 0)  # fase 1
	_muestra.set(&"primera_bola_f1", 999.0)
	_muestra.set(&"cadencia_f1", 999.0)
	_mago.cancelar()  # corta el despegue que ya hubiera empezado el ciclo de la fase 2
	_muestra.call(&"_empezar")
	_mago.herido.connect(func(_d: int) -> void:
		_heridas += 1
		if _t_herida < 0.0:
			_t_herida = _t)
	_mago.recuperado.connect(func() -> void: _t_recuperado = _t)
	_mago.ha_llegado.connect(func() -> void: if _t_recuperado > 0.0 and _t_llegada < 0.0: _t_llegada = _t)
	await _esperar(2.0)
	_comprobar(_mago.aturdible and _mago.global_position.y < 0.3, "muestra_mago_aturdir: en la fase 1 flota a ras de suelo y se le puede aturdir",
			"altura %.2f, aturdible %s" % [_mago.global_position.y, _mago.aturdible])

	# 1. Un tajo: 1 de daño y aturdido 3 s
	var vida0 := _mago.vida
	await _frente_a(_mago.global_position)
	await _golpear(1, 0.5)
	var t_golpe := _t_herida
	_comprobar(_mago.aturdido() and _mago.vida == vida0 - 1, "muestra_mago_aturdir: un tajo le hace 1 de daño y le aturde",
			"aturdido %s, vida %d → %d" % [_mago.aturdido(), vida0, _mago.vida])
	var t := 0.0
	while t < 5.0 and _t_recuperado < 0.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(absf((_t_recuperado - t_golpe) - 3.0) < 0.3, "muestra_mago_aturdir: el aturdimiento dura 3 s",
			"%.2f s" % (_t_recuperado - t_golpe))
	_comprobar(_mago.invulnerable, "muestra_mago_aturdir: al recuperarse es invulnerable mientras se retira")
	var vida1 := _mago.vida
	await _golpear(1, 0.1)
	_comprobar(_mago.vida == vida1, "muestra_mago_aturdir: durante la retirada los golpes rebotan", "vida %d → %d" % [vida1, _mago.vida])
	t = 0.0
	while t < 3.0 and _t_llegada < 0.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(absf((_t_llegada - _t_recuperado) - 1.2) < 0.25, "muestra_mago_aturdir: la retirada dura 1,2 s",
			"%.2f s" % (_t_llegada - _t_recuperado))
	var puestos: Array = _muestra.get(&"PUESTOS_F1").duplicate()
	var d_mago := Vector2(_mago.global_position.x - jugador.global_position.x, _mago.global_position.z - jugador.global_position.z).length()
	var mas_lejos := true
	for p: Vector3 in puestos:
		if Vector2(p.x - jugador.global_position.x, p.z - jugador.global_position.z).length() > d_mago + 0.3:
			mas_lejos = false
	_comprobar(mas_lejos and not _mago.invulnerable, "muestra_mago_aturdir: acaba en el puesto más alejado del caballero y vuelve a poder ser herido",
			"a %.1f m del caballero" % d_mago)
	await _foto("retirado")

	# 2. Tope de 5 golpes: el quinto le despide y corta el aturdimiento sin esperar a los 3 s
	_t_recuperado = -1.0
	_t_llegada = -1.0
	_heridas = 0
	vida0 = _mago.vida
	await _frente_a(_mago.global_position)
	var antes := _mago.global_position
	await _golpear(1, 0.3)
	var t0 := _t
	await _golpear(7, 0.3)
	_comprobar(_heridas == 5 and _mago.vida == vida0 - 5, "muestra_mago_aturdir: le entran 5 golpes por aturdimiento y no más",
			"%d heridas, vida %d → %d" % [_heridas, vida0, _mago.vida])
	_comprobar(_t_recuperado > 0.0 and _t_recuperado - t0 < 2.6, "muestra_mago_aturdir: el quinto corta el aturdimiento sin esperar los 3 s",
			"recuperado a los %.2f s del primer golpe" % (_t_recuperado - t0 + 0.4))
	_comprobar(_mago.global_position.distance_to(antes) > 1.5, "muestra_mago_aturdir: el quinto golpe le despide",
			"se movió %.2f m" % _mago.global_position.distance_to(antes))
	_terminar()
