extends "res://pruebas/piloto/piloto.gd"
## Fases y derrota del mago negro (tarea mago-negro-jefe, CA7, CA10, CA11): a 30, 20 y 10 de vida cambia de fase (el daño
## que sobra se pierde; 2,5 s invulnerable, conjuro grande, un latido de la barra; en la fase 3 los braseros se vuelven
## violetas) y al vaciarse la barra cae derrotado: el cuerpo se cambia por el sombrero caído y la barra se oculta.

var _muestra: Node
var _mago: MagoNegro
var _barra: BarraJefe
var _cambios: Array[int] = []
var _t_cambio := -1.0
var _t_vulnerable := -1.0
var _sombrero_caido := false


func inicio() -> Vector3:
	return Vector3(0, 0, 6)


func _golpe() -> Golpe:
	var g := Golpe.new(_mago.global_position + Vector3(0, 0, 1.0), 1.0, 2)
	g.tipo = Golpe.TIPO_CAIDA  # 2 de daño
	g.atacante = jugador
	return g


func _reloj() -> float:
	return Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)


## Pega «n» golpes de 2 y devuelve el resultado del último.
func _pegar(n: int) -> StringName:
	var res := &""
	for i in n:
		res = _mago.recibir_golpe(_golpe())
		await get_tree().physics_frame
	return res


func _color_brasero() -> Color:
	var braseros: Array = _muestra.get(&"_braseros")
	return (braseros[0][&"luz"] as OmniLight3D).light_color


func guion() -> void:
	Controles.forzado = true
	_muestra = get_parent()
	_mago = _muestra.get(&"mago") as MagoNegro
	_comprobar(_mago != null, "muestra_mago_fases: la escena trae al mago negro")
	if not _mago:
		_terminar()
		return
	_barra = (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).barra_jefe()
	_mago.fase_cambiada.connect(func(f: int) -> void:
		_cambios.append(f)
		_t_cambio = _reloj())
	_mago.sombrero_caido.connect(func() -> void: _sombrero_caido = true)
	await _esperar(1.5)
	_comprobar(_barra.esta_activa() and is_equal_approx(_barra.fraccion(), 1.0), "muestra_mago_fases: la barra del jefe está llena al empezar")
	_comprobar(_color_brasero().r > 0.9 and _color_brasero().b < 0.5, "muestra_mago_fases: los braseros arrancan naranjas")

	# 1. De 40 a 32: nada cambia. El quinto golpe (30) cambia de fase
	await _pegar(4)
	_comprobar(_mago.vida == 32 and _cambios.is_empty(), "muestra_mago_fases: con 32 de vida no hay cambio de fase",
			"vida %d, cambios %s" % [_mago.vida, _cambios])
	var latidos := _barra.latidos
	await _pegar(1)
	var t_golpe := _reloj()
	_comprobar(_mago.vida == 30 and _cambios == [2], "muestra_mago_fases: a 30 de vida pasa a la fase 2",
			"vida %d, cambios %s" % [_mago.vida, _cambios])
	_comprobar(_mago.invulnerable, "muestra_mago_fases: durante el cambio es invulnerable")
	await _esperar(0.9)
	var res := await _pegar(1)
	_comprobar(res == Golpe.BLOQUEADO and _mago.vida == 30, "muestra_mago_fases: un golpe en pleno cambio rebota sin quitar vida",
			"resultado %s, vida %d" % [res, _mago.vida])
	var t := 0.0
	while t < 5.0 and _mago.invulnerable:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_t_vulnerable = _reloj()
	_comprobar(absf((_t_vulnerable - t_golpe) - 2.5) < 0.35, "muestra_mago_fases: el cambio de fase dura 2,5 s",
			"%.2f s" % (_t_vulnerable - t_golpe))
	_comprobar(_barra.latidos > latidos and absf(_barra.fraccion() - 0.75) < 0.01, "muestra_mago_fases: la barra marca el cambio con un latido",
			"latidos %d → %d, fracción %.2f" % [latidos, _barra.latidos, _barra.fraccion()])
	_comprobar(_color_brasero().b < 0.5, "muestra_mago_fases: en la fase 2 los braseros siguen naranjas")

	# 2. A 20: fase 3, braseros violetas
	await _pegar(5)
	_comprobar(_mago.vida == 20 and _cambios == [2, 3], "muestra_mago_fases: a 20 de vida pasa a la fase 3",
			"vida %d, cambios %s" % [_mago.vida, _cambios])
	await _esperar(3.2)
	var c := _color_brasero()
	_comprobar(c.b > 0.9 and c.r < 0.8, "muestra_mago_fases: en la fase 3 los braseros se vuelven violetas", str(c))
	await _foto("fase3")

	# 3. A 10: fase 4; el último golpe lo vence (el daño que sobra se pierde)
	await _pegar(5)
	_comprobar(_mago.vida == 10 and _cambios == [2, 3, 4], "muestra_mago_fases: a 10 de vida pasa a la fase 4",
			"vida %d, cambios %s" % [_mago.vida, _cambios])
	await _esperar(3.2)
	await _pegar(5)
	_comprobar(_mago.vida == 0 and not _mago.esta_vivo(), "muestra_mago_fases: a 0 de vida cae derrotado", "vida %d" % _mago.vida)
	_comprobar(_barra.fraccion() == 0.0, "muestra_mago_fases: la barra se vacía")
	for i in 50:  # con --capturas, el GIF de la derrota (sin ellas, 4 s de espera)
		await _foto("derrota")
		await _esperar(0.08)
	t = 0.0
	while t < 5.0 and not _sombrero_caido:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_sombrero_caido and not _mago.modelo.visible, "muestra_mago_fases: el cuerpo se esfuma y queda el sombrero",
			"señal %s, visible %s" % [_sombrero_caido, _mago.modelo.visible])
	var sombrero: Variant = _mago.get(&"_sombrero")
	_comprobar(sombrero != null and (sombrero as Node3D).visible and (sombrero as Node3D).global_position.y < 0.6,
			"muestra_mago_fases: el sombrero caído está en el suelo", "nodo %s" % sombrero)
	await _esperar(0.5)
	await _foto("sombrero")
	await _esperar(1.5)
	_comprobar(not _barra.esta_activa(), "muestra_mago_fases: la barra se oculta al caer el jefe")
	_terminar()
