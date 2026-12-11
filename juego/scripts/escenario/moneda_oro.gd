class_name MonedaOro
extends Node3D
## Moneda de oro (tarea mas-mejoras-tutorial): la suelta un Destructible al romperse (su campo «oro»). Salta en arco
## hasta el suelo, rebota una vez y se queda tumbada, con un destello cálido de vez en cuando para que se vea de noche.
## Se recoge PISÁNDOLA (sin imán; decisión de Álvaro): con el caballero vivo a menos de radio_recoger en horizontal,
## suma su valor a EstadoJuego, suena «moneda» y desaparece. No caduca. Sin física ni colisión: no estorba.
## Como LlamaEsperanza, se recoge por distancia, sin Area3D: el radio es exacto.

signal recogida(valor: int)

@export var valor := 1
@export var radio_recoger := Medidas.radio(0.5)  ## 0,5 m en horizontal
@export var alto_recoger := 0.8  ## m de diferencia vertical máxima
@export var t_sin_recoger := 0.4  ## s tras soltarse en que aún no se recoge (ni en el aire)
@export var t_salto := 0.45
@export var alto_salto := 0.6
@export var alto_rebote := 0.1
@export var t_rebote := 0.18

const DIAMETRO := 0.16
const GRUESO := 0.025
const COLOR := Color("B8892E")
const COLOR_CANTO := Color("7A5A1E")
const COLOR_DESTELLO := Color(1.0, 0.86, 0.5)  ## cálido: el blanco puro es de la esperanza
const ALCANCE_SALTO := Vector2(0.4, 0.9)  ## m en horizontal

var _moneda: MeshInstance3D
var _destello: MeshInstance3D
var _t := 0.0
var _desde := Vector3.ZERO
var _hasta := Vector3.ZERO
var _en_suelo := false
var _recogida := false
var _t_destello := 0.0
var _giro := 0.0
var _jugador: Jugador


## Suelta «n» monedas desde «pos» (la base del objeto roto), sesgadas hacia «empuje» (horizontal, normalizado).
static func soltar(padre: Node, pos: Vector3, empuje: Vector3, n: int) -> Array[MonedaOro]:
	var lista: Array[MonedaOro] = []
	for i in n:
		var m := MonedaOro.new()
		m.name = "MonedaOro"
		padre.add_child(m)
		var ang := randf() * TAU
		var dir := (Vector3(cos(ang), 0, sin(ang)) + empuje * 0.8).normalized()
		m.lanzar(pos + Vector3.UP * 0.3, dir * randf_range(ALCANCE_SALTO.x, ALCANCE_SALTO.y))
		lista.append(m)
	return lista


func _ready() -> void:
	add_to_group(&"monedas")
	_moneda = MeshInstance3D.new()
	_moneda.name = "Moneda"
	_moneda.mesh = Recursos.obtener(&"moneda_oro", _malla)
	_moneda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moneda.position.y = GRUESO * 0.5  # tumbada, apoyada en el suelo (no medio enterrada)
	add_child(_moneda)
	_destello = MeshInstance3D.new()
	_destello.name = "Destello"
	_destello.mesh = Recursos.obtener(&"moneda_destello", func() -> Mesh:
		var s := SphereMesh.new()
		s.radius = 0.05
		s.height = 0.1
		s.radial_segments = 6
		s.rings = 3
		return s)
	_destello.material_override = Recursos.obtener(&"moneda_destello_mat", func() -> Material:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(COLOR_DESTELLO, 0.7)
		m.emission_enabled = true
		m.emission = COLOR_DESTELLO
		m.emission_energy_multiplier = 3.0
		return m)
	_destello.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_destello.position.y = GRUESO
	_destello.scale = Vector3.ONE * 0.01
	_destello.visible = false
	add_child(_destello)
	_t_destello = randf_range(0.6, 1.5)
	_giro = randf() * TAU


## Empieza el salto desde «desde» con un desplazamiento horizontal «salto». Busca el suelo donde caerá y, si hay un
## obstáculo (muro, tronco) en medio, se queda más cerca.
func lanzar(desde: Vector3, salto: Vector3) -> void:
	_desde = desde
	global_position = desde
	_hasta = desde + salto
	_hasta.y = desde.y
	_t = 0.0
	_en_suelo = false
	_ajustar_destino.call_deferred()


