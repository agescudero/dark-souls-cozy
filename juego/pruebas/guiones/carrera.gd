extends "res://pruebas/piloto/piloto.gd"
## Correr (tarea correr): el botón de esquivar, pulsado corto, es voltereta (al soltar); mantenido, correr.
##   - CA1: una pulsación corta hace la voltereta; mantener sin moverse no corre ni hace voltereta al soltar.
##   - CA2: corriendo, 1,4 × la velocidad del equipo (coraza y escudo 3,72 m/s; túnica sin escudo 5,32 m/s).
##   - CA3: la guardia corta la carrera; al soltarla, con el botón mantenido, se vuelve a correr.
##   - CA4: el salto en carrera mide lo mismo que trotando (coraza y túnica).
##   - CA5: con enemigo fijado, corre mirando hacia donde va sin perder el fijado; al parar vuelve a mirarle.
##   - CA6: corriendo ≥ 0,3 s con espada, atacar es la estocada en carrera; antes, el golpe 1; con bastón, la bola.
##   - CA7: la estocada quita 1 y empuja 1,5 m al de delante; al de detrás, nada.
##   - CA8: contra la guardia alzada: sin daño, aturdido 1 s con estrellas, empujado 1,5 m; el caballero no rebota.
##   - CA9: no encadena ni se cancela antes del fotograma 16; desde el 16, la voltereta la corta.
## En el pasillo central de la sala del trono (16 m rectos), sin la corte ni la realeza. La sala es zona poblada (las
## armas se guardan solas): tras colocar al caballero se sacan con _sacar_armas().

const ADELANTE := Vector3(0, 0, -1)
const SALIDA := Vector3(8.6, 0, 15.0)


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
	_apartar(get_parent().get_node(^"Esqueleto") as Enemigo)
	await _esperar(0.3)
	await _pulsacion()
	await _velocidades()
	await _guardia()
	await _saltos()
	await _fijado()
	await _cual()
	await _sin_cancelar()
	await _estocada_sin_escudo()
	await _estocada_contra_escudo()
	_terminar()


func _desde_la_salida() -> void:
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	_colocar(SALIDA)
	await _sacar_armas()  # la sala del trono es zona poblada: las armas se guardan solas
	await _esperar(0.3)
	var t := 0.0
	while jugador.estado != Jugador.Estado.LIBRE and t < 2.0:  # que acabe la voltereta o el ataque
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


# --- CA1 ---------------------------------------------------------------------------------------------

func _pulsacion() -> void:
	# Pulsación corta (un fotograma) moviéndose: voltereta.
	_mover(ADELANTE)
	await _esperar(0.3)
	await _pulsar(&"rodar")
	var rodo := false
	var t := 0.0
	while t < 0.3:
		rodo = rodo or jugador.estado == Jugador.Estado.RODAR
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(rodo, "carrera: una pulsación corta del botón de esquivar hace la voltereta")
	await _desde_la_salida()
	# Mantener 0,5 s sin moverse: ni corre ni, al soltar, voltereta.
	Input.action_press(&"rodar")
	var algo := false
	t = 0.0
	while t < 0.5:
		algo = algo or jugador.estado == Jugador.Estado.RODAR or jugador.carrera.corriendo
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_release(&"rodar")
	t = 0.0
	while t < 0.4:
		algo = algo or jugador.estado == Jugador.Estado.RODAR
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not algo, "carrera: mantenerlo sin moverse no corre ni hace voltereta al soltar")
	await _desde_la_salida()


# --- CA2 ---------------------------------------------------------------------------------------------

## Corre «s» segundos hacia delante y devuelve la velocidad horizontal al final.
func _correr(s: float) -> float:
	Input.action_press(&"rodar")
	_mover(ADELANTE)
	await _esperar(s)
	await get_tree().physics_frame  # (el temporizador reanuda tras el paso del jugador: un _pulsar justo después se perdería)
	return Vector2(jugador.velocity.x, jugador.velocity.z).length()


