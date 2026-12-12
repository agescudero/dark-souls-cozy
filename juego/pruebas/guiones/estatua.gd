extends "res://pruebas/piloto/piloto.gd"
## Estatua de la diosa en la zona de inicio (tarea estatua-diosa): encendida, sólida, no se puede subir a ella y no da
## esperanza. Con --capturas: encendida y apagada, los tres zooms y el caballero detrás.

const FRENTE := Vector3(-1.2, 0, 12.55)

var estatua: EstatuaDiosa


func inicio() -> Vector3:
	return FRENTE


func guion() -> void:
	Controles.forzado = true
	estatua = get_tree().current_scene.get_node_or_null(^"EstatuaDiosa") as EstatuaDiosa
	_comprobar(estatua != null and estatua.encendida, "estatua: está en la zona de inicio, encendida")
	if estatua == null:
		_terminar()
		return
	var mira := estatua.global_basis.z
	_comprobar(mira.x > 0.99, "estatua: mira hacia el centro de la zona", str(mira))
	var antes := EstadoJuego.esperanza
	_mover(Vector3(-1, 0, 0))
	await _esperar(1.5)
	_mover(Vector3.ZERO)
	var cara := estatua.global_position.x + 0.55
	var x := jugador.global_position.x
	_comprobar(x > cara and x < cara + 0.5, "estatua: el caballero choca con el pedestal", "x %.2f (cara en %.2f)" % [x, cara])
	var alto := [0.0]
	var vigila := func() -> void:
		if jugador.is_on_floor():
			alto[0] = maxf(alto[0], jugador.global_position.y)
	get_tree().physics_frame.connect(vigila)
	for i in 2:
		_colocar(FRENTE)
		await _esperar(0.2)
		await _saltar_a(estatua.global_position, 1.4)
		await _esperar(0.3)
	get_tree().physics_frame.disconnect(vigila)
	_mover(Vector3.ZERO)
	_comprobar(alto[0] < 0.1 and jugador.global_position.x > cara, "estatua: saltando no se sube al pedestal",
			"pisó a %.2f m, x %.2f" % [alto[0], jugador.global_position.x])
	await _esperar(3.0)
	_comprobar(EstadoJuego.esperanza == antes, "estatua: a su lado la esperanza no cambia",
			"%d → %d" % [antes, EstadoJuego.esperanza])
	if _capturas != "":
		await _fotos()
	Controles.forzado = false
	_terminar()


func _fotos() -> void:
	_colocar(Vector3(-0.9, 0, 13.3))
	await _esperar(0.8)
	await _foto("encendida_normal")
	jugador.camara.nivel = CamaraIso.Zoom.CERCA
	await _esperar(1.2)
	await _foto("encendida_cerca")
	estatua.encendida = false
	await _esperar(0.5)
	await _foto("apagada_cerca")
	jugador.camara.nivel = CamaraIso.Zoom.LEJOS
	estatua.encendida = true
	await _esperar(1.2)
	await _foto("encendida_lejos")
	jugador.camara.nivel = CamaraIso.Zoom.NORMAL
	_colocar(Vector3(-3.1, 0, 11.65))
	await _esperar(1.2)
	await _foto("caballero_detras")
	estatua.encendida = false
	_colocar(Vector3(-0.9, 0, 13.3))
	await _esperar(1.0)
	await _foto("apagada_normal")
