class_name VistaArcana
extends Node3D
## Lo común de montar una vista arcana (un puente que lleva a una plataforma flotante): losas, choques, pretiles mellados,
## pilares, límites invisibles, el tapón del paso, vasijas, luz, volutas y niebla. Lo usan `ArcanoCamara` (tramo 3) y
## `ArcanoIsla` (tramo 5), que rellenan `prefijo`, `altura`, `grueso`, `ancho_puente` y `boca` antes de montar.

const COLOR_TURQUESA := Color("5FE3D0")
const COLOR_VIOLETA := Color("8E6FE0")
## m que se sube solo el dibujo de las losas: el suelo del terreno se mete bajo la boca del puente a la misma altura y las
## dos caras parpadeaban. La colisión no se mueve.
const ALZADO_LOSA := 0.015

var puente: ConjuntoArcano  ## lo que solo existe con la túnica
var tapon: StaticBody3D  ## la pared que cierra el paso mientras no hay puente
var vasijas: Array[Destructible] = []
var luz: OmniLight3D

var prefijo := "arcano"  ## de las mallas en `Recursos`: cada vista, las suyas
var altura := 0.0  ## del suelo del puente y de la plataforma
var grueso := 0.3  ## m de losa
var ancho_puente := 2.5
var boca := Vector2.ZERO  ## donde el puente toca la plataforma (el borde de esta que queda abierto)


func _losa(c: Node3D, nombre: String, poli: PackedVector2Array, abiertas: PackedInt32Array, semilla: int) -> void:
	var malla := MeshInstance3D.new()
	malla.name = nombre
	var y := altura
	malla.mesh = Recursos.obtener(StringName("%s_losa_%d" % [prefijo, semilla]),
			func() -> ArrayMesh: return RuinaArcana.losa(poli, abiertas, y, semilla)) as ArrayMesh
	puente.vestir(malla, true)
	malla.position.y = ALZADO_LOSA
	c.add_child(malla)


## El suelo de una plataforma: su losa (sin reborde ni jirones en la boca del puente) y un choque de prisma.
func _plataforma(c: Node3D, nombre: String, poli: PackedVector2Array, semilla: int) -> void:
	var contorno := PackedVector2Array()
	var abiertas := PackedInt32Array()
	for i in poli.size():
		var p := poli[i]
		var q := poli[(i + 1) % poli.size()]
		contorno.append(p)
		if _sin_boca(p, q).size() == 2:
			var m := ancho_puente * 0.5 * signf(q.y - p.y)
			contorno.append(Vector2(p.x, boca.y - m))
			abiertas.append(contorno.size() - 1)
			contorno.append(Vector2(p.x, boca.y + m))
	_losa(c, nombre, contorno, abiertas, semilla)
	var puntos := PackedVector3Array()
	for p in poli:
		puntos.append(Vector3(p.x, altura - grueso, p.y))
		puntos.append(Vector3(p.x, altura, p.y))
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre + "Choque"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	c.add_child(cuerpo)


## Pretiles mellados en todo el borde de la plataforma salvo la boca del puente.
func _pretiles(c: Node3D, poli: PackedVector2Array, alto: float) -> void:
	for i in poli.size():
		for trozo: Array in _sin_boca(poli[i], poli[(i + 1) % poli.size()]):
			_borde(c, "Pretil%d" % i, trozo[0] as Vector2, trozo[1] as Vector2, alto, 0.25, true)


## `datos`: [punto, alto] de cada pilar roto.
func _pilares(c: Node3D, datos: Array) -> void:
	for n in datos.size():
		var p: Vector2 = datos[n][0]
		var alto: float = datos[n][1]
		var tam := Vector3(0.35, alto, 0.35)
		var malla := Recursos.obtener(StringName("%s_pilar_%d" % [prefijo, n]),
				func() -> ArrayMesh: return RuinaArcana.pilar(alto, n)) as ArrayMesh
		_pieza(c, "Pilar%d" % n, malla, tam, Vector3(p.x, altura + alto * 0.5, p.y))


## Las paredes invisibles (capa LIMITES: paran a quien anda, no a las flechas) del borde de la plataforma, salvo la boca.
## También son arcanas: sin túnica no existen.
func _limite_plataforma(c: Node3D, poli: PackedVector2Array, alto: float) -> void:
	for i in poli.size():
		for trozo: Array in _sin_boca(poli[i], poli[(i + 1) % poli.size()]):
			_borde(c, "Limite%d" % i, trozo[0] as Vector2, trozo[1] as Vector2, alto, 0.2, false)


