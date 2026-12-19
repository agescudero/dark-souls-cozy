class_name PobladoAldea
extends Node3D
## El poblado de la demo (tarea mejorar-aldeanos): lo que rodea a las casas y al pozo de `Nivel`. Pone, con primitivas y
## colores sin textura, los sitios donde trabajan los vecinos (huerto, leñera, fragua, horno, estanque, corral, taberna,
## mercadillo, bancos, garitas) y los `Puesto` que ocupan, más `VidaAldea`, que los reparte. Coordenadas del mundo (el
## nodo va en el origen). Solo lo grande choca (fragua, horno, mesas, puestos del mercado, tajo); lo bajo se pisa.

const COLORES := {
	"tierra": Color("56452f"), "surco": Color("43321f"), "madera": Color("7a5a3c"), "madera_osc": Color("4e3826"),
	"piedra": Color("8a867c"), "hollin": Color("2c2a2a"), "hierro": Color("4b4e55"), "agua": Color("3b5f6e"),
	"paja": Color("b79a58"), "hoja": Color("5f7a38"), "lana": Color("d8d2c4"), "toldo_a": Color("9c4a3a"),
	"toldo_b": Color("4f6d86"), "ladrillo": Color("a2603f"), "fuego": Color("ff9a3c"),
}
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
	_lenera()
	_fragua_y_horno()
	_estanque()
	_corral()
	_taberna()
	_mercadillo()
	_farolillos()
	for p: Array in PUESTOS:
		_puesto(p)
		if p[0] == &"banco":
			_banco(Vector3(p[1], 0, p[2]), Vector3(p[3], 0, p[4]))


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


## Banco de madera (sin choque: se sientan en él) con el respaldo detrás de quien se sienta.
func _banco(pos: Vector3, mira: Vector3) -> void:
	var dir := ((mira - pos) * Vector3(1, 0, 1)).normalized()
	var giro := rad_to_deg(atan2(-dir.z, dir.x))  # el eje X de la caja, a lo largo del banco
	var lado := Vector3(-dir.z, 0, dir.x)
	_caja(Vector3(1.1, 0.06, 0.34), "madera", pos + Vector3(0, 0.14, 0), false, giro)
	_caja(Vector3(1.1, 0.3, 0.05), "madera_osc", pos - dir * 0.19 + Vector3(0, 0.14, 0), false, giro)
	for s: float in [-0.45, 0.45]:
		_caja(Vector3(0.06, 0.14, 0.3), "madera_osc", pos + lado * s, false, giro)


func _huerto() -> void:
	for i in 4:
		var z := -27.6 + i * 0.9
		_caja(Vector3(4.6, 0.12, 0.5), "surco", Vector3(-18.4, 0, z))
		for k in 7:
			_esfera(0.13, "hoja", Vector3(-20.4 + k * 0.62, 0.2, z), Vector3(1.0, 0.8 + 0.1 * (k % 2), 1.0))
	_caja(Vector3(0.06, 1.0, 0.06), "madera", Vector3(-15.6, 0, -26.2))  # espantapájaros
	_caja(Vector3(0.7, 0.05, 0.05), "madera", Vector3(-15.6, 0.8, -26.2))
	_esfera(0.14, "paja", Vector3(-15.6, 1.1, -26.2))


func _lenera() -> void:
	_cil(0.32, 0.38, "madera_osc", Vector3(-14.5, 0, -18.5), true)  # el tajo
	_caja(Vector3(0.1, 0.5, 0.06), "madera", Vector3(-14.5, 0.38, -18.55)).rotation_degrees.z = 20.0  # el hacha clavada
	for fila in 3:  # la pila de leña
		for k in 4 - fila:
			var c := _cil(0.11, 1.0, "madera", Vector3(-12.6 + k * 0.24 + fila * 0.12, 0.11 + fila * 0.2, -18.6), false, 7)
			c.rotation_degrees.x = 90.0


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


