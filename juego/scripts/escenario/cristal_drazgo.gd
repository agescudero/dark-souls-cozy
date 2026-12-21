class_name CristalDrazgo
extends StaticBody3D
## Cristal drazgo flotante (tarea fijar-blancos; tutorial 04). Solo lo rompe el fuego del bastón (la bola, por impacto o
## por explosión); la espada rebota. Cumple dos contratos:
##   - «golpeable» (`recibir_golpe`), en la capa Capas.CRISTALES;
##   - «fijable» (ver Fijador): `punto_fijado()`, `se_puede_fijar()`, `alcance_fijado` y el grupo &"fijables".
## El nodo se coloca EN EL SUELO y el modelo flota a `altura_centro` (así `Fijador` mide la distancia en el suelo).
## El modelo es provisional (una bipirámide cobalto con emisión); el definitivo llega con `kit-drazgo-sello`: el resto
## del script solo depende del nodo «Modelo» y del radio de choque.

signal roto  ## una sola vez, al romperse
signal examinado(quien: Node3D)  ## el caballero lo ha examinado (solo si `interactuable`)
signal listo  ## acabó de surgir de la pila y ya se puede golpear, fijar y examinar
signal golpeado_con_acero## la espada (o la onda de la caída) ha rebotado en él

const COBALTO := Color("2A55FF")  ## núcleo
const ARISTA := Color("8FB0FF")  ## aristas y aro
const PULSO_FIJADO := 0.8  ## s: periodo del latido con el cristal fijado
const PULSO_INTENSO := 1.0  ## s: periodo del latido intensificado
const BRILLO_INTENSO := 1.6  ## × el brillo
const DB_FIJADO := 3.0  ## dB que sube el zumbido al fijarlo (y al intensificarlo)
const RADIO_ZUMBIDO := 10.0  ## m a los que se oye
const DIAMETRO_ARO := 0.9  ## m
const GIRO := 20.0  ## °/s
const FLOTACION := 0.03  ## m arriba y abajo
const PERIODO_FLOTACION := 2.4  ## s
const RADIO_CHOQUE := 0.6  ## m (× escala)
const MEDIA_ALTURA := 0.375  ## m: media altura de la pieza `cristal_drazgo` del kit (0,75 m; × escala)
const FORMA_ALTO := 0.6  ## m: media altura de la bipirámide de las esquirlas
const FORMA_ANCHO := 0.36  ## m: medio ancho de la bipirámide de las esquirlas
const ESQUIRLAS := 9
const LUZ_ENERGIA := 1.4

@export var escala := 1.0
@export var altura_centro := 3.6  ## m del suelo al centro del cristal
@export var alcance_fijado := 14.0  ## m a los que se le puede fijar (contrato «fijable»)
@export var interactuable := false  ## con un aviso para examinarlo (lo da un Interactuable hijo)
@export var texto_clave: StringName = &""  ## clave del aviso (si `interactuable`)
@export var periodo_pulso := 2.0  ## s: latido normal
@export var alcance_luz := 5.0  ## m: hasta dónde llega su luz cobalto (4 m en la sala del sello, t4-atmosfera)

## m sobre el suelo a los que Fijador pone la ▼ (opcional del contrato «fijable»).
var altura_marca: float:
	get: return altura_centro + (MEDIA_ALTURA + 0.3) * escala
## Multiplicador del grosor del hilo del sello (lo leerá el hilo cuando exista); 1,5 al intensificar.
var hilo_intensidad := 1.0

var _roto := false
var _fijado := false
var _intenso := false
var _fase := 0.0  ## vueltas del latido
var _t := 0.0
var _modelo: Node3D
var _nucleo: ShaderMaterial
var _luz: OmniLight3D
var _aro: MeshInstance3D
var _zumbido: AudioStreamPlayer3D
var _zumbido_db := 0.0
var _parpadeo := 0.0  ## s que le quedan al parpadeo
var _hundido := 0.0  ## m que el modelo está por debajo de su sitio (al surgir de la pila)
var _t_fuerte := 0.0  ## s que le quedan latiendo fuerte (bloqueo suave de la cámara de la llama)
var lista := true  ## ya se le puede golpear, fijar y examinar (falso mientras surge)
var fijado_alguna_vez := false  ## alguna vez se le ha fijado (la pista de la sala del sello lo mira)
var _interactuable: Interactuable


