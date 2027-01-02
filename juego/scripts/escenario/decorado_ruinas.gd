class_name DecoradoRuinas
extends RefCounted
## El decorado con colisión del santuario (datos de MapaRuinas y MapaRuinasAtmosfera), vestido con el kit drazgo: muros
## del atrio y del foso, arco, muro de contención, pilares, columnas rotas, troncos, poste, relieve, jambas de la puerta,
## escalones (EscalerasRuinas), braseros y antorchas. La vegetación la pone VegetacionRuinas y la luz de los fuegos, AtmosferaRuinas.

const FONDO_FOSO := -10.0
const ESCALA_PILAR := 2.0 / 3.0  ## la columna del kit, a la medida de los pilares de la emboscada
const PIEDRA_KIT := "drazgo_verde"

var _padre: Node3D
## Lo que tiene colisión, para que no se esparza nada encima: [nombre, centro, tamaño, giro Y en grados, colisión].
var solidos: Array = []


func _init(padre: Node3D) -> void:
	_padre = padre


func pasos() -> Array[Callable]:
	return [_muros, _muro_reten, _paredes_foso, _objetos, _fuegos, EscalerasRuinas.pasos.bind(_padre),
			MuroRetenRuinas.construir.bind(_padre)]


func _muros() -> void:
	var z := MapaRuinas.Z_PUERTA_ATRIO
	for datos: Array in MapaRuinas.PIEZAS_ATRIO:
		_kit(datos[0], datos[1], Vector3(datos[2], 0.5, z))
	for n in MapaRuinas.MUROS_FOSO.size():
		_muro_foso(n, MapaRuinas.MUROS_FOSO[n])


# El choque es la caja de siempre; a la vista, un zócalo y encima las piezas de muro del kit, estiradas a su largo.
func _muro_foso(n: int, m: Array) -> void:
	var a: Vector2 = m[0]
	var b: Vector2 = m[1]
	var tope: float = m[2]
	var base := MapaRuinas.BASE_MURO_FOSO
	var tam := Vector3(absf(b.x - a.x), tope - base, absf(b.y - a.y)).max(
			Vector3(MapaRuinas.ANCHO_MURO_FOSO, 0.0, MapaRuinas.ANCHO_MURO_FOSO))
	var c := (a + b) * 0.5
	var nombre := "MuroFoso%d" % n
	var forma := BoxShape3D.new()
	forma.size = tam
	var pos := Vector3(c.x, (tope + base) * 0.5, c.y)
	_cuerpo(nombre, forma, pos)
	solidos.append([nombre, c, tam, 0.0, true])
	var alto := 2.5 if tope > 11.0 else 1.0
	var tipo := "alto" if tope > 11.0 else "bajo"
	_bloque(nombre + "Zocalo", Vector3(tam.x, tam.y - alto, tam.z), Vector3(c.x, base + (tam.y - alto) * 0.5, c.y))
	var largo := maxf(tam.x, tam.z)
	var a_lo_largo_de_z := tam.z > tam.x
	var cuantas := maxi(roundi(largo / 4.0), 1)
	var paso := largo / cuantas
	for k in cuantas:
		var pieza := KitDrazgo.crear(StringName("muro_%s_4" % tipo))
		pieza.name = "%sPieza%d" % [nombre, k]
		_sin_choque(pieza)
		var d := (k + 0.5) * paso - largo * 0.5
		var giro := PI / 2.0 if a_lo_largo_de_z else 0.0
		var eje := Vector3(0, 0, 1) if a_lo_largo_de_z else Vector3(1, 0, 0)
		var escala := Basis.from_scale(Vector3(paso / 4.0, 1.0, MapaRuinas.ANCHO_MURO_FOSO))
		pieza.transform = Transform3D(Basis(Vector3.UP, giro) * escala, Vector3(c.x, tope - alto, c.y) + eje * d)
		_padre.add_child(pieza)


# Un prisma: su cara alta baja con la escalinata. No hay pieza inclinada en el kit: misma malla, material drazgo.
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
	st.set_color(MuroRetenRuinas.SILLAR)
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
	_malla("MuroContencion", st.commit(), Vector3.ZERO, EscalerasRuinas.material())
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


# Paredes verticales: sillares en penumbra junto al borde (se ve que hay caída) que se funden a negro: no se ve un fondo.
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
	var mat := ShaderMaterial.new()
	mat.shader = load("res://arte/shaders/pared_foso.gdshader") as Shader
	mat.set_shader_parameter(&"borde_norte", float(lados[0][2]))
	mat.set_shader_parameter(&"borde", float(lados[1][2]))
	mat.set_shader_parameter(&"z_norte", r.position.y)
	_malla("ParedesFoso", st.commit(), Vector3.ZERO, mat)


