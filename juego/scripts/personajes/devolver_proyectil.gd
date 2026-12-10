class_name DevolverProyectil
extends RefCounted
## Componente del Jugador (como Carrera): adónde sale una bola de fuego que el escudo acaba de devolver con tiempo
## perfecto (tarea bloqueo-fuego). Reúne los candidatos (enemigos vivos, y si se les ve con un rayo contra el
## escenario) y deja la regla a la clase pura Devolucion: fijado → el más cercano en el cono → rebote a 45°.

const ALTURA_REBOTE := 0.35  ## m sobre los pies: la del bastón sin fijado (rompe vasijas y cajas)

var _j: Jugador


func _init(jugador: Jugador) -> void:
	_j = jugador


## desde: dónde está la bola; llegada: hacia dónde viajaba. Devuelve {dir: Vector3, altura: float} (altura NAN:
## va recta en 3D hacia el blanco, sin altura de crucero).
func direccion(desde: Vector3, llegada: Vector3) -> Dictionary:
	var enemigos: Array[Enemigo] = []
	var puntos: Array[Vector3] = []
	var visibles: Array[bool] = []
	var fijado := -1
	var espacio := _j.get_world_3d().direct_space_state
	for n: Node in _j.get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if not e or not e.esta_vivo():
			continue
		var p := e.punto_fijado()
		if e == _j.fijado:
			fijado = enemigos.size()
		enemigos.append(e)
		puntos.append(p)
		visibles.append(_a_la_vista(espacio, desde, p))
	var i := Devolucion.elegir(_j.global_position, _j.frente_visual(), puntos, visibles, fijado)
	if i >= 0:
		return {&"dir": (puntos[i] - desde).normalized(), &"altura": NAN}
	return {&"dir": Devolucion.rebote(_j.frente_visual(), llegada, randf()), &"altura": _j.global_position.y + ALTURA_REBOTE}


## Sin escenario entre la bola y el punto (solo cuenta el escenario: un enemigo delante de otro no lo tapa).
func _a_la_vista(espacio: PhysicsDirectSpaceState3D, desde: Vector3, hasta: Vector3) -> bool:
	if desde.distance_to(hasta) > Devolucion.ALCANCE_BUSQUEDA + 3.0:
		return false  # no merece el rayo: está lejos de todos modos
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ESCENARIO)
	return espacio.intersect_ray(q).is_empty()