func _ready() -> void:
	add_to_group(&"fijables")
	collision_layer = Capas.CRISTALES
	collision_mask = 0
	var col := CollisionShape3D.new()
	var radio := snappedf(RADIO_CHOQUE * escala, 0.001)
	col.shape = Recursos.obtener("esfera_cristal_%.3f" % radio, func() -> Shape3D:
		var s := SphereShape3D.new()
		s.radius = radio
		return s)
	col.position.y = altura_centro
	add_child(col)
	_construir()
	if interactuable:
		var i := Interactuable.new()
		i.texto_clave = texto_clave
		i.altura_aviso = altura_centro + MEDIA_ALTURA * escala + 0.3
		i.activo = lista
		_interactuable = i
		i.interactuado.connect(func(quien: Node3D) -> void: examinado.emit(quien))
		add_child(i)
	_zumbido = Sonidos.reproducir_bucle(&"cristal_zumbido", self, 0.0, RADIO_ZUMBIDO)
	if _zumbido:
		_zumbido.position.y = altura_centro
	_fase = randf()  # que dos cristales no latan a la vez


func _construir() -> void:
	_modelo = Node3D.new()
	_modelo.name = "Modelo"
	_modelo.position.y = altura_centro
	_modelo.scale = Vector3.ONE * escala
	add_child(_modelo)
	var pieza := KitDrazgo.crear(&"cristal_drazgo")  # la pieza del kit (kit-drazgo-sello): núcleo y aristas, sin choque
	pieza.name = "Cristal"
	_modelo.add_child(pieza)
	for n: Node in pieza.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.material_override == KitDrazgo.material("drazgo_cristal_nucleo"):
			if _nucleo == null:
				_nucleo = (mi.material_override as ShaderMaterial).duplicate() as ShaderMaterial  # propio de cada cristal: su emisión late
			mi.material_override = _nucleo
	_luz = OmniLight3D.new()
	_luz.light_color = COBALTO
	_luz.light_energy = LUZ_ENERGIA
	_luz.omni_range = alcance_luz
	_luz.shadow_enabled = false
	_luz.position.y = altura_centro
	add_child(_luz)
	_aro = MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = DIAMETRO_ARO * 0.5 - 0.03
	toro.outer_radius = DIAMETRO_ARO * 0.5
	toro.rings = 24
	toro.ring_segments = 6
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = ARISTA
	toro.material = m
	_aro.mesh = toro
	_aro.position.y = altura_centro
	_aro.visible = false
	add_child(_aro)


## Bipirámide de 8 caras (sin sombreado suave: facetada), de alto FORMA_ALTO × k y ancho FORMA_ANCHO × k (las esquirlas).
func _bipiramide(clave: StringName, k: float, color: Color, alfa: float, con_emision: bool) -> ArrayMesh:
	return Recursos.obtener(clave, func() -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var a := FORMA_ALTO * k
		var w := FORMA_ANCHO * k
		var anillo: Array[Vector3] = []
		for i in 4:
			var ang := TAU * i / 4.0 + PI / 4.0
			anillo.append(Vector3(cos(ang) * w, 0.0, sin(ang) * w))
		var punta := Vector3(0, a, 0)
		var base := Vector3(0, -a, 0)
		for i in 4:
			var p := anillo[i]
			var q := anillo[(i + 1) % 4]
			st.add_vertex(punta)
			st.add_vertex(q)
			st.add_vertex(p)
			st.add_vertex(base)
			st.add_vertex(p)
			st.add_vertex(q)
		st.generate_normals()
		var malla := st.commit()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color, alfa)
		if alfa < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if con_emision:
			mat.emission_enabled = true
			mat.emission = color
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		malla.surface_set_material(0, mat)
		return malla)


# --- Contrato «fijable» (ver Fijador) -----------------------------------------------------

func punto_fijado() -> Vector3:
	return global_position + Vector3.UP * altura_centro


func se_puede_fijar() -> bool:
	return not _roto and lista


