extends "res://pruebas/prueba.gd"
## Estado de la partida: EstadoJuego, muerte tipo Souls, reglas de reinicio, memorial, sorteo de esperanza y cuentas de resurrección.


# ══ de prueba_estado_juego ══
const SCRIPT := preload("res://scripts/nucleo/estado_juego.gd")
const TUTORIAL := "res://escenas/tutorial.tscn"


func prueba_autoload() -> void:
	var raiz := (Engine.get_main_loop() as SceneTree).root
	comprobar(raiz.get_node_or_null(^"EstadoJuego") != null, "existe el autoload EstadoJuego")


func prueba_esperanza() -> void:
	var e: Node = SCRIPT.new()
	var avisos: Array[int] = []
	e.esperanza_cambiada.connect(func(total: int) -> void: avisos.append(total))
	iguales(e.esperanza, 0, "la partida empieza sin esperanza")
	e.sumar_esperanza(1)
	e.sumar_esperanza(2)
	iguales(e.esperanza, 3, "sumar 1 y luego 2 da 3")
	iguales(avisos, [1, 3] as Array[int], "cada suma avisa con el total")
	e.sumar_esperanza(0)
	iguales(avisos.size(), 2, "sumar 0 no avisa")
	e.free()


func prueba_reiniciar_partida() -> void:
	var e: Node = SCRIPT.new()
	e.sumar_esperanza(4)
	e.esperanza_vista = true
	e.curar_visto = true
	e.cinematica_ruinas_vista = true
	e.presagio_t2_visto = true
	e.salva_t2_vista = true
	e.rodar_visto = true
	e.mago_negro_vencido = true
	e.sombrero_inspeccionado = true
	e.panoramica_vista = true
	e.vista_arcana_vista = true
	e.ejercito_vencido = true
	e.titulo_descenso_visto = true
	e.fijar_memorial_activo(TUTORIAL, &"aliado", Transform3D(Basis(), Vector3(30.3, 0, 8)))
	var avisos: Array[int] = []
	e.esperanza_cambiada.connect(func(total: int) -> void: avisos.append(total))
	e.reiniciar_partida()
	comprobar(e.esperanza == 0 and not e.esperanza_vista and not e.curar_visto and not e.cinematica_ruinas_vista \
			and not e.presagio_t2_visto and not e.salva_t2_vista and not e.rodar_visto
			and not e.mago_negro_vencido and not e.sombrero_inspeccionado and not e.panoramica_vista and not e.vista_arcana_vista and not e.ejercito_vencido and not e.titulo_descenso_visto
			and not e.memorial_activo_en(TUTORIAL),
			"reiniciar_partida lo pone todo a cero (memorial activo incluido)")
	iguales(avisos, [0] as Array[int], "y avisa de que la esperanza vuelve a 0")
	e.free()


## Contador del seguro del sorteo de esperanza (tarea esperanza-enemigos, CA3): sube sin premio, vuelve a 0 con premio
## y con «Reiniciar»; ni el memorial ni la esperanza lo tocan.
func prueba_sorteo_esperanza() -> void:
	var e: Node = SCRIPT.new()
	iguales(e.muertes_sin_esperanza, 0, "la partida empieza con el contador a 0")
	comprobar(not e.sortear_esperanza(0.0), "con probabilidad 0 no hay premio")
	comprobar(not e.sortear_esperanza(0.0), "con probabilidad 0 no hay premio (2)")
	iguales(e.muertes_sin_esperanza, 2, "dos fallos suben el contador a 2")
	e.sumar_esperanza(1)
	e.fijar_memorial_activo(TUTORIAL, &"aliado", Transform3D.IDENTITY)
	iguales(e.muertes_sin_esperanza, 2, "recoger esperanza o fijar un memorial no tocan el contador")
	comprobar(not e.sortear_esperanza(0.0), "tercer fallo")
	comprobar(not e.sortear_esperanza(0.0), "cuarto fallo")
	iguales(e.muertes_sin_esperanza, 4, "cuatro fallos: contador a 4")
	comprobar(e.sortear_esperanza(0.0), "la quinta muerte cobra el seguro")
	iguales(e.muertes_sin_esperanza, 0, "con premio el contador vuelve a 0")
	comprobar(e.sortear_esperanza(1.0), "probabilidad 1: premio siempre")
	e.sortear_esperanza(0.0)
	e.sortear_esperanza(0.0)
	iguales(e.muertes_sin_esperanza, 2, "dos fallos más")
	comprobar(e.sortear_esperanza(0.0, true), "un jefe da siempre, también con probabilidad 0")
	iguales(e.muertes_sin_esperanza, 0, "el premio de un jefe pone el contador a 0")
	e.sortear_esperanza(0.0)
	e.reiniciar_partida()
	iguales(e.muertes_sin_esperanza, 0, "reiniciar_partida pone el contador a 0")
	# Misma semilla, misma secuencia.
	var a: Array[bool] = []
	var b: Array[bool] = []
	e.fijar_semilla(42)
	for i in 50:
		a.append(e.sortear_esperanza(0.3))
	e.reiniciar_partida()
	e.fijar_semilla(42)
	for i in 50:
		b.append(e.sortear_esperanza(0.3))
	comprobar(a == b, "con la misma semilla el autoload da la misma secuencia")
	e.free()


