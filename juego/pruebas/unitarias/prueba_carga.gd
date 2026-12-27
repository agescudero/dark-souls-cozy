extends "res://pruebas/prueba.gd"
## La barra de la pantalla de carga (ReglasCarga) y el sonido de empezar partida (tarea menu-inicio).


func prueba_pasos_de_la_barra() -> void:
	casi(ReglasCarga.progreso(0.0, 0, 5), 0.0, "sin nada, 0 %")
	casi(ReglasCarga.progreso(0.5, 0, 5), 1.0 / 12.0, "media lectura es medio paso de los seis")
	casi(ReglasCarga.progreso(1.0, 0, 5), 1.0 / 6.0, "leído, un paso de seis")
	casi(ReglasCarga.progreso(1.0, 2, 5), 0.5, "leído y dos tramos, la mitad")
	casi(ReglasCarga.progreso(1.0, 5, 5), 1.0, "todo hecho, 100 %")
	casi(ReglasCarga.progreso(1.0, 0, 0), 1.0, "sin tramos (la demo), la lectura es todo")
	casi(ReglasCarga.progreso(2.0, 9, 5), 1.0, "nunca pasa de 100 %")


func prueba_campana_de_empezar() -> void:
	var s: Node = (Engine.get_main_loop() as SceneTree).root.get_node(^"Sonidos")
	comprobar(s.EVENTOS.has(&"empezar_partida"), "existe el evento «empezar_partida»")
	if not s.EVENTOS.has(&"empezar_partida"):
		return
	var w := s._provisional(&"empezar_partida") as AudioStreamWAV
	comprobar(w.get_length() > 3.0 and w.get_length() < 4.5, "la campana dura entre 3 y 4,5 s (%.2f)" % w.get_length())
	var pico := 0
	var cola := 0
	var n := w.data.size() / 2
	for i in n:
		var v := absi(w.data.decode_s16(i * 2))
		pico = maxi(pico, v)
		if i > n - 200:
			cola = maxi(cola, v)
	comprobar(pico > 12000 and pico < 29500, "suena fuerte y sin saturar (pico %d)" % pico)
	comprobar(cola < 600, "se apaga del todo: sin chasquido al final (cola %d)" % cola)
