extends "res://pruebas/piloto/medidor.gd"
## Medición base de rendimiento, puntos del tutorial (manual): «camara_llama», «ejercito» y «panoramica». Cada punto se
## monta como en tutorial_rendimiento. Ver piloto/medidor.gd; la tanda entera se lanza con rendimiento.bat.

const SITIO_CAMARA := Vector2(20, 21)  ## local del tramo 3
const SITIO_CAMPAMENTO := Vector2(13.2, 39.2)  ## local del tramo 1
const SITIO_EJERCITO := Vector2(52, 100.5)  ## local del descenso
const DERECHA_HASTA := 4.0  ## s de giro a la derecha en la vista libre; el resto, a la izquierda


func inicio() -> Vector3:
	return _en(SITIO_CAMPAMENTO)


func puntos() -> Dictionary:
	# el ejército, primero: después de la panorámica no llega a ponerse en marcha
	return {"campamento": _campamento, "ejercito": _ejercito, "camara_llama": _camara_llama, "panoramica": _panoramica}


func preparar() -> void:
	var nivel := _nivel()
	nivel.inicio.omitir()
	EstadoJuego.cinematica_ruinas_vista = true
	EstadoJuego.cinematica_foso_vista = true
	EstadoJuego.cinematica_mago_vista = true  # la entrada corta: se mide la pelea
	nivel.santuario.foso.set_physics_process(false)


func _nivel() -> NivelTutorial:
	return get_parent().get_node(^"Nivel") as NivelTutorial


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, _nivel().altura_pisable(p), p.y)


func _campamento() -> void:
	_colocar(_en(SITIO_CAMPAMENTO))
	await medir("campamento", 15.0, func() -> bool: return jugador.global_position.distance_to(_en(SITIO_CAMPAMENTO)) < 3.0)


func _ejercito() -> void:
	var ejercito := _nivel().descenso.ejercito
	_colocar(_en(SITIO_EJERCITO + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)))
	await medir("ejercito", 15.0,
			func() -> bool: return ejercito.vivos() == ejercito.cuantos and ejercito.estado != FormacionMarcha.Estado.ESPERA,
			func() -> bool: return ejercito.vivos() == ejercito.cuantos and ejercito.estado == FormacionMarcha.Estado.SUELTOS)


func _camara_llama() -> void:
	var d := Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	var combate := _nivel().camara.combate
	_colocar(_en(Vector2(20, 28) + d))
	await _esperar(0.5)
	_colocar(_en(Vector2(21, 24.3) + d))  # cruzar la línea empieza la fase 1
	var t := 0.0
	while combate.estado != CombateMagoNegro.Estado.FASE1 and t < 10.0:
		await _esperar(0.1)
		t += 0.1
	_colocar(_en(SITIO_CAMARA + d))
	await medir("camara_llama", 30.0, func() -> bool:
		var vivos := 0
		for e: Enemigo in combate.lacayos.lacayos:
			if is_instance_valid(e) and e.estado != Enemigo.Estado.MUERTO:
				vivos += 1
		return combate.estado == CombateMagoNegro.Estado.FASE1 and vivos == 9,
			# al acabar no se exigen los nueve: alguno cae por el fuego del mago y revive a los 10 s
			func() -> bool: return combate.estado == CombateMagoNegro.Estado.FASE1)


## La vista libre del mirador («Contemplar»): 4 s girando a la derecha y el resto a la izquierda.
func _panoramica() -> void:
	var nivel := _nivel()
	var pan := nivel.sello.panoramica
	nivel.camara.apagar_combate()
	nivel.sello.puerta.abrir_ya()
	_colocar(_en(MapaSello.ASOMO + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)))
	await _esperar(1.0)
	pan.repetir()
	var t := 0.0
	while pan.estado != Panoramica.Estado.LIBRE and t < 8.0:
		await _esperar(0.1)
		t += 0.1
	Input.action_press(&"mover_der")
	var girando := [&"mover_der"]
	await medir("panoramica", 10.0,
			func() -> bool: return pan.en_curso and pan.estado == Panoramica.Estado.LIBRE,
			Callable(),
			func(s: float) -> void:
				if girando[0] == &"mover_der" and s > DERECHA_HASTA:
					Input.action_release(&"mover_der")
					girando[0] = &"mover_izq"
					Input.action_press(&"mover_izq"))
	Input.action_release(girando[0])
	pan._cortado = true  # sale de la vista libre
	await _esperar(0.8)
