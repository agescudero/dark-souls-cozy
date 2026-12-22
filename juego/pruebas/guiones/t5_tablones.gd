extends "res://pruebas/piloto/piloto.gd"
## Los tablones podridos y el hoyo (tarea t5-zarzal): aguantan andar, saltar, la espada y el fuego; con ellos enteros no
## se toca nada de abajo; ceden al ataque en caída desde la roca; dentro hay vasijas y una llamita (una por partida); se
## sale por la piedra; un esqueleto solo cae a empujones; no vuelven con el mundo. Con --capturas, fotos.

var nivel: NivelTutorial
var _sonidos: Array[StringName] = []


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(65, 46))


func _mundo(p: Vector2, y := MapaDescenso.ALTURA_ZARZAL) -> Vector3:
	return Vector3(p.x + MapaDescenso.DESPLAZAMIENTO.x, y, p.y + MapaDescenso.DESPLAZAMIENTO.z)


func _abajo() -> bool:
	return jugador.global_position.y < MapaDescenso.ALTURA_HOYO + 0.2


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	Sonidos.reproducido.connect(func(ev: StringName) -> void: _sonidos.append(ev))
	var zarzal := nivel.descenso.zarzal
	await _esperar(0.5)
	_de_caballero()
	await _sacar_armas()
	await _enteros(zarzal)
	await _romper(zarzal)
	await _dentro(zarzal)
	await _salir()
	await _esqueleto()
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.8)
	_comprobar(zarzal.tablones.roto and zarzal.vasijas.all(func(v: Destructible) -> bool: return not v.esta_roto())
			and zarzal.llamita == null, "t5_tablones: al reiniciar el mundo vuelven las vasijas; ni las tablas ni la llamita")
	_terminar()


func _enteros(zarzal: ZarzalDescenso) -> void:
	_colocar(_mundo(Vector2(65, 46)))
	await _esperar(0.3)
	_sonidos.clear()
	var esperanza := EstadoJuego.esperanza
	await _foto("tablas_enteras")
	await _ir_a(_mundo(Vector2(67, 48.3)), 0.2, 4.0)
	_comprobar(&"tablon_cruje" in _sonidos, "t5_tablones: crujen al pisarlos")
	await _saltar_a(_mundo(Vector2(68, 50.5)), 9.0)
	await _mirar_a(_mundo(Vector2(68, 48.3)))
	await _atacar_hacia(_mundo(Vector2(68, 48.3)), 3)
	await _esperar(1.0)
	_de_mago()
	await _esperar(1.0)
	await _mirar_a(_mundo(Vector2(66, 48.0)))
	await _atacar_hacia(_mundo(Vector2(66, 48.0)), 1)
	await _esperar(1.0)
	_de_caballero()
	await _esperar(1.0)
	await _sacar_armas()
	_comprobar(not zarzal.tablones.roto and jugador.global_position.y > MapaDescenso.ALTURA_ZARZAL - 0.1,
			"t5_tablones: aguantan andar, saltar, la espada y el fuego", "y %.2f" % jugador.global_position.y)
	_comprobar(zarzal.llamita == null and EstadoJuego.esperanza == esperanza
			and zarzal.vasijas.all(func(v: Destructible) -> bool: return not v.esta_roto()),
			"t5_tablones: con ellos enteros no se recoge la llamita ni se rompen vasijas")


