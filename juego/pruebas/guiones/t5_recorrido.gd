extends "res://pruebas/piloto/piloto.gd"
## El tramo 5 en greybox (tarea t5-greybox). Primero el escalón de 0,8 m del claro (la rejilla del terreno no asoma por la
## roca, se baja andando, se sube saltando, un esqueleto en el borde ni se cae ni se hunde); cada salto del camino con coraza
## y con túnica; el hoyo y la zanja; y el tramo entero andando, ida (coraza) y vuelta (túnica), hasta el «Continuará…».
## Con --capturas, fotos (una por beat a la ida).

const Z_PRUEBA := 171.0  ## a qué altura de la línea del corte se prueba
const TOLERANCIA := 0.03

## Los saltos obligatorios (ida y vuelta): [nombre, desde, altura, hasta, altura, a cuántos m del destino despega].
## Locales del tramo.
const SALTOS := [
	["claro ← bancal A", Vector2(17.5, 171), 10.2, Vector2(13.5, 171), 11.0, 3.0],
	["bancal A ← bancal B", Vector2(23.5, 169), 9.4, Vector2(20, 169), 10.2, 2.5],
	["zanja → bancal B", Vector2(29.2, 169), 8.5, Vector2(26, 169), 9.4, 2.5],
	["zanja → bancal C", Vector2(28.8, 169), 8.5, Vector2(32, 168), 9.0, 2.5],
	["pie → roca 1", Vector2(45.2, 112), 6.0, Vector2(43, 110.4), 6.8, 2.3],
	["roca 1 → roca 2", Vector2(43, 110.4), 6.8, Vector2(40.2, 109.4), 7.7, 2.3],
	["roca 2 → roca 3", Vector2(40.2, 109.4), 7.7, Vector2(37.3, 109.8), 8.5, 2.3],
	["roca 3 → terraplén", Vector2(37.3, 109.8), 8.5, Vector2(35.8, 113.4), 9.0, 3.0],
	["orilla sur → piedra 1", Vector2(45, 74), 2.8, Vector2(45, 70.8), 2.8, 2.0],
	["piedra 1 → piedra 2", Vector2(45, 70.8), 2.8, Vector2(46.4, 68.4), 2.8, 2.2],
	["piedra 2 → piedra 3", Vector2(46.4, 68.4), 2.8, Vector2(44.8, 66.1), 2.8, 2.2],
	["piedra 3 → orilla norte", Vector2(44.8, 66.1), 2.8, Vector2(45, 63), 2.8, 2.2],
	["orilla norte → piedra 3", Vector2(45, 63), 2.8, Vector2(44.8, 66.1), 2.8, 2.2],
	["piedra 3 → piedra 2", Vector2(44.8, 66.1), 2.8, Vector2(46.4, 68.4), 2.8, 2.2],
	["piedra 2 → piedra 1", Vector2(46.4, 68.4), 2.8, Vector2(45, 70.8), 2.8, 2.2],
	["piedra 1 → orilla sur", Vector2(45, 70.8), 2.8, Vector2(45, 73.6), 2.8, 2.2],
	["hoyo → piedra", Vector2(67, 50), 0.8, Vector2(64.6, 48.0), 1.5, 2.3],
	["piedra del hoyo → zarzal", Vector2(64.6, 48.3), 1.5, Vector2(64.6, 45.8), 2.2, 9.0],
	["rellano → roca de la senda 1", Vector2(52.6, 30.4), 2.0, Vector2(52.2, 28.6), 2.8, 9.0],
	["roca 1 → roca 2 de la senda", Vector2(52.9, 29.4), 2.9, Vector2(50.9, 25.6), 3.6, 2.9],
	["roca 2 → senda alta", Vector2(50.9, 25.6), 3.6, Vector2(52.4, 22), 4.4, 3.0],
	["corrillo → primer pilar", Vector2(42.6, 151.5), 7.2, Vector2(40.4, 151.5), 7.8, 2.0],
	["primer pilar → segundo", Vector2(40.4, 151.5), 7.8, Vector2(38.7, 151.5), 8.4, 9.0],
	["segundo pilar → cornisa", Vector2(38.7, 151.5), 8.4, Vector2(36, 151.5), 9.0, 9.0],
]
## La ida, de la entrada al último recodo: un punto (andando) o ["s", i] (el salto i) o ["f", beat] (foto).
const IDA := [["f", "B01"], Vector2(13, 185.5), Vector2(10, 180), Vector2(10.4, 177), Vector2(10.5, 174.5), ["f", "B02"],
	Vector2(13, 171), Vector2(19, 169), Vector2(24, 167), Vector2(26.8, 166.6), Vector2(31.5, 166.6), ["f", "B03"],
	Vector2(33.5, 164), Vector2(34, 160), Vector2(34, 153), Vector2(41.2, 152.8), ["f", "B04"], Vector2(46, 151),
	Vector2(47.3, 148), Vector2(48.5, 142), ["f", "B05"], Vector2(45, 136), Vector2(46, 129), Vector2(46, 125), ["f", "B06"],
	Vector2(46, 116), Vector2(45.2, 112), ["s", 4], ["s", 5], ["f", "B07"], ["s", 6], ["s", 7], Vector2(33, 120),
	["f", "B08"], Vector2(40, 120), Vector2(50, 118), Vector2(55.5, 115),
	Vector2(58, 109), Vector2(54.5, 103.5), Vector2(45, 92), ["f", "B09"], Vector2(42, 84), Vector2(42, 77), Vector2(45, 74),
	["s", 8], ["s", 9], ["f", "B10"], ["s", 10], ["s", 11], Vector2(50, 61), Vector2(53, 61), Vector2(59, 57), Vector2(60, 50),
	Vector2(62, 45.4), ["f", "B11"], Vector2(67.5, 44), Vector2(74, 43), Vector2(75.8, 44.3), Vector2(77.5, 43.7), ["f", "B12"], Vector2(75.8, 44.3), Vector2(74, 43),
	Vector2(67.5, 44), Vector2(61, 40), Vector2(60.8, 35), Vector2(60, 32), Vector2(60, 27), Vector2(60, 21.5), ["f", "B13"],
	Vector2(60, 12), Vector2(60, 9), Vector2(62, 4.5), ["f", "B14"]]
