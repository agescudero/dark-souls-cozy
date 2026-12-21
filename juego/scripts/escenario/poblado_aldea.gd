class_name PobladoAldea
extends Node3D
## El poblado de la demo (tarea mejorar-aldeanos): lo que rodea a las casas y al pozo de `Nivel`. Pone, con primitivas y
## colores sin textura, los sitios donde trabajan los vecinos (huerto, fragua, horno, estanque, corral, taberna,
## mercadillo, bancos, garitas) y los `Puesto` que ocupan, más `VidaAldea`, que los reparte. Coordenadas del mundo (el
## nodo va en el origen). Solo lo grande choca (fragua, horno, mesas, puestos del mercado, tajo); lo bajo se pisa.

const COLORES := {
	"tierra": Color("56452f"), "surco": Color("43321f"), "madera": Color("7a5a3c"), "madera_osc": Color("4e3826"),
	"piedra": Color("8a867c"), "hollin": Color("2c2a2a"), "hierro": Color("4b4e55"), "agua": Color("3b5f6e"),
	"paja": Color("b79a58"), "hoja": Color("5f7a38"), "lana": Color("d8d2c4"),
	"ladrillo": Color("a2603f"), "fuego": Color("ff9a3c"),
}
## Las composiciones del kit y dónde van: [nombre, origen, giro].
const COMPOSICIONES := [
	[&"lenador", Vector3(-13.8, 0, -18.5), 0.0],  # el tajo cae en (-14.5, -18.5), donde tala el leñador
	[&"taberna", Vector3(8.6, 0, -25.0), 0.0],  # las mesas, donde los puestos «mesa»
	[&"mercado", Vector3(16.5, 0, -23.0), 0.0],  # los mostradores, donde los puestos «mercadillo»
	[&"corral_huerto", Vector3(-18.5, 0, -19.5), 0.0],
	[&"patio", Vector3(-8.9, 0, -23.4), 0.0],  # delante de la casa 7
	[&"camino", Vector3(6.8, 0, -17.8), 0.0],  # junto al muro de la entrada
	# los bancos, donde los puestos «banco» y con su frente hacia donde miran
	[&"banco", Vector3(-2.4, 0, -23.8), 61.6], [&"banco", Vector3(2.4, 0, -21.2), -118.4],
	[&"banco", Vector3(-6.6, 0, -22.0), 90.0], [&"banco", Vector3(6.8, 0, -22.8), -90.0],
]
## Los sitios: [tipo, x, z, mira a (x, z), aforo]. El aldeano se pone en (x, z) y mira a ese punto.
const PUESTOS := [
	[&"huerto", -17.5, -24.1, -17.5, -25.0, 1], [&"huerto", -19.3, -24.1, -19.3, -25.0, 1],
	[&"corral", -18.5, -22.3, -18.5, -21.0, 2], [&"tajo", -14.5, -17.6, -14.5, -18.5, 1],
	[&"estanque", -14.0, -24.3, -14.0, -26.0, 1], [&"fragua", 12.5, -24.5, 12.5, -25.6, 1],
	[&"horno", 16.5, -25.5, 16.5, -27.2, 1], [&"mesa", 7.6, -26.0, 7.6, -27.0, 1], [&"mesa", 9.6, -26.0, 9.6, -27.0, 1],
	[&"mesa", 8.6, -22.7, 8.6, -23.6, 1], [&"mercadillo", 15.0, -21.5, 15.0, -22.5, 1],
	[&"mercadillo", 18.0, -21.5, 18.0, -22.5, 1], [&"guardia", -1.5, -17.9, -1.5, -16.9, 1], [&"guardia", 0.0, -27.2, 0.0, -28.2, 1],
	[&"banco", -2.4, -23.8, 0.0, -22.5, 2], [&"banco", 2.4, -21.2, 0.0, -22.5, 2], [&"banco", -6.6, -22.0, -5.0, -22.0, 2],
	[&"banco", 6.8, -22.8, 5.0, -22.8, 2],
]