func _romper(zarzal: ZarzalDescenso) -> void:
	var monedas := MonedaOro.soltar(nivel.get_parent(), _mundo(Vector2(68.3, 50.8)), Vector3.ZERO, 1)
	_colocar(_mundo(Vector2(62.9, 49.4), 3.15))
	jugador.mirada = PI * 0.5
	await _esperar(0.5)
	var vida := jugador.vida
	_mover(Vector3.RIGHT)
	await _esperar(0.05)
	Input.action_press(&"saltar")
	var pulsado := false
	for i in 90:
		await get_tree().physics_frame
		if not pulsado and not jugador.is_on_floor() and jugador.altura_sobre_suelo() >= 1.2 \
				and zarzal.tablones.encima(jugador.global_position):
			pulsado = true
			_mover(Vector3.ZERO)
			await _pulsar(&"atacar")
	Input.action_release(&"saltar")
	_mover(Vector3.ZERO)
	await _foto("tablas_rotas")
	await _esperar(1.0)
	_comprobar(pulsado and zarzal.tablones.roto and EstadoJuego.tablones_descenso,
			"t5_tablones: el ataque en caída desde la roca los rompe", "pulsado %s" % pulsado)
	_comprobar(_abajo() and jugador.vida == vida, "t5_tablones: se cae al hoyo sin daño",
			"y %.2f, vida %d de %d" % [jugador.global_position.y, jugador.vida, vida])
	var m: MonedaOro = monedas[0] if is_instance_valid(monedas[0]) else null
	_comprobar(m == null or m.global_position.y < MapaDescenso.ALTURA_HOYO + 0.3,
			"t5_tablones: lo que estaba encima cae al fondo")


func _dentro(zarzal: ZarzalDescenso) -> void:
	await _foto("hoyo")
	var esperanza := EstadoJuego.esperanza
	await _ir_a(_mundo(Vector2(66.9, 48.6), MapaDescenso.ALTURA_HOYO), 0.3, 3.0)
	await _esperar(2.0)
	_comprobar(EstadoJuego.esperanza == esperanza + 1, "t5_tablones: la llamita del hoyo se recoge",
			"esperanza %d → %d" % [esperanza, EstadoJuego.esperanza])
	for v: Destructible in zarzal.vasijas:
		var hacia := v.global_position - jugador.global_position
		hacia.y = 0.0
		await _ir_a(v.global_position - hacia.normalized() * 0.7, 0.2, 3.0)
		await _mirar_a(v.global_position)
		await _atacar_hacia(v.global_position, 1)
		await _esperar(0.8)
	_comprobar(zarzal.vasijas.all(func(v: Destructible) -> bool: return v.esta_roto()), "t5_tablones: las tres vasijas se rompen")


func _salir() -> void:
	_colocar(_mundo(Vector2(67, 50), 0.85))
	await _esperar(0.4)
	await _saltar_a(_mundo(Vector2(64.6, 48.0), 1.5), 2.3)
	await _esperar(0.3)
	await _saltar_a(_mundo(Vector2(64.6, 45.8)), 9.0)
	await _esperar(0.3)
	_comprobar(jugador.global_position.y > MapaDescenso.ALTURA_ZARZAL - 0.15, "t5_tablones: se sale por la piedra",
			"y %.2f" % jugador.global_position.y)


func _esqueleto() -> void:
	_colocar(_mundo(Vector2(68, 50), 0.85))
	var e := (load(TramoRuinasCombates.ESQUELETO_SIN_ESCUDO) as PackedScene).instantiate() as Esqueleto
	e.sigilo = false
	e.ataca = false
	e.reinicio_memorial = false
	e.vista = 12.0
	e.correa = 20.0
	e.position = _mundo(Vector2(66, 46.3), MapaDescenso.ALTURA_ZARZAL + 0.02)
	nivel.get_parent().add_child(e)
	await _esperar(3.0)
	_comprobar(e.global_position.y > MapaDescenso.ALTURA_ZARZAL - 0.2, "t5_tablones: un esqueleto se para en el borde del hoyo",
			"y %.2f" % e.global_position.y)
	var g := Golpe.new(e.global_position + Vector3(0, 0, -1), 1.0, 0)
	g.empuje_m = 2.5
	e.recibir_golpe(g)
	await _esperar(2.0)
	_comprobar(e.global_position.y < MapaDescenso.ALTURA_HOYO + 0.3, "t5_tablones: empujado, cae y se queda abajo",
			"y %.2f" % e.global_position.y)
	e.queue_free()


func _de_mago() -> void:
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)


func _de_caballero() -> void:
	jugador.equipo.obtener(Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
