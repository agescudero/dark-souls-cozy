class_name DecoradoRuinas
extends RefCounted
## El greybox del santuario (datos de MapaRuinas): muros drazgos, el muro de contención, las paredes del foso,
## columnas, pilares, árboles y arbustos sueltos, el poste, el relieve, la puerta-losa y los peldaños pintados. Todo con
## colores lisos que se desvanecen si tapan al caballero; el kit drazgo vendrá después.

const PIEDRA := Color("6a6a70")
const PIEDRA_CLARA := Color("7d7b78")
const MADERA := Color("4a3424")
const HOJA := Color("24423a")
const PELDANO := Color("3c3c42")
const FONDO_FOSO := -10.0

var _padre: Node3D
var _liso: Shader = load("res://arte/shaders/liso.gdshader")
## Lo que tiene colisión, para que no se esparza nada encima: [nombre, centro, tamaño, giro Y en grados, colisión].
var solidos: Array = []


func _init(padre: Node3D) -> void:
	_padre = padre


func construir() -> void:
	_muros()
	_muro_reten()
	_paredes_foso()
	_objetos()
	_peldanos()


func _muros() -> void:
	var z := MapaRuinas.Z_PUERTA_ATRIO
	var alto := 0.5 + MapaRuinas.ALTO_MURO_ALTO
	for n in MapaRuinas.MUROS_ATRIO.size():
		var x: Array = MapaRuinas.MUROS_ATRIO[n]
		_caja("MuroAtrio%d" % n, Vector3(x[1] - x[0], alto, 1.4), Vector3((x[0] + x[1]) * 0.5, alto * 0.5, z), PIEDRA)
	# Arco ciclópeo: dos jambas y un dintel.
	var jamba := Vector3(MapaRuinas.ANCHO_JAMBA, 2.8, 1.4)
	_caja("JambaOeste", jamba, Vector3(MapaRuinas.ARCO.x + jamba.x * 0.5, 0.5 + jamba.y * 0.5, z), PIEDRA_CLARA)
	_caja("JambaEste", jamba, Vector3(MapaRuinas.ARCO.y - jamba.x * 0.5, 0.5 + jamba.y * 0.5, z), PIEDRA_CLARA)
	_caja("Dintel", Vector3(MapaRuinas.ARCO.y - MapaRuinas.ARCO.x, 0.6, 1.2),
			Vector3((MapaRuinas.ARCO.x + MapaRuinas.ARCO.y) * 0.5, 0.5 + jamba.y + 0.3, z), PIEDRA_CLARA, false)
	for n in MapaRuinas.MUROS_FOSO.size():
		var m: Array = MapaRuinas.MUROS_FOSO[n]
		var a: Vector2 = m[0]
		var b: Vector2 = m[1]
		var tope: float = m[2]
		var base := MapaRuinas.BASE_MURO_FOSO
		var tam := Vector3(absf(b.x - a.x), tope - base, absf(b.y - a.y)).max(
				Vector3(MapaRuinas.ANCHO_MURO_FOSO, 0.0, MapaRuinas.ANCHO_MURO_FOSO))
		var c := (a + b) * 0.5
		_caja("MuroFoso%d" % n, tam, Vector3(c.x, (tope + base) * 0.5, c.y), PIEDRA)


# Un prisma: su cara alta baja con la escalinata.
func _muro_reten() -> void:
	var z := MapaRuinas.MURO_RETEN_Z
	var codo := z.x  # donde el pretil deja de topar con la altura de la galería
	while codo < z.y and MapaRuinas.altura_escalinata(codo) + MapaRuinas.PRETIL > 8.5:
		codo += 0.05
	var perfil := PackedVector2Array([Vector2(z.x, 2.0), Vector2(z.y, 2.0), Vector2(z.y, MapaRuinas.alto_muro_reten(z.y)),
			Vector2(codo, 8.5), Vector2(z.x, 8.5)])  # (z, y)
	var puntos := PackedVector3Array()
	for x: float in [MapaRuinas.MURO_RETEN_X.x, MapaRuinas.MURO_RETEN_X.y]:
		for q in perfil:
			puntos.append(Vector3(x, q.y, q.x))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := perfil.size()
	var centro := Vector3.ZERO
	for q in puntos:
		centro += q / puntos.size()
	var caras: Array = [range(n), range(n, 2 * n)]
	for i in n:
		caras.append([i, (i + 1) % n, (i + 1) % n + n, i + n])
	for cara: Array in caras:
		_cara(st, puntos, cara, centro)
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	_malla("MuroContencion", st.commit(), Vector3.ZERO, PIEDRA)
	_cuerpo("MuroContencion", forma, Vector3.ZERO)


