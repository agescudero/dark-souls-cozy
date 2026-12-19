extends "res://pruebas/piloto/piloto_camara.gd"
## La cámara de duelo de la cámara de la llama (tarea t3-fases-vuelo, §5.7, CA10): con el combate empezado, el encuadre es el real
## (`CamaraIso.duelo`: ×1,3 y foco 40 % caballero + 40 % jefe + 20 % centro, sin sumar el peso del fijado) y el caballero y el
## jefe —a 2,2 m, con su sombrero— salen siempre en pantalla, dejando libre el 10 % de abajo para la barra: el jefe en las cuatro
## esquinas y en el centro, y el caballero en una rejilla de toda la sala y en los cruces (umbral, sellos, pila). Con --capturas,
## una foto por esquina. (La ventana de las pruebas es de 64 × 64: se proyecta a mano con la base de la cámara, como t3_limites.)

const ASPECTO := 16.0 / 9.0
const BARRA := 0.1  ## fracción de la altura que se deja libre abajo
var _cabeza_jefe := 1.3  ## m sobre sus pies: lo que mide con el sombrero (se mide en el guion); a ello se suman los 2,2 m de vuelo
const CABEZA_CABALLERO := 1.7
const REJILLA_X: Array[float] = [14.9, 16.0, 17.0, 20.0, 23.0, 24.0, 25.1]  ## el brasero ocupa ±0,45 m del rincón
const REJILLA_Z: Array[float] = [12.9, 14.0, 15.0, 18.0, 21.0, 22.0, 23.1]
const EXTRAS: Array[Vector2] = [Vector2(20, 24.5), Vector2(18.3, 24.5), Vector2(21.7, 24.5), Vector2(20, 11.2), Vector2(20, 25.5),
		Vector2(20, 16.5), Vector2(17.5, 16.5), Vector2(22.5, 16.5)]  ## umbral, sello de salida, junto a la pila


