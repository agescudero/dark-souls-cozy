extends "res://pruebas/piloto/piloto.gd"
## Pasos (tarea pasos): los pasos suenan con los pies de la animación, no por distancia.
##   - CA1: andando, trotando y esprintando, tantas pisadas como apoyos se ven en las piernas del modelo (± 1), y cada
##     pisada suena; con las armas en la mano y guardadas.
##   - CA2: en cada pisada, la pierna está en pose de apoyo (≥ 80 % de su máxima apertura en la marcha).
##   - CA3: con fijado, de lado 4 pisadas por ciclo (2 fuertes y 2 suaves); hacia atrás, 2 fuertes.
##   - CA4: ningún paso rodando, atacando, en la estocada en carrera, en el aire, girando en el sitio ni muerto.
##   - CA5: piedra en la sala del trono y en las ruinas, tierra en la aldea.
##   - CA6: caer de un salto suena una vez; una caída de < 0,2 s o reaparecer, no; sin pisadas 0,15 s después.
## Las marchas, en el pasillo central de la sala del trono (16 m rectos), sin la corte ni la realeza.

const ADELANTE := Vector3(0, 0, -1)
const SALIDA := Vector3(8.6, 0, 15.0)
const UMBRAL_POSE := 0.8  ## de la apertura máxima de la pierna en la marcha medida

var _pierna: Node3D
var _pisadas: Array[Array] = []  ## [fuerte, apertura de la pierna] de cada pisada mientras se mide
var _midiendo := false
var _base := 0  ## pasos sonados al empezar a contar un caso de silencio (CA4; el caso puede moverlo)


func inicio() -> Vector3:
	return SALIDA


