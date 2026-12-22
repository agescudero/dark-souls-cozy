class_name PartidaTabas
extends Node3D
## Dos esqueletos jugando a las tabas (tarea t5-tabas-vigia): cada 3–5 s uno lanza y el otro protesta, y unos huesecillos
## saltan entre los dos. Sustituto hasta tener el clip `jugar_tabas`: el gesto es inclinar el cuerpo. Se para en cuanto
## uno de los dos se alerta o muere, y vuelve cuando los dos están en pie y desprevenidos. Va en el punto medio.

const HUESECILLOS := 4
const HUESO := Color(0.76, 0.68, 0.52)
const T_VUELO := 0.55
const ALTURA_MANO := 0.55

@export var intervalo := Vector2(3.0, 5.0)

var jugadores: Array[Esqueleto] = []
var lanzamientos := 0
var _t := 1.0
var _turno := 0
var _huesos: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in HUESECILLOS:
		var h := MeshInstance3D.new()
		h.mesh = Recursos.obtener(&"taba_malla", _malla)
		h.material_override = Recursos.obtener(&"taba_material", _material)
		h.position = Vector3(cos(i * 1.7), 0.0, sin(i * 2.3)) * 0.16 + Vector3.UP * 0.03
		h.rotation.y = i * 1.9
		add_child(h)
		_huesos.append(h)


func jugando() -> bool:
	return jugadores.size() == 2 and jugadores[0].esta_vivo() and jugadores[0].esta_desprevenido() \
			and jugadores[1].esta_vivo() and jugadores[1].esta_desprevenido()


func _physics_process(delta: float) -> void:
	if not jugando():
		_t = intervalo.x
		return
	_t -= delta
	if _t <= 0.0:
		_t = randf_range(intervalo.x, intervalo.y)
		_lanzar()


func _lanzar() -> void:
	var quien := jugadores[_turno]
	var otro := jugadores[1 - _turno]
	_turno = 1 - _turno
	lanzamientos += 1
	Sonidos.reproducir(&"tabas", global_position)
	_cabecear(quien.modelo, ^"rotation:x", 0.28)
	var mano := to_local(quien.global_position).move_toward(Vector3.ZERO, 0.35) + Vector3.UP * ALTURA_MANO
	for i in _huesos.size():
		var h := _huesos[i]
		var destino := Vector3(randf_range(-0.25, 0.25), 0.03, randf_range(-0.25, 0.25))
		var t := h.create_tween()
		t.tween_method(_volar.bind(h, mano, destino), 0.0, 1.0, T_VUELO + i * 0.05)
	# La protesta del otro, cuando ya han caído.
	await get_tree().create_timer(T_VUELO + 0.45, false, true).timeout
	if is_inside_tree() and jugando():
		Sonidos.reproducir(&"tabas", otro.global_position, -4.0)
		_cabecear(otro.modelo, ^"rotation:z", 0.2)


func _volar(u: float, hueso: MeshInstance3D, desde: Vector3, hasta: Vector3) -> void:
	hueso.position = desde.lerp(hasta, u) + Vector3.UP * sin(u * PI) * 0.45
	hueso.rotation.x = u * TAU * 2.0 if u < 1.0 else 0.0


func _cabecear(modelo: Node3D, propiedad: NodePath, angulo: float) -> void:
	var t := modelo.create_tween()
	t.tween_property(modelo, propiedad, angulo, 0.18)
	t.tween_property(modelo, propiedad, -angulo * 0.4, 0.16)
	t.tween_property(modelo, propiedad, 0.0, 0.2)


static func _malla() -> BoxMesh:
	var c := BoxMesh.new()
	c.size = Vector3(0.09, 0.05, 0.055)
	return c


static func _material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = HUESO
	m.roughness = 0.9
	return m
