extends "res://pruebas/piloto/piloto.gd"
## Poblado Rume (tarea poblado-rume): se va andando del inicio a la plaza por el túnel y se vuelve sin engancharse; es
## zona poblada (las armas se guardan); se sube a la pasarela por la rampa sin saltar; y solo se sale por el túnel,
## aunque se salte en todos los bordes o desde la pasarela. Con --capturas, fotos de la planta y de la cripta.

const FUERA := Vector3(-1.5, 0, 14.4)
const BOCA := Vector3(-5.5, 0, 14.4)
const DENTRO := Vector3(-8.0, 0, 15.9)
const UMBRAL := Vector3(-7.9, 0, 14.4)
## Vuelta a la plaza: entre las casas, el árbol y los bordes.
const VUELTA: Array[Vector3] = [Vector3(-10.0, 0, 16.2), Vector3(-11.2, 0, 14.3), Vector3(-13.6, 0, 15.6),
	Vector3(-14.2, 0, 18.0), Vector3(-13.2, 0, 20.5), Vector3(-10.0, 0, 20.6), Vector3(-8.0, 0, 18.0), DENTRO]
const SEGUNDOS_SALTANDO := 1.6

var _zona := Nivel.ZONAS[&"poblado_rume"] as Rect2
var _luz_fuera: Array  ## la luz antes de entrar por primera vez


func inicio() -> Vector3:
	return FUERA


func guion() -> void:
	Controles.forzado = true
	await _esperar(0.5)
	_luz_fuera = _valores_luz(get_parent().get_node(^"PenumbraRume") as PenumbraRume)
	# El anciano, quieto en su sitio hasta que le toque: paseando podría cruzarse en el recorrido
	var viejo := get_parent().get_node(^"Rumes/Anciano")
	viejo.process_mode = Node.PROCESS_MODE_DISABLED
	await _ida_y_vuelta()
	await _luz()
	await _pasarela()
	await _bordes()
	viejo.process_mode = Node.PROCESS_MODE_INHERIT
	var anciano := await _rumes(get_parent())
	if anciano != null:
		await _paseo(anciano)
	_vivo()
	if DisplayServer.get_name() != "headless":
		await _rendimiento()
	if _capturas != "":
		await _fotos()
	_terminar()


func _ida_y_vuelta() -> void:
	_comprobar(not jugador.funda.guardadas(), "poblado_rume: (preparación) fuera lleva las armas en la mano")
	await _llega(BOCA, "se entra en el túnel por el muro de la zona de inicio")
	_comprobar(Nivel.zona_en(jugador.global_position) == &"", "poblado_rume: el túnel no es de ninguna zona")
	await _llega(UMBRAL, "se cruza el túnel")
	await _llega(DENTRO, "el túnel lleva a la plaza")
	_comprobar(Nivel.zona_en(jugador.global_position) == &"poblado_rume", "poblado_rume: la plaza es su zona")
	await _esperar(1.5)
	_comprobar(jugador.funda.guardadas(), "poblado_rume: al entrar se guardan las armas")
	for p in VUELTA:
		await _llega(p, "se da la vuelta a la plaza (%.1f, %.1f)" % [p.x, p.z])
	await _llega(UMBRAL, "se vuelve a la boca del túnel")
	await _llega(BOCA, "se vuelve al túnel")
	await _llega(FUERA, "se vuelve a la zona de inicio")


## Va andando a un punto y comprueba que llega sin engancharse: no tarda mucho más de lo que cuesta en línea recta.
func _llega(p: Vector3, que: String) -> void:
	var d := (p - jugador.global_position) * Vector3(1, 0, 1)
	var limite := d.length() / 1.8 + 0.9
	await _ir_a(p, 0.2, limite)
	var falta := ((p - jugador.global_position) * Vector3(1, 0, 1)).length()
	_comprobar(falta < 0.35, "poblado_rume: %s" % que, "a %.2f m, en %s" % [falta, jugador.global_position])


