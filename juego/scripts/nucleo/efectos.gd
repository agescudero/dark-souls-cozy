class_name Efectos
extends Object
## Efectos compartidos (funciones estáticas, como una clase de utilidades en Java): parada de impacto,
## sacudida de cámara, destellos, partículas, onda y etiquetas 3D.
##
## Memoria: todo lo que se crea aquí se borra solo (queue_free al acabar) y las mallas y materiales que no
## cambian se crean una vez y se reutilizan (autoload Recursos). Sin estado estático: ver docs/arquitectura.md.


## «Hitstop»: congelar el juego unas centésimas al conectar un golpe. Truco clásico para que se sienta.
## Si llegan varias a la vez, manda la que acaba más tarde (antes, la primera en acabar descongelaba todo).
static func parada(arbol: SceneTree, duracion: float) -> void:
	var fin := Time.get_ticks_msec() + int(duracion * 1000.0)
	if fin <= Recursos.fin_parada:
		return  # ya hay una parada que dura más: esta no cambia nada
	Recursos.fin_parada = fin
	Recursos.parada_vigente += 1
	var mia := Recursos.parada_vigente
	Engine.time_scale = minf(0.05, Recursos.escala_tiempo)
	await arbol.create_timer(duracion, true, false, true).timeout
	# Solo descongela la parada vigente (comparar relojes fallaba por redondeos y el juego se quedaba lento).
	# Vuelve a la escala vigente, no a 1: si había cámara lenta, sigue habiéndola.
	if mia == Recursos.parada_vigente:
		Recursos.fin_parada = 0
		Engine.time_scale = Recursos.escala_tiempo


## Escala de tiempo del juego (cámara lenta): 1 = normal, 0,1 = diez veces más lento. Es el único punto que la cambia
## junto con la parada de impacto, para que una no pise a la otra. «segundos» (reales) > 0: llega poco a poco.
static func poner_escala(escala: float, segundos := 0.0) -> void:
	Recursos.escala_vigente += 1
	if Recursos.tween_escala:
		Recursos.tween_escala.kill()
		Recursos.tween_escala = null
	if segundos <= 0.0:
		_aplicar_escala(escala)
		return
	var t := Recursos.create_tween()
	t.set_ignore_time_scale(true)  # la rampa dura segundos de reloj, no de juego
	t.tween_method(_aplicar_escala, Recursos.escala_tiempo, escala, segundos)
	Recursos.tween_escala = t


## Fogonazo de cámara lenta: «escala» durante «segundos» reales y vuelta a la que había (si nadie la cambió entretanto).
static func camara_lenta(arbol: SceneTree, escala: float, segundos: float) -> void:
	var antes := Recursos.escala_tiempo
	poner_escala(escala)
	var mia := Recursos.escala_vigente
	await arbol.create_timer(segundos, false, false, true).timeout
	if mia == Recursos.escala_vigente:
		poner_escala(antes)


static func _aplicar_escala(escala: float) -> void:
	Recursos.escala_tiempo = escala
	if Time.get_ticks_msec() >= Recursos.fin_parada:  # durante una parada manda ella; al acabar, vuelve a esta
		Engine.time_scale = escala


## Sacude la cámara del juego (la que está en el grupo «camara»), si la hay.
static func sacudir(arbol: SceneTree, intensidad: float) -> void:
	var cam := arbol.get_first_node_in_group(&"camara") as CamaraIso
	if cam:
		cam.sacudir(intensidad)


## Destello de color sobre todas las mallas de un modelo (se superpone y se apaga en ~0,15 s).
static func destello(modelo: Node3D, color := Color(1, 1, 1, 0.75)) -> void:
	var mat := _material(color)  # propio: su transparencia se anima
	# Solo las que se ven: el caballero lleva piezas ocultas (las armas de la espalda, la otra vestimenta). Con ellas, si
	# la escena se descargaba en mitad del destello, el renderizado de --headless daba «Parameter "material" is null».
	var mallas: Array[MeshInstance3D] = []
	for m: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).is_visible_in_tree():
			mallas.append(m as MeshInstance3D)
	var quitar := _superponer(mallas, mat)
	var t := modelo.create_tween()
	t.tween_property(mat, "albedo_color:a", 0.0, 0.16).set_delay(0.04)
	t.tween_callback(quitar)


## Brillo breve sobre unas mallas concretas (el canto del escudo de un esqueleto que va a atacar: tarea
## mejora-esqueletos). Como destello(), pero solo en esas piezas y sube antes de apagarse, para que se lea como un
## reflejo y no como un golpe.
static func brillo(mallas: Array[MeshInstance3D], color: Color, duracion := 0.22) -> void:
	if mallas.is_empty():
		return
	var mat := _material(Color(color, 0.0))  # propio: su transparencia se anima
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var quitar := _superponer(mallas, mat)
	var t := mallas[0].create_tween()
	t.tween_property(mat, "albedo_color:a", color.a, duracion * 0.3)
	t.tween_property(mat, "albedo_color:a", 0.0, duracion * 0.7)
	t.tween_callback(quitar)


