extends "res://pruebas/piloto/piloto.gd"
## La isla arcana del tramo 5 (tarea t5-isla-arcana, beat ⑧; CA1–CA8): el zumbido se oye en el terraplén y no desde el
## campo; sin túnica no hay nada y no se pasa del borde; con ella se cruza, se rompen las siete vasijas y no se cae uno;
## cambiarla pegado a la boca no deja empotrado; el altar espera su objeto; y la isla no gasta la «primera vez».
## Con `--capturas=<carpeta>`: el terraplén sin y con túnica, y la isla.

const Y := 9.0  ## el suelo del terraplén, el puente y la isla
const OIDO := -20.0  ## dB por debajo de su volumen entero a partir de los que no se oye

var nivel: NivelTutorial
var isla: ArcanoIsla
var _niega := 0
var _primeras := 0
var _y_min := 99.0


func limite_s() -> float:
	return 300.0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(33, 120))


func _physics_process(delta: float) -> void:
	if jugador:
		_y_min = minf(_y_min, jugador.global_position.y)


func _d() -> Vector2:
	return Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)


func _mundo(p: Vector2, y := Y) -> Vector3:
	var w := p + _d()
	return Vector3(w.x, y, w.y)


func _local() -> Vector2:
	return Vector2(jugador.global_position.x, jugador.global_position.z) - _d()


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.apagar()
	Sonidos.reproducido.connect(func(e: StringName) -> void: if e == &"arcano_niega": _niega += 1)
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.0)
	jugador._t_gracia = 999.0
	isla = nivel.descenso.arcano
	isla.puente.revelado_por_primera_vez.connect(func() -> void: _primeras += 1)
	EstadoJuego.vista_arcana_vista = false
	await _zumbido()
	await _sin_tunica()
	await _en_la_boca()
	await _bordes()
	await _vasijas_y_altar()
	await _nadie_le_sigue()
	await _quitarsela_en_la_boca()
	await _arboles_y_recarga()
	await _camara_no_se_cuelga()
	_terminar()


## Cuántos dB por debajo de su volumen entero suena el zumbido con el caballero en «p».
func _volumen_en(p: Vector2, y: float) -> float:
	_colocar(_mundo(p, y))
	await _esperar(0.5)
	return isla.puente._zumbido.volume_db - isla.puente._zumbido_db


func _zumbido() -> void:
	var z := isla.puente._zumbido
	_comprobar(z != null and z.playing and z.max_distance == 0.0, "t5_isla: el zumbido suena desde el principio, sin cortar por la cámara (CA1)")
	var boca := await _volumen_en(Vector2(31, 119.5), Y + 0.05)
	_comprobar(boca > -3.0, "t5_isla: en la boca del terraplén se oye entero (CA1)", "%.1f dB" % boca)
	var arriba := await _volumen_en(Vector2(34.5, 119), Y + 0.05)
	_comprobar(arriba > OIDO, "t5_isla: en el terraplén se oye (CA1)", "%.1f dB" % arriba)
	var pie := await _volumen_en(Vector2(38, 118.4), 6.05)
	_comprobar(pie < OIDO, "t5_isla: desde el campo, pegado al pie del terraplén, no se oye (CA1)", "%.1f dB" % pie)


## Anda hacia «dir» (en planta), saltando a mitad si se pide.
func _empujar(dir: Vector2, segundos: float, salto := false) -> void:
	_mover(Vector3(dir.x, 0.0, dir.y).normalized())
	await _esperar(segundos * 0.3)
	if salto:
		Input.action_press(&"saltar")
		await get_tree().physics_frame
		await get_tree().physics_frame
		Input.action_release(&"saltar")
	await _esperar(segundos * 0.7)
	_mover(Vector3.ZERO)
	await _esperar(0.4)