func _pasarela() -> void:
	_colocar(Vector3(-11.0, 0, 15.4))
	await _esperar(0.3)
	await _ir_a(Vector3(PobladoRume.PIE_RAMPA.x, 0, PobladoRume.PIE_RAMPA.y), 0.2, 2.0)
	var camino: Array[Vector2] = PobladoRume.CURVA.duplicate()
	camino.append(PobladoRume.MIRADOR)
	for c in camino:
		await _ir_a(Vector3(c.x, 0, c.y), 0.2, 3.0)
	var p := jugador.global_position
	_comprobar(absf(p.y - PobladoRume.ALTO_PASARELA) < 0.05 and Vector2(p.x, p.z).distance_to(PobladoRume.MIRADOR) < 0.35,
			"poblado_rume: se sube al mirador por la rampa sin saltar", str(p))
	await _foto("mirador")


## Los Rumes: los tres en su nodo y en NEUTRALES. El anciano hace cada gesto sin moverse, lo acaba y vuelve al reposo; la
## mujer y el artesano respiran (la cabeza se mueve), no cambian de sitio y en pausa se quedan quietos.
func _rumes(nivel: Node) -> Deambulante:
	var anciano := nivel.get_node_or_null(^"Rumes/Anciano") as Deambulante
	_comprobar(nivel.get_node(^"Rumes").get_child_count() == 3, "poblado_rume: viven los tres Rumes")
	_comprobar(anciano != null, "poblado_rume: el anciano Rume está y es un Deambulante")
	for nombre: String in ["Mujer", "Artesano"]:
		var f := nivel.get_node_or_null(NodePath("Rumes/" + nombre)) as Figurante
		_comprobar(f != null, "poblado_rume: %s Rume es un Figurante" % nombre)
		if f == null:
			continue
		_comprobar(f.collision_layer == Capas.NEUTRALES, "poblado_rume: %s está en la capa NEUTRALES" % nombre)
		var ap := f.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		await _esperar(2.3)  # más de una vuelta del clip (2 s): si no fuera en bucle, ya se habría parado
		var antes := ap.current_animation_position if ap.is_playing() else -1.0
		await _esperar(0.3)
		var luego := ap.current_animation_position if ap.is_playing() else -1.0
		_comprobar(antes >= 0.0 and not is_equal_approx(antes, luego), "poblado_rume: %s respira en bucle" % nombre,
				"%.2f → %.2f" % [antes, luego])
		get_tree().paused = true
		antes = ap.current_animation_position if ap.is_playing() else -1.0
		for i in 20:
			await get_tree().process_frame
		luego = ap.current_animation_position if ap.is_playing() else -1.0
		get_tree().paused = false
		_comprobar(is_equal_approx(antes, luego), "poblado_rume: en pausa, %s no respira" % nombre, "%.2f → %.2f" % [antes, luego])
	if anciano == null:
		return null
	_comprobar(anciano.collision_layer == Capas.NEUTRALES, "poblado_rume: el anciano está en la capa NEUTRALES")
	_comprobar(anciano.gestos.size() == 3, "poblado_rume: el anciano tiene tres gestos", str(anciano.gestos))
	# al pararse hace uno por su cuenta
	anciano.prob_gesto = 1.0
	anciano._parar()
	_comprobar(anciano.estado == Deambulante.Estado.GESTO and anciano.gesto in anciano.gestos,
			"poblado_rume: el anciano hace un gesto al empezar una pausa", String(anciano.gesto))
	for clip in anciano.gestos:
		anciano.hacer_gesto(clip)
		await _esperar(0.6)
		var sitio := anciano.global_position
		_comprobar(anciano.anim.accion == clip, "poblado_rume: el anciano hace «%s»" % clip, String(anciano.anim.accion))
		_comprobar(anciano.estado == Deambulante.Estado.GESTO, "poblado_rume: y no echa a andar mientras («%s»)" % clip)
		var t := 0.0
		while anciano.estado == Deambulante.Estado.GESTO and t < 5.0:
			if clip == &"magia" and t < 0.2:
				await _foto("rume_magia")
			await _esperar(0.1)
			t += 0.1
		_comprobar(t < 3.5 and anciano.anim.accion == &"", "poblado_rume: acaba «%s» y lo suelta" % clip, "%.1f s" % t)
		_comprobar(anciano.global_position.distance_to(sitio) < 0.05, "poblado_rume: «%s» lo hace en el sitio" % clip)
	return anciano


