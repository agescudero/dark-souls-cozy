extends "res://pruebas/piloto/piloto.gd"
## La sala del sello (tarea t4-sala-sello, tutorial 04 ⑦–⑨; CA1–CA10). Cuatro pasadas, la escena recargándose entre ellas (`EstadoJuego` conserva los indicadores):
##   0  orden CO → CE: el montaje (puerta grande, dos cristales altos, hilos, sello partido), leer la puerta (mensaje y pista de «60 s»),
##      la bola sin fijar revienta contra el plinto, fijando se rompe cada cristal y se nota el avance, y la puerta se hunde con sus dos
##      atascos con la cámara asomándose (peso 0,5) y el control del caballero.
##   1  orden CE → CO, con un cristal fijado antes de que cuente la pista (no sale).
##   2  recarga con solo CO roto: sin cristal ni hilo oeste, su mitad apagada y el otro cristal intensificado.
##   3  recarga con los dos rotos: la puerta nace hundida y sin sello.
## Con `--capturas=<carpeta>` guarda los fotogramas de la apertura (`grab_NNNN.png`) para montar el GIF.

static var _fase := 0

const OESTE := SalaSello.Lado.OESTE
const ESTE := SalaSello.Lado.ESTE
const DISPARO_OESTE := Vector2(30, 19)  ## desde donde se le dispara a CO (local del tramo 4)
const DISPARO_ESTE := Vector2(34, 19)

var nivel: NivelTutorial
var sala: SalaSello
var puerta: PuertaDrazga
var interfaz: Interfaz
var _reloj := 0.0
var _rotos := 0
var _explosiones := 0
var _parpadeo_en_explosion := false
var _vigilado: CristalDrazgo
var _grabando := false


func limite_s() -> float:
	return 230.0


func inicio() -> Vector3:
	return Vector3(0, 0, 3)


func _physics_process(delta: float) -> void:
	_reloj += delta


func _m(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w), w.y)


func _hasta(cond: Callable, limite: float) -> bool:
	var t := 0.0
	while t < limite and not cond.call():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return cond.call()


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.camara.apagar_combate()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.sello.apagar()
	sala = nivel.sello.sala
	puerta = nivel.sello.puerta
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	jugador._t_gracia = 999.0
	jugador.invulnerable_guion = true
	# Como llega el jugador: con la túnica y el bastón (los da el sombrero) y de hechicero.
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	jugador.equipar_atuendo(&"hechicero")
	_colocar(_m(Vector2(32, 22)))
	await _esperar(0.6)
	_restaurar_eventos(&"interactuar")
	match _fase:
		0:
			await _pasada_0()
		1:
			await _pasada_1()
		2:
			await _pasada_2()
		_:
			await _pasada_3()


# --- Pasada 0: orden CO → CE --------------------------------------------------------------------------

