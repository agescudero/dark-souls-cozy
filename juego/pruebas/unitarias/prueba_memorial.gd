extends "res://pruebas/prueba.gd"
## Reglas del memorial (clase pura ReglasMemorial; tarea mecanica-memorial): zona en calma, a quién se reinicia,
## tutorial frente a demo, puesto donde se arrodilla y punto de reaparición. Y los memoriales formados en EstadoJuego.


func prueba_zona_en_calma() -> void:
	comprobar(ReglasMemorial.puede_usarse(0), "sin enemigos vivos en la zona, se puede usar")
	comprobar(not ReglasMemorial.puede_usarse(1), "con uno vivo, no")
	comprobar(not ReglasMemorial.puede_usarse(3), "con varios, no")


func prueba_quien_se_reinicia() -> void:
	comprobar(ReglasMemorial.se_reinicia(false, true), "un enemigo normal se reinicia")
	comprobar(not ReglasMemorial.se_reinicia(true, true), "un jefe nunca")
	comprobar(not ReglasMemorial.se_reinicia(false, false), "los del tutorial (reinicio_memorial = false), no")
	comprobar(not ReglasMemorial.se_reinicia(true, false), "jefe y sin reinicio, tampoco")


func prueba_tutorial_frente_a_demo() -> void:
	comprobar(not ReglasMemorial.reinicia_al_descansar(true), "en el tutorial descansar no reinicia")
	comprobar(ReglasMemorial.reinicia_al_descansar(false), "en la demo sí")
	comprobar(not ReglasMemorial.reinicia_al_morir(true), "en el tutorial morir no reinicia a todos")
	comprobar(ReglasMemorial.reinicia_al_morir(false), "en la demo sí")
	iguales(ReglasMemorial.ORDEN, 100, "el checkpoint del memorial va por encima de CP1 y CP2")


func prueba_puesto() -> void:
	var centro := Vector3(10, 0, 5)
	var frente := Vector3(0, 0, 1)
	var t := ReglasMemorial.puesto(centro, frente, Vector3(10, 0, 20), 0.9)
	casi(t.origin.distance_to(Vector3(10, 0, 5.9)), 0.0, "llegando por delante, se arrodilla delante a 0,9 m")
	casi(t.basis.z.dot(Vector3(0, 0, -1)), 1.0, "mirando al túmulo")
	t = ReglasMemorial.puesto(centro, frente, Vector3(9, 0, -3), 0.9)
	casi(t.origin.distance_to(Vector3(10, 0, 4.1)), 0.0, "llegando por detrás, se arrodilla detrás")
	casi(t.basis.z.dot(Vector3(0, 0, 1)), 1.0, "también mirando al túmulo")
	t = ReglasMemorial.puesto(centro, Vector3(1, 0.5, 0), Vector3(20, 3, 5), 1.0)
	casi(t.origin.y, 0.0, "el frente se mide en el suelo (sin altura)")
	casi(t.origin.distance_to(Vector3(11, 0, 5)), 0.0, "con el frente inclinado, a 1 m en horizontal")
	casi(t.basis.y.dot(Vector3.UP), 1.0, "erguido")
	# El caso de la demo (frente torcido, llegando de cerca): antes se comparaban direcciones normalizadas (las dos de
	# largo 1) y ganaba un lado u otro por redondeo.
	var c := Vector3(2.72, 0, 10.63)
	var f := Vector3(0.173648, 0, 0.984808)
	t = ReglasMemorial.puesto(c, f, Vector3(2.95, 0, 11.91), 0.9)
	casi(t.origin.distance_to(c + f * 0.9), 0.0, "frente torcido, llegando por delante: delante")
	t = ReglasMemorial.puesto(c, f, Vector3(2.04, 0, 10.15), 0.9)
	casi(t.origin.distance_to(c - f * 0.9), 0.0, "frente torcido, llegando por detrás: detrás")