func _hay_suelo(p: Vector2) -> bool:
	var q := PhysicsRayQueryParameters3D.create(_mundo(p, Y + 1.0), _mundo(p, Y - 1.5), Capas.ESCENARIO)
	return not jugador.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _sin_tunica() -> void:
	var c := isla.puente.contenido
	_comprobar(not c.visible and not isla.puente.con_colision and c.process_mode == Node.PROCESS_MODE_DISABLED,
			"t5_isla: sin túnica no se ve ni choca nada de la isla (CA2)")
	_comprobar(not _hay_suelo(Vector2(27, 120)) and not _hay_suelo(Vector2(18, 120)), "t5_isla: sin túnica no hay suelo arriba (CA2)")
	_comprobar(isla.tapon.process_mode != Node.PROCESS_MODE_DISABLED, "t5_isla: el tapón cierra la boca (CA2)")
	for z: float in [118.6, 120.0, 121.4]:
		for salto: bool in [false, true]:
			_colocar(_mundo(Vector2(31.5, z), Y + 0.05))
			await _esperar(0.3)
			await _empujar(Vector2.LEFT, 1.4, salto)
			_comprobar(_local().x > 29.9 and jugador.global_position.y > Y - 0.2,
					"t5_isla: sin túnica no se pasa de la boca (z %.1f, salto %s) (CA2)" % [z, salto], "en %s, y %.2f" % [_local(), jugador.global_position.y])
	_colocar(_mundo(Vector2(33, 120), Y + 0.05))
	await _esperar(1.0)
	await _foto("sin_tunica")


## Con la espalda contra el tapón se pone la túnica: el puente se forma sin tener que retroceder.
func _en_la_boca() -> void:
	_colocar(_mundo(Vector2(31, 120), Y + 0.05))
	await _esperar(0.3)
	await _empujar(Vector2.LEFT, 1.0)
	await _pulsar(&"atuendo_sig")
	await _esperar(1.5)
	_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA and isla.puente.progreso == 1.0 and isla.puente.con_colision
			and isla.tapon.process_mode == Node.PROCESS_MODE_DISABLED,
			"t5_isla: ponerse la túnica pegado a la boca abre el puente sin retroceder (CA4)",
			"en %s, progreso %.2f, colisión %s" % [_local(), isla.puente.progreso, isla.puente.con_colision])
	_comprobar(_primeras == 0 and not EstadoJuego.vista_arcana_vista and not jugador.camara.enfocando(),
			"t5_isla: la isla no gasta la primera vez ni mueve la cámara (CA7)")
	await _foto("con_tunica")
	_y_min = 99.0
	await _ir_a(_mundo(Vector2(27, 120)), 0.35, 5.0)
	await _ir_a(_mundo(Vector2(21, 120)), 0.35, 5.0)
	_comprobar(_local().x < 22.0 and _y_min > Y - 0.2, "t5_isla: se cruza andando hasta la isla sin caerse (CA3)",
			"en %s, y mín %.2f" % [_local(), _y_min])


func _bordes() -> void:
	for p: Vector2 in [Vector2(29, 120), Vector2(25, 120), Vector2(18, 118), Vector2(13.5, 120)]:
		_colocar(_mundo(p, Y + 0.05))
		await _esperar(0.3)
		var antes := _niega
		await _pulsar(&"atuendo_sig")
		await _esperar(0.5)
		_comprobar(jugador.sobre_suelo_arcano() and jugador.equipo.vestimenta == Equipo.TUNICA and _niega == antes + 1,
				"t5_isla: sobre %s no se puede cambiar de atuendo (CA5)" % p)
	var fuera: Array[String] = []
	var casos := [[Vector2(27, 120), Vector2.UP], [Vector2(27, 120), Vector2.DOWN], [Vector2(29.6, 120), Vector2.UP], [Vector2(29.6, 120), Vector2.DOWN],
			[Vector2(24.5, 120), Vector2.UP], [Vector2(24.5, 120), Vector2.DOWN]]
	for i in MapaDescenso.ISLA.size():
		var a := MapaDescenso.ISLA[i]
		var b := MapaDescenso.ISLA[(i + 1) % MapaDescenso.ISLA.size()]
		if is_equal_approx(a.x, 24.0) and is_equal_approx(b.x, 24.0):
			continue  # la boca: se prueban sus dos jambas
		var medio := (a + b) * 0.5
		var hacia := (medio - Vector2(18, 120)).normalized()
		casos.append([medio - hacia * 1.2, hacia])
		casos.append([a.lerp(Vector2(18, 120), 0.2), (a - Vector2(18, 120)).normalized()])
	casos.append([Vector2(23, 118.2), Vector2.RIGHT])
	casos.append([Vector2(23, 121.8), Vector2.RIGHT])
	for caso: Array in casos:
		_colocar(_mundo(caso[0], Y + 0.05))
		await _esperar(0.2)
		await _empujar(caso[1], 1.0, true)
		if MapaDescenso.distancia_arcana(_local()) > 0.1 or jugador.global_position.y < Y - 0.2:
			fuera.append("desde %s acaba en %s, y %.2f" % [(caso[0] as Vector2).snappedf(0.1), _local().snappedf(0.1), jugador.global_position.y])
	_comprobar(fuera.is_empty(), "t5_isla: empujando y saltando en todo el borde no se cae (CA5)", "; ".join(fuera.slice(0, 6)))


