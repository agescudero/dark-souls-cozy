class_name PuertaDrazga
extends Node3D
## La puerta-losa drazga: la de la salida del santuario (⑲, tarea t2-sala-foso; losa del kit, `puerta_losa`) y la grande de la sala
## del sello (tutorial 04, ⑧–⑨, tarea t4-sala-sello; pieza `puerta_losa_grande` con marco y sello). Con colisión que, con abrir(), se hunde
## en el suelo con polvo, temblor y retumbo. El nodo va a ras de suelo, en el centro del vano. El acabado del kit se desvanece si
## tapa al caballero (está del lado de la cámara).
## La del tramo 2 es fina en X y ancha en Z (se gira). La grande ya va a lo largo de X, con el frente (el sello) a +Z, y no se gira.

signal abierta  ## terminó de hundirse: ya se pasa
signal atasco(indice: int)  ## la losa se ha parado en un atasco (empieza la pausa)
signal estremecida  ## terminó de ceder los cm de un estremecimiento


const PIEZA_GRANDE := &"puerta_losa_grande"

@export var pieza: StringName = &"puerta_losa"  ## pieza del kit (`PIEZA_GRANDE`: con marco, sello y CentroSello)
@export var tam := Vector3(0.4, 1.9, 3.5)  ## grosor, alto y ancho de la losa (m)
@export var alto_colision := 3.5  ## la colisión es más alta que la losa: no se salta por encima
@export var t_abrir := 3.0  ## s que tarda en hundirse
@export var temblor := 0.06  ## sacudida de cámara
@export var t_entre_temblores := 0.5
@export var temblor_atasco := 0.12  ## sacudida del tirón de un atasco (el segundo, el doble)

var esta_abierta := false
var abriendose := false
var losa: MeshInstance3D  ## el nodo que se hunde (con el sello dentro, en la grande)
var marco: Node3D  ## solo la grande: las jambas y el dintel, que no se mueven
var sello_izq: Node3D  ## solo la grande
var sello_der: Node3D
var centro_sello: Node3D  ## solo la grande: de aquí parten los hilos de luz

var _colisiones: Array[CollisionShape3D] = []
var _y_hundida := 0.0  ## altura de la losa del todo hundida
var _y_arranque := 0.0  ## desde donde empieza a hundirse
var _t := 0.0
var _segundos := 0.0
var _atasco_pausas: Array = []
var _atascos_dados := 0
var _polvo_continuo: CPUParticles3D
var _bucle: AudioStreamPlayer3D
var _t_estremece: Tween


func es_grande() -> bool:
	return pieza == PIEZA_GRANDE


## Fracción (0–1) de lo que lleva hundido a los `t` s de abrir `segundos` s de movimiento con `atascos` (cada uno `[fracción, pausa]`).
## Entre atascos baja con aceleración y frenada suaves (sinusoidal), así que en cada atasco llega parada y sale parada. Pura: la prueba la lee.
static func progreso(t: float, segundos: float, atascos: Array) -> float:
	var f0 := 0.0
	var resto := t
	var paradas: Array = atascos.duplicate()
	paradas.append([1.0, 0.0])
	for a: Array in paradas:
		var f1: float = a[0]
		var dur: float = maxf((f1 - f0) * segundos, 0.0001)
		if resto < dur:
			var u := resto / dur
			return lerpf(f0, f1, 0.5 - 0.5 * cos(PI * u))
		resto -= dur
		if resto < float(a[1]):
			return f1
		resto -= float(a[1])
		f0 = f1
	return 1.0


## Lo que dura abrir_con_atascos(): el movimiento más las pausas.
static func duracion_total(segundos: float, atascos: Array) -> float:
	var t := segundos
	for a: Array in atascos:
		t += float(a[1])
	return t


func _ready() -> void:
	if es_grande():
		_montar_grande()
	else:
		_montar_clasica()


## La losa del kit estirada a su vano; la colisión es la de aquí.
func _montar_clasica() -> void:
	losa = MeshInstance3D.new()
	losa.name = "Losa"
	losa.position.y = tam.y * 0.5
	var p := KitDrazgo.crear(&"puerta_losa")
	var choque := p.get_node(^"Choque")
	p.remove_child(choque)
	choque.free()
	p.transform = Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis.from_scale(Vector3(tam.z / 4.0, tam.y / 2.6, 1.0)),
			Vector3(0.0, -tam.y * 0.5, 0.0))
	losa.add_child(p)
	add_child(losa)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var forma := BoxShape3D.new()
	forma.size = Vector3(tam.x, alto_colision, tam.z)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position.y = alto_colision * 0.5
	cuerpo.add_child(col)
	add_child(cuerpo)
	_colisiones.append(col)
	_y_hundida = -tam.y * 0.5 - 0.02


## La pieza grande del kit: el marco se queda, la `Losa` (con `SelloIzq` y `SelloDer`) se hunde, y su choque (`ChoqueLosa`) hasta el final.
func _montar_grande() -> void:
	var p := KitDrazgo.crear(PIEZA_GRANDE)
	p.name = "Pieza"
	add_child(p)
	marco = p.find_child("Marco", true, false) as Node3D
	centro_sello = p.find_child("CentroSello", true, false) as Node3D
	var nodo_losa := p.find_child("Losa", true, false) as Node3D
	var padre_losa := nodo_losa.get_parent()
	# `losa` es un MeshInstance3D sin malla que envuelve al nodo de la pieza: así el resto del código y de las pruebas la tratan igual.
	losa = MeshInstance3D.new()
	losa.name = "LosaMovil"
	padre_losa.add_child(losa)
	padre_losa.remove_child(nodo_losa)
	losa.add_child(nodo_losa)
	sello_izq = p.find_child("SelloIzq", true, false) as Node3D
	sello_der = p.find_child("SelloDer", true, false) as Node3D
	var cuerpo := p.get_node(^"ChoqueLosa")
	for c in cuerpo.get_children():
		if c is CollisionShape3D:
			_colisiones.append(c)
	_y_hundida = -tam.y - 0.02


