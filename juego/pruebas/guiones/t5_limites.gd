extends "res://pruebas/piloto/piloto.gd"
## Los límites del tramo 5 en greybox (tarea t5-greybox): desde todo su borde no se sale de lo pisable andando ni saltando
## (tampoco desde lo alto de las rocas); en el vado, caer al agua rescata sin daño; ni árboles ni orla dentro de lo que se
## pisa; y nada tapa a quien está en el camino.

const PASO_BORDE := 7.0  ## m entre dos puntos del borde que se empujan
const DENTRO := 0.8  ## m hacia dentro desde donde se empuja
const MARGEN := 0.45  ## m que puede asomar el centro del caballero más allá del borde
const VISTA := 35.264

var nivel: NivelTutorial


func limite_s() -> float:
	return 420.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(11, 173))


func _d() -> Vector2:
	return Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)


func _mundo(p: Vector2, y := INF) -> Vector3:
	var w := p + _d()
	return Vector3(w.x, nivel.altura_pisable(w) if y == INF else y, w.y)


func _local() -> Vector2:
	return Vector2(jugador.global_position.x, jugador.global_position.z) - _d()


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.apagar()
	await _esperar(0.3)
	jugador._t_gracia = 999.0
	_nada_dentro()
	_nada_tapa()
	await _agua()
	await _bordes()
	await _desde_las_rocas()
	_terminar()


func _nada_dentro() -> void:
	var arboles: Array[String] = []
	for p: Vector2 in nivel.descenso.copas:
		if nivel.transitable(p + _d()) > -1.0:
			arboles.append(str(p.snappedf(0.1)))
	_comprobar(arboles.is_empty(), "t5_limites: ningún árbol en lo que se pisa ni a menos de 1 m", ", ".join(arboles.slice(0, 5)))
	var matas: Array[String] = []
	for p: Vector2 in nivel.descenso.decorado.orla:
		if nivel.transitable(p + _d()) > 0.0:
			matas.append(str(p.snappedf(0.1)))
	_comprobar(matas.is_empty() and nivel.descenso.decorado.orla.size() > 200, "t5_limites: la orla marca el borde por fuera (%d)" % nivel.descenso.decorado.orla.size(),
			", ".join(matas.slice(0, 5)))
	var tapan := 0
	for p: Vector2 in nivel.descenso.copas:
		if nivel.descenso.tapa_lo_pisable(p):
			tapan += 1
	_comprobar(tapan == 0, "t5_limites: ningún árbol tapa lo pisable", "%d" % tapan)


## Rayos desde el pecho de quien está en cada punto del camino hacia la cámara: ni roca ni ladera en medio.
func _nada_tapa() -> void:
	var espacio := jugador.get_world_3d().direct_space_state
	var hacia := Vector3(1.0, sqrt(2.0) * tan(deg_to_rad(VISTA)), 1.0).normalized()
	var tapados: Array[Vector2] = []
	var vistos := 0
	for f: Array in MapaDescenso.FORMAS:
		var caja := Geometria.caja_forma(f)
		var z := caja.position.y
		while z <= caja.end.y:
			var x := caja.position.x
			while x <= caja.end.x:
				var p := Vector2(x, z)
				if Geometria.distancia_forma(f, p) > 0.6 and not MapaDescenso.AGUA_VADO.has_point(p) and not MapaDescenso.HOYO.has_point(p):
					vistos += 1
					var desde := _mundo(p) + Vector3.UP * 1.0
					if not espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + hacia * 25.0, Capas.ESCENARIO)).is_empty():
						tapados.append(p)
				x += 1.0
			z += 1.0
	print("  nada tapa: %d de %d puntos tapados: %s" % [tapados.size(), vistos, tapados.slice(0, 40)])
	_comprobar(float(tapados.size()) / vistos < 0.02, "t5_limites: ni roca ni ladera tapan el camino (%d de %d puntos)" % [tapados.size(), vistos])


