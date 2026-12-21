extends "res://pruebas/prueba.gd"
## La vista arcana (tarea vista-arcana): ReglasArcano y los datos arcanos del tramo 3.

const OCTOGONO: PackedVector2Array = [Vector2(35, 14.5), Vector2(39, 14.5), Vector2(40.5, 16), Vector2(40.5, 20),
		Vector2(39, 21.5), Vector2(35, 21.5), Vector2(33.5, 20), Vector2(33.5, 16)]


func prueba_existe_segun_modo() -> void:
	comprobar(ReglasArcano.existe(false, true, true), "CON_TUNICA existe con la túnica")
	comprobar(not ReglasArcano.existe(false, false, true), "CON_TUNICA no existe sin túnica")
	comprobar(not ReglasArcano.existe(true, true, true), "SIN_TUNICA no existe con túnica")
	comprobar(ReglasArcano.existe(true, false, true), "SIN_TUNICA existe sin túnica")
	comprobar(ReglasArcano.existe(true, true, false), "SIN_TUNICA inactivo existe aunque lleve la túnica (el mundo de siempre)")
	comprobar(not ReglasArcano.existe(false, true, false), "CON_TUNICA inactivo no existe con túnica")
	comprobar(ReglasArcano.existe(true, false, false), "SIN_TUNICA inactivo existe sin túnica")


func prueba_fundido() -> void:
	var p := 0.0
	p = ReglasArcano.avanzar(p, true, 0.3, 0.6)
	casi(p, 0.5, "a mitad de 0,6 s va por la mitad")
	p = ReglasArcano.avanzar(p, false, 0.15, 0.6)
	casi(p, 0.25, "invertir a medias sigue desde donde estaba")
	p = ReglasArcano.avanzar(p, true, 5.0, 0.6)
	casi(p, 1.0, "no pasa de 1")
	casi(ReglasArcano.avanzar(0.7, false, 0.0, 0.6), 0.7, "sin tiempo no se mueve")
	casi(ReglasArcano.avanzar(0.2, true, 0.016, 0.0), 1.0, "duración 0 salta al objetivo")
	comprobar(not ReglasArcano.con_colision(0.49), "con progreso 0,49 aún no hay colisión")
	comprobar(ReglasArcano.con_colision(0.5), "con progreso 0,5 ya hay colisión")


func prueba_huella() -> void:
	comprobar(ReglasArcano.en_huella(Vector2(37, 18), OCTOGONO, 0.0), "el centro del oratorio está en su huella")
	comprobar(not ReglasArcano.en_huella(Vector2(41.0, 18), OCTOGONO, 0.3), "0,5 m fuera no cuenta con margen 0,3")
	comprobar(ReglasArcano.en_huella(Vector2(40.7, 18), OCTOGONO, 0.3), "0,2 m fuera cuenta con margen 0,3")
	comprobar(not ReglasArcano.en_huella(Vector2(40.7, 18), OCTOGONO, 0.0), "0,2 m fuera no cuenta sin margen")
	comprobar(not ReglasArcano.en_huella(Vector2(37, 18), PackedVector2Array(), 0.3), "una huella vacía no cuenta")


func prueba_pisa_altura() -> void:
	var huellas := [OCTOGONO]
	comprobar(ReglasArcano.pisa(Vector2(37, 18), 10.0, huellas, 10.0), "con los pies en el suelo, pisa")
	comprobar(ReglasArcano.pisa(Vector2(37, 18), 11.2, huellas, 10.0), "saltando a 1,2 m sigue contando")
	comprobar(not ReglasArcano.pisa(Vector2(37, 18), 11.7, huellas, 10.0), "a 1,7 m ya no (vuela por encima)")
	comprobar(not ReglasArcano.pisa(Vector2(37, 18), 8.0, huellas, 10.0), "pasar por debajo no cuenta")
	comprobar(not ReglasArcano.pisa(Vector2(30, 10), 10.0, huellas, 10.0), "fuera de la huella no cuenta")