## La vuelta: por la senda alta, el vado, las rocas del pie, la barranquera, los pilares de la cornisa y el tronco.
const VUELTA := [Vector2(60, 9), Vector2(60, 23), Vector2(60, 29), Vector2(52.6, 30.4), ["s", 18], ["s", 19], ["s", 20],
	Vector2(55.4, 19), Vector2(57.8, 19), Vector2(60, 20), Vector2(60, 32), Vector2(60.8, 35),
	Vector2(61, 40), Vector2(60, 50), Vector2(59, 57), Vector2(53, 61), Vector2(45, 63), ["s", 12], ["s", 13], ["s", 14],
	["s", 15], Vector2(42, 77), Vector2(42, 84), Vector2(45, 92), Vector2(54.5, 103.5), Vector2(58, 109), Vector2(55.5, 115),
	Vector2(46, 118), Vector2(46, 125), Vector2(46, 129), Vector2(45, 136), Vector2(48.5, 142), Vector2(47.3, 148), Vector2(42.6, 151.5),
	["s", 21], ["s", 22], ["s", 23], Vector2(34, 155), Vector2(34, 162), Vector2(33, 166),
	Vector2(31.5, 166.6), Vector2(26.8, 166.6), Vector2(23.5, 169), ["s", 1], ["s", 0], Vector2(10.4, 177), Vector2(10, 180),
	Vector2(13, 185.5), Vector2(19, 185.5)]

var nivel: NivelTutorial
var _norte := Vector2.ZERO  ## extremos de la línea del corte (locales)
var _sur := Vector2.ZERO
var _oeste := Vector2.ZERO  ## normal del corte: hacia el lado alto
var _alto := 0.0
var _bajo := 0.0


func limite_s() -> float:
	return 600.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	var c: Array = MapaDescenso.CORTES[0]
	_norte = c[1]
	_sur = c[2]
	_oeste = MapaDescenso.normal_corte(c)
	_alto = c[3]
	_bajo = c[4]
	return _en(2.0)


## El punto a «d» m de la línea del corte, hacia el lado alto (d > 0) o el bajo (d < 0), en el mundo y sobre su suelo.
func _en(d: float, z := 0.0) -> Vector3:
	var en_linea := _norte.lerp(_sur, inverse_lerp(_norte.y, _sur.y, Z_PRUEBA + z))
	var p := en_linea + _oeste * d + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(p.x, (_alto if d >= 0.0 else _bajo), p.y)