func abrir() -> void:
	abrir_con_atascos(t_abrir, [])


## Se hunde en `segundos` s de movimiento, parándose en cada atasco `[fracción, pausa]` (la pausa se suma). En cada atasco da un tirón
## (sacudida y polvo). Sale `atasco(indice)` al pararse. Con `[]`, es la apertura de siempre.
func abrir_con_atascos(segundos: float, atascos: Array) -> void:
	if esta_abierta or abriendose:
		return
	abriendose = true
	_t = 0.0
	_segundos = segundos
	_atasco_pausas = atascos
	_atascos_dados = 0
	_y_arranque = losa.position.y
	Sonidos.reproducir(&"memorial_piedras", global_position)
	_polvo_continuo = _polvo()
	_polvo_continuo.position.y = tam.y if es_grande() else 0.0
	add_child(_polvo_continuo)
	_polvo_continuo.emitting = true
	if es_grande():
		_bucle = Sonidos.reproducir_bucle(&"puerta_grande_hunde", self, 0.0, 30.0)
	set_process(true)


func _process(delta: float) -> void:
	if not abriendose:
		return
	_t += delta
	var p := progreso(_t, _segundos, _atasco_pausas)
	losa.position.y = lerpf(_y_arranque, _y_hundida, p)
	# Atascos: cuenta los que ya ha alcanzado (su fracción) y da el tirón al pararse.
	while _atascos_dados < _atasco_pausas.size():
		var f: float = _atasco_pausas[_atascos_dados][0]
		if p < f - 0.0005:
			break
		_tiron(_atascos_dados)
		_atascos_dados += 1
	if _temblando(p):
		_t_temblor += delta
		if _t_temblor >= t_entre_temblores:
			_t_temblor = 0.0
			Efectos.sacudir(get_tree(), temblor)
	if _t >= duracion_total(_segundos, _atasco_pausas):
		_fin_apertura()


var _t_temblor := 0.0


func _temblando(p: float) -> bool:
	return p > 0.0 and p < 1.0


func _tiron(indice: int) -> void:
	Sonidos.reproducir(&"puerta_estremece", global_position, 4.0)
	Efectos.sacudir(get_tree(), temblor_atasco * (1.0 + float(indice)))
	_soltar_polvo(24 + 16 * indice)
	atasco.emit(indice)


func _fin_apertura() -> void:
	losa.position.y = _y_hundida
	if _bucle and is_instance_valid(_bucle):
		_bucle.queue_free()
	_bucle = null
	_polvo_continuo.emitting = false
	var polvo := _polvo_continuo
	_polvo_continuo = null
	_terminar()
	var fin := create_tween()
	fin.tween_interval(polvo.lifetime)
	fin.tween_callback(polvo.queue_free)


## Cede `cm` cm en `segundos` s, con polvo del dintel y una sacudida pequeña. Se acumula: el hundimiento parte de donde esté.
func estremecer(cm: float, segundos: float) -> void:
	if esta_abierta or abriendose:
		return
	Sonidos.reproducir(&"puerta_estremece", global_position)
	Efectos.sacudir(get_tree(), 0.15)
	_soltar_polvo(30)
	if _t_estremece:
		_t_estremece.kill()
	_t_estremece = create_tween()
	_t_estremece.tween_property(losa, "position:y", losa.position.y - cm / 100.0, maxf(segundos, 0.01)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_t_estremece.tween_callback(estremecida.emit)


## Abierta de golpe, sin animación (los guiones que no prueban la sala, con la secuencia apagada). Corta una apertura en curso.
func abrir_ya() -> void:
	if esta_abierta:
		return
	if _t_estremece:
		_t_estremece.kill()
	if abriendose:
		if _bucle and is_instance_valid(_bucle):
			_bucle.queue_free()
		_bucle = null
		if _polvo_continuo:
			_polvo_continuo.queue_free()
			_polvo_continuo = null
	losa.position.y = _y_hundida
	_terminar()


func _terminar() -> void:
	abriendose = false
	set_process(false)
	esta_abierta = true
	losa.visible = false
	for c in _colisiones:
		c.set_deferred(&"disabled", true)
	abierta.emit()


## Una bocanada de polvo del dintel (una sola vez), que se borra sola.
func _soltar_polvo(cantidad: int) -> void:
	var p := _polvo()
	p.amount = cantidad
	p.one_shot = true
	p.explosiveness = 0.8
	p.position.y = tam.y if es_grande() else 0.0
	add_child(p)
	p.emitting = true
	var fin := create_tween()
	fin.tween_interval(p.lifetime + 0.2)
	fin.tween_callback(p.queue_free)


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
	p.emission_box_extents = Vector3(tam.z * 0.5, 0.05, tam.x) if es_grande() else Vector3(tam.x, 0.05, tam.z * 0.5)
	p.direction = Vector3.UP
	p.spread = 50.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.1
	p.gravity = Vector3(0, -0.9, 0)
	return p
