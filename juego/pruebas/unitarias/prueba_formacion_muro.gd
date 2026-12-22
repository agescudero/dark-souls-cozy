extends "res://pruebas/prueba.gd"
## FormacionMuro (tarea t5-muro-escudos): estados, puestos, rotura, tope de la línea y huida.


func prueba_se_activa_en_la_zona_al_cruzar_la_linea() -> void:
	var f := FormacionMuro.new()
	comprobar(not f.activar(true, 32.5), "antes de z = 32 no")
	comprobar(not f.activar(false, 30.0), "fuera de la zona no")
	comprobar(f.activar(true, 31.9), "cruzando z = 32 sí")
	iguales(f.estado, FormacionMuro.Estado.AVANCE, "avanzando")
	comprobar(not f.activar(true, 20.0), "no se activa dos veces")


func prueba_golpea_y_avanza_hasta_quedarse_firme() -> void:
	var f := FormacionMuro.new()
	f.activar(true, 30.0)
	f.avanzar(1.4)
	casi(f.linea, 16.0, "mientras golpea, quietos", 0.001)
	iguales(f.golpes_dados(), 3, "tres golpes")
	f.avanzar(1.1)
	casi(f.linea, 16.0 + 0.6 * 1.1, "0,6 m/s", 0.001)
	casi(f.z_arqueros(), f.linea - 2.5, "arqueros a 2,5 m", 0.001)
	for i in 100:
		f.avanzar(0.1)
	casi(f.linea, 21.5, "no sale de la boca", 0.001)
	iguales(f.estado, FormacionMuro.Estado.FIRME, "firme")
	casi(f.z_arqueros(), 19.0, "arqueros en z = 19", 0.001)


func prueba_cierran_filas() -> void:
	iguales(FormacionMuro.puestos_x([true, true, true]), [58.7, 60.0, 61.3] as Array[float], "los tres en su sitio")
	var dos := FormacionMuro.puestos_x([true, false, true])
	comprobar(is_nan(dos[1]), "el caído no tiene puesto")
	casi(dos[0], 59.3, "el del oeste", 0.001)
	casi(dos[2], 60.7, "el del este", 0.001)
	comprobar(is_nan(FormacionMuro.puestos_x([false, true, false])[1]), "uno solo: sin formación")


func prueba_se_rompe() -> void:
	for caso: Array in [[1, 4, false], [3, 0, false], [3, 4, true]]:
		var f := FormacionMuro.new()
		comprobar(f.revisar(caso[0], caso[1], caso[2]), "se rompe con %s" % [caso])
		iguales(f.estado, FormacionMuro.Estado.ROTO, "roto")
	var entero := FormacionMuro.new()
	comprobar(not entero.revisar(2, 1, false), "con dos escudos y un arquero aguanta")


func prueba_detras_de_la_linea() -> void:
	var f := FormacionMuro.new()
	f.linea = 21.5
	comprobar(f.detras(Vector2(60, 19)), "en la garganta, al norte de la línea")
	comprobar(not f.detras(Vector2(55.5, 18)), "en la senda alta no")
	comprobar(not f.detras(Vector2(60, 24)), "delante no")


func prueba_tope_de_la_linea() -> void:
	var f := FormacionMuro.new()
	f.linea = 21.5
	casi(f.tope(Vector2(59.3, 21.7), 3), 21.95, "con tres se le frena", 0.001)
	casi(f.tope(Vector2(59.3, 21.7), 2), 21.7, "con dos hay hueco", 0.001)
	casi(f.tope(Vector2(59.3, 23.0), 3), 23.0, "lejos no le toca", 0.001)
	casi(f.tope(Vector2(59.3, 19.0), 3), 19.0, "detrás (vino por la senda) no se le empuja", 0.001)
	casi(f.tope(Vector2(55.0, 21.7), 3), 21.7, "en la senda no", 0.001)
	f.revisar(3, 0, false)
	casi(f.tope(Vector2(59.3, 21.7), 3), 21.7, "roto no hay tope", 0.001)


func prueba_huida_y_recomposicion() -> void:
	var f := FormacionMuro.new()
	comprobar(not f.huida(5.0, true), "sin activar no hay huida")
	f.activar(true, 30.0)
	comprobar(not f.huida(1.0, true), "1 s fuera aún no")
	comprobar(not f.huida(0.1, false), "vuelve: se olvida")
	comprobar(not f.huida(1.0, true), "otra vez desde cero")
	comprobar(f.huida(0.6, true), "1,5 s fuera: huido")
	f.recomponer(2, 1)
	iguales(f.estado, FormacionMuro.Estado.ESPERA, "a la espera")
	casi(f.linea, 16.0, "al fondo", 0.001)
	f.recomponer(1, 4)
	iguales(f.estado, FormacionMuro.Estado.ROTO, "con uno no se forma")
