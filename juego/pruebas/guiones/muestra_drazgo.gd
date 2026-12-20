extends "res://pruebas/piloto/piloto.gd"
## Escena de muestra del kit drazgo (tarea kit-drazgo): el caballero cruza el arco, sube la rampa y no atraviesa la
## columna. Con --capturas=<carpeta> y ventana, deja las fotos desde la cámara de juego.

## Fotos: [nombre, dónde se pone el caballero]. Las «tras_» lo dejan detrás de una pieza, para ver cómo se desvanece.
const FOTOS := [
	["entrada", Vector3(0, 0, 8)], ["arco", Vector3(0, 0, 5.5)], ["columnas", Vector3(-1, 0, -1)],
	["tras_columna", Vector3(-4.9, 0, -3.9)], ["tras_arco", Vector3(-3.0, 0, 2.6)], ["fondo", Vector3(-2, 0, -5)],
	["oeste", Vector3(-8, 0, -3)], ["rampa", Vector3(7.5, 0.5, -1)], ["puerta", Vector3(7.5, 1, -5.5)],
]


## El rincón de la cámara (kit-drazgo-camara): el caballero y la cámara del juego en su encuadre «lejos» ×1,3 (14,3 m de
## alto visible, como en la cámara del jefe) y de cerca. Posiciones relativas al centro de la pila.
const FOTOS_CAMARA := [
	["camara_g3_lejos", Vector3(-3.5, 0, -2.5), 1.3, CamaraIso.Zoom.LEJOS],
	["camara_g3_normal", Vector3(-4.5, 0, -3.2), 1.0, CamaraIso.Zoom.NORMAL],
	["camara_circulo", Vector3(0, 0, 1.5), 1.3, CamaraIso.Zoom.LEJOS],
	["camara_oeste", Vector3(-4.5, 0, 1.5), 1.0, CamaraIso.Zoom.NORMAL],
	["camara_norte", Vector3(0, 0, -4.5), 1.0, CamaraIso.Zoom.NORMAL],
]


## El rincón del sello (kit-drazgo-sello): fotos desde la cámara del juego. Posiciones relativas a SELLO_C. El caballero
## se pone delante del relieve, a su derecha y a 3 m de su cara (como al subir los peldaños: el relieve queda delante y a la izquierda), de la puerta y de los pedestales.
const FOTOS_SELLO := [
	["camara_relieve_lejos", Vector3(-3.76, 0, -5.3), 1.3, CamaraIso.Zoom.LEJOS],
	["camara_relieve_normal", Vector3(-4.32, 0, -5.44), 1.0, CamaraIso.Zoom.NORMAL],
	["camara_sello_puerta", Vector3(10, 0, -3), 1.3, CamaraIso.Zoom.LEJOS],
	["camara_sello_pedestal", Vector3(4.5, 0, -2.4), 1.0, CamaraIso.Zoom.NORMAL],
	["camara_sello_balaustrada", Vector3(4, 0, 6.5), 1.0, CamaraIso.Zoom.NORMAL],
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

	# El rincón de la cámara: se llega andando, no atraviesa el muro monumental y las fotos salen con la cámara del juego.
	var c: Vector3 = preload("res://scripts/escenario/muestra_drazgo.gd").CAMARA_C
	camara.manual = false
	_colocar(Vector3(14, 0, 0))
	await _ir_a(c + Vector3(-12, 0, 8), 0.3, 6.0)  # el muro oeste cierra el paso: se rodea por el sur
	await _ir_a(c + Vector3(-6, 0, 8), 0.3, 4.0)
	await _ir_a(c + Vector3(-3.5, 0, -2.5), 0.3, 12.0)
	_comprobar(jugador.global_position.distance_to(c + Vector3(-3.5, 0, -2.5)) < 0.6, "llega andando al rincón de la cámara",
			str(jugador.global_position))
	await _ir_a(c + Vector3(-9, 0, -9), 0.2, 3.0)
	var normal := Vector3(1, 0, 1).normalized()  # el frente del muro de G3
	var d_muro := (jugador.global_position - (c + Vector3(-6.854, 0, -5.354))).dot(normal)
	_comprobar(d_muro > 0.5, "no atraviesa el muro monumental", "%.2f m de su centro" % d_muro)
	await _ir_a(c + Vector3(2.2, 0, 0), 0.3, 8.0)
	_comprobar(jugador.global_position.distance_to(c + Vector3(2.2, 0, 0)) < 0.6, "pisa el círculo ritual",
			str(jugador.global_position))
	_colocar(c + Vector3(0, 0, 3))
	await _ir_a(c, 0.2, 3.0)
	var d_pila := Vector2(jugador.global_position.x - c.x, jugador.global_position.z - c.z).length()
	_comprobar(d_pila > 0.8, "no atraviesa la pila ritual", "%.2f m de su centro" % d_pila)
	for f: Array in FOTOS_CAMARA:
		_colocar(c + (f[1] as Vector3))
		camara.nivel = f[3]
		camara.factor_zoom = f[2]
		await _esperar(2.0)
		await _foto(f[0])

	# El rincón del sello: se llega andando desde el de la cámara, y ni los pedestales, ni la puerta, ni la balaustrada se
	# atraviesan. Las fotos salen con la cámara del juego, de noche y sin más luz que la de la luna.
	var sello: Vector3 = preload("res://scripts/escenario/muestra_drazgo.gd").SELLO_C
	camara.manual = false
	camara.nivel = CamaraIso.Zoom.NORMAL
	camara.factor_zoom = 1.0
	_colocar(c + Vector3(8, 0, 6))
	await _ir_a(sello + Vector3(-4, 0, 6), 0.3, 15.0)
	_comprobar(jugador.global_position.distance_to(sello + Vector3(-4, 0, 6)) < 0.6, "llega andando al rincón del sello",
			str(jugador.global_position))
	_colocar(sello + Vector3(4.5, 0, -2.5))
	await _ir_a(sello + Vector3(4.5, 0, -5.5), 0.2, 3.0)
	_comprobar(absf(jugador.global_position.z - (sello.z - 5.5)) > 1.2, "no atraviesa el pedestal alto",
			str(jugador.global_position - sello))
	_colocar(sello + Vector3(10, 0, -6.5))
	await _ir_a(sello + Vector3(10, 0, -10.5), 0.2, 3.0)
	_comprobar(jugador.global_position.z > sello.z - 9.1, "la puerta grande cierra el paso", str(jugador.global_position - sello))
	_colocar(sello + Vector3(1, 0, 6.5))
	await _ir_a(sello + Vector3(1, 0, 10.5), 0.2, 3.0)
	_comprobar(jugador.global_position.z < sello.z + 8.8, "la balaustrada entera cierra el paso",
			str(jugador.global_position - sello))
	_colocar(sello + Vector3(3, 0, 6.5))
	await _ir_a(sello + Vector3(3, 0, 10.5), 0.2, 3.0)  # el hueco de la rota deja pasar
	_comprobar(jugador.global_position.z > sello.z + 8.8, "por el hueco de la balaustrada rota se pasa",
			str(jugador.global_position - sello))
	for f: Array in FOTOS_SELLO:
		_colocar(sello + (f[1] as Vector3))
		camara.nivel = f[3]
		camara.factor_zoom = f[2]
		await _esperar(2.0)
		await _foto(f[0])
	_terminar()
