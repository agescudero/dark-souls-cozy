extends "res://pruebas/prueba.gd"
## Reglas de la curación (clase pura Curacion; tarea curar-tutorial-esperanza-menus, CA6): cura 4 rombos sin pasar del
## máximo, gasta 1 esperanza, y no hace nada con la vida llena ni sin esperanza.


func prueba_valores() -> void:
	iguales(Curacion.CURA, 4, "cura 4 rombos")
	iguales(Curacion.COSTE, 1, "cuesta 1 esperanza")


func prueba_motivo() -> void:
	iguales(Curacion.motivo(1, 3, 1), Curacion.Motivo.PUEDE, "con vida por llenar y esperanza, se puede")
	iguales(Curacion.motivo(3, 4, 5), Curacion.Motivo.PUEDE, "con coraza (máximo 4) y vida 3, se puede")
	iguales(Curacion.motivo(3, 3, 2), Curacion.Motivo.VIDA_LLENA, "con la vida llena, no")
	iguales(Curacion.motivo(1, 3, 0), Curacion.Motivo.SIN_ESPERANZA, "sin esperanza, no")
	iguales(Curacion.motivo(3, 3, 0), Curacion.Motivo.VIDA_LLENA, "vida llena y sin esperanza: manda la vida llena")
	iguales(Curacion.motivo(0, 3, 1), Curacion.Motivo.MUERTO, "muerto, no")


func prueba_vida_tras_curar() -> void:
	iguales(Curacion.vida_tras_curar(1, 3), 3, "de 1 a 3 (no pasa del máximo)")
	iguales(Curacion.vida_tras_curar(3, 4), 4, "con coraza, de 3 a 4")
	iguales(Curacion.vida_tras_curar(1, 8), 5, "con un máximo mayor, cura exactamente 4")
	iguales(Curacion.vida_tras_curar(2, 8, 2), 4, "la cura es un parámetro (mejorable más adelante)")


func prueba_aviso_de_poca_vida() -> void:
	comprobar(Curacion.debe_avisar(2, false), "con 2 rombos y sin verlo antes, avisa")
	comprobar(Curacion.debe_avisar(1, false), "con 1 rombo (saltó el 2 de un golpe fuerte), avisa")
	comprobar(not Curacion.debe_avisar(3, false), "con 3 rombos no avisa")
	comprobar(not Curacion.debe_avisar(0, false), "muerto no avisa")
	comprobar(not Curacion.debe_avisar(2, true), "ya visto, no vuelve a avisar")
