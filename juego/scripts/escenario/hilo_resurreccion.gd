class_name HiloResurreccion
extends Node3D
## Lo que se ve de la resurrección de un lacayo del mago negro (tarea t3-ritual-fase1): un montón de huesos donde cayó,
## un anillo violeta en el suelo que se llena con la cuenta (`poner_progreso`, 0…1) y, desde los 8,5 s, el hilo violeta
## que baja del bastón del mago hasta los huesos, que tiemblan. `romper()` corta el hilo y vacía el anillo (han herido
## al mago); `quitar()` lo borra todo. Las cuentas son de `CuentasResurreccion`; esto es solo lo visible.

const VIOLETA := Color(0.6, 0.3, 1.0)
const RADIO_ANILLO := 0.6  ## m
const GROSOR_RAYO := 0.014  ## m: semiancho de la hebra principal (finísima)
const GROSOR_HALO := 0.006  ## m: semiancho de las hebras sueltas
const TRAMOS_RAYO := 16  ## segmentos de cada hebra
const AMPLITUD_RAYO := 0.16  ## m que se desvía a mitad de camino (se afina hacia los extremos)
const CADA_RAYO := 0.055  ## s entre una sacudida y la siguiente

var progreso := 0.0
var con_hilo := false

var _huesos: Node3D
var _disco: MeshInstance3D  ## lo que se llena
var _hilo: MeshInstance3D  ## el rayo: cintas finas que miran a la cámara, rehechas con sacudidas
var _malla_rayo: ImmediateMesh
var _ruido: Array[PackedVector3Array] = []  ## una desviación por punto y por hebra, renovada cada CADA_RAYO
var _t_ruido := 0.0
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _vaciando: Tween


## Crea el montón y el anillo en «donde» (el suelo, mundo), hijo de «padre».
static func crear(padre: Node3D, donde: Vector3) -> HiloResurreccion:
	var h := HiloResurreccion.new()
	h.name = "HiloResurreccion"
	padre.add_child(h)
	h.global_position = donde
	return h


func _ready() -> void:
	_huesos = DecoradoTutorial.huesos(Vector3(1.2, 0.2, 1.2))
	_huesos.visible = false  # aparece cuando el cuerpo ya se ha hundido (mostrar_huesos)
	add_child(_huesos)
	var borde := MeshInstance3D.new()
	borde.mesh = Recursos.obtener(&"hilo_resu_borde", func() -> TorusMesh:
		var m := TorusMesh.new()
		m.inner_radius = RADIO_ANILLO - 0.025
		m.outer_radius = RADIO_ANILLO + 0.025
		m.rings = 24
		m.ring_segments = 4
		return m) as Mesh
	borde.material_override = _material(&"hilo_resu_borde_mat", 1.2, 0.55)
	borde.position.y = 0.03
	add_child(borde)
	_disco = MeshInstance3D.new()
	_disco.mesh = Recursos.obtener(&"hilo_resu_disco", func() -> CylinderMesh:
		var m := CylinderMesh.new()
		m.top_radius = RADIO_ANILLO - 0.04
		m.bottom_radius = RADIO_ANILLO - 0.04
		m.height = 0.01
		m.radial_segments = 24
		m.rings = 1
		return m) as Mesh
	_disco.material_override = _material(&"hilo_resu_disco_mat", 2.2, 0.5)
	_disco.position.y = 0.035
	add_child(_disco)
	_hilo = MeshInstance3D.new()
	_malla_rayo = ImmediateMesh.new()
	_hilo.mesh = _malla_rayo
	_hilo.material_override = _material_rayo()
	_hilo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hilo.visible = false
	_hilo.top_level = true
	add_child(_hilo)
	poner_progreso(progreso)


func _process(delta: float) -> void:
	_t += delta
	_t_ruido += delta
	if con_hilo and is_instance_valid(_huesos):
		_huesos.position = Vector3(sin(_t * 41.0), 0.0, cos(_t * 37.0)) * 0.02  # los huesos tiemblan