func guion() -> void:
	Controles.forzado = true
	for n: Node in get_tree().get_nodes_in_group(&"deambulantes"):
		var c := n as CharacterBody3D
		c.process_mode = Node.PROCESS_MODE_DISABLED
		c.visible = false
		c.collision_layer = 0
	for n: NodePath in [^"Esqueleto2", ^"Esqueleto3", ^"Arquero"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	_pierna = jugador.modelo.find_child("pierna_R", true, false) as Node3D
	_comprobar(_pierna != null, "pasos: el modelo tiene la pierna_R")
	jugador.anim.pisada.connect(_al_pisar)
	await _esperar(0.3)
	await _marchas()
	await _lateral()
	await _silencios()
	await _suelos()
	await _aterrizajes()
	_terminar()


func _al_pisar(fuerte: bool) -> void:
	if _midiendo:
		_pisadas.append([fuerte, _apertura()])


## Cuánto adelanta o atrasa el pie la pierna derecha (componente hacia delante de la pierna, 0 = vertical). Es máxima
## en las poses de apoyo (piernas abiertas) y casi 0 a mitad de zancada.
func _apertura() -> float:
	return absf((_pierna.transform.basis * Vector3.DOWN).z)


func _pasos_sonados() -> int:
	var n := 0
	for k: StringName in jugador.pasos.cuantos:
		n += int(jugador.pasos.cuantos[k])
	return n


func _desde_la_salida(armas: bool) -> void:
	Input.action_release(&"rodar")
	Input.action_release(&"defender")
	_mover(Vector3.ZERO)
	_colocar(SALIDA)
	jugador.velocity = Vector3.ZERO
	await _esperar(0.3)
	if armas:
		await _sacar_armas()  # la sala del trono es zona poblada: las armas se guardan solas
	await _esperar(0.3)


## Mide «s» segundos moviéndose según «mover» (Callable que pone el movimiento en cada paso). Devuelve
## [pisadas, apoyos vistos en la pierna, pasos sonados, apertura máxima, ciclos de marcha].
func _medir(s: float, mover: Callable) -> Array:
	var serie: Array[float] = []
	_pisadas.clear()
	var sonados := _pasos_sonados()
	var ciclos := 0.0
	var fase := jugador.anim.fase_marcha()
	_midiendo = true
	var t := 0.0
	while t < s:
		mover.call()
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		serie.append(_apertura())
		var f := jugador.anim.fase_marcha()
		ciclos += fposmod(f - fase, 1.0)
		fase = f
	_midiendo = false
	var maximo := 0.0
	for v in serie:
		maximo = maxf(maximo, v)
	# Apoyos vistos: veces que la apertura sube por encima del UMBRAL_POSE de su máximo.
	var apoyos := 0
	var arriba := serie[0] >= UMBRAL_POSE * maximo
	for v in serie:
		var ahora := v >= UMBRAL_POSE * maximo
		if ahora and not arriba:
			apoyos += 1
		arriba = ahora
	return [_pisadas.size(), apoyos, _pasos_sonados() - sonados, maximo, ciclos]


# --- CA1 y CA2 -----------------------------------------------------------------------------------------

func _marchas() -> void:
	for armas: bool in [true, false]:
		for marcha: String in ["andar", "trotar", "esprintar"]:
			await _desde_la_salida(armas)
			var fuerza := 0.35 if marcha == "andar" else 1.0
			if marcha == "esprintar":
				Input.action_press(&"rodar")
			_mover(ADELANTE * fuerza)
			await _esperar(0.8)  # que alcance la marcha
			var segundos := 2.5 if marcha == "esprintar" else 3.0
			var r := await _medir(segundos, func() -> void: _mover(ADELANTE * fuerza))
			var v := Vector2(jugador.velocity.x, jugador.velocity.z).length()
			Input.action_release(&"rodar")
			_mover(Vector3.ZERO)
			var que := "%s %s" % [marcha, "con armas" if armas else "con las armas guardadas"]
			var detalle := "%d pisadas, %d apoyos vistos, %d sonados, %.1f ciclos, %.2f m/s, marcha %.2f, %.1f por distancia" \
					% [r[0], r[1], r[2], r[4], v, jugador.anim.marcha, v * segundos / 0.62]
			print("  %s: %s" % [que, detalle])
			_comprobar(int(r[0]) >= 4 and absi(int(r[0]) - int(r[1])) <= 1,
					"pasos: %s, una pisada por cada apoyo de las piernas" % que, detalle)
			_comprobar(int(r[2]) == int(r[0]), "pasos: %s, cada pisada suena" % que, detalle)
			var peor := INF
			for p: Array in _pisadas:
				peor = minf(peor, float(p[1]) / float(r[3]))
			_comprobar(peor >= UMBRAL_POSE, "pasos: %s, cada pisada cae con la pierna en apoyo" % que,
					"la peor al %.0f %% de la apertura máxima" % (peor * 100.0))


# --- CA3 -------------------------------------------------------------------------------------------------

func _lateral() -> void:
	_colocar(Vector3(0, 0, 3))
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	e.ataca = false
	e.vista = 0.0  # no persigue: se queda en su puesto
	await _ir_a(e.global_position + Vector3(1.6, 0, -1.6))
	await _pulsar(&"fijar")
	await _esperar(0.4)
	_comprobar(jugador.fijado == e, "pasos: fija al esqueleto para ir de lado")
	var rodear := func() -> void:
		var r := jugador.global_position - e.global_position
		r.y = 0.0
		_mover(Vector3(-r.z, 0, r.x).normalized())
	rodear.call()
	await _esperar(0.5)
	var r := await _medir(2.0, rodear)
	var fuertes := 0
	for p: Array in _pisadas:
		fuertes += 1 if p[0] else 0
	var ciclos := float(r[4])
	var detalle := "%d pisadas (%d fuertes) en %.2f ciclos, de lado %s" % [r[0], fuertes, ciclos, jugador.anim.de_lado()]
	_comprobar(absf(fuertes - 2.0 * ciclos) <= 1.0 and absf((int(r[0]) - fuertes) - 2.0 * ciclos) <= 1.0,
			"pasos: de lado, 2 pisadas fuertes y 2 suaves por ciclo", detalle)
	var atras := func() -> void:
		var d := jugador.global_position - e.global_position
		d.y = 0.0
		_mover(d.normalized())
	atras.call()
	await _esperar(0.4)
	r = await _medir(1.2, atras)
	fuertes = 0
	for p: Array in _pisadas:
		fuertes += 1 if p[0] else 0
	ciclos = float(r[4])
	detalle = "%d pisadas (%d fuertes) en %.2f ciclos" % [r[0], fuertes, ciclos]
	_comprobar(fuertes == int(r[0]) and absf(fuertes - 2.0 * ciclos) <= 1.0,
			"pasos: hacia atrás, 2 pisadas fuertes por ciclo", detalle)
	_mover(Vector3.ZERO)
	await _pulsar(&"fijar")
	await _esperar(0.3)


# --- CA4 -------------------------------------------------------------------------------------------------

## Cada caso: [qué, acción (método con await) durante la cual se cuentan los pasos]. Se empieza desde la salida, con
## las armas en la mano.
func _silencios() -> void:
	var casos := [
		["rodando", _rodar_una],
		["atacando", _combo],
		["en la estocada en carrera", _estocada],
		["en el aire", _salto],
		["girando en el sitio", _girar],
		["muerto", _muerto],
	]
	for c: Array in casos:
		await _desde_la_salida(true)
		if c[0] == "en la estocada en carrera":
			Input.action_press(&"rodar")  # correr 0,8 s antes; se cuenta solo desde el ataque
			_mover(ADELANTE)
			await _esperar(0.8)
		elif c[0] == "en el aire":
			_mover(ADELANTE)
			await _esperar(0.5)
		_base = _pasos_sonados()
		await (c[1] as Callable).call()
		var n := _pasos_sonados() - _base
		Input.action_release(&"rodar")
		_mover(Vector3.ZERO)
		_comprobar(n == 0, "pasos: %s no suena ningún paso" % c[0], "%d" % n)
	var t := 0.0
	while (not jugador.esta_vivo() or jugador.estado != Jugador.Estado.LIBRE) and t < 5.0:  # que reaparezca
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


func _rodar_una() -> void:
	_mover(ADELANTE)
	await get_tree().physics_frame
	await _pulsar(&"rodar")
	var t := 0.0
	while t < 2.0 and (jugador.estado == Jugador.Estado.RODAR or t < 0.1):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


func _combo() -> void:
	for i in 3:
		await _pulsar(&"atacar")
		await _esperar(0.3)
	while jugador.estado == Jugador.Estado.ATAQUE:
		await get_tree().physics_frame


## Se cuenta desde que la estocada tapa la marcha: hasta entonces (el fotograma de la pulsación y el fundido de entrada,
## 0,07 s) las piernas siguen corriendo a la vista, y un paso ahí es correcto.
func _estocada() -> void:
	await _pulsar(&"atacar")
	_comprobar(jugador.estado == Jugador.Estado.ESTOCADA, "pasos: corriendo, atacar es la estocada",
			Jugador.Estado.keys()[jugador.estado])
	while jugador.estado == Jugador.Estado.ESTOCADA and smoothstep(0.0, 1.0, jugador.anim._mezcla) < 0.5:
		await get_tree().physics_frame
	_base = _pasos_sonados()
	while jugador.estado == Jugador.Estado.ESTOCADA:
		await get_tree().physics_frame


func _salto() -> void:
	Input.action_press(&"saltar")
	while jugador.is_on_floor():  # se cuenta desde que despega (antes aún anda)
		await get_tree().physics_frame
	_base = _pasos_sonados()
	while not jugador.is_on_floor():
		await get_tree().physics_frame
	Input.action_release(&"saltar")


func _girar() -> void:
	for d: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT]:
		await _mirar_a(jugador.global_position + d)


