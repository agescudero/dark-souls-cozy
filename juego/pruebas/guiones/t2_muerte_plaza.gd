extends "res://pruebas/piloto/piloto.gd"
## Santuario, muerte en la plaza (tarea t2-emboscada, CA12; reglas de §5.8):
##   1. Morir con F1 a medias de su recorrido y F2, F3 y F4 alzándose en las tres salidas: se reaparece en CP3 con la vida
##      llena, F1 vuelve de pie a su puesto (con la vida llena y sin guion), F2, F3 y F4 quedan de pie en el suyo, el
##      trigger no se repite y el encuadre vuelve al normal.
##   2. Morir otra vez con uno muerto: los muertos siguen muertos; los vivos vuelven de pie a su puesto con la vida llena.
##      El caballero conserva esperanza y oro.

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
	_comprobar(EstadoJuego.checkpoint_orden == 4, "t2_muerte_plaza: al empezar en CP3, se guarda", "orden %d" % EstadoJuego.checkpoint_orden)

	# --- 1. Morir con F1 por su recorrido ---
	_colocar(_mundo(Vector2(32, 28.5)))
	var t := 0.0
	while not combates.plaza_activada and t < 4.0:
		_mover(Vector3(0, 0, -0.7))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(0.25)
	_comprobar(f1.estado == Enemigo.Estado.GUION and f2.esta_dormido() and f4.esta_dormido(), "t2_muerte_plaza: F1 va por su recorrido y F2 y F4 aún no se alzan")
	await _morir_y_reaparecer()
	await _esperar(2.5)
	_comprobar(_plano(jugador.global_position, cp3) < 1.5 and jugador.vida == jugador.vida_max(),
			"t2_muerte_plaza: reaparece en CP3 con la vida llena", "a %.1f m" % _plano(jugador.global_position, cp3))
	_comprobar(EstadoJuego.esperanza == 2 and EstadoJuego.oro == 5, "t2_muerte_plaza: conserva la esperanza y el oro")
	_comprobar(f1.estado != Enemigo.Estado.GUION and f1.esta_vivo() and f1.vida == f1.vida_maxima
			and _plano(f1.global_position, _mundo(MapaRuinas.PLAZA_F1)) < 0.6,
			"t2_muerte_plaza: F1 vuelve de pie a su puesto, sin guion y con la vida llena",
			"%s, %s" % [Enemigo.Estado.keys()[f1.estado], f1.global_position])
	var en_puesto := true
	for i in 3:
		var e: Esqueleto = [f2, f3, f4][i]
		en_puesto = en_puesto and e.esta_vivo() and _plano(e.global_position, _mundo(MapaRuinas.PLAZA_SALIDAS[i])) < 0.6
	_comprobar(en_puesto, "t2_muerte_plaza: F2, F3 y F4, que se alzaban, quedan de pie en la boca de su salida")
	_comprobar(combates.plaza_activada and not combates.combate_activo and is_equal_approx(jugador.camara.factor_zoom, 1.0),
			"t2_muerte_plaza: el trigger no se repite y el encuadre vuelve al normal")

	# --- 2. Morir otra vez, con F2 muerto ---
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(33.5, 29.5)))
	await _esperar(3.0)
	_comprobar(f4.esta_vivo() and f1.esta_vivo(), "t2_muerte_plaza: F1 y F4 pelean")
	f2.morir_ya()
	f3.vida = 1
	f4.vida = 1
	f1.vida = 2
	jugador._t_gracia = 0.0
	await _morir_y_reaparecer()
	await _esperar(2.0)
	_comprobar(f2.estado == Enemigo.Estado.MUERTO, "t2_muerte_plaza: F2, muerto, sigue muerto")
	var casa4 := f4._casa - Vector3(MapaRuinas.DESPLAZAMIENTO.x, 0, MapaRuinas.DESPLAZAMIENTO.z)
	_comprobar(Vector2(casa4.x, casa4.z).distance_to(MapaRuinas.PLAZA_SALIDAS[2]) < 0.05,
			"t2_muerte_plaza: el puesto de F4 es la salida sur", str(casa4))
	for e: Esqueleto in [f1, f3, f4]:
		_comprobar(e.esta_vivo() and e.vida == e.vida_maxima and e.estado == Enemigo.Estado.REPOSO
				and _plano(e.global_position, e._casa) < 0.6,
				"t2_muerte_plaza: %s vuelve de pie a su puesto con la vida llena" % e.name,
				"%s, vida %d, a %.1f m" % [Enemigo.Estado.keys()[e.estado], e.vida, _plano(e.global_position, e._casa)])
	_comprobar(EstadoJuego.esperanza == 2 and EstadoJuego.oro == 5, "t2_muerte_plaza: sigue conservando esperanza y oro")
	# Y se vuelven a activar al entrar en la zona.
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(33.5, 28.5)))
	await _esperar(3.0)
	_comprobar([f1, f3, f4].any(func(e: Esqueleto) -> bool: return e.estado != Enemigo.Estado.REPOSO),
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
