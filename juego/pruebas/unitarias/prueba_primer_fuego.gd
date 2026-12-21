extends "res://pruebas/prueba.gd"
## PrimerFuego (tarea t3-cristal-pila, CA9): el gesto de mirar el bastón solo toca la primera vez de la partida y con maná; el cristal se
## enciende en el fotograma 8 y el clip dura 22 fotogramas (≈ 0,92 s a 24 fps).


func prueba_solo_la_primera_vez_y_con_mana() -> void:
	comprobar(PrimerFuego.debe_hacerse(false, 3), "primera vez y con maná: toca el gesto")
	comprobar(not PrimerFuego.debe_hacerse(true, 3), "si ya se hizo, no")
	comprobar(not PrimerFuego.debe_hacerse(false, 0), "sin maná no hay gesto (el cristal solo chisporrotea)")


func prueba_fotogramas_del_clip() -> void:
	casi(PrimerFuego.FOTOGRAMA_ENCENDIDO, 8.0, "el cristal se enciende en el fotograma 8")
	comprobar(not PrimerFuego.toca_encender(7.9) and PrimerFuego.toca_encender(8.0), "antes del 8 apagado, desde el 8 encendido")
	comprobar(not PrimerFuego.terminado(21.9) and PrimerFuego.terminado(22.0), "el clip acaba en el fotograma 22")
	casi(PrimerFuego.FOTOGRAMAS / 24.0, 0.9167, "dura ≈ 0,9 s", 0.01)
	casi(PrimerFuego.FOTOGRAMA_RECOGE, 6.0, "sigue con `lanzar` desde su fotograma 6")


func prueba_el_estado_se_reinicia_con_la_partida() -> void:
	EstadoJuego.primer_fuego_visto = true
	EstadoJuego.cristal_pila_roto = true
	EstadoJuego.reiniciar_partida()
	comprobar(not EstadoJuego.primer_fuego_visto and not EstadoJuego.cristal_pila_roto, "reiniciar_partida pone a cero los dos indicadores nuevos")