## Cuánto se ha pasado de la línea el caballero (o quien sea) hacia el lado alto.
func _lado(p: Vector3) -> float:
	var q := Vector2(p.x - MapaDescenso.DESPLAZAMIENTO.x, p.z - MapaDescenso.DESPLAZAMIENTO.z)
	return (q - _norte).dot(_oeste)


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	jugador.equipo.obtener(Equipo.TUNICA)  # el tutorial empieza solo con la coraza: sin esto, los saltos «con túnica» iban con coraza
	jugador.equipo.obtener(Equipo.BASTON)
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	await _esperar(0.5)
	_vigilar_saltos()
	_noche()
	_perfil()
	await _foto("escalon_desde_arriba")
	await _bajar_andando()
	await _subir_sin_saltar()
	await _subir_saltando("coraza")
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(1.0)
	await _subir_saltando("túnica")
	await _esqueletos()
	await _avance_del_menu()
	await _saltos()
	await _andar_todo()
	_comprobar_sin_saltos("t5_recorrido")
	_terminar()


## La noche del tramo (tarea t5-atmosfera): cuatro haces y el del caído, una sola sombra, antorcha, braseros y emisores.
func _noche() -> void:
	var tramo := nivel.descenso
	var haces := tramo.find_children("*", "SpotLight3D", true, false)
	_comprobar(haces.size() == 5, "t5_recorrido: cinco haces de luna", str(haces.size()))
	var con_sombra := tramo.find_children("*", "Light3D", true, false).filter(func(l: Light3D) -> bool: return l.shadow_enabled)
	_comprobar(con_sombra.size() == 1 and con_sombra[0] == tramo.atmosfera.haces[2],
			"t5_recorrido: una sola sombra, la del haz del ejército", str(con_sombra))
	_comprobar(tramo.atmosfera.braseros.size() == 3 and tramo.find_children("Brasero?", "Node3D", true, false).size() == 3
			and tramo.encuentros.find_child("Antorcha", false, false) != null, "t5_recorrido: antorcha y tres braseros")
	var suenan := tramo.atmosfera.emisores
	_comprobar(suenan.size() >= 10 and suenan.all(func(e: AudioStreamPlayer3D) -> bool: return e.stream != null),
			"t5_recorrido: viento, grillos, arroyo y brasas suenan", str(suenan.size()))
	_comprobar(tramo.atmosfera.mudos.size() == 7 and tramo.atmosfera.mudos.all(func(e: AudioStreamPlayer3D) -> bool:
			return e.stream == null and not Sonidos.EVENTOS.has(e.get_meta(&"evento"))),
			"t5_recorrido: el poblado, el perro, la puerta y las voces, con nombre y mudos")
	_comprobar(tramo.vegetacion.regueros != null and tramo.vegetacion.matas > 0, "t5_recorrido: el suelo dibuja la bajada: regueros e hierba peinada")


## El suelo que se pisa, medido con rayos a través del corte: o el alto o el bajo, sin rampa a la vista.
func _perfil() -> void:
	var espacio := jugador.get_world_3d().direct_space_state
	var peor := 0.0
	var donde := ""
	for z: float in [-4.0, -2.0, 0.0, 2.0]:
		var d := -1.5
		while d <= 2.5:
			var local := _en(d, z)
			var s := MapaDescenso.transitable(Vector2(local.x - MapaDescenso.DESPLAZAMIENTO.x, local.z - MapaDescenso.DESPLAZAMIENTO.z))
			if absf(d) > 0.06 and s > 0.25:  # lo pisable; justo en la arista vale cualquiera de las dos
				var p := _en(d, z)
				var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 14.0, p.z), Vector3(p.x, 8.0, p.z), Capas.ESCENARIO)
				var r := espacio.intersect_ray(q)
				var y: float = (r["position"] as Vector3).y if not r.is_empty() else -99.0
				if absf(y - p.y) > peor:
					peor = absf(y - p.y)
					donde = "d %.2f, z %.0f: y %.2f y no %.2f" % [d, Z_PRUEBA + z, y, p.y]
			d += 0.1
	_comprobar(peor <= TOLERANCIA, "t5_recorrido: el escalón es un corte limpio, sin rampa de la rejilla a la vista", donde)


func _bajar_andando() -> void:
	_colocar(_en(2.0))
	await _esperar(0.3)
	await _ir_a(_en(-2.0), 0.2, 4.0)
	await _esperar(0.3)
	_comprobar(absf(jugador.global_position.y - _bajo) < 0.1 and _lado(jugador.global_position) < -1.5,
			"t5_recorrido: se baja el escalón andando", "y %.2f" % jugador.global_position.y)


