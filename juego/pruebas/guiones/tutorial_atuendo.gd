extends "res://pruebas/piloto/piloto.gd"
## Cambio rápido de atuendo en el tutorial (tarea atuendo-rapido, CA8): antes de obtener la túnica y el bastón la
## cruceta no hace nada (ni sin armas ni armado); con el sombrero ya obtenido, alterna caballero y hechicero.

var nivel: NivelTutorial


func inicio() -> Vector3:
	return Vector3(9.85, MapaTutorial.altura_pisable(Vector2(9.85, 33.25)), 33.25)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()  # de pie y armado
	await _esperar(0.2)
	_colocar(inicio())
	_restaurar_eventos(&"atuendo_sig")
	_restaurar_eventos(&"atuendo_ant")
	await _esperar(0.8)
	var e: Equipo = jugador.equipo
	_comprobar(e.tiene(Equipo.ESPADA) and e.tiene(Equipo.ESCUDO) and not e.tiene(Equipo.TUNICA),
			"tutorial_atuendo: (preparación) armado y sin la túnica")
	await _comprobar_nada("armado (solo el caballero en la ruleta)", &"atuendo_sig")
	await _comprobar_nada("armado, ←", &"atuendo_ant")
	# Sin armas (como al despertar): ruleta vacía
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	e.obtenidas = [Equipo.CORAZA]
	await _esperar(0.3)
	await _comprobar_nada("sin armas (ruleta vacía)", &"atuendo_sig")
	# Con el sombrero obtenido: funciona
	e.obtenidas = [Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO, Equipo.TUNICA, Equipo.BASTON]
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	await _esperar(0.3)
	await _boton_mando(JOY_BUTTON_DPAD_RIGHT)
	await _esperar(0.7)
	_comprobar(e.vestimenta == Equipo.TUNICA and e.arma == Equipo.BASTON, "tutorial_atuendo: con el sombrero, la cruceta → pone el hechicero",
			"%s/%s" % [e.vestimenta, e.arma])
	await _boton_mando(JOY_BUTTON_DPAD_LEFT)
	await _esperar(0.7)
	_comprobar(e.vestimenta == Equipo.CORAZA and e.arma == Equipo.ESPADA and e.defensa == Equipo.ESCUDO,
			"tutorial_atuendo: y la cruceta ← vuelve al caballero", "%s/%s/%s" % [e.vestimenta, e.arma, e.defensa])
	_terminar()


func _comprobar_nada(que: String, accion: StringName) -> void:
	var antes := "%s/%s/%s" % [jugador.equipo.vestimenta, jugador.equipo.arma, jugador.equipo.defensa]
	await _pulsar(accion)
	await get_tree().physics_frame
	var empezo := jugador.estado == Jugador.Estado.ATUENDO
	await _esperar(0.6)
	var despues := "%s/%s/%s" % [jugador.equipo.vestimenta, jugador.equipo.arma, jugador.equipo.defensa]
	_comprobar(not empezo and antes == despues, "tutorial_atuendo: %s: la cruceta no hace nada" % que, "%s → %s" % [antes, despues])
