extends "res://pruebas/piloto/piloto.gd"
## Poblado de la aldea (tarea mejorar-aldeanos): los 21 vecinos viven sus oficios. Comprueba los datos (cada clip y cada
## puesto que pide un perfil existe), que se reparten los puestos sin pasarse del aforo, que van a trabajar y vuelven,
## que charlan de dos en dos, que una reacción del caballero o una muerte sueltan el puesto y que nadie sale de la aldea.
## Con --capturas, fotos del poblado.


func inicio() -> Vector3:
	return Vector3(-1.5, 0, -14.0)  # en el pasillo, lejos de todos


func guion() -> void:
	Controles.forzado = true
	var aldeanos := get_parent().get_node(^"Aldeanos")
	var poblado := get_parent().get_node(^"PobladoAldea")
	var vida := poblado.get_node(^"VidaAldea") as VidaAldea
	var gente: Array[Aldeano] = []
	for n: Node in aldeanos.get_children():
		gente.append(n as Aldeano)
	# 1. Datos: clips y puestos que piden los perfiles
	var tipos_de_puesto := {}
	for n: Node in get_tree().get_nodes_in_group(&"puestos"):
		tipos_de_puesto[(n as Puesto).tipo] = true
	var clips_que_faltan: Array[String] = []
	var puestos_que_faltan: Array[String] = []
	for a: Aldeano in gente:
		for act: ActividadAldeano in a.perfil.actividades:
			for clip: StringName in [act.clip, act.clip_entrada, act.clip_salida]:
				if clip != &"" and not a._ap.has_animation(clip):
					clips_que_faltan.append("%s: %s" % [a.perfil.tipo, clip])
			if act.puesto != &"" and not tipos_de_puesto.has(act.puesto):
				puestos_que_faltan.append("%s: %s" % [a.perfil.tipo, act.puesto])
		for clip: StringName in [&"reposo", &"caminar", &"correr", &"reverencia", &"asustarse", &"recibir_dano", &"caer_bocabajo", &"saludar"]:
			if not a._ap.has_animation(clip):
				clips_que_faltan.append("%s: %s" % [a.perfil.tipo, clip])
	_comprobar(clips_que_faltan.is_empty(), "poblado: cada perfil usa clips que su modelo trae", ", ".join(clips_que_faltan))
	_comprobar(puestos_que_faltan.is_empty(), "poblado: cada perfil pide puestos que el poblado tiene", ", ".join(puestos_que_faltan))
	_comprobar(gente.size() == 21 and tipos_de_puesto.size() >= 10, "poblado: veintiún vecinos y puestos de al menos diez tipos",
			"%d vecinos, %d tipos de puesto" % [gente.size(), tipos_de_puesto.size()])
	await _foto("poblado")

	_vigilar_saltos()
	# 2. Oficios: todos en fase de trabajo y listos para elegir
	for a: Aldeano in gente:
		a._fase = PlanRutina.Fase.TRABAJO
		a._t_fase = 1000.0
		a._t_siguiente = randf_range(0.1, 1.5)
	var vistos := {}
	var max_trabajando := 0
	var aforo_roto := ""
	var fuera := ""
	var anterior := {}
	var parado := {}
	var atascado := ""
	for i in 22 * 60:
		await get_tree().physics_frame
		var trabajando := 0
		for a: Aldeano in gente:
			vistos[a.estado] = true
			if a.estado == Aldeano.Estado.TRABAJANDO:
				trabajando += 1
			if Nivel.zona_en(a.global_position) != &"aldea":
				fuera = "%s en %s" % [a.name, a.global_position]
		max_trabajando = maxi(max_trabajando, trabajando)
		if i % 60 == 0:
			for a: Aldeano in gente:
				var sigue: bool = a.estado == Aldeano.Estado.IR_A_PUESTO and anterior.has(a) and a.global_position.distance_to(anterior[a]) < 0.15
				parado[a] = parado.get(a, 0) + 1 if sigue else 0
				if parado[a] >= 3:
					atascado = "%s en %s" % [a.name, a.global_position]
				anterior[a] = a.global_position
		for p: Variant in vida._reservas:
			if (vida._reservas[p] as Array).size() > (p as Puesto).aforo:
				aforo_roto = "%s %d" % [(p as Puesto).tipo, (vida._reservas[p] as Array).size()]
	await _foto("trabajando")
	_comprobar(vistos.has(Aldeano.Estado.IR_A_PUESTO) and vistos.has(Aldeano.Estado.TRABAJANDO),
			"poblado: los vecinos van a su puesto y trabajan", str(vistos.keys()))
	_comprobar(max_trabajando >= 6, "poblado: a la vez trabajan varios vecinos", "%d" % max_trabajando)
	_comprobar(aforo_roto == "", "poblado: ningún puesto pasa de su aforo", aforo_roto)
	_comprobar(fuera == "", "poblado: nadie sale de la aldea", fuera)
	_comprobar(atascado == "", "poblado: ningún vecino se queda enganchado yendo a su puesto", atascado)
	var sentados := 0
	var en_su_sitio := true
	for a: Aldeano in gente:
		if a.estado == Aldeano.Estado.TRABAJANDO and a._puesto:
			if (a._puesto.global_position - a.global_position).length() > 0.6:
				en_su_sitio = false
	_comprobar(en_su_sitio, "poblado: quien trabaja en un puesto está en él")

	# 3. Reacción: el caballero se acerca con la coraza a quien trabaja en un puesto → reverencia y suelta el puesto
	var obrero: Aldeano = null
	for a: Aldeano in gente:
		if a.estado == Aldeano.Estado.TRABAJANDO and a._puesto and a.perfil.tipo != &"guardia" and not a.perfil.se_cuadra:
			obrero = a
			break
	_comprobar(obrero != null, "poblado: (preparación) alguien trabaja en un puesto")
	if obrero:
		var puesto := obrero._puesto
		_colocar(obrero.global_position + Vector3(0, 0, 1.0))
		await _esperar(0.5)
		_comprobar(obrero.estado == Aldeano.Estado.REVERENCIA, "poblado: con la coraza, quien trabaja deja el puesto y hace la reverencia",
				Aldeano.Estado.keys()[obrero.estado])
		_comprobar(vida._reservas.get(puesto, []).find(obrero) == -1, "poblado: y suelta el puesto")
		# 4. Muerte a mitad de oficio: suelta el puesto
		await _sacar_armas()
		obrero.recibir_golpe(Golpe.new(jugador.global_position, 1.0, 1))
		obrero.recibir_golpe(Golpe.new(jugador.global_position, 1.0, 1))
		await _esperar(0.5)
		_comprobar(obrero.estado == Aldeano.Estado.MUERTO and vida._reservas.get(puesto, []).find(obrero) == -1,
				"poblado: muerto, no ocupa ningún puesto")
	_colocar(inicio())
	await _esperar(1.0)

	# 5. Charlas: todos en fase de charla → se forman parejas de dos que se encaran y se turnan
	for a: Aldeano in gente:
		if a.esta_vivo() and not a.hostil:
			a._abandonar_actividad()
			if a.estado != Aldeano.Estado.RUTINA:
				a._terminar()
			a._fase = PlanRutina.Fase.CHARLA
			a._t_fase = 1000.0
			a._ultima = &""
			a._t_siguiente = randf_range(0.1, 1.0)
	var parejas_vistas := 0
	var mal_emparejadas := ""
	var hablando := false
	for _i in 20 * 60:
		await get_tree().physics_frame
		var charlando: Array[Aldeano] = []
		for a: Aldeano in gente:
			if a.estado == Aldeano.Estado.CHARLANDO:
				charlando.append(a)
		for a: Aldeano in charlando:
			if a._pareja == null or a._pareja._pareja != a:
				mal_emparejadas = a.name
			elif a.anim.accion == &"hablar":
				hablando = true
		parejas_vistas = maxi(parejas_vistas, charlando.size() / 2)
	await _foto("charla")
	_comprobar(parejas_vistas >= 1 and mal_emparejadas == "", "poblado: charlan de dos en dos, cada uno con su pareja",
			"%d parejas, mal: %s" % [parejas_vistas, mal_emparejadas])
	_comprobar(hablando, "poblado: en la charla, uno habla")
	if _capturas != "":  # fotos del poblado desde varios rincones (ver arte/previews/aldeano/godot/)
		for lugar: Array in [["oeste", Vector3(-15.0, 0, -21.0)], ["centro", Vector3(0.0, 0, -22.0)], ["este", Vector3(13.5, 0, -22.0)]]:
			_colocar(lugar[1])
			await _esperar(2.5)
			await _foto(lugar[0])
	_comprobar_sin_saltos("poblado")
	_cada_uno_su_color(gente)
	await _a_saltos(gente)
	await _kit()
	if DisplayServer.get_name() != "headless":  # solo con ventana: fps con los 21 vecinos a la vista (tarea mejora-modelos-comunes, CA4)
		await _rendimiento()
	_terminar()


