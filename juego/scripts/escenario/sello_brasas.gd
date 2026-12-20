class_name SelloBrasas
extends Node3D
## Muro de fuego bajo y ancho que cierra un camino (tarea t3-ritual-fase1, §5.6 del diseño del tutorial 03): lenguas
## naranjas con el corazón violeta, brasas que suben y una sola luz. La colisión mide siempre `ALTO_COLISION` (el salto
## es de 1 m) y solo para a los personajes (capa LIMITES: las bolas y flechas la atraviesan). No quema: si se enciende
## con alguien encima, lo empuja `EMPUJE` m hacia el lado de `hacia`.
##   encender(s) / apagar(s): fundido en «s» s. Señal `apagado` al terminar de apagarse.
## El origen del nodo es el centro del sello, a ras de suelo, y el sello se extiende a lo largo de su eje X local.

signal encendido
signal apagado

const ALTO_COLISION := 3.0  ## m, siempre
const GROSOR := 0.5  ## m
const EMPUJE := 0.3  ## m
const LENGUA_CADA := 0.26  ## m entre lenguas

@export var ancho := 4.0  ## m
@export var alto_visible := 1.0  ## m que miden las lenguas más altas
@export var color := Color(1.0, 0.45, 0.1)  ## naranja; el corazón es violeta
@export var color_corazon := Color(0.55, 0.25, 1.0)
@export var hacia := Vector3.BACK  ## de qué lado se empuja a quien pille al encenderse (normal del sello)

var arde := false  ## encendido (o encendiéndose); falso apagado o apagándose
var intensidad := 0.0  ## 0…1: lo encendido que está (escala de las lenguas y de la luz)

var _cuerpo: StaticBody3D
var _colision: CollisionShape3D
var _lenguas: Array[Node3D] = []  ## pivotes en la base: se escalan en Y y la lengua crece desde el suelo
var _corazones: Array[Node3D] = []
var _fases: PackedFloat32Array = []
var _luz: OmniLight3D
var _brasas: CPUParticles3D
var _tween: Tween
var _t := 0.0
var _hacia_el_centro := 0.0  ## 0…1: cuánto ha avanzado `apagar_al_centro` (0 = todas las lenguas en pie)


func _ready() -> void:
	_cuerpo = StaticBody3D.new()
	_cuerpo.name = "Colision"
	_cuerpo.collision_layer = Capas.LIMITES
	_cuerpo.collision_mask = 0
	_colision = CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(ancho, ALTO_COLISION, GROSOR)
	_colision.shape = forma
	_colision.position.y = ALTO_COLISION / 2.0
	_colision.disabled = true
	_cuerpo.add_child(_colision)
	add_child(_cuerpo)
	var n := maxi(int(ancho / LENGUA_CADA), 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(global_position.x * 7.0 + global_position.z * 13.0)) + 5
	for i in n:
		var x := -ancho / 2.0 + (i + 0.5) * ancho / n
		_lenguas.append(_lengua(x, 0.13, color, 1.6, &"sello_lengua"))
		_corazones.append(_lengua(x, 0.065, color_corazon, 1.6, &"sello_corazon"))
		_fases.append(rng.randf() * TAU)
	_luz = OmniLight3D.new()
	_luz.light_color = color
	_luz.light_energy = 0.0
	_luz.omni_range = ancho * 0.9 + 1.5
	_luz.position.y = 0.6
	add_child(_luz)
	_brasas = CPUParticles3D.new()
	_brasas.amount = int(ancho * 6)
	_brasas.lifetime = 1.6
	_brasas.emitting = false
	_brasas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_brasas.emission_box_extents = Vector3(ancho / 2.0, 0.05, GROSOR / 2.0)
	_brasas.direction = Vector3.UP
	_brasas.spread = 18.0
	_brasas.gravity = Vector3(0, 0.6, 0)
	_brasas.initial_velocity_min = 0.5
	_brasas.initial_velocity_max = 1.1
	_brasas.scale_amount_min = 0.5
	_brasas.scale_amount_max = 1.0
	_brasas.mesh = Recursos.obtener(&"sello_brasa_malla", func() -> SphereMesh:
		var m := SphereMesh.new()
		m.radius = 0.03
		m.height = 0.06
		m.radial_segments = 4
		m.rings = 2
		return m) as Mesh
	_brasas.material_override = _material(&"sello_brasa", color, 3.5)
	add_child(_brasas)
	_aplicar()
	set_process(false)


func _process(delta: float) -> void:
	_t += delta
	_aplicar()


## Enciende el sello en «segundos» s. Con alguien encima, lo empuja EMPUJE m hacia `hacia`.
func encender(segundos: float) -> void:
	if arde and intensidad >= 1.0:
		return
	arde = true
	_hacia_el_centro = 0.0
	_colision.set_deferred(&"disabled", false)
	_empujar_a_los_que_pille()
	_fundir(1.0, segundos)
	_brasas.emitting = true
	set_process(true)