func _velocidades() -> void:
	var v := await _correr(1.2)
	var corre := jugador.carrera.corriendo
	_comprobar(jugador.anim.marcha > 1.8, "carrera: corriendo se ve el clip esprintar", "marcha %.2f" % jugador.anim.marcha)
	_comprobar(corre and absf(v - 3.72) < 0.1, "carrera: con coraza y escudo corre a 3,72 m/s",
			"%.2f m/s (trotando %.2f), corriendo %s" % [v, jugador.vel_correr, corre])
	await _foto("corriendo_coraza")
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	await _esperar(0.6)
	await _foto("corriendo_tunica")
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	await _desde_la_salida()
	# Con el stick poco inclinado (o Ctrl, que lo limita a 0,4) gana correr.
	Input.action_press(&"rodar")
	_mover(ADELANTE * 0.4)
	await _esperar(1.2)
	var lento := Vector2(jugador.velocity.x, jugador.velocity.z).length()
	_comprobar(absf(lento - 3.72) < 0.1, "carrera: con el stick a 0,4 (o Ctrl) corre igual", "%.2f m/s" % lento)
	await _desde_la_salida()
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	v = await _correr(1.4)
	_comprobar(absf(v - 5.32) < 0.1, "carrera: con túnica sin escudo corre a 5,32 m/s", "%.2f m/s" % v)
	_comprobar(jugador.anim.marcha > 1.8, "carrera: con túnica también se ve esprintar", "marcha %.2f" % jugador.anim.marcha)
	await _desde_la_salida()
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	await _esperar(0.1)


# --- CA3 ---------------------------------------------------------------------------------------------

func _guardia() -> void:
	await _correr(1.0)
	Input.action_press(&"defender")
	await _esperar(0.5)
	var v := Vector2(jugador.velocity.x, jugador.velocity.z).length()
	_comprobar(not jugador.carrera.corriendo and v < jugador.vel_correr * jugador.factor_guardia + 0.1,
			"carrera: alzar la guardia corta la carrera", "%.2f m/s" % v)
	Input.action_release(&"defender")
	await _esperar(0.6)
	v = Vector2(jugador.velocity.x, jugador.velocity.z).length()
	_comprobar(jugador.carrera.corriendo and v > jugador.vel_correr + 0.5,
			"carrera: al bajar la guardia con el botón mantenido vuelve a correr", "%.2f m/s" % v)
	await _desde_la_salida()


# --- CA4 ---------------------------------------------------------------------------------------------

## Coge velocidad (corriendo o trotando), salta y devuelve [metros recorridos en el aire, m/s al despegar].
func _salto(corriendo: bool) -> Array[float]:
	if corriendo:
		Input.action_press(&"rodar")
	_mover(ADELANTE)
	await _esperar(1.0)
	var desde := jugador.global_position
	Input.action_press(&"saltar")
	var despegue := -1.0
	var k := 0
	while despegue < 0.0 and k < 10:
		await get_tree().physics_frame
		k += 1
		if not jugador.is_on_floor():
			despegue = Vector2(jugador.velocity.x, jugador.velocity.z).length()
	Input.action_release(&"saltar")
	await _esperar(0.1)
	var t := 0.0
	while not jugador.is_on_floor() and t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var d := Vector2(jugador.global_position.x - desde.x, jugador.global_position.z - desde.z).length()
	await _desde_la_salida()
	return [d, despegue] as Array[float]


func _saltos() -> void:
	for tunica: bool in [false, true]:
		if tunica:
			jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
			jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.NADA)
		var trotando := await _salto(false)
		var corriendo := await _salto(true)
		var que := "túnica" if tunica else "coraza"
		_comprobar(absf(corriendo[0] - trotando[0]) <= trotando[0] * 0.05,
				"carrera: el salto en carrera mide lo mismo que trotando (%s)" % que,
				"%.2f m corriendo, %.2f m trotando" % [corriendo[0], trotando[0]])
		_comprobar(absf(corriendo[1] - trotando[1]) <= trotando[1] * 0.05,
				"carrera: al despegar corriendo sale a la misma velocidad que trotando (%s)" % que,
				"%.2f m/s corriendo, %.2f m/s trotando" % [corriendo[1], trotando[1]])
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)


# --- CA5 ---------------------------------------------------------------------------------------------

func _fijado() -> void:
	# Un esqueleto fuera de su zona (no actúa) al fondo del pasillo; se le fija y se corre alejándose de él.
	var e := get_parent().get_node(^"Esqueleto") as Esqueleto
	e.visible = true
	e.collision_layer = Capas.ENEMIGOS
	e.add_to_group(&"enemigos")
	e.add_to_group(&"fijables")
	e.global_position = Vector3(8.6, 0, 7.0)
	_colocar(Vector3(8.6, 0, 9.5))
	await _sacar_armas()
	await _esperar(0.3)
	await _pulsar(&"fijar")
	_comprobar(jugador.fijado == e, "carrera: se fija al esqueleto")
	Input.action_press(&"rodar")
	_mover(-ADELANTE)  # alejándose de él
	await _esperar(0.8)
	var frente := jugador.frente_visual()
	_comprobar(jugador.carrera.corriendo and frente.dot(-ADELANTE) > 0.9 and jugador.fijado == e,
			"carrera: con enemigo fijado corre mirando hacia donde va y no pierde el fijado",
			"frente %s, fijado %s" % [frente, jugador.fijado])
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)
	await _esperar(0.6)
	var hacia := (e.global_position - jugador.global_position) * Vector3(1, 0, 1)
	_comprobar(jugador.frente_visual().dot(hacia.normalized()) > 0.9, "carrera: al parar vuelve a mirar al fijado")
	await _pulsar(&"fijar")


