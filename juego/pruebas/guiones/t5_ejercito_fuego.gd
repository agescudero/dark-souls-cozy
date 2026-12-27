extends "res://pruebas/piloto/piloto_ejercito.gd"
## El ejército con túnica y bastón (tarea t5-ejercito): una bola al bloque en marcha les hace romper filas y con dos
## caen al menos tres. Las bolas se lanzan de verdad y fijando (sin fijar, la bola vuela a la altura del caballero y en
## esta ladera pasa por encima de sus cabezas a más de unos 8 m).


func guion() -> void:
	await _preparar()
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(1.0)
	_colocar(_mundo(PASADA_LA_LINEA))
	await _hasta_estado(E.MARCHA, 3.0)
	await _hasta(func() -> bool: return _mas_cercano() <= 8.8, 5.0)
	_comprobar(ejercito.estado == E.MARCHA, "t5_ejercito_fuego: todavía en bloque al lanzar", E.keys()[ejercito.estado])
	await _bola()
	var t := await _hasta_estado(E.SUELTOS, 2.0)
	await _foto("primera_bola")
	_comprobar(t >= 0.0, "t5_ejercito_fuego: la bola les hace romper filas")
	await _bola()
	await _esperar(2.0)
	await _foto("segunda_bola")
	var caidos := ejercito.cuantos - _vivos().size()
	_comprobar(caidos >= 3, "t5_ejercito_fuego: con dos bolas caen varios", "%d caídos" % caidos)
	print("  con dos bolas caen %d" % caidos)
	_terminar()


func _mas_cercano() -> float:
	var minima := INF
	for e in _vivos():
		minima = minf(minima, e.vector_al_objetivo().length())
	return minima


## Fija (si no tiene a nadie) y lanza.
func _bola() -> void:
	if not jugador.fijado:
		await _pulsar(&"fijar")
		await _esperar(0.1)
	await _pulsar(&"atacar")
	await _esperar(0.9)
	print("  bola: maná %d, fijado %s, vidas %s" % [jugador.mana, jugador.fijado.name if jugador.fijado else "-",
			ejercito.soldados.map(func(e: Esqueleto) -> int: return e.vida)])