## El anciano pasea por la plaza con pausas cortas y no sale de ella, aunque se le deje el túnel libre.
func _paseo(anciano: Deambulante) -> void:
	_comprobar(anciano.zona == &"poblado_rume", "poblado_rume: el anciano pertenece al poblado", String(anciano.zona))
	_colocar(Vector3(-8.0, 0, 20.0))
	anciano.pausa = Vector2(0.2, 0.4)
	anciano.prob_gesto = 0.0
	anciano.prob_correr = 0.5
	var recorrido := 0.0
	var antes := anciano.global_position
	var fuera := ""
	for i in 900:  # 15 s
		await get_tree().physics_frame
		recorrido += anciano.global_position.distance_to(antes)
		antes = anciano.global_position
		if Nivel.zona_en(antes) != &"poblado_rume" or antes.y < -0.1:
			fuera = str(antes)
	_comprobar(recorrido > 2.0 and anciano.tramos >= 3, "poblado_rume: el anciano pasea",
			"%.1f m en %d tramos" % [recorrido, anciano.tramos])
	_comprobar(fuera == "", "poblado_rume: el anciano no sale del poblado", fuera)


## La penumbra: oscurece al entrar, se para con el caballero y con la pausa, y fuera deja la luz exactamente igual.
func _luz() -> void:
	var penumbra := get_parent().get_node(^"PenumbraRume") as PenumbraRume
	_colocar(FUERA)
	await _esperar(0.8)
	var fuera := _luz_fuera
	_comprobar(_valores_luz(penumbra) == fuera, "poblado_rume: tras la primera vuelta, la luz de antes",
			"%s → %s" % [fuera, _valores_luz(penumbra)])
	await _ir_a(Vector3(-5.75, 0, 14.4), 0.1, 4.0)
	await _esperar(0.7)
	var mitad := _valores_luz(penumbra)
	_comprobar(penumbra.aplicada > 0.2 and penumbra.aplicada < 0.8, "poblado_rume: a mitad del túnel, media penumbra",
			"%.2f" % penumbra.aplicada)
	await _esperar(0.5)
	_comprobar(_valores_luz(penumbra) == mitad, "poblado_rume: parado en el túnel, la luz no cambia")
	_colocar(DENTRO)
	await _esperar(0.1)
	_comprobar(penumbra.aplicada < 0.9, "poblado_rume: una reaparición no da un salto de luz", "%.2f" % penumbra.aplicada)
	get_tree().paused = true
	var antes := _valores_luz(penumbra)
	for i in 20:
		await get_tree().process_frame
	_comprobar(_valores_luz(penumbra) == antes, "poblado_rume: en pausa la luz se queda quieta")
	get_tree().paused = false
	await _esperar(0.8)
	_comprobar(is_equal_approx(penumbra.sol.light_energy, penumbra.sol_dentro), "poblado_rume: en la plaza, penumbra",
			str(_valores_luz(penumbra)))
	var otra := (load("res://escenas/demo.tscn") as PackedScene).get_state()
	var guardado: Environment = null
	for i in otra.get_node_count():
		for k in otra.get_node_property_count(i):
			if otra.get_node_property_name(i, k) == &"environment":
				guardado = otra.get_node_property_value(i, k) as Environment
	_comprobar(guardado != null and guardado.ambient_light_color == fuera[2] and guardado.ambient_light_energy == fuera[3],
			"poblado_rume: al recargar la escena, la luz sale como estaba")
	_colocar(FUERA)
	await _esperar(0.8)
	_comprobar(_valores_luz(penumbra) == fuera, "poblado_rume: al salir, la luz es exactamente la de antes",
			"%s → %s" % [fuera, _valores_luz(penumbra)])


