extends "res://pruebas/piloto/piloto.gd"
## Santuario, muerte en la plaza (tarea t2-emboscada, CA12; reiniciada por muerte-souls):
##   1. Morir con F1 a medias de su recorrido, F2 y F3 sin alzarse y F4 sin salir: se reaparece en el sitio del guion con la vida llena y 1 de esperanza;
##      F1 vuelve de pie a su puesto (con la vida llena y sin guion), F2, F3 y F4 vuelven a dormir,
##      el trigger se repite, el encuadre vuelve al normal y F4 no ha salido.
##   2. El contador de F4 solo corre con el caballero en la plaza: fuera se para y, al volver, sale cuando se cumplen los 5 s.
##   3. Morir otra vez con F4 ya fuera: todos vuelven a su puesto, también los muertos (F1 de pie, los demás durmiendo).

var nivel: NivelTutorial
var combates: TramoRuinasCombates
var _reapariciones := 0


func limite_s() -> float:
	return 160.0


func inicio() -> Vector3:
	return _mundo(Vector2(33.5, 32.5))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, 2.5, w.y)


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	combates = nivel.santuario.combates
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	EstadoJuego.sumar_esperanza(2)
	EstadoJuego.sumar_oro(5)
	await _esperar(0.6)
	var f1 := combates.f1
	var f2 := combates.f2
	var f3 := combates.f3
	var f4 := combates.f4
	var cp3 := _mundo(Vector2(33.5, 32.5))
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"guion", Transform3D(Basis(), cp3))  # el sitio de reaparición del guion (antes, CP3)

	# --- 1. Morir con F1 por su recorrido ---
	_colocar(_mundo(Vector2(32, 28.5)))
	var t := 0.0
	while not combates.plaza_activada and t < 4.0:
		_mover(Vector3(0, 0, -0.7))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(0.25)
	_comprobar(f1.estado == Enemigo.Estado.GUION and f2.esta_dormido(), "t2_muerte_plaza: F1 va por su recorrido y F2 aún no se alza")
	await _morir_y_reaparecer()
	await _esperar(2.5)
	_comprobar(_plano(jugador.global_position, cp3) < 1.5 and jugador.vida == jugador.vida_max(),
			"t2_muerte_plaza: reaparece en su sitio con la vida llena", "a %.1f m" % _plano(jugador.global_position, cp3))
	_comprobar(EstadoJuego.esperanza == 1 and EstadoJuego.oro == 5 and EstadoJuego.monton["valor"] == 2,
			"t2_muerte_plaza: reaparece con 1 de esperanza, deja 2 en el montón y conserva el oro",
			"esperanza %d, oro %d, %s" % [EstadoJuego.esperanza, EstadoJuego.oro, str(EstadoJuego.monton)])
	_comprobar(f1.estado != Enemigo.Estado.GUION and f1.esta_vivo() and f1.vida == f1.vida_maxima
			and _plano(f1.global_position, _mundo(MapaRuinas.PLAZA_F1)) < 0.6,
			"t2_muerte_plaza: F1 vuelve de pie a su puesto, sin guion y con la vida llena",
			"%s, %s" % [Enemigo.Estado.keys()[f1.estado], f1.global_position])
	_comprobar(f2.esta_dormido() and f3.esta_dormido() and f4.esta_dormido() and f2.vida == f2.vida_maxima,
			"t2_muerte_plaza: F2, F3 y F4 vuelven a dormir bajo sus huesos con la vida llena")
	_comprobar(not combates.plaza_activada and not combates.combate_activo and not combates.f4_salio
			and is_equal_approx(jugador.camara.factor_zoom, 1.0),
			"t2_muerte_plaza: el trigger se repite, el encuadre vuelve al normal y F4 no ha salido")

	# --- 2. Se vuelve a disparar y el contador de F4 solo corre dentro de la plaza ---
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(32, 28.5)))
	t = 0.0
	while not combates.plaza_activada and t < 4.0:
		_mover(Vector3(0, 0, -0.7))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	_comprobar(combates.plaza_activada, "t2_muerte_plaza: al cruzar la línea otra vez, la plaza se dispara de nuevo")
	await _esperar(2.0)
	_colocar(cp3)  # fuera de la plaza
	var c0 := combates._t_en_plaza
	await _esperar(2.0)
	_comprobar(absf(combates._t_en_plaza - c0) < 0.01 and not combates.f4_salio,
			"t2_muerte_plaza: fuera de la plaza, el contador de F4 está parado", "%.2f -> %.2f" % [c0, combates._t_en_plaza])
	_colocar(_mundo(Vector2(33.5, 29.5)))
	t = 0.0
	while not combates.f4_salio and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var esperado := combates.retardo_f4 - c0
	_comprobar(combates.f4_salio and absf(t - esperado) < 0.5,
			"t2_muerte_plaza: al volver, F4 sale cuando se cumplen sus 5 s en la plaza (faltaban %.1f)" % esperado, "%.2f s" % t)
	await _esperar(2.0)
	_comprobar(f4.esta_vivo() and f1.esta_vivo(), "t2_muerte_plaza: F1 y F4 pelean")

	# --- 3. Morir otra vez con F4 fuera: todo vuelve, también los muertos ---
	f2.morir_ya()
	f3.vida = 1
	f4.vida = 1
	f1.vida = 2
	jugador._t_gracia = 0.0
	await _morir_y_reaparecer()
	await _esperar(2.0)
	var casa4 := f4._casa - Vector3(MapaRuinas.DESPLAZAMIENTO.x, 0, MapaRuinas.DESPLAZAMIENTO.z)
	_comprobar(Array(MapaRuinas.PLAZA_F4).any(func(c: Vector2) -> bool: return c.distance_to(Vector2(casa4.x, casa4.z)) < 0.05),
			"t2_muerte_plaza: el puesto de F4 es uno de los de la plaza", str(casa4))
	_comprobar(f1.esta_vivo() and f1.vida == f1.vida_maxima and f1.estado == Enemigo.Estado.REPOSO
			and _plano(f1.global_position, f1._casa) < 0.6,
			"t2_muerte_plaza: F1 vuelve de pie a su puesto con la vida llena")
	for e: Esqueleto in [f2, f3, f4]:
		_comprobar(e.esta_dormido() and e.vida == e.vida_maxima,
				"t2_muerte_plaza: %s (también el muerto) vuelve a dormir con la vida llena" % e.name,
				"%s, vida %d" % [Enemigo.Estado.keys()[e.estado], e.vida])
	_comprobar(EstadoJuego.esperanza == 1 and EstadoJuego.oro == 5, "t2_muerte_plaza: reaparece con 1 y sigue conservando el oro")
	# Y se vuelven a activar al entrar en la zona.
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(33.5, 26.5)))  # la banda del trigger, al norte de la línea z = 27
	await _esperar(2.0)
	_comprobar(combates.plaza_activada and (f1.estado != Enemigo.Estado.REPOSO or not f2.esta_dormido()),
			"t2_muerte_plaza: al entrar en la plaza otra vez se activan")
	_terminar()


func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	var t := 0.0
	while _reapariciones == antes and t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(_reapariciones > antes, "t2_muerte_plaza: tras morir, reaparece", "%.1f s" % t)