func _pasada_0() -> void:
	var co := sala.cristales[OESTE]
	var ce := sala.cristales[ESTE]
	_comprobar(co != null and ce != null and puerta.es_grande() and not puerta.esta_abierta and not EstadoJuego.puerta_sello_abierta,
			"t4_sala_sello: la sala trae la puerta grande cerrada y los dos cristales (CA1)")
	if not (co and ce):
		_terminar()
		return
	# CA1: los cristales, los hilos y el sello.
	_comprobar(is_equal_approx(co.escala, 1.0) and is_equal_approx(co.altura_centro, 3.6) and is_equal_approx(co.alcance_fijado, 14.0) and not co.interactuable
			and is_equal_approx(ce.escala, 1.0) and is_equal_approx(ce.altura_centro, 3.6) and is_equal_approx(ce.alcance_fijado, 14.0) and not ce.interactuable,
			"t4_sala_sello: CO y CE a ×1,0, centro a 3,6 m, fijables a 14 m y no interactuables (CA1)")
	_comprobar(co.is_in_group(&"fijables") and ce.is_in_group(&"fijables"), "t4_sala_sello: los dos están en el grupo «fijables»")
	_comprobar(absf(co.global_position.x - (26.5 + 188.0)) < 0.01 and absf(ce.global_position.x - (37.5 + 188.0)) < 0.01
			and absf(co.global_position.z - (15.0 - 115.0)) < 0.01 and co.global_position.x < ce.global_position.x,
			"t4_sala_sello: CO en (26,5, 15) y CE en (37,5, 15) del tramo 4 (CA1)")
	var centro := puerta.centro_sello.global_position
	var suelo_puerta := puerta.global_position.y
	_comprobar(absf(centro.y - (suelo_puerta + 3.0)) < 0.05 and absf(centro.x - (32.0 + 188.0)) < 0.05,
			"t4_sala_sello: el centro del sello está a 3,0 m de alto sobre la puerta (CA1)", str(centro))
	var h_o := sala.hilos[OESTE]
	var h_e := sala.hilos[ESTE]
	_comprobar(is_instance_valid(h_o) and is_instance_valid(h_e) and h_o.desde.distance_to(co.punto_fijado()) < 0.01 and h_o.hasta.distance_to(centro) < 0.01
			and h_e.desde.distance_to(ce.punto_fijado()) < 0.01 and h_e.hasta.distance_to(centro) < 0.01 and is_equal_approx(HiloLuz.GROSOR, 0.05),
			"t4_sala_sello: un hilo de 0,05 m de cada cristal al centro del sello (CA1)")
	_comprobar(sala.sello.izq_encendida and sala.sello.der_encendida and _centro_x(sala.sello.izq) < _centro_x(sala.sello.der),
			"t4_sala_sello: el sello son dos mitades encendidas y la izquierda cae del lado de CO (CA1)")
	_comprobar(is_equal_approx(co.periodo_actual(), 2.0) and is_equal_approx(ce.periodo_actual(), 2.0), "t4_sala_sello: los cristales laten cada 2,0 s")
	# t4-atmosfera: la luz cobalto de cada cristal (4 m), la del sello (encendida) y las motas junto a cada hilo.
	for c: CristalDrazgo in [co, ce]:
		var luces := c.find_children("*", "OmniLight3D", false, false)
		_comprobar(luces.size() == 1 and absf((luces[0] as OmniLight3D).omni_range - MapaSelloAtmosfera.ALCANCE_LUZ_CRISTAL) < 0.01
				and not (luces[0] as OmniLight3D).shadow_enabled and (luces[0] as OmniLight3D).light_color.b > 0.9,
				"t4_sala_sello: %s lleva una luz cobalto de 4 m, sin sombra" % c.name)
		_comprobar(c.find_child("Cristal", true, false) != null and c.find_children("*", "MeshInstance3D", true, false).size() >= 2,
				"t4_sala_sello: %s usa la pieza cristal_drazgo del kit" % c.name)
	_comprobar(sala.sello.luz != null and sala.sello.luz.visible and sala.sello.luz.light_energy > MapaSelloAtmosfera.SELLO_ENERGIA * 0.6
			and not sala.sello.luz.shadow_enabled, "t4_sala_sello: el sello da luz cobalto sin sombra mientras arde")
	for h: HiloLuz in [h_o, h_e]:
		var motas := h.get_node_or_null(^"Motas") as CPUParticles3D
		_comprobar(motas != null and motas.emitting and motas.amount == MapaSelloAtmosfera.MOTAS_HILO, "t4_sala_sello: junto a cada hilo suben motas cobalto")
	var losa_y0 := puerta.losa.position.y
	await _desde_la_base_del_plinto()

	# CA7: leer la puerta y la pista.
	var inter := sala.interactuable
	_comprobar(inter != null and inter.texto_clave == &"t4_abrir" and is_equal_approx(inter.radio, 1.8) and inter.activo
			and "Abrir" in tr(&"t4_abrir") and "Un conjuro" in tr(&"t4_puerta_sellada"),
			"t4_sala_sello: la puerta es interactuable (radio 1,8 m, «{interactuar} Abrir») y su texto existe (CA7)")
	sala.pista.segundos = 3.0
	_colocar(_m(Vector2(32, 13.5)))
	await _esperar(0.4)
	_comprobar(sala.pista.transcurrido == 0.0 and not sala.pista.empezada, "t4_sala_sello: sin leer la puerta no hay cuenta (CA7)")
	await _esperar(3.5)
	_comprobar(sala.avisos_pista == 0, "t4_sala_sello: sin leer la puerta, la pista no sale aunque pasen los segundos (CA7)")
	inter.interactuado.emit(jugador)
	await _esperar(0.5)
	_comprobar(tr(&"t4_puerta_sellada") in interfaz.mensajes().narrativo_visible() and sala.lecturas == 1 and sala.pista.empezada,
			"t4_sala_sello: leer la puerta saca «Un conjuro poderoso sella la puerta.» y arranca la cuenta (CA7)", interfaz.mensajes().narrativo_visible())
	await _esperar(1.0)
	inter.interactuado.emit(jugador)  # leerla otra vez no reinicia la cuenta
	await _esperar(2.4)
	_comprobar(sala.avisos_pista == 1 and IconosEntrada.formatear(tr(&"t4_fijar")) in interfaz.mensajes().aviso_visible(),
			"t4_sala_sello: sin fijar ningún cristal, a los 60 s (aquí 3) sale «Puedes fijar objetivos con {fijar}.» (CA7)",
			"%d, %s" % [sala.avisos_pista, interfaz.mensajes().aviso_visible()])
	await _esperar(3.0)
	_comprobar(sala.avisos_pista == 1, "t4_sala_sello: y una sola vez (CA7)")

	# CA2: sin fijar, la bola revienta contra el plinto.
	_vigilar(co)
	await _disparar(_m(Vector2(32, 17.5)), co, false)
	_comprobar(not co.esta_roto() and _rotos == 0 and _explosiones >= 1 and _parpadeo_en_explosion and co.se_puede_fijar(),
			"t4_sala_sello: sin fijar, la bola revienta contra el plinto, CO solo parpadea y sigue entero (CA2)",
			"roto %d, explosiones %d, parpadeó %s" % [_rotos, _explosiones, _parpadeo_en_explosion])
	_comprobar(not EstadoJuego.cristal_sello_oeste_roto and sala.hilos[OESTE] != null and sala.sello.izq_encendida,
			"t4_sala_sello: y no pasa nada más: sin hilo recogido ni mitad apagada (CA2)")

	# CA3 y CA4: fijando, se rompe CO y se nota.
	_colocar(_m(DISPARO_OESTE))
	await _esperar(0.5)
	_grabar()
	await _disparar(_m(DISPARO_OESTE), co, true)
	_comprobar(_rotos == 1 and EstadoJuego.cristal_sello_oeste_roto and not EstadoJuego.cristal_sello_este_roto,
			"t4_sala_sello: fijado, CO se rompe con la bola y queda anotado (CA3)", "roto %d" % _rotos)
	jugador.fijado = null
	await _esperar(0.8)
	_comprobar(not is_instance_valid(h_o) and is_instance_valid(h_e), "t4_sala_sello: el hilo de CO se recoge y se borra; el de CE sigue (CA4)")
	_comprobar(not sala.sello.izq_encendida and sala.sello.der_encendida, "t4_sala_sello: la mitad izquierda del sello se apaga y la derecha, no (CA4)")
	_comprobar(sala.sello.luz.visible and sala.sello.luz.light_energy < MapaSelloAtmosfera.SELLO_ENERGIA * 0.7 and sala.sello.luz.light_energy > 0.0,
			"t4_sala_sello: con media marca apagada, la luz del sello baja a la mitad", "%.2f" % sala.sello.luz.light_energy)
	_comprobar(absf((puerta.losa.position.y - losa_y0) - (-0.05)) < 0.006, "t4_sala_sello: la puerta cede 5 cm (CA4)", "%.3f m" % (puerta.losa.position.y - losa_y0))
	_comprobar(is_equal_approx(ce.periodo_actual(), 1.0) and is_equal_approx(ce.brillo_base(), 1.6) and is_equal_approx(h_e.factor, 1.5),
			"t4_sala_sello: CE se intensifica: late cada 1,0 s, brillo ×1,6 y su hilo ×1,5 (CA4)", "%.2f s, ×%.2f, ×%.2f" % [ce.periodo_actual(), ce.brillo_base(), h_e.factor])
	_comprobar(not puerta.esta_abierta and not puerta.abriendose and not sala.abriendose, "t4_sala_sello: con uno solo roto, la puerta no se abre")

	# CA5 y CA6: el segundo, y la apertura.
	_colocar(_m(DISPARO_ESTE))
	await _esperar(0.3)
	_muestrear_apertura()
	await _disparar(_m(DISPARO_ESTE), ce, true)
	var t_roto := _reloj
	_comprobar(EstadoJuego.cristal_sello_este_roto and sala.abriendose and not EstadoJuego.puerta_sello_abierta, "t4_sala_sello: CE se rompe y empieza la apertura (CA5)")
	await _hasta(func() -> bool: return puerta.esta_abierta, 20.0)
	await _esperar(0.3)
	_grabando = false
	_medir_apertura(t_roto, losa_y0)
	await get_tree().physics_frame
	_comprobar(EstadoJuego.puerta_sello_abierta and sala.interactuable != null and not sala.interactuable.activo,
			"t4_sala_sello: queda anotada `puerta_sello_abierta` y la puerta ya no se puede leer (CA8)")
	_comprobar(sala.sello.deshecho and not sala.sello.izq.visible and not sala.sello.der.visible, "t4_sala_sello: el sello se ha deshecho del todo (CA5)")
	_comprobar(not sala.sello.luz.visible, "t4_sala_sello: deshecho el sello, su luz se va")
	await _esperar(2.0)
	_comprobar(not jugador.camara.enfocando() and jugador.camara.peso_enfoque < 0.02, "t4_sala_sello: la cámara vuelve al caballero (CA6)",
			"peso %.2f" % jugador.camara.peso_enfoque)
	# Cruzar: abierta se pasa.
	_colocar(_m(Vector2(32, 14)))
	await _esperar(0.3)
	_mover(Vector3(0, 0, -1))
	await _esperar(2.5)
	_mover(Vector3.ZERO)
	_comprobar(jugador.global_position.z < (11.5 - 115.0) - 0.4, "t4_sala_sello: con la puerta hundida se pasa al mirador", "z %.2f" % (jugador.global_position.z + 115.0))
	# Siguiente pasada: orden CE → CO, con los indicadores a cero.
	_reiniciar_indicadores()
	_fase = 1
	get_tree().reload_current_scene()


