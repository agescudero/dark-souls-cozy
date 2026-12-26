extends "res://pruebas/piloto/piloto.gd"
## El vigía del cuerno (tarea t5-tabas-vigia, beat ⑤). Rama 1: corriendo se le alcanza, tres tajos y muere sin sonar; los
## dormidos siguen dormidos. Rama 2: trotando no se llega (y un golpe solo le hace tropezar): suena el cuerno, los tres se
## alzan a la vez y acuden. Además: la silueta de los dormidos con la túnica, el reinicio (también a media carrera y a medio
## alzar) y el reposo de los enemigos lejanos. Con --capturas, fotos con y sin túnica y del alzado.

const SALIDA := Vector2(47, 150.4)  ## en el corrillo, a un paso del trigger

var nivel: NivelTutorial
var enc: EncuentrosDescenso
var _toques := 0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(SALIDA)


func limite_s() -> float:
	return 300.0


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) + 0.02, w.y)


func _plano(a: Vector3, b: Vector3) -> float:
	return ((a - b) * Vector3(1, 0, 1)).length()


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	enc = nivel.descenso.encuentros
	jugador.equipo.obtener(Equipo.TUNICA)  # el tutorial empieza solo con la coraza; aquí se llega ya con las dos cosas
	jugador.equipo.obtener(Equipo.BASTON)
	enc.cuerno.cuerno_tocado.connect(func() -> void: _toques += 1)
	await _esperar(0.6)
	_al_empezar()
	await _siluetas()
	await _foto_del_cuerno()
	await _rama_alcanzado()
	await _rama_tarde()
	await _reinicio_a_medias()
	await _lejanos()
	_terminar()


func _al_empezar() -> void:
	var v := enc.vigia
	_comprobar(v.esta_desprevenido() and v.zona == &"t5_barranquera" and not v.con_escudo and sorteo_de_escena[v],
			"t5_vigia: el vigía vigila desprevenido, sin escudo y con sorteo de esperanza")
	var bien := enc.dormidos.size() == 3
	for e: Esqueleto in enc.dormidos:
		bien = bien and e.esta_dormido() and e.delatable and e.zona == &"t5_barranquera" and sorteo_de_escena[e]
	_comprobar(bien, "t5_vigia: tres dormidos en la barranquera, delatables y con sorteo de esperanza")


func _reiniciar() -> void:
	_mover(Vector3.ZERO)
	Input.action_release(&"rodar")
	_colocar(_mundo(SALIDA))
	jugador.vida = jugador.vida_max()
	ReinicioMundo.ejecutar(get_tree())
	_toques = 0
	await _esperar(1.0)


func _todo_en_su_sitio(que: String) -> void:
	var v := enc.vigia
	var bien := v.esta_vivo() and v.vida == 3 and v.esta_desprevenido() and enc.carrera.fase == Vigia.Fase.GUARDIA \
			and not enc.cuerno.sonado and _plano(v.global_position, _mundo(MapaDescenso.VIGIA)) < 0.3
	for i in 3:
		var e := enc.dormidos[i]
		bien = bien and e.esta_dormido() and not e.esta_alzandose() and _plano(e.global_position, _mundo(MapaDescenso.DORMIDOS[i])) < 0.3
	_comprobar(bien, "t5_vigia: " + que, "fase %s, vida %d, dormidos %s" % [Vigia.Fase.keys()[enc.carrera.fase], v.vida,
			enc.dormidos.map(func(e: Esqueleto) -> bool: return e.esta_dormido())])


# --- La túnica ----------------------------------------------------------------------------------

func _marca(e: Enemigo) -> MarcaDelatora:
	for n: Node in e.get_children():
		if n is MarcaDelatora:
			return n as MarcaDelatora
	return null


func _marcas() -> Array:
	return enc.dormidos.map(func(e: Esqueleto) -> bool: return _marca(e) != null and _marca(e).visible)