## Apaga el sello en «segundos» s (la colisión se quita al empezar). Emite `apagado` al terminar.
func apagar(segundos: float) -> void:
	if not arde and intensidad <= 0.0:
		return
	arde = false
	_colision.set_deferred(&"disabled", true)
	_fundir(0.0, segundos)
	_brasas.emitting = false


## Apaga el sello en «segundos» s **de los extremos al centro** (las lenguas de las puntas se rinden primero y las del medio
## las últimas): el cierre de la cámara de la llama (⑩). La colisión se quita al empezar. Emite `apagado` al terminar.
func apagar_al_centro(segundos: float) -> void:
	if not arde and intensidad <= 0.0:
		return
	arde = false
	_colision.set_deferred(&"disabled", true)
	_brasas.emitting = false
	if _tween:
		_tween.kill()
	_hacia_el_centro = 0.0
	if segundos <= 0.0:
		_hacia_el_centro = 1.0
		intensidad = 0.0
		_terminar_fundido()
		return
	_tween = create_tween()
	_tween.tween_property(self, "_hacia_el_centro", 1.0, segundos)
	_tween.tween_callback(func() -> void: intensidad = 0.0)
	_tween.finished.connect(_terminar_fundido)


func esta_bloqueando() -> bool:
	return arde and not _colision.disabled


func _fundir(meta: float, segundos: float) -> void:
	if _tween:
		_tween.kill()
	if segundos <= 0.0:
		intensidad = meta
		_terminar_fundido()
		return
	_tween = create_tween()
	_tween.tween_property(self, "intensidad", meta, segundos)
	_tween.finished.connect(_terminar_fundido)


func _terminar_fundido() -> void:
	_aplicar()
	if arde:
		encendido.emit()
	else:
		set_process(false)
		apagado.emit()


func _aplicar() -> void:
	var visible_ := intensidad > 0.001
	for i in _lenguas.size():
		var ondea := 0.75 + 0.25 * sin(_t * 7.0 + _fases[i]) * sin(_t * 3.1 + _fases[i] * 1.7)
		var d := absf(_lenguas[i].position.x) / (ancho / 2.0)  # 0 en el centro, 1 en las puntas
		var resto := 1.0 - clampf((_hacia_el_centro - (1.0 - d) * 0.7) / 0.3, 0.0, 1.0)  # las puntas se rinden primero
		var alto := maxf(alto_visible * intensidad * ondea * resto, 0.001)
		_lenguas[i].visible = visible_ and resto > 0.0
		_lenguas[i].scale = Vector3(1.0, alto, 1.0)
		_corazones[i].visible = visible_ and resto > 0.0
		_corazones[i].scale = Vector3(1.0, alto * 0.62, 1.0)
	_luz.light_energy = 1.8 * intensidad * (1.0 - _hacia_el_centro)
	_luz.visible = visible_


func _empujar_a_los_que_pille() -> void:
	var normal := (global_transform.basis * hacia).normalized()
	var medio := Vector3(ancho / 2.0 + 0.3, 0.0, GROSOR / 2.0 + 0.3)
	for grupo: StringName in [&"jugador", &"enemigos"]:
		for n: Node in get_tree().get_nodes_in_group(grupo):
			var p := n as Personaje
			if not p:
				continue
			var local := to_local(p.global_position)
			if absf(local.x) < medio.x and absf(local.z) < medio.z and local.y > -1.0 and local.y < ALTO_COLISION:
				p.empujar(normal, EMPUJE)


## Una lengua de fuego: un pivote en el suelo con un cono de 1 m de alto con la punta hacia arriba (se escala en Y).
func _lengua(x: float, radio: float, col: Color, energia: float, clave: StringName) -> Node3D:
	var pivote := Node3D.new()
	pivote.position = Vector3(x, 0.0, 0.0)
	var mi := MeshInstance3D.new()
	mi.mesh = _malla_cono(radio)
	mi.material_override = _material(clave, col, energia)
	mi.position.y = 0.5
	pivote.add_child(mi)
	add_child(pivote)
	return pivote


func _malla_cono(radio: float) -> Mesh:
	return Recursos.obtener(StringName("sello_cono_%.2f" % radio), func() -> CylinderMesh:
		var m := CylinderMesh.new()
		m.top_radius = 0.0
		m.bottom_radius = radio
		m.height = 1.0
		m.radial_segments = 5
		m.rings = 1
		return m) as Mesh


func _material(clave: StringName, col: Color, energia: float) -> StandardMaterial3D:
	return Recursos.obtener(StringName("%s_%s" % [clave, col.to_html()]), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = energia
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return m) as StandardMaterial3D
