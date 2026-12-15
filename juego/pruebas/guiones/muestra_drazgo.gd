extends "res://pruebas/piloto/piloto.gd"
## Escena de muestra del kit drazgo (tarea kit-drazgo): el caballero cruza el arco, sube la rampa y no atraviesa la
## columna. Con --capturas=<carpeta> y ventana, deja las fotos desde la cámara de juego.

## Fotos: [nombre, dónde se pone el caballero]. Las «tras_» lo dejan detrás de una pieza, para ver cómo se desvanece.
const FOTOS := [
	["entrada", Vector3(0, 0, 8)], ["arco", Vector3(0, 0, 5.5)], ["columnas", Vector3(-1, 0, -1)],
	["tras_columna", Vector3(-4.9, 0, -3.9)], ["tras_arco", Vector3(-3.0, 0, 2.6)], ["fondo", Vector3(-2, 0, -5)],
	["oeste", Vector3(-8, 0, -3)], ["rampa", Vector3(7.5, 0.5, -1)], ["puerta", Vector3(7.5, 1, -5.5)],
]


func inicio() -> Vector3:
	return Vector3(0, 0, 8)


func guion() -> void:
	Controles.forzado = true
	await _esperar(0.5)

	await _ir_a(Vector3(0, 0, 1.5), 0.2, 6.0)
	_comprobar(jugador.global_position.z < 1.8, "cruza el arco", str(jugador.global_position))
	await _ir_a(Vector3(7.5, 0, 2), 0.2, 6.0)
	await _ir_a(Vector3(7.5, 1, -5.5), 0.3, 8.0)
	_comprobar(absf(jugador.global_position.y - 1.0) < 0.15 and jugador.global_position.z < -4.5,
			"sube la rampa hasta la puerta", str(jugador.global_position))
	await _ir_a(Vector3(7.5, 1, -10), 0.3, 3.0)
	_comprobar(jugador.global_position.z > -7.8, "la losa cierra el paso", str(jugador.global_position))

	_colocar(Vector3(-4, 0, -1))
	await _ir_a(Vector3(-4, 0, -5), 0.2, 2.5)
	var d := Vector2(jugador.global_position.x + 4.0, jugador.global_position.z + 3.0).length()
	_comprobar(d > 0.7, "no atraviesa la columna", "%.2f m del centro" % d)

	for f: Array in FOTOS:
		_colocar(f[1])
		await _esperar(0.6)
		await _foto(f[0])
	# El conjunto, de lejos.
	var camara := jugador.camara
	camara.manual = true
	camara.size = 24.0
	_colocar(Vector3(0, 0, -2))
	await _esperar(1.0)
	await _foto("conjunto")
	_terminar()
