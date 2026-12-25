extends "res://pruebas/piloto/piloto.gd"
## Equipo: menú, reglas de equipo, maná y bola de fuego, velocidad por equipo.


func guion() -> void:
	Controles.forzado = true
	_quitar_sigilo()  # coloca enemigos a mano y no prueba la detección (ver guion sigilo)
	for par: Array in [[&"equipo", KEY_I], [&"atacar", KEY_J]]:
		var ev := InputEventKey.new()
		ev.physical_keycode = par[1]
		InputMap.action_add_event(par[0], ev)
	for par: Array in [[&"ui_down", KEY_DOWN], [&"ui_right", KEY_RIGHT], [&"ui_left", KEY_LEFT]]:
		var ev := InputEventKey.new()
		ev.physical_keycode = par[1]
		InputMap.action_add_event(par[0], ev)
	_apartar(get_parent().get_node(^"Esqueleto3") as Enemigo)
	_apartar(get_parent().get_node(^"Arquero") as Enemigo)
	for n: String in ["Cripta/Quieto", "Cripta/Vigia"]:  # a menos de 9 m de aquí, tras el muro: el fijado los cogería
		_apartar(get_parent().get_node(NodePath(n)) as Enemigo)
	var e1 := get_parent().get_node(^"Esqueleto") as Esqueleto
	var e2 := get_parent().get_node(^"Esqueleto2") as Esqueleto
	for e: Esqueleto in [e1, e2]:
		e.ataca = false
		e.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE  # desactivado, pero sigue en la física
		e.process_mode = Node.PROCESS_MODE_DISABLED  # quietos y sin guardia, para medir daño y radio
	e1.global_position = Vector3(0.6, 0, 2.2)
	e2.global_position = Vector3(0.6, 0, 3.8)  # a 1,6 m de e1: fuera del radio antiguo (1 m), dentro del nuevo (1,5 m)
	jugador.global_position = Vector3(-2.6, 0, 2.2)
	jugador.reset_physics_interpolation()
	await _esperar(0.6)
	_eq("al empezar (coraza: 4 rombos)")
	_comprobar(jugador.vida == 4 and jugador.vida_max() == 4, "equipo: con la coraza empieza con 4 rombos")
	await _foto("caballero")
	# 1. Menú: I abre y pausa; → en vestimenta pone la túnica (espada y escudo se guardan)
	await _tecla(KEY_I)
	print("equipo: I -> pausado %s, foco en %s" % [get_tree().paused, (get_viewport().gui_get_focus_owner() as Button).text])
	_comprobar(get_tree().paused, "equipo: I abre el menú y pausa")
	await _foto("menu_coraza")
	await _tecla(KEY_RIGHT)
	_eq("→ túnica")
	_comprobar(jugador.equipo.vestimenta == Equipo.TUNICA and jugador.equipo.arma == Equipo.NADA
			and jugador.equipo.defensa == Equipo.NADA and jugador.vida == 3, "equipo: la túnica guarda espada y escudo y deja 3 rombos")
	_comprobar_ropa("con la túnica (menú)")
	await _foto("menu_tunica")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_RIGHT)
	_eq("↓ → arma (se salta la espada)")
	_comprobar(jugador.equipo.arma == Equipo.BASTON, "equipo: con la túnica, el menú se salta la espada")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_RIGHT)
	_eq("↓ → defensa (escudo no compatible: sigue vacía)")
	_comprobar(jugador.equipo.defensa == Equipo.NADA, "equipo: con la túnica no se puede poner el escudo")
	await _foto("menu_tunica_baston")
	# El piloto borró los controles reales; para esta prueba se devuelve el círculo / B a «volver».
	var circulo := InputEventJoypadButton.new()
	circulo.button_index = JOY_BUTTON_B
	circulo.device = -1
	InputMap.action_add_event(&"volver", circulo)
	await _boton_mando(JOY_BUTTON_B)
	InputMap.action_erase_events(&"volver")
	print("equipo: círculo / B -> menú abierto %s, pausado %s" % [get_tree().get_first_node_in_group(&"interfaz")._equipo.visible, get_tree().paused])
	_comprobar(not get_tree().get_first_node_in_group(&"interfaz")._equipo.visible and not get_tree().paused,
			"equipo: círculo / B cierra el menú")
	# Start abre el menú en la demo, que ofrece todo como siempre (tutorial-v1). Y ya no lo abre: cura
	# (curar-tutorial-esperanza-menus).
	_comprobar(jugador.equipo.obtenidas.size() == 5, "equipo: en la demo se tienen todas las piezas")
	_restaurar_eventos(&"equipo")
	_restaurar_eventos(&"interactuar")
	_restaurar_eventos(&"curar")
	var menu: Control = get_tree().get_first_node_in_group(&"interfaz")._equipo
	await _boton_mando(JOY_BUTTON_Y)
	_comprobar(not menu.visible, "equipo: Y ya no abre el menú")
	await _boton_mando(JOY_BUTTON_START)
	_comprobar(menu.visible, "equipo: en la demo, Start abre el menú")
	await _boton_mando(JOY_BUTTON_START)
	_comprobar(not menu.visible and not get_tree().paused, "equipo: y Start lo cierra")
	InputMap.action_erase_events(&"curar")
	InputMap.action_erase_events(&"interactuar")
	await _esperar(0.2)
	# 2. Sin arma, atacar no hace nada
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)
	await _pulsar(&"atacar")
	await _esperar(0.2)
	_eq("sin arma + atacar")
	_comprobar(jugador.estado == Jugador.Estado.LIBRE, "equipo: sin arma, atacar no hace nada")
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.BASTON)
	# 3. Bola de fuego hacia delante: da a e1 y la explosión alcanza a e2
	await _mirar_a(e1.global_position)
	var v1 := e1.vida
	var v2 := e2.vida
	await _pulsar(&"atacar")
	await _esperar(0.42)
	await _foto("bola_vuela")
	await _esperar(0.08)
	await _foto("bola_vuela_2")
	await _esperar(0.18)
	await _foto("explosion")
	await _esperar(0.6)
	print("equipo: bola hacia delante -> e1 %d→%d, e2 %d→%d (a %.2f m)" % [v1, e1.vida, v2, e2.vida,
			e1.global_position.distance_to(e2.global_position)])
	_comprobar(e1.vida == v1 - BolaFuego.DANO and e2.vida == v2 - BolaFuego.DANO,
			"equipo: la bola quita 2 al alcanzado y al de al lado (a 1,6 m)", "e1 %d→%d, e2 %d→%d" % [v1, e1.vida, v2, e2.vida])
	_eq("tras la 1.ª bola")
	# 4. Fijado: la bola va al fijado aunque se mire a otro lado
	await _pulsar(&"fijar")
	await _esperar(0.2)
	var f := jugador.fijado as Enemigo
	var vf := f.vida if f else -1
	_mover(Vector3(0, 0, 1) * 0.15)
	await _pulsar(&"atacar")
	_mover(Vector3.ZERO)
	await _esperar(1.2)
	print("equipo: fijado %s -> vida %d→%d" % [f.name if f else "-", vf, f.vida if f else -1])
	_comprobar(f != null and f.vida < vf, "equipo: la bola va al enemigo fijado")
	await _pulsar(&"fijar")
	# 5. Gastar el maná: tercera bola y luego chisporroteo sin maná
	await _pulsar(&"atacar")
	await _esperar(1.0)
	_eq("tercera bola")
	jugador.mana = 0  # la recarga (1 cada 3 s) ya habrá devuelto algo durante las esperas
	jugador._t_recarga = 0.0
	await _pulsar(&"atacar")
	await _esperar(0.1)
	_eq("sin maná + atacar (chisporroteo)")
	_comprobar(jugador.mana == 0, "equipo: sin maná no sale la bola")
	await _esperar(3.2)
	_eq("3,2 s después")
	_comprobar(jugador.mana == 1, "equipo: el maná recupera 1 punto en 3 s")
	# 7. Un esqueleto en guardia la para de frente. e1 cayó con la bola fijada: ya no se rearma solo (tarea
	#    mecanica-memorial), así que se le revive como lo haría el memorial.
	jugador.mana = 3
	e1.process_mode = Node.PROCESS_MODE_INHERIT
	e1.revivir()
	await _esperar(0.1)
	_comprobar(e1.esta_vivo(), "equipo: (preparación) el esqueleto caído vuelve a la vida (revivir)")
	e1.vida = 3
	e1.global_position = jugador.global_position + Vector3(2.4, 0, 0)
	e1.reset_physics_interpolation()
	await _esperar(1.5)
	await _pulsar(&"fijar")
	await _esperar(0.2)
	print("equipo: esqueleto en %s, mira al caballero %.2f" % [e1._estado_txt() if e1.has_method(&"_estado_txt") else Enemigo.Estado.keys()[e1.estado],
			e1.frente_visual().dot((jugador.global_position - e1.global_position).normalized())])
	await _pulsar(&"atacar")
	await _esperar(1.0)
	print("equipo: bola de frente contra la guardia (bloqueada: debe quitar 1) -> e1 3→%d; registro de explosiones: %s" % [e1.vida, BolaFuego.registro])
	_comprobar(e1.vida == 3 - BolaFuego.DANO_BLOQUEADA and not BolaFuego.registro.is_empty() and BolaFuego.registro.back().ends_with("bloqueado"),
			"equipo: parada con el escudo, la bola quita 1", "vida %d, registro %s" % [e1.vida, BolaFuego.registro])
	await _pulsar(&"fijar")
	_apartar(e1)
	_apartar(e2)
	# 8. Rompe escenario y no daña al caballero: bola contra una vasija a 1 m (la explosión, de 1,5 m de radio,
	#    le alcanza) y otra contra una caja a 2,5 m (las cajas 4 y 2 caen ya con la explosión de la vasija 5).
	jugador.mana = 3
	var caja := ^"Destructibles/Caja1"
	for c: Node in get_parent().get_node(^"Destructibles").get_children():
		if c.name.begins_with("Caja") and not c.is_queued_for_deletion() 				and (c as Node3D).global_position.distance_to(get_parent().get_node(^"Destructibles/Vasija5").global_position) > 3.0:
			caja = NodePath("Destructibles/" + c.name)
			break
	# La caja se aborda de lado y desde el centro de la sala (detrás está el foso, y por fuera, el borde: Caja1
	# está pegada al muro y acercarse por su izquierda dejaba al caballero fuera del suelo).
	var x_caja := (get_parent().get_node(caja) as Node3D).global_position.x
	for par: Array in [[^"Destructibles/Vasija5", Vector3(0, 0, 1.0)], [caja, Vector3(-signf(x_caja) * 2.5, 0, 0)]]:
		var d := get_parent().get_node_or_null(par[0]) as Destructible
		if not d:
			_comprobar(false, "equipo: %s seguía entera para probarla" % par[0])
			continue
		var pos := d.global_position
		jugador.global_position = pos + par[1]
		jugador.reset_physics_interpolation()
		await _esperar(0.3)
		await _mirar_a(pos)
		var vj := jugador.vida
		await _pulsar(&"atacar")
		await _esperar(1.0)
		print("equipo: bola a %s a %.1f m -> rota %s, vida caballero %d→%d" % [d.name if is_instance_valid(d) else par[0],
				(par[1] as Vector3).length(), not is_instance_valid(d) or d.is_queued_for_deletion() or d.esta_roto(), vj, jugador.vida])
		_comprobar((not is_instance_valid(d) or d.is_queued_for_deletion() or d.esta_roto()) and jugador.vida == vj,
				"equipo: la bola rompe %s a %.1f m sin herir al jugador" % [par[0].get_name(1), (par[1] as Vector3).length()])
	await _foto("hechicero")
	# 9. Coraza: con la vida llena (3/3) sube a 4; con 2/3 se queda en 2/4. Sin escudo no hay guardia.
	jugador.vida = 3
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	_eq("coraza con 3/3")
	_comprobar(jugador.vida == 4 and jugador.vida_max() == 4, "equipo: la coraza con 3/3 cura hasta 4/4")
	_comprobar_ropa("con la coraza")
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	_eq("túnica (recorta a 3)")
	_comprobar(jugador.vida == 3 and jugador.vida_max() == 3, "equipo: quitarse la coraza recorta a 3/3")
	_comprobar_ropa("con la túnica otra vez")
	jugador.vida = 2
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	_eq("coraza con 2/3")
	_comprobar(jugador.vida == 3 and jugador.vida_max() == 4, "equipo: la coraza con 2/3 conserva el daño (3/4)")
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	Input.action_press(&"defender")
	await _esperar(0.3)
	print("equipo: sin escudo, defender -> guardia %s" % jugador.guardia_alta)
	_comprobar(not jugador.guardia_alta, "equipo: sin escudo no hay guardia")
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	await _esperar(0.3)
	print("equipo: con escudo, defender -> guardia %s" % jugador.guardia_alta)
	_comprobar(jugador.guardia_alta, "equipo: con escudo hay guardia")
	Input.action_release(&"defender")
	await _esperar(0.3)
	# 9. Velocidad con enemigo fijado: de lado y hacia atrás igual que de frente; solo la guardia frena.
	# e1 sigue vivo (e2 cayó con la bola fijada); quieto (sin procesar) para que no ataque.
	const SITIO := Vector3(-1.0, 0, 2.2)  # suelo despejado: cada medida empieza aquí y recorre ~1,5 m
	e1.visible = true
	e1.add_to_group(&"enemigos")
	e1.add_to_group(&"fijables")
	e1.global_position = SITIO + Vector3(0, 0, -4.0)
	e1.reset_physics_interpolation()
	jugador.global_position = SITIO
	jugador.reset_physics_interpolation()
	await _esperar(0.2)
	jugador.fijado = null  # podía seguir fijado el esqueleto apartado en la prueba 7
	await _pulsar(&"fijar")
	await _esperar(0.2)
	var esperada := Equipo.VELOCIDAD_BASE * jugador.equipo.factor_velocidad()
	for caso: Array in [["de frente", Vector3(0, 0, -1), false], ["de lado", Vector3(1, 0, 0), false],
			["hacia atrás", Vector3(0, 0, 1), false], ["de lado con guardia", Vector3(-1, 0, 0), true]]:
		var v := await _medir_velocidad(SITIO, caso[1], caso[2], caso[0] == "de lado")
		print("equipo: fijado (%s) %s -> %.2f m/s (sin guardia se espera %.2f)" % [
				jugador.fijado.name if jugador.fijado else "NADIE", caso[0], v, esperada])
		var objetivo: float = esperada * (jugador.factor_guardia if caso[2] else 1.0)
		_comprobar(jugador.fijado != null and absf(v - objetivo) < 0.1, "equipo: fijado, %s a %.2f m/s" % [caso[0], objetivo],
				"%.2f m/s, fijado %s" % [v, jugador.fijado])
	await _pulsar(&"fijar")
	_apartar(e1)
	# 10. Velocidad según el equipo: base × (1 + modificadores); coraza −0,2, escudo −0,1, túnica 0.
	for combo: Array in [[Equipo.CORAZA, Equipo.ESCUDO], [Equipo.CORAZA, Equipo.NADA], [Equipo.TUNICA, Equipo.NADA]]:
		jugador.equipar(Equipo.Ranura.VESTIMENTA, combo[0])
		jugador.equipar(Equipo.Ranura.DEFENSA, combo[1])
		var v := await _medir_velocidad(SITIO, Vector3(-1, 0, 0), false)
		print("equipo: velocidad con %s + %s -> %.2f m/s (esperado %.2f = %.2f × %.1f)" % [combo[0],
				combo[1] if combo[1] else "nada", v, Equipo.VELOCIDAD_BASE * jugador.equipo.factor_velocidad(),
				Equipo.VELOCIDAD_BASE, jugador.equipo.factor_velocidad()])
		_comprobar(absf(v - Equipo.VELOCIDAD_BASE * jugador.equipo.factor_velocidad()) < 0.08,
				"equipo: velocidad con %s + %s" % [combo[0], combo[1] if combo[1] else "nada"], "%.2f m/s" % v)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	_eq("final")
	for ev: StringName in Sonidos.EVENTOS:
		print("sonido %s: %d archivos reales" % [ev, Sonidos.archivos_reales(ev)])
	Controles.forzado = false
	_terminar()


