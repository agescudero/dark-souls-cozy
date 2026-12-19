@tool
class_name Decorado
extends Node3D
## Decoración del escenario (la construye Nivel; no cambia el juego): el agua que rodea las ruinas, islotes de
## roca con árboles, matas de hierba que se mecen, flores, piedras sueltas y algún árbol dentro de las zonas.
## Todo sale de una semilla fija: el escenario es siempre el mismo. Nada de esto estorba salvo los troncos de los
## árboles de dentro (tienen colisión), que están en rincones por los que no se pasa.

const SEMILLA := 7
const AGUA_Y := -2.2
const GROSOR_MURO := 0.4

## Islotes de roca en el agua: [centro (x, z), tamaño (x, z), altura de la cima, árbol (0 no, 1 otoño, 2 seco)].
## Los árboles, solo en los que quedan detrás del escenario según la cámara (-X o -Z): delante taparían.
const ISLOTES := [
	[Vector2(-17.5, 5.5), Vector2(2.2, 2.6), -0.35, 1],  # (movido al oeste: ahí está el túnel al poblado Rume)
	[Vector2(-13.0, 11.6), Vector2(1.4, 1.6), -0.9, 0],  # (movido al oeste: ahí está la cripta)
	[Vector2(13.8, 9.0), Vector2(1.6, 2.0), -1.1, 0],
	[Vector2(-13.6, 3.0), Vector2(2.6, 2.2), -0.5, 1],  # (movido al oeste: ahí está la cripta)
	[Vector2(-6.4, -7.0), Vector2(1.6, 1.8), -0.8, 0],
	[Vector2(8.8, -6.6), Vector2(1.8, 1.6), -1.0, 0],
	[Vector2(-9.0, -14.5), Vector2(2.4, 2.8), -0.4, 1],
	[Vector2(8.6, -20.0), Vector2(1.6, 2.2), -1.0, 0],
	[Vector2(-8.8, -24.5), Vector2(2.0, 2.0), -0.6, 1],
	[Vector2(-7.6, -36.0), Vector2(2.2, 2.4), -0.45, 2],
	[Vector2(7.0, -38.5), Vector2(1.8, 1.6), -1.1, 0],
	[Vector2(-2.5, -47.5), Vector2(3.0, 1.8), -0.4, 2],
	[Vector2(3.2, -48.2), Vector2(1.6, 1.6), -0.8, 1],
]
## Árboles dentro de las zonas, en rincones: [posición (x, z), tipo (1 otoño, 2 seco)].
const ARBOLES := [
	[Vector2(20.15, -27.65), 1],
	[Vector2(4.15, -43.15), 2],
]
## Huecos donde no crece nada: el foso de las ruinas, el pozo y el pedestal de la diosa en el inicio (rectángulos x, z, ancho, fondo).
const SIN_HIERBA := [Rect2(-4, -3.7, 8, 1.8), Rect2(-0.75, -23.25, 1.5, 1.5),
	Rect2(-3.5, 11.95, 1.2, 1.2)]
## Zonas cubiertas: sin hierba, flores ni piedras sueltas.
const SIN_VEGETACION: Array[StringName] = [&"trono", &"poblado_rume"]

var _rng := RandomNumberGenerator.new()
var _piedra: Material
var _ruido: Texture2D
var _sombreador_agua: Shader = load("res://arte/shaders/agua.gdshader")
var _sombreador_hierba: Shader = load("res://arte/shaders/hierba.gdshader")


## «zonas»: Nivel.ZONAS (se pasa para no nombrar Nivel desde aquí: ver Geometria).
func construir(piedra: Material, ruido: Texture2D, zonas: Dictionary) -> void:
	_piedra = piedra
	_ruido = ruido
	_rng.seed = SEMILLA
	_agua()
	for i: Array in ISLOTES:
		_islote(i[0], i[1], i[2], i[3])
	for a: Array in ARBOLES:
		_arbol_con_tronco(Vector3(a[0].x, 0, a[0].y), a[1])
	_vegetacion(zonas)


func _agua() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2(200, 200)
	var m := ShaderMaterial.new()
	m.shader = _sombreador_agua
	m.set_shader_parameter(&"ruido", _ruido)
	var mi := MeshInstance3D.new()
	mi.name = "Agua"
	mi.mesh = plano
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0, AGUA_Y, -14)
	add_child(mi)


