extends "res://pruebas/piloto/piloto.gd"
## Las zarzas del zarzal (tarea t5-zarzal): la espada no les hace nada (y solo rebota en la que cierra el paso), la del
## rincón cierra el paso andando y saltando, el fuego las quema (también el de un mago y el lanzado desde dentro), mientras
## arden quitan 1 una vez, y vuelven con el mundo. Los dos dormidos: se alzan a 3 m, no por el centro del camino; quemada
## su zarza antes de estar de pie, asoman, mueren y dejan un montoncito; vuelven a dormir. Con --capturas, fotos.

var nivel: NivelTutorial


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(61, 44.6))


func _mundo(p: Vector2, y := MapaDescenso.ALTURA_ZARZAL) -> Vector3:
	return Vector3(p.x + MapaDescenso.DESPLAZAMIENTO.x, y, p.y + MapaDescenso.DESPLAZAMIENTO.z)


func _x() -> float:
	return jugador.global_position.x - MapaDescenso.DESPLAZAMIENTO.x


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	var z := nivel.descenso.zarzal.zarzas
	var zarzal := nivel.descenso.zarzal
	zarzal.distancia_alzar = 0.0  # las zarzas se prueban sin que nadie se levante
	await _esperar(0.5)
	_de_caballero()
	await _sacar_armas()
	await _foto("zarzas_secas")
	await _espada(z)
	_otros_golpes(z)
	await _paso_cerrado(z[2])
	await _fuego(z)
	await _desde_dentro(z[0])
	await _dano(z)
	await _mago(z[1])
	await _rescoldo(z[2])
	await _dormidos(zarzal)
	_terminar()


func _espada(z: Array[Zarza]) -> void:
	for caso: Array in [[z[0], Vector2(59.3, 44.6), false], [z[2], Vector2(69.4, 43.8), true]]:
		var zarza: Zarza = caso[0]
		_colocar(_mundo(caso[1]))
		await _esperar(0.4)
		await _mirar_a(zarza.global_position)
		await _atacar_hacia(zarza.global_position, 1)
		_comprobar(jugador._rebotado == caso[2] and zarza.estado == Zarza.Estado.SECA,
				"t5_zarzas: el tajo %s en %s y no la daña" % ["rebota" if caso[2] else "no rebota", zarza.name],
				"rebotado %s, estado %d" % [jugador._rebotado, zarza.estado])
		await _esperar(1.0)


## La estocada es un golpe de tajo; la onda de la caída y el contraataque del parry, los otros dos.
func _otros_golpes(z: Array[Zarza]) -> void:
	for tipo: StringName in [Golpe.TIPO_TAJO, Golpe.TIPO_CAIDA, Golpe.TIPO_OTRO]:
		var g := Golpe.new(jugador.global_position, 3.0, 2)
		g.tipo = tipo
		var res := z.map(func(a: Zarza) -> StringName: return a.recibir_golpe(g))
		_comprobar(res == [Golpe.ESQUIVADO, Golpe.ESQUIVADO, Golpe.BLOQUEADO]
				and z.all(func(a: Zarza) -> bool: return a.estado == Zarza.Estado.SECA),
				"t5_zarzas: el golpe «%s» no daña ninguna zarza" % tipo, str(res))


func _paso_cerrado(rincon: Zarza) -> void:
	_colocar(_mundo(Vector2(68, 44)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(73.5, 43.1)), 0.2, 3.0)
	_comprobar(_x() < rincon.position.x, "t5_zarzas: la zarza del rincón cierra el paso andando", "x %.2f" % _x())
	_colocar(_mundo(Vector2(68, 44)))
	await _esperar(0.3)
	await _saltar_a(_mundo(Vector2(73.5, 43.1)), 2.6)
	_comprobar(_x() < rincon.position.x, "t5_zarzas: y saltando", "x %.2f" % _x())


func _fuego(z: Array[Zarza]) -> void:
	_de_mago()
	await _esperar(1.0)
	_colocar(_mundo(Vector2(67.5, 44)))
	await _esperar(0.4)
	await _mirar_a(z[2].global_position)
	await _atacar_hacia(z[2].global_position, 1)
	await _esperar(0.6)
	_comprobar(z[2].estado == Zarza.Estado.ARDIENDO, "t5_zarzas: la bola prende la zarza del rincón", "estado %d" % z[2].estado)
	await _foto("zarza_ardiendo")
	await _esperar(1.6)
	_comprobar(z[2].estado == Zarza.Estado.CENIZA, "t5_zarzas: arde 1,5 s y queda ceniza", "estado %d" % z[2].estado)
	await _foto("zarza_ceniza")
	_ceniza(z[2])
	await _ir_a(_mundo(Vector2(73.5, 43.1)), 0.2, 4.0)
	_comprobar(_x() > 72.0, "t5_zarzas: quemada, deja pasar", "x %.2f" % _x())
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	_comprobar(z.all(func(a: Zarza) -> bool: return a.estado == Zarza.Estado.SECA), "t5_zarzas: vuelven con el mundo")
	_colocar(_mundo(Vector2(68, 44)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(73.5, 43.1)), 0.2, 3.0)
	_comprobar(_x() < z[2].position.x, "t5_zarzas: y la del rincón vuelve a cerrar", "x %.2f" % _x())


