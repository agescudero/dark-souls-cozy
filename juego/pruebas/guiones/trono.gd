extends "res://pruebas/piloto/piloto.gd"
## Sala del trono: se llega desde la zona de inicio por el pasillo de su muro derecho, y en ella pasean los cuatro
## personajes de la realeza (Deambulante) y el capitán de la guardia (nodo Guardia/Capitan, a escala 1,08; tarea
## capitan): andan y corren de verdad (se mueven y cambian de sitio), sin salir de la sala ni caerse. Los dos tronos
## son de madera (escenas trono_rey/trono_reina, no bloques de piedra del nivel) y tienen colisión: se puede subir al
## asiento y el respaldo no se atraviesa. La corte (nodo Corte; tarea sacerdote-curandero-oscuro) también pasea, cada
## uno a su escala, en la capa NEUTRALES y con sus tres clips; el hechicero oscuro lleva una luz violeta pegada a la
## llama de su bastón, que parpadea (y se queda quieta en pausa), y el hueco de su capucha es negro y sin luz. Saca fotos de la sala, de cerca, del capitán junto al
## caballero y de la corte. Los Rumes (nodo Rumes; tarea diseno-rumes): el anciano pasea como los demás y hace sus tres
## gestos parado en el sitio; la mujer y el artesano respiran sin moverse, y se paran con el juego en pausa.

const ESTRADO := 0.3  ## alto del estrado (Nivel.BLOQUES, estrado_2)
const ESCALA_CAPITAN := 1.08  ## capitan.tscn, nodo Modelo (tarea capitan)
const ASIENTOS := {&"TronoRey": 0.36, &"TronoReina": 0.34}  ## alto del asiento sobre el estrado (trono_v1.medidas)
## La corte (tarea sacerdote-curandero-oscuro): nombre del nodo → escala de su Modelo
const CORTE := {&"Sacerdote": 1.10, &"Curandero": 1.00, &"HechiceroOscuro": 1.12}
const CLIPS_CORTE: Array[StringName] = [&"reposo", &"caminar", &"correr"]


func inicio() -> Vector3:
	return Vector3(2.6, 0, 14.2)


