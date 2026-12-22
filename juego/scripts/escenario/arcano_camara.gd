class_name ArcanoCamara
extends Node3D
## La vista arcana de la cámara de la llama (tutorial 04 ④ y ⑤; tarea vista-arcana). Hijo de `Tramo3`, en sus coordenadas
## locales. Monta dos `ConjuntoArcano` con los datos de `MapaCamara.ARCANO_*`:
## - `pretil`  (`SIN_TUNICA`): el tramo del pretil este de (28,5, 16,75) a (28,5, 19,25). Con la túnica se esfuma y deja de chocar.
## - `puente`  (`CON_TUNICA`): el puente de (28, 18) a (33,5, 18) y el oratorio octogonal, flotando a +10, una ruina
##   espectral (`RuinaArcana`): losas, pretiles mellados y pilares rotos; límites invisibles de 3 m, el altar, la llamita
##   (37, 18), las nueve vasijas con oro, su luz, sus volutas y la niebla a ras de suelo.
## - el `tapon`: la pared invisible que cierra el paso del borde de la cámara (el terreno no levanta la suya ahí:
##   `TramoCamara.paso_limites`) mientras el puente no existe. Se apaga con la colisión del puente.
## `activar()` enciende la vista (el zumbido empieza): la derrota del mago en su fotograma 84, o desde el principio al recargar
## con el jefe vencido. La primera revelación lleva la cámara un poco hacia el oratorio, sin quitar el control.

const LLAMA := preload("res://escenas/llama_esperanza.tscn")
const PIEDRA_KIT := "drazgo_verde"
const COLOR_TURQUESA := Color("5FE3D0")
const COLOR_VIOLETA := Color("8E6FE0")
const BORDE_PRETIL := 0.4  ## m: medio grosor del pretil (su huella llega a 28,1–28,9)

@export var deriva_peso := 0.35  ## cuánto se deja llevar la cámara hacia ARCANO_DERIVA (0 = nada, 1 = del todo)
@export var deriva_ida := 0.8  ## s hasta el encuadre
@export var deriva_total := 2.5  ## s con peso (desde que empieza)
@export var deriva_vuelta := 1.0  ## s de vuelta al caballero
@export var luz_oratorio := 6.0  ## m de alcance de la luz turquesa del oratorio

var pretil: ConjuntoArcano
var puente: ConjuntoArcano
var tapon: StaticBody3D
var vasijas: Array[Destructible] = []
var llamita: LlamaEsperanza
var altar: MeshInstance3D
var luz: OmniLight3D
var derivas := 0  ## cuántas veces se ha llevado la cámara (los guiones lo cuentan)

var _camara: CamaraIso


func _ready() -> void:
	name = "ArcanoCamara"
	_montar_pretil()
	_montar_puente()
	_montar_tapon()
	puente.revelado_por_primera_vez.connect(_derivar_camara)
	puente.colision_cambiada.connect(func(activa: bool) -> void: _tapon_activo(not activa))
	_tapon_activo(not puente.con_colision)
	if EstadoJuego.mago_negro_vencido:
		activar()  # recarga con el jefe vencido: la vista ya está activa


## Enciende la vista arcana: suena el zumbido y lo `CON_TUNICA` empieza a existir cuando la túnica esté puesta.
func activar() -> void:
	pretil.activo = true
	puente.activo = true


func esta_activo() -> bool:
	return puente.activo


# --- Montaje -------------------------------------------------------------------------------------

func _montar_pretil() -> void:
	pretil = ConjuntoArcano.new()
	pretil.name = "PretilArcano"
	pretil.modo = ConjuntoArcano.Modo.SIN_TUNICA
	var a := MapaCamara.ARCANO_PRETIL[0]
	var b := MapaCamara.ARCANO_PRETIL[1]
	var y := MapaCamara.ARCANO_ALTURA
	pretil.y_suelo = y
	pretil.origen_barrido = Vector3(a.x, y, (a.y + b.y) * 0.5)
	pretil.alcance_barrido = 1.8
	pretil.huellas = [PackedVector2Array([Vector2(a.x - BORDE_PRETIL, a.y), Vector2(a.x + BORDE_PRETIL, a.y),
			Vector2(b.x + BORDE_PRETIL, b.y), Vector2(b.x - BORDE_PRETIL, b.y)])]
	var tam := Vector3(MapaCamara.ARCANO_PRETIL_GROSOR, MapaCamara.ALTO_PRETIL, a.distance_to(b))
	var centro := Vector3(a.x, y + tam.y * 0.5, (a.y + b.y) * 0.5)
	var malla := MeshInstance3D.new()
	malla.name = "Malla"
	malla.mesh = _caja(tam)
	malla.material_override = KitDrazgo.material(PIEDRA_KIT)
	malla.position = centro
	pretil.contenido.add_child(malla)
	pretil.contenido.add_child(_cuerpo("Choque", Capas.ESCENARIO, tam, centro))
	add_child(pretil)