func _subir_sin_saltar() -> void:
	_colocar(_en(-2.0))
	await _esperar(0.3)
	await _ir_a(_en(2.0), 0.2, 2.5)
	_comprobar(jugador.global_position.y < _bajo + 0.2 and _lado(jugador.global_position) < 0.0,
			"t5_recorrido: sin saltar no se sube", "y %.2f, lado %.2f" % [jugador.global_position.y, _lado(jugador.global_position)])
	await _foto("escalon_desde_abajo")


func _subir_saltando(con: String) -> void:
	for z: float in [-3.0, 0.0, 2.0]:
		_colocar(_en(-2.5, z))
		await _esperar(0.4)
		await _saltar_a(_en(1.5, z), 2.4)
		await _esperar(0.3)
		_comprobar(absf(jugador.global_position.y - _alto) < 0.1 and _lado(jugador.global_position) > 0.5,
				"t5_recorrido: con %s se sube saltando (z %.0f)" % [con, Z_PRUEBA + z],
				"y %.2f, lado %.2f" % [jugador.global_position.y, _lado(jugador.global_position)])


func _esqueletos() -> void:
	# Parado en la arista, desprevenido: ni resbala ni se hunde en la roca.
	var quieto := _esqueleto(_en(0.15), true)
	_colocar(_en(8.0, 4.0))
	await _esperar(1.5)
	_comprobar(absf(quieto.global_position.y - _alto) < 0.08 and quieto.global_position.distance_to(_en(0.15)) < 0.2,
			"t5_recorrido: un esqueleto parado en el borde se queda en él",
			"y %.2f, lado %.2f" % [quieto.global_position.y, _lado(quieto.global_position)])
	_colocar(_en(-1.0))
	jugador.equipar_atuendo(&"caballero")
	await _esperar(0.2)
	await _foto("esqueleto_quieto_en_el_borde")
	quieto.queue_free()
	await _esperar(0.3)
	await _al_filo()
	await _cara_a_cara()
	# Arriba, persiguiendo al caballero que está abajo: no se tira.
	await _persecucion("arriba", 1.5, -2.0)
	# Abajo, con el caballero arriba: no trepa.
	await _persecucion("abajo", -1.5, 2.0)


func _persecucion(donde: String, d_esqueleto: float, d_caballero: float) -> void:
	_colocar(_en(d_caballero))
	jugador.vida = jugador.vida_max()
	var e := _esqueleto(_en(d_esqueleto), false)
	var y_salida := e.global_position.y
	var vida := jugador.vida
	var cerca := INF
	for i in 8:
		await _esperar(0.5)
		cerca = minf(cerca, absf(_lado(e.global_position)))
		jugador._t_gracia = 0.0
	await _foto("esqueleto_%s" % donde)
	print("  esqueleto %s: estado %s, lado %.2f, y %.2f, se acerca a %.2f m de la línea; al caballero le quita %d" % [donde,
			Enemigo.Estado.keys()[e.estado], _lado(e.global_position), e.global_position.y, cerca, vida - jugador.vida])
	_comprobar(absf(e.global_position.y - y_salida) < 0.1 and signf(_lado(e.global_position)) == signf(d_esqueleto),
			"t5_recorrido: el esqueleto de %s no cambia de altura persiguiendo" % donde,
			"y %.2f → %.2f, lado %.2f" % [y_salida, e.global_position.y, _lado(e.global_position)])
	e.queue_free()
	await _esperar(0.3)


func _esqueleto(p: Vector3, desprevenido: bool, escena := TramoRuinasCombates.ESQUELETO) -> Esqueleto:
	var e := (load(escena) as PackedScene).instantiate() as Esqueleto
	e.sigilo = desprevenido
	e.rearmarse = false
	e.reinicio_memorial = false
	e.suelta_esperanza = false
	e.position = p + Vector3.UP * 0.02
	e.rotation.y = atan2(-_oeste.x, -_oeste.y)  # mirando al lado bajo
	e.vista = 12.0
	e.correa = 20.0
	e.ancla_correa = p
	nivel.get_parent().add_child(e)
	return e


## Arriba, a un palmo del corte: su propio tanteo del suelo le dice que hacia el este no lo hay (no andaría hacia allí).
func _al_filo() -> void:
	_colocar(_en(8.0, 4.0))
	var e := _esqueleto(_en(0.25), true)
	await _esperar(0.5)
	var este := Vector3(-_oeste.x, 0.0, -_oeste.y)
	_comprobar(not e._hay_suelo_delante(este) and e._hay_suelo_delante(-este),
			"t5_recorrido: en el borde alto, el esqueleto ve que hacia abajo no hay suelo y no da el paso")
	e.queue_free()
	await _esperar(0.3)