# --- Pasada 1: orden CE → CO ---------------------------------------------------------------------------

func _pasada_1() -> void:
	var co := sala.cristales[OESTE]
	var ce := sala.cristales[ESTE]
	_comprobar(co != null and ce != null and not puerta.esta_abierta and not EstadoJuego.cristal_sello_oeste_roto and not EstadoJuego.cristal_sello_este_roto,
			"t4_sala_sello: (CE → CO) tras recargar con los indicadores a cero, la sala vuelve a empezar entera")
	if not (co and ce):
		_terminar()
		return
	var h_o := sala.hilos[OESTE]
	var h_e := sala.hilos[ESTE]
	# Con un cristal fijado antes de que cuente la pista, la pista no sale.
	sala.pista.segundos = 3.0
	_colocar(_m(Vector2(34, 17)))
	jugador.fijado = ce
	await _esperar(0.3)
	jugador.fijado = null
	_comprobar(ce.fijado_alguna_vez and not co.fijado_alguna_vez, "t4_sala_sello: fijar un cristal queda anotado en ese cristal (CA7)")
	_colocar(_m(Vector2(32, 13.5)))
	sala.interactuable.interactuado.emit(jugador)
	await _esperar(4.0)
	_comprobar(sala.avisos_pista == 0, "t4_sala_sello: habiendo fijado un cristal, la pista no sale (CA7)")
	await _disparar(_m(DISPARO_ESTE), ce, true)
	_comprobar(_rotos == 1 and EstadoJuego.cristal_sello_este_roto and not EstadoJuego.cristal_sello_oeste_roto, "t4_sala_sello: (CE → CO) CE se rompe el primero (CA4)")
	jugador.fijado = null
	await _esperar(0.8)
	_comprobar(not is_instance_valid(h_e) and is_instance_valid(h_o) and sala.sello.izq_encendida and not sala.sello.der_encendida,
			"t4_sala_sello: (CE → CO) se recoge el hilo de CE y se apaga la mitad derecha (CA4)")
	_comprobar(is_equal_approx(co.periodo_actual(), 1.0) and is_equal_approx(co.brillo_base(), 1.6) and is_equal_approx(h_o.factor, 1.5) and not puerta.esta_abierta,
			"t4_sala_sello: (CE → CO) CO se intensifica y la puerta sigue cerrada (CA4)")
	await _disparar(_m(DISPARO_OESTE), co, true)
	await _hasta(func() -> bool: return puerta.esta_abierta, 20.0)
	_comprobar(puerta.esta_abierta and EstadoJuego.cristal_sello_oeste_roto and EstadoJuego.puerta_sello_abierta and sala.sello.deshecho,
			"t4_sala_sello: (CE → CO) rotos los dos, la puerta se hunde y queda abierta (CA5)")
	# Recarga con solo CO roto.
	_reiniciar_indicadores()
	EstadoJuego.cristal_sello_oeste_roto = true
	_fase = 2
	get_tree().reload_current_scene()


