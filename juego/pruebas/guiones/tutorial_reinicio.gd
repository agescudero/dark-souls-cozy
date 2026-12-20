extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 5: Reiniciar (CA21). Con la partida avanzada (esperanza, memorial activo, montón perdido, cinemática vista,
## mensaje de la primera llamita visto), la tecla R pone EstadoJuego a cero y recarga el tutorial desde ①: el
## caballero tendido junto a la hoguera, sin arma ni escudo.
## La escena se recarga y con ella este nodo, así que el guion sigue en la instancia nueva (_fase es estática, como en
## «reinicio»).

static var _fase := 0


func inicio() -> Vector3:
	if _fase == 0:
		return _en(MapaTutorial.BEATS[&"B11"])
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
		EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"aliado", Transform3D(Basis(), jugador.global_position))
		EstadoJuego.perder_esperanza(get_tree().current_scene.scene_file_path, jugador.global_position)  # un montón sin recoger
		EstadoJuego.dar_esperanza_inicial()
		EstadoJuego.soltar_llamita_fija(get_tree().current_scene.scene_file_path, &"LlamitaClaro")  # una llamita fija ya soltada
		_comprobar(EstadoJuego.memorial_activo_en(get_tree().current_scene.scene_file_path) and EstadoJuego.esperanza == 1
				and EstadoJuego.hay_monton_en(get_tree().current_scene.scene_file_path), "tutorial_reinicio: la partida va avanzada (memorial, montón, esperanza 1)")
		var r := InputEventKey.new()
		r.physical_keycode = KEY_R
		InputMap.action_add_event(&"reiniciar", r)
		_pulsar_sin_esperar(KEY_R)  # sin await: tras recargar, este nodo ya no existe
		return
	await _esperar(0.6)
	var escena := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	_comprobar(escena == "res://escenas/tutorial.tscn", "tutorial_reinicio: R recarga el tutorial", escena)
	var e := EstadoJuego
	_comprobar(e.esperanza == 0 and not e.memorial_activo_en(escena) and e.monton.is_empty() and e.llamitas_fijas.is_empty() and not e.esperanza_vista
			and not e.cinematica_ruinas_vista,
			"tutorial_reinicio: Reiniciar pone EstadoJuego a cero (CA21)")
	var inicio_mapa: Vector2 = MapaTutorial.BEATS[&"Inicio"]
	var p := Vector2(jugador.global_position.x, jugador.global_position.z)
	_comprobar(p.distance_to(inicio_mapa) < 0.3 and jugador.guion.esta_tendido(),
			"tutorial_reinicio: vuelve a ①, tendido junto a la hoguera (CA21)", str(p))
	_comprobar(jugador.equipo.arma == Equipo.NADA and jugador.equipo.defensa == Equipo.NADA,
			"tutorial_reinicio: sin arma ni escudo")
	_comprobar(not get_tree().paused, "tutorial_reinicio: no queda en pausa")
	_terminar()