## Uno a cada lado, pegados al corte, sin escudo: ¿se hieren a través del escalón? «llano» es el control, los dos
## abajo. Solo se anota (es para enseñarlo).
func _cara_a_cara() -> void:
	for caso: Array in [["llano", -1.45, -0.45], ["caballero arriba", 0.45, -0.45], ["caballero abajo", -0.45, 0.45]]:
		# Primero el caballero pega a un esqueleto quieto; después el esqueleto pelea y el caballero no hace nada.
		_colocar(_en(caso[1]))
		var e := _esqueleto(_en(caso[2]), false, TramoRuinasCombates.ESQUELETO_SIN_ESCUDO)
		e.vida = 99
		await _esperar(0.3)
		e.set_physics_process(false)  # quieto, pero sigue en la física: se le puede pegar
		for i in 3:
			await _atacar_hacia(e.global_position, 1)
			await _esperar(0.8)
		var daba := 99 - e.vida
		_colocar(_en(caso[1]))
		jugador.vida = jugador.vida_max()
		var vida := jugador.vida
		e.set_physics_process(true)
		for i in 10:
			jugador._t_gracia = 0.0
			await _esperar(0.4)
			if jugador.vida < vida:
				break
		await _foto("cara_a_cara_%s" % String(caso[0]).replace(" ", "_"))
		print("  cara a cara (%s): el caballero le quita %d en tres tajos; el esqueleto %s" % [caso[0], daba,
				"le hiere" if jugador.vida < vida else "no le hiere"])
		e.queue_free()
		jugador.vida = jugador.vida_max()
		await _esperar(0.3)


## «Avanzar → El descenso»: en el claro del caído, con la túnica y el bastón.
func _avance_del_menu() -> void:
	jugador.equipar_atuendo(&"caballero")
	EstadoJuego.avance = &"descenso"
	nivel.aplicar_avance()
	await _esperar(0.8)
	var local := Vector2(jugador.global_position.x - MapaDescenso.DESPLAZAMIENTO.x, jugador.global_position.z - MapaDescenso.DESPLAZAMIENTO.z)
	_comprobar(local.distance_to(Vector2(11, 176)) < 0.5 and absf(jugador.global_position.y - MapaDescenso.ALTURA_CLARO) < 0.2
			and jugador.equipo.tiene(Equipo.BASTON), "t5_recorrido: «Avanzar → El descenso» llega al claro con la túnica y el bastón",
			"%s, y %.2f" % [local, jugador.global_position.y])
	await _foto("avance_al_claro")


func _mundo(p: Vector2, y := INF) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if y == INF else y, w.y)


func _local_jugador() -> Vector2:
	return Vector2(jugador.global_position.x - MapaDescenso.DESPLAZAMIENTO.x, jugador.global_position.z - MapaDescenso.DESPLAZAMIENTO.z)


## ¿Ha caído el salto donde debía?
func _en_su_sitio(salto: Array) -> bool:
	return _local_jugador().distance_to(salto[3]) < 0.9 and absf(jugador.global_position.y - (salto[4] as float)) < 0.15


func _saltos() -> void:
	nivel.descenso.apagar()
	for con: String in ["coraza", "túnica"]:
		jugador.equipar_atuendo(&"caballero" if con == "coraza" else &"hechicero")
		await _esperar(1.0)
		var mal: Array[String] = []
		for salto: Array in SALTOS:
			_colocar(_mundo(salto[1], salto[2] + 0.05))
			await _esperar(0.35)
			await _saltar_a(_mundo(salto[3], salto[4]), salto[5])
			await _esperar(0.3)
			if not _en_su_sitio(salto):
				mal.append("%s: acaba en %s, y %.2f" % [salto[0], _local_jugador().snappedf(0.1), jugador.global_position.y])
		_comprobar(mal.is_empty(), "t5_recorrido: con %s se hacen los %d saltos" % [con, SALTOS.size()], "; ".join(mal))


func _andar_todo() -> void:
	nivel.descenso.apagar()
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.0)
	_colocar(_mundo(MapaDescenso.BEATS[&"T5_B01"]))
	await _esperar(0.3)
	await _ruta(IDA, "ida, con coraza")
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(1.0)
	await _ruta(VUELTA, "vuelta, con túnica")
	await _poblado()
	# Y el final: cruzar z = 2,5 empieza el remate.
	await _remate()