func _valores_luz(p: PenumbraRume) -> Array:
	var e := p.entorno.environment
	return [p.sol.light_energy, p.relleno.light_energy, e.ambient_light_color, e.ambient_light_energy, e.fog_light_color, e.fog_height,
			e.fog_height_density]


## Salta sin parar contra cada borde, desde el suelo y desde la pasarela: no puede salir de la zona ni caerse.
func _bordes() -> void:
	var alto := PobladoRume.ALTO_PASARELA
	var pruebas: Array[Array] = []  # [desde, hacia]
	for x: float in [-13.5, -10.5, -8.0]:
		pruebas.append([Vector3(x, 0, 20.6), Vector3(0, 0, 1)])
	for z: float in [16.2, 18.5, 20.6]:
		pruebas.append([Vector3(-8.0, 0, z), Vector3(1, 0, 0)])
	pruebas.append([Vector3(-8.0, 0, 13.3), Vector3(1, 0, 0)])
	pruebas.append([Vector3(-8.0, 0, 13.5), Vector3(0, 0, -1)])
	pruebas.append([Vector3(-11.2, 0, 13.5), Vector3(0, 0, -1)])
	pruebas.append([Vector3(-16.0, 0, 18.0), Vector3(-1, 0, 0)])
	pruebas.append([Vector3(-9.7, 0, 15.2), Vector3(0, 0, -1)])  # la casa 1 y su tejado
	pruebas.append([Vector3(-15.6, alto, 14.6), Vector3(-1, 0, -1)])
	pruebas.append([Vector3(-15.0, alto, 13.9), Vector3(0, 0, -1)])
	pruebas.append([Vector3(-15.9, alto, 16.6), Vector3(-1, 0, 0)])
	pruebas.append([Vector3(-15.9, alto, 16.9), Vector3(0, 0, 1)])  # hacia el tejado de la casa 2
	for b in pruebas:
		var fallo := await _saltar_contra(b[0] as Vector3, b[1] as Vector3)
		_comprobar(fallo == "", "poblado_rume: no se sale saltando desde %s hacia %s" % b, fallo)
	# los lados del túnel
	for s: float in [-1.0, 1.0]:
		_colocar(BOCA)
		await _esperar(0.1)
		var peor := await _saltar_hacia(Vector3(0, 0, s))
		_comprobar(peor.z > 13.5 and peor.z < 15.3 and peor.y > -0.3, "poblado_rume: no se salta el lado %+.0f del túnel" % s,
				str(peor))


func _saltar_contra(desde: Vector3, hacia: Vector3) -> String:
	_colocar(desde + Vector3.UP * 0.02)
	await _esperar(0.1)
	var peor := await _saltar_hacia(hacia)
	var dentro := _zona.grow(-0.3).has_point(Vector2(peor.x, peor.z)) and peor.y > -0.3 and peor.y < 2.2
	return "" if dentro else "llegó a %s" % peor


## Empuja y salta cada vez que pisa durante unos segundos. Devuelve dónde acaba o, si se sale de la zona por el camino
## (o pisa algo más alto que la pasarela), el primer punto malo.
func _saltar_hacia(dir: Vector3) -> Vector3:
	var t := 0.0
	_mover(dir.normalized())
	while t < SEGUNDOS_SALTANDO:
		if jugador.is_on_floor():
			Input.action_press(&"saltar")
		elif jugador.velocity.y <= 0.0:
			Input.action_release(&"saltar")
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var p := jugador.global_position
		if p.y < -0.5 or (jugador.is_on_floor() and p.y > PobladoRume.ALTO_PASARELA + 0.1):
			break
	Input.action_release(&"saltar")
	_mover(Vector3.ZERO)
	var final := jugador.global_position
	if jugador.is_on_floor() and final.y > PobladoRume.ALTO_PASARELA + 0.1:
		final.y = 99.0  # se ha subido a algo
	return final