## Fijarlo (o soltarlo): late más rápido, aro cobalto y el zumbido sube 3 dB.
func marcar_fijado(fijado: bool) -> void:
	if fijado and not _roto:
		fijado_alguna_vez = true
	_fijado = fijado and not _roto
	_aro.visible = _fijado
	_actualizar_zumbido()


## Lo que le falta por romperse el otro cristal del sello: brilla ×1,6, late cada 1 s, zumba 3 dB más y su hilo engorda.
func intensificar() -> void:
	_intenso = true
	hilo_intensidad = 1.5
	_actualizar_zumbido()


## Surge de la pila: sube desde dentro (`hundimiento` m por debajo de su sitio) y crece de ×0,2 a su escala en `segundos`.
## Hasta que acaba, no es golpeable, fijable ni examinable (`lista`). Emite `listo` al terminar.
func surgir(segundos: float, hundimiento: float) -> void:
	lista = false
	if _interactuable:
		_interactuable.activo = false
	_hundido = hundimiento
	_modelo.scale = Vector3.ONE * escala * 0.2
	var t := create_tween().set_parallel()
	t.tween_property(self, "_hundido", 0.0, segundos).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property(_modelo, "scale", Vector3.ONE * escala, segundos).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await t.finished
	if is_instance_valid(self) and not _roto:
		lista = true
		if _interactuable:
			_interactuable.activo = true
		listo.emit()


## Late `veces` latidos con el doble de brillo y el zumbido 3 dB más alto (el bloqueo suave con el cristal pendiente).
func latir_fuerte(veces: int) -> void:
	_t_fuerte = veces * periodo_actual()
	_actualizar_zumbido()


func late_fuerte() -> bool:
	return _t_fuerte > 0.0


## Un destello corto de la luz, sin más: una explosión cerca que no lo alcanza.
func parpadear() -> void:
	if not _roto:
		_parpadeo = 0.3


## Una bola de fuego ha estallado a lo lejos (no lo ha alcanzado): parpadea.
func eco_explosion() -> void:
	parpadear()


## Periodo del latido ahora, en segundos (lo leen las pruebas).
func periodo_actual() -> float:
	if _fijado:
		return PULSO_FIJADO
	return PULSO_INTENSO if _intenso else periodo_pulso


## Brillo base ahora (sin el latido), × el normal.
func brillo_base() -> float:
	return (BRILLO_INTENSO if _intenso else 1.0) * (2.0 if _t_fuerte > 0.0 else 1.0)


## dB que lleva el zumbido sobre su volumen base.
func zumbido_db() -> float:
	return _zumbido_db


func aro_visible() -> bool:
	return _aro.visible


## ¿Está parpadeando (una explosión cerca que no lo ha alcanzado, o el rebote del acero)?
func parpadeando() -> bool:
	return _parpadeo > 0.0


func esta_roto() -> bool:
	return _roto


func _actualizar_zumbido() -> void:
	_zumbido_db = (DB_FIJADO if _fijado else 0.0) + (DB_FIJADO if _intenso else 0.0) + (DB_FIJADO if _t_fuerte > 0.0 else 0.0)
	if _zumbido:
		_zumbido.volume_db = Sonidos.EVENTOS[&"cristal_zumbido"][1] + _zumbido_db


func _process(delta: float) -> void:
	if _roto:
		return
	_t += delta
	_fase += delta / periodo_actual()
	_modelo.rotation_degrees.y += GIRO * delta
	var flota := sin(TAU * _t / PERIODO_FLOTACION) * FLOTACION
	_modelo.position.y = altura_centro + flota - _hundido
	var latido := 1.0 + 0.3 * sin(TAU * _fase)
	var brillo := brillo_base() * latido
	_nucleo.set_shader_parameter(&"emision", Color(COBALTO.r, COBALTO.g, COBALTO.b) * (1.0 * brillo))
	_parpadeo = maxf(_parpadeo - delta, 0.0)
	if _t_fuerte > 0.0:
		_t_fuerte = maxf(_t_fuerte - delta, 0.0)
		if _t_fuerte == 0.0:
			_actualizar_zumbido()
	_luz.light_energy = LUZ_ENERGIA * brillo + _parpadeo * 12.0
	if _aro.visible:
		var cam := get_viewport().get_camera_3d()
		_aro.position.y = altura_centro + flota
		if cam:
			var hacia := (cam.global_position - _aro.global_position).normalized()
			_aro.global_basis = Basis(Quaternion(Vector3.UP, hacia))
		_aro.scale = Vector3.ONE * (1.0 + 0.06 * sin(TAU * _fase))


