extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 5: Reiniciar (CA21). Con la partida avanzada (esperanza, checkpoint en CP2, cinemática vista, lección
## superada, mensaje de la primera llamita visto), la tecla R pone EstadoJuego a cero y recarga el tutorial desde ①: el
## caballero tendido junto a la hoguera, sin arma ni escudo.
## La escena se recarga y con ella este nodo, así que el guion sigue en la instancia nueva (_fase es estática, como en
## «reinicio»).

static var _fase := 0


func inicio() -> Vector3:
	if _fase == 0:
		return _en(MapaTutorial.BEATS[&"CP2"])
	return jugador.global_position  # tras recargar: donde lo deje el nivel (①)


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	if _fase == 0:
		_fase = 1
		var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
		nivel.inicio.omitir()
		await _esperar(0.5)
		EstadoJuego.sumar_esperanza(3)
		EstadoJuego.esperanza_vista = true
		EstadoJuego.cinematica_ruinas_vista = true
		EstadoJuego.leccion_bloqueo = true
		await _esperar(0.3)  # el Checkpoint CP2 ve al caballero y lo guarda
		var cp2 := nivel.get_node(^"Marcadores/CP2") as Checkpoint
		_comprobar(cp2.activo() and EstadoJuego.esperanza == 3, "tutorial_reinicio: la partida va avanzada (CP2, esperanza 3)")
		var r := InputEventKey.new()
		r.physical_keycode = KEY_R
		InputMap.action_add_event(&"reiniciar", r)
		_pulsar_sin_esperar(KEY_R)  # sin await: tras recargar, este nodo ya no existe
		return
	await _esperar(0.6)
	var escena := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	_comprobar(escena == "res://escenas/tutorial.tscn", "tutorial_reinicio: R recarga el tutorial", escena)
	var e := EstadoJuego
	_comprobar(e.esperanza == 0 and not e.hay_checkpoint and e.checkpoint_orden == 0 and not e.esperanza_vista
			and not e.cinematica_ruinas_vista and not e.leccion_bloqueo,
			"tutorial_reinicio: Reiniciar pone EstadoJuego a cero (CA21)")
	var inicio_mapa: Vector2 = MapaTutorial.BEATS[&"Inicio"]
	var p := Vector2(jugador.global_position.x, jugador.global_position.z)
	_comprobar(p.distance_to(inicio_mapa) < 0.3 and jugador.guion.esta_tendido(),
			"tutorial_reinicio: vuelve a ①, tendido junto a la hoguera (CA21)", str(p))
	_comprobar(jugador.equipo.arma == Equipo.NADA and jugador.equipo.defensa == Equipo.NADA,
			"tutorial_reinicio: sin arma ni escudo")
	_comprobar(not get_tree().paused, "tutorial_reinicio: no queda en pausa")
	_terminar()