func prueba_sin_leccion_de_bloqueo() -> void:
	var e: Node = SCRIPT.new()
	comprobar(not &"leccion_bloqueo" in e, "ya no existe el indicador de la lección de bloqueo (curar-tutorial-esperanza-menus)")
	e.free()


## Curarse gasta esperanza (curar-tutorial-esperanza-menus, CA6).
func prueba_gastar_esperanza() -> void:
	var e: Node = SCRIPT.new()
	var avisos: Array[int] = []
	e.esperanza_cambiada.connect(func(total: int) -> void: avisos.append(total))
	e.sumar_esperanza(2)
	comprobar(e.gastar_esperanza(1), "con 2, gastar 1 se puede")
	iguales(e.esperanza, 1, "y queda 1")
	comprobar(not e.gastar_esperanza(2), "con 1, gastar 2 no se puede")
	iguales(e.esperanza, 1, "y no cambia (nunca baja de 0)")
	comprobar(not e.gastar_esperanza(0), "gastar 0 no hace nada")
	comprobar(e.gastar_esperanza(1), "gastar la última se puede")
	iguales(e.esperanza, 0, "y queda a 0")
	comprobar(not e.gastar_esperanza(1), "sin esperanza no se gasta")
	iguales(avisos, [2, 1, 0] as Array[int], "solo avisa cuando cambia, con el total")
	e.free()


## Oro (tarea mas-mejoras-tutorial, CA6): suma y avisa con el total y el cambio; gastar nunca baja de 0; reiniciar lo
## pone a 0 y avisa si había.
func prueba_oro() -> void:
	var e: Node = SCRIPT.new()
	var avisos: Array[Vector2i] = []
	e.oro_cambiado.connect(func(total: int, cambio: int) -> void: avisos.append(Vector2i(total, cambio)))
	iguales(e.oro, 0, "la partida empieza sin oro")
	e.sumar_oro(1)
	e.sumar_oro(2)
	iguales(e.oro, 3, "sumar 1 y luego 2 da 3")
	e.sumar_oro(0)
	e.sumar_oro(-4)
	iguales(e.oro, 3, "sumar 0 o un negativo no hace nada")
	comprobar(e.gastar_oro(2), "con 3, gastar 2 se puede")
	comprobar(not e.gastar_oro(2), "con 1, gastar 2 no se puede")
	iguales(e.oro, 1, "y no cambia (nunca baja de 0)")
	comprobar(not e.gastar_oro(0), "gastar 0 no hace nada")
	iguales(avisos, [Vector2i(1, 1), Vector2i(3, 2), Vector2i(1, -2)] as Array[Vector2i],
			"solo avisa cuando cambia, con el total y el cambio")
	avisos.clear()
	e.reiniciar_partida()
	iguales(e.oro, 0, "reiniciar_partida pone el oro a 0")
	iguales(avisos, [Vector2i(0, -1)] as Array[Vector2i], "y avisa de que vuelve a 0")
	avisos.clear()
	e.reiniciar_partida()
	comprobar(avisos.is_empty(), "sin oro, reiniciar no avisa")
	e.free()


## Tarea pulido-tutorial: el aviso de fijar sale una vez por partida; «Reiniciar» lo pone a cero.
func prueba_fijar_visto() -> void:
	var e: Node = SCRIPT.new()
	comprobar(not e.fijar_visto, "la partida empieza sin fijar")
	e.fijar_visto = true
	e.reiniciar_partida()
	comprobar(not e.fijar_visto, "reiniciar_partida lo pone a cero")
	e.free()


