class_name DecoradoDescenso
extends RefCounted
## El greybox del tramo 5: la roca de cada corte (cara vertical en la línea del desnivel y tapa a ras del suelo alto), las
## rocas que se pisan y las de cobertura, el tronco de la zanja, el árbol hueco, la pasarela arcana, el arroyo y la orla de
## matas y piedras que marca el límite de lo pisable.

const HUNDIDO := 0.3  ## m que las cajas de los cortes bajan por debajo del suelo bajo
const SOBRE_SUELO := 0.012  ## m que sube lo que se ve (no la colisión): a ras, el terreno asoma a manchas por la tapa
const PASO_ORLA := 0.9  ## m entre matas
const ORLA_DESDE := 0.3  ## m fuera de lo pisable
const ORLA_HASTA := 0.9

var solidos: Array = []  ## [nombre, centro, tamaño, giro Y en grados, colisión]: junto a ellas no se esparce
var orla := PackedVector2Array()  ## dónde quedó cada mata o piedra (las pruebas)

var _padre: Tramo
var _rocas: StaticBody3D


func _init(padre: Tramo) -> void:
	_padre = padre


func construir() -> void:
	_rocas = StaticBody3D.new()
	_rocas.name = "Rocas"
	_rocas.collision_layer = Capas.ESCENARIO
	_rocas.collision_mask = 0
	_padre.add_child(_rocas)
	for c: Array in MapaDescenso.CORTES:
		_corte(c)
	for b: Array in MapaDescenso.BLOQUES:
		var alto: float = (b[3] as float) - (b[4] as float)
		_caja(String(b[0]), b[1], b[3] - alto * 0.5, Vector3(b[2].x, alto, b[2].y), 0.0, &"roca")
	_coberturas()
	_tronco()
	_arbol_hueco()
	var pasarela := MapaDescenso.PASARELA
	_caja("pasarela", pasarela.get_center(), MapaDescenso.ALTURA_TERRAPLEN - 0.15,
			Vector3(pasarela.size.x, 0.3, pasarela.size.y), 0.0, &"arcano")
	_arroyo()


func _corte(c: Array) -> void:
	var a: Vector2 = c[1]
	var b: Vector2 = c[2]
	var grosor := MapaDescenso.grosor_corte(c)
	var centro := (a + b) * 0.5 + MapaDescenso.normal_corte(c) * grosor * 0.5
	var alto: float = (c[3] as float) - (c[4] as float) + HUNDIDO
	_caja(String(c[0]), centro, c[3] - alto * 0.5, Vector3(a.distance_to(b), alto, grosor), -(b - a).angle(), &"roca")


func _coberturas() -> void:
	for i in MapaDescenso.ROCAS.size():
		var p: Vector2 = MapaDescenso.ROCAS[i][0]
		var radio: float = MapaDescenso.ROCAS[i][1]
		var suelo := MapaDescenso.altura(p)
		var alto: float = MapaDescenso.ROCAS[i][2]
		var tam := Vector3(radio * 1.5, alto, radio * 1.5)
		_choque("cobertura%d" % i, tam, Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(p.x, suelo + tam.y * 0.5, p.y)))
		var mi := MeshInstance3D.new()
		mi.name = "Cobertura%d" % i
		mi.mesh = Geometria.roca(31 + i)
		mi.material_override = _material(&"roca")
		mi.transform = Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3(radio * 2.0, alto * 1.6, radio * 2.0)),
				Vector3(p.x, suelo + 0.3, p.y))
		_padre.add_child(mi)
		solidos.append(["cobertura%d" % i, p, tam, rad_to_deg(i * 0.7), true])


# La tapa es plana (una caja): sobre un cilindro la cápsula resbala. Lo que se ve es el tronco, debajo de esa tapa.
func _tronco() -> void:
	var a := MapaDescenso.TRONCO_A
	var b := MapaDescenso.TRONCO_B
	var ya := MapaDescenso.ALTURA_BANCAL_B + 0.02
	var yb := MapaDescenso.ALTURA_BANCAL_C + 0.02
	var largo := Vector2(a.distance_to(b), yb - ya).length()
	var centro := Vector3((a.x + b.x) * 0.5, (ya + yb) * 0.5, (a.y + b.y) * 0.5)
	var base := Basis(Vector3.BACK, atan2(yb - ya, b.x - a.x))  # el tronco va a lo largo de X
	var tam := Vector3(largo, 0.3, MapaDescenso.ANCHO_TRONCO)
	_choque("tronco", tam, Transform3D(base, centro - base.y * tam.y * 0.5))
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = MapaDescenso.ANCHO_TRONCO * 0.5
	cilindro.bottom_radius = cilindro.top_radius
	cilindro.height = largo
	cilindro.radial_segments = 8
	var mi := MeshInstance3D.new()
	mi.name = "Tronco"
	mi.mesh = cilindro
	mi.material_override = _material(&"madera")
	mi.transform = Transform3D(base * Basis(Vector3.BACK, PI * 0.5), centro - base.y * cilindro.top_radius)
	_padre.add_child(mi)


func _arbol_hueco() -> void:
	var p := MapaDescenso.ARBOL_HUECO
	var suelo := MapaDescenso.ALTURA_ZARZAL
	var forma := CylinderShape3D.new()
	forma.radius = 1.0
	forma.height = 2.2
	var col := CollisionShape3D.new()
	col.name = "arbol_hueco"
	col.shape = forma
	col.position = Vector3(p.x, suelo + 1.1, p.y)
	_rocas.add_child(col)
	var malla := CylinderMesh.new()
	malla.top_radius = 1.0
	malla.bottom_radius = 1.3
	malla.height = 2.2
	malla.radial_segments = 9
	var mi := MeshInstance3D.new()
	mi.name = "ArbolHueco"
	mi.mesh = malla
	mi.material_override = _material(&"madera")
	mi.position = col.position
	_padre.add_child(mi)
	solidos.append(["arbol_hueco", p, Vector3(2.6, 2.2, 2.6), 0.0, true])