## Caer al agua del vado devuelve al último suelo firme, sin daño.
func _agua() -> void:
	_colocar(_mundo(Vector2(45, 75)))
	await _esperar(0.6)
	var vida := jugador.vida
	_colocar_sin_guardar(_mundo(Vector2(48.5, 68), 2.6))
	await _esperar(2.5)
	_comprobar(jugador.con_control() and jugador.global_position.y > 2.0 and _local().distance_to(Vector2(45, 75)) < 4.0 and jugador.vida == vida,
			"t5_limites: caer al agua del vado rescata a la orilla, sin daño", "en %s, y %.2f, vida %d→%d" % [_local(), jugador.global_position.y, vida, jugador.vida])


func _colocar_sin_guardar(p: Vector3) -> void:
	jugador.global_position = p
	jugador.velocity = Vector3.ZERO
	jugador.reset_physics_interpolation()


## Puntos repartidos por el borde de lo pisable (el exterior de la unión de las formas), con su dirección hacia fuera.
func _puntos_del_borde() -> Array:
	var puntos: Array = []
	var m := MapaDescenso.MAPA
	var z := m.position.y + 1.0
	while z < m.end.y:
		var x := m.position.x + 1.0
		while x < m.end.x:
			var p := Vector2(x, z)
			x += 0.5
			var s := MapaDescenso.transitable(p)
			if s < 0.0 or s > 0.25 or puntos.any(func(q: Array) -> bool: return p.distance_to(q[0]) < PASO_BORDE):
				continue
			var g := Vector2(MapaDescenso.transitable(p + Vector2(0.2, 0)) - MapaDescenso.transitable(p - Vector2(0.2, 0)),
					MapaDescenso.transitable(p + Vector2(0, 0.2)) - MapaDescenso.transitable(p - Vector2(0, 0.2)))
			if g.length() < 0.1:
				continue
			var fuera := -g.normalized()
			var dentro := p - fuera * DENTRO
			if MapaDescenso.transitable(dentro) < 0.3 or MapaDescenso.AGUA_VADO.grow(0.5).has_point(dentro) \
					or nivel.transitable(p + fuera * 1.0 + _d()) > -0.3:
				continue
			puntos.append([p, fuera, dentro])
		z += 0.5
	return puntos


func _empujar(dir: Vector2) -> void:
	var d := Vector3(dir.x, 0.0, dir.y)
	_mover(d)
	await _esperar(0.35)
	Input.action_press(&"saltar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"saltar")
	await _esperar(0.9)
	_mover(Vector3.ZERO)
	await _esperar(0.2)


func _bordes() -> void:
	var puntos := _puntos_del_borde()
	var fuera: Array[String] = []
	for q: Array in puntos:
		_colocar(_mundo(q[2]) + Vector3.UP * 0.1)
		await _esperar(0.15)
		await _empujar(q[1])
		if nivel.transitable(_local() + _d()) < -MARGEN:
			fuera.append("desde %s acaba en %s" % [(q[2] as Vector2).snappedf(0.1), _local().snappedf(0.1)])
	_comprobar(fuera.is_empty() and puntos.size() > 40, "t5_limites: no se sale por ningún punto del borde (%d)" % puntos.size(),
			"; ".join(fuera.slice(0, 6)))


func _desde_las_rocas() -> void:
	var fuera: Array[String] = []
	for b: Array in MapaDescenso.BLOQUES:
		for i in 8:
			_colocar(_mundo(b[1], b[3] + 0.1))
			await _esperar(0.15)
			await _empujar(Vector2.RIGHT.rotated(TAU * i / 8.0))
			if nivel.transitable(_local() + _d()) < -MARGEN:
				fuera.append("desde %s acaba en %s" % [b[0], _local().snappedf(0.1)])
				break
	_comprobar(fuera.is_empty(), "t5_limites: tampoco desde lo alto de las rocas", "; ".join(fuera.slice(0, 6)))
