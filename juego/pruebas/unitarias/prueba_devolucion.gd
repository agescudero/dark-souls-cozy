extends "res://pruebas/prueba.gd"
## Adónde sale una bola de fuego devuelta con el escudo (clase pura Devolucion; tarea bloqueo-fuego, CA4 y CA5):
## cono de ±60°, alcance de 12 m, visibilidad, prioridad del fijado y rebote a 45° tipo Arkanoid.

const O := Vector3.ZERO
const FRENTE := Vector3.FORWARD  # -Z; la derecha del caballero es +X


## Punto a «d» metros en horizontal, «grados» a la derecha (+) o izquierda (−) del frente.
func _a(grados: float, d: float, y := 0.0) -> Vector3:
	var r := deg_to_rad(grados)
	return Vector3(sin(r) * d, y, -cos(r) * d)


func prueba_cono() -> void:
	comprobar(Devolucion.valido(O, FRENTE, _a(59.0, 5.0), true), "a 59° del frente vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(61.0, 5.0), true), "a 61° del frente no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(-59.0, 5.0), true), "a 59° a la izquierda vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(180.0, 3.0), true), "a la espalda no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(0.0, 11.9), true), "a 11,9 m vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(0.0, 12.1), true), "a 12,1 m no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(10.0, 6.0, 2.5), true), "subido a un pilar (la altura no cuenta) vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(0.0, 5.0), false), "tapado por un muro no vale")


func prueba_eleccion() -> void:
	var cerca := _a(30.0, 3.0)
	var lejos := _a(-10.0, 8.0)
	var fuera := _a(90.0, 1.0)
	var c: Array[Vector3] = [lejos, cerca, fuera]
	var v: Array[bool] = [true, true, true]
	iguales(Devolucion.elegir(O, FRENTE, c, v), 1, "sin fijado: el más cercano dentro del cono")
	iguales(Devolucion.elegir(O, FRENTE, c, v, 0), 0, "el lejano fijado: va al fijado")
	iguales(Devolucion.elegir(O, FRENTE, c, v, 2), 1, "fijado fuera del cono: el más cercano")
	var v2: Array[bool] = [true, false, true]
	iguales(Devolucion.elegir(O, FRENTE, c, v2), 0, "el cercano tapado: el siguiente")
	var nadie: Array[Vector3] = [fuera, _a(0.0, 20.0)]
	var vn: Array[bool] = [true, true]
	iguales(Devolucion.elegir(O, FRENTE, nadie, vn), -1, "nadie válido: −1 (rebote)")
	var vacia: Array[Vector3] = []
	var vv: Array[bool] = []
	iguales(Devolucion.elegir(O, FRENTE, vacia, vv), -1, "sin enemigos: −1")


func prueba_rebote() -> void:
	# Llega desde la izquierda del caballero (viaja hacia +X y hacia él): sale por la derecha.
	var desde_izq := Vector3(0.6, 0.0, 0.8).normalized()
	var r := Devolucion.rebote(FRENTE, desde_izq, 0.5)
	casi(rad_to_deg(r.angle_to(FRENTE)), 45.0, "sale a 45° del frente")
	comprobar(r.x > 0.0, "llega desde la izquierda: sale por la derecha (%s)" % r)
	casi(r.y, 0.0, "el rebote es horizontal")
	casi(r.length(), 1.0, "dirección unitaria")
	var r2 := Devolucion.rebote(FRENTE, Vector3(-0.6, -0.1, 0.8), 0.5)
	comprobar(r2.x < 0.0, "llega desde la derecha: sale por la izquierda (%s)" % r2)
	casi(rad_to_deg(r2.angle_to(FRENTE)), 45.0, "también a 45°")
	var izq := Devolucion.rebote(FRENTE, Vector3.BACK, 0.2)
	var der := Devolucion.rebote(FRENTE, Vector3.BACK, 0.8)
	comprobar(izq.x < 0.0 and der.x > 0.0, "de frente exacto: el lado lo decide el azar (%s, %s)" % [izq, der])
	casi(rad_to_deg(izq.angle_to(FRENTE)), 45.0, "de frente, también a 45°")
	# Con otro frente (mirando a +X), el resultado gira con él.
	var r3 := Devolucion.rebote(Vector3.RIGHT, Vector3(-0.8, 0.0, 0.6), 0.5)
	casi(rad_to_deg(r3.angle_to(Vector3.RIGHT)), 45.0, "mirando a +X, a 45° de su frente")
	comprobar(r3.z > 0.0, "mirando a +X, llega desde su izquierda (−Z): sale por su derecha (+Z) (%s)" % r3)
