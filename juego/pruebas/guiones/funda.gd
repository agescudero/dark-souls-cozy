extends "res://pruebas/piloto/piloto.gd"
## Guardar las armas a la espalda (tarea guardar-armas), en la demo:
##   - CA4: al entrar andando en la aldea (zona poblada) se guardan solas, con la transición; al salir no se sacan;
##     aparecer dentro de una zona poblada (colocar, reaparecer) las guarda al instante;
##   - CA6: guardadas, solo se ven las copias de la espalda; fuera, solo las de la mano; con la túnica, el bastón;
##   - CA2: guardadas, atacar junto a un aldeano solo las saca (no le quita vida, no gasta maná ni lanza la bola);
##     la siguiente pulsación ataca;
##   - CA1: cruceta abajo y ↓ (eventos reales) las guardan y las sacan;
##   - CA3: defender las saca y, si sigue pulsado, alza la guardia; fijar fija y las saca;
##   - CA5: en el aire abajo no hace nada y atacar no saca; la voltereta corta la transición; un golpe no las saca.

const PASILLO := Vector3(-1.5, 0, -15.0)  ## entre las ruinas y la aldea (no es de ninguna zona)
const EN_ALDEA := Vector3(-1.5, 0, -18.4)


func inicio() -> Vector3:
	return PASILLO


func _guardadas() -> bool:
	return jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS


func _fuera() -> bool:
	return jugador.funda.estado.estado == EstadoFunda.Estado.FUERA


func _se_ven(mallas: Array) -> bool:
	if mallas.is_empty():
		return false
	for mi: MeshInstance3D in mallas:
		if not mi.is_visible_in_tree():
			return false
	return true


func _no_se_ven(mallas: Array) -> bool:
	for mi: MeshInstance3D in mallas:
		if mi.is_visible_in_tree():
			return false
	return true


func _en_mano() -> bool:
	var ap := jugador.apariencia
	return _se_ven(ap.mallas(Equipo.ESPADA)) and _se_ven(ap.mallas(Equipo.ESCUDO)) \
			and _no_se_ven(ap.mallas_espalda(Equipo.ESPADA)) and _no_se_ven(ap.mallas_espalda(Equipo.ESCUDO))


func _a_la_espalda() -> bool:
	var ap := jugador.apariencia
	return _se_ven(ap.mallas_espalda(Equipo.ESPADA)) and _se_ven(ap.mallas_espalda(Equipo.ESCUDO)) \
			and _no_se_ven(ap.mallas(Equipo.ESPADA)) and _no_se_ven(ap.mallas(Equipo.ESCUDO))


func _estado() -> String:
	return EstadoFunda.Estado.keys()[jugador.funda.estado.estado]


func _esperar_transicion() -> void:
	await _esperar(EstadoFunda.segundos(EstadoFunda.DURACION_GUARDAR) + 0.1)