func _islote(centro: Vector2, tam: Vector2, cima: float, arbol: int) -> void:
	var fondo := -4.0
	var mi := MeshInstance3D.new()
	mi.mesh = Geometria.caja_biselada(Vector3(tam.x, cima - fondo, tam.y), 0.12)
	mi.material_override = _piedra
	mi.position = Vector3(centro.x, (cima + fondo) * 0.5, centro.y)
	Geometria.marcar(mi, cima, fondo, 1.0, str(centro))
	add_child(mi)
	for k in 2 + _rng.randi() % 3:  # matas sobre la cima
		_mata_suelta(Vector3(centro.x + _rng.randf_range(-0.4, 0.4) * tam.x, cima, centro.y + _rng.randf_range(-0.4, 0.4) * tam.y))
	if arbol > 0:
		_arbol(Vector3(centro.x, cima, centro.y), arbol, 1.0 + _rng.randf() * 0.3)


## Árbol de dentro de una zona: con un poco de colisión en el tronco.
func _arbol_con_tronco(pos: Vector3, tipo: int) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	add_child(cuerpo)
	var forma := CylinderShape3D.new()
	forma.radius = 0.14
	forma.height = 1.2
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position.y = 0.6
	cuerpo.add_child(col)
	_arbol(pos, tipo, 1.0)


## Árbol: tronco que se estrecha y, en otoño, una copa de bolas de hojas; seco, solo ramas desnudas.
func _arbol(pos: Vector3, tipo: int, escala: float) -> void:
	var raiz := Node3D.new()
	raiz.position = pos
	raiz.rotation.y = _rng.randf() * TAU
	raiz.scale = Vector3.ONE * escala
	add_child(raiz)
	var corteza := _mat_liso(Color("4a3428") if tipo == 1 else Color("2c2427"), 0.9)
	var alto := 1.25 if tipo == 1 else 1.5
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.06
	tronco.bottom_radius = 0.13
	tronco.height = alto
	tronco.radial_segments = 8
	_pieza(raiz, tronco, corteza, Vector3(0, alto * 0.5, 0), Vector3.ZERO)
	var ramas := 3 if tipo == 1 else 5
	for i in ramas:
		var ang := TAU * i / ramas + _rng.randf_range(-0.4, 0.4)
		var largo := _rng.randf_range(0.4, 0.7) * (1.0 if tipo == 1 else 1.3)
		var rama := CylinderMesh.new()
		rama.top_radius = 0.015
		rama.bottom_radius = 0.045
		rama.height = largo
		rama.radial_segments = 6
		var inclina := _rng.randf_range(0.6, 1.0)
		var dir := Vector3(cos(ang) * sin(inclina), cos(inclina), sin(ang) * sin(inclina))
		var arranque := Vector3(0, alto * _rng.randf_range(0.55, 0.85), 0)
		var mi := _pieza(raiz, rama, corteza, arranque + dir * largo * 0.5, Vector3.ZERO)
		mi.basis = Basis(Quaternion(Vector3.UP, dir))
	if tipo == 1:
		var hojas := [_mat_liso(Color("9a5028"), 0.85), _mat_liso(Color("a87434"), 0.85), _mat_liso(Color("70321f"), 0.85)]
		for i in 5:
			var bola := SphereMesh.new()
			var r := _rng.randf_range(0.32, 0.5)
			bola.radius = r
			bola.height = r * 1.7
			bola.radial_segments = 12
			bola.rings = 7
			var a := TAU * i / 5.0
			var off := Vector3(cos(a) * 0.3, alto + _rng.randf_range(-0.05, 0.3), sin(a) * 0.3) if i > 0 else Vector3(0, alto + 0.35, 0)
			_pieza(raiz, bola, hojas[i % hojas.size()], off, Vector3.ZERO)


