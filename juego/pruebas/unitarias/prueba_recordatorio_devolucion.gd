extends "res://pruebas/prueba.gd"
## Cuándo toca recordar cómo se devuelve una bola de fuego (tarea t2-sala-foso, CA6).


func prueba_cuatro_paradas() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	comprobar(not r.toca(), "con 3 bolas paradas, todavía no")
	r.anotar(Golpe.BLOQUEADO)
	comprobar(r.toca(), "con la cuarta, sí")


func prueba_tres_impactos() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 2:
		r.anotar(Golpe.HERIDO)
	comprobar(not r.toca(), "con 2 impactos, todavía no")
	r.anotar(Golpe.HERIDO)
	comprobar(r.toca(), "con el tercero, sí")


func prueba_no_se_mezclan() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	for i in 2:
		r.anotar(Golpe.HERIDO)
	comprobar(not r.toca(), "3 paradas y 2 impactos no suman")


func prueba_esquivar_no_cuenta() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 10:
		r.anotar(Golpe.ESQUIVADO)
	comprobar(not r.toca(), "esquivar no es ni parar ni recibir")


func prueba_devolver_pone_a_cero() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	r.anotar(Golpe.PARRY)
	r.anotar(Golpe.BLOQUEADO)
	comprobar(not r.toca() and r.paradas == 1, "una devolución vuelve a empezar la cuenta")


func prueba_reiniciar() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 4:
		r.anotar(Golpe.BLOQUEADO)
	r.reiniciar()
	comprobar(not r.toca() and r.paradas == 0 and r.impactos == 0, "tras mostrarlo, a cero")