func _siluetas() -> void:
	await _esperar(0.8)
	_comprobar(_marcas() == [false, false, false], "t5_vigia: sin túnica no se ve ningún dormido", str(_marcas()))
	await _foto("sin_tunica")
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(1.2)
	_comprobar(_marcas() == [true, false, false], "t5_vigia: con la túnica, desde la boca se ve el que está a 12 m o menos (11 m) y no los de más lejos",
			str(_marcas()))
	await _foto("con_tunica")
	_colocar(_mundo(Vector2(47, 143)))
	await _esperar(1.0)
	_comprobar(_marcas() == [true, true, true], "t5_vigia: acercándose se ven los tres", str(_marcas()))
	await _foto("con_tunica_cerca")
	var ajenos := 0
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		if n is Esqueleto and not enc.dormidos.has(n as Esqueleto) and not nivel.descenso.zarzal.dormidos.has(n as Esqueleto) \
				and _marca(n as Enemigo) != null:
			ajenos += 1
	_comprobar(ajenos == 0, "t5_vigia: los demás enemigos del nivel no tienen silueta", str(ajenos))
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.0)
	_comprobar(_marcas() == [false, false, false], "t5_vigia: al quitarse la túnica desaparecen", str(_marcas()))
	await _reiniciar()


## Solo con --capturas: el cuerno y la antorcha de cerca, antes de que nadie se entere.
func _foto_del_cuerno() -> void:
	if _capturas == "":
		return
	_colocar(_mundo(Vector2(45.3, 133.4)))
	await _esperar(1.0)
	await _foto("cuerno_y_antorcha")
	await _reiniciar()


# --- Las dos ramas ------------------------------------------------------------------------------

## Cruza el trigger andando deprisa: el vigía tiene que arrancar.
func _cruzar_el_trigger() -> void:
	await _ir_a(_mundo(Vector2(47, 146.4)), 0.25, 3.0)


func _perseguir(corriendo: bool, alcance: float) -> void:
	if corriendo:
		Input.action_press(&"rodar")
	var t := 0.0
	while t < 8.0 and not enc.cuerno.sonado and _plano(jugador.global_position, enc.vigia.global_position) > alcance:
		var d := (enc.vigia.global_position - jugador.global_position) * Vector3(1, 0, 1)
		_mover(d.normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)
	Input.action_release(&"rodar")


func _rama_alcanzado() -> void:
	await _cruzar_el_trigger()
	_comprobar(enc.carrera.manda() and not enc.vigia.esta_desprevenido(), "t5_vigia: al cruzar la boca de la barranquera echa a correr")
	var golpes := 0
	var tropieza := false
	var t := 0.0
	while enc.vigia.estado != Enemigo.Estado.MUERTO and not enc.cuerno.sonado and t < 10.0:
		await _perseguir(true, 1.1)
		var vida := enc.vigia.vida
		await _atacar_hacia(enc.vigia.global_position, 1)
		if enc.vigia.vida < vida:
			golpes += 1
			tropieza = tropieza or enc.vigia.estado == Enemigo.Estado.HERIDO
		t += 0.6
	await _esperar(0.3)
	await _foto("vigia_alcanzado")
	_comprobar(enc.vigia.estado == Enemigo.Estado.MUERTO and _toques == 0, "t5_vigia: corriendo se le alcanza y muere sin tocar el cuerno",
			"vida %d, golpes %d, toques %d, fase %s" % [enc.vigia.vida, golpes, _toques, Vigia.Fase.keys()[enc.carrera.fase]])
	_comprobar(tropieza, "t5_vigia: al herirle tropieza")
	await _esperar(2.0)
	_comprobar(enc.dormidos.all(func(e: Esqueleto) -> bool: return e.esta_dormido()), "t5_vigia: sin cuerno, los tres siguen dormidos")
	await _reiniciar()
	_todo_en_su_sitio("el reinicio devuelve al vigía muerto a su puesto")