## Estrellas de aturdido: tres «✦» doradas en corro a «altura» m sobre «padre», ocultas. Quien las crea las enseña,
## las hace girar (rotate_y) y las oculta; viven y mueren con su padre.
static func estrellas(padre: Node3D, altura := 1.0) -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "Estrellas"
	raiz.position = Vector3(0, altura, 0)
	raiz.visible = false
	padre.add_child(raiz)
	for i in 3:
		var e := etiqueta("✦", 48, Color(1.0, 0.86, 0.45), 8)
		e.no_depth_test = false  # las paredes sí tapan las estrellas
		var a := TAU * i / 3.0
		e.position = Vector3(cos(a) * 0.28, 0.0, sin(a) * 0.28)
		raiz.add_child(e)
	return raiz


## La esperanza ilumina al caballero: una luz blanca breve sobre él (0,5 s), al recoger una llamita y al curarse.
## Es hija del caballero y se borra sola.
static func luz_esperanza(j: Node3D) -> void:
	var luz := OmniLight3D.new()
	luz.name = "DestelloEsperanza"
	luz.light_color = Color(1, 1, 1)  # el blanco puro es la esperanza (docs/biblia_arte.md)
	luz.light_energy = 3.0
	luz.omni_range = 3.5
	luz.position = Vector3.UP * 0.9
	j.add_child(luz)
	var t := luz.create_tween()
	t.tween_property(luz, "light_energy", 0.0, 0.5).set_ease(Tween.EASE_IN)
	t.tween_callback(luz.queue_free)


## Chispas al parar un golpe con el escudo.
static func chispas(padre: Node, pos: Vector3) -> void:
	var p := _particulas(_caja(&"efecto_chispa", 0.03, Color(1.0, 0.85, 0.45)), 12, 0.35, 70.0, Vector2(1.5, 3.0), -9.0)
	_soltar(padre, p, pos)


