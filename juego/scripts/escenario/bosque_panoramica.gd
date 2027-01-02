class_name BosquePanoramica
extends Node3D
## El bosque real (C1) que baja la ladera del mirador y tapa donde acaba el arte de los telones (tarea mejoras-mirador):
## pinos y copas redondas en dos `MultiMesh` (dos órdenes de dibujo), sin sombreado, niebla ni sombras, con el color de
## cada árbol en la instancia. Los sitios los da `MapaPanoramica.copas()`.

var pinos: MultiMeshInstance3D
var redondas: MultiMeshInstance3D


func construir(lista: Array[MapaPanoramica.Arbol]) -> void:
	var mat := Recursos.obtener(&"panoramica_copa_mat", _material) as StandardMaterial3D
	var pino := Recursos.obtener(&"panoramica_pino", _malla_pino) as Mesh
	var copa := Recursos.obtener(&"panoramica_copa_redonda", _malla_redonda) as Mesh
	pinos = _grupo("Pinos", pino, mat, lista.filter(func(a: MapaPanoramica.Arbol) -> bool: return not a.redonda))
	redondas = _grupo("Redondas", copa, mat, lista.filter(func(a: MapaPanoramica.Arbol) -> bool: return a.redonda))


## Las dos mallas miden 1 × 1 × 1 y van centradas: la instancia se escala a (ancho, alto, ancho) y se apoya en su pie.
func _grupo(nombre: String, malla: Mesh, mat: Material, lista: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = malla
	mm.instance_count = lista.size()
	for i in lista.size():
		var a: MapaPanoramica.Arbol = lista[i]
		var base := Basis(Vector3.UP, float(i) * 2.4) * Basis.from_scale(Vector3(a.ancho, a.alto, a.ancho))
		mm.set_instance_transform(i, Transform3D(base, a.pie + Vector3(0.0, a.alto * 0.5, 0.0)))
		mm.set_instance_color(i, a.color)
	var n := MultiMeshInstance3D.new()
	n.name = nombre
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## Un cono de seis lados (12 triángulos con la base).
func _malla_pino() -> ArrayMesh:
	var puntos: Array[Vector3] = []
	var punta := Vector3(0.0, 0.5, 0.0)
	var centro := Vector3(0.0, -0.5, 0.0)
	for i in 6:
		var a := Vector3(0.5 * cos(TAU * i / 6.0), -0.5, 0.5 * sin(TAU * i / 6.0))
		var b := Vector3(0.5 * cos(TAU * (i + 1) / 6.0), -0.5, 0.5 * sin(TAU * (i + 1) / 6.0))
		puntos.append_array([punta, b, a, centro, a, b])
	return _facetada(puntos)


## Un icosaedro (20 triángulos): una copa redonda facetada.
func _malla_redonda() -> ArrayMesh:
	var f := (1.0 + sqrt(5.0)) * 0.5
	var v: Array[Vector3] = [
		Vector3(-1, f, 0), Vector3(1, f, 0), Vector3(-1, -f, 0), Vector3(1, -f, 0),
		Vector3(0, -1, f), Vector3(0, 1, f), Vector3(0, -1, -f), Vector3(0, 1, -f),
		Vector3(f, 0, -1), Vector3(f, 0, 1), Vector3(-f, 0, -1), Vector3(-f, 0, 1),
	]
	const CARAS := [0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
			3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1]
	const MELLAS := [0.86, 1.08, 1.0, 0.9, 1.05, 1.12, 0.9, 0.98, 1.1, 0.88, 1.02, 0.86]
	var puntos: Array[Vector3] = []
	var radio := Vector3(0, 1, f).length()
	for i in CARAS.size():
		# Cada vértice sale o se mete un poco: sin esto la silueta es un hexágono y parecen piedras.
		var n := CARAS[i] as int
		puntos.append(v[n] / radio * 0.5 * (MELLAS[n] as float))
	return _facetada(puntos)


## Triángulos sueltos con un tono por cara: el material no lleva luz, así que el volumen (la luna, arriba y al noroeste)
## va pintado en los vértices y multiplica el color de cada árbol. Los triángulos llegan en sentido antihorario visto
## desde fuera; Godot toma como delantera la cara horaria, así que se invierten.
func _facetada(puntos: Array[Vector3]) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var colores := PackedColorArray()
	var luz := Vector3(-0.5, 0.8, 0.35).normalized()
	for i in range(0, puntos.size(), 3):
		var normal := (puntos[i + 1] - puntos[i]).cross(puntos[i + 2] - puntos[i]).normalized()
		var tono := clampf(0.95 + 0.45 * normal.dot(luz), 0.6, 1.4)
		for j: int in [0, 2, 1]:
			vertices.append(puntos[i + j])
			colores.append(Color(tono, tono, tono))
	var datos := []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = vertices
	datos[Mesh.ARRAY_COLOR] = colores
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	return m


func _material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	return m