# Cara plana de un sólido convexo, mirando hacia fuera.
func _cara(st: SurfaceTool, puntos: PackedVector3Array, indices: Array, centro: Vector3) -> void:
	var v: Array[Vector3] = []
	for i: int in indices:
		v.append(puntos[i])
	var medio := Vector3.ZERO
	for q in v:
		medio += q / v.size()
	var normal := (v[1] - v[0]).cross(v[2] - v[0]).normalized()
	if normal.dot(medio - centro) < 0.0:
		v.reverse()
		normal = -normal
	st.set_normal(normal)
	for i in range(1, v.size() - 1):
		# Godot pinta las caras con los vértices en sentido horario vistos desde fuera.
		st.add_vertex(v[0])
		st.add_vertex(v[i + 1])
		st.add_vertex(v[i])


# Paredes verticales hasta perderse: no se ve un fondo.
func _paredes_foso() -> void:
	var r := MapaRuinas.FOSO
	var lados := [  # [de, a, Y del borde], en sentido tal que la cara mire hacia dentro
		[r.position, Vector2(r.end.x, r.position.y), 9.0],
		[Vector2(r.end.x, r.position.y), r.end, 8.5],
		[r.end, Vector2(r.position.x, r.end.y), 8.5],
		[Vector2(r.position.x, r.end.y), r.position, 8.5],
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Array in lados:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		var puntos := PackedVector3Array([Vector3(a.x, l[2], a.y), Vector3(b.x, l[2], b.y),
				Vector3(b.x, FONDO_FOSO, b.y), Vector3(a.x, FONDO_FOSO, a.y)])
		var fuera := (a + b) * 0.5 * 2.0 - r.get_center()  # el «centro» del sólido queda al otro lado de la pared
		_cara(st, puntos, [0, 1, 2, 3], Vector3(fuera.x, 0.0, fuera.y))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("14121a")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.name = "ParedesFoso"
	mi.mesh = st.commit()
	mi.material_override = mat
	_padre.add_child(mi)


func _objetos() -> void:
	for n in MapaRuinas.PILARES.size():
		var p := MapaRuinas.PILARES[n]
		var tam := MapaRuinas.TAM_PILAR
		_caja("Pilar%d" % n, tam, Vector3(p.x, _suelo(p) + tam.y * 0.5 - 0.1, p.y), PIEDRA_CLARA)
	for n in MapaRuinas.COLUMNAS.size():
		_columna(n, MapaRuinas.COLUMNAS[n])
	for n in MapaRuinas.ARBOLES_SUELTOS.size():
		_arbol(n, MapaRuinas.ARBOLES_SUELTOS[n])
	for n in MapaRuinas.ARBUSTOS.size():
		_arbusto(n, MapaRuinas.ARBUSTOS[n])
	var poste := MapaRuinas.POSTE
	_caja("Poste", Vector3(0.18, 1.4, 0.18), Vector3(poste.x, _suelo(poste) + 0.7, poste.y), MADERA)
	# Relieve: un panel a lo largo de la pared norte del pasaje.
	var a: Vector2 = MapaRuinas.RELIEVE[0]
	var b: Vector2 = MapaRuinas.RELIEVE[1]
	var medio := (a + b) * 0.5
	var panel := _caja("Relieve", Vector3(a.distance_to(b), 2.0, 0.3), Vector3(medio.x, 3.6, medio.y), PIEDRA_CLARA, false)
	panel.rotation.y = -(b - a).angle()
	# Puerta-losa: dos jambas y la losa hundida, enrasada con el suelo.
	for n in MapaRuinas.PUERTA.size():
		var p: Vector2 = MapaRuinas.PUERTA[n]
		_caja("JambaPuerta%d" % n, Vector3(0.5, 1.9, 0.5), Vector3(p.x, 8.5 + 0.95, p.y), PIEDRA_CLARA)
	var p0: Vector2 = MapaRuinas.PUERTA[0]
	var p1: Vector2 = MapaRuinas.PUERTA[1]
	_caja("PuertaLosa", Vector3(0.4, 0.02, p1.y - p0.y - 0.5), Vector3(p0.x, 8.52, (p0.y + p1.y) * 0.5), PELDANO, false)


# Columna rota: cilindro a la vista y, para chocar, un prisma de ocho lados (el caballero se engancha en los cilindros).
func _columna(n: int, p: Vector2) -> void:
	var alto := 1.6
	var y := _suelo(p)
	var c := CylinderMesh.new()
	c.top_radius = MapaRuinas.RADIO_COLUMNA
	c.bottom_radius = MapaRuinas.RADIO_COLUMNA
	c.height = alto
	c.radial_segments = 12
	_malla("Columna%d" % n, c, Vector3(p.x, y + alto * 0.5, p.y), PIEDRA_CLARA)
	var puntos := PackedVector3Array()
	for i in 8:
		var d := Vector2.from_angle(TAU * (i + 0.5) / 8.0) * MapaRuinas.RADIO_COLUMNA
		puntos.append(Vector3(d.x, 0.0, d.y))
		puntos.append(Vector3(d.x, alto, d.y))
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	_cuerpo("Columna%d" % n, forma, Vector3(p.x, y, p.y))
	var lado := MapaRuinas.RADIO_COLUMNA * 2.0
	solidos.append(["Columna%d" % n, p, Vector3(lado, alto, lado), 0.0, true])


func _arbol(n: int, p: Vector2) -> void:
	var y := _suelo(p)
	_caja("Tronco%d" % n, Vector3(0.45, 2.4, 0.45), Vector3(p.x, y + 1.2, p.y), MADERA)
	var copa := SphereMesh.new()
	copa.radius = 1.6
	copa.height = 2.4
	copa.radial_segments = 8
	copa.rings = 5
	_malla("Copa%d" % n, copa, Vector3(p.x, y + 3.2, p.y), HOJA)


# Mata de tres bolas achatadas, sin colisión: tapa a medias la cornisa sin estrecharla.
func _arbusto(n: int, p: Vector2) -> void:
	var y := _suelo(p)
	var bolas := [Vector4(0.0, 0.5, 0.0, 0.7), Vector4(0.5, 0.35, 0.2, 0.45), Vector4(-0.4, 0.3, -0.3, 0.42)]
	for k in bolas.size():
		var b: Vector4 = bolas[k]
		var bola := SphereMesh.new()
		bola.radius = b.w
		bola.height = b.w * 1.6
		bola.radial_segments = 8
		bola.rings = 4
		_malla("Arbusto%d_%d" % [n, k], bola, Vector3(p.x + b.x, y + b.y, p.y + b.z), HOJA)


# Los escalones solo se pintan (franjas finas); lo que se pisa es la rampa.
func _peldanos() -> void:
	var z := 40.0
	var n := 0
	while z > 32.5:
		_franja(n, Vector2(33.0 + 0.5 * (40.0 - z) / 7.5, z), Vector2(3.8, 0.1))
		z -= 0.6
		n += 1
	z = 50.2
	while z > 18.5:
		_franja(n, Vector2(MapaRuinas.ESCALINATA_EJE, z), Vector2(MapaRuinas.ESCALINATA_X.y - MapaRuinas.ESCALINATA_X.x - 0.1, 0.12))
		z -= 0.7
		n += 1
	var x := 69.0
	while x > 62.0:
		_franja(n, Vector2(x, lerpf(15.5, 15.8, (69.5 - x) / 8.0)), Vector2(0.1, 2.2))
		x -= 0.6
		n += 1
	for i in 8:
		var p := MapaRuinas.BAJADA[0].lerp(MapaRuinas.BAJADA[1], 0.35 + i * 0.09)
		var franja := _franja(n, p, Vector2(0.1, 2.4))
		franja.rotation.y = -(MapaRuinas.BAJADA[1] - MapaRuinas.BAJADA[0]).angle()
		n += 1


func _franja(n: int, p: Vector2, tam: Vector2) -> MeshInstance3D:
	return _caja("Peldano%d" % n, Vector3(tam.x, 0.02, tam.y), Vector3(p.x, _suelo(p) + 0.012, p.y), PELDANO, false)


func _suelo(p: Vector2) -> float:
	return MapaRuinas.altura(p)


func _caja(nombre: String, tam: Vector3, pos: Vector3, color: Color, colision := true) -> MeshInstance3D:
	var malla := BoxMesh.new()
	malla.size = tam
	var mi := _malla(nombre, malla, pos, color)
	if colision:
		var forma := BoxShape3D.new()
		forma.size = tam
		_cuerpo(nombre, forma, pos)
		solidos.append([nombre, Vector2(pos.x, pos.z), tam, 0.0, true])
	return mi


func _malla(nombre: String, malla: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = _liso
	mat.set_shader_parameter(&"color", color)
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	_padre.add_child(mi)
	return mi


func _cuerpo(nombre: String, forma: Shape3D, pos: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre + "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	_padre.add_child(cuerpo)
