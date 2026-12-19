extends "res://pruebas/prueba.gd"
## PlanVuelo (tarea mago-negro-jefe, CA2): curva suave (smootherstep), arco lateral de 1,2 m con subida de 0,4 m a mitad
## de camino y clip de vuelo según la dirección.

const A := Vector3(0, 0, 0)
const B := Vector3(8, 2.2, 0)


func prueba_suavizado() -> void:
	casi(PlanVuelo.suavizado(0.0), 0.0, "empieza en 0")
	casi(PlanVuelo.suavizado(1.0), 1.0, "acaba en 1")
	casi(PlanVuelo.suavizado(0.5), 0.5, "a la mitad, la mitad")
	comprobar(PlanVuelo.suavizado(0.1) < 0.1, "arranca despacio", str(PlanVuelo.suavizado(0.1)))
	comprobar(PlanVuelo.suavizado(0.9) > 0.9, "frena despacio", str(PlanVuelo.suavizado(0.9)))
	# Velocidad nula en los extremos: el primer paso minúsculo apenas se mueve.
	comprobar(PlanVuelo.suavizado(0.01) < 0.00001, "velocidad casi nula al salir", str(PlanVuelo.suavizado(0.01)))
	# Monótona: nunca retrocede.
	var antes := 0.0
	var sube := true
	for i in 101:
		var v := PlanVuelo.suavizado(i / 100.0)
		sube = sube and v >= antes
		antes = v
	comprobar(sube, "siempre avanza")


func prueba_extremos_exactos() -> void:
	comprobar(PlanVuelo.posicion(A, B, 0.0).is_equal_approx(A), "sale de donde está")
	comprobar(PlanVuelo.posicion(A, B, 1.0).is_equal_approx(B), "llega a donde va (con la altura)")


func prueba_arco_y_subida_a_mitad() -> void:
	var m := PlanVuelo.posicion(A, B, 0.5, 1.0)
	var recta := A.lerp(B, 0.5)
	casi(m.y - recta.y, PlanVuelo.SUBIDA, "sube 0,4 m a mitad de camino")
	# El arco es perpendicular al avance (aquí, el eje z) y mide 1,2 m.
	casi(absf(m.z - recta.z), PlanVuelo.ARCO, "se desvía 1,2 m de lado a mitad de camino")
	casi(m.x - recta.x, 0.0, "sin desviarse a lo largo del avance")
	var otro := PlanVuelo.posicion(A, B, 0.5, -1.0)
	casi(otro.z, -m.z, "el otro lado, simétrico")


func prueba_vuelo_corto_encoge_el_arco() -> void:
	var corto := PlanVuelo.posicion(A, Vector3(1, 0, 0), 0.5)
	comprobar(absf(corto.z) < 0.5, "a 1 m no se desvía 1,2 m", str(corto.z))


func prueba_sin_movimiento() -> void:
	comprobar(PlanVuelo.posicion(A, A, 0.5).is_equal_approx(A), "origen = destino: se queda")


func prueba_clip_segun_direccion() -> void:
	iguales(PlanVuelo.clip_para(Vector2(0, 1), 3.0, &"flotar"), &"flotar_avanzar", "hacia delante")
	iguales(PlanVuelo.clip_para(Vector2(0, -1), 3.0, &"flotar"), &"flotar_atras", "hacia atrás")
	iguales(PlanVuelo.clip_para(Vector2(1, 0), 3.0, &"flotar"), &"flotar_der", "a su derecha")
	iguales(PlanVuelo.clip_para(Vector2(-1, 0), 3.0, &"flotar"), &"flotar_izq", "a su izquierda")
	iguales(PlanVuelo.clip_para(Vector2(0, 1), 0.2, &"flotar_avanzar"), &"flotar", "casi parado: flotar")
	iguales(PlanVuelo.clip_para(Vector2.ZERO, 3.0, &"flotar_avanzar"), &"flotar", "sin dirección: flotar")


func prueba_clip_no_parpadea() -> void:
	# Diagonal casi exacta: el que ya suena aguanta.
	var dir := Vector2(0.72, 0.69)  # gana «der» por poco
	iguales(PlanVuelo.clip_para(dir, 3.0, &"flotar_avanzar"), &"flotar_avanzar", "aguanta el clip actual")
	iguales(PlanVuelo.clip_para(dir, 3.0, &"flotar_der"), &"flotar_der", "y el otro, el suyo")
	iguales(PlanVuelo.clip_para(Vector2(1, 0.1), 3.0, &"flotar_avanzar"), &"flotar_der", "si la diferencia es grande, cambia")