# --- Contrato «golpeable» (ver Golpe) -----------------------------------------------------

## La bola del bastón (propia o devuelta) lo rompe; todo lo demás rebota con chispas cobalto.
func recibir_golpe(golpe: Golpe) -> StringName:
	if _roto or not lista:
		return Golpe.ESQUIVADO
	if golpe.tipo == Golpe.TIPO_BOLA or golpe.tipo == Golpe.TIPO_BOLA_DEVUELTA:
		romper()
		return Golpe.HERIDO
	Efectos.chispas_cobalto(get_parent(), punto_fijado() + (golpe.origen - punto_fijado()).normalized() * 0.4 * escala)
	Sonidos.reproducir(&"bloqueo_espada", punto_fijado(), -2.0)
	_parpadeo = 0.15
	golpeado_con_acero.emit()
	return Golpe.BLOQUEADO


## Estalla: fogonazo, pausa de golpe, esquirlas que se deshacen. Se borra solo (las esquirlas son del padre).
func romper() -> void:
	if _roto:
		return
	_roto = true
	if _fijado:
		_fijado = false
	remove_from_group(&"fijables")
	var mundo := get_parent()
	var centro := punto_fijado()
	_fogonazo(mundo, centro)
	_esquirlas(mundo, centro)
	Sonidos.reproducir(&"cristal_rompe", centro)
	Efectos.parada(get_tree(), 0.1)  # sin temblor de cámara: el estallido es suave (t3-cristal-pila)
	roto.emit()
	queue_free()


func _fogonazo(mundo: Node, centro: Vector3) -> void:
	var raiz := Node3D.new()
	mundo.add_child(raiz)
	raiz.global_position = centro
	var luz := OmniLight3D.new()
	luz.light_color = COBALTO
	luz.light_energy = 6.0 * escala
	luz.omni_range = 6.0
	raiz.add_child(luz)
	var bola := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 12
	esfera.rings = 6
	bola.mesh = esfera
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(ARISTA, 0.8)
	bola.material_override = mat
	bola.scale = Vector3.ONE * 0.2 * escala
	raiz.add_child(bola)
	var t := raiz.create_tween().set_parallel(true)
	t.tween_property(bola, "scale", Vector3.ONE * 1.2 * escala, 0.25).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.25)
	t.tween_property(luz, "light_energy", 0.0, 0.4)
	t.chain().tween_callback(raiz.queue_free)


func _esquirlas(mundo: Node, centro: Vector3) -> void:
	var malla := _bipiramide(&"cristal_malla_fuera", 1.0, ARISTA, 0.55, false)
	var forma: Shape3D = Recursos.obtener(&"esquirla_cristal_forma", func() -> Shape3D:
		var b := BoxShape3D.new()
		b.size = Vector3.ONE * 0.1
		return b)
	for i in ESQUIRLAS:
		var e := RigidBody3D.new()
		e.collision_layer = Capas.ESCOMBROS
		e.collision_mask = Capas.ANDAR  # solo chocan con el escenario
		e.mass = 0.1
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		mi.scale = Vector3(0.22, 0.22, 0.22) * escala
		e.add_child(mi)
		var col := CollisionShape3D.new()
		col.shape = forma
		e.add_child(col)
		mundo.add_child(e)
		var alrededor := Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized()
		e.global_position = centro + alrededor * 0.15 * escala
		e.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
		e.linear_velocity = alrededor * randf_range(1.5, 3.0) + Vector3.UP * 1.5
		e.angular_velocity = Vector3(randf_range(-10, 10), randf_range(-10, 10), randf_range(-10, 10))
		var t := e.create_tween()
		t.tween_interval(randf_range(0.5, 0.9))
		t.tween_property(mi, "scale", Vector3.ONE * 0.01, 0.4)
		t.tween_callback(e.queue_free)