## Tarea animacion-despertar: la cinemática del despertar es una sola vez por partida; «Reiniciar» la devuelve.
func prueba_despertar_visto() -> void:
	var e: Node = SCRIPT.new()
	comprobar(not e.despertar_visto, "la partida empieza sin haber despertado")
	e.despertar_visto = true
	e.reiniciar_partida()
	comprobar(not e.despertar_visto, "reiniciar_partida lo pone a cero")
	e.free()


# ══ de prueba_muerte_souls ══
const SCRIPT_muerte_souls := preload("res://scripts/nucleo/estado_juego.gd")
const ESCENA := "res://escenas/tutorial.tscn"


func prueba_morir_con_esperanza() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	e.sumar_esperanza(4)
	iguales(e.perder_esperanza(ESCENA, Vector3(1, 0, 2)), 4, "el montón lleva todo lo llevado")
	iguales(e.esperanza, 0, "la esperanza queda a 0")
	comprobar(e.hay_monton_en(ESCENA), "hay montón en su escena")
	comprobar(not e.hay_monton_en("res://otra.tscn"), "no en otra")
	casi(e.monton["posicion"].distance_to(Vector3(1, 0, 2)), 0.0, "en el sitio de la muerte")
	e.dar_esperanza_inicial()
	iguales(e.esperanza, 1, "se reaparece con 1")
	e.free()


func prueba_morir_sin_esperanza() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	iguales(e.perder_esperanza(ESCENA, Vector3.ZERO), 0, "con 0 no hay montón")
	comprobar(not e.hay_monton_en(ESCENA), "ni registro")
	e.dar_esperanza_inicial()
	iguales(e.esperanza, 1, "y se reaparece con 1 igualmente")
	e.free()


func prueba_segunda_muerte() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	e.sumar_esperanza(3)
	e.perder_esperanza(ESCENA, Vector3(1, 0, 1))
	e.dar_esperanza_inicial()
	iguales(e.perder_esperanza(ESCENA, Vector3(9, 0, 9)), 1, "morir con el montón sin recoger: el nuevo lleva lo llevado (1)")
	iguales(e.monton["valor"], 1, "el viejo (3) se perdió para siempre")
	casi(e.monton["posicion"].distance_to(Vector3(9, 0, 9)), 0.0, "y el nuevo está donde cayó ahora")
	e.dar_esperanza_inicial()
	e.gastar_esperanza(1)  # se cura
	iguales(e.perder_esperanza(ESCENA, Vector3(5, 0, 5)), 0, "con 0 y un montón a la vista: el viejo se pierde y no hay nuevo")
	comprobar(not e.hay_monton_en(ESCENA), "no queda ninguno")
	e.free()


func prueba_recoger() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	e.sumar_esperanza(3)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.dar_esperanza_inicial()
	iguales(e.recoger_monton(), 3, "recoger devuelve lo recuperado")
	iguales(e.esperanza, 4, "y lo suma a la que hubiera")
	comprobar(not e.hay_monton_en(ESCENA), "el registro se borra")
	iguales(e.recoger_monton(), 0, "sin montón no recupera nada")
	e.free()


func prueba_avisos() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	var cambios := [0]
	e.monton_cambiado.connect(func() -> void: cambios[0] += 1)
	e.sumar_esperanza(2)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.recoger_monton()
	iguales(cambios[0], 2, "avisa al crearse y al recogerse")
	e.free()


func prueba_memorial_activo() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	comprobar(not e.memorial_activo_en(ESCENA), "al empezar no hay memorial al que volver")
	e.fijar_memorial_activo(ESCENA, &"aliado", Transform3D(Basis(), Vector3(3, 0, 4)))
	comprobar(e.memorial_activo_en(ESCENA), "tras formarlo, sí")
	comprobar(not e.memorial_activo_en("res://otra.tscn"), "solo en su escena")
	e.fijar_memorial_activo(ESCENA, &"foso", Transform3D(Basis(), Vector3(8, 0, 8)))
	iguales(e.memorial_activo["id"], &"foso", "el último manda")
	e.reiniciar_partida()
	comprobar(not e.memorial_activo_en(ESCENA), "Reiniciar lo borra")
	e.free()


func prueba_llamitas_fijas() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "la primera vez, se suelta")
	comprobar(e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "la segunda, ya estaba soltada")
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaE2"), "otra llamita, otra cuenta")
	e.reiniciar_partida()
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "Reiniciar las devuelve")
	e.free()