func _corral() -> void:
	var x0 := -20.4
	var x1 := -16.6
	var z0 := -21.4
	var z1 := -17.6
	for lado: Array in [[Vector3(x0, 0, z0), Vector3(x1, 0, z0)], [Vector3(x0, 0, z1), Vector3(x1, 0, z1)],
			[Vector3(x0, 0, z0), Vector3(x0, 0, z1)], [Vector3(x1, 0, z0), Vector3(x1, 0, z1)]]:
		var a: Vector3 = lado[0]
		var b: Vector3 = lado[1]
		var largo := a.distance_to(b)
		var dir := (b - a) / largo
		var giro := rad_to_deg(atan2(-dir.z, dir.x))
		for alto: float in [0.45, 0.22]:
			_caja(Vector3(largo, 0.07, 0.05), "madera", (a + b) / 2.0 + Vector3(0, alto, 0), false, giro)
		for k in int(largo / 0.8) + 1:
			_caja(Vector3(0.07, 0.6, 0.07), "madera_osc", a + dir * minf(k * 0.8, largo))
	for pos: Vector2 in [Vector2(-19.2, -19.5), Vector2(-17.8, -18.4), Vector2(-18.6, -20.6)]:  # ovejas quietas
		_esfera(0.26, "lana", Vector3(pos.x, 0.32, pos.y), Vector3(1.2, 0.9, 0.9))
		_esfera(0.1, "madera_osc", Vector3(pos.x + 0.27, 0.34, pos.y), Vector3(1.0, 1.0, 0.9))
		for s: float in [-0.1, 0.1]:
			_caja(Vector3(0.05, 0.14, 0.05), "madera_osc", Vector3(pos.x + s, 0, pos.y + 0.08))
			_caja(Vector3(0.05, 0.14, 0.05), "madera_osc", Vector3(pos.x + s, 0, pos.y - 0.08))


func _taberna() -> void:
	for p: Vector2 in [Vector2(7.6, -27.0), Vector2(9.6, -27.0), Vector2(8.6, -23.6)]:
		_caja(Vector3(1.0, 0.04, 0.6), "madera", Vector3(p.x, 0.62, p.y))
		_caja(Vector3(0.9, 0.62, 0.5), "madera_osc", Vector3(p.x, 0, p.y), true)
		for s: float in [-0.7, 0.7]:
			_cil(0.14, 0.28, "madera", Vector3(p.x + s, 0, p.y), false, 8)  # taburetes
	_caja(Vector3(0.06, 1.3, 0.06), "madera_osc", Vector3(6.2, 0, -25.0))  # el cartel
	_caja(Vector3(0.6, 0.3, 0.05), "madera", Vector3(6.55, 1.0, -25.0))
	for k in 3:  # barriles
		_cil(0.24, 0.5, "madera_osc", Vector3(10.9 + k * 0.1, 0, -23.2 - k * 0.45), true, 10)


func _mercadillo() -> void:
	for i in 2:
		var x := 15.0 + i * 3.0
		_caja(Vector3(1.8, 0.55, 0.7), "madera_osc", Vector3(x, 0, -23.0), true)  # mostrador
		for s: float in [-0.85, 0.85]:
			_caja(Vector3(0.06, 1.5, 0.06), "madera", Vector3(x + s, 0, -23.35))
		_caja(Vector3(2.1, 0.05, 1.1), "toldo_a" if i == 0 else "toldo_b", Vector3(x, 1.5, -23.1)).rotation_degrees.x = -10.0
		for k in 4:  # género: cajas y sacos
			_caja(Vector3(0.28, 0.14, 0.25), "paja" if k % 2 == 0 else "hoja", Vector3(x - 0.6 + k * 0.4, 0.55, -23.0))
	for k in 3:  # cestos junto al puesto
		_cil(0.22, 0.4, "madera_osc", Vector3(13.3, 0, -22.2 + 0.5 * k), false, 8)


## Farolillos: postes con una luz emisiva (material, sin luces dinámicas).
func _farolillos() -> void:
	for p: Vector2 in [Vector2(-1.2, -18.4), Vector2(1.2, -26.8), Vector2(-10.5, -22.3), Vector2(10.8, -22.0),
			Vector2(-4.0, -22.4), Vector2(4.0, -22.6), Vector2(15.8, -24.2), Vector2(-17.5, -22.9)]:
		_caja(Vector3(0.06, 1.35, 0.06), "madera_osc", Vector3(p.x, 0, p.y))
		_caja(Vector3(0.18, 0.22, 0.18), "fuego", Vector3(p.x, 1.2, p.y))