# --- Pasada 2: recarga con solo CO roto ---------------------------------------------------------------------

func _pasada_2() -> void:
	var ce := sala.cristales[ESTE]
	_comprobar(sala.cristales[OESTE] == null and sala.hilos[OESTE] == null and ce != null and sala.hilos[ESTE] != null,
			"t4_sala_sello: (recarga, solo CO roto) sin cristal ni hilo oeste, y CE con su hilo (CA8)")
	_comprobar(not sala.sello.izq_encendida and sala.sello.der_encendida and not puerta.esta_abierta and not sala.abriendose,
			"t4_sala_sello: (recarga, solo CO roto) su mitad del sello nace apagada y la puerta, cerrada (CA8)")
	if ce:
		_comprobar(is_equal_approx(ce.periodo_actual(), 1.0) and is_equal_approx(sala.hilos[ESTE].factor, 1.5),
				"t4_sala_sello: (recarga, solo CO roto) CE nace intensificado (CA8)")
	_comprobar(sala.interactuable != null and sala.interactuable.activo, "t4_sala_sello: (recarga, solo CO roto) la puerta se puede leer")
	# Rompiendo el que queda se abre con normalidad.
	if ce:
		await _disparar(_m(DISPARO_ESTE), ce, true)
		await _hasta(func() -> bool: return puerta.esta_abierta, 20.0)
		_comprobar(puerta.esta_abierta, "t4_sala_sello: (recarga, solo CO roto) rompiendo CE se abre la puerta (CA5)")
	# Los dos rotos pero la puerta sin abrir (se recargó a mitad de la apertura): nace abierta.
	_reiniciar_indicadores()
	EstadoJuego.cristal_sello_oeste_roto = true
	EstadoJuego.cristal_sello_este_roto = true
	_fase = 3
	get_tree().reload_current_scene()