# --- CA6–CA9: estocada en carrera ---------------------------------------------------------------------------

## Espera a que la estocada en carrera llegue al fotograma f (24 fps). false si no hay estocada.
func _hasta_fotograma(f: float, limite := 2.0) -> bool:
	var t := 0.0
	while t < limite:
		if jugador.estado == Jugador.Estado.ESTOCADA and jugador.t_estado * Jugador.FPS >= f:
			return true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return false


## Estado del jugador justo después de atacar corriendo durante «s» segundos.
func _atacar_corriendo(s: float) -> Jugador.Estado:
	await _desde_la_salida()
	await _correr(s)
	var t_corriendo := jugador.carrera.t_corriendo
	await _pulsar(&"atacar")
	await get_tree().physics_frame
	var e := jugador.estado
	print("corriendo %.2f s al atacar" % t_corriendo)
	await _desde_la_salida()
	return e


func _cual() -> void:
	var e := await _atacar_corriendo(0.8)
	_comprobar(e == Jugador.Estado.ESTOCADA, "carrera: corriendo con espada ≥ 0,3 s, atacar es la estocada en carrera",
			"estado %s" % Jugador.Estado.keys()[e])
	e = await _atacar_corriendo(0.4)  # corre desde los 0,25 s: lleva ~0,15 s corriendo
	_comprobar(e == Jugador.Estado.ATAQUE,
			"carrera: con menos de 0,3 s corriendo, atacar es el golpe 1 del combo", "estado %s" % Jugador.Estado.keys()[e])
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)  # (el bastón pide la túnica)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	e = await _atacar_corriendo(0.8)
	_comprobar(e == Jugador.Estado.LANZAR, "carrera: con bastón, atacar corriendo lanza la bola de fuego",
			"estado %s" % Jugador.Estado.keys()[e])
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	await _esperar(1.0)  # que la bola se vaya


## Un esqueleto de pruebas quieto en (x, z): en su puesto, sin atacar; «guardia»: acecha con el escudo alzado.
func _muneco(nodo: NodePath, p: Vector3, guardia: bool) -> Esqueleto:
	var e := get_parent().get_node(nodo) as Esqueleto
	e.process_mode = Node.PROCESS_MODE_INHERIT
	e.visible = true
	e.collision_layer = Capas.ENEMIGOS
	e.global_position = p
	e.velocity = Vector3.ZERO
	e._casa = p
	e.ancla_correa = p
	e.zona = &""
	e.ataca = false
	e.con_escudo = guardia
	e.vista = 7.0 if guardia else 0.0
	e.vida = e.vida_maxima
	e.volver_a_reposo(0.0)
	e.orientar(Vector3(0, 0, 1))  # de cara al caballero, que viene desde +z
	return e


## Corre hacia el esqueleto y lanza la estocada a 2 m. Devuelve [posición del esqueleto en el impacto, vida antes].
func _embestir(e: Esqueleto) -> Array:
	_colocar(SALIDA)
	await _sacar_armas()  # la sala del trono es zona poblada: las armas se guardan solas
	await _esperar(0.3)
	Input.action_press(&"rodar")
	_mover(ADELANTE)
	var t := 0.0
	while (jugador.global_position - e.global_position).length() > 2.0 and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var vida := e.vida
	await _pulsar(&"atacar")
	await _hasta_fotograma(Carrera.ESTOCADA_ACTIVO.x - 1.0)
	return [e.global_position, vida]