func _ready() -> void:
	var vida := VidaAldea.new()
	vida.name = "VidaAldea"
	add_child(vida)
	_huerto()
	_fragua_y_horno()
	_estanque()
	_corral()
	_taberna()
	_farolillos()
	_decorado()
	for p: Array in PUESTOS:
		_puesto(p)


func _mat(clave: String) -> StandardMaterial3D:
	return Recursos.obtener("poblado_" + clave, func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = COLORES[clave]
		m.roughness = 0.2 if clave == "agua" else 0.95
		if clave == "fuego":
			m.emission_enabled = true
			m.emission = COLORES[clave]
			m.emission_energy_multiplier = 2.0
		return m)


## Una pieza con material. Con `choque`, un cuerpo estático (capa ESCENARIO) con esa caja alrededor.
func _pieza(forma: Mesh, mat: String, pos: Vector3, choque := Vector3.ZERO, giro := 0.0) -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = forma
	mi.material_override = _mat(mat)
	if choque == Vector3.ZERO:
		mi.position = pos
		mi.rotation_degrees.y = giro
		add_child(mi)
		return mi
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	cuerpo.rotation_degrees.y = giro
	var col := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = choque
	col.shape = caja
	cuerpo.add_child(col)
	cuerpo.add_child(mi)
	add_child(cuerpo)
	return cuerpo


## Caja con la base en el suelo (pos.y = altura de la base). `choca`: la rodea de un choque de su tamaño.
func _caja(tam: Vector3, mat: String, pos: Vector3, choca := false, giro := 0.0) -> Node3D:
	var b := BoxMesh.new()
	b.size = tam
	return _pieza(b, mat, pos + Vector3(0, tam.y / 2.0, 0), tam if choca else Vector3.ZERO, giro)


func _cil(radio: float, alto: float, mat: String, pos: Vector3, choca := false, segmentos := 10) -> Node3D:
	var c := CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio
	c.height = alto
	c.radial_segments = segmentos
	return _pieza(c, mat, pos + Vector3(0, alto / 2.0, 0), Vector3(radio * 1.7, alto, radio * 1.7) if choca else Vector3.ZERO)


func _esfera(radio: float, mat: String, pos: Vector3, escala := Vector3.ONE) -> Node3D:
	var s := SphereMesh.new()
	s.radius = radio
	s.height = radio * 2.0
	s.radial_segments = 10
	s.rings = 6
	var n := _pieza(s, mat, pos)
	n.scale = escala
	return n


func _puesto(d: Array) -> void:
	var p := Puesto.new()
	p.tipo = d[0]
	p.aforo = d[5]
	p.name = "Puesto_%s_%d" % [d[0], get_child_count()]
	add_child(p)
	p.look_at_from_position(Vector3(d[1], 0, d[2]), Vector3(d[3], 0, d[4]))


func _huerto() -> void:
	for i in 4:
		var z := -27.6 + i * 0.9
		_caja(Vector3(4.6, 0.12, 0.5), "surco", Vector3(-18.4, 0, z))
		for k in 7:
			_esfera(0.13, "hoja", Vector3(-20.4 + k * 0.62, 0.2, z), Vector3(1.0, 0.8 + 0.1 * (k % 2), 1.0))
	_caja(Vector3(0.06, 1.0, 0.06), "madera", Vector3(-15.6, 0, -26.2))  # espantapájaros
	_caja(Vector3(0.7, 0.05, 0.05), "madera", Vector3(-15.6, 0.8, -26.2))
	_esfera(0.14, "paja", Vector3(-15.6, 1.1, -26.2))