# --- Pasada 3: recarga con los dos rotos --------------------------------------------------------------------

func _pasada_3() -> void:
	_comprobar(puerta.esta_abierta and sala.cristales[OESTE] == null and sala.cristales[ESTE] == null and sala.hilos[OESTE] == null and sala.hilos[ESTE] == null,
			"t4_sala_sello: (recarga, los dos rotos) la puerta nace hundida, sin cristales ni hilos (CA8)")
	_comprobar(sala.sello.deshecho and EstadoJuego.puerta_sello_abierta and sala.interactuable == null, "t4_sala_sello: (recarga, los dos rotos) sin sello ni interactuable y anotada la puerta abierta (CA8)")
	_reiniciar_indicadores()
	_terminar()


# --- Utilidades ------------------------------------------------------------------------------------------

func _reiniciar_indicadores() -> void:
	EstadoJuego.cristal_sello_oeste_roto = false
	EstadoJuego.cristal_sello_este_roto = false
	EstadoJuego.puerta_sello_abierta = false


func _vigilar(c: CristalDrazgo) -> void:
	_vigilado = c
	_rotos = 0
	c.roto.connect(func() -> void: _rotos += 1)


## Coloca al caballero en «desde», de cara al cristal, y dispara una bola con el bastón (con el cristal fijado o sin fijar).
func _disparar(desde: Vector3, c: CristalDrazgo, fijando: bool, espera := 4.0, colocar := true) -> void:
	if c != _vigilado:
		_vigilar(c)
	_rotos = 0
	_explosiones = 0
	_parpadeo_en_explosion = false
	if not Sonidos.reproducido.is_connected(_al_sonar):
		Sonidos.reproducido.connect(_al_sonar)
	if colocar:
		_colocar(desde)
	jugador.mana = 3
	jugador.fijado = c if fijando else null
	var hacia := c.global_position - desde
	hacia.y = 0.0
	jugador.orientar(hacia)
	await _esperar(0.4)
	if fijando:
		_comprobar(jugador.fijador.a_tiro().has(c), "t4_sala_sello:   (a tiro) el fijador tiene a %s a tiro desde %s" % [c.name, desde])
	await _pulsar(&"atacar")
	var t := 0.0
	while t < espera and is_instance_valid(c) and not c.esta_roto():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.3)