func _muerto() -> void:
	jugador.vida = 0
	jugador._morir()
	var t := 0.0
	while t < 2.0:
		_mover(ADELANTE)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


# --- CA5 -------------------------------------------------------------------------------------------------

func _suelo_al_andar(p: Vector3, dir: Vector3) -> StringName:
	_colocar(p)
	jugador.velocity = Vector3.ZERO
	await _esperar(0.3)
	var antes := _pasos_sonados()
	_mover(dir)
	await _esperar(1.2)
	_mover(Vector3.ZERO)
	await _esperar(0.3)
	return jugador.pasos.ultimo if _pasos_sonados() > antes else &"(ninguno)"


func _suelos() -> void:
	var s := await _suelo_al_andar(SALIDA, ADELANTE)
	_comprobar(s == &"piedra", "pasos: en la sala del trono suenan en piedra", s)
	s = await _suelo_al_andar(Vector3(0, 0, 3), Vector3.RIGHT)
	_comprobar(s == &"piedra", "pasos: en las ruinas suenan en piedra", s)
	s = await _suelo_al_andar(Vector3(0, 0, -19), ADELANTE)
	_comprobar(s == &"tierra", "pasos: en la aldea suenan en tierra", s)


# --- CA6 -------------------------------------------------------------------------------------------------