func _vasijas_y_altar() -> void:
	_colocar(_mundo(Vector2(19, 120), Y + 0.05))
	await _esperar(1.0)
	await _foto("isla")
	var antes := get_tree().get_nodes_in_group(&"monedas").size()
	for v in isla.vasijas:
		v.recibir_golpe(Golpe.new(v.global_position + Vector3(0, 0, 2), 1.0, 1))
	await _esperar(0.3)
	var rotas := isla.vasijas.filter(func(v: Destructible) -> bool: return v.esta_roto()).size()
	var monedas := get_tree().get_nodes_in_group(&"monedas").size() - antes
	_comprobar(isla.vasijas.size() == 7 and rotas == 7 and monedas == 21, "t5_isla: las siete vasijas se rompen y sueltan 21 monedas (CA3)",
			"%d vasijas, %d rotas, %d monedas" % [isla.vasijas.size(), rotas, monedas])
	var oro := EstadoJuego.oro
	await _esperar(1.0)
	for p: Vector2 in MapaDescenso.ARCANO_VASIJAS:
		await _ir_a(_mundo(p), 0.3, 4.0)
	_comprobar(EstadoJuego.oro > oro, "t5_isla: las monedas se recogen (CA3)", "%d -> %d" % [oro, EstadoJuego.oro])
	var m := isla.objeto_pendiente
	_comprobar(m.name == &"ObjetoPendiente" and m.global_position.distance_to(_mundo(Vector2(15, 120), Y + 0.7)) < 0.05,
			"t5_isla: el altar tiene su marcador «ObjetoPendiente» encima (CA6)")
	var usables := get_tree().get_nodes_in_group(&"interactuables").filter(func(n: Node) -> bool: return isla.is_ancestor_of(n))
	var luz_cerca := isla.luz.global_position.distance_to(m.global_position) < 2.0
	_comprobar(usables.is_empty() and m.get_child_count() == 0 and not luz_cerca, "t5_isla: el altar no se usa ni brilla (CA6)")


## Con los enemigos del campo de los troncos en el terraplén: ninguno sigue al caballero por el puente (§3: desde la isla
## no se pelea, y quitarse la túnica desde el terraplén lo tiraría a la hondonada).
func _nadie_le_sigue() -> void:
	_colocar(_mundo(Vector2(27, 120), Y + 0.05))
	await _esperar(0.3)
	var e := (load(TramoRuinasCombates.ESQUELETO) as PackedScene).instantiate() as Esqueleto
	e.sigilo = false
	e.rearmarse = false
	e.reinicio_memorial = false
	e.suelta_esperanza = false
	e.position = _mundo(Vector2(32.5, 120), Y + 0.02)
	e.rotation.y = -PI * 0.5
	e.vista = 12.0
	e.correa = 20.0
	nivel.get_parent().add_child(e)
	e.objetivo = jugador
	await _esperar(4.0)
	var x := e.global_position.x - _d().x
	_comprobar(e.zona == &"t5_troncos" and x > 29.9 and e.global_position.y > Y - 0.2,
			"t5_isla: un esqueleto del terraplén no sigue al caballero por el puente", "zona %s, x %.2f, y %.2f" % [e.zona, x, e.global_position.y])
	e.queue_free()
	await get_tree().physics_frame