func _ajustar_destino() -> void:
	if not is_inside_tree():
		return
	var espacio := get_world_3d().direct_space_state
	var alto := Vector3.UP * 0.2
	var q := PhysicsRayQueryParameters3D.create(_desde + alto, _hasta + alto, Capas.ESCENARIO)
	var choque := espacio.intersect_ray(q)
	if not choque.is_empty():
		var p: Vector3 = choque.position
		_hasta = _desde.lerp(Vector3(p.x, _desde.y, p.z), 0.6)
	var abajo := PhysicsRayQueryParameters3D.create(_hasta + Vector3.UP * 1.0, _hasta + Vector3.DOWN * 3.0,
			Capas.ESCENARIO)
	var suelo := espacio.intersect_ray(abajo)
	_hasta.y = (suelo.position as Vector3).y if not suelo.is_empty() else _desde.y - 0.3


func _physics_process(delta: float) -> void:
	if _recogida:
		return
	_t += delta
	if not _en_suelo:
		_volar()
	else:
		_brillar(delta)
	if _t >= t_sin_recoger and _en_suelo:
		_mirar_jugador()


## Arco (parábola) hasta el suelo, girando de canto; después, un rebote pequeño y tumbada.
func _volar() -> void:
	var k := _t / t_salto
	if k < 1.0:
		var p := _desde.lerp(_hasta, k)
		p.y += alto_salto * 4.0 * k * (1.0 - k)
		global_position = p
		_moneda.rotation = Vector3(PI / 2.0, _giro + _t * 14.0, 0.0)  # de canto, dando vueltas
		return
	var r := (_t - t_salto) / t_rebote
	if r < 1.0:
		global_position = _hasta + Vector3.UP * alto_rebote * 4.0 * r * (1.0 - r)
		_moneda.rotation = Vector3(PI / 2.0 * (1.0 - r), _giro, 0.0)
		return
	global_position = _hasta
	_moneda.rotation = Vector3(0.0, _giro, 0.0)  # tumbada
	_en_suelo = true


func _brillar(delta: float) -> void:
	_t_destello -= delta
	if _t_destello > 0.0:
		return
	_t_destello = randf_range(1.5, 2.5)
	_destello.visible = true
	var t := create_tween()
	t.tween_property(_destello, "scale", Vector3.ONE, 0.12).set_ease(Tween.EASE_OUT)
	t.tween_property(_destello, "scale", Vector3.ONE * 0.01, 0.2).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: _destello.visible = false)


func _mirar_jugador() -> void:
	if not _jugador:
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		if not _jugador:
			return
	if not _jugador.esta_vivo():
		return
	var d := _jugador.global_position - global_position
	if Vector2(d.x, d.z).length() <= radio_recoger and absf(d.y) <= alto_recoger:
		_recoger()


func esta_en_suelo() -> bool:
	return _en_suelo


func esta_recogida() -> bool:
	return _recogida


func _recoger() -> void:
	_recogida = true
	EstadoJuego.sumar_oro(valor)
	Sonidos.reproducir(&"moneda", global_position)
	recogida.emit(valor)
	_destello.visible = true
	var t := create_tween().set_parallel(true)
	t.tween_property(_destello, "scale", Vector3.ONE * 1.4, 0.15)
	t.tween_property(_moneda, "scale", Vector3.ONE * 0.01, 0.15)
	t.chain().tween_callback(queue_free)


## Disco de 12 lados: cara dorada y canto más oscuro (colores por vértice), con sombreado plano en el canto.
static func _malla() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lados := 12
	var r := DIAMETRO * 0.5
	var h := GRUESO * 0.5
	for i in lados:
		var a0 := TAU * i / lados
		var a1 := TAU * (i + 1) / lados
		var p0 := Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		st.set_color(COLOR)
		# Caras de arriba y de abajo (horario visto desde fuera: cara delantera en Godot).
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(0, h, 0)); st.add_vertex(p0 + Vector3.UP * h); st.add_vertex(p1 + Vector3.UP * h)
		st.set_normal(Vector3.DOWN)
		st.add_vertex(Vector3(0, -h, 0)); st.add_vertex(p1 + Vector3.DOWN * h); st.add_vertex(p0 + Vector3.DOWN * h)
		# Canto.
		st.set_color(COLOR_CANTO)
		st.set_normal(((p0 + p1) * 0.5).normalized())
		st.add_vertex(p0 + Vector3.UP * h); st.add_vertex(p1 + Vector3.DOWN * h); st.add_vertex(p1 + Vector3.UP * h)
		st.add_vertex(p0 + Vector3.UP * h); st.add_vertex(p0 + Vector3.DOWN * h); st.add_vertex(p1 + Vector3.DOWN * h)
	var m := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.metallic = 0.35
	mat.roughness = 0.6
	mat.emission_enabled = true
	mat.emission = Color("C98A1E")  # más saturado que el color: un brillo cálido, nunca blanco
	mat.emission_energy_multiplier = 0.35  # que se lea de noche sin luz propia
	m.surface_set_material(0, mat)
	return m
