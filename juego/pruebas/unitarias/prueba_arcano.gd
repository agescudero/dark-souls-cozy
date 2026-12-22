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


func prueba_volumen_del_zumbido() -> void:
	casi(ReglasArcano.volumen_zumbido(0.0, 7.0), 1.0, "encima suena entero")
	casi(ReglasArcano.volumen_zumbido(2.4, 7.0), 1.0, "en el primer tercio del radio, entero")
	comprobar(ReglasArcano.volumen_zumbido(5.0, 7.0) > 0.2 and ReglasArcano.volumen_zumbido(5.0, 7.0) < 0.6, "a 5 de 7 m, a medias")
	casi(ReglasArcano.volumen_zumbido(8.0, 7.0), 0.0, "fuera del radio no se oye")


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


func prueba_ruina_determinista() -> void:
	var a := _vertices(RuinaArcana.pilar(2.5, 3))
	comprobar(a == _vertices(RuinaArcana.pilar(2.5, 3)), "con la misma semilla sale el mismo pilar")
	comprobar(a != _vertices(RuinaArcana.pilar(2.5, 4)), "con otra semilla, la cabeza rota es otra")
	comprobar(_vertices(RuinaArcana.muro(3.0, 0.6, 0.25, 7)) == _vertices(RuinaArcana.muro(3.0, 0.6, 0.25, 7)),
			"con la misma semilla sale el mismo pretil")


func prueba_ruina_medidas() -> void:
	for n in MapaCamara.ARCANO_PILARES.size():
		var alto: float = MapaCamara.ARCANO_PILARES[n][1]
		var c := RuinaArcana.pilar(alto, n).get_aabb()
		comprobar(c.size.x <= 0.4 and c.size.z <= 0.4, "el pilar %d cabe en 0,4 x 0,4 m" % n, "%s" % c.size)
		casi(c.size.y, alto, "el pilar %d mide lo pedido" % n, 0.05)
	var muro := RuinaArcana.muro(3.0, 0.6, 0.25, 1).get_aabb()
	comprobar(muro.size.x <= 3.001 and muro.size.y <= 0.601 and muro.size.z <= 0.3, "el pretil no se sale de su caja", "%s" % muro.size)
	var altar := RuinaArcana.altar(0.9, MapaCamara.ARCANO_ALTO_ALTAR).get_aabb()
	casi(altar.size.y, MapaCamara.ARCANO_ALTO_ALTAR, "el altar conserva su altura (la llamita va encima)", 0.001)
	comprobar(altar.size.x <= 0.901 and altar.size.z <= 0.901, "el altar conserva su planta")
	var losa := RuinaArcana.losa(MapaCamara.ARCANO_ORATORIO, PackedInt32Array(), 10.0, 1).get_aabb()
	casi(losa.end.y, 10.0, "el suelo queda a su altura", 0.001)
	comprobar(losa.position.x >= 33.5 - 0.41 and losa.end.x <= 40.5 + 0.41, "el deshilachado sale 0,4 m como mucho", "%s" % losa)


func prueba_ruina_triangulos() -> void:
	var total := 0
	for n in MapaCamara.ARCANO_PILARES.size():
		total += _vertices(RuinaArcana.pilar(MapaCamara.ARCANO_PILARES[n][1], n)).size() / 3
	total += _vertices(RuinaArcana.muro(22.0, 0.6, 0.25, 1)).size() / 3
	total += _vertices(RuinaArcana.altar(0.9, 0.8)).size() / 3
	total += _vertices(RuinaArcana.losa(MapaCamara.ARCANO_ORATORIO, PackedInt32Array(), 10.0, 1)).size() / 3
	total += _vertices(RuinaArcana.losa(PackedVector2Array([Vector2(28, 16.75), Vector2(33.5, 16.75), Vector2(33.5, 19.25), Vector2(28, 19.25)]),
			PackedInt32Array([1, 3]), 10.0, 2)).size() / 3
	comprobar(total <= 2000, "toda la ruina arcana son 2.000 triángulos como mucho", "%d" % total)


func _vertices(m: ArrayMesh) -> PackedVector3Array:
	return m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
