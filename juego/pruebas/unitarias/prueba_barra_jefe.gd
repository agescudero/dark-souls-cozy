extends "res://pruebas/prueba.gd"
## BarraJefe (tarea mago-negro-jefe, CA8): se llena en 0,8 s, baja al momento, lo perdido queda en dorado 0,4 s antes de
## vaciarse, late una vez al cruzar cada marca y se oculta.

const MARCAS: Array[float] = [0.25, 0.5, 0.75]


func _barra() -> BarraJefe:
	var b := BarraJefe.new()
	b.mostrar("El mago negro", 40, MARCAS)
	return b


func _avanzar(b: BarraJefe, segundos: float) -> void:
	var t := 0.0
	while t < segundos:
		b.avanzar(0.05)
		t += 0.05


func prueba_llenado() -> void:
	var b := _barra()
	casi(b.llenado(), 0.0, "empieza vacía")
	_avanzar(b, 0.4)
	comprobar(b.llenado() > 0.4 and b.llenado() < 0.6, "a los 0,4 s va por la mitad", str(b.llenado()))
	_avanzar(b, 0.5)
	casi(b.llenado(), 1.0, "a los 0,8 s está llena")
	b.free()


func prueba_baja_al_momento_y_deja_rastro() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	b.poner(30)
	casi(b.fraccion(), 0.75, "la vida baja al momento")
	casi(b.fraccion_rastro(), 1.0, "lo perdido se queda marcado")
	_avanzar(b, 0.3)
	casi(b.fraccion_rastro(), 1.0, "a los 0,3 s sigue en dorado")
	_avanzar(b, 0.3)  # 0,6: pasados los 0,4 s empieza a vaciarse
	comprobar(b.fraccion_rastro() < 1.0, "pasados 0,4 s se vacía", str(b.fraccion_rastro()))
	_avanzar(b, 0.5)
	casi(b.fraccion_rastro(), 0.75, "y acaba en la vida actual")
	b.free()


func prueba_late_al_cruzar_marcas() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	b.poner(35)
	iguales(b.latidos, 0, "bajar sin cruzar una marca no late")
	b.poner(30)
	iguales(b.latidos, 1, "llegar a la marca del 75 % late una vez")
	b.poner(29)
	iguales(b.latidos, 1, "pasada la marca, no vuelve a latir")
	b.poner(10)
	iguales(b.latidos, 3, "cruzar el 50 % y llegar al 25 % late dos veces más")
	b.poner(20)  # curarse no late
	iguales(b.latidos, 3, "subir no late")
	b.free()


func prueba_ocultar() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	comprobar(b.esta_activa() and b.visible, "visible mientras dura el combate")
	b.ocultar(1.0)
	_avanzar(b, 0.9)
	comprobar(b.esta_activa(), "a los 0,9 s aún está")
	_avanzar(b, 0.5)
	comprobar(not b.esta_activa() and not b.visible, "a 1 s más el fundido, se ha ido")
	b.free()
