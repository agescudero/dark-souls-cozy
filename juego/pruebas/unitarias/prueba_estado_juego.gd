extends "res://pruebas/prueba.gd"
## Estado de la partida (autoload EstadoJuego; tutorial-v1, CA12): la esperanza suma y avisa con su señal, y
## reiniciar_partida() lo pone todo a cero. Se prueba sobre una instancia nueva del script para no tocar el autoload.

const SCRIPT := preload("res://scripts/nucleo/estado_juego.gd")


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
	e.cinematica_ruinas_vista = true
	e.guardar_checkpoint(Transform3D(Basis(), Vector3(30.3, 0, 8)))
	var avisos: Array[int] = []
	e.esperanza_cambiada.connect(func(total: int) -> void: avisos.append(total))
	e.reiniciar_partida()
	comprobar(e.esperanza == 0 and not e.esperanza_vista and not e.cinematica_ruinas_vista
			and not e.hay_checkpoint, "reiniciar_partida lo pone todo a cero")
	iguales(avisos, [0] as Array[int], "y avisa de que la esperanza vuelve a 0")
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