## El resto que deja: irregular, bajo y de una sola superficie, con brasas y humo recién quemado.
func _ceniza(zarza: Zarza) -> void:
	var resto := zarza.get_node(^"Ceniza") as MeshInstance3D
	var caja := resto.mesh.get_aabb()
	_comprobar(resto.visible and resto.mesh is ArrayMesh and resto.mesh.get_surface_count() == 1,
			"t5_zarzas: la ceniza es una malla de una superficie", resto.mesh.get_class())
	_comprobar(caja.end.y > 0.1 and caja.end.y <= 0.3 and caja.end.x <= zarza.radio and caja.position.x >= -zarza.radio,
			"t5_zarzas: con montones y tocones, sin salirse de la zarza", str(caja))
	var triangulos: int = (resto.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	_comprobar(triangulos <= 600, "t5_zarzas: y barata (600 triángulos como mucho)", str(triangulos))
	_comprobar(zarza.has_node(^"Rescoldo"), "t5_zarzas: recién quemada tiene brasas y humo")


## Las brasas y el humo se van solos, el reinicio los quita y la que nace quemada sale fría.
func _rescoldo(zarza: Zarza) -> void:
	_de_caballero()
	_colocar(_mundo(Vector2(67.5, 44)))
	await _esperar(0.3)
	zarza.prender()
	await _esperar(1.8)
	await _foto("rescoldo")
	await _esperar(7.0)
	_comprobar(zarza.estado == Zarza.Estado.CENIZA and not zarza.has_node(^"Rescoldo"), "t5_zarzas: brasas y humo se apagan solos")
	await _foto("ceniza_fria")
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	zarza.prender()
	await _esperar(1.8)
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	_comprobar(zarza.estado == Zarza.Estado.SECA and not zarza.has_node(^"Rescoldo"), "t5_zarzas: el reinicio quita brasas y humo")
	var antes := zarza.no_vuelve
	zarza.no_vuelve = func() -> bool: return true
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	_comprobar(zarza.estado == Zarza.Estado.CENIZA and not zarza.has_node(^"Rescoldo"), "t5_zarzas: la que nace quemada sale fría")
	zarza.no_vuelve = antes
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)


func _desde_dentro(zarza: Zarza) -> void:
	jugador.vida = jugador.vida_max()
	_colocar(_mundo(Vector2(57.6, 44.6)))
	await _esperar(3.5)  # maná
	await _mirar_a(zarza.global_position + Vector3(3, 0, 0))
	await _atacar_hacia(zarza.global_position + Vector3(3, 0, 0), 1)
	await _esperar(0.8)
	_comprobar(zarza.estado != Zarza.Estado.SECA, "t5_zarzas: una bola lanzada desde dentro la prende")
	await _esperar(1.5)
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)


func _dano(z: Array[Zarza]) -> void:
	_de_caballero()
	await _esperar(1.0)
	jugador.vida = jugador.vida_max()
	_colocar(_mundo(Vector2(58.6, 44.6)))
	jugador._t_gracia = 0.0
	await _esperar(0.3)
	var vida := jugador.vida
	z[0].prender()
	for i in 6:
		await _esperar(0.3)
		jugador._t_gracia = 0.0
	_comprobar(jugador.vida == vida - 1, "t5_zarzas: ardiendo quita 1 al caballero, una sola vez",
			"vida %d → %d" % [vida, jugador.vida])
	_colocar(_mundo(Vector2(62, 45)))
	var e := (load(TramoRuinasCombates.ESQUELETO_SIN_ESCUDO) as PackedScene).instantiate() as Esqueleto
	e.sigilo = false
	e.ataca = false
	e.reinicio_memorial = false
	e.vista = 0.0
	e.position = z[1].global_position + Vector3.UP * 0.02
	nivel.get_parent().add_child(e)
	await _esperar(0.3)
	z[1].prender()
	await _esperar(1.8)
	_comprobar(e.vida == e.vida_maxima - 1, "t5_zarzas: y 1 a un esqueleto que la toque", "vida %d" % e.vida)
	e.queue_free()
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)