## Desde cada mirador, a zoom normal, su hondonada entera está en pantalla (la cuarta se ve en el remate).
func _poblado() -> void:
	_comprobar(nivel.descenso.find_child("Piedrecillas", true, false) == null, "t5_recorrido: en la bajada no rueda nada solo")
	for i in 3:
		var h: Array = MapaDescensoAtmosfera.POBLADO[i]
		_colocar(_mundo(h[0]))
		await _esperar(1.2)
		_comprobar(_fuera_de_pantalla(i) == 0, "t5_recorrido: desde su mirador se ve la hondonada %d" % (i + 1),
				"%d luces fuera" % _fuera_de_pantalla(i))


func _fuera_de_pantalla(i: int) -> int:
	var nodo := nivel.descenso.poblado.luces[i]
	var camara := get_viewport().get_camera_3d()
	var fuera := 0
	for punto in nivel.descenso.poblado.puntos[i]:
		var en_camara := camara.to_local(nodo.global_transform * punto)  # medido en metros de la cámara a 16:9, sea cual sea la ventana
		if absf(en_camara.x) > camara.size * 8.0 / 9.0 or absf(en_camara.y) > camara.size * 0.5:
			fuera += 1
	return fuera


## El remate de ⑭: calla el viento en el recodo; al cruzar la línea, el caballero a salvo, la cámara al poblado y, después,
## «Continuará…».
func _remate() -> void:
	var remate := nivel.descenso.remate
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_INHERIT
	nivel.descenso.fin.escena_siguiente = "res://escenas/tutorial.tscn"
	nivel.descenso.fin.t_continuara = 60.0  # solo se mira que salte: no se llega a cambiar de escena
	_colocar(_mundo(Vector2(62, 4.5)))
	await _esperar(2.0)
	var vientos := nivel.descenso.atmosfera.emisores.filter(func(e: AudioStreamPlayer3D) -> bool:
		return String(e.get_parent().name).begins_with("Viento"))
	_comprobar(vientos.size() == 3 and vientos.all(func(e: AudioStreamPlayer3D) -> bool: return e.volume_db <= -50.0),
			"t5_recorrido: en el último recodo calla el viento", str(vientos.map(func(e: AudioStreamPlayer3D) -> float: return e.volume_db)))
	await _andar_hasta_perder_control(_mundo(Vector2(62, 1.0)))
	_comprobar(nivel.descenso.fin.cruzado and remate.en_marcha, "t5_recorrido: la línea del último recodo empieza el remate")
	_comprobar(jugador.invulnerable_guion and (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).menu_bloqueado and not jugador.con_control(),
			"t5_recorrido: en el remate, sin control, sin menú y a salvo")
	await _esperar(remate.t_viaje + 0.5)
	var camara := get_viewport().get_camera_3d() as CamaraIso
	_comprobar(camara.peso_enfoque > 0.99 and _fuera_de_pantalla(3) == 0,
			"t5_recorrido: la cámara enseña el poblado entero", "%.2f, %d fuera" % [camara.peso_enfoque, _fuera_de_pantalla(3)])


func _ruta(ruta: Array, que: String) -> void:
	var mal: Array[String] = []
	for paso: Variant in ruta:
		if paso is Vector2:
			var destino := _mundo(paso)
			var lejos := Vector2(destino.x - jugador.global_position.x, destino.z - jugador.global_position.z).length()
			await _ir_a(destino, 0.35, lejos / 2.0 + 2.0)
			if _local_jugador().distance_to(paso) > 0.8:
				mal.append("no llega a %s (en %s, y %.2f)" % [paso, _local_jugador().snappedf(0.1), jugador.global_position.y])
				_colocar(destino)  # para seguir probando el resto
		elif paso[0] == "s":
			var salto: Array = SALTOS[paso[1]]
			await _ir_a(_mundo(salto[1], salto[2]), 0.3, 3.0)
			await _esperar(0.15)
			await _saltar_a(_mundo(salto[3], salto[4]), salto[5])
			await _esperar(0.2)
			if not _en_su_sitio(salto):
				mal.append("salto %s: en %s, y %.2f" % [salto[0], _local_jugador().snappedf(0.1), jugador.global_position.y])
				_colocar(_mundo(salto[3], salto[4] + 0.05))
		else:
			await _esperar(0.3)
			await _foto(paso[1])
	_comprobar(mal.is_empty(), "t5_recorrido: el tramo entero, %s" % que, "; ".join(mal.slice(0, 6)))
