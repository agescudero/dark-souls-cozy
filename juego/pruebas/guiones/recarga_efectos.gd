extends "res://pruebas/piloto/piloto.gd"
## Recargar o cerrar la escena en mitad de los efectos sobre mallas no da errores (tarea fallo-memoria-materiales).
## Reproduce lo que hacía fallar a «memoria» de vez en cuando: «ERROR: Parameter "material" is null» del renderizado
## ficticio cuando la escena se descarga (al recargar o al cerrar) con un efecto encima de una malla.
##
## En cada vuelta enciende a la vez el brillo del canto del escudo de un esqueleto (Efectos.brillo), un destello sobre
## el caballero (Efectos.destello) y sus estrellas de aturdido, y recarga la escena unos fotogramas después, dentro de
## los 0,22 s que dura el brillo. La última vuelta cierra el juego igual de encima (Sonidos.salir descarga la escena).
## La batería cuenta como fallo cualquier ERROR de Godot: no hace falta comprobarlo aquí.
## Con  --caso=brillo | destello | estrellas  solo se enciende ese efecto (para aislar la causa).

const VUELTAS := 3
static var _vuelta := 0  ## sobrevive a recargar la escena


func guion() -> void:
	Controles.forzado = true
	await _esperar(0.3)
	await _encender_efectos()
	_vuelta += 1
	if _vuelta < VUELTAS:
		get_tree().reload_current_scene.call_deferred()
		return
	await _destello_completo()
	await _encender_efectos()  # y el cierre, también con los efectos encima
	_comprobar(true, "recarga_efectos: %d recargas y el cierre con efectos encima" % VUELTAS)
	_terminar()


## Un destello que acaba con normalidad deja las mallas como estaban: sin material superpuesto y sin la conexión a
## tree_exiting que lo quitaría al salir (si quedara, cada destello acumularía una por malla).
func _destello_completo() -> void:
	await _esperar(0.4)  # que acaben los efectos de esta vuelta (el destello aún en curso tiene sus conexiones)
	var mallas := jugador.modelo.find_children("*", "MeshInstance3D", true, false)
	var conexiones := 0
	for m: Node in mallas:
		conexiones += m.tree_exiting.get_connections().size()
	Efectos.destello(jugador.modelo)
	var puestos := 0
	for m: Node in mallas:
		puestos += 1 if (m as MeshInstance3D).material_overlay != null else 0
	await _esperar(0.4)
	var quedan := 0
	var conexiones_despues := 0
	for m: Node in mallas:
		quedan += 1 if (m as MeshInstance3D).material_overlay != null else 0
		conexiones_despues += m.tree_exiting.get_connections().size()
	_comprobar(puestos > 0 and quedan == 0, "recarga_efectos: el destello se pone y se quita",
			"%d mallas con destello, %d siguen con él" % [puestos, quedan])
	_comprobar(conexiones_despues == conexiones, "recarga_efectos: el destello no deja conexiones colgadas",
			"%d → %d" % [conexiones, conexiones_despues])


func _encender_efectos() -> void:
	var caso := "todo"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--caso="):
			caso = a.trim_prefix("--caso=")
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	if caso in ["todo", "brillo"]:
		e._avisar_parry()  # brillo del canto (y su «tin»)
	if caso in ["todo", "destello"]:
		Efectos.destello(jugador.modelo)
	if caso in ["todo", "estrellas"]:
		jugador.aturdimiento.empezar(e.global_position, 1.0)
	# Dentro del brillo (0,22 s): la escena se descarga con el material encima.
	for i in 3:
		await get_tree().physics_frame