func _pieza(padre: Node3D, malla: Mesh, mat: Material, pos: Vector3, rot: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	padre.add_child(mi)
	return mi


## Material sencillo con grano (para árboles), proyectado desde los ejes del mundo.
func _mat_liso(color: Color, rugosidad: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	Geometria.con_grano(m, 1.5, 0.3, true)
	m.roughness = rugosidad
	return m


# --- Hierba, flores y piedras -------------------------------------------------------------

func _vegetacion(zonas: Dictionary) -> void:
	var matas: Array[Transform3D] = []
	var flores_b: Array[Transform3D] = []
	var flores_r: Array[Transform3D] = []
	for z: StringName in zonas:
		if z in SIN_VEGETACION:
			continue
		var r: Rect2 = zonas[z]
		var dentro := r.grow(-GROSOR_MURO - 0.05)
		# a lo largo de los muros, por dentro
		var paso := 0.32
		var lados := [[dentro.position, Vector2(dentro.size.x, 0)], [dentro.position, Vector2(0, dentro.size.y)],
				[dentro.end, Vector2(-dentro.size.x, 0)], [dentro.end, Vector2(0, -dentro.size.y)]]
		for l: Array in lados:
			var largo := (l[1] as Vector2).length()
			var dir := (l[1] as Vector2) / largo
			var hacia_dentro := Vector2(-dir.y, dir.x)
			var t := 0.0
			while t < largo:
				if _rng.randf() < 0.7:
					var p: Vector2 = l[0] + dir * t + hacia_dentro * _rng.randf_range(0.0, 0.35)
					_anadir(matas, p, 0.8, 1.3)
				t += paso * _rng.randf_range(0.6, 1.4)
		# sueltas por el suelo
		for i in int(dentro.get_area() * (0.12 if z == &"aldea" else 0.3)):
			_anadir(matas, _punto_en(dentro), 0.6, 1.0)
		# flores, en corros
		if z != &"aldea":
			for c in int(dentro.get_area() * 0.05):
				var centro := _punto_en(dentro)
				var lista := flores_b if _rng.randf() < 0.6 else flores_r
				for i in 3 + _rng.randi() % 5:
					_anadir(lista, centro + Vector2(_rng.randf_range(-0.35, 0.35), _rng.randf_range(-0.35, 0.35)), 0.8, 1.2)
		# piedras sueltas junto a los muros
		for i in 6:
			var p := _punto_en(dentro)
			p = Vector2(dentro.position.x + 0.2 if _rng.randf() < 0.5 else dentro.end.x - 0.2, p.y) if _rng.randf() < 0.5 \
					else Vector2(p.x, dentro.position.y + 0.2 if _rng.randf() < 0.5 else dentro.end.y - 0.2)
			if _libre(p):
				_roca(Vector3(p.x, 0, p.y), _rng.randf_range(0.12, 0.26))
	_multimalla(matas, Geometria.mata(0.28, 9, 1), Color("1a2614"), Color("707a3e"), 0.28)
	_multimalla(flores_b, Geometria.flor(), Color("b9b4a6"), Color("d6d0c0"), 0.07)
	_multimalla(flores_r, Geometria.flor(), Color("a87a88"), Color("c497a4"), 0.07)


func _mata_suelta(p: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = Geometria.mata(0.28, 9, 1)
	mi.material_override = _mat_hierba(Color("1a2614"), Color("707a3e"), 0.28)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = p
	mi.rotation.y = _rng.randf() * TAU
	add_child(mi)


func _punto_en(r: Rect2) -> Vector2:
	return Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))


func _libre(p: Vector2) -> bool:
	for r: Rect2 in SIN_HIERBA:
		if r.has_point(p):
			return false
	return true


func _anadir(lista: Array[Transform3D], p: Vector2, emin: float, emax: float) -> void:
	if not _libre(p):
		return
	var e := _rng.randf_range(emin, emax)
	lista.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, 0, p.y)))


func _mat_hierba(raiz: Color, punta: Color, alto: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sombreador_hierba
	m.set_shader_parameter(&"raiz", raiz)
	m.set_shader_parameter(&"punta", punta)
	m.set_shader_parameter(&"alto", alto)
	m.set_shader_parameter(&"viento", 0.04 if alto > 0.1 else 0.01)
	return m


func _multimalla(lista: Array[Transform3D], malla: Mesh, raiz: Color, punta: Color, alto: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = lista.size()
	for i in lista.size():
		mm.set_instance_transform(i, lista[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _mat_hierba(raiz, punta, alto)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _roca(pos: Vector3, r: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = Geometria.roca(_rng.randi())
	mi.material_override = _piedra
	mi.position = pos
	mi.scale = Vector3.ONE * r
	mi.rotation.y = _rng.randf() * TAU
	Geometria.marcar(mi, pos.y + r * 0.6, pos.y - 1.0, 4.0, str(pos))
	add_child(mi)
