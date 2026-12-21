class_name SelloPuerta
extends Node3D
## El sello cobalto de la puerta grande de la sala (tutorial 04, ⑦–⑨; tarea t4-sala-sello): dos mitades (`SelloIzq`, la del cristal oeste, y
## `SelloDer`, la del este, vistas desde la sala) que laten con el periodo de su cristal. `apagar_mitad()` la deja de piedra y `deshacer()`
## junta las dos, da un fogonazo y las disuelve en motas. Cada mitad tiene su propio material (copia del del kit, que es compartido).

signal deshecho_del_todo

enum Lado { IZQ, DER }

const COBALTO := Color("2A55FF")
const PIEDRA := Color("2B3342")  ## el color de una mitad apagada
const EMISION_BASE := 1.0  ## × COBALTO
const BRILLO_FOGONAZO := 3.0

var izq: Node3D
var der: Node3D
var periodo_izq := 2.0  ## s: el latido de cada mitad (lo pone la sala con el del cristal)
var periodo_der := 2.0
var brillo_izq := 1.0  ## × la emisión (el cristal intensificado, ×1,6)
var brillo_der := 1.0
var izq_encendida := true
var der_encendida := true
var deshecho := false

var _mats: Array[ShaderMaterial] = [null, null]
var luz: OmniLight3D  ## la luz cobalto del sello: baja con cada mitad apagada y se va al deshacerse (t4-atmosfera)
var _fuerza := [1.0, 1.0]  ## 0 = apagada, 1 = encendida (se anima al apagar)
var _flash := 0.0
var _t := 0.0


## Se enlaza con los dos nodos de la pieza (`SelloIzq` y `SelloDer`) y les da su material propio.
func montar(mitad_izq: Node3D, mitad_der: Node3D) -> void:
	izq = mitad_izq
	der = mitad_der
	_mats[Lado.IZQ] = _propio(izq)
	_mats[Lado.DER] = _propio(der)
	_poner_luz()
	_pintar()


static func _propio(mitad: Node3D) -> ShaderMaterial:
	var mat: ShaderMaterial = null
	for n: Node in mitad.find_children("*", "MeshInstance3D", true, false) + ([mitad] if mitad is MeshInstance3D else []):
		var mi := n as MeshInstance3D
		var base := mi.material_override as ShaderMaterial
		if base == null:
			continue
		if mat == null:
			mat = base.duplicate() as ShaderMaterial
		mi.material_override = mat
	return mat


func encendida(lado: int) -> bool:
	return izq_encendida if lado == Lado.IZQ else der_encendida


## Apaga una mitad en `segundos` s: la emisión se va y el color pasa a piedra. Sonido `sello_mitad_apaga`.
func apagar_mitad(lado: int, segundos: float) -> void:
	if not encendida(lado):
		return
	if lado == Lado.IZQ:
		izq_encendida = false
	else:
		der_encendida = false
	if segundos <= 0.0:  # recarga: ya apagada, sin sonido
		_fuerza[lado] = 0.0
		_pintar()
		return
	Sonidos.reproducir(&"sello_mitad_apaga", global_position)
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		_fuerza[lado] = v
		_pintar(), 1.0, 0.0, maxf(segundos, 0.01)).set_trans(Tween.TRANS_SINE)


## Las dos mitades se juntan, dan un fogonazo cobalto y se disuelven en motas en `segundos` s. Sonido `sello_deshace`.
func deshacer(segundos: float) -> void:
	if deshecho:
		return
	deshecho = true
	Sonidos.reproducir(&"sello_deshace", global_position)
	var luz := OmniLight3D.new()
	luz.light_color = COBALTO
	luz.light_energy = 0.0
	luz.omni_range = 7.0
	luz.shadow_enabled = false
	add_child(luz)
	luz.global_position = global_position
	var motas := _motas()
	add_child(motas)
	motas.global_position = global_position
	var t := create_tween()
	t.tween_property(self, "_flash", 1.0, segundos * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(luz, "light_energy", 6.0, segundos * 0.25)
	t.tween_callback(func() -> void: motas.emitting = true)
	t.tween_property(self, "_flash", 0.0, segundos * 0.75)
	t.parallel().tween_property(luz, "light_energy", 0.0, segundos * 0.75)
	t.parallel().tween_property(izq, "scale", Vector3.ONE * 0.01, segundos * 0.75).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(der, "scale", Vector3.ONE * 0.01, segundos * 0.75).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		izq.visible = false
		der.visible = false
		luz.queue_free()
		deshecho_del_todo.emit())
	var fin := create_tween()
	fin.tween_interval(segundos + motas.lifetime)
	fin.tween_callback(motas.queue_free)


func _process(delta: float) -> void:
	_t += delta
	_luz_viva()
	if not deshecho or _flash > 0.0:
		_pintar()


func _pintar() -> void:
	for lado in 2:
		var mat := _mats[lado]
		if mat == null:
			continue
		var periodo := periodo_izq if lado == Lado.IZQ else periodo_der
		var brillo := brillo_izq if lado == Lado.IZQ else brillo_der
		var fuerza: float = _fuerza[lado]
		var latido := 0.8 + 0.2 * sin(TAU * _t / maxf(periodo, 0.1))
		mat.set_shader_parameter(&"emision", COBALTO * (EMISION_BASE * latido * brillo * fuerza + _flash * BRILLO_FOGONAZO))
		mat.set_shader_parameter(&"color", PIEDRA.lerp(COBALTO, fuerza))


## Las motas en que se deshace: pequeñas esferas cobalto que suben y se apagan.
func _motas() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Motas"
	var m := SphereMesh.new()
	m.radius = 0.03
	m.height = 0.06
	m.radial_segments = 4
	m.rings = 2
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("8FB0FF")
	m.material = mat
	p.mesh = m
	p.amount = 60
	p.lifetime = 1.4
	p.one_shot = true
	p.explosiveness = 0.7
	p.emitting = false
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.7
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.9
	p.gravity = Vector3(0, 0.15, 0)
	return p


## Sin animación: las dos mitades fuera (recarga con la puerta ya abierta).
func deshacer_ya() -> void:
	deshecho = true
	izq_encendida = false
	der_encendida = false
	izq.visible = false
	der.visible = false


## La luz cobalto del sello, sin sombra, en su centro.
func _poner_luz() -> void:
	luz = OmniLight3D.new()
	luz.name = "LuzSello"
	luz.light_color = COBALTO
	luz.light_energy = MapaSelloAtmosfera.SELLO_ENERGIA
	luz.omni_range = MapaSelloAtmosfera.SELLO_ALCANCE
	luz.shadow_enabled = false
	add_child(luz)


## Su energía es la media de las dos mitades, con el latido; deshecho el sello, se apaga.
func _luz_viva() -> void:
	if luz == null:
		return
	var fuerza := 0.0 if deshecho else (float(_fuerza[Lado.IZQ]) + float(_fuerza[Lado.DER])) * 0.5
	luz.light_energy = MapaSelloAtmosfera.SELLO_ENERGIA * fuerza * (0.85 + 0.15 * sin(TAU * _t / 2.0))
	luz.visible = luz.light_energy > 0.01