## Cruzar de vuelta y quitársela contra la boca, ya en el terraplén: el tapón vuelve sin dejarlo dentro.
func _quitarsela_en_la_boca() -> void:
	_colocar(_mundo(Vector2(27, 120), Y + 0.05))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(30.6, 120)), 0.15, 5.0)
	_colocar(_mundo(Vector2(30.2, 120), Y + 0.02))
	await _esperar(0.3)
	await _pulsar(&"atuendo_sig")
	await _esperar(1.5)
	var quitada := jugador.equipo.vestimenta != Equipo.TUNICA
	_comprobar(quitada and isla.puente.progreso == 0.0 and isla.tapon.process_mode != Node.PROCESS_MODE_DISABLED,
			"t5_isla: en el terraplén, junto a la boca, se puede quitar la túnica (CA4)", "en %s" % _local())
	await _empujar(Vector2.RIGHT, 0.8)
	_comprobar(_local().x > 31.0 and jugador.global_position.y > Y - 0.2, "t5_isla: y no queda empotrado en el tapón (CA4)",
			"en %s, y %.2f" % [_local(), jugador.global_position.y])


func _arboles_y_recarga() -> void:
	var malos: Array[String] = []
	for p: Vector2 in nivel.descenso.copas:
		if MapaDescenso.distancia_arcana(p) < MapaDescenso.ARCANO_MARGEN_ARBOL or nivel.descenso.tapa_lo_pisable(p):
			malos.append(str(p.snappedf(0.1)))
	_comprobar(malos.is_empty(), "t5_isla: sin árboles debajo ni delante (CA8)", ", ".join(malos.slice(0, 6)))
	var tapan := 0
	for x in range(12, 23):
		for z in range(127, 134):
			if nivel.descenso.tapa_lo_pisable(Vector2(x, z)):
				tapan += 1
	_comprobar(tapan > 0, "t5_isla: (control) los árboles que taparían la isla desde el sur se descartan (CA8)")
	await _pulsar(&"atuendo_sig")
	await _esperar(1.5)
	var otra := ArcanoIsla.new()
	nivel.descenso.add_child(otra)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_comprobar(otra.puente.progreso == 1.0 and otra.puente.con_colision, "t5_isla: al recargar con la túnica puesta, la isla ya está formada")
	otra.queue_free()
	await get_tree().physics_frame


## Tarea error-cambio-equipo: con la vista de la cámara del mago activa y aún sin revelar (así llega «Avanzar»), ponerse la
## túnica aquí, con el tramo 3 dormido, no se lleva la cámara; y reaparecer suelta cualquier encuadre.
func _camara_no_se_cuelga() -> void:
	_colocar(_mundo(Vector2(33, 120), Y + 0.05))
	jugador.equipar_atuendo(&"caballero")
	await _esperar(3.0)
	nivel.camara.arcano.activar()
	EstadoJuego.vista_arcana_vista = false
	_comprobar(nivel.camara.process_mode == Node.PROCESS_MODE_DISABLED, "t5_isla: (control) desde aquí el tramo 3 está dormido")
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(0.5)
	var pronto := jugador.camara.peso_enfoque
	await _esperar(3.5)
	var tarde := jugador.camara.peso_enfoque
	_comprobar(EstadoJuego.vista_arcana_vista and pronto == 0.0 and tarde == 0.0,
			"t5_isla: la primera túnica lejos de la cámara del mago no mueve la cámara", "peso %.2f y %.2f" % [pronto, tarde])
	jugador.camara.enfocar(_mundo(Vector2(33, 20)), 0.1, 0.35)
	await _esperar(0.5)
	_comprobar(jugador.camara.enfocando(), "t5_isla: (control) hay un encuadre puesto antes de reaparecer")
	await jugador._reaparecer(false)
	await _esperar(1.5)
	var c := jugador.camara
	var foco := c.global_position - c.global_basis.z * c.distancia
	var lejos := Vector2(foco.x, foco.z).distance_to(Vector2(jugador.global_position.x, jugador.global_position.z))
	_comprobar(c.peso_enfoque == 0.0 and lejos < 3.0, "t5_isla: al reaparecer la cámara vuelve al caballero",
			"peso %.2f, foco a %.1f m" % [c.peso_enfoque, lejos])