## Tarea kit-poblado: el decorado comparte un material, no trae luces, partículas ni `_process`, lo pequeño no da sombra,
## y el caballero cruza la aldea andando y llega a cada rincón sin engancharse.
func _kit() -> void:
	var kit := get_parent().get_node(^"PobladoAldea/KitPoblado")
	var materiales := {}
	var con_sombra := 0
	var sin_sombra := 0
	var mal: Array[String] = []
	for n: Node in kit.find_children("*", "", true, false):
		if n is Light3D or n is GPUParticles3D or n is CPUParticles3D or n.is_processing() or n.is_physics_processing():
			mal.append(String(n.name))
		var g := n as GeometryInstance3D
		if g == null:
			continue
		materiales[g.material_override] = true
		var pequena := String(g.name).ends_with("_pequenas") or String(g.name) in ["Repetidas_mata", "Repetidas_piedras"]
		if pequena != (g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF):
			mal.append("%s: sombra cambiada" % g.name)
		if pequena:
			sin_sombra += 1
		else:
			con_sombra += 1
	_comprobar(materiales.size() == 1 and materiales.has(KitPoblado.material()), "poblado: todo el decorado comparte un material",
			"%d" % materiales.size())
	_comprobar(mal.is_empty() and sin_sombra > 0 and con_sombra > 0, "poblado: sin luces, partículas ni procesos; lo pequeño, sin sombra",
			", ".join(mal))
	# los vecinos no cuentan aquí: se miran los choques del decorado
	for a: Node in get_parent().get_node(^"Aldeanos").get_children():
		(a as Aldeano).collision_layer = 0
	var ruta := [Vector2(-1.3, -19.5), Vector2(-1.9, -22.2), Vector2(-2.0, -21.8), Vector2(-6.0, -21.2), Vector2(-8.9, -22.4),
			Vector2(-12.5, -21.4), Vector2(-13.3, -20.6), Vector2(-16.0, -21.0), Vector2(-17.4, -19.6), Vector2(-16.0, -21.0),
			Vector2(-12.0, -21.4), Vector2(-6.0, -21.2), Vector2(-1.9, -20.6), Vector2(0.0, -20.6), Vector2(2.0, -20.0),
			Vector2(3.0, -21.6), Vector2(6.0, -21.6), Vector2(6.8, -18.9), Vector2(6.0, -21.6), Vector2(8.6, -22.3),
			Vector2(12.0, -21.8), Vector2(14.0, -21.6), Vector2(17.0, -21.2), Vector2(12.0, -21.8), Vector2(7.0, -21.6),
			Vector2(3.0, -21.8), Vector2(1.4, -24.0), Vector2(0.6, -26.0), Vector2(0.0, -28.8)]
	_colocar(Vector3(-1.5, 0, -16.0))
	await _esperar(0.3)
	var atasco := ""
	for p: Vector2 in ruta:
		var destino := Vector3(p.x, 0, p.y)
		await _ir_a(destino, 0.5, 8.0)
		var falta := Vector2(jugador.global_position.x, jugador.global_position.z).distance_to(p)
		if falta > 0.7:
			atasco = "no llega a %s: se queda en %s" % [p, jugador.global_position]
			break
	Controles.movimiento_forzado = Vector3.ZERO
	_comprobar(atasco == "", "poblado: el caballero cruza la aldea y llega a cada rincón sin engancharse", atasco)
	await _foto("recorrido")


