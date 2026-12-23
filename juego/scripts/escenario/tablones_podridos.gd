class_name TablonesPodridos
extends StaticBody3D
## El suelo de tablas sobre un hoyo (tarea t5-zarzal, tutorial 05 §5.6). Se pisa como suelo, cruje y suelta polvo, y
## solo lo rompe el ataque en caída (Golpe.TIPO_CAIDA). No vuelve con el mundo: EstadoJuego.tablones_descenso.
## El origen del nodo está en el centro, con la cara de arriba en y = 0.

signal roto_ahora

const GROSOR := 0.1
const ENFRIA_CRUJIDO := 0.6  ## s entre dos crujidos
const COLOR_A := Color("6A5238")
const COLOR_B := Color("4E3C2A")
const COLOR_PODRIDO := Color("39392a")  ## verdinegra
const ANCHO_TABLA := 0.34
const RENDIJA := 0.07

var tam := Vector2(5.0, 4.0)
var hueco := Vector2.ZERO  ## centro (x, z locales) del agujero por el que se ve la luz de abajo
var medio_hueco := 0.45
var roto := false

var _t_crujido := 0.0


func _ready() -> void:
	roto = EstadoJuego.tablones_descenso
	collision_mask = 0
	collision_layer = 0 if roto else Capas.ESCENARIO | Capas.CRISTALES
	var col := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(tam.x, GROSOR, tam.y)
	col.shape = caja
	col.position.y = -GROSOR * 0.5
	add_child(col)
	if not roto:
		_tablas()


## Contrato «golpeable». Siempre ESQUIVADO: ni rebota la espada ni hay parada de impacto; la caída los rompe.
func recibir_golpe(golpe: Golpe) -> StringName:
	if not roto and golpe.tipo == Golpe.TIPO_CAIDA:
		_romper()
	return Golpe.ESQUIVADO


## ¿Cae «p» (mundo) dentro del rectángulo de las tablas, en planta?
func encima(p: Vector3, margen := 0.0) -> bool:
	var l := to_local(p)
	return absf(l.x) <= tam.x * 0.5 + margen and absf(l.z) <= tam.y * 0.5 + margen


func _physics_process(delta: float) -> void:
	_t_crujido -= delta
	if roto or _t_crujido > 0.0:
		return
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if j and j.is_on_floor() and encima(j.global_position) and absf(j.global_position.y - global_position.y) < 0.15 \
			and Vector2(j.velocity.x, j.velocity.z).length() > 0.3:
		_t_crujido = ENFRIA_CRUJIDO
		Sonidos.reproducir(&"tablon_cruje", j.global_position)
		Efectos.polvo(get_parent(), j.global_position)


## Listones a lo largo de X, desiguales y algo torcidos, con rendijas; los que pasan por el hueco se parten.
func _tablas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 23
	var z := -tam.y * 0.5 + ANCHO_TABLA * 0.5
	var i := 0
	while z < tam.y * 0.5:
		var tramos: Array[Vector2] = [Vector2(-tam.x * 0.5, tam.x * 0.5)]
		if absf(z - hueco.y) < medio_hueco:
			tramos = [Vector2(-tam.x * 0.5, hueco.x - medio_hueco * azar.randf_range(0.8, 1.2)),
					Vector2(hueco.x + medio_hueco * azar.randf_range(0.8, 1.2), tam.x * 0.5)]
		for t: Vector2 in tramos:
			var mi := MeshInstance3D.new()
			mi.name = "Tabla"
			var m := BoxMesh.new()
			m.size = Vector3(t.y - t.x, GROSOR * 0.7, ANCHO_TABLA - RENDIJA * azar.randf_range(0.8, 1.6))
			m.material = _material([COLOR_A, COLOR_B, COLOR_PODRIDO][azar.randi() % 3])
			mi.mesh = m
			mi.position = Vector3((t.x + t.y) * 0.5, -GROSOR * 0.35 + 0.012 + azar.randf_range(-0.012, 0.008), z)
			mi.rotation.y = azar.randf_range(-0.006, 0.006)
			add_child(mi)
			i += 1
		z += ANCHO_TABLA


static func _material(color: Color) -> StandardMaterial3D:
	return Recursos.obtener("tablon_" + color.to_html(), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 1.0
		Geometria.con_grano(m, 4.0, 0.6)
		return m) as StandardMaterial3D


func _romper() -> void:
	roto = true
	EstadoJuego.tablones_descenso = true
	for h in get_children():
		var mi := h as MeshInstance3D
		if mi:
			_astillar(mi)
			mi.queue_free()
	Sonidos.reproducir(&"tablon_rompe", global_position)
	Efectos.polvo(get_parent(), global_position)
	Efectos.sacudir(get_tree(), 0.12)
	# Estamos en mitad de la consulta del golpe: el suelo se quita al terminar el paso.
	set_deferred(&"collision_layer", 0)
	roto_ahora.emit.call_deferred()


## Tres astillas por tabla, con física, que caen al hoyo y se encogen.
func _astillar(tabla: MeshInstance3D) -> void:
	var largo := (tabla.mesh as BoxMesh).size.x / 3.0
	for k in 3:
		var trozo := RigidBody3D.new()
		trozo.collision_layer = Capas.ESCOMBROS
		trozo.collision_mask = Capas.ESCENARIO
		trozo.mass = 0.2
		var medida := Vector3(largo * randf_range(0.5, 0.9), GROSOR * 0.6, ANCHO_TABLA - RENDIJA)
		var malla := BoxMesh.new()
		malla.size = medida
		malla.material = (tabla.mesh as BoxMesh).material
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		trozo.add_child(mi)
		var forma := BoxShape3D.new()
		forma.size = medida * 0.8
		var col := CollisionShape3D.new()
		col.shape = forma
		trozo.add_child(col)
		trozo.position = position + tabla.position + Vector3((k - 1) * largo, -0.1, 0)
		trozo.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-2, 2), randf_range(-4, 4))
		get_parent().add_child.call_deferred(trozo)
		var t := trozo.create_tween()
		t.tween_interval(randf_range(1.2, 2.0))
		t.tween_property(mi, "scale", Vector3.ONE * 0.01, 0.35)
		t.tween_callback(trozo.queue_free)
