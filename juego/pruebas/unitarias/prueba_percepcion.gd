extends "res://pruebas/prueba.gd"
## Sigilo (tarea sigilo): reglas puras de la percepción de los enemigos (Percepcion) y el ciclo de vistazos del vigía
## (ConductaVistazos). CA5, CA6 y CA8 en lo que no necesita el motor.


func prueba_cono() -> void:
	var o := Vector3.ZERO
	var frente := Vector3(0, 0, 1)
	var a59 := Vector3(sin(deg_to_rad(59.0)), 0, cos(deg_to_rad(59.0))) * 3.0
	var a61 := Vector3(sin(deg_to_rad(61.0)), 0, cos(deg_to_rad(61.0))) * 3.0
	comprobar(Percepcion.en_cono(o, frente, a59, 60.0, 7.0), "a 59° del frente y 3 m, dentro del cono")
	comprobar(not Percepcion.en_cono(o, frente, a61, 60.0, 7.0), "a 61° del frente, fuera")
	comprobar(not Percepcion.en_cono(o, frente, -a59, 60.0, 7.0), "por la espalda, fuera")
	comprobar(Percepcion.en_cono(o, frente, Vector3(0, 0, 6.99), 60.0, 7.0), "de frente a 6,99 m, dentro")
	comprobar(not Percepcion.en_cono(o, frente, Vector3(0, 0, 7.01), 60.0, 7.0), "de frente a 7,01 m, fuera (alcance)")
	comprobar(Percepcion.en_cono(o, frente, Vector3(0, 2.05, 5.0), 60.0, 7.0), "la altura no cuenta (desde un pilar)")
	comprobar(Percepcion.en_cono(Vector3(10, 0, 0), Vector3(-1, 0, 0), Vector3(8, 0, 0.5), 60.0, 7.0),
			"funciona en cualquier posición y frente")


func prueba_oido() -> void:
	comprobar(not Percepcion.oye(0.1, 0), "ruido 0 es silencio: ni pegado se oye")
	comprobar(Percepcion.oye(4.24, 8), "radio 8 se oye a 4,24 m")
	comprobar(not Percepcion.oye(4.26, 8), "radio 8 no se oye a 4,26 m")
	comprobar(Percepcion.oye(6.24, 12), "radio 12 se oye a 6,24 m")
	comprobar(not Percepcion.oye(6.26, 12), "radio 12 no se oye a 6,26 m")
	iguales(Percepcion.RUIDO_TROTE, 8, "trotar: radio 8")
	iguales(Percepcion.RUIDO_CARRERA, 12, "correr: radio 12")
	iguales(Percepcion.RUIDO_EXPLOSION, 8, "explosión: radio 8")
	iguales(Percepcion.MULT_FURTIVO, 2, "el golpe furtivo hace el doble")


func prueba_ruido_jugador() -> void:
	var vc := 1.06  # andar con coraza y escudo
	iguales(Percepcion.ruido_jugador(0.0, vc, true, false, false, false), 0, "quieto: sin ruido")
	iguales(Percepcion.ruido_jugador(1.06, vc, true, false, false, false), 0, "andando: sin ruido")
	iguales(Percepcion.ruido_jugador(1.33, vc, true, false, false, false), 0, "con la guardia alzada (0,5 × correr): sin ruido")
	iguales(Percepcion.ruido_jugador(2.66, vc, true, false, false, false), 8, "trotando: 8")
	iguales(Percepcion.ruido_jugador(1.0, vc, true, true, false, false), 8, "rodando: 8")
	iguales(Percepcion.ruido_jugador(0.0, vc, true, false, false, true), 8, "aterrizando: 8")
	iguales(Percepcion.ruido_jugador(3.7, vc, true, false, true, false), 12, "corriendo: 12")
	iguales(Percepcion.ruido_jugador(3.0, vc, false, false, false, false), 0, "en el aire: sin ruido hasta aterrizar")
	iguales(Percepcion.ruido_jugador(3.7, vc, false, false, true, true), 12, "corriendo manda sobre aterrizar")


func prueba_vistazos_ciclo() -> void:
	var c := ConductaVistazos.new(4.0, 0.6, 2.5, 0.5)
	var base := 0.0
	var alterna := deg_to_rad(135.0)
	iguales(c.fase, ConductaVistazos.Fase.BASE, "empieza mirando a la base")
	casi(c.mirada(base, alterna), base, "en la base, mira a la base")
	var avisos := 0
	var t := 0.0
	var paso := 1.0 / 60.0
	var cambios: Array[float] = []
	var fase_antes := c.fase
	while t < 4.0 + 0.6 + 0.5 + 2.5 + 0.5 + 4.0 + 0.6 + 0.01:
		if c.avanzar(paso):
			avisos += 1
		t += paso
		if c.fase != fase_antes:
			cambios.append(t)
			fase_antes = c.fase
		if c.fase == ConductaVistazos.Fase.AVISO:
			var m := c.mirada(base, alterna)
			comprobar(m > 0.0 and m < deg_to_rad(25.0), "en el aviso gira un poco hacia la alterna (%.1f°)" % rad_to_deg(m))
	casi(cambios[0], 4.0, "4,0 s mirando a la base", 0.02)
	casi(cambios[1], 4.6, "0,6 s de aviso", 0.02)
	casi(cambios[2], 5.1, "giro de ida", 0.02)
	casi(cambios[3], 7.6, "2,5 s mirando a la alterna", 0.02)
	casi(cambios[4], 8.1, "giro de vuelta y otra vez la base", 0.02)
	iguales(avisos, 2, "un aviso por cada giro hacia la alterna (dos ciclos), ninguno en la vuelta")


func prueba_vistazos_miradas() -> void:
	var c := ConductaVistazos.new(1.0, 0.5, 1.0, 0.5)
	var base := deg_to_rad(-135.0)
	var alterna := deg_to_rad(45.0)
	c.avanzar(1.01)
	iguales(c.fase, ConductaVistazos.Fase.AVISO, "tras la base, el aviso")
	c.avanzar(0.5)
	iguales(c.fase, ConductaVistazos.Fase.IDA, "tras el aviso, el giro de ida")
	casi(c.mirada(base, alterna), alterna, "en la ida, a la alterna")
	c.avanzar(0.5)
	iguales(c.fase, ConductaVistazos.Fase.ALTERNA, "mirando a la alterna")
	c.avanzar(1.0)
	iguales(c.fase, ConductaVistazos.Fase.VUELTA, "giro de vuelta")
	casi(c.mirada(base, alterna), base, "en la vuelta, a la base")
	c.reiniciar()
	iguales(c.fase, ConductaVistazos.Fase.BASE, "reiniciar vuelve a la base")
	casi(c.t, 0.0, "y con el reloj a cero")