func _montar_puente() -> void:
	puente = ConjuntoArcano.new()
	puente.name = "PuenteArcano"
	puente.modo = ConjuntoArcano.Modo.CON_TUNICA
	var y := MapaCamara.ARCANO_ALTURA
	puente.y_suelo = y
	puente.huellas = MapaCamara.huellas_arcanas()
	puente.origen_barrido = Vector3(MapaCamara.ARCANO_PRETIL[0].x, y, 18.0)
	puente.alcance_barrido = 13.0
	puente.punto_zumbido = Vector3(MapaCamara.ARCANO_ZUMBIDO.x, y + 1.0, MapaCamara.ARCANO_ZUMBIDO.y)
	var c := puente.contenido
	_suelo_puente(c)
	_suelo_oratorio(c)
	_bordes_oratorio(c)
	_pilares(c)
	_limites(c)
	_altar_y_llamita(c)
	_vasijas(c)
	_luz_y_motas(c)
	add_child(puente)


func _suelo_puente(c: Node3D) -> void:
	var a := MapaCamara.ARCANO_PUENTE[0]
	var b := MapaCamara.ARCANO_PUENTE[1]
	var m := MapaCamara.ARCANO_ANCHO_PUENTE * 0.5
	var tam := Vector3(a.distance_to(b), MapaCamara.ARCANO_GRUESO, MapaCamara.ARCANO_ANCHO_PUENTE)
	var centro := Vector3((a.x + b.x) * 0.5, MapaCamara.ARCANO_ALTURA - tam.y * 0.5, a.y)
	var poli := PackedVector2Array([Vector2(a.x, a.y - m), Vector2(b.x, b.y - m), Vector2(b.x, b.y + m), Vector2(a.x, a.y + m)])
	_losa(c, "SueloPuente", poli, PackedInt32Array([1, 3]), 1)  # los dos extremos enlazan con la cámara y el oratorio
	c.add_child(_cuerpo("SueloPuenteChoque", Capas.ESCENARIO, tam, centro))


func _losa(c: Node3D, nombre: String, poli: PackedVector2Array, abiertas: PackedInt32Array, semilla: int) -> void:
	var malla := MeshInstance3D.new()
	malla.name = nombre
	malla.mesh = Recursos.obtener(StringName("arcano_losa_%d" % semilla),
			func() -> ArrayMesh: return RuinaArcana.losa(poli, abiertas, MapaCamara.ARCANO_ALTURA, semilla)) as ArrayMesh
	puente.vestir(malla, true)
	c.add_child(malla)