func _cae(c: Variant) -> bool:
	return not is_instance_valid(c) or (c as CristalDrazgo).esta_roto()


func _al_sonar(evento: StringName) -> void:
	if evento == &"fuego_explota":
		_explosiones += 1
		if is_instance_valid(_vigilado) and _vigilado.parpadeando():
			_parpadeo_en_explosion = true


# La apertura, fotograma a fotograma desde que se rompe el segundo cristal.
var _y: PackedFloat32Array = PackedFloat32Array()  ## altura de la losa (local de la puerta) en cada fotograma de física
var _t_y: PackedFloat32Array = PackedFloat32Array()
var _peso_max := 0.0
var _sin_control := 0
var _muestreando := false


func _muestrear_apertura() -> void:
	_muestreando = true
	_y.clear()
	_t_y.clear()
	_peso_max = 0.0
	_sin_control = 0
	while _muestreando:
		await get_tree().physics_frame
		_y.append(puerta.losa.position.y)
		_t_y.append(_reloj)
		var cam := jugador.camara
		if cam:
			_peso_max = maxf(_peso_max, cam.peso_enfoque)
		if sala.abriendose and not jugador.con_control():
			_sin_control += 1


func _medir_apertura(t_roto: float, y0: float) -> void:
	_muestreando = false
	# 1) Cuándo empieza a hundirse (primer fotograma por debajo de lo que cedió el segundo cristal: −10 cm) y cuándo acaba.
	var i0 := -1
	var i1 := -1
	var y_cede := y0 - 0.10
	for i in _y.size():
		if _t_y[i] < t_roto:
			continue
		if i0 < 0 and _y[i] < y_cede - 0.012:
			i0 = i
		if i1 < 0 and _y[i] <= y0 - 4.5 - 0.019:
			i1 = i
	_comprobar(i0 >= 0 and i1 > i0, "t4_sala_sello: la losa baja hasta quedar hundida (CA5)", "i0 %d, i1 %d" % [i0, i1])
	if i0 < 0 or i1 <= i0:
		return
	# El segundo cristal también la hace ceder 5 cm (en total 10) antes de hundirse.
	var cede := NAN
	for i in _y.size():
		if _t_y[i] >= t_roto + 1.0:
			cede = _y[i] - y0
			break
	_comprobar(absf(cede - (-0.10)) < 0.012, "t4_sala_sello: el segundo cristal también la hace ceder 5 cm (10 en total) antes de hundirse (CA5)", "%.3f m" % cede)
	var t_ini := _t_y[i0]
	var t_fin := _t_y[i1]
	var total := _y[i0] - (y0 - 4.5 - 0.02)
	_comprobar(absf((t_roto + 1.6) - t_ini) < 0.35, "t4_sala_sello: empieza a hundirse ≈ 1,6 s tras romper el segundo (pausa 0,6 + sello 1,0) (CA5)", "%.2f s" % (t_ini - t_roto))
	_comprobar(absf((t_fin - t_ini) - 8.2) < 0.4, "t4_sala_sello: tarda ≈ 8,2 s (7,0 de movimiento y 1,2 de atascos) (CA5)", "%.2f s" % (t_fin - t_ini))
	# 2) Los atascos: tramos con la losa quieta (menos de 0,3 mm por fotograma) de ≥ 0,25 s.
	var paradas: Array[Vector3] = []  # (inicio s, duración s, fracción hundida)
	var j := i0
	while j < i1:
		if absf(_y[j + 1] - _y[j]) < 0.0003:
			var k := j
			while k < i1 and absf(_y[k + 1] - _y[k]) < 0.0003:
				k += 1
			var dur := _t_y[k] - _t_y[j]
			if dur >= 0.25:
				paradas.append(Vector3(_t_y[j] - t_ini, dur, (_y[i0] - _y[j]) / total))
			j = k
		else:
			j += 1
	_comprobar(paradas.size() == 2, "t4_sala_sello: la losa se atasca dos veces (CA5)", str(paradas))
	if paradas.size() == 2:
		_comprobar(absf(paradas[0].z - 0.30) < 0.04 and absf(paradas[0].y - 0.5) < 0.12, "t4_sala_sello: el primer atasco, al 30 % y de 0,5 s (CA5)",
				"%.0f %%, %.2f s" % [paradas[0].z * 100.0, paradas[0].y])
		_comprobar(absf(paradas[1].z - 0.65) < 0.04 and absf(paradas[1].y - 0.7) < 0.12, "t4_sala_sello: el segundo, al 65 % y de 0,7 s (CA5)",
				"%.0f %%, %.2f s" % [paradas[1].z * 100.0, paradas[1].y])
	# 3) Cámara y control.
	_comprobar(_peso_max > 0.45 and _peso_max < 0.56, "t4_sala_sello: la cámara se deja llevar hacia la puerta con peso 0,5 (CA6)", "máx %.2f" % _peso_max)
	_comprobar(_sin_control == 0, "t4_sala_sello: y el caballero no pierde el control en toda la apertura (CA6)", "%d fotogramas sin control" % _sin_control)
	var choque := puerta.get_node(^"Pieza/ChoqueLosa")
	var activos := 0
	for c in choque.get_children():
		if c is CollisionShape3D and not (c as CollisionShape3D).disabled:
			activos += 1
	_comprobar(activos == 0 and puerta.esta_abierta, "t4_sala_sello: terminada la apertura, la losa ya no choca (CA5)", "%d choques activos" % activos)


