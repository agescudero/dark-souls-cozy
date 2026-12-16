extends "res://pruebas/piloto/piloto.gd"
## La escena de la sala del foso (tarea t2-sala-foso, CA1): cruzar la línea la lanza una vez, sin control ni menú; al
## volver el control, M3 ha caído, K yace dentro de la plataforma y M1, M2 y M4 están en pie en su sitio. Con
## --capturas, una foto de cada momento del guion (para CA2, que se valida a ojo).

var nivel: NivelTutorial
var foso: SecuenciaFoso
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
var _reloj := 0.0


func limite_s() -> float:
	return 120.0


func inicio() -> Vector3:
	return _en(Vector2(101.2, 27.5))


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + _o
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _local(n: Node3D) -> Vector2:
	return Vector2(n.global_position.x, n.global_position.z) - _o


func _physics_process(delta: float) -> void:
	_reloj += delta


func _andar_este(hasta_x: float, limite: float) -> void:
	var t := 0.0
	while t < limite and _local(jugador).x < hasta_x and jugador.con_control():
		_mover(Vector3(1, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


func _fotos(t0: float) -> void:
	var t_camara := t0 + foso.t_encuadre
	for par: Array in [[1.55, "01_m2_suelta"], [foso.t_bloqueo + 0.08, "02_k_para"], [3.05, "03_k_baja_escudo"],
			[foso.t_alza + 0.09, "04_k_alza_destello"], [foso.t_devuelve + 0.45, "05_bola_devuelta"],
			[foso.t_m3_cae + 0.75, "06_m3_cae"], [foso.t_triple_suelta + 0.55, "07_triple"],
			[foso.t_herido + 0.05, "08_por_el_flanco"], [foso.t_derribo + 1.5, "09_k_caido"],
			[foso.t_se_giran + 0.6, "10_se_giran"]]:
		while _reloj < t_camara + (par[0] as float):
			await get_tree().physics_frame
		await _foto(par[1] as String)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.santuario.fin.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.8)
	foso = nivel.santuario.foso
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	var magos := foso.magos.duplicate()
	_comprobar(not EstadoJuego.cinematica_foso_vista and not foso.en_cinematica, "t2_foso_cinematica: antes de la línea, nada")
	var vida := jugador.vida
	await _andar_este(108.0, 8.0)
	_comprobar(foso.en_cinematica and _local(jugador).x < 106.3, "t2_foso_cinematica: cruzar x = 105,5 la lanza",
			"x %.2f" % _local(jugador).x)
	_comprobar(not jugador.con_control() and interfaz.menu_bloqueado, "t2_foso_cinematica: sin control y sin menú")
	var t0 := _reloj
	if _capturas != "":
		_fotos(t0)
	var t := 0.0
	while foso.en_cinematica and t < 30.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not foso.en_cinematica and absf(_reloj - t0 - foso.t_encuadre - foso.t_control) < 0.6,
			"t2_foso_cinematica: dura lo que dice el guion", "%.2f s" % (_reloj - t0))
	jugador.invulnerable_guion = true
	_comprobar(jugador.con_control() and not interfaz.menu_bloqueado, "t2_foso_cinematica: al acabar vuelven control y menú")
	_comprobar(jugador.vida == vida, "t2_foso_cinematica: el caballero no ha perdido vida")
	_comprobar(_local(jugador).distance_to(MapaRuinas.FOSO_PARADA) < 0.6, "t2_foso_cinematica: se paró a mirar en su sitio",
			str(_local(jugador).snappedf(0.1)))
	var m3 := magos[SecuenciaFoso.M3] as EsqueletoMago
	_comprobar(not is_instance_valid(m3) or m3.estado == Enemigo.Estado.MUERTO, "t2_foso_cinematica: M3 ha caído")
	for i: int in [SecuenciaFoso.M1, SecuenciaFoso.M2, SecuenciaFoso.M4]:
		var m := magos[i] as EsqueletoMago
		_comprobar(m.esta_vivo() and _local(m).distance_to(MapaRuinas.FOSO_MAGOS[i]) < 0.6,
				"t2_foso_cinematica: M%d en pie en su sitio" % (i + 1), str(_local(m).snappedf(0.1)))
	_comprobar(foso.k.muerto, "t2_foso_cinematica: K ha caído")
	t = 0.0
	while t < 5.0 and foso.memorial == null:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(foso.memorial != null, "t2_foso_cinematica: K queda tendido, con su memorial preparado")
	if foso.memorial:
		var caja := foso.k.cuerpo_solido
		var forma := caja.get_child(0) as CollisionShape3D
		var tam := (forma.shape as BoxShape3D).size
		var norte := INF
		for sx: float in [-0.5, 0.5]:
			for sz: float in [-0.5, 0.5]:
				var esquina := caja.global_transform * Vector3(tam.x * sx, 0, tam.z * sz)
				norte = minf(norte, esquina.z - _o.y)
		var borde := MapaRuinas.FOSO.end.y
		_comprobar(norte > borde, "t2_foso_cinematica: el cuerpo de K no asoma sobre el foso", "%.2f, borde %.2f" % [norte, borde])
		_comprobar(_local(foso.memorial).y > borde + 0.5, "t2_foso_cinematica: y su memorial queda en la plataforma",
				str(_local(foso.memorial).snappedf(0.1)))
	_colocar(_en(Vector2(103.5, 27.5)))
	await _esperar(0.4)
	await _andar_este(107.0, 4.0)
	await _esperar(0.3)
	_comprobar(not foso.en_cinematica and jugador.con_control(), "t2_foso_cinematica: volver a cruzar no la repite")
	_terminar()
