class_name Piedrecillas
extends MultiMeshInstance3D
## Piedrecillas que ruedan solas ladera abajo cerca de lo que se ve (tarea t5-atmosfera): cada pocos segundos, unos
## guijarros recorren un par de metros dando saltitos y se quedan. Sin colisión, sin daño y sin ruido: son pequeñas para
## que no parezcan un tronco. Hija de TramoDescenso (sus coordenadas).

const T_RODAR := 1.5  ## s que tardan
const RADIO := 0.075  ## m
const CERCA := 7.0  ## m del caballero

var tandas := 0  ## cuántas han salido (las pruebas)
var _tramo: Tramo
var _jugador: Node3D
var _azar := RandomNumberGenerator.new()
var _t := 0.0
var _espera := 2.0
var _desde: Array[Vector2] = []
var _dir: Array[Vector2] = []


func _ready() -> void:
	_tramo = get_parent() as Tramo
	_azar.seed = 9
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = Geometria.roca(77)
	multimesh.instance_count = MapaDescensoAtmosfera.PIEDRECILLAS.y
	multimesh.visible_instance_count = 0
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("77706a")
	m.roughness = 1.0
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	_t += delta
	if _t >= _espera and not _soltar():
		_t = 0.0
		return
	if multimesh.visible_instance_count == 0 or _t > T_RODAR:
		return
	for i in _desde.size():
		var t := clampf(_t / T_RODAR * (1.0 + 0.08 * i), 0.0, 1.0)
		var avance := 1.0 - (1.0 - t) * (1.0 - t)  # se van frenando
		var p := _desde[i] + _dir[i] * MapaDescensoAtmosfera.PIEDRECILLAS_M * avance
		var salto := absf(sin(avance * PI * 3.0)) * 0.12 * (1.0 - avance)
		var base := Basis(Vector3(_dir[i].y, 0, -_dir[i].x).normalized(), avance * 14.0).scaled_local(Vector3.ONE * RADIO * 2.0)
		multimesh.set_instance_transform(i, Transform3D(base, Vector3(p.x, _tramo.altura(p) + RADIO * 0.5 + salto, p.y)))


## Una tanda nueva junto al caballero; false si aún no toca (no está en el tramo).
func _soltar() -> bool:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Node3D
		return false
	var local := _tramo.to_local(_jugador.global_position)
	var centro := Vector2(local.x, local.z)
	if not MapaDescenso.MAPA.has_point(centro):
		return false
	_t = 0.0
	_espera = _azar.randf_range(MapaDescensoAtmosfera.PIEDRECILLAS_CADA.x, MapaDescensoAtmosfera.PIEDRECILLAS_CADA.y)
	var origen := centro + Vector2.from_angle(_azar.randf() * TAU) * _azar.randf_range(2.5, CERCA)
	_desde.clear()
	_dir.clear()
	var n := _azar.randi_range(MapaDescensoAtmosfera.PIEDRECILLAS.x, MapaDescensoAtmosfera.PIEDRECILLAS.y)
	for i in n:
		var p := origen + Vector2(_azar.randf_range(-0.5, 0.5), _azar.randf_range(-0.5, 0.5))
		_desde.append(p)
		_dir.append(MapaDescensoAtmosfera.ladera_abajo(p).rotated(_azar.randf_range(-0.3, 0.3)))
		multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3(p.x, _tramo.altura(p), p.y)))
	multimesh.visible_instance_count = n
	tandas += 1
	return true
