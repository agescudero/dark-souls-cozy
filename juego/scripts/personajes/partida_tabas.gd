class_name PartidaTabas
extends Node3D
## Dos esqueletos jugando a las tabas (tarea t5-tabas-vigia): sentados cara a cara, con las armas en el suelo; cada 3–5 s
## uno lanza, los huesecillos saltan entre los dos y el otro protesta. Al alertarse uno, se levanta con sus armas; la
## partida se para y vuelve cuando los dos están en su puesto y desprevenidos. Va en el punto medio.

const HUESECILLOS := 4
const HUESO := Color(0.76, 0.68, 0.52)
const T_VUELO := 0.55
const ALTURA_MANO := 0.3
const SENTADO := &"jugar_tabas"
const LANZAR := &"jugar_tabas_lanzar"
const PROTESTAR := &"jugar_tabas_protestar"
const CICLO := 48.0  ## fotogramas del bucle «jugar_tabas» (el clip no viene como bucle: se rebobina)
const DURA_GESTO := 29.0  ## fotogramas de lanzar y protestar
const F_LANZAR_TABAS := 14  ## las tabas salen de la mano
const F_PROTESTA := 8  ## el chasquido
const PUESTO := 0.35  ## m: más lejos de su sitio no se sienta

@export var intervalo := Vector2(3.0, 5.0)

var jugadores: Array[Esqueleto] = []
var lanzamientos := 0
var armas: Array[ArmasDejadas] = []
var _puestos: Array[Vector3] = []
var _t := 1.0
var _turno := 0
var _huesos: Array[MeshInstance3D] = []


func _ready() -> void:
	for e in jugadores:
		var a := ArmasDejadas.new()
		e.add_child(a)
		armas.append(a)
		_puestos.append(e.global_position)
	for i in HUESECILLOS:
		var h := MeshInstance3D.new()
		h.mesh = Recursos.obtener(&"taba_malla", _malla)
		h.material_override = Recursos.obtener(&"taba_material", _material)
		h.position = Vector3(cos(i * 1.7), 0.0, sin(i * 2.3)) * 0.16 + Vector3.UP * 0.03
		h.rotation.y = i * 1.9
		add_child(h)
		_huesos.append(h)


func jugando() -> bool:
	return jugadores.size() == 2 and _sentado(0) and _sentado(1)


func _sentado(i: int) -> bool:
	var e := jugadores[i]
	return e.esta_vivo() and e.esta_desprevenido() and e.estado == Enemigo.Estado.REPOSO \
			and Vector2(e.global_position.x - _puestos[i].x, e.global_position.z - _puestos[i].z).length() < PUESTO


func _physics_process(delta: float) -> void:
	for i in jugadores.size():
		_postura(i)
	if not jugando():
		_t = intervalo.x
		return
	_t -= delta
	if _t <= 0.0:
		_t = randf_range(intervalo.x, intervalo.y)
		_lanzar()


## Sentado o en pie, según esté: el muerto se queda como cayó (sin recuperar las armas).
func _postura(i: int) -> void:
	var e := jugadores[i]
	if not e.esta_vivo():
		return
	var accion := e.anim.accion
	if not _sentado(i):
		armas[i].tomar()
		if accion == SENTADO or accion == LANZAR or accion == PROTESTAR:
			e.anim.soltar(0.2)
		return
	armas[i].dejar()
	if accion == SENTADO:
		if e.anim.fotograma() >= CICLO:
			e.anim.buscar(e.anim.fotograma() - CICLO)
	elif (accion != LANZAR and accion != PROTESTAR) or e.anim.fotograma() >= DURA_GESTO:
		e.anim.poner(SENTADO, 0.0, 0.2)


func _lanzar() -> void:
	var quien := jugadores[_turno]
	var otro := jugadores[1 - _turno]
	_turno = 1 - _turno
	lanzamientos += 1
	quien.anim.poner(LANZAR, 0.0, 0.15)
	await get_tree().create_timer(F_LANZAR_TABAS / Animador.FPS, false, true).timeout
	if not is_inside_tree() or not jugando():
		return
	Sonidos.reproducir(&"tabas", global_position)
	var mano := to_local(quien.global_position).move_toward(Vector3.ZERO, 0.35) + Vector3.UP * ALTURA_MANO
	for i in _huesos.size():
		var h := _huesos[i]
		var destino := Vector3(randf_range(-0.2, 0.2), 0.03, randf_range(-0.2, 0.2))
		var t := h.create_tween()
		t.tween_method(_volar.bind(h, mano, destino), 0.0, 1.0, T_VUELO + i * 0.05)
	# La protesta del otro, cuando ya han caído.
	await get_tree().create_timer(T_VUELO + 0.2, false, true).timeout
	if not is_inside_tree() or not jugando():
		return
	otro.anim.poner(PROTESTAR, 0.0, 0.15)
	await get_tree().create_timer(F_PROTESTA / Animador.FPS, false, true).timeout
	if is_inside_tree() and jugando():
		Sonidos.reproducir(&"tabas", otro.global_position, -4.0)


func _volar(u: float, hueso: MeshInstance3D, desde: Vector3, hasta: Vector3) -> void:
	hueso.position = desde.lerp(hasta, u) + Vector3.UP * sin(u * PI) * 0.45
	hueso.rotation.x = u * TAU * 2.0 if u < 1.0 else 0.0


static func _malla() -> BoxMesh:
	var c := BoxMesh.new()
	c.size = Vector3(0.09, 0.05, 0.055)
	return c


static func _material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = HUESO
	m.roughness = 0.9
	return m