func _suelo_oratorio(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	var poli := MapaCamara.ARCANO_ORATORIO
	# Para el dibujo, la boca del puente es una arista aparte (sin reborde ni jirones).
	var contorno := PackedVector2Array()
	var abiertas := PackedInt32Array()
	for i in poli.size():
		var p := poli[i]
		var q := poli[(i + 1) % poli.size()]
		contorno.append(p)
		if _sin_boca(p, q).size() == 2:
			var m := MapaCamara.ARCANO_ANCHO_PUENTE * 0.5 * signf(q.y - p.y)
			var z := MapaCamara.ARCANO_PUENTE[1].y
			contorno.append(Vector2(p.x, z - m))
			abiertas.append(contorno.size() - 1)
			contorno.append(Vector2(p.x, z + m))
	_losa(c, "SueloOratorio", contorno, abiertas, 2)
	var puntos := PackedVector3Array()
	for p in poli:
		puntos.append(Vector3(p.x, y - MapaCamara.ARCANO_GRUESO, p.y))
		puntos.append(Vector3(p.x, y, p.y))
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "SueloOratorioChoque"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	c.add_child(cuerpo)


## Pretiles mellados (0,6 m como mucho) en todo el borde del oratorio salvo la boca del puente.
func _bordes_oratorio(c: Node3D) -> void:
	var poli := MapaCamara.ARCANO_ORATORIO
	for i in poli.size():
		for tramo: Array in _sin_boca(poli[i], poli[(i + 1) % poli.size()]):
			var a: Vector2 = tramo[0]
			var b: Vector2 = tramo[1]
			_borde(c, "Pretil%d" % i, a, b, MapaCamara.ARCANO_PRETIL_ORATORIO, 0.25, true)


func _pilares(c: Node3D) -> void:
	for n in MapaCamara.ARCANO_PILARES.size():
		var p: Vector2 = MapaCamara.ARCANO_PILARES[n][0]
		var alto: float = MapaCamara.ARCANO_PILARES[n][1]
		var tam := Vector3(0.35, alto, 0.35)
		var malla := Recursos.obtener(StringName("arcano_pilar_%d" % n),
				func() -> ArrayMesh: return RuinaArcana.pilar(alto, n)) as ArrayMesh
		_pieza(c, "Pilar%d" % n, malla, tam, Vector3(p.x, MapaCamara.ARCANO_ALTURA + alto * 0.5, p.y))


## Las paredes invisibles de 3 m (capa LIMITES: paran a quien anda, no a las flechas): el borde del oratorio salvo la boca
## del puente, y los dos lados del puente. También son arcanas: sin túnica no existen.
func _limites(c: Node3D) -> void:
	var poli := MapaCamara.ARCANO_ORATORIO
	for i in poli.size():
		for tramo: Array in _sin_boca(poli[i], poli[(i + 1) % poli.size()]):
			_borde(c, "Limite%d" % i, tramo[0] as Vector2, tramo[1] as Vector2, MapaCamara.ARCANO_ALTO_LIMITE, 0.2, false)
	var a := MapaCamara.ARCANO_PUENTE[0]
	var b := MapaCamara.ARCANO_PUENTE[1]
	var m := MapaCamara.ARCANO_ANCHO_PUENTE * 0.5 + 0.1
	_borde(c, "LimitePuenteN", Vector2(a.x - 0.2, a.y - m), Vector2(b.x, b.y - m), MapaCamara.ARCANO_ALTO_LIMITE, 0.2, false)
	_borde(c, "LimitePuenteS", Vector2(a.x - 0.2, a.y + m), Vector2(b.x, b.y + m), MapaCamara.ARCANO_ALTO_LIMITE, 0.2, false)


func _altar_y_llamita(c: Node3D) -> void:
	var p := MapaCamara.ARCANO_ALTAR
	var y := MapaCamara.ARCANO_ALTURA
	var tam := Vector3(0.9, MapaCamara.ARCANO_ALTO_ALTAR, 0.9)
	var malla := Recursos.obtener(&"arcano_altar",
			func() -> ArrayMesh: return RuinaArcana.altar(tam.x, tam.y)) as ArrayMesh
	altar = _pieza(c, "Altar", malla, tam, Vector3(p.x, y + tam.y * 0.5, p.y))
	llamita = LLAMA.instantiate() as LlamaEsperanza
	llamita.name = "LlamitaOratorio"
	llamita.valor = 1
	llamita.position = Vector3(MapaCamara.ARCANO_LLAMITA.x, y + tam.y, MapaCamara.ARCANO_LLAMITA.y)
	c.add_child(llamita)


func _vasijas(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	for n in MapaCamara.ARCANO_VASIJAS.size():
		var v := Destructible.new()
		v.name = "Vasija%d" % (n + 1)
		v.tipo = Destructible.Tipo.VASIJA
		v.oro = MapaCamara.ARCANO_ORO[n]
		v.position = Vector3(MapaCamara.ARCANO_VASIJAS[n].x, y, MapaCamara.ARCANO_VASIJAS[n].y)
		c.add_child(v)
		vasijas.append(v)


## El brillo turquesa suave del oratorio (una luz de `luz_oratorio` m, baja), unas volutas que suben y la niebla a ras de
## suelo, casi quieta, sobre el oratorio y el puente.
func _luz_y_motas(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	var centro := Vector3(MapaCamara.ARCANO_ALTAR.x, y + 1.2, MapaCamara.ARCANO_ALTAR.y)
	luz = OmniLight3D.new()
	luz.name = "LuzOratorio"
	luz.light_color = COLOR_TURQUESA.lerp(COLOR_VIOLETA, 0.3)
	luz.light_energy = 0.8
	luz.omni_range = luz_oratorio
	luz.shadow_enabled = false
	luz.position = centro
	c.add_child(luz)

	var voluta := QuadMesh.new()
	voluta.size = Vector2(0.16, 0.16)
	voluta.material = _material_voluta(true)
	var motas := _particulas("Motas", voluta, 26, 4.5, Vector3(2.6, 0.2, 2.6), 0.7)
	motas.direction = Vector3.UP
	motas.spread = 35.0
	motas.initial_velocity_min = 0.08
	motas.initial_velocity_max = 0.28
	motas.position = Vector3(centro.x, y + 0.4, centro.z)
	c.add_child(motas)

	var jiron := PlaneMesh.new()
	jiron.size = Vector2(1.5, 1.5)
	jiron.material = _material_voluta(false)
	var a := MapaCamara.ARCANO_PUENTE[0]
	var b := MapaCamara.ARCANO_PUENTE[1]
	var zonas := [["NieblaOratorio", Vector3(centro.x, y + 0.08, centro.z), Vector3(2.8, 0.03, 2.8), 16],
			["NieblaPuente", Vector3((a.x + b.x) * 0.5, y + 0.08, a.y), Vector3((b.x - a.x) * 0.45, 0.03, 0.8), 8]]
	for z: Array in zonas:
		var niebla := _particulas(z[0], jiron, z[3], 7.0, z[2], 0.2)
		niebla.direction = Vector3(1.0, 0.0, 0.4)
		niebla.spread = 20.0
		niebla.flatness = 1.0
		niebla.initial_velocity_min = 0.04
		niebla.initial_velocity_max = 0.12
		niebla.position = z[1]
		c.add_child(niebla)


## Partículas que aparecen y se van poco a poco, turquesa unas y violeta otras, repartidas en una caja.
func _particulas(nombre: String, malla: Mesh, cuantas: int, vida: float, caja: Vector3, opacidad: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = nombre
	p.mesh = malla
	p.amount = cuantas
	p.lifetime = vida
	p.preprocess = vida
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = caja
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var vida_alfa := Gradient.new()
	vida_alfa.offsets = PackedFloat32Array([0.0, 0.35, 0.65, 1.0])
	vida_alfa.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, opacidad), Color(1, 1, 1, opacidad), Color(1, 1, 1, 0)])
	p.color_ramp = vida_alfa
	var tonos := Gradient.new()
	tonos.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	tonos.colors = PackedColorArray([COLOR_TURQUESA, COLOR_TURQUESA.lerp(COLOR_VIOLETA, 0.4), COLOR_VIOLETA])
	p.color_initial_ramp = tonos
	return p


## Una mancha redonda y difusa (mira a la cámara o queda tumbada), teñida por el color de la partícula.
func _material_voluta(de_cara: bool) -> StandardMaterial3D:
	var degradado := Gradient.new()
	degradado.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	degradado.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var mancha := GradientTexture2D.new()
	mancha.gradient = degradado
	mancha.fill = GradientTexture2D.FILL_RADIAL
	mancha.fill_from = Vector2(0.5, 0.5)
	mancha.fill_to = Vector2(1.0, 0.5)
	mancha.width = 64
	mancha.height = 64
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = mancha
	if de_cara:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.billboard_keep_scale = true
	return mat


## El tapón: pared invisible de 3 m en el borde de la cámara, en el paso que el terreno deja abierto. Existe mientras no
## exista el puente. Está fuera del grosor del pretil (x < 28,1) y del suelo del puente: nadie queda dentro.
func _montar_tapon() -> void:
	var x := _borde_x()
	var a := MapaCamara.ARCANO_PUENTE[0].y - MapaCamara.ARCANO_ANCHO_PUENTE * 0.5 - 0.35
	var b := MapaCamara.ARCANO_PUENTE[0].y + MapaCamara.ARCANO_ANCHO_PUENTE * 0.5 + 0.35
	var y := MapaCamara.ARCANO_ALTURA
	var tam := Vector3(0.3, MapaCamara.ARCANO_ALTO_LIMITE + 1.0, b - a)
	tapon = _cuerpo("TaponPaso", Capas.LIMITES, tam, Vector3(x + 0.05, y + tam.y * 0.5 - 1.0, (a + b) * 0.5))
	add_child(tapon)


## Dónde corta el borde de lo pisable a lo largo de z = 18 (donde el terreno tendría su pared invisible).
func _borde_x() -> float:
	var p := MapaCamara.ARCANO_PUENTE[0]
	var x := 26.0
	while x < 30.0 and MapaCamara.transitable(Vector2(x, p.y)) >= 0.0:
		x += 0.05
	return x


func _tapon_activo(si: bool) -> void:
	tapon.process_mode = Node.PROCESS_MODE_INHERIT if si else Node.PROCESS_MODE_DISABLED


# --- Cámara ---------------------------------------------------------------------------------------

## La primera revelación: la cámara se deja llevar hacia el oratorio (peso 0,35), sin quitar el control.
func _derivar_camara() -> void:
	if _camara == null:
		_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	if _camara == null:
		return
	derivas += 1
	var d := MapaCamara.ARCANO_DERIVA
	_camara.enfocar(to_global(Vector3(d.x, MapaCamara.ARCANO_ALTURA, d.y)), deriva_ida, deriva_peso)
	await esperar(deriva_total)
	if is_instance_valid(_camara) and derivas > 0:
		_camara.volver_al_jugador(deriva_vuelta)


# --- Utilidades -----------------------------------------------------------------------------------

## Los tramos rectos de «a» a «b» que quedan fuera de la boca del puente (la arista oeste del oratorio, x = 33,5).
func _sin_boca(a: Vector2, b: Vector2) -> Array:
	var m := MapaCamara.ARCANO_ANCHO_PUENTE * 0.5
	var boca_a := MapaCamara.ARCANO_PUENTE[1].y - m
	var boca_b := MapaCamara.ARCANO_PUENTE[1].y + m
	if not (is_equal_approx(a.x, MapaCamara.ARCANO_PUENTE[1].x) and is_equal_approx(b.x, a.x)):
		return [[a, b]]
	var lo := minf(a.y, b.y)
	var hi := maxf(a.y, b.y)
	var trozos: Array = []
	if lo < boca_a:
		trozos.append([Vector2(a.x, lo), Vector2(a.x, boca_a)])
	if hi > boca_b:
		trozos.append([Vector2(a.x, boca_b), Vector2(a.x, hi)])
	return trozos


## Una pieza recta de borde (pretil con malla o pared invisible) de «a» a «b», de `alto` m sobre el suelo del conjunto.
func _borde(c: Node3D, nombre: String, a: Vector2, b: Vector2, alto: float, grosor: float, con_malla: bool) -> void:
	var largo := a.distance_to(b)
	if largo < 0.01:
		return
	var centro := (a + b) * 0.5
	var tam := Vector3(largo, alto, grosor)
	var t := Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3(centro.x, MapaCamara.ARCANO_ALTURA + alto * 0.5, centro.y))
	var n := "%s_%d" % [nombre, c.get_child_count()]
	if con_malla:
		var mi := MeshInstance3D.new()
		mi.name = n + "Malla"
		var semilla := c.get_child_count()
		mi.mesh = Recursos.obtener(StringName("arcano_muro_%d_%d" % [roundi(largo * 100), semilla]),
				func() -> ArrayMesh: return RuinaArcana.muro(largo, alto, grosor, semilla)) as ArrayMesh
		mi.transform = t
		puente.vestir(mi)
		c.add_child(mi)
		var cuerpo := _cuerpo(n, Capas.ESCENARIO, tam, Vector3.ZERO)
		cuerpo.transform = t
		c.add_child(cuerpo)
	else:
		var cuerpo := _cuerpo(n, Capas.LIMITES, tam, Vector3.ZERO)
		cuerpo.transform = t
		c.add_child(cuerpo)


## Malla arcana con su choque de caja. Devuelve la malla.
func _pieza(c: Node3D, nombre: String, malla: Mesh, tam: Vector3, centro: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.position = centro
	puente.vestir(mi)
	c.add_child(mi)
	c.add_child(_cuerpo(nombre + "Choque", Capas.ESCENARIO, tam, centro))
	return mi


func _cuerpo(nombre: String, capa: int, tam: Vector3, centro: Vector3) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = capa
	cuerpo.collision_mask = 0
	cuerpo.position = centro
	var col := CollisionShape3D.new()
	col.shape = Recursos.obtener(StringName("arcano_caja_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxShape3D:
				var f := BoxShape3D.new()
				f.size = tam
				return f) as BoxShape3D
	cuerpo.add_child(col)
	return cuerpo


func _caja(tam: Vector3) -> BoxMesh:
	return Recursos.obtener(StringName("arcano_malla_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxMesh:
				var m := BoxMesh.new()
				m.size = tam
				return m) as BoxMesh


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