## La superficie del arroyo: una cinta que sigue su recorrido y baja con él.
func _arroyo() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := MapaDescenso.AGUA.size()
	var izq: Array[Vector3] = []
	var der: Array[Vector3] = []
	for i in n:
		var a: Array = MapaDescenso.AGUA[i]
		var antes: Array = MapaDescenso.AGUA[maxi(i - 1, 0)]
		var despues: Array = MapaDescenso.AGUA[mini(i + 1, n - 1)]
		var lado := Vector2(despues[0] - antes[0], despues[1] - antes[1]).orthogonal().normalized() * (float(a[3]) * 0.5 + 0.3)
		izq.append(Vector3(a[0] + lado.x, a[2], a[1] + lado.y))
		der.append(Vector3(a[0] - lado.x, a[2], a[1] - lado.y))
	for i in n - 1:
		# Sentido horario visto desde arriba, sea cual sea el rumbo del tramo.
		for t: Array in [[izq[i], izq[i + 1], der[i]], [der[i], izq[i + 1], der[i + 1]]]:
			var p0: Vector3 = t[0]
			var arriba := ((t[2] as Vector3) - p0).cross((t[1] as Vector3) - p0).y > 0.0
			for v: Vector3 in [p0, t[1] if arriba else t[2], t[2] if arriba else t[1]]:
				st.add_vertex(v)
	# El vado es más ancho que la cinta: una lámina llana que llega a las dos orillas.
	var r := MapaDescenso.AGUA_VADO
	var y := MapaDescenso.ALTURA_AGUA_VADO + 0.005
	var e := [Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y), Vector3(r.end.x, y, r.end.y),
			Vector3(r.position.x, y, r.end.y)]
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.add_vertex(e[k])
	var material := ShaderMaterial.new()
	material.shader = load("res://arte/shaders/agua.gdshader")
	material.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
	var mi := MeshInstance3D.new()
	mi.name = "Arroyo"
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_padre.add_child(mi)


## La orla del límite: matas y piedras bajas (menos de 1 m), sin colisión, justo por fuera de lo pisable. Ni en los cortes
## (ahí la pared ya se ve) ni en el agua. Se llama después de construir el suelo.
func construir_orla() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 57
	var matas: Array[Transform3D] = []
	var piedras: Array[Transform3D] = []
	var zona := MapaDescenso.MAPA
	var z := zona.position.y
	while z < zona.end.y:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, z) + Vector2(azar.randf_range(-0.35, 0.35), azar.randf_range(-0.35, 0.35))
			x += PASO_ORLA
			var s := _padre.transitable(p)
			if s > -ORLA_DESDE or s < -ORLA_HASTA or _padre.nivel.transitable(p + _padre.desplazamiento()) > -ORLA_DESDE:
				continue
			var w := MapaDescenso.agua_en(p)
			var h := _padre.altura(p)
			if w.x < w.z + 0.3 or absf(_padre.altura(p + Vector2(0.5, 0)) - h) > 0.4 or absf(_padre.altura(p + Vector2(0, 0.5)) - h) > 0.4:
				continue
			var base := Basis(Vector3.UP, azar.randf() * TAU)
			var tam := azar.randf_range(0.7, 1.2)
			if azar.randf() < 0.35:
				piedras.append(Transform3D(base.scaled(Vector3(0.55, 0.45, 0.55) * tam), Vector3(p.x, h + 0.05, p.y)))
			else:
				matas.append(Transform3D(base.scaled(Vector3(0.7, 0.55, 0.7) * tam), Vector3(p.x, h + 0.1, p.y)))
			orla.append(p)
		z += PASO_ORLA
	var mata := SphereMesh.new()
	mata.radius = 0.5
	mata.height = 1.0
	mata.radial_segments = 7
	mata.rings = 3
	_repartir("OrlaMatas", mata, _material(&"mata"), matas)
	_repartir("OrlaPiedras", Geometria.roca(77), _material(&"roca"), piedras)


func _repartir(nombre: String, malla: Mesh, material: Material, puestos: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = puestos.size()
	for i in puestos.size():
		mm.set_instance_transform(i, puestos[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nombre
	mmi.multimesh = mm
	mmi.material_override = material
	_padre.add_child(mmi)


func _caja(nombre: String, centro: Vector2, y: float, tam: Vector3, giro: float, material: StringName) -> void:
	var t := Transform3D(Basis(Vector3.UP, giro), Vector3(centro.x, y, centro.y))
	_choque(nombre, tam, t)
	var mi := MeshInstance3D.new()
	mi.name = nombre.to_pascal_case()
	var malla := BoxMesh.new()
	malla.size = tam
	mi.mesh = malla
	mi.material_override = _material(material)
	mi.transform = t.translated(Vector3.UP * SOBRE_SUELO)
	_padre.add_child(mi)
	solidos.append([nombre, centro, tam, rad_to_deg(giro), true])


func _choque(nombre: String, tam: Vector3, t: Transform3D) -> void:
	var col := CollisionShape3D.new()
	col.name = nombre
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	col.transform = t
	_rocas.add_child(col)


func _material(clase: StringName) -> StandardMaterial3D:
	const COLORES := {&"roca": Color("56524c"), &"madera": Color("4a3628"), &"mata": Color("2f4a34"), &"arcano": Color("2d6e66")}
	return Recursos.obtener(StringName("descenso_" + clase), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = COLORES[clase]
		m.roughness = 1.0
		return m)
