extends "res://pruebas/piloto/piloto.gd"
## Fijar blancos que no son enemigos (tarea fijar-blancos): el contrato «fijable» y el cristal drazgo, en la escena de
## muestra de los cristales. CA1 alcances y espalda · CA3 el alto se fija y se rompe desde cualquier punto · CA4 sin fijar
## la bola revienta contra el plinto y solo parpadea · CA5 la espada rebota en el bajo · CA6 el bajo se rompe sin fijar ·
## CA7 latido, aro y zumbido · CA8 romperse: una sola vez, suelta el foco, esquirlas que se borran.

var _muestra: Node
var _rotos := 0  ## cuántas veces ha salido «roto» del cristal que se vigila
var _aceros := 0
var _explosiones := 0
var _parpadeo_en_explosion := false
var _vigilado: CristalDrazgo


func inicio() -> Vector3:
	return Vector3(0, 0, 6)


func limite_s() -> float:
	return 150.0


func guion() -> void:
	Controles.forzado = true
	_muestra = get_parent()
	var bajo := _muestra.get(&"cristal_bajo") as CristalDrazgo
	var alto := _muestra.get(&"cristal_alto") as CristalDrazgo
	_comprobar(bajo != null and alto != null, "fijar_cristal: la muestra trae los dos cristales")
	if not (bajo and alto):
		_terminar()
		return
	Sonidos.reproducido.connect(_al_sonar)
	await _esperar(0.5)

	# --- CA1: el contrato y los alcances ----------------------------------------------------------------
	var otro := Enemigo.new()
	var jefe := Enemigo.new()
	jefe.alcance_fijado = 20.0
	var fj := jugador.fijador
	_comprobar(is_equal_approx(fj.alcance_de(jefe), 20.0) and is_equal_approx(fj.alcance_de(otro), 9.0),
			"fijar_cristal: se fija al jefe a 20 m y al resto a 9 m", "%.1f / %.1f" % [fj.alcance_de(jefe), fj.alcance_de(otro)])
	_comprobar(is_equal_approx(fj.alcance_de(bajo), 12.0) and is_equal_approx(fj.alcance_de(alto), 14.0),
			"fijar_cristal: los cristales se fijan a 12 m (el bajo) y 14 m (el alto)")
	otro.free()
	jefe.free()
	_comprobar(bajo.is_in_group(&"fijables") and alto.is_in_group(&"fijables") and bajo.se_puede_fijar(),
			"fijar_cristal: los cristales están en el grupo «fijables» y se pueden fijar")
	# Lo que está a la espalda cuenta como más lejos: a 4 m de los dos, gana el que se tiene delante.
	_colocar(Vector3(0, 0, -3))
	jugador.orientar(Vector3.LEFT)
	await _esperar(0.6)
	var delante_bajo := fj.mas_cercano()
	jugador.orientar(Vector3.RIGHT)
	await _esperar(0.6)
	var delante_alto := fj.mas_cercano()
	_comprobar(delante_bajo == bajo and delante_alto == alto,
			"fijar_cristal: a la espalda cuenta como más lejos (gana el de delante)",
			"%s / %s" % [delante_bajo.name if delante_bajo else "-", delante_alto.name if delante_alto else "-"])
	_colocar(Vector3(0, 0, 6))
	jugador.fijado = null

	# --- CA7: latido, aro y zumbido ---------------------------------------------------------------------
	_comprobar(is_equal_approx(alto.periodo_actual(), 2.0) and not alto.aro_visible() and alto.zumbido_db() == 0.0,
			"fijar_cristal: sin fijar late cada 2,0 s, sin aro y con el zumbido normal")
	jugador.fijado = alto
	await _esperar(0.4)
	await _foto("alto_fijado")
	_comprobar(is_equal_approx(alto.periodo_actual(), 0.8) and alto.aro_visible() and is_equal_approx(alto.zumbido_db(), 3.0),
			"fijar_cristal: fijado late cada 0,8 s, saca el aro y el zumbido sube 3 dB")
	jugador.fijado = null
	await _esperar(0.1)
	_comprobar(is_equal_approx(alto.periodo_actual(), 2.0) and not alto.aro_visible() and alto.zumbido_db() == 0.0,
			"fijar_cristal: al soltarlo vuelve a como estaba")
	alto.intensificar()
	_comprobar(is_equal_approx(alto.periodo_actual(), 1.0) and is_equal_approx(alto.brillo_base(), 1.6)
			and is_equal_approx(alto.hilo_intensidad, 1.5), "fijar_cristal: intensificado late cada 1,0 s, brilla ×1,6 y el hilo engorda ×1,5")
	alto.free()
	alto = null

	# --- El anillo vedado: no se puede pegar uno al plinto (desde ahí la bola nacería dentro de él) ---------
	_colocar(Vector3(4, 0, 1.5))
	_mover(Vector3(0, 0, -1))
	await _esperar(2.0)
	_mover(Vector3.ZERO)
	var cerca := jugador.global_position.z - (-3.0 + 1.2)  # m hasta la cara sur del plinto
	_comprobar(cerca >= 0.9, "fijar_cristal: el caballero no puede acercarse a menos de 0,9 m del plinto", "%.2f m" % cerca)

	# --- Armas: túnica y bastón para el fuego ------------------------------------------------------------
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)

	# --- CA3: el alto, fijado, desde cualquier punto ----------------------------------------------------
	var puntos: Array[Vector3] = [Vector3(4, 0, -0.3), Vector3(4, 0, -5.7), Vector3(1.3, 0, -3), Vector3(6.7, 0, -3),
			Vector3(-5, 0, 6), Vector3(4, 0, 10.4)]
	for p in puntos:
		var c := _nuevo_alto()
		var d := Vector2(p.x - c.global_position.x, p.z - c.global_position.z).length()
		await _disparar(p, c, true)
		_comprobar(_rotos == 1 and _cae(c), "fijar_cristal: fijado el cristal alto desde %s (a %.1f m) la bola le llega y lo rompe" % [p, d],
				"roto %d, explosiones %d" % [_rotos, _explosiones])
		if not _cae(c):
			c.free()

	# --- CA4: sin fijar, la bola revienta contra el plinto y solo parpadea -----------------------------
	var c4 := _nuevo_alto()
	await _disparar(Vector3(4, 0, 3), c4, false)
	_comprobar(not _cae(c4) and _rotos == 0 and _explosiones >= 1 and _parpadeo_en_explosion,
			"fijar_cristal: sin fijar la bola revienta contra el plinto, el cristal solo parpadea y no se rompe",
			"roto %d, explosiones %d, parpadeó %s" % [_rotos, _explosiones, _parpadeo_en_explosion])
	_comprobar(c4.se_puede_fijar(), "fijar_cristal: y sigue entero y fijable")
	c4.free()

	# --- CA8: romperse ----------------------------------------------------------------------------------
	var c8 := _nuevo_alto()
	jugador.global_position = Vector3(4, 0, 8)
	jugador.fijado = c8
	_rotos = 0
	_vigilar(c8)
	var ref: WeakRef = weakref(c8)
	c8.romper()
	c8.romper()  # la segunda vez no hace nada
	await _esperar(0.3)
	_comprobar(_rotos == 1, "fijar_cristal: «roto» sale una sola vez", "salió %d" % _rotos)
	_comprobar(jugador.fijado == null or jugador.fijado != c8, "fijar_cristal: al romperse el fijador suelta el foco")
	await _esperar(2.2)
	_comprobar(ref.get_ref() == null, "fijar_cristal: el cristal roto se borra solo")
	var esquirlas := 0
	for n: Node in _muestra.get_children():
		if n is RigidBody3D:
			esquirlas += 1
	_comprobar(esquirlas == 0, "fijar_cristal: las esquirlas se deshacen y se borran", "%d quedan" % esquirlas)

	# --- CA6: el bajo, aunque no se fije --------------------------------------------------------------
	_rotos = 0
	_vigilar(bajo)
	jugador.fijado = null
	await _disparar(Vector3(-4, 0, 3), bajo, false, 4.0)
	_comprobar(_rotos == 1 and _cae(bajo), "fijar_cristal: el cristal bajo se rompe aunque no se fije", "roto %d" % _rotos)

	# --- CA5: la espada rebota en el bajo (se rehace uno nuevo) -----------------------------------------
	var b5 := _nuevo_bajo()
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	_colocar(b5.global_position + Vector3(0, 0, 1.0))
	jugador.fijado = null
	jugador.orientar(Vector3.FORWARD)
	_rotos = 0
	_aceros = 0
	_vigilar(b5)
	await _esperar(0.4)
	var antes := jugador.global_position
	await _pulsar(&"atacar")
	await _foto("espada_rebota")
	await _esperar(1.0)
	_comprobar(_aceros >= 1 and not _cae(b5) and _rotos == 0,
			"fijar_cristal: con la espada el cristal bajo no se rompe y avisa del acero", "aceros %d, roto %d" % [_aceros, _rotos])
	_comprobar(jugador.global_position.z > antes.z + 0.15, "fijar_cristal: y el caballero rebota (hacia atrás)",
			"z %.2f → %.2f" % [antes.z, jugador.global_position.z])
	_terminar()