## Cuánto de la cuenta se ha cumplido (0…1): el disco violeta crece desde el centro hasta llenar el anillo.
func poner_progreso(p: float) -> void:
	progreso = clampf(p, 0.0, 1.0)
	if _disco:
		_disco.visible = progreso > 0.01
		var r := maxf(progreso, 0.001)
		_disco.scale = Vector3(r, 1.0, r)


## El rayo sale de «bastón» (mundo) y baja a los huesos; se llama cada fotograma, porque el mago se mueve. Son tres hebras
## finísimas que se retuercen y saltan unas décimas de segundo cada vez: una corriente mágica inestable, no una barra.
func conectar_hilo(baston: Vector3) -> void:
	con_hilo = true
	if not _hilo:
		return
	var a := baston
	var b := global_position + Vector3.UP * 0.15
	if a.distance_to(b) < 0.05:
		return
	if _ruido.is_empty() or _t_ruido >= CADA_RAYO:
		_renovar_ruido()
	_hilo.visible = true
	_hilo.global_transform = Transform3D.IDENTITY
	_malla_rayo.clear_surfaces()
	_hebra(a, b, 0, GROSOR_RAYO, 1.0)
	_hebra(a, b, 1, GROSOR_HALO, 1.7)
	_hebra(a, b, 2, GROSOR_HALO, 1.4)


## Una hebra del rayo: cinta de «semiancho» m desde a hasta b, con los puntos desviados al azar (más a mitad de camino).
func _hebra(a: Vector3, b: Vector3, i: int, semiancho: float, fuerza: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var hacia_cam := (cam.global_position - (a + b) / 2.0).normalized() if cam else Vector3.UP
	var eje := (b - a).normalized()
	var lado_ := eje.cross(hacia_cam)
	lado_ = lado_.normalized() if lado_.length() > 0.01 else Vector3.RIGHT
	var arriba := lado_.cross(eje).normalized()
	_malla_rayo.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for k in TRAMOS_RAYO + 1:
		var s := float(k) / TRAMOS_RAYO
		var desvio := _ruido[i][k] * AMPLITUD_RAYO * fuerza * sin(s * PI)
		var p := a.lerp(b, s) + lado_ * desvio.x + arriba * desvio.y
		_malla_rayo.surface_add_vertex(p - lado_ * semiancho)
		_malla_rayo.surface_add_vertex(p + lado_ * semiancho)
	_malla_rayo.surface_end()


func _renovar_ruido() -> void:
	_t_ruido = 0.0
	_ruido.clear()
	for i in 3:
		var v := PackedVector3Array()
		for k in TRAMOS_RAYO + 1:
			v.append(Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0), 0.0))
		_ruido.append(v)


## Han herido al mago: el hilo se corta con unas chispas y el anillo se vacía en 0,3 s.
func romper() -> void:
	if con_hilo:
		Efectos.chispas(get_parent(), global_position + Vector3.UP * 0.2)
	con_hilo = false
	if _hilo:
		_hilo.visible = false
	if is_instance_valid(_huesos):
		_huesos.position = Vector3.ZERO
	if _vaciando:
		_vaciando.kill()
	_vaciando = create_tween()
	_vaciando.tween_method(poner_progreso, progreso, 0.0, 0.3)


func quitar() -> void:
	if _vaciando:
		_vaciando.kill()
	queue_free()


func _material(clave: StringName, energia: float, alfa: float) -> StandardMaterial3D:
	return Recursos.obtener(clave, func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(VIOLETA, alfa)
		m.emission_enabled = true
		m.emission = VIOLETA
		m.emission_energy_multiplier = energia
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if alfa < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
		return m) as StandardMaterial3D


## El montón de huesos se ve (cuando el cuerpo ya se ha hundido) o se oculta.
func mostrar_huesos(si: bool) -> void:
	if _huesos:
		_huesos.visible = si


## El material del rayo: violeta claro, sin luz, aditivo y visible por las dos caras.
func _material_rayo() -> StandardMaterial3D:
	return Recursos.obtener(&"hilo_resu_rayo_mat", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.78, 0.55, 1.0)
		m.emission_enabled = true
		m.emission = Color(0.7, 0.4, 1.0)
		m.emission_energy_multiplier = 3.0
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m) as StandardMaterial3D
