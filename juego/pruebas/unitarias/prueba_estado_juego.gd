extends "res://pruebas/prueba.gd"
## Estado de la partida (autoload EstadoJuego; tutorial-v1, CA12): la esperanza suma y avisa con su señal, y
## reiniciar_partida() lo pone todo a cero. Se prueba sobre una instancia nueva del script para no tocar el autoload.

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
	e.fijar_memorial_activo(TUTORIAL, &"aliado", Transform3D(Basis(), Vector3(30.3, 0, 8)))
	var avisos: Array[int] = []
	e.esperanza_cambiada.connect(func(total: int) -> void: avisos.append(total))
	e.reiniciar_partida()
	comprobar(e.esperanza == 0 and not e.esperanza_vista and not e.curar_visto and not e.cinematica_ruinas_vista \
			and not e.presagio_t2_visto and not e.salva_t2_vista and not e.rodar_visto
			and not e.mago_negro_vencido and not e.sombrero_inspeccionado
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