func guion() -> void:
	Controles.forzado = true
	var nivel := get_parent()
	await _esperar(0.5)
	# 1. El pasillo: de la zona de inicio a la sala del trono
	_comprobar(Nivel.zona_en(jugador.global_position) == &"inicio", "trono: se sale desde la zona de inicio")
	await _ir_a(Vector3(4.8, 0, 14.2), 0.2, 4.0)
	_comprobar(Nivel.zona_en(jugador.global_position) == &"", "trono: el pasillo no es de ninguna zona",
			str(jugador.global_position))
	await _ir_a(Vector3(7.6, 0, 14.2), 0.2, 4.0)
	_comprobar(Nivel.zona_en(jugador.global_position) == &"trono", "trono: el pasillo lleva a la sala del trono",
			str(jugador.global_position))
	# 2. Los cuatro, en la sala
	var realeza: Array[Deambulante] = []
	for n: Node in nivel.get_node(^"Realeza").get_children():
		realeza.append(n as Deambulante)
	_comprobar(realeza.size() == 4, "trono: están el rey y la reina, en sus dos versiones", "%d" % realeza.size())
	# 2b. El capitán de la guardia (tarea capitan): junto a la entrada, en su propio nodo (no es de la realeza)
	var capitan := nivel.get_node_or_null(^"Guardia/Capitan") as Deambulante
	_comprobar(capitan != null, "trono: está el capitán de la guardia (Guardia/Capitan)")
	var paseantes: Array[Deambulante] = realeza.duplicate()
	if capitan != null:
		var escala := (capitan.get_node(^"Modelo") as Node3D).scale.x
		_comprobar(absf(escala - ESCALA_CAPITAN) < 0.001, "trono: el capitán va a escala %.2f" % ESCALA_CAPITAN,
				"%.3f" % escala)
		paseantes.append(capitan)
	paseantes.append_array(_corte(nivel))
	var anciano := await _rumes(nivel)
	if anciano != null:
		paseantes.append(anciano)
	await _llama(nivel)
	var inicio_pos: Array[Vector3] = []
	var recorrido: Array[float] = []
	var vel_max: Array[float] = []
	for d in paseantes:
		_comprobar(d.zona == &"trono", "trono: %s pertenece a la sala" % d.name, String(d.zona))
		# pausas cortas, para que en 10 s haya varios tramos (por defecto, entre 1,5 y 4 s)
		d.pausa = Vector2(0.3, 0.8)
		d.prob_gesto = 0.0  # los gestos se han probado aparte
		inicio_pos.append(d.global_position)
		recorrido.append(0.0)
		vel_max.append(0.0)
	# 3. Pasean: se van moviendo durante unos segundos (andando y, alguno, corriendo)
	var antes := paseantes.map(func(d: Deambulante) -> Vector3: return d.global_position)
	var fuera := ""
	for i in 600:  # 10 s
		for k in paseantes.size():
			var d := paseantes[k]
			recorrido[k] += (d.global_position - (antes[k] as Vector3)).length()
			vel_max[k] = maxf(vel_max[k], Vector2(d.velocity.x, d.velocity.z).length())
			antes[k] = d.global_position
			if Nivel.zona_en(d.global_position) != &"trono" or d.global_position.y < -0.3:
				fuera = "%s en %s" % [d.name, d.global_position]
		if i == 240:
			await _foto("sala")
		await get_tree().physics_frame
	for k in paseantes.size():
		var d := paseantes[k]
		print("trono: %s recorrió %.1f m (tramos %d, velocidad máxima %.2f m/s)" % [d.name, recorrido[k], d.tramos,
				vel_max[k]])
		_comprobar(recorrido[k] > 1.5 and d.tramos >= 2, "trono: %s pasea" % d.name,
				"%.1f m en %d tramos" % [recorrido[k], d.tramos])
	_comprobar(fuera == "", "trono: nadie sale de la sala ni se cae", fuera)
	# 4. Los tronos: de madera, con colisión
	await _tronos(nivel)
	# 5. De cerca, para ver los modelos
	var cam := get_viewport().get_camera_3d() as CamaraIso
	cam.manual = true  # las fotos fijan el tamaño a mano (sin esto, el zoom lo devolvería al de su nivel)
	cam.size = 3.2
	_colocar(Vector3(8.6, 0, 4.6))
	await _esperar(1.5)
	await _foto("de_cerca")
	cam.size = 5.5
	_colocar(Vector3(8.6, 0, 3.4))
	await _esperar(1.5)
	await _foto("estrado")
	cam.size = 3.6
	_colocar(Vector3(10.2, 0.3, -1.7))
	await _esperar(1.5)
	await _foto("tronos")
	cam.size = 4.0  # el capitán pasea a 2 m de su sitio: sale en la foto, junto al caballero (para compararlos)
	_colocar(Vector3(8.0, 0, 13.4))
	await _esperar(1.5)
	await _foto("capitan")
	cam.size = 4.2
	_colocar(Vector3(8.6, 0, 5.8))
	await _esperar(1.5)
	await _foto("corte")
	cam.size = 3.0  # el hechicero oscuro, de cerca: la luz violeta de la llama sobre su túnica
	_colocar(Vector3(7.4, 0, 15.6))
	await _esperar(1.5)
	await _foto("hechicero_oscuro")
	# los Rumes, uno a uno, con el caballero al lado en la pantalla (para comparar tamaños)
	for r: Array in [["rume_anciano", "Anciano", -0.75], ["rume_mujer", "Mujer", 0.75], ["rume_artesano", "Artesano", -0.75]]:
		cam.size = 3.4
		var rume := nivel.get_node(NodePath("Rumes/" + (r[1] as String))) as Node3D
		rume.process_mode = Node.PROCESS_MODE_DISABLED  # quieto para la foto
		_colocar(rume.global_position + Vector3(1, 0, -1) * (r[2] as float))
		await _esperar(1.5)
		await _foto(r[0] as String)
	_terminar()