func _fragua_y_horno() -> void:
	_caja(Vector3(1.7, 0.9, 1.2), "piedra", Vector3(12.5, 0, -27.0), true)  # la fragua
	_caja(Vector3(1.3, 0.06, 0.8), "fuego", Vector3(12.5, 0.9, -27.0))
	_caja(Vector3(0.5, 1.9, 0.5), "piedra", Vector3(13.1, 0, -27.7), true)  # chimenea
	_caja(Vector3(0.5, 0.35, 0.3), "hierro", Vector3(12.5, 0, -25.6))  # el yunque (base y cuerpo)
	_caja(Vector3(0.7, 0.16, 0.26), "hierro", Vector3(12.5, 0.35, -25.6))
	_cil(0.2, 0.5, "madera_osc", Vector3(11.7, 0, -25.7))  # el cubo del temple
	_caja(Vector3(1.7, 0.5, 1.5), "ladrillo", Vector3(16.5, 0, -27.5), true)  # el horno de pan
	_esfera(0.95, "ladrillo", Vector3(16.5, 0.5, -27.5), Vector3(1.0, 0.75, 1.0))
	_caja(Vector3(0.5, 0.35, 0.1), "hollin", Vector3(16.5, 0.18, -26.78))  # la boca


func _estanque() -> void:
	var disco := CylinderMesh.new()
	disco.top_radius = 1.8
	disco.bottom_radius = 1.8
	disco.height = 0.04
	disco.radial_segments = 20
	_pieza(disco, "agua", Vector3(-14.0, 0.02, -26.2))
	for k in 12:  # orilla de piedras
		var a := TAU * k / 12.0
		_esfera(0.2, "piedra", Vector3(-14.0 + cos(a) * 1.85, 0.08, -26.2 + sin(a) * 1.85), Vector3(1.0, 0.6, 1.0))
	_caja(Vector3(0.9, 0.06, 1.7), "madera", Vector3(-14.0, 0.16, -25.0))  # el embarcadero
	for z: float in [-24.3, -25.8]:
		_caja(Vector3(0.08, 0.2, 0.08), "madera_osc", Vector3(-14.4, 0, z))
		_caja(Vector3(0.08, 0.2, 0.08), "madera_osc", Vector3(-13.6, 0, z))


## La cerca es del kit (composición «corral_huerto»); aquí, las ovejas.
func _corral() -> void:
	for pos: Vector2 in [Vector2(-19.2, -19.5), Vector2(-17.8, -18.4), Vector2(-18.6, -20.6)]:  # ovejas quietas
		_esfera(0.26, "lana", Vector3(pos.x, 0.32, pos.y), Vector3(1.2, 0.9, 0.9))
		_esfera(0.1, "madera_osc", Vector3(pos.x + 0.27, 0.34, pos.y), Vector3(1.0, 1.0, 0.9))
		for s: float in [-0.1, 0.1]:
			_caja(Vector3(0.05, 0.14, 0.05), "madera_osc", Vector3(pos.x + s, 0, pos.y + 0.08))
			_caja(Vector3(0.05, 0.14, 0.05), "madera_osc", Vector3(pos.x + s, 0, pos.y - 0.08))


## Las mesas, los taburetes y los barriles son del kit (composición «taberna»); aquí, el cartel.
func _taberna() -> void:
	_caja(Vector3(0.06, 1.3, 0.06), "madera_osc", Vector3(6.2, 0, -25.0))
	_caja(Vector3(0.6, 0.3, 0.05), "madera", Vector3(6.55, 1.0, -25.0))


## Farolillos: postes con una luz emisiva (material, sin luces dinámicas).
func _farolillos() -> void:
	for p: Vector2 in [Vector2(-1.2, -18.4), Vector2(1.2, -26.8), Vector2(-10.5, -22.3), Vector2(10.8, -22.0),
			Vector2(-4.0, -22.4), Vector2(4.0, -22.6), Vector2(15.8, -24.2), Vector2(-17.5, -22.9)]:
		_caja(Vector3(0.06, 1.35, 0.06), "madera_osc", Vector3(p.x, 0, p.y))
		_caja(Vector3(0.18, 0.22, 0.18), "fuego", Vector3(p.x, 1.2, p.y))


## El decorado del kit de poblado (tarea kit-poblado): composiciones de `ComposicionesPoblado` y dónde van aquí.
func _decorado() -> void:
	var kit := KitPoblado.new()
	kit.name = "KitPoblado"
	add_child(kit)
	for c: Array in COMPOSICIONES:
		kit.poner(c[0], c[1], c[2])
	kit.cerrar()
