extends RefCounted
## Base de las pruebas unitarias (como una clase de test de JUnit). Cada archivo de pruebas/unitarias/ extiende
## esta clase; el ejecutor llama a todos sus métodos que empiezan por «prueba_» y cuenta las comprobaciones.

var bien := 0
var fallos: Array[String] = []


func comprobar(condicion: bool, que: String, detalle := "") -> void:
	if condicion:
		bien += 1
	else:
		fallos.append(que + ((" (%s)" % detalle) if detalle != "" else ""))


func iguales(obtenido: Variant, esperado: Variant, que: String) -> void:
	comprobar(obtenido == esperado, que, "se esperaba %s y salió %s" % [esperado, obtenido])


func casi(obtenido: float, esperado: float, que: String, margen := 0.001) -> void:
	comprobar(absf(obtenido - esperado) <= margen, que, "se esperaba %.3f y salió %.3f" % [esperado, obtenido])