func prueba_reiniciar_borra_el_monton() -> void:
	var e: Node = SCRIPT_muerte_souls.new()
	e.sumar_esperanza(2)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.reiniciar_partida()
	comprobar(not e.hay_monton_en(ESCENA), "Reiniciar borra el montón")
	e.free()


# ══ de prueba_reglas_reinicio ══
func prueba_quien_se_reinicia() -> void:
	var zonas := [&"patio"]
	comprobar(ReglasReinicio.se_reinicia(false, true, &"plaza", zonas), "un enemigo normal, fuera de la zona del memorial, sí")
	comprobar(not ReglasReinicio.se_reinicia(false, true, &"patio", zonas), "en la zona de un memorial formado, no")
	comprobar(not ReglasReinicio.se_reinicia(true, true, &"plaza", zonas), "un jefe, nunca")
	comprobar(not ReglasReinicio.se_reinicia(false, false, &"plaza", zonas), "un lacayo de jefe (reinicio_memorial = false), no")
	comprobar(ReglasReinicio.se_reinicia(false, true, &"", zonas), "sin zona (un pasillo), sí")
	comprobar(ReglasReinicio.se_reinicia(false, true, &"patio", []), "sin memoriales formados, todos")


func prueba_monton() -> void:
	iguales(ReglasReinicio.monton_al_morir(5), 5, "se deja todo lo que se llevaba")
	iguales(ReglasReinicio.monton_al_morir(0), 0, "con 0 no hay montón")
	iguales(ReglasReinicio.monton_al_morir(-2), 0, "nunca negativo")
	iguales(ReglasReinicio.ESPERANZA_AL_REAPARECER, 1, "se reaparece con 1")


# ══ de prueba_memorial ══
func prueba_zona_en_calma() -> void:
	comprobar(ReglasMemorial.puede_usarse(0), "sin enemigos vivos en la zona, se puede usar")
	comprobar(not ReglasMemorial.puede_usarse(1), "con uno vivo, no")
	comprobar(not ReglasMemorial.puede_usarse(3), "con varios, no")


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


# ══ de prueba_sorteo_esperanza ══
func prueba_valores() -> void:
	iguales(SorteoEsperanza.MAX_SIN_PREMIO, 4, "el seguro salta tras 4 muertes sin premio")


func prueba_tirada_contra_probabilidad() -> void:
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.10), "tirada 0,10 < 0,25: premio")
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.0), "tirada 0 < 0,25: premio")
	comprobar(not SorteoEsperanza.hay_premio(0, 0.25, 0.25), "tirada = probabilidad: no hay premio (es estricto)")
	comprobar(not SorteoEsperanza.hay_premio(0, 0.25, 0.90), "tirada 0,90 >= 0,25: no hay premio")
	comprobar(not SorteoEsperanza.hay_premio(3, 0.0, 0.99), "con 3 sin premio todavía no hay seguro")


func prueba_seguro() -> void:
	comprobar(SorteoEsperanza.hay_premio(4, 0.25, 0.99), "con 4 sin premio, premio con cualquier tirada")
	comprobar(SorteoEsperanza.hay_premio(4, 0.0, 0.99), "el seguro vale aunque la probabilidad sea 0")
	comprobar(SorteoEsperanza.hay_premio(9, 0.25, 0.99), "por encima de 4 (no debería pasar) también")


func prueba_jefe() -> void:
	comprobar(SorteoEsperanza.hay_premio(0, 0.0, 0.99, true), "un jefe siempre da")
	comprobar(SorteoEsperanza.hay_premio(0, 0.25, 0.99, true), "un jefe siempre da, sea cual sea su probabilidad")


func prueba_contador() -> void:
	iguales(SorteoEsperanza.contador_tras(0, false), 1, "sin premio suma 1")
	iguales(SorteoEsperanza.contador_tras(3, false), 4, "sin premio suma 1 (3 → 4)")
	iguales(SorteoEsperanza.contador_tras(2, true), 0, "con premio vuelve a 0")
	iguales(SorteoEsperanza.contador_tras(4, true), 0, "con el seguro vuelve a 0")