## Ambiente vivo: la savia corre por raíces y suelo y no por las tablas cortadas, y los copos son pocos.
func _vivo() -> void:
	var poblado := get_parent().get_node(^"PobladoRume") as PobladoRume
	var con := 0
	var tablas_con := 0
	for n: Node in poblado.find_children("*", "MeshInstance3D", true, false):
		var mat := (n as MeshInstance3D).material_override as ShaderMaterial
		var savia: Variant = mat.get_shader_parameter(&"savia")
		if savia != null and float(savia) > 0.0:
			con += 1
			if mat == Recursos.obtener(&"poblado_tabla", Callable()):
				tablas_con += 1
	_comprobar(con >= 5 and tablas_con == 0, "poblado_rume: savia en la madera viva y no en las tablas", "%d, tablas %d" % [con, tablas_con])
	var motas := poblado.get_node_or_null(^"Copos") as GPUParticles3D
	_comprobar(motas != null and motas.emitting and motas.amount <= 40, "poblado_rume: flotan unos pocos copos de luz")


## Solo con ventana (sin ella no hay tarjeta gráfica que medir): 5 s en la plaza, con todo a la vista.
func _rendimiento() -> void:
	_colocar(Vector3(-10.5, 0, 17.2))
	await _esperar(1.0)
	var fotogramas := 0
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < 5000000:
		await get_tree().process_frame
		fotogramas += 1
	var medios := fotogramas * 1e6 / (Time.get_ticks_usec() - t0)
	var detalle := "%.0f fps de media, ventana de %s" % [medios, DisplayServer.window_get_size()]
	print("poblado_rume · rendimiento: ", detalle)
	_comprobar(medios >= 59.5, "poblado_rume: ≥ 60 fps en la plaza", detalle)


func _fotos() -> void:
	var cam := get_viewport().get_camera_3d() as CamaraIso
	for f: Array in [["entrada", Vector3(-2.2, 0, 14.4)], ["tunel", BOCA], ["plaza", Vector3(-10.5, 0, 17.2)],
			["casa_2", Vector3(-13.6, 0, 19.6)], ["pie_rampa", Vector3(-11.3, 0, 13.8)], ["tras_el_arbol", Vector3(-13.4, 0, 16.0)],
			["cripta", Vector3(-2.8, 0, 7.9)], ["cripta_sur", Vector3(-7.7, 0, 9.0)]]:
		_colocar(f[1] as Vector3)
		await _esperar(1.0)
		await _foto(f[0] as String)
	_colocar(Vector3(-10.5, 0, 17.2))
	for i in 5:  # un latido entero, de segundo en segundo
		await _esperar(1.0)
		await _foto("latido_%d" % (i + 1))
	for r: Array in [["anciano", "Anciano", -0.8], ["mujer", "Mujer", 0.8], ["artesano", "Artesano", 0.8]]:
		cam.manual = true
		cam.size = 4.0
		var rume := get_parent().get_node(NodePath("Rumes/" + (r[1] as String))) as Node3D
		rume.process_mode = Node.PROCESS_MODE_DISABLED  # quieto para la foto
		_colocar(rume.global_position + Vector3(1, 0, -1) * (r[2] as float))
		await _esperar(1.5)
		await _foto("rume_" + (r[0] as String))
	cam.manual = true
	cam.size = 16.0
	_colocar(Vector3(-10.8, 0, 16.4))
	await _esperar(1.0)
	await _foto("conjunto")