func prueba_frente_tumulo() -> void:
	var c := Vector3(10, 0, 5)
	var norte := Vector3(0, 0, -1)  # cámara cenital mirando al norte: arriba en pantalla = -Z
	var r := sqrt(0.5)
	var f := ReglasMemorial.frente_tumulo(c, c + Vector3(-1, 0, -1), norte)
	casi(f.distance_to(Vector3(-r, 0, r)), 0.0, "desde arriba a la izquierda: abajo a la izquierda (se invierte solo lo vertical)")
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(-1, 0, 1), norte)
	casi(f.distance_to(Vector3(-r, 0, r)), 0.0, "desde abajo a la izquierda: igual")
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(2, 0, -0.5), norte)
	casi(f.distance_to(Vector3(2, 0, 0.5).normalized()), 0.0, "desde arriba a la derecha: abajo a la derecha")
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(0, 0, -3), norte)
	casi(f.distance_to(Vector3(0, 0, 1)), 0.0, "desde justo arriba: hacia abajo")
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(3, 2, 0), norte)
	casi(f.distance_to(Vector3(1, 0, 0)), 0.0, "desde un lado: hacia ese lado, en el suelo")
	# Cámara isométrica (arriba en pantalla = noroeste): «arriba» y «abajo» son diagonales del mundo.
	var iso := Vector3(-1, -0.8, -1)
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(-2, 0, -2), iso)
	casi(f.distance_to(Vector3(r, 0, r)), 0.0, "isométrica, desde arriba en pantalla: hacia abajo en pantalla")
	f = ReglasMemorial.frente_tumulo(c, c + Vector3(-2, 0, 0), iso)
	casi(f.distance_to(Vector3(0, 0, 1)), 0.0, "isométrica, desde arriba a la izquierda: abajo a la izquierda")
	f = ReglasMemorial.frente_tumulo(c, c, norte)
	casi(f.distance_to(Vector3(0, 0, 1)), 0.0, "encima del cuerpo: hacia abajo")


func prueba_puesto_formar() -> void:
	var c := Vector3(10, 0, 5)
	var t := ReglasMemorial.puesto_formar(c, Vector3(7, 1, 1), 0.9)
	casi(t.origin.distance_to(c + Vector3(-3, 0, -4).normalized() * 0.9), 0.0, "del lado desde el que presenta respetos, a 0,9 m")
	casi(t.basis.z.dot(Vector3(3, 0, 4).normalized()), 1.0, "mirando al cuerpo")


func prueba_punto_reaparicion() -> void:
	var t := ReglasMemorial.punto_reaparicion(Vector3(0, 0, 0), Vector3(1, 0, 0), 0.9)
	casi(t.origin.distance_to(Vector3(0.9, 0, 0)), 0.0, "delante del túmulo")
	casi(t.basis.z.dot(Vector3(1, 0, 0)), 1.0, "de espaldas al túmulo, mirando hacia su frente")


func prueba_estado_juego() -> void:
	var e: Node = load("res://scripts/nucleo/estado_juego.gd").new()
	comprobar(not e.memorial_formado("res://a.tscn", &"m1"), "al empezar no hay memoriales")
	e.formar_memorial("res://a.tscn", &"m1")
	comprobar(e.memorial_formado("res://a.tscn", &"m1"), "formado queda formado")
	comprobar(not e.memorial_formado("res://b.tscn", &"m1"), "solo en su escena")
	comprobar(not e.memorial_formado("res://a.tscn", &"m2"), "solo ese memorial")
	e.formar_memorial("res://a.tscn", &"m3", 2.5)
	casi(e.giro_memorial("res://a.tscn", &"m3"), 2.5, "guarda el giro con que se formó el túmulo")
	casi(e.giro_memorial("res://a.tscn", &"m9"), 0.0, "sin formar, giro 0")
	e.reiniciar_partida()
	comprobar(not e.memorial_formado("res://a.tscn", &"m1"), "Reiniciar los borra")
	e.free()