func _racha_maxima(semilla: int, probabilidad: float, muertes: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var sin := 0
	var maxima := 0
	var premios := 0
	var secuencia: Array[bool] = []
	for i in muertes:
		var premio := SorteoEsperanza.hay_premio(sin, probabilidad, rng.randf())
		sin = SorteoEsperanza.contador_tras(sin, premio)
		maxima = maxi(maxima, sin)
		if premio:
			premios += 1
		secuencia.append(premio)
	return [maxima, premios, secuencia]


func prueba_nunca_mas_de_4_seguidas_y_es_reproducible() -> void:
	for p: float in [0.0, 0.25, 0.30, 0.50]:
		var r := _racha_maxima(12345, p, 10000)
		comprobar(r[0] <= 4, "con p = %s nunca hay más de 4 muertes seguidas sin premio" % p, "racha %d" % r[0])
	var a := _racha_maxima(777, 0.25, 10000)
	var b := _racha_maxima(777, 0.25, 10000)
	comprobar(a[2] == b[2], "la misma semilla da la misma secuencia")
	var c := _racha_maxima(778, 0.25, 10000)
	comprobar(a[2] != c[2], "otra semilla da otra secuencia")
	# Nota de balance del SPEC: con p = 0,25 el seguro sube la tasa real a ≈ 33 %.
	var tasa := float(a[1]) / 10000.0
	comprobar(tasa > 0.30 and tasa < 0.36, "la tasa real con p = 0,25 ronda el 33 %", "tasa %.3f" % tasa)


# ══ de prueba_cuentas_resurreccion ══
func _avanzar(c: CuentasResurreccion, segundos: float) -> Dictionary:
	var hilo: Array = []
	var en_pie: Array = []
	var t := 0.0
	while t < segundos - 0.0001:
		var r := c.avanzar(0.1)
		hilo.append_array(r[&"hilo"])
		en_pie.append_array(r[&"en_pie"])
		t += 0.1
	return {&"hilo": hilo, &"en_pie": en_pie}


func prueba_hilo_y_en_pie() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	var r := _avanzar(c, 8.3)
	comprobar(r[&"hilo"].is_empty() and not c.tiene_hilo(&"L1"), "a los 8,3 s aún no hay hilo")
	r = _avanzar(c, 0.4)
	iguales(r[&"hilo"], [&"L1"], "a los 8,5 s sale el hilo")
	comprobar(c.tiene_hilo(&"L1") and r[&"en_pie"].is_empty(), "con hilo, aún no está en pie")
	r = _avanzar(c, 1.4)
	comprobar(r[&"hilo"].is_empty(), "el hilo sale una sola vez")
	iguales(r[&"en_pie"], [&"L1"], "a los 10 s está en pie")
	comprobar(not c.tiene(&"L1") and c.cuantas() == 0, "al levantarse la cuenta termina")


func prueba_herir_al_jefe_pone_a_cero() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	c.alta(&"L2")
	_avanzar(c, 9.0)
	iguales(c.herir_jefe().size(), 2, "herirle rompe los dos hilos")
	comprobar(not c.tiene_hilo(&"L1") and not c.tiene_hilo(&"L2"), "ya no hay hilos")
	casi(c.progreso(&"L1"), 0.0, "la cuenta vuelve a cero")
	var r := _avanzar(c, 9.9)
	comprobar(r[&"en_pie"].is_empty(), "tras herirle hacen falta otros 10 s completos")
	r = _avanzar(c, 0.2)
	iguales(r[&"en_pie"].size(), 2, "a los 10 s tras el golpe se levantan")


func prueba_cuentas_independientes() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	_avanzar(c, 6.0)
	c.alta(&"L2")
	var r := _avanzar(c, 2.6)
	iguales(r[&"hilo"], [&"L1"], "el primero ya tiene hilo y el segundo no")
	r = _avanzar(c, 1.5)
	iguales(r[&"en_pie"], [&"L1"], "se levantan por orden de caída")
	comprobar(c.tiene(&"L2"), "el segundo sigue contando")
	casi(c.progreso(&"L2"), 4.1 / 10.0, "progreso del segundo", 0.02)


func prueba_pausa_y_vaciado() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"L1")
	c.pausar()
	var r := _avanzar(c, 20.0)
	comprobar(r[&"hilo"].is_empty() and r[&"en_pie"].is_empty() and c.tiene(&"L1"), "en pausa no avanza nada")
	c.reanudar()
	r = _avanzar(c, 10.1)
	iguales(r[&"en_pie"], [&"L1"], "al reanudar sigue donde estaba")
	c.alta(&"L2")
	c.vaciar()
	iguales(c.cuantas(), 0, "vaciar quita todo")
	c.alta(&"L3")
	c.alta(&"L3")
	iguales(c.cuantas(), 1, "dar de alta dos veces no duplica")


