extends RefCounted
## Recorrido de referencia del nivel tutorial, de ① a ⑮ (coordenadas del mapa, x y z). Lo usan la prueba unitaria
## del mapa (que todo el trazado sea transitable y no choque con objetos) y el guion «tutorial_recorrido» (el piloto
## lo anda de verdad). Incluye ir y volver del desvío del árbol hueco y cruzar el puente por su eje.

const RUTA: PackedVector2Array = [
	Vector2(11, 40), Vector2(15.5, 39.5), Vector2(16.5, 34), Vector2(17, 32.5),  # campamento → salida
	Vector2(21.5, 24.5), Vector2(19.5, 17), Vector2(22.3, 13.8), Vector2(23, 10.5),  # sendero y carro
	Vector2(29, 8), Vector2(35.5, 8), Vector2(42, 8),  # paso estrecho y claro
	Vector2(47, 11.5), Vector2(53, 18), Vector2(52, 22), Vector2(48.5, 24), Vector2(46.6, 25.0),  # desvío
	Vector2(48.5, 24), Vector2(52, 22), Vector2(51.5, 25), Vector2(52.3, 29.1),  # vuelta al camino
	Vector2(55.1, 30.5), Vector2(57.8, 31.8), Vector2(61, 33.5),  # puente
	Vector2(67.5, 30.5), Vector2(72, 27), Vector2(76.5, 26), Vector2(78.5, 25.8),  # rampa a las ruinas
	Vector2(82, 22), Vector2(86, 16), Vector2(86, 12.8),  # arco roto y derrumbe
]

## Puntos del borde (fuera de lo transitable, a unos metros) contra los que el guion «tutorial_limites» empuja al
## caballero: [desde (dentro), hacia (fuera)] y, si un obstáculo lo para antes del límite, un tercer valor true.
## Los dos últimos pares son las orillas del arroyo junto al puente. Las coordenadas son del mundo: las del tramo 2
## también valen (tarea t2-mundo-continuo).
const BORDES := [
	[Vector2(8, 38), Vector2(0, 38)],  # campamento, oeste
	[Vector2(12, 42), Vector2(12, 50)],  # campamento, sur
	[Vector2(21.5, 24.5), Vector2(27, 24.5)],  # sendero, este
	[Vector2(42, 8), Vector2(42, -2)],  # claro, norte
	[Vector2(53, 18), Vector2(59, 15)],  # hondonada, hacia el arroyo
	[Vector2(64, 32), Vector2(64, 40)],  # hondonada, sur
	[Vector2(90, 22), Vector2(98, 22)],  # ruinas, este
	[Vector2(85.5, 5.7), Vector2(79, 5.7), true],  # derrumbe, roca oeste: para antes del límite
	[Vector2(86.8, 4.9), Vector2(93, 4.9), true],  # derrumbe, roca este
	[Vector2(86.4, 1.5), Vector2(80, 1.5)],  # camino del tramo 2, oeste
	[Vector2(86.4, 1.5), Vector2(93, 1.5)],  # camino del tramo 2, este
	[Vector2(55.1, 30.5), Vector2(53.8, 33.1)],  # desde el puente hacia el agua (sur)
	[Vector2(55.1, 30.5), Vector2(56.4, 27.9)],  # desde el puente hacia el agua (norte)
]


## El recorrido de referencia seguido de los beats de las demás zonas, en coordenadas del mundo y sin llegar a
## «Continuará...» (montaje por proximidad: `tutorial_carga` y `tutorial_rendimiento`).
static func completa() -> Array[Vector2]:
	var r: Array[Vector2] = []
	r.assign(Array(RUTA))
	for zona: Array in [[MapaRuinas.BEATS, MapaRuinas.DESPLAZAMIENTO], [MapaCamara.BEATS, MapaCamara.DESPLAZAMIENTO],
			[MapaSello.BEATS, MapaSello.DESPLAZAMIENTO], [MapaDescenso.BEATS, MapaDescenso.DESPLAZAMIENTO]]:
		var d: Vector3 = zona[1]
		for nombre: StringName in zona[0]:
			if nombre != &"T5_B14":
				r.append((zona[0][nombre] as Vector2) + Vector2(d.x, d.z))
	return r
