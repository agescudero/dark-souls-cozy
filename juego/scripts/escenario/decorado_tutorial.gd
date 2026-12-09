class_name DecoradoTutorial
extends RefCounted
## Mallas low-poly por código del decorado del tutorial (F6). Cada función devuelve un Node3D con la pieza montada en
## su marco local (origen en el suelo, en el centro de su caja de colisión de MapaTutorial.OBJETOS), con materiales
## que incluyen no_tapar (sombreador «liso»). La colisión la sigue poniendo NivelTutorial con la caja de los datos.
## Por ahora solo el carro: de noche su caja de greybox no se veía y parecía una pared invisible (Álvaro). El resto
## llega en la F6b.

const MADERA := Color("8a6a4a")  ## tablas: clara para que coja la luz de la luna
const MADERA_OSCURA := Color("54402c")  ## ruedas, eje y varas
const LISO: Shader = preload("res://arte/shaders/liso.gdshader")


## ⑤ Carro volcado bocabajo (caja de 3 × 1,3 × 1,6 m, el largo en X): la caja de tablas en el suelo, una rueda arriba
## en su eje, la otra caída al lado y las varas hacia un extremo.
static func carro() -> Node3D:
	var n := Node3D.new()
	n.name = "Carro"
	var tablas := []
	tablas.append([_caja(Vector3(2.4, 0.08, 1.4)), Transform3D(Basis(), Vector3(0, 0.46, 0))])  # el fondo, ahora arriba
	for z: float in [-0.66, 0.66]:
		tablas.append([_caja(Vector3(2.4, 0.42, 0.08)), Transform3D(Basis(), Vector3(0, 0.21, z))])
	for x: float in [-1.16, 1.16]:
		tablas.append([_caja(Vector3(0.08, 0.42, 1.24)), Transform3D(Basis(), Vector3(x, 0.21, 0))])
	for x: float in [-0.6, 0.0, 0.6]:  # travesaños del fondo
		tablas.append([_caja(Vector3(0.12, 0.06, 1.44)), Transform3D(Basis(), Vector3(x, 0.53, 0))])
	var oscuras := []
	var eje_z := Basis(Vector3.RIGHT, PI / 2.0)  # cilindro con su eje a lo largo de Z
	oscuras.append([_cilindro(0.06, 1.7, 6), Transform3D(eje_z, Vector3(0.3, 0.62, 0))])
	oscuras.append([_cilindro(0.5, 0.1, 10), Transform3D(eje_z, Vector3(0.3, 0.62, 0.78))])  # rueda en su sitio
	oscuras.append([_cilindro(0.5, 0.1, 10), Transform3D(Basis(Vector3.BACK, 0.12), Vector3(-1.0, 0.12, -0.2))])  # caída
	for z: float in [-0.45, 0.45]:  # varas que suben desde un extremo
		var b := Basis(Vector3.BACK, 0.45)
		oscuras.append([_caja(Vector3(1.1, 0.07, 0.07)), Transform3D(b, Vector3(1.55, 0.3, z))])
	n.add_child(_pieza("Tablas", tablas, MADERA))
	n.add_child(_pieza("Ruedas", oscuras, MADERA_OSCURA))
	return n


static func _pieza(nombre: String, partes: Array, color: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Array in partes:
		st.append_from(p[0] as Mesh, 0, p[1] as Transform3D)
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = LISO
	m.set_shader_parameter(&"color", color)
	mi.material_override = m
	return mi


static func _caja(tam: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = tam
	return b


static func _cilindro(radio: float, alto: float, lados: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio
	c.height = alto
	c.radial_segments = lados
	c.rings = 1
	return c