func prueba_valores_ajustables() -> void:
	var c := CuentasResurreccion.new()
	c.t_hilo = 1.0
	c.t_en_pie = 2.0
	c.alta(&"X")
	var r := _avanzar(c, 1.1)
	iguales(r[&"hilo"], [&"X"], "el hilo sigue el valor exportado")
	r = _avanzar(c, 1.0)
	iguales(r[&"en_pie"], [&"X"], "y el tiempo en pie también")


func prueba_duracion_propia_por_esqueleto() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"corto", 6.0)
	c.alta(&"largo", 12.0)
	var r := _avanzar(c, 4.6)
	iguales(r[&"hilo"], [&"corto"], "el hilo del corto sale 1,5 s antes de su final (a los 4,5 s)")
	r = _avanzar(c, 1.5)
	iguales(r[&"en_pie"], [&"corto"], "el corto se levanta a los 6 s y el largo no")
	comprobar(c.tiene(&"largo") and not c.tiene_hilo(&"largo"), "el largo sigue contando")
	r = _avanzar(c, 6.0)
	iguales(r[&"en_pie"], [&"largo"], "el largo se levanta a los 12 s")


func prueba_herir_conserva_duraciones_y_escalona() -> void:
	var c := CuentasResurreccion.new()
	c.alta(&"corto", 6.0)
	c.alta(&"largo", 12.0)
	_avanzar(c, 5.0)
	c.herir_jefe()
	casi(c.total_de(&"largo"), 12.0, "herirle no cambia la duración")
	var r := _avanzar(c, 5.9)
	comprobar(r[&"en_pie"].is_empty(), "tras herirle ninguno se alza antes de su tiempo")
	r = _avanzar(c, 0.2)
	iguales(r[&"en_pie"], [&"corto"], "primero el corto")
	r = _avanzar(c, 6.0)
	iguales(r[&"en_pie"], [&"largo"], "seis segundos después, el largo")


func prueba_sorteo_en_rango_y_separado() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var c := CuentasResurreccion.new()
	var totales: Array[float] = []
	for i in 9:
		totales.append(c.alta_sorteada(i, rng, 6.0, 14.0))
	for t: float in totales:
		comprobar(t >= 6.0 and t <= 14.0 + 0.001, "duración dentro de 6–14 s (%.2f)" % t)
	var f4 := CuentasResurreccion.new()
	var t4 := f4.alta_sorteada(&"x", rng, 6.0, 14.0, 1.6)
	comprobar(t4 >= 9.6 and t4 <= 22.4 + 0.001, "en la fase 4 va de 9,6 a 22,4 s (%.2f)" % t4)
	# Separación: con otra cuenta que acaba a los 10 s, un sorteo en 9–12 s nunca acaba a menos de 1 s de ella.
	rng.seed = 1
	for i in 20:
		var d := CuentasResurreccion.new()
		d.alta(&"a", 10.0)
		var n := d.alta_sorteada(&"b", rng, 9.0, 12.0)
		comprobar(n >= 11.0 - 0.0001 and n <= 12.0, "acaba al menos 1 s después de la otra (%.2f)" % n)


## t5-zarzal: el hoyo abierto y su llamita se olvidan al empezar partida; la consulta de la llamita no la marca.
func prueba_hoyo_del_zarzal() -> void:
	var e := (load("res://scripts/nucleo/estado_juego.gd") as GDScript).new() as Node
	comprobar(not e.llamita_fija_soltada("x", &"LlamitaHoyo") and not e.llamita_fija_soltada("x", &"LlamitaHoyo"),
			"consultar la llamita del hoyo no la marca")
	e.soltar_llamita_fija("x", &"LlamitaHoyo")
	comprobar(e.llamita_fija_soltada("x", &"LlamitaHoyo"), "recogida, queda marcada")
	e.tablones_descenso = true
	e.reiniciar_partida()
	comprobar(not e.tablones_descenso and not e.llamita_fija_soltada("x", &"LlamitaHoyo"), "partida nueva: tablas y llamita")
	comprobar(not e.refugiado_descenso, "partida nueva: el refugiado empieza sin salvar")
	e.refugiado_descenso = true
	e.reiniciar_partida()
	comprobar(not e.refugiado_descenso, "reiniciar olvida al refugiado")
	e.free()
