extends "res://pruebas/piloto/piloto.gd"
## Reinicio: «Reiniciar» del menú de pausa y la tecla R recargan la escena sin errores.
## La escena se recarga y con ella este nodo, así que el guion sigue en la instancia nueva (_reinicios es estático).


static var _reinicios := 0

func guion() -> void:
	match _reinicios:
		0:
			_reinicios = 1
			for par: Array in [[&"pausa", KEY_P], [&"atacar", KEY_J]]:
				var ev := InputEventKey.new()
				ev.physical_keycode = par[1]
				InputMap.action_add_event(par[0], ev)
			var abajo := InputEventKey.new()
			abajo.physical_keycode = KEY_DOWN
			InputMap.action_add_event(&"ui_down", abajo)
			await _esperar(0.5)
			await _tecla(KEY_P)
			await _tecla(KEY_DOWN)
			var foco := get_viewport().gui_get_focus_owner() as Button
			_comprobar(foco != null and foco.text == "Reiniciar", "reinicio: el menú de pausa tiene «Reiniciar»")
			_pulsar_sin_esperar(KEY_J)  # sin await: tras recargar, este nodo ya no existe
		1:
			_reinicios = 2
			await _esperar(0.3)
			_comprobar(true, "reinicio: «Reiniciar» del menú de pausa recarga la escena (sin errores)")
			_comprobar(not get_tree().paused, "reinicio: tras reiniciar no queda en pausa")
			_comprobar(jugador.vida == jugador.vida_max(), "reinicio: el caballero empieza con la vida llena")
			var r := InputEventKey.new()
			r.physical_keycode = KEY_R
			InputMap.action_add_event(&"reiniciar", r)
			_pulsar_sin_esperar(KEY_R)
		_:
			await _esperar(0.3)
			_comprobar(true, "reinicio: la tecla R recarga la escena (sin errores)")
			_terminar()