## Tarea mago-v2: cada vestimenta enseña su capa (mago_capa* con la túnica, capa_tela con la coraza) y nada de la otra;
## la cara del mago (material mago_vacio) es negra sin sombreado.
func _comprobar_ropa(cuando: String) -> void:
	var tunica := jugador.equipo.vestimenta == Equipo.TUNICA
	var capas_mago := 0
	var mal: Array[String] = []
	var cara_ok := false
	for n: Node in jugador.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var nombre := String(mi.name)
		if nombre.begins_with("mago_capa"):
			capas_mago += 1
			if mi.visible != tunica:
				mal.append(nombre)
		elif nombre.begins_with("capa"):
			if mi.visible == tunica:
				mal.append(nombre)
		elif (nombre.begins_with("yelmo") or nombre.begins_with("penacho") or nombre.begins_with("coraza")) and tunica and mi.is_visible_in_tree():
			mal.append(nombre)
		if nombre == "mago_unida":  # fundida: la cara son los vértices de tipo «hueco negro» (2)
			var bits: PackedFloat32Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM3]
			for k in range(3, bits.size(), 4):
				if int(bits[k]) % 4 == 2:
					cara_ok = true
					break
	print("equipo: ropa %s -> capas del mago %d, mal puestas %s, cara sin sombreado %s" % [cuando, capas_mago, mal, cara_ok])
	_comprobar(capas_mago >= 1 and mal.is_empty(), "equipo: cada vestimenta enseña su capa (%s)" % cuando, str(mal))
	_comprobar(cara_ok, "equipo: la cara del mago es negra sin sombreado (%s)" % cuando)
