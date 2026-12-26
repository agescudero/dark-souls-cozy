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


# ══ presupuesto (tarea presupuesto-rendimiento) ══
const Presupuesto := preload("res://pruebas/rendimiento/presupuesto.gd")


## Una medida de cada punto, justo en su tope; «cambios» pisa las del punto que se diga.
func _todas(punto := "", cambios := {}) -> Array:
	var res: Array = []
	for p: String in Presupuesto.DRAWS:
		var m := {"punto": p, "valida": true, "draws": float(Presupuesto.DRAWS[p]), "p99": 10.0,
				"gpu_nombre": "NVIDIA GeForce RTX 4060"}
		if p == punto:
			m.merge(cambios, true)
		res.append(m)
	return res


func _fallos(medidas: Array, con_p99 := true, otro := false) -> Array:
	return Presupuesto.juzgar(medidas, con_p99, otro)["fallos"]


func prueba_topes() -> void:
	iguales(Presupuesto.tope_para(867.0), 1100, "867 × 1,25, hacia arriba a 50")
	iguales(Presupuesto.tope_para(3000.0), Presupuesto.DRAWS_TECHO, "nunca pasa del techo")
	for p: String in Presupuesto.DRAWS:
		comprobar(Presupuesto.tope(p) > 0 and Presupuesto.tope(p) <= Presupuesto.DRAWS_TECHO, "%s bajo el techo" % p)


func prueba_draw_calls() -> void:
	comprobar(_fallos(_todas()).is_empty(), "en el tope, vale", str(_fallos(_todas())))
	var f := _fallos(_todas("aldea", {"draws": Presupuesto.DRAWS["aldea"] + 1.0}))
	comprobar(f.size() == 1 and (f[0] as String).begins_with("aldea:"), "uno de más falla y dice el punto", str(f))
	comprobar(_fallos(_todas("aldea", {"draws": 0.0})).size() == 1, "sin dibujar nada falla")
	comprobar(_fallos(_todas("aldea", {"valida": false})).size() == 1, "un punto mal montado falla")
	comprobar(_fallos(_todas().slice(1)).size() == 1, "un punto sin medir falla")


func prueba_p99_y_pasadas() -> void:
	var lento := {"p99": Presupuesto.P99_MAXIMO + 1.0}
	comprobar(_fallos(_todas("aldea", lento)).size() == 1, "p99 alto en la de referencia falla")
	comprobar(_fallos(_todas("aldea", lento), false).is_empty(), "la rápida no mira el p99")
	var otro: Dictionary = Presupuesto.juzgar(_todas("aldea", lento), true, true)
	comprobar(otro["fallos"].is_empty() and otro["avisos"].size() == 1, "con otro Godot, solo avisa")
	lento["gpu_nombre"] = "AMD Radeon integrada"
	var integrada: Dictionary = Presupuesto.juzgar(_todas("aldea", lento), true, false)
	comprobar(integrada["fallos"].is_empty() and integrada["avisos"].size() == 1, "en otra gráfica, solo avisa")
	var tres := _todas() + _todas("aldea", {"p99": 30.0}) + _todas()
	comprobar(_fallos(tres).is_empty(), "vale la mediana de las pasadas")


func prueba_lee_las_medidas_de_la_salida() -> void:
	var m := Presupuesto.medidas("  ✓ algo\nmedicion {\"punto\": \"aldea\", \"draws\": 12}\nRESULTADO x")
	comprobar(m.size() == 1 and m[0]["punto"] == "aldea", "una línea «medicion»", str(m))
