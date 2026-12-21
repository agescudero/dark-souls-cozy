class_name ArcanoCamara
extends Node3D
## La vista arcana de la cámara de la llama (tutorial 04 ④ y ⑤; tarea vista-arcana). Hijo de `Tramo3`, en sus coordenadas
## locales. Monta dos `ConjuntoArcano` con los datos de `MapaCamara.ARCANO_*`:
## - `pretil`  (`SIN_TUNICA`): el tramo del pretil este de (28,5, 16,75) a (28,5, 19,25). Con la túnica se esfuma y deja de chocar.
## - `puente`  (`CON_TUNICA`): el puente de (28, 18) a (33,5, 18) y el oratorio octogonal, flotando a +10, con pretiles, arcos
##   rotos, límites invisibles de 3 m, el altar, la llamita (37, 18), las nueve vasijas con oro, su luz y sus motas.
## - el `tapon`: la pared invisible que cierra el paso del borde de la cámara (el terreno no levanta la suya ahí:
##   `TramoCamara.paso_limites`) mientras el puente no existe. Se apaga con la colisión del puente.
## `activar()` enciende la vista (el zumbido empieza): la derrota del mago en su fotograma 84, o desde el principio al recargar
## con el jefe vencido. La primera revelación lleva la cámara un poco hacia el oratorio, sin quitar el control.

const LLAMA := preload("res://escenas/llama_esperanza.tscn")
const PIEDRA_KIT := "drazgo_verde"
const COLOR_TURQUESA := Color("5FE3D0")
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
	var tam := Vector3(a.distance_to(b), MapaCamara.ARCANO_GRUESO, MapaCamara.ARCANO_ANCHO_PUENTE)
	var centro := Vector3((a.x + b.x) * 0.5, MapaCamara.ARCANO_ALTURA - tam.y * 0.5, a.y)
	_pieza(c, "SueloPuente", tam, centro, Capas.ESCENARIO, true)


func _suelo_oratorio(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	var poli := MapaCamara.ARCANO_ORATORIO
	var malla := MeshInstance3D.new()
	malla.name = "SueloOratorio"
	malla.mesh = _prisma(poli, y - MapaCamara.ARCANO_GRUESO, y)
	puente.vestir(malla, true)
	c.add_child(malla)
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


## Pretiles de 0,6 m en todo el borde del oratorio salvo la boca del puente.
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
		_pieza(c, "Pilar%d" % n, tam, Vector3(p.x, MapaCamara.ARCANO_ALTURA + alto * 0.5, p.y), Capas.ESCENARIO, true)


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
	altar = _pieza(c, "Altar", tam, Vector3(p.x, y + tam.y * 0.5, p.y), Capas.ESCENARIO, true)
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


## El brillo turquesa suave del oratorio (una luz de `luz_oratorio` m, baja) y unas motas que suben.
func _luz_y_motas(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	var centro := Vector3(MapaCamara.ARCANO_ALTAR.x, y + 1.2, MapaCamara.ARCANO_ALTAR.y)
	luz = OmniLight3D.new()
	luz.name = "LuzOratorio"
	luz.light_color = COLOR_TURQUESA
	luz.light_energy = 0.8
	luz.omni_range = luz_oratorio
	luz.shadow_enabled = false
	luz.position = centro
	c.add_child(luz)
	var motas := CPUParticles3D.new()
	motas.name = "Motas"
	motas.amount = 18
	motas.lifetime = 3.0
	motas.preprocess = 3.0
	motas.local_coords = false
	motas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motas.emission_sphere_radius = 2.6
	motas.direction = Vector3.UP
	motas.spread = 10.0
	motas.gravity = Vector3.ZERO
	motas.initial_velocity_min = 0.25
	motas.initial_velocity_max = 0.5
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(COLOR_TURQUESA, 0.7)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var esfera := SphereMesh.new()
	esfera.radius = 0.04
	esfera.height = 0.08
	esfera.radial_segments = 6
	esfera.rings = 3
	esfera.material = mat
	motas.mesh = esfera
	motas.position = Vector3(centro.x, y + 0.2, centro.z)
	c.add_child(motas)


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
		mi.mesh = _caja(tam)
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


## Caja con malla arcana y choque. Devuelve la malla.
func _pieza(c: Node3D, nombre: String, tam: Vector3, centro: Vector3, capa: int, vestir: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = _caja(tam)
	mi.position = centro
	if vestir:
		puente.vestir(mi, nombre.begins_with("Suelo"))
	c.add_child(mi)
	c.add_child(_cuerpo(nombre + "Choque", capa, tam, centro))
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


## Un prisma recto de la base poligonal `poli` (XZ) entre las alturas `y0` e `y1`.
func _prisma(poli: PackedVector2Array, y0: float, y1: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := Geometry2D.triangulate_polygon(poli)
	for i in range(0, tri.size(), 3):
		for k: int in [0, 2, 1]:  # cara de arriba, mirando a +Y
			var p := poli[tri[i + k]]
			st.add_vertex(Vector3(p.x, y1, p.y))
	for i in range(0, tri.size(), 3):
		for k: int in [0, 1, 2]:  # cara de abajo
			var p := poli[tri[i + k]]
			st.add_vertex(Vector3(p.x, y0, p.y))
	for i in poli.size():
		var a := poli[i]
		var b := poli[(i + 1) % poli.size()]
		var a0 := Vector3(a.x, y0, a.y)
		var b0 := Vector3(b.x, y0, b.y)
		var a1 := Vector3(a.x, y1, a.y)
		var b1 := Vector3(b.x, y1, b.y)
		for v: Vector3 in [a0, b1, b0, a0, a1, b1]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