func _objetos() -> void:
	for n in MapaRuinas.PILARES.size():
		_pilar(n, MapaRuinas.PILARES[n])
	for n in MapaRuinas.COLUMNAS.size():
		var p := MapaRuinas.COLUMNAS[n]
		var nombre := "Columna%d" % n
		_kit(&"columna_rota", nombre, Vector3(p.x, _suelo(p), p.y))
		var lado := MapaRuinas.RADIO_COLUMNA * 2.0
		solidos.append([nombre, p, Vector3(lado, 1.6, lado), 0.0, true])
	for n in MapaRuinas.ARBOLES_SUELTOS.size():  # la malla la pone VegetacionRuinas; aquí, solo el choque del tronco
		var p := MapaRuinas.ARBOLES_SUELTOS[n]
		_caja_choque("Tronco%d" % n, p, Vector3(0.45, 2.4, 0.45), 1.2)
	var poste := MapaRuinas.POSTE
	var tam_poste := Vector3(0.18, 1.4, 0.18)
	_caja_choque("Poste", poste, tam_poste, 0.7)
	_bloque("Poste", tam_poste, Vector3(poste.x, _suelo(poste) + 0.7, poste.y), _madera())
	# Relieve: el panel del kit a lo largo de la pared norte del pasaje. Sin choque: no estrecha el paso.
	var a: Vector2 = MapaRuinas.RELIEVE[0]
	var b: Vector2 = MapaRuinas.RELIEVE[1]
	var medio := (a + b) * 0.5
	var panel := KitDrazgo.crear(&"panel_relieve")
	panel.name = "Relieve"
	_sin_choque(panel)
	panel.transform = Transform3D(Basis(Vector3.UP, -(b - a).angle()) * Basis.from_scale(Vector3(a.distance_to(b) / 6.0, 1, 0.6)),
			Vector3(medio.x, 2.6, medio.y))
	_padre.add_child(panel)
	# Jambas de la puerta de salida, sin dintel (la losa es PuertaDrazga, que la pone TramoRuinas).
	for n in MapaRuinas.PUERTA.size():
		var p: Vector2 = MapaRuinas.PUERTA[n]
		var tam := Vector3(0.5, 1.9, 0.5)
		var forma := BoxShape3D.new()
		forma.size = tam
		var pos := Vector3(p.x, 8.5 + 0.95, p.y)
		_cuerpo("JambaPuerta%d" % n, forma, pos)
		solidos.append(["JambaPuerta%d" % n, p, tam, 0.0, true])
		_bloque("JambaPuerta%d" % n, tam, pos)


# Columna del kit a 2/3. Se escalan el modelo y la forma, nunca el StaticBody3D (la física no quiere cuerpos escalados).
func _pilar(n: int, p: Vector2) -> void:
	var nombre := "Pilar%d" % n
	var pieza := KitDrazgo.crear(&"columna")
	pieza.name = nombre
	pieza.position = Vector3(p.x, _suelo(p) - 0.05, p.y)
	(pieza.get_child(0) as Node3D).scale = Vector3.ONE * ESCALA_PILAR
	var prisma: Array = KitDrazgo.PIEZAS[&"columna"]["prisma"]
	var col := pieza.get_node(^"Choque").get_child(0) as CollisionShape3D
	col.shape = Recursos.obtener(&"drazgo_pilar_prisma",
			KitDrazgo._prisma.bind(float(prisma[0]) * ESCALA_PILAR, float(prisma[1]) * ESCALA_PILAR))
	_padre.add_child(pieza)
	solidos.append([nombre, p, Vector3(0.9, 2.4, 0.9), 0.0, true])


func _fuegos() -> void:
	for datos: Array in MapaRuinasAtmosfera.FUEGOS:
		var p: Vector2 = datos[1]
		var sitio := Vector3(p.x, _suelo(p), p.y)
		if datos[2] == &"brasero":
			_kit(&"brasero", datos[0], sitio)
			solidos.append([String(datos[0]), p, Vector3(0.9, 1.0, 0.9), 0.0, true])
		else:
			var tam := Vector3(0.15, 1.4, 0.15)
			var antorcha := DecoradoTutorial.antorcha(tam)
			antorcha.name = datos[0]
			antorcha.position = sitio
			_padre.add_child(antorcha)
			_caja_choque(datos[0], p, tam, 0.7)


func _kit(id: StringName, nombre: String, pos: Vector3, giro := 0.0) -> Node3D:
	var pieza := KitDrazgo.crear(id)
	pieza.name = nombre
	pieza.position = pos
	pieza.rotation.y = giro
	_padre.add_child(pieza)
	var datos: Dictionary = KitDrazgo.PIEZAS[id]
	for caja: Array in datos.get("cajas", []):
		var c: Vector3 = pos + (caja[0] as Vector3).rotated(Vector3.UP, giro)
		solidos.append([nombre, Vector2(c.x, c.z), caja[1], rad_to_deg(giro), true])
	return pieza


func _sin_choque(pieza: Node3D) -> void:
	var choque := pieza.get_node_or_null(^"Choque")
	if choque:
		pieza.remove_child(choque)
		choque.free()


func _suelo(p: Vector2) -> float:
	return MapaRuinas.altura(p)


func _madera() -> ShaderMaterial:
	return Recursos.obtener(&"ruinas_poste_mat", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/madera_decorado.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		return m)


## Una caja solo a la vista, de piedra drazga si no se le da otro material.
func _bloque(nombre: String, tam: Vector3, pos: Vector3, material: Material = null) -> void:
	var malla := BoxMesh.new()
	malla.size = tam
	_malla(nombre, malla, pos, material if material else KitDrazgo.material(PIEDRA_KIT))


## Solo el choque de una caja apoyada en el suelo de «p», con su centro a «alto» m, y su huella.
func _caja_choque(nombre: String, p: Vector2, tam: Vector3, alto: float) -> void:
	var forma := BoxShape3D.new()
	forma.size = tam
	_cuerpo(nombre, forma, Vector3(p.x, _suelo(p) + alto, p.y))
	solidos.append([nombre, p, tam, 0.0, true])


func _malla(nombre: String, malla: Mesh, pos: Vector3, material: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.material_override = material
	mi.position = pos
	_padre.add_child(mi)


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
