extends "res://pruebas/piloto/piloto.gd"
## Santuario, ⑧ el presagio y ⑨ la repisa (tarea t2-arqueros):
##   - cruzar la línea x = 46 suelta una flecha de guion desde la repisa, sin nadie a la vista: inofensiva, que se clava
##     en el poste y no se desvanece; una sola vez (cruzarla otra vez no suelta otra);
##   - dos esqueletos con espada (E1 y E2) esperan arriba de la rampa, quietos mientras el caballero está abajo; al subir,
##     pelean; E2 suelta una llamita de esperanza al caer;
##   - la repisa tiene vasijas con oro (la recompensa de la cuesta) y S1, sin escudo, está en el patio.

var nivel: NivelTutorial
var arqueros: TramoRuinasArqueros


func limite_s() -> float:
	return 120.0


func inicio() -> Vector3:
	return _mundo(Vector2(42, 14.5))


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)
	return Vector3(w.x, MapaRuinas.altura(p) + 0.3, w.y)


func _flechas() -> Array[Node]:
	return nivel.find_children("*", "Flecha", true, false)


func _local(p: Vector3) -> Vector3:
	return p - Vector3(MapaRuinas.DESPLAZAMIENTO.x, 0, MapaRuinas.DESPLAZAMIENTO.z)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	arqueros = nivel.santuario.arqueros
	await _esperar(0.6)
	var e1 := arqueros.e1
	var e2 := arqueros.e2
	var s1 := arqueros.s1

	# --- Los puestos ---
	for par: Array in [[e1, MapaRuinas.REPISA_E1, "E1"], [e2, MapaRuinas.REPISA_E2, "E2"]]:
		var pos := _local((par[0] as Enemigo).global_position)
		_comprobar(Vector2(pos.x, pos.z).distance_to(par[1] as Vector2) < 0.1 and absf(pos.y - 5.5) < 0.1 and not (par[0] as Esqueleto).con_escudo,
				"t2_presagio: %s, con espada y sin escudo, espera en la repisa a +5,5" % par[2], "%s" % pos)
	var pos1 := _local(s1.global_position)
	_comprobar(Vector2(pos1.x, pos1.z).distance_to(Vector2(62, 25.5)) < 0.1 and not s1.con_escudo,
			"t2_presagio: S1, sin escudo, está en (62, 25,5)", "%s" % pos1)
	var oro := 0
	for v: Array in MapaRuinas.VASIJAS:
		if Geometry2D.is_point_in_polygon(v[0], MapaRuinas.REPISA):
			oro += v[1]
	_comprobar(oro >= 6, "t2_presagio: las vasijas de la repisa suman al menos 6 de oro", "%d" % oro)

	# --- ⑧ El presagio ---
	await _esperar(1.0)
	_comprobar(_flechas().is_empty() and not arqueros.presagio_disparado and not EstadoJuego.presagio_t2_visto,
			"t2_presagio: antes de la línea no hay flechas ni indicador")
	var t := 0.0
	while not arqueros.presagio_disparado and t < 6.0:
		_mover(Vector3(0.7, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	var x_cruce := jugador.global_position.x - MapaRuinas.DESPLAZAMIENTO.x
	_comprobar(arqueros.presagio_disparado and EstadoJuego.presagio_t2_visto and x_cruce >= 46.0 and x_cruce <= 47.6,
			"t2_presagio: cruzar la línea x = 46 suelta el presagio y guarda el indicador", "x %.2f" % x_cruce)
	await _esperar(0.3)
	await _foto("t2_presagio_tiro")
	await _esperar(2.2)
	var flechas := _flechas()
	_comprobar(flechas.size() == 1, "t2_presagio: hay una sola flecha", "%d" % flechas.size())
	var f: Flecha = flechas[0] as Flecha if not flechas.is_empty() else null
	if f:
		var poste := nivel.santuario.to_global(TramoRuinasCombates.en(MapaRuinas.POSTE) + Vector3.UP * 1.0)
		_comprobar(not f._volando and f.global_position.distance_to(poste) < 0.6,
				"t2_presagio: la flecha se clava en el poste", "a %.2f m" % f.global_position.distance_to(poste))
		_comprobar(f._permanente and f._mascara == Capas.ESCENARIO and not f.is_in_group(&"proyectiles"),
				"t2_presagio: es inofensiva (solo el escenario), permanente y fuera del grupo que borra el memorial")
		await _foto("t2_presagio_flecha_clavada")
	_comprobar(jugador.vida == jugador.vida_max(), "t2_presagio: no hiere al caballero")

	# --- Una sola vez ---
	_colocar(_mundo(Vector2(43, 14.5)))
	await _esperar(0.3)
	t = 0.0
	while jugador.global_position.x - MapaRuinas.DESPLAZAMIENTO.x < 48.0 and t < 4.0:
		_mover(Vector3(0.7, 0, 0))
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	await _esperar(1.0)
	_comprobar(_flechas().size() == 1, "t2_presagio: cruzar otra vez la línea no repite el presagio", "%d" % _flechas().size())
	await _esperar(7.0)
	_comprobar(is_instance_valid(f) and f.is_inside_tree() and f.scale.x > 0.9,
			"t2_presagio: pasados más de 10 s, la flecha del presagio sigue clavada")

	# --- ⑨ Abajo, quietos; arriba, pelean ---
	jugador._t_gracia = 300.0
	_colocar(_mundo(Vector2(63, 22)))
	await _esperar(4.0)
	_comprobar(e1.estado == Enemigo.Estado.REPOSO and e2.estado == Enemigo.Estado.REPOSO
			and _flechas().size() == 1,
			"t2_presagio: con el caballero en el patio, los de la repisa esperan arriba (y no hay flechas nuevas)")
	await _foto("t2_presagio_patio")
	_apartar(s1)
	_colocar(_mundo(Vector2(61.5, 12.5)))
	await _esperar(0.3)
	await _foto("t2_presagio_repisa")
	t = 0.0
	while e1.estado == Enemigo.Estado.REPOSO and e2.estado == Enemigo.Estado.REPOSO and t < 6.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(t < 6.0, "t2_presagio: al subir a la repisa, los esqueletos le ven y pelean", "%.1f s" % t)

	# --- E2 suelta esperanza ---
	e1.morir_ya()
	_comprobar(arqueros.get_node_or_null("LlamitaE2") == null, "t2_presagio: E1 no suelta nada")
	e2.morir_ya()
	await _esperar(0.5)
	var llama := arqueros.get_node_or_null("LlamitaE2") as LlamaEsperanza
	_comprobar(llama != null and llama.valor == 1, "t2_presagio: al caer, E2 suelta una llamita de esperanza")
	if llama:
		var q := _local(llama.global_position)
		_comprobar(Vector2(q.x, q.z).distance_to(MapaRuinas.REPISA_E2) < 4.0, "t2_presagio: y la suelta en la repisa", "%s" % q)
		await _foto("t2_presagio_llamita")
	_terminar()