func _aterrizajes() -> void:
	# Salto entero en llano (en la zona de inicio, despejada): un aterrizaje, y ningún paso en los 0,15 s siguientes.
	_colocar(Vector3(0, 0, 13))
	await _esperar(0.4)
	var antes := jugador.pasos.aterrizajes
	_mover(ADELANTE * 0.5)
	Input.action_press(&"saltar")
	var t := 0.0
	while t < 0.1 or not jugador.is_on_floor():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_release(&"saltar")
	var sonados := _pasos_sonados()
	await _esperar(0.15)
	_mover(Vector3.ZERO)
	_comprobar(jugador.pasos.aterrizajes == antes + 1, "pasos: caer de un salto suena una vez",
			"%d aterrizajes, %.2f s en el aire" % [jugador.pasos.aterrizajes - antes, t])
	_comprobar(_pasos_sonados() == sonados, "pasos: ningún paso en los 0,15 s tras aterrizar")
	# Caída corta (0,4 m: ≈ 0,14 s en el aire, entre el umbral de la cámara, 0,1 s, y el del sonido, 0,2 s): nada.
	await _esperar(0.4)
	antes = jugador.pasos.aterrizajes
	_colocar(Vector3(0, 0.4, 13))
	await _esperar(0.5)
	_comprobar(jugador.pasos.aterrizajes == antes, "pasos: una caída de menos de 0,2 s no suena")
	# Caída de 1,2 m (≈ 0,25 s): suena.
	antes = jugador.pasos.aterrizajes
	_colocar(Vector3(0, 1.2, 13))
	await _esperar(0.8)
	_comprobar(jugador.pasos.aterrizajes == antes + 1, "pasos: una caída de 1,2 m suena")
	# Caer al vacío y reaparecer: tocar el suelo al aparecer no es un aterrizaje.
	antes = jugador.pasos.aterrizajes
	_colocar(Vector3(0, -7, 13))
	jugador.punto_seguro = Vector3(0, 0, 13)  # _colocar lo deja donde cae; en juego solo se apunta en suelo firme
	t = 0.0
	while t < 4.0 and not (jugador.estado == Jugador.Estado.LIBRE and jugador.global_position.y > -1.0):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.5)
	_comprobar(jugador.global_position.y > -1.0 and jugador.pasos.aterrizajes == antes,
			"pasos: reaparecer no suena a aterrizaje", "%d aterrizajes, y %.2f" % [jugador.pasos.aterrizajes - antes,
			jugador.global_position.y])