func _grabar() -> void:
	if _capturas == "":
		return
	_grabando = true
	var n := 0
	while _grabando:
		await RenderingServer.frame_post_draw
		n += 1
		var img := get_viewport().get_texture().get_image()
		img.resize(640, 360, Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/grab_%04d.png" % [_capturas, n])


## X global del centro de las mallas de un nodo (las dos mitades del sello comparten el origen: el centro de la figura).
func _centro_x(n: Node3D) -> float:
	var caja := AABB()
	var primera := true
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var a := mi.global_transform * mi.get_aabb()
		caja = a if primera else caja.merge(a)
		primera = false
	return caja.get_center().x


## Sin campo invisible: se puede llegar hasta la base del pilar por sus cuatro lados y, fijando, la bola sigue rompiendo el cristal desde ahí.
## Se prueba con un pilar y un cristal de repuesto en un rincón libre de la sala (los de verdad solo se rompen una vez).
func _desde_la_base_del_plinto() -> void:
	var centro := Vector2(32, 21.5)
	var pilar := KitDrazgo.crear(&"pedestal_alto")
	pilar.position = Vector3(centro.x, nivel.altura_pisable(centro + Vector2(MapaSello.DESPLAZAMIENTO.x, MapaSello.DESPLAZAMIENTO.z)), centro.y)
	nivel.sello.add_child(pilar)
	sala._vedar_en(Vector3(pilar.position))
	for d: Vector2 in [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)]:
		var c := (load("res://escenas/cristal_drazgo.tscn") as PackedScene).instantiate() as CristalDrazgo
		c.escala = 1.0
		c.altura_centro = 3.6
		c.alcance_fijado = 14.0
		c.position = pilar.position
		nivel.sello.add_child(c)
		_colocar(_m(centro + d * 3.0))
		await _esperar(0.3)
		_mover(Vector3(-d.x, 0, -d.y))
		await _esperar(2.5)
		_mover(Vector3.ZERO)
		var p := Vector2(jugador.global_position.x - (centro.x + 188.0), jugador.global_position.z - (centro.y - 115.0))
		var cerca := maxf(absf(p.x), absf(p.y)) - 1.2  # m hasta la cara del plinto
		await _foto("base_pilar_%d" % roundi(d.x * 2 + d.y))
		_comprobar(cerca < 1.6, "t4_sala_sello: se llega hasta la base del pilar (lado %s) hasta el bordillo de piedra" % d, "a %.2f m" % cerca)
		await _disparar(Vector3.ZERO, c, true, 4.0, false)
		_comprobar(_cae(c), "t4_sala_sello: y desde pegado al pilar (lado %s) la bola fijada rompe el cristal" % d, "a %.2f m, explosiones %d" % [cerca, _explosiones])
		if is_instance_valid(c):
			c.free()
	pilar.free()