## Los Rumes: los tres en su nodo y en NEUTRALES. El anciano hace cada gesto sin moverse, lo acaba y vuelve al reposo; la
## mujer y el artesano respiran (la cabeza se mueve), no cambian de sitio y en pausa se quedan quietos.
func _rumes(nivel: Node) -> Deambulante:
	var anciano := nivel.get_node_or_null(^"Rumes/Anciano") as Deambulante
	_comprobar(anciano != null, "trono: el anciano Rume está y es un Deambulante")
	for nombre: String in ["Mujer", "Artesano"]:
		var f := nivel.get_node_or_null(NodePath("Rumes/" + nombre)) as Figurante
		_comprobar(f != null, "trono: %s Rume es un Figurante" % nombre)
		if f == null:
			continue
		_comprobar(f.collision_layer == Capas.NEUTRALES, "trono: %s está en la capa NEUTRALES" % nombre)
		var ap := f.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		await _esperar(2.3)  # más de una vuelta del clip (2 s): si no fuera en bucle, ya se habría parado
		var antes := ap.current_animation_position if ap.is_playing() else -1.0
		await _esperar(0.3)
		var luego := ap.current_animation_position if ap.is_playing() else -1.0
		_comprobar(antes >= 0.0 and not is_equal_approx(antes, luego), "trono: %s respira en bucle" % nombre,
				"%.2f → %.2f" % [antes, luego])
		get_tree().paused = true
		antes = ap.current_animation_position if ap.is_playing() else -1.0
		for i in 20:
			await get_tree().process_frame
		luego = ap.current_animation_position if ap.is_playing() else -1.0
		get_tree().paused = false
		_comprobar(is_equal_approx(antes, luego), "trono: en pausa, %s no respira" % nombre, "%.2f → %.2f" % [antes, luego])
	if anciano == null:
		return null
	_comprobar(anciano.collision_layer == Capas.NEUTRALES, "trono: el anciano está en la capa NEUTRALES")
	_comprobar(anciano.gestos.size() == 3, "trono: el anciano tiene tres gestos", str(anciano.gestos))
	# al pararse hace uno por su cuenta
	anciano.prob_gesto = 1.0
	anciano._parar()
	_comprobar(anciano.estado == Deambulante.Estado.GESTO and anciano.gesto in anciano.gestos,
			"trono: el anciano hace un gesto al empezar una pausa", String(anciano.gesto))
	for clip in anciano.gestos:
		anciano.hacer_gesto(clip)
		await _esperar(0.6)
		var sitio := anciano.global_position
		_comprobar(anciano.anim.accion == clip, "trono: el anciano hace «%s»" % clip, String(anciano.anim.accion))
		_comprobar(anciano.estado == Deambulante.Estado.GESTO, "trono: y no echa a andar mientras («%s»)" % clip)
		var t := 0.0
		while anciano.estado == Deambulante.Estado.GESTO and t < 5.0:
			if clip == &"magia" and t < 0.2:
				await _foto("rume_magia")
			await _esperar(0.1)
			t += 0.1
		_comprobar(t < 3.5 and anciano.anim.accion == &"", "trono: acaba «%s» y lo suelta" % clip, "%.1f s" % t)
		_comprobar(anciano.global_position.distance_to(sitio) < 0.05, "trono: «%s» lo hace en el sitio" % clip)
	return anciano


## El hechicero oscuro: su luz (LuzLlama) sigue al nodo «llama» del modelo, parpadea con el tiempo y no cambia con el
## juego en pausa; el material del hueco de la capucha se importa sin luz (importar_personaje.gd, «*_vacio»).
func _llama(nivel: Node) -> void:
	var oscuro := nivel.get_node_or_null(^"Corte/HechiceroOscuro")
	if oscuro == null:
		return
	var luz := oscuro.find_children("*", "OmniLight3D", true, false)
	_comprobar(luz.size() == 1, "trono: el hechicero oscuro lleva una luz", "%d" % luz.size())
	var llama := oscuro.find_child("llama", true, false) as Node3D
	_comprobar(llama != null, "trono: el modelo del hechicero oscuro tiene el nodo llama")
	if luz.size() != 1 or llama == null:
		return
	var l := luz[0] as OmniLight3D
	await _esperar(0.2)
	var d := l.global_position.distance_to(llama.global_position)
	_comprobar(d < 0.05, "trono: la luz va pegada a la llama", "%.3f m" % d)
	var energias: Array[float] = []
	for i in 6:
		energias.append(l.light_energy)
		await _esperar(0.2)
	_comprobar(energias.max() - energias.min() > 0.05, "trono: la luz de la llama parpadea", str(energias))
	get_tree().paused = true
	var e0 := l.light_energy
	for i in 20:
		await get_tree().process_frame
	var e1 := l.light_energy
	get_tree().paused = false
	_comprobar(is_equal_approx(e0, e1), "trono: en pausa la llama no parpadea", "%.3f → %.3f" % [e0, e1])
	var sin_luz := false
	for n: Node in oscuro.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if mat and mat.resource_name.ends_with("_vacio"):
				sin_luz = mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
	_comprobar(sin_luz, "trono: el hueco de la capucha es negro y sin luz")


