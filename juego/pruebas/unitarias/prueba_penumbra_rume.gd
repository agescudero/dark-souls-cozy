extends "res://pruebas/prueba.gd"
## PenumbraRume.cantidad(): 0 en toda la demo, 1 en la plaza del poblado Rume y sin saltos por el túnel.


func prueba_por_zonas() -> void:
	for z: StringName in Nivel.ZONAS:
		var r := Nivel.ZONAS[z] as Rect2
		var esperada := 1.0 if z == &"poblado_rume" else 0.0
		var mal := ""
		for i in 21:
			for k in 21:
				var p := r.position + r.size * Vector2(i, k) / 20.001
				if PenumbraRume.cantidad(Vector3(p.x, 0.5, p.y)) != esperada:
					mal = str(p)
		comprobar(mal == "", "en «%s» vale %.0f" % [z, esperada], mal)


func prueba_tunel_sin_saltos() -> void:
	var antes := PenumbraRume.cantidad(Vector3(-4.0, 0, 14.4))
	iguales(antes, 0.0, "en la entrada del túnel, 0")
	var baja := false
	var salto := 0.0
	for i in 301:
		var c := PenumbraRume.cantidad(Vector3(-4.0 - i * 0.01, 0, 14.4))
		baja = baja or c < antes
		salto = maxf(salto, c - antes)
		antes = c
	iguales(antes, 1.0, "al salir a la plaza, 1")
	comprobar(not baja, "crece siempre hacia dentro")
	comprobar(salto < 0.01, "sin saltos: menos de 0,01 por centímetro", "%.4f" % salto)