func limite_s() -> float:
	return 120.0


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	jugador.invulnerable_guion = true
	var cam := jugador.camara
	var mago := combate.mago
	_comprobar(cam.en_duelo(), "t3_camara_duelo: el duelo empieza con la fase 1")
	# Se para todo lo demás: ni esqueletos ni bolas, el jefe quieto donde se le ponga.
	combate.lacayos.desmoronar_todos()
	mago.cancelar()
	mago.invulnerable = true
	combate.set_physics_process(false)
	await _esperar(1.2)
	casi_igual(cam.size, 11.0 * cam.factor_duelo, "t3_camara_duelo: el encuadre se abre ×factor_duelo sobre «lejos»", 0.15)
	_cabeza_jefe = _alto_del_jefe()
	print("t3_camara_duelo · el jefe mide %.2f m con el sombrero" % _cabeza_jefe)

	# 1) La cámara de verdad persigue el foco del duelo (no el del fijado).
	_colocar(_mundo(Vector2(17, 21)))
	_poner_jefe(Vector2(26, 12))
	await _esperar(1.6)
	var meta := cam.foco_meta()
	var esperado := (_p(jugador) * cam.peso_duelo_caballero + _p(mago) * cam.peso_duelo_jefe + _p3(combate.to_global(combate.punto(MapaCamara.CENTRO_SALA))) * cam.peso_duelo_centro)
	_comprobar(Vector2(meta.x, meta.z).distance_to(Vector2(esperado.x, esperado.z)) < 0.05,
			"t3_camara_duelo: el foco es 40 % caballero + 40 % jefe + 20 % centro",
			"%s contra %s" % [Vector2(meta.x, meta.z).snappedf(0.01), Vector2(esperado.x, esperado.z).snappedf(0.01)])
	var pos_esperada := Vector3(meta.x, 0, meta.z) + cam.global_basis.z * cam.distancia
	_comprobar(Vector2(cam.global_position.x, cam.global_position.z).distance_to(Vector2(pos_esperada.x, pos_esperada.z)) < 0.4,
			"t3_camara_duelo: la cámara real llega a ese foco",
			"%s contra %s" % [Vector2(cam.global_position.x, cam.global_position.z).snappedf(0.1), Vector2(pos_esperada.x, pos_esperada.z).snappedf(0.1)])

	# 2) Fijar al jefe no suma el peso del fijado.
	var sin_fijar := cam.foco_meta()
	jugador.fijado = mago
	await get_tree().physics_frame
	var fijando := cam.foco_meta()
	jugador.fijado = null
	_comprobar(sin_fijar.distance_to(fijando) < 0.001, "t3_camara_duelo: fijar al jefe no cambia el foco del duelo (no se suma)",
			"%s contra %s" % [sin_fijar.snappedf(0.01), fijando.snappedf(0.01)])

	# 3) Todo a la vista, en toda la rejilla.
	var puntos: Array[Vector2] = []
	for x in REJILLA_X:
		for z in REJILLA_Z:
			puntos.append(Vector2(x, z))
	puntos.append_array(EXTRAS)
	var jefes: Array[Vector2] = []
	for b in MapaCamara.BRASEROS:
		jefes.append(b)
	jefes.append(MapaCamara.CENTRO_SALA)
	var fuera: Array[String] = []
	var mirados := 0
	for n in jefes.size():
		_poner_jefe(jefes[n])
		for c in puntos:
			if MapaCamara.transitable(c) < 0.6:
				continue
			_colocar(_mundo(c))
			await get_tree().physics_frame
			mirados += 1
			var f := cam.foco_meta()
			var pos := Vector3(f.x, jugador.global_position.y + 0.45, f.z) + cam.global_basis.z * cam.distancia
			for caso: Array in [["el caballero", jugador.global_position, 0.0], ["el caballero (cabeza)", jugador.global_position, CABEZA_CABALLERO],
					["el jefe", mago.global_position, 2.2], ["el jefe (cabeza)", mago.global_position, _cabeza_jefe + 2.2]]:
				var q: Vector3 = (caso[1] as Vector3) + Vector3(0, float(caso[2]), 0)
				var r := q - pos
				var sx := r.dot(cam.global_basis.x)
				var sy := r.dot(cam.global_basis.y)
				var alto := cam.size
				if absf(sx) > alto * ASPECTO * 0.5 or sy < -alto * 0.5 + alto * BARRA or sy > alto * 0.5:
					fuera.append("%s con el jefe en %s y el caballero en %s (a %.1f m de la mitad, a %.1f de la altura)" % [
							caso[0], jefes[n], c, sx, sy])
		if n < 4:
			_colocar(_mundo(jefes[n].lerp(MapaCamara.CENTRO_SALA, 0.6)))
			await _esperar(1.2)
			await _foto("duelo_P%d" % (n + 1))
	print("t3_camara_duelo · %d posiciones miradas" % mirados)
	_comprobar(mirados > 150, "t3_camara_duelo: se han mirado muchas posiciones", str(mirados))
	_comprobar(fuera.is_empty(), "t3_camara_duelo: caballero y jefe siempre en pantalla (jefe en las 4 esquinas y el centro)",
			"%d fuera, p. ej.: %s" % [fuera.size(), "; ".join(fuera.slice(0, 3))])

	# 4) Al acabar, el encuadre vuelve.
	cam.terminar_duelo()
	await _esperar(1.2)
	_comprobar(not cam.en_duelo() and absf(cam.size - 11.0) < 0.15, "t3_camara_duelo: terminar el duelo devuelve el encuadre", str(cam.size))
	_terminar()



## Lo que mide el jefe de alto (con el sombrero), por las cajas de sus mallas: la altura de verdad de «su cabeza».
func _alto_del_jefe() -> float:
	var m := combate.mago
	var techo := 0.0
	for n: Node in m.modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var caja := mi.global_transform * mi.get_aabb()
		techo = maxf(techo, caja.end.y - m.global_position.y)
	return techo

func _poner_jefe(local: Vector2) -> void:
	var m := combate.mago
	m.global_position = _mundo(local)
	m.reset_physics_interpolation()


func _p(n: Node3D) -> Vector3:
	return Vector3(n.global_position.x, 0, n.global_position.z)


func _p3(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func casi_igual(v: float, esperado: float, que: String, margen: float) -> void:
	_comprobar(absf(v - esperado) <= margen, que, "%.2f contra %.2f" % [v, esperado])