## Polvo al romperse una vasija o una caja.
static func polvo(padre: Node, pos: Vector3) -> void:
	var p := _particulas(_bola(&"efecto_polvo", 0.07, Color(0.82, 0.78, 0.7, 0.8)), 14, 0.6, 80.0, Vector2(0.8, 1.8), -1.0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	_soltar(padre, p, pos)


## Bocanada de humo gris (el bastón sin maná).
static func humo(padre: Node, pos: Vector3) -> void:
	var p := _particulas(_bola(&"efecto_humo", 0.04, Color(0.45, 0.42, 0.4)), 8, 0.5, 35.0, Vector2(0.3, 0.7), 0.5)
	p.explosiveness = 0.8
	p.scale_amount_curve = null
	_soltar(padre, p, pos)


## Onda en el suelo (ataque en caída): un anillo plano que crece hasta «radio_m» metros y se desvanece.
static func onda(padre: Node, pos: Vector3, radio_m: float) -> void:
	var anillo := MeshInstance3D.new()
	anillo.mesh = Recursos.obtener(&"efecto_onda", func() -> Mesh:
		var m := TorusMesh.new()
		m.inner_radius = 0.8
		m.outer_radius = 1.0
		m.rings = 24
		m.ring_segments = 4
		return m)
	var mat := _material(Color(0.95, 0.9, 0.75, 0.7))  # propio: se desvanece
	anillo.material_override = mat
	padre.add_child(anillo)
	anillo.global_position = pos + Vector3.UP * 0.03
	anillo.scale = Vector3(0.2, 0.05, 0.2)
	var t := anillo.create_tween().set_parallel()
	t.tween_property(anillo, "scale", Vector3(radio_m, 0.05, radio_m), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.3).set_delay(0.08)
	t.chain().tween_callback(anillo.queue_free)


## Halo de «golpe crítico» (golpe furtivo, tarea sigilo): de cara a la cámara, un anillo dorado que se abre y una
## estrella de rayos que salen disparados, con chispas y un fogonazo de luz. Se ve a través de las paredes (como el «!»).
## Todo se borra solo en ~0,4 s.
static func halo_critico(padre: Node, pos: Vector3) -> void:
	var raiz := Node3D.new()
	raiz.name = "HaloCritico"
	padre.add_child(raiz)
	raiz.global_position = pos
	var cam := padre.get_viewport().get_camera_3d()
	if cam:  # su plano XY, de cara a la cámara (-Z hacia ella)
		raiz.global_basis = Basis.looking_at(cam.global_basis.z)
	var mat := _material(Color(1.0, 0.9, 0.55, 0.99))  # propio: se desvanece
	mat.no_depth_test = true
	mat.render_priority = 10
	var anillo := MeshInstance3D.new()
	anillo.mesh = Recursos.obtener(&"efecto_halo", func() -> Mesh:
		var m := TorusMesh.new()
		m.inner_radius = 0.78
		m.outer_radius = 1.0
		m.rings = 32
		m.ring_segments = 4
		return m)
	anillo.material_override = mat
	anillo.rotation.x = PI / 2.0  # el toro es plano en XZ: de pie, en el plano de la raíz
	anillo.scale = Vector3.ONE * 0.15
	raiz.add_child(anillo)
	var rayo: Mesh = Recursos.obtener(&"efecto_rayo", func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3(0.07, 0.45, 0.07)
		return m)
	# En tiempo real: se abre durante la parada de impacto, mientras todo lo demás está congelado.
	var t := raiz.create_tween().set_parallel().set_ignore_time_scale(true)
	t.tween_property(anillo, "scale", Vector3.ONE * 0.95, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var dir := Vector3(cos(a), sin(a), 0.0)
		var r := MeshInstance3D.new()
		r.mesh = rayo
		r.material_override = mat
		r.position = dir * 0.3
		r.rotation.z = a - PI / 2.0  # a lo largo de su dirección
		raiz.add_child(r)
		t.tween_property(r, "position", dir * 1.05, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.55)
	luz.light_energy = 5.0
	luz.omni_range = 3.0
	raiz.add_child(luz)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.25).set_delay(0.18)
	t.tween_property(luz, "light_energy", 0.0, 0.3)
	t.chain().tween_callback(raiz.queue_free)
	chispas(padre, pos)


## Texto 3D que siempre mira a la cámara y se ve a través de las paredes (marcadores de vida, fijado...).
static func etiqueta(texto: String, tamano: int, color: Color, borde := 10) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = tamano
	l.pixel_size = 0.004
	l.outline_size = borde
	l.modulate = color
	return l


# --- Piezas internas ------------------------------------------------------------------

## Pone «mat» como material superpuesto de «mallas» y devuelve la función que lo quita (la llama el tween al acabar).
## Si una malla sale del árbol antes (se recarga o se cierra la escena en mitad del efecto), se le quita en ese momento:
## si no, el material moría antes que la instancia de la malla en el servidor de render y el de --headless daba
## «Parameter "material" is null» (tarea fallo-memoria-materiales: 8 de 8 tiradas recargando en mitad de un destello).
static func _superponer(mallas: Array[MeshInstance3D], mat: Material) -> Callable:
	var al_salir: Array[Callable] = []
	for m in mallas:
		var quitar_de := func() -> void:
			if m.material_overlay == mat:
				m.material_overlay = null
		al_salir.append(quitar_de)
		m.material_overlay = mat
		m.tree_exiting.connect(quitar_de, CONNECT_ONE_SHOT)
	return func() -> void:
		for i in mallas.size():
			var m := mallas[i]
			if is_instance_valid(m):
				if m.tree_exiting.is_connected(al_salir[i]):
					m.tree_exiting.disconnect(al_salir[i])
				al_salir[i].call()

## Material plano sin luces (los efectos no se sombrean); transparente si el color lo es.
static func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


static func _caja(clave: StringName, lado: float, color: Color) -> Mesh:
	return Recursos.obtener(clave, func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3.ONE * lado
		m.material = _material(color)
		return m)


static func _bola(clave: StringName, radio: float, color: Color) -> Mesh:
	return Recursos.obtener(clave, func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = radio
		m.height = radio * 2.0
		m.radial_segments = 6
		m.rings = 3
		m.material = _material(color)
		return m)


## Estallido de partículas de un solo disparo que encogen hasta desaparecer.
static func _particulas(malla: Mesh, cantidad: int, vida: float, dispersion: float, velocidad: Vector2,
		gravedad: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = malla
	p.emitting = false  # por defecto emite al entrar en el árbol: primero hay que colocarlo
	p.one_shot = true
	p.amount = cantidad
	p.lifetime = vida
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = dispersion
	p.initial_velocity_min = velocidad.x
	p.initial_velocity_max = velocidad.y
	p.gravity = Vector3(0, gravedad, 0)
	var curva := Curve.new()
	curva.add_point(Vector2(0, 1))
	curva.add_point(Vector2(1, 0))
	p.scale_amount_curve = curva
	return p


## Lo coloca, lo dispara y lo borra al terminar.
static func _soltar(padre: Node, p: CPUParticles3D, pos: Vector3) -> void:
	padre.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)


## Chispas cobalto (un cristal drazgo que rebota el acero).
static func chispas_cobalto(padre: Node, pos: Vector3) -> void:
	var p := _particulas(_caja(&"efecto_chispa_cobalto", 0.03, Color(0.56, 0.69, 1.0)), 12, 0.35, 70.0, Vector2(1.5, 3.0), -9.0)
	_soltar(padre, p, pos)


## Chispas turquesa (la vista arcana niega el cambio de atuendo sobre suelo arcano).
static func chispas_arcano(padre: Node, pos: Vector3) -> void:
	var p := _particulas(_caja(&"efecto_chispa_arcano", 0.03, Color(0.37, 0.89, 0.82)), 14, 0.4, 80.0, Vector2(1.0, 2.6), -9.0)
	_soltar(padre, p, pos)