## La corte: el nodo Corte tiene justo a los de CORTE, todos Deambulante, a su escala, en la capa NEUTRALES y con los
## tres clips. Devuelve los que hay, para comprobar después que pasean como los demás.
func _corte(nivel: Node) -> Array[Deambulante]:
	var lista: Array[Deambulante] = []
	var corte := nivel.get_node_or_null(^"Corte")
	_comprobar(corte != null, "trono: está el nodo Corte")
	if corte == null:
		return lista
	var nombres: Array[String] = []
	for n: Node in corte.get_children():
		nombres.append(String(n.name))
	nombres.sort()
	var esperados: Array[String] = []
	for k: StringName in CORTE:
		esperados.append(String(k))
	esperados.sort()
	_comprobar(nombres == esperados, "trono: en Corte están %s" % ", ".join(esperados), ", ".join(nombres))
	for k: StringName in CORTE:
		var d := corte.get_node_or_null(NodePath(String(k))) as Deambulante
		_comprobar(d != null, "trono: %s es un Deambulante" % k)
		if d == null:
			continue
		var escala := (d.get_node(^"Modelo") as Node3D).scale.x
		_comprobar(absf(escala - float(CORTE[k])) < 0.001, "trono: %s va a escala %.2f" % [k, CORTE[k]],
				"%.3f" % escala)
		_comprobar(d.collision_layer == Capas.NEUTRALES, "trono: %s está en la capa NEUTRALES" % k,
				"%d" % d.collision_layer)
		var ap := d.find_children("*", "AnimationPlayer", true, false)
		var faltan: Array[String] = []
		for clip in CLIPS_CORTE:
			if ap.is_empty() or not (ap[0] as AnimationPlayer).has_animation(clip):
				faltan.append(String(clip))
		_comprobar(faltan.is_empty(), "trono: %s tiene reposo, caminar y correr" % k, "faltan " + ", ".join(faltan))
		lista.append(d)
	return lista


func _tronos(nivel: Node) -> void:
	var de_piedra: Array[String] = []
	for b: Array in Nivel.BLOQUES:
		if (b[0] as String).begins_with("trono"):
			de_piedra.append(b[0])
	_comprobar(de_piedra.is_empty(), "trono: ya no quedan tronos de piedra en el nivel", ", ".join(de_piedra))
	var espacio := jugador.get_world_3d().direct_space_state
	for nombre: StringName in ASIENTOS:
		var trono := nivel.get_node_or_null(NodePath("Tronos/" + String(nombre))) as Node3D
		_comprobar(trono != null, "trono: está %s" % nombre)
		if trono == null:
			continue
		var centro := trono.global_position + Vector3(0, 0, 0.03)
		var rayo := PhysicsRayQueryParameters3D.create(centro + Vector3(0, 2.5, 0), centro, Capas.ESCENARIO)
		var choque := espacio.intersect_ray(rayo)
		var alto: float = (choque["position"] as Vector3).y if choque else -1.0
		var esperado: float = ESTRADO + ASIENTOS[nombre]
		_comprobar(absf(alto - esperado) < 0.05, "trono: el asiento de %s tiene colisión a su altura" % nombre,
				"%.2f m (esperado %.2f)" % [alto, esperado])
	# subido al asiento del rey y empujando 1 s hacia el respaldo: se queda encima y no lo atraviesa
	var rey := nivel.get_node(^"Tronos/TronoRey") as Node3D
	_colocar(rey.global_position + Vector3(0, ESTRADO + 0.5, 0.15))
	await _esperar(0.6)
	_mover(Vector3(0, 0, -1))
	await _esperar(1.0)
	_mover(Vector3.ZERO)
	var p := jugador.global_position
	var cara_respaldo := rey.global_position.z - 0.42 + 0.07
	_comprobar(p.y > ESTRADO + 0.3 and p.z > cara_respaldo - 0.05,
			"trono: el caballero se sube al asiento y no atraviesa el respaldo",
			"y %.2f, z %.2f (respaldo en z %.2f)" % [p.y, p.z, cara_respaldo])
