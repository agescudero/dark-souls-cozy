class_name PuertaDrazga
extends Node3D
## La puerta-losa drazga de la salida del santuario (⑲, tarea t2-sala-foso), la losa del kit drazgo, con colisión que, con
## abrir(), se hunde en el suelo con polvo, temblor y retumbo. El nodo va a ras de suelo, en el centro del vano; la losa
## es fina en X y ancha en Z. El acabado del kit se desvanece si tapa al caballero (está del lado de la cámara).

signal abierta  ## terminó de hundirse: ya se pasa

@export var tam := Vector3(0.4, 1.9, 3.5)  ## grosor, alto y ancho de la losa (m)
@export var alto_colision := 3.5  ## la colisión es más alta que la losa: no se salta por encima
@export var t_abrir := 3.0  ## s que tarda en hundirse
@export var temblor := 0.06  ## sacudida de cámara
@export var t_entre_temblores := 0.5

var esta_abierta := false
var abriendose := false
var losa: MeshInstance3D

var _colision: CollisionShape3D


func _ready() -> void:
	# «losa» es el nodo que se hunde; a la vista lleva la losa del kit, estirada a su vano. El choque es el de aquí.
	losa = MeshInstance3D.new()
	losa.name = "Losa"
	losa.position.y = tam.y * 0.5
	var pieza := KitDrazgo.crear(&"puerta_losa")
	var choque := pieza.get_node(^"Choque")
	pieza.remove_child(choque)
	choque.free()
	pieza.transform = Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3(tam.z / 4.0, tam.y / 2.6, 1.0)),
			Vector3(0.0, -tam.y * 0.5, 0.0))
	losa.add_child(pieza)
	add_child(losa)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var forma := BoxShape3D.new()
	forma.size = Vector3(tam.x, alto_colision, tam.z)
	_colision = CollisionShape3D.new()
	_colision.shape = forma
	_colision.position.y = alto_colision * 0.5
	cuerpo.add_child(_colision)
	add_child(cuerpo)


func abrir() -> void:
	if esta_abierta or abriendose:
		return
	abriendose = true
	Sonidos.reproducir(&"memorial_piedras", global_position)
	var polvo := _polvo()
	add_child(polvo)
	polvo.emitting = true
	var t := create_tween()
	t.tween_property(losa, "position:y", -tam.y * 0.5 - 0.02, t_abrir).set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN_OUT)
	var temblores := create_tween().set_loops(maxi(int(t_abrir / t_entre_temblores), 1))
	temblores.tween_callback(func() -> void: Efectos.sacudir(get_tree(), temblor))
	temblores.tween_interval(t_entre_temblores)
	await t.finished
	polvo.emitting = false
	_terminar()
	var fin := create_tween()
	fin.tween_interval(polvo.lifetime)
	fin.tween_callback(polvo.queue_free)


## Abierta de golpe, sin animación (los guiones que no prueban la sala, con la secuencia apagada).
func abrir_ya() -> void:
	if esta_abierta:
		return
	losa.position.y = -tam.y * 0.5 - 0.02
	_terminar()


func _terminar() -> void:
	abriendose = false
	esta_abierta = true
	losa.visible = false
	_colision.set_deferred(&"disabled", true)
	abierta.emit()


func _polvo() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Polvo"
	var m := SphereMesh.new()
	m.radius = 0.09
	m.height = 0.18
	m.radial_segments = 6
	m.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.62, 0.52, 0.4, 0.3)  # polvo cálido: lo alumbran los braseros
	m.material = mat
	p.mesh = m
	p.amount = 40
	p.lifetime = 1.2
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(tam.x, 0.05, tam.z * 0.5)
	p.direction = Vector3.UP
	p.spread = 50.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.1
	p.gravity = Vector3(0, -0.9, 0)
	return p
