extends "res://pruebas/piloto/piloto.gd"
## Lo que aguarda en la sala del foso no se ve antes de entrar (tarea t2-sala-foso). Con --capturas, una foto desde cada
## punto de la llegada: es lo que se valida a ojo.

const LLEGADA: PackedVector2Array = [Vector2(92, 12), Vector2(97.5, 12), Vector2(100, 15.5), Vector2(101.2, 19),
		Vector2(101.2, 23), Vector2(101.2, 27), Vector2(104.2, 27.5)]

var nivel: NivelTutorial
var _o: Vector2 = Vector2(MapaRuinas.DESPLAZAMIENTO.x, MapaRuinas.DESPLAZAMIENTO.z)


func limite_s() -> float:
	return 90.0


func inicio() -> Vector3:
	return _en(LLEGADA[0])


func _en(p: Vector2) -> Vector3:
	if not nivel:
		nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var w := p + _o
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.santuario.fin.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.8)
	var foso := nivel.santuario.foso
	var sombra := foso.sombra
	_comprobar(is_instance_valid(sombra) and sombra.is_visible_in_tree() and is_equal_approx(sombra.fuerza, 1.0),
			"t2_foso_sorpresa: antes de entrar, la sala está a oscuras")
	# Lo que no se puede ver: K y los cuatro magos, de los pies a la cabeza.
	var actores: Array[Node3D] = [foso.k]
	for m in foso.magos:
		actores.append(m)
	for actor in actores:
		var p := foso.to_local(actor.global_position)
		var menos := minf(SombraFoso.oscuridad_en(p + Vector3.UP * 0.1), SombraFoso.oscuridad_en(p + Vector3.UP * 1.2))
		_comprobar(menos > 0.99, "t2_foso_sorpresa: %s queda tapado" % actor.name, "%.2f" % menos)
	for i in LLEGADA.size():
		_colocar(_en(LLEGADA[i]))
		await _esperar(1.8)
		var p := foso.to_local(jugador.global_position)
		_comprobar(SombraFoso.oscuridad_en(p + Vector3.UP * 0.6) < 0.01,
				"t2_foso_sorpresa: en la llegada (%d), el caballero está a la luz" % i)
		await _foto("llegada_%d" % i)
	_comprobar(not foso.en_cinematica and is_equal_approx(sombra.fuerza, 1.0),
			"t2_foso_sorpresa: llegar hasta la puerta ni lanza la escena ni levanta la oscuridad")
	_colocar(_en(Vector2(105.7, 27.5)))
	var t := 0.0
	while t < 2.0 and not foso.en_cinematica:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(foso.en_cinematica, "t2_foso_sorpresa: cruzar la línea empieza la escena")
	await _esperar(foso.t_encuadre * 0.5)
	_comprobar(is_instance_valid(sombra) and sombra.fuerza > 0.05 and sombra.fuerza < 0.95,
			"t2_foso_sorpresa: la oscuridad se levanta mientras viaja la cámara")
	await _foto("revelando")
	await _esperar(foso.t_encuadre * 0.5 + 0.3)
	_comprobar(not is_instance_valid(sombra), "t2_foso_sorpresa: con la cámara en su sitio, ya no hay oscuridad")
	await _foto("revelada")
	_terminar()
