extends "res://pruebas/prueba.gd"
## Esperanza al morir y al reaparecer (tarea muerte-souls), sobre una instancia nueva de EstadoJuego: el montón, la
## segunda muerte, el 1 de partida, el memorial activo y las llamitas fijas.

const SCRIPT := preload("res://scripts/nucleo/estado_juego.gd")
const ESCENA := "res://escenas/tutorial.tscn"


func prueba_morir_con_esperanza() -> void:
	var e: Node = SCRIPT.new()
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
	var e: Node = SCRIPT.new()
	iguales(e.perder_esperanza(ESCENA, Vector3.ZERO), 0, "con 0 no hay montón")
	comprobar(not e.hay_monton_en(ESCENA), "ni registro")
	e.dar_esperanza_inicial()
	iguales(e.esperanza, 1, "y se reaparece con 1 igualmente")
	e.free()


func prueba_segunda_muerte() -> void:
	var e: Node = SCRIPT.new()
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
	var e: Node = SCRIPT.new()
	e.sumar_esperanza(3)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.dar_esperanza_inicial()
	iguales(e.recoger_monton(), 3, "recoger devuelve lo recuperado")
	iguales(e.esperanza, 4, "y lo suma a la que hubiera")
	comprobar(not e.hay_monton_en(ESCENA), "el registro se borra")
	iguales(e.recoger_monton(), 0, "sin montón no recupera nada")
	e.free()


func prueba_avisos() -> void:
	var e: Node = SCRIPT.new()
	var cambios := [0]
	e.monton_cambiado.connect(func() -> void: cambios[0] += 1)
	e.sumar_esperanza(2)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.recoger_monton()
	iguales(cambios[0], 2, "avisa al crearse y al recogerse")
	e.free()


func prueba_memorial_activo() -> void:
	var e: Node = SCRIPT.new()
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
	var e: Node = SCRIPT.new()
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "la primera vez, se suelta")
	comprobar(e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "la segunda, ya estaba soltada")
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaE2"), "otra llamita, otra cuenta")
	e.reiniciar_partida()
	comprobar(not e.soltar_llamita_fija(ESCENA, &"LlamitaF1"), "Reiniciar las devuelve")
	e.free()


func prueba_reiniciar_borra_el_monton() -> void:
	var e: Node = SCRIPT.new()
	e.sumar_esperanza(2)
	e.perder_esperanza(ESCENA, Vector3.ZERO)
	e.reiniciar_partida()
	comprobar(not e.hay_monton_en(ESCENA), "Reiniciar borra el montón")
	e.free()
