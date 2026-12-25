extends "res://pruebas/prueba.gd"
## Las cuentas de la medición base de rendimiento (pruebas/rendimiento/resumen.gd).

const Resumen := preload("res://pruebas/rendimiento/resumen.gd")


func _medida(ms: float, gpu: float, proceso: float) -> Dictionary:
	return {"ms": ms, "p99": ms * 1.2, "render_cpu": 1.0, "gpu": gpu, "proceso": proceso, "fisica": 0.5,
			"fisica_tic": 2.0, "draws": 1000, "triangulos": 500000}


func prueba_mediana_y_diferencia() -> void:
	casi(Resumen.mediana([3.0, 1.0, 2.0]), 2.0, "la de en medio")
	casi(Resumen.mediana([4.0, 1.0, 2.0, 3.0]), 2.5, "con pares, entre las dos")
	casi(Resumen.diferencia([9.0, 10.0, 11.0]), 0.2, "(11 − 9) / 10")
	casi(Resumen.diferencia([0.0, 0.0]), 0.0, "todo cero")


func prueba_estable() -> void:
	comprobar(Resumen.estable([10.0, 10.4, 10.8], true), "7,7 % vale")
	comprobar(not Resumen.estable([10.0, 10.5, 11.2], true), "11 % no vale")
	comprobar(Resumen.estable([0.30, 0.40, 0.45], true), "tiempo pequeño: 0,15 ms vale")
	comprobar(not Resumen.estable([0.30, 0.40, 0.55], true), "tiempo pequeño: 0,25 ms no")
	comprobar(not Resumen.estable([1.0, 1.0, 1.2], false), "sin tiempo no hay holgura absoluta")
	comprobar(not Resumen.estable([], true), "sin datos no es estable")


func prueba_medianas_e_inestables() -> void:
	var p := [_medida(10.0, 4.0, 5.0), _medida(10.2, 4.1, 5.1), _medida(14.0, 4.0, 5.0)]
	casi(Resumen.medianas(p)["ms"], 10.2, "mediana de los ms")
	var malas := Resumen.inestables(p)
	comprobar(malas.size() == 2 and malas[0].begins_with("ms medios"), "ms y p99 no se repiten", str(malas))


func prueba_que_limita() -> void:
	var base := _medida(10.0, 4.0, 7.0)
	iguales(Resumen.limita(base, _medida(8.4, 2.0, 7.0)), "GPU", "media resolución ahorra 16 %")
	iguales(Resumen.limita(base, _medida(9.7, 2.0, 7.0)), "CPU", "ahorra 3 % y la CPU tarda más que la GPU")
	iguales(Resumen.limita(base, _medida(9.0, 2.0, 7.0)), "mixto", "ahorra 10 %")
	iguales(Resumen.limita(_medida(10.0, 9.9, 1.0), _medida(9.9, 9.0, 1.0)), "mixto", "no baja, pero la GPU tarda más")


func prueba_personajes() -> void:
	var base := _medida(10.0, 4.0, 7.0)
	comprobar(Resumen.son_los_personajes(base, _medida(6.9, 3.0, 4.0)), "31 % de ahorro")
	comprobar(not Resumen.son_los_personajes(base, _medida(7.1, 3.0, 4.0)), "29 % no llega")