## Cada vecino, con su color de ropa en todas sus mallas.
func _cada_uno_su_color(gente: Array[Aldeano]) -> void:
	var mal: Array[String] = []
	var vistos := 0
	for a: Aldeano in gente:
		if a.color_ropa.a <= 0.0:
			continue
		for mi: MeshInstance3D in a.modelo.find_children("*", "MeshInstance3D", true, false):
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				vistos += 1
				var tinte: Variant = mi.get_instance_shader_parameter(&"tinte_ropa")
				if not (tinte is Color) or not (tinte as Color).is_equal_approx(a.color_ropa):
					mal.append("%s %s" % [a.name, mi.name])
	_comprobar(vistos > 0 and mal.is_empty(), "poblado: cada vecino lleva su color de ropa", ", ".join(mal))


## Tarea aligerar-vecinos: fuera de pantalla, en su rutina, se anima a saltos; a la vista o reaccionando, en cada
## fotograma desde el mismo instante.
func _a_saltos(gente: Array[Aldeano]) -> void:
	jugador.camara.forzar_nivel(CamaraIso.Zoom.CERCA)
	_colocar(Vector3(-15.0, 0, -21.0))
	await _esperar(1.0)
	var pasos := {}
	for a: Aldeano in gente:
		pasos[a] = 0
		var arbol := a.modelo.find_children("*", "AnimationTree", true, false)[0] as AnimationTree
		arbol.mixer_applied.connect(func() -> void: pasos[a] += 1)
	# solo cuentan los que se quedan dentro o fuera (y en su rutina) durante todo el segundo
	var siempre_fuera := {}
	var siempre_dentro := {}
	for a: Aldeano in gente:
		siempre_fuera[a] = a.esta_vivo()
		siempre_dentro[a] = a.esta_vivo()
	for _i in 60:
		await get_tree().physics_frame
		for a: Aldeano in gente:
			var dentro := a.en_pantalla()
			siempre_fuera[a] = siempre_fuera[a] and not dentro and a._puede_ir_a_saltos()
			siempre_dentro[a] = siempre_dentro[a] and dentro and a._puede_ir_a_saltos()
	var lejos: Array[Aldeano] = []
	var cerca: Array[Aldeano] = []
	for a: Aldeano in gente:
		if siempre_fuera[a]:
			lejos.append(a)
		elif siempre_dentro[a]:
			cerca.append(a)
	var mal: Array[String] = []
	for a: Aldeano in lejos:
		if pasos[a] < 6 or pasos[a] > 12:
			mal.append("%s fuera: %d pasos en 1 s" % [a.name, pasos[a]])
	for a: Aldeano in cerca:
		if pasos[a] < 45:
			mal.append("%s a la vista: %d pasos en 1 s" % [a.name, pasos[a]])
	_comprobar(lejos.size() >= 3 and not cerca.is_empty() and mal.is_empty(),
			"poblado: fuera de pantalla se anima a unos 8 Hz y a la vista, en cada fotograma",
			"%d fuera, %d a la vista; %s" % [lejos.size(), cerca.size(), ", ".join(mal)])
	if lejos.size() >= 2:
		var asustado := lejos[0]
		asustado._reaccionar(Aldeano.Estado.SUSTO, &"asustarse", &"", Vector3.BACK)
		await get_tree().physics_frame
		await get_tree().physics_frame
		_comprobar(asustado.anim.intervalo == 0.0, "poblado: quien reacciona fuera de pantalla va a ritmo completo")
		var otro := lejos[1]
		_colocar(otro.global_position + Vector3(0.0, 0.0, 2.5))
		await get_tree().physics_frame
		await get_tree().physics_frame
		_comprobar(otro.en_pantalla() and otro.anim.intervalo == 0.0, "poblado: al entrar en pantalla, ritmo completo al instante")
	jugador.camara.soltar_nivel()


## 5 s en el centro de la aldea, con los 21 vecinos cerca; el fotograma más lento también cuenta.
func _rendimiento() -> void:
	_colocar(Vector3(0.0, 0, -22.0))
	await _esperar(1.0)
	var fotogramas := 0
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < 5000000:
		await get_tree().process_frame
		fotogramas += 1
	var medios := fotogramas * 1e6 / (Time.get_ticks_usec() - t0)
	var detalle := "%.0f fps de media, ventana de %s" % [medios, DisplayServer.window_get_size()]
	print("poblado · rendimiento: ", detalle)
	_comprobar(medios >= 59.5, "poblado: ≥ 60 fps en la aldea con los 21 vecinos", detalle)