func _nuevo_alto() -> CristalDrazgo:
	var c := (load("res://escenas/cristal_drazgo.tscn") as PackedScene).instantiate() as CristalDrazgo
	c.escala = 1.0
	c.altura_centro = 3.6
	c.alcance_fijado = 14.0
	c.position = _muestra.PLINTO_C
	_muestra.add_child(c)
	return c


func _nuevo_bajo() -> CristalDrazgo:
	var c := (load("res://escenas/cristal_drazgo.tscn") as PackedScene).instantiate() as CristalDrazgo
	c.escala = 1.25
	c.altura_centro = 1.3
	c.alcance_fijado = 12.0
	c.position = _muestra.PILA_C
	_muestra.add_child(c)
	return c


## Vigila a «c»: cuenta su «roto» y su «golpeado_con_acero».
func _vigilar(c: CristalDrazgo) -> void:
	_vigilado = c
	c.roto.connect(func() -> void: _rotos += 1)
	c.golpeado_con_acero.connect(func() -> void: _aceros += 1)


## Coloca al caballero en «desde», de cara al cristal, y dispara una bola con el bastón (con el cristal fijado o sin fijar).
func _disparar(desde: Vector3, c: CristalDrazgo, fijando: bool, espera := 4.0) -> void:
	if c != _vigilado:
		_rotos = 0
		_vigilar(c)
	_explosiones = 0
	_parpadeo_en_explosion = false
	_colocar(desde)
	jugador.mana = 3
	jugador.fijado = c if fijando else null
	var hacia := c.global_position - desde
	hacia.y = 0.0
	jugador.orientar(hacia)
	await _esperar(0.4)
	_vigilado = c
	_a_tiro_comprobado = fijando and jugador.fijador.a_tiro().has(c)
	if fijando:
		_comprobar(_a_tiro_comprobado, "fijar_cristal:   (a tiro) el fijador lo tiene a tiro desde %s" % desde)
	await _pulsar(&"atacar")
	await _esperar(0.12)
	await _foto("disparo")
	var t := 0.0
	while t < espera and not _cae(c):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _esperar(0.3)


var _a_tiro_comprobado := false


func _al_sonar(evento: StringName) -> void:
	if evento == &"fuego_explota":
		_explosiones += 1
		if is_instance_valid(_vigilado) and _vigilado.parpadeando():
			_parpadeo_en_explosion = true


## ¿Ya se ha roto (o se ha borrado)? Un cristal roto se libera solo: no se le puede preguntar nada.
func _cae(c: Variant) -> bool:
	return not is_instance_valid(c) or (c as CristalDrazgo).esta_roto()
