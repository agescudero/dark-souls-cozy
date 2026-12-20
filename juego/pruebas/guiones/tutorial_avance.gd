extends "res://pruebas/piloto/piloto.gd"
## Opción «Avanzar» del menú (tarea mago-negro-jefe): el botón existe y pide el avance «camara»; al aplicarlo el
## caballero aparece arriba de la escalinata del tramo 3 (ante la cámara de la llama) de pie, con espada y escudo,
## 5 de esperanza y ese punto como sitio de reaparición; el avance se consume y la cámara de la llama no cuenta como alcanzada.


func guion() -> void:
	Controles.forzado = true
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var menu := (load("res://escenas/menu_inicio.tscn") as PackedScene).instantiate()
	var boton := menu.find_child("Avanzar", true, false) as Button
	_comprobar(boton != null and String(boton.get_meta(&"avance", "")) == "camara" and boton.text == "menu_avanzar",
			"tutorial_avance: el menú tiene el botón «Avanzar» con el avance «camara»")
	menu.free()
	EstadoJuego.avance = &"camara"
	var esperanza_antes := EstadoJuego.esperanza
	nivel.aplicar_avance()
	await _esperar(0.6)
	var local := Vector2(jugador.global_position.x, jugador.global_position.z) \
			- Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	_comprobar(local.distance_to(Vector2(20, 29.5)) < 0.6, "tutorial_avance: aparece arriba de la escalinata, ante la cámara",
			"en %s" % local)
	_comprobar(absf(jugador.global_position.y - MapaCamara.altura(local)) < 0.5, "tutorial_avance: con los pies en el suelo",
			"y %.2f, suelo %.2f" % [jugador.global_position.y, MapaCamara.altura(local)])
	_comprobar(jugador.con_control() and jugador.esta_vivo(), "tutorial_avance: de pie y con el control")
	_comprobar(jugador.equipo.arma == Equipo.ESPADA and jugador.equipo.defensa == Equipo.ESCUDO,
			"tutorial_avance: lleva la espada y el escudo")
	_comprobar(EstadoJuego.esperanza == esperanza_antes + 5, "tutorial_avance: 5 de esperanza",
			"%d → %d" % [esperanza_antes, EstadoJuego.esperanza])
	_comprobar(EstadoJuego.memorial_activo_en(get_tree().current_scene.scene_file_path)
			and (EstadoJuego.memorial_activo["transform"] as Transform3D).origin.distance_to(jugador.global_position) < 0.5,
			"tutorial_avance: el punto es el de reaparición")
	_comprobar(EstadoJuego.avance == &"", "tutorial_avance: el avance se consume")
	await _foto("avance")
	_terminar()