## La explosión de la bola de un mago, lanzada al suelo junto a la zarza.
func _mago(zarza: Zarza) -> void:
	_colocar(_mundo(Vector2(60, 50)))
	await _esperar(0.3)
	var bola := BolaFuego.new()
	nivel.get_parent().add_child(bola)
	var desde := zarza.global_position + Vector3(1.8, 1.0, 0)
	bola.lanzar_hostil(desde, Vector3(-0.3, -1.0, 0), null)
	await _esperar(0.5)
	_comprobar(zarza.estado != Zarza.Estado.SECA, "t5_zarzas: la explosión de un mago también la prende")


func _dormidos(zarzal: ZarzalDescenso) -> void:
	var d := zarzal.dormidos
	var z := zarzal.zarzas
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	zarzal.distancia_alzar = 3.0
	_comprobar(d.size() == 2 and d.all(func(e: Esqueleto) -> bool:
			return e.esta_dormido() and sorteo_de_escena.get(e, false) and e.vida == 3),
			"t5_zarzas: dos dormidos bajo las zarzas, con sorteo de esperanza")
	# Por el centro del camino al norte no se alza ninguno.
	_de_caballero()
	_colocar(_mundo(Vector2(60, 50)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(62, 44)), 0.3, 5.0)
	await _ir_a(_mundo(Vector2(61, 38.5)), 0.3, 5.0)
	_comprobar(d.all(func(e: Esqueleto) -> bool: return e.esta_dormido() and not e.esta_alzandose()),
			"t5_zarzas: por el centro del camino no despierta ninguno")
	# Con la túnica tampoco se les ve.
	_de_mago()
	_colocar(_mundo(Vector2(61.5, 44)))
	await _esperar(1.2)
	var dibujado := d[0].find_children("*", "MeshInstance3D", true, false).filter(
			func(m: MeshInstance3D) -> bool: return m.is_visible_in_tree()).size()
	_comprobar(dibujado == 0, "t5_zarzas: con la túnica no se ve al dormido", str(dibujado))
	await _foto("dormido_con_tunica")
	# Quemada su zarza estando dormido: asoma, muere y deja un montoncito.
	d[0].suelta_esperanza = true  # el piloto lo apaga; con probabilidad 1, para que no dependa del azar
	d[0].prob_esperanza = 1.0
	var llamas := get_tree().get_nodes_in_group(&"llamas_esperanza").size()
	z[0].prender()
	await _esperar(0.5)
	_comprobar(d[0].modelo.visible and d[0].modelo.position.y > -d[0].hondo_dormido * 0.8 and d[0].esta_dormido(),
			"t5_zarzas: entre las llamas asoma medio esqueleto", "y %.2f" % d[0].modelo.position.y)
	await _foto("dormido_asoma")
	await _esperar(0.6)
	_comprobar(d[0].estado == Enemigo.Estado.MUERTO and not d[0].modelo.visible
			and zarzal.has_node(^"MontonDormidoZarza1"), "t5_zarzas: se desmorona y queda el montón", "estado %d" % d[0].estado)
	await _esperar(1.2)
	await _foto("dormido_monton")
	_comprobar(get_tree().get_nodes_in_group(&"llamas_esperanza").size() == llamas + 1,
			"t5_zarzas: quemado, sortea esperanza como cualquiera y suelta la llamita")
	d[0].suelta_esperanza = false
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	_comprobar(d[0].esta_dormido() and d[0].vida == 3 and not d[0].modelo.visible
			and not zarzal.has_node(^"MontonDormidoZarza1"), "t5_zarzas: el reinicio lo devuelve a dormir y quita el montón")
	# A menos de 3 m se alza; quemado a medio alzarse, muere igual.
	_colocar(_mundo(Vector2(68, 40.8)))
	await _esperar(0.4)
	_comprobar(d[1].esta_alzandose() and d[0].esta_dormido() and not d[0].esta_alzandose(),
			"t5_zarzas: a 2,4 m se alza su dormido y solo él")
	z[1].prender()
	await _esperar(2.0)
	_comprobar(d[1].estado == Enemigo.Estado.MUERTO, "t5_zarzas: quemado a medio alzarse, muere", "estado %d" % d[1].estado)
	# De pie, quemar la zarza solo le quita 1.
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)
	d[1].ataca = false
	await _esperar(d[1].t_alzarse + 0.4)
	_comprobar(d[1].esta_vivo(), "t5_zarzas: se pone de pie", "estado %d" % d[1].estado)
	d[1].set_physics_process(false)  # quieto encima de su zarza
	d[1].global_position = z[1].global_position
	z[1].prender()
	await _esperar(1.8)
	_comprobar(d[1].esta_vivo() and d[1].vida == 2, "t5_zarzas: de pie solo pierde 1", "vida %d" % d[1].vida)
	d[1].ataca = true
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.3)


func _de_mago() -> void:
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)


func _de_caballero() -> void:
	jugador.equipo.obtener(Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