func guion() -> void:
	Controles.forzado = true
	Sonidos.reproducido.connect(_al_sonar)
	var aldeanos := get_parent().get_node(^"Aldeanos")
	var a := aldeanos.get_node(^"Granjero19") as Aldeano
	a.perfil = null  # sin oficios: que no se mueva del sitio
	a.radio_paseo = 0.01
	a._destino = a.global_position
	await _esperar(0.3)
	# --- CA4 / CA6: fuera de la aldea, en la mano; al entrar, se guardan solas -------------------------------------
	_comprobar(_fuera() and _en_mano(), "funda: en el pasillo, las armas van en la mano (solo se ven esas)", _estado())
	var vistos := {}
	var vel_guardando := [0.0, -1.0]  ## velocidad máxima guardando; peso de la marcha libre a 0,1 s de empezar
	var vigilar := func() -> void:
		for i in 240:
			await get_tree().physics_frame
			vistos[jugador.funda.estado.estado] = true
			if jugador.funda.estado.estado == EstadoFunda.Estado.GUARDANDO:
				vel_guardando[0] = maxf(vel_guardando[0], Vector2(jugador.velocity.x, jugador.velocity.z).length())
				if vel_guardando[1] < 0.0 and jugador.funda.estado.t >= 0.1:
					vel_guardando[1] = jugador.anim.peso_libre()
	vigilar.call()
	await _ir_a(EN_ALDEA, 0.2, 4.0)
	await _esperar_transicion()
	await _foto("guardadas")
	_comprobar(_guardadas() and _a_la_espalda(), "funda: al entrar andando en la aldea se guardan solas a la espalda",
			_estado())
	_comprobar(vistos.has(EstadoFunda.Estado.GUARDANDO), "funda: entrando andando, se guardan con la transición")
	_comprobar(vel_guardando[0] > 1.0, "funda: se puede andar mientras se guardan (solo cambian los brazos)",
			"%.2f m/s" % vel_guardando[0])
	_comprobar(jugador.anim.peso_libre() > 0.99, "funda: guardadas, la marcha es la de los brazos sueltos",
			"%.2f" % jugador.anim.peso_libre())
	_comprobar(vel_guardando[1] > 0.15 and vel_guardando[1] < 0.85,
			"funda: el paso de la marcha armada a la libre dura unos 0,2 s (a 0,1 s va por la mitad)",
			"%.2f" % vel_guardando[1])
	# --- CA2: atacar junto a un aldeano solo las saca -----------------------------------------------------------
	await _ir_a(a.global_position + Vector3(0, 0, 0.9), 0.2, 3.0)
	await _esperar(0.3)
	var vida := a.vida
	await _atacar_hacia(a.global_position, 1)
	_comprobar(not _guardadas(), "funda: guardadas, atacar las saca", _estado())
	_comprobar(jugador.estado != Jugador.Estado.ATAQUE and a.vida == vida and not a.hostil,
			"funda: la pulsación que saca no ataca (el aldeano no pierde vida)",
			"estado %s, vida %d → %d" % [Jugador.Estado.keys()[jugador.estado], vida, a.vida])
	await _esperar(0.3)
	_comprobar(_fuera() and _en_mano(), "funda: tras sacarlas, en la mano", _estado())
	_comprobar(not _guardadas(), "funda: dentro de la aldea, sacadas, no se vuelven a guardar solas")
	# (no se le pega aquí: el golpe lo prueba el guion «aldea», que ya saca las armas antes de atacar)
	# --- CA1: cruceta abajo y ↓, con los eventos reales ------------------------------------------------------------
	await _ir_a(EN_ALDEA, 0.2, 3.0)
	_restaurar_eventos(&"guardar_armas")
	var boton := InputEventJoypadButton.new()
	boton.button_index = JOY_BUTTON_DPAD_DOWN
	await _evento_real(boton)
	await get_tree().physics_frame
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.GUARDANDO,
			"funda: cruceta abajo empieza a guardarlas", _estado())
	_comprobar(jugador.anim.brazos == &"guardar", "funda: al guardarlas, los brazos hacen el clip «guardar»",
			String(jugador.anim.brazos))
	await _esperar_transicion()
	_comprobar(_guardadas() and _a_la_espalda(), "funda: …y quedan a la espalda", _estado())
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_DOWN
	await _evento_real(tecla)
	await get_tree().physics_frame
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.SACANDO, "funda: ↓ en el teclado las saca", _estado())
	_comprobar(jugador.anim.brazos == &"sacar" and jugador.anim.peso_brazos() > 0.0,
			"funda: al sacarlas, los brazos hacen el clip «sacar»", String(jugador.anim.brazos))
	await _esperar_transicion()
	_comprobar(_fuera() and _en_mano(), "funda: …y quedan en la mano", _estado())
	await _esperar(0.3)
	_comprobar(jugador.anim.peso_libre() < 0.01, "funda: con las armas fuera, la marcha armada",
			"%.2f" % jugador.anim.peso_libre())
	# --- CA3: defender saca y, si sigue pulsado, alza la guardia -----------------------------------------------
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	Input.action_press(&"defender")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.SACANDO and not jugador.guardia_alta,
			"funda: guardadas, defender las saca sin alzar aún la guardia", _estado())
	await _esperar_transicion()
	_comprobar(_fuera() and jugador.guardia_alta, "funda: …y, con el botón pulsado, al terminar alza la guardia",
			"%s, guardia %s" % [_estado(), jugador.guardia_alta])
	await _foto("guardia")
	Input.action_release(&"defender")
	await _esperar(0.2)
	# Con la guardia alzada no se guardan
	Input.action_press(&"defender")
	await _esperar(0.2)
	await _pulsar(&"guardar_armas")
	_comprobar(_fuera(), "funda: con la guardia alzada, abajo no las guarda", _estado())
	Input.action_release(&"defender")
	await _esperar(0.4)  # el escudo tarda 0,25 s en bajar (tarea parry-esqueleto) y con él en alto no se guardan
	# --- CA3: fijar fija y las saca --------------------------------------------------------------------------
	var e := get_parent().get_node(^"Esqueleto") as Enemigo
	e.process_mode = Node.PROCESS_MODE_DISABLED
	e.global_position = jugador.global_position + Vector3(0, 0, -2.5)
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	await _pulsar(&"fijar")
	_comprobar(jugador.fijado == e, "funda: guardadas, fijar sigue fijando")
	_comprobar(jugador.funda.estado.estado == EstadoFunda.Estado.SACANDO, "funda: …y las saca", _estado())
	await _esperar_transicion()
	await _pulsar(&"fijar")
	_apartar(e)
	await _esperar(0.2)
	# --- CA5: en el aire, nada; la voltereta corta; un golpe no las saca --------------------------------------
	await _pulsar(&"saltar")
	await _esperar(0.12)
	await _pulsar(&"guardar_armas")
	_comprobar(_fuera(), "funda: en el aire, abajo no hace nada", _estado())
	await _esperar(1.0)
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	Input.action_press(&"saltar")
	await _esperar(0.25)
	await _pulsar(&"atacar")
	Input.action_release(&"saltar")
	_comprobar(_guardadas() and jugador.estado != Jugador.Estado.CAIDA,
			"funda: guardadas, atacar en el aire no las saca ni ataca", _estado())
	await _esperar(1.2)
	_comprobar(_guardadas(), "funda: …ni al aterrizar", _estado())
	await _pulsar(&"guardar_armas")  # empieza a sacarlas…
	await _rodar_hacia(Vector3(1, 0, 0))  # …y la voltereta lo corta antes del fotograma de cambio
	_comprobar(_guardadas() and _a_la_espalda(), "funda: la voltereta antes del cambio deja las armas donde estaban",
			_estado())
	jugador.recibir_golpe(Golpe.new(jugador.global_position + Vector3(0, 0, 1), 1.0, 1))
	await _esperar(1.0)
	_comprobar(_guardadas() and _a_la_espalda(), "funda: un golpe recibido con las armas guardadas no las saca",
			_estado())
	# --- CA6: cambiar de equipo con las armas guardadas -----------------------------------------------------
	await _esperar(1.0)
	var ap := jugador.apariencia
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)
	_comprobar(_guardadas() and _se_ven(ap.mallas_espalda(Equipo.ESCUDO)) and _no_se_ven(ap.mallas_espalda(Equipo.ESPADA)),
			"funda: quitarse la espada con las armas guardadas deja el escudo a la espalda", _estado())
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	_comprobar(_guardadas() and _a_la_espalda(), "funda: lo que se pone con las armas guardadas va a la espalda",
			_estado())
	# --- CA6 / CA2: túnica y bastón -------------------------------------------------------------------------
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)  # se quita la espada y el escudo (son de la coraza)
	_comprobar(_fuera(), "funda: la túnica quita espada y escudo: sin nada que guardar, la funda queda fuera", _estado())
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	_comprobar(_se_ven(ap.mallas(Equipo.BASTON)), "funda: …y el bastón que se pone va a la mano")
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	var fundas := jugador.modelo.find_child("fundas", true, false) as Node3D
	_comprobar(_guardadas() and _se_ven(ap.mallas_espalda(Equipo.BASTON)) and _no_se_ven(ap.mallas(Equipo.BASTON))
			and _no_se_ven(ap.mallas_espalda(Equipo.ESPADA)) and fundas.position.z < -0.1,
			"funda: con la túnica, el bastón va a la espalda (más atrás, por la capa granate)", _estado())
	await _foto("baston")
	var mana := jugador.mana
	var bolas := _bolas()
	await _atacar_hacia(jugador.global_position + Vector3(0, 0, -2), 1)
	_comprobar(jugador.mana == mana and jugador.estado != Jugador.Estado.LANZAR and _bolas() == bolas,
			"funda: con el bastón guardado, atacar lo saca sin lanzar ni gastar maná",
			"maná %d → %d, estado %s" % [mana, jugador.mana, Jugador.Estado.keys()[jugador.estado]])
	await _esperar_transicion()
	_comprobar(_fuera() and _se_ven(ap.mallas(Equipo.BASTON)), "funda: …y queda en la mano", _estado())
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	_comprobar(fundas.position == Vector3.ZERO, "funda: con la coraza, las armas guardadas vuelven a su sitio")
	# --- CA4: al salir no se sacan solas; aparecer dentro las guarda al instante -----------------------------------
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	_comprobar(_guardadas(), "funda: (preparación) guardadas en la aldea", _estado())
	await _ir_a(PASILLO, 0.2, 4.0)
	await _esperar(0.5)
	_comprobar(_guardadas(), "funda: al salir de la aldea no se sacan solas", _estado())
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	_comprobar(_fuera(), "funda: (preparación) fuera, en el pasillo", _estado())
	vistos.clear()
	vigilar.call()
	_colocar(Vector3(8.6, 0, 6.0))  # en la sala del trono
	await _esperar(0.3)
	_comprobar(_guardadas() and _a_la_espalda(), "funda: aparecer en la sala del trono las guarda", _estado())
	_comprobar(not vistos.has(EstadoFunda.Estado.GUARDANDO), "funda: …al instante, sin transición")
	# Reaparecer (en el punto de reaparición más cercano al último sitio seguro, que es donde está)
	_colocar(Vector3(0, 0, 3))  # en las ruinas
	await _esperar(0.3)
	await _pulsar(&"guardar_armas")
	await _esperar_transicion()
	await jugador._reaparecer(false)
	await _esperar(0.2)
	_comprobar(_fuera() and _en_mano(), "funda: reaparecer fuera de una zona poblada las deja en la mano", _estado())
	_colocar(EN_ALDEA)
	await _sacar_armas()
	await jugador._reaparecer(false)
	await _esperar(0.2)
	_comprobar(_guardadas() and _a_la_espalda(), "funda: reaparecer en la aldea las guarda al instante", _estado())
	# Sin nada equipado, abajo no hace nada
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	_comprobar(_fuera(), "funda: quitárselo todo deja la funda fuera", _estado())
	await _pulsar(&"guardar_armas")
	_comprobar(_fuera(), "funda: sin nada equipado, abajo no hace nada", _estado())
	# --- CA10: sonidos ------------------------------------------------------------------------------------------
	Sonidos.reproducido.disconnect(_al_sonar)
	_comprobar(_sonados.get(&"guardar_armas", 0) > 0 and _sonados.get(&"sacar_armas", 0) > 0,
			"funda: suenan «guardar_armas» y «sacar_armas»", str(_sonados))
	_terminar()


func _bolas() -> int:
	var n := 0
	for c: Node in get_tree().root.find_children("*", "", true, false):
		if c is BolaFuego:
			n += 1
	return n


## Pulsa un evento real (botón de mando o tecla) y lo mantiene un paso de física: una pulsación más corta que un
## paso no la ve quien lee los botones en _physics_process (como con un jugador de verdad, imposible de hacer).
func _evento_real(e: InputEvent) -> void:
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var suelta := e.duplicate() as InputEvent
	suelta.pressed = false
	Input.parse_input_event(suelta)
	await get_tree().physics_frame


var _sonados := {}  ## evento → veces que ha sonado (solo los de la funda)


func _al_sonar(evento: StringName) -> void:
	if evento in [&"guardar_armas", &"sacar_armas"]:
		_sonados[evento] = _sonados.get(evento, 0) + 1