## Y las de los dos lados del puente, de x = `desde` a x = `hasta`, con su eje en z.
func _limite_puente(c: Node3D, desde: float, hasta: float, z: float, alto: float) -> void:
	var m := ancho_puente * 0.5 + 0.1
	_borde(c, "LimitePuenteN", Vector2(desde, z - m), Vector2(hasta, z - m), alto, 0.2, false)
	_borde(c, "LimitePuenteS", Vector2(desde, z + m), Vector2(hasta, z + m), alto, 0.2, false)


func _vasijas(c: Node3D, puntos: Array[Vector2], oro: Array[int]) -> void:
	for n in puntos.size():
		var v := Destructible.new()
		v.name = "Vasija%d" % (n + 1)
		v.tipo = Destructible.Tipo.VASIJA
		v.oro = oro[n]
		v.position = Vector3(puntos[n].x, altura, puntos[n].y)
		c.add_child(v)
		vasijas.append(v)


func _luz(c: Node3D, nombre: String, centro: Vector3, alcance: float) -> void:
	luz = OmniLight3D.new()
	luz.name = nombre
	luz.light_color = COLOR_TURQUESA.lerp(COLOR_VIOLETA, 0.3)
	luz.light_energy = 0.8
	luz.omni_range = alcance
	luz.shadow_enabled = false
	luz.position = centro
	c.add_child(luz)


## Volutas que suben.
func _motas(c: Node3D, centro: Vector3, caja: Vector3, cuantas: int) -> void:
	var voluta := QuadMesh.new()
	voluta.size = Vector2(0.16, 0.16)
	voluta.material = _material_voluta(true)
	var motas := _particulas("Motas", voluta, cuantas, 4.5, caja, 0.7)
	motas.direction = Vector3.UP
	motas.spread = 35.0
	motas.initial_velocity_min = 0.08
	motas.initial_velocity_max = 0.28
	motas.position = centro
	c.add_child(motas)


## Niebla a ras de suelo, casi quieta.
func _niebla(c: Node3D, nombre: String, centro: Vector3, caja: Vector3, cuantas: int) -> void:
	var jiron := PlaneMesh.new()
	jiron.size = Vector2(1.5, 1.5)
	jiron.material = _material_voluta(false)
	var niebla := _particulas(nombre, jiron, cuantas, 7.0, caja, 0.2)
	niebla.direction = Vector3(1.0, 0.0, 0.4)
	niebla.spread = 20.0
	niebla.flatness = 1.0
	niebla.initial_velocity_min = 0.04
	niebla.initial_velocity_max = 0.12
	niebla.position = centro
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


## El tapón: pared invisible en el paso que el terreno deja abierto, en `x` y centrada en `z`. Existe mientras no exista el
## puente.
func _tapon(x: float, z: float, alto: float) -> void:
	var largo := ancho_puente + 0.7
	tapon = _cuerpo("TaponPaso", Capas.LIMITES, Vector3(0.3, alto + 1.0, largo), Vector3(x, altura + (alto + 1.0) * 0.5 - 1.0, z))
	add_child(tapon)


## El tapón se abre y se cierra con la colisión del puente.
func _enlazar_tapon() -> void:
	puente.colision_cambiada.connect(func(activa: bool) -> void: _tapon_activo(not activa))
	_tapon_activo(not puente.con_colision)


func _tapon_activo(si: bool) -> void:
	tapon.process_mode = Node.PROCESS_MODE_INHERIT if si else Node.PROCESS_MODE_DISABLED


## Los trozos rectos de «a» a «b» que quedan fuera de la boca del puente.
func _sin_boca(a: Vector2, b: Vector2) -> Array:
	var m := ancho_puente * 0.5
	var boca_a := boca.y - m
	var boca_b := boca.y + m
	if not (is_equal_approx(a.x, boca.x) and is_equal_approx(b.x, a.x)):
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
	var t := Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3(centro.x, altura + alto * 0.5, centro.y))
	var n := "%s_%d" % [nombre, c.get_child_count()]
	if con_malla:
		var mi := MeshInstance3D.new()
		mi.name = n + "Malla"
		var semilla := c.get_child_count()
		mi.mesh = Recursos.obtener(StringName("%s_muro_%d_%d" % [prefijo, roundi(largo * 100), semilla]),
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