func _rama_tarde() -> void:
	await _cruzar_el_trigger()
	await _esperar(0.6)
	var v := enc.vigia
	# Un solo golpe (sin moverse de donde está el caballero: se le da desde el guion): tropieza y sigue.
	var g := Golpe.new(jugador.global_position, 1.0, 1)
	g.atacante = jugador
	v.recibir_golpe(g)
	_comprobar(v.vida == 2 and v.estado == Enemigo.Estado.HERIDO, "t5_vigia: un golpe le quita 1 y tropieza", "vida %d" % v.vida)
	await _esperar(1.0)
	_comprobar(enc.carrera.fase == Vigia.Fase.CORRIENDO and Vector2(v.velocity.x, v.velocity.z).length() > 2.0,
			"t5_vigia: después sigue corriendo al cuerno", "fase %s, a %.1f m/s" % [Vigia.Fase.keys()[enc.carrera.fase],
			Vector2(v.velocity.x, v.velocity.z).length()])
	var t := 0.0
	while enc.carrera.fase != Vigia.Fase.TOCANDO and t < 8.0:
		await _esperar(0.05)
		t += 0.05
	await _esperar(0.3)
	_comprobar(v.anim.accion == Vigia.CLIP_TOCAR and enc.carrera.armas.dejadas and enc.carrera.en_la_mano.visible \
			and not enc.cuerno.pieza.visible, "t5_vigia: toca con el cuerno en la mano y las armas en el suelo", str(v.anim.accion))
	_comprobar(enc.carrera.en_la_mano.find_children("*", "MeshInstance3D", true, false).all(
			func(m: MeshInstance3D) -> bool: return m.is_visible_in_tree()), "t5_vigia: el cuerno se ve en su mano")
	await _foto("tocando")
	g = Golpe.new(jugador.global_position, 1.0, 1)
	g.atacante = jugador
	v.recibir_golpe(g)
	await _esperar(0.7)
	_comprobar(_toques == 0, "t5_vigia: un golpe mientras toca le corta el toque", str(_toques))
	_comprobar(_toques == 1 or not enc.carrera.en_la_mano.visible or v.anim.accion == Vigia.CLIP_TOCAR,
			"t5_vigia: cortado, el cuerno no se le queda en la mano")
	while _toques == 0 and t < 12.0:
		await _esperar(0.05)
		t += 0.05
	_comprobar(_toques == 1, "t5_vigia: llegando tarde, suena el cuerno una vez", str(_toques))
	await _esperar(0.7)
	_comprobar(not enc.carrera.armas.dejadas and not enc.carrera.en_la_mano.visible and enc.cuerno.pieza.visible,
			"t5_vigia: después recupera las armas y cuelga el cuerno")
	_comprobar(enc.dormidos.all(func(e: Esqueleto) -> bool: return e.esta_alzandose()), "t5_vigia: los tres se alzan a la vez")
	_colocar(_mundo(Vector2(45.7, 132.6)))
	var cerca := {}
	for i in 60:
		jugador.vida = jugador.vida_max()
		for e: Esqueleto in enc.dormidos:
			if _plano(e.global_position, jugador.global_position) < 2.6:
				cerca[e] = true
		await _esperar(0.1)
		if i == 30:
			await _foto("rodeado")
	_comprobar(cerca.size() == 3, "t5_vigia: los tres alzados acuden al caballero", "%d de 3; a %s m" % [cerca.size(),
			enc.dormidos.map(func(e: Esqueleto) -> float: return snappedf(_plano(e.global_position, jugador.global_position), 0.1))])
	_comprobar(enc.carrera.fase == Vigia.Fase.HECHO and not enc.carrera.manda(), "t5_vigia: tras tocar, el vigía pelea como los demás")
	await _reiniciar()
	_todo_en_su_sitio("el reinicio repone el cuerno y devuelve a dormir a los alzados")


## La carrera justa: trotando, el cuerno suena antes de que se le alcance.
func _reinicio_a_medias() -> void:
	await _cruzar_el_trigger()
	await _perseguir(false, 1.1)
	_comprobar(_toques == 1, "t5_vigia: trotando no se le alcanza a tiempo", "toques %d, a %.2f m" % [_toques,
			_plano(jugador.global_position, enc.vigia.global_position)])
	await _esperar(0.4)  # a medio alzar
	await _reiniciar()
	await _esperar(1.6)
	_todo_en_su_sitio("reiniciar con los tres a medio alzar no deja a nadie en pie")
	await _cruzar_el_trigger()
	await _esperar(1.2)
	await _reiniciar()
	_todo_en_su_sitio("reiniciar con el vigía a media carrera lo devuelve a su puesto")


# --- Lejanos ------------------------------------------------------------------------------------

func _lejanos() -> void:
	var todos := enc.enemigos
	_colocar(_mundo(Vector2(10, 180)))
	await _esperar(0.5)
	_comprobar(todos.size() == 6 and todos.all(func(e: Enemigo) -> bool: return not e.is_physics_processing()),
			"t5_vigia: a más de 40 m, los seis sin proceso",
			str(todos.map(func(e: Enemigo) -> bool: return e.is_physics_processing())))
	_colocar(_mundo(SALIDA))
	await _esperar(0.5)
	_comprobar(todos.all(func(e: Enemigo) -> bool: return e.is_physics_processing() and e.ritmo != ReglasActivacion.Ritmo.QUIETO),
			"t5_vigia: al acercarse vuelven")
