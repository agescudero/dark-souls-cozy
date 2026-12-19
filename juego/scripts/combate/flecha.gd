class_name Flecha
extends Node3D
## Flecha del arquero. Vuela en parábola comprobando con un rayo, en cada paso de física, el tramo que
## recorre (a 13 m/s avanza 22 cm por paso: un rayo no deja «saltarse» al caballero como podría un área).
##
## Al acertar:  herido   → se queda clavada en el cuerpo (cuelga del torso y se mueve con él) 10 s.
##              bloqueado→ la mitad de las veces se clava en el escudo; si no, cae partida en dos al suelo.
##              escenario→ se clava donde dé.
## Luego encoge y desaparece. El modelo se hace aquí con primitivas: son 4 piezas.

const DURACION_CLAVADA := 10.0
const VUELO_MAX := 4.0

var _vel := Vector3.ZERO
var _gravedad := 4.0
var _volando := false
var _t := 0.0
var _excluir: Array[RID] = []
var _tirador: Node3D
var _mascara := Capas.ESCENARIO | Capas.JUGADOR
var _permanente := false



func _ready() -> void:
	add_to_group(&"proyectiles")  # el memorial las borra al reiniciar a los enemigos
	_construir(self, 0.55)


## Dispara desde «inicio» con velocidad «vel» (m/s). «inofensiva»: solo choca con el escenario (la flecha de guion del
## presagio); «permanente»: se queda clavada para siempre y no la borra el memorial.
func lanzar(inicio: Vector3, vel: Vector3, gravedad: float, tirador: Node3D, inofensiva := false, permanente := false) -> void:
	if inofensiva:
		_mascara = Capas.ESCENARIO
	_permanente = permanente
	if permanente:
		remove_from_group(&"proyectiles")
	global_position = inicio
	_vel = vel
	_gravedad = gravedad
	_tirador = tirador
	_volando = true
	_orientar()
	reset_physics_interpolation()


## ¿Sigue en el aire? (clavada o rota, ya no es un fuego que esquivar).
func en_vuelo() -> bool:
	return _volando


func _physics_process(delta: float) -> void:
	if not _volando:
		return
	_t += delta
	_vel.y -= _gravedad * delta
	var desde := global_position
	var hasta := desde + _vel * delta
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, _mascara)
	q.exclude = _excluir
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty():
		global_position = hasta
		_orientar()
		if _t > VUELO_MAX:
			queue_free()
		return
	var c: Object = r["collider"]
	var punto: Vector3 = r["position"]
	var dir := _vel.normalized()
	if c is Jugador:
		var j := c as Jugador
		var g := Golpe.new(punto - dir, 0.5)
		g.atacante = _tirador
		match j.recibir_golpe(g):
			Golpe.HERIDO:
				_clavar(j.punto_anclaje(false), punto + dir * 0.08)
			Golpe.BLOQUEADO:
				if randf() < 0.5:
					_clavar(j.punto_anclaje(true), punto - dir * 0.05)
				else:
					_romper(punto - dir * 0.15, dir)
			_:  # esquivada (rodando): sigue volando y ya no puede volver a darle
				_excluir.append(j.get_rid())
				global_position = hasta
	else:
		Sonidos.reproducir(&"flecha_impacta", punto, -4.0)
		_clavar(null, punto + dir * 0.12)


func _orientar() -> void:
	if _vel.length() > 0.01:
		look_at(global_position + _vel, Vector3.UP if absf(_vel.normalized().y) < 0.99 else Vector3.RIGHT)


## Se queda clavada: cuelga de «padre» (o del nivel) conservando su posición y giro en el mundo.
func _clavar(padre: Node3D, punto: Vector3) -> void:
	_volando = false
	global_position = punto
	if padre:
		reparent(padre, true)
	reset_physics_interpolation()
	if not _permanente:
		_desaparecer_tras(DURACION_CLAVADA)


## Bloqueada y partida: dos mitades que caen dando vueltas y se quedan en el suelo.
func _romper(punto: Vector3, dir: Vector3) -> void:
	var nivel := get_parent()
	for i in 2:
		var trozo := RigidBody3D.new()
		trozo.collision_layer = Capas.ESCOMBROS
		trozo.collision_mask = Capas.ANDAR
		trozo.mass = 0.05
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = Vector3(0.03, 0.03, 0.26)
		forma.shape = caja
		trozo.add_child(forma)
		var malla := Node3D.new()
		trozo.add_child(malla)
		_construir(malla, 0.27, i == 0, i == 1)
		malla.position.z = -0.135  # centra el trozo en su caja de colisión
		nivel.add_child(trozo)
		trozo.global_position = punto + Vector3.UP * 0.05 * i
		trozo.look_at(punto + dir, Vector3.UP)
		trozo.linear_velocity = -dir * randf_range(1.0, 2.0) + Vector3.UP * randf_range(1.5, 2.5) \
				+ Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		trozo.angular_velocity = Vector3(randf_range(-12, 12), randf_range(-6, 6), randf_range(-12, 12))
		var t := trozo.create_tween()
		t.tween_interval(DURACION_CLAVADA)
		t.tween_property(trozo, "scale", Vector3.ONE * 0.01, 0.4)
		t.tween_callback(trozo.queue_free)
	queue_free()


func _desaparecer_tras(segundos: float) -> void:
	var t := create_tween()
	t.tween_interval(segundos)
	t.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	t.tween_callback(queue_free)


## Malla de la flecha a lo largo de -Z (el «delante» de Godot), con la punta en el origen.
## largo: longitud del asta; punta/plumas: qué extremos lleva (las mitades de una flecha rota).
static func _construir(padre: Node3D, largo: float, punta := true, plumas := true) -> void:
	var madera: Material = Recursos.obtener(&"flecha_madera", _material.bind(Color("5B3B22")))
	var punta_mat: Material = Recursos.obtener(&"flecha_punta", _material.bind(Color("8E918C"), 0.6))
	var pluma_mat: Material = Recursos.obtener(&"flecha_pluma", _material.bind(Color("7E2E26")))
	var asta := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.008
	cil.bottom_radius = 0.008
	cil.height = largo
	cil.radial_segments = 4
	cil.rings = 1
	asta.mesh = cil
	asta.material_override = madera
	asta.rotation_degrees.x = 90.0
	asta.position.z = largo * 0.5
	padre.add_child(asta)
	if punta:
		var p := MeshInstance3D.new()
		var cono := CylinderMesh.new()
		cono.top_radius = 0.0
		cono.bottom_radius = 0.022
		cono.height = 0.06
		cono.radial_segments = 4
		cono.rings = 1
		p.mesh = cono
		p.material_override = punta_mat
		p.rotation_degrees.x = -90.0
		p.position.z = -0.02
		padre.add_child(p)
	if plumas:
		for i in 2:
			var pl := MeshInstance3D.new()
			var caja := BoxMesh.new()
			caja.size = Vector3(0.05, 0.004, 0.08)
			pl.mesh = caja
			pl.material_override = pluma_mat
			pl.position.z = largo - 0.05
			pl.rotation_degrees.z = 90.0 * i
			padre.add_child(pl)


static func _material(color: Color, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.8
	m.metallic = metal
	return m