func _estocada_sin_escudo() -> void:
	_colocar(SALIDA)  # antes de poner el muñeco: colocar le guarda las armas (sala del trono) y sacarlas lleva tiempo
	await _sacar_armas()
	var e := _muneco(^"Esqueleto", Vector3(8.6, 0, 9.0), false)
	await _esperar(0.3)
	var antes: Array = await _embestir(e)
	# El de detrás, pegado a la espalda del caballero justo antes del golpe activo: no debe recibir nada.
	var atras := _muneco(^"Esqueleto2", jugador.global_position - jugador.frente_visual() * 0.5, false)
	var vida_atras := atras.vida
	await _foto("estocada")
	await _esperar(0.6)
	var d: float = ((e.global_position - (antes[0] as Vector3)) * Vector3(1, 0, 1)).length()
	_comprobar(e.vida == (antes[1] as int) - 1 and absf(d - 1.5) <= 0.2,
			"carrera: la estocada en carrera quita 1 a un esqueleto sin escudo y lo empuja 1,5 m",
			"vida %d → %d, empujado %.2f m" % [antes[1], e.vida, d])
	_comprobar(atras.vida == vida_atras, "carrera: el esqueleto de detrás no recibe nada",
			"vida %d → %d" % [vida_atras, atras.vida])
	_mover(Vector3.ZERO)
	await _desde_la_salida()
	_apartar(atras)


func _estocada_contra_escudo() -> void:
	_colocar(SALIDA)
	await _sacar_armas()
	var e := _muneco(^"Esqueleto", Vector3(8.6, 0, 9.0), true)
	await _esperar(0.3)
	var antes: Array = await _embestir(e)
	var cubierto := e.estado == Enemigo.Estado.ACECHO
	var aturdido := false
	var estrellas := false
	var reboto := false
	var t := 0.0
	while t < 0.6:
		aturdido = aturdido or e.estado == Enemigo.Estado.ATURDIDO
		estrellas = estrellas or e._estrellas.visible
		reboto = reboto or jugador._rebotado or (jugador.velocity * Vector3(1, 0, 1)).dot(ADELANTE) < -0.1
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var d: float = ((e.global_position - (antes[0] as Vector3)) * Vector3(1, 0, 1)).length()
	await _foto("guardia_rota")
	_comprobar(cubierto and e.vida == antes[1] and aturdido and estrellas and absf(d - 1.5) <= 0.2,
			"carrera: contra la guardia alzada, sin daño, aturdido con estrellas y empujado 1,5 m",
			"cubierto %s, vida %d → %d, aturdido %s, estrellas %s, empujado %.2f m" % [cubierto, antes[1], e.vida,
			aturdido, estrellas, d])
	_comprobar(not reboto, "carrera: al romper la guardia el caballero no rebota")
	await _esperar(0.5)  # 1,1 s desde el golpe
	_comprobar(e.estado != Enemigo.Estado.ATURDIDO, "carrera: el aturdimiento dura ~1 s",
			"estado %s" % Enemigo.Estado.keys()[e.estado])
	_mover(Vector3.ZERO)
	await _desde_la_salida()
	_apartar(e)


func _sin_cancelar() -> void:
	await _desde_la_salida()
	await _correr(0.6)
	await _pulsar(&"atacar")
	await _hasta_fotograma(8.0)
	Input.action_release(&"rodar")
	await _pulsar(&"atacar")  # ¿encadena?
	await _hasta_fotograma(10.0)
	await _pulsar(&"rodar")  # ¿se cancela con la voltereta?
	await _pulsar(&"saltar")  # ¿o con el salto?
	var sigue := true
	while jugador.estado == Jugador.Estado.ESTOCADA and jugador.t_estado * Jugador.FPS < Carrera.ESTOCADA_CANCELABLE - 0.5:
		await get_tree().physics_frame
	sigue = jugador.estado == Jugador.Estado.ESTOCADA
	await _esperar(0.3)
	var combo := jugador.estado == Jugador.Estado.ATAQUE
	_comprobar(sigue and not combo, "carrera: la estocada en carrera no encadena ni se cancela antes del fotograma 16",
			"seguía %s, combo después %s, estado %s" % [sigue, combo, Jugador.Estado.keys()[jugador.estado]])
	await _desde_la_salida()
	# Desde el 16, la voltereta sí la corta.
	await _correr(0.6)
	await _pulsar(&"atacar")
	await _hasta_fotograma(12.0)
	Input.action_release(&"rodar")
	_mover(Vector3.ZERO)  # sin stick: solo la voltereta puede cortarla antes del fotograma 20
	await _hasta_fotograma(Carrera.ESTOCADA_CANCELABLE)
	await _pulsar(&"rodar")
	var rodo := false
	for i in 4:
		await get_tree().physics_frame
		rodo = rodo or jugador.estado == Jugador.Estado.RODAR
	_comprobar(rodo, "carrera: desde el fotograma 16 la voltereta corta la estocada",
			"estado %s" % Jugador.Estado.keys()[jugador.estado])
	await _desde_la_salida()
