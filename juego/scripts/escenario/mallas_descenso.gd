class_name MallasDescenso
extends RefCounted
## Mallas por código del aspecto definitivo del tramo 5 (tarea t5-atmosfera): la roca facetada que viste las cajas de
## los cortes y de las piedras que se pisan, las matas de la orla y la maraña de las zarzas. Puras y deterministas. Solo
## dibujan: las colisiones son de quien las usa.

const CARA := 0.5  ## m de lado, más o menos, de cada faceta
const HONDO := 0.28  ## m que puede meterse una cara lateral de la roca (nunca sale de la caja: se pisa lo que se ve)
const HONDO_CIMA := 0.16  ## m que se mete el canto de arriba
const LADO_ROCA := Color("5f594f")


## Una caja de «tam» centrada en el origen, hecha de roca: caras rotas hacia dentro, estratos y la cima plana, a ras, del
## color «cima».
static func roca(tam: Vector3, semilla: int, cima: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var n := Vector3i(maxi(1, roundi(tam.x / CARA)), maxi(1, roundi(tam.y / CARA)), maxi(1, roundi(tam.z / CARA)))
	# Cada cara: [eje fijo, lado (-1/+1), eje u, eje v].
	for cara: Array in [[0, -1, 2, 1], [0, 1, 2, 1], [2, -1, 0, 1], [2, 1, 0, 1], [1, 1, 0, 2]]:
		var fijo: int = cara[0]
		var u: int = cara[2]
		var v: int = cara[3]
		var fuera := Vector3.ZERO
		fuera[fijo] = cara[1]
		for i in n[u]:
			for j in n[v]:
				var q: Array[Vector3] = []
				for esquina: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					var p := Vector3.ZERO
					p[fijo] = tam[fijo] * 0.5 * float(cara[1])
					p[u] = tam[u] * (float(i + esquina.x) / n[u] - 0.5)
					p[v] = tam[v] * (float(j + esquina.y) / n[v] - 0.5)
					q.append(_romper(p, tam, semilla))
				for t: Array in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
					var tono := azar.randf_range(0.95, 1.05) if fijo == 1 else azar.randf_range(0.78, 1.18)
					var color := cima if fijo == 1 else LADO_ROCA
					if fijo != 1:  # estratos: franjas más claras y más oscuras según la altura
						tono *= 1.0 + 0.14 * sin((t[0] as Vector3).y * 6.5 + semilla)
					_tri(st, t[0], t[1], t[2], fuera, Color(color.r * tono, color.g * tono, color.b * tono))
	return st.commit()


## El mismo punto se rompe igual desde cualquiera de sus caras: no se abren grietas.
static func _romper(p: Vector3, tam: Vector3, semilla: int) -> Vector3:
	var k := Vector3i((p * 100.0).round())
	var azar := float(absi(hash([k, semilla])) % 1000) / 999.0
	var azar2 := float(absi(hash([semilla, k])) % 1000) / 999.0
	var arriba := p.y > tam.y * 0.5 - 0.01
	var hondo := HONDO_CIMA if arriba else HONDO
	if absf(absf(p.x) - tam.x * 0.5) < 0.01 and absf(absf(p.z) - tam.z * 0.5) < 0.01:
		hondo *= 1.7  # las esquinas, más: la piedra deja de parecer una caja
	for eje: int in [0, 2]:
		if absf(absf(p[eje]) - tam[eje] * 0.5) < 0.01:
			p[eje] -= signf(p[eje]) * minf(hondo * (azar if eje == 0 else azar2), tam[eje] * 0.2)
	if not arriba and p.y > -tam.y * 0.5 + 0.01:
		p.y += (azar2 - 0.5) * 0.2
	return p


static func material_roca() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 1.0
	Geometria.con_grano(m, 0.8, 0.9)
	return m


## Una mata baja: hojas sueltas mirando hacia fuera sobre una media esfera de radio 0,5.
static func mata(semilla: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	for i in 80:
		var fuera := Vector3(azar.randf_range(-1, 1), azar.randf_range(0.05, 1), azar.randf_range(-1, 1)).normalized()
		var centro := fuera * azar.randf_range(0.28, 0.5)
		var u := fuera.cross(Vector3(azar.randf_range(-1, 1), azar.randf_range(-1, 1), azar.randf_range(-1, 1))).normalized()
		var v := fuera.cross(u)
		var tono := azar.randf_range(0.7, 1.25) * (0.6 + 0.6 * centro.y)
		_tri(st, centro + u * 0.17, centro - u * 0.08 + v * 0.09, centro - u * 0.08 - v * 0.09, fuera + Vector3.UP,
				Color(0.17 * tono, 0.3 * tono, 0.2 * tono))
	return st.commit()


static func material_mata() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	return m


## Maraña seca: ramas que salen del suelo, se abren, se doblan y llevan pinchos. «ramas» varas dentro de radio «r».
static func zarza(r: float, alto: float, ramas: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var azar := RandomNumberGenerator.new()
	azar.seed = 11
	for i in ramas:
		var pie := Vector2.from_angle(azar.randf() * TAU) * sqrt(azar.randf()) * r * 0.7
		var p := Vector3(pie.x, azar.randf_range(0.0, alto * 0.25), pie.y)
		var rumbo := Vector2.from_angle(azar.randf() * TAU)
		var sube := azar.randf_range(0.5, 1.3)
		var grueso := azar.randf_range(0.03, 0.05)
		for tramo in 3:
			var dir := Vector3(rumbo.x, sube, rumbo.y).normalized()
			var q := p + dir * azar.randf_range(0.28, 0.45)
			q.y = clampf(q.y, 0.03, alto)
			var plano := Vector2(q.x, q.z).limit_length(r)
			q = Vector3(plano.x, q.y, plano.y)
			_vara(st, p, q, grueso, grueso * 0.6, Color("5a4632") * azar.randf_range(0.75, 1.2))
			for k in 2:  # pinchos
				var base := p.lerp(q, azar.randf_range(0.2, 0.9))
				var lado := dir.cross(Vector3(azar.randf_range(-1, 1), azar.randf_range(-1, 1), azar.randf_range(-1, 1))).normalized()
				_vara(st, base, base + lado * 0.1, grueso * 0.45, 0.002, Color("7a654a"))
			p = q
			grueso *= 0.6
			sube -= azar.randf_range(0.5, 0.9)  # la punta se vence
			rumbo = rumbo.rotated(azar.randf_range(-0.9, 0.9))
	return st.commit()


## Un prisma de tres caras de «a» a «b».
static func _vara(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float, color: Color) -> void:
	var y := b - a
	if y.length_squared() < 1e-6:
		return
	y = y.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	for i in 3:
		var u := x * cos(TAU * i / 3.0) + z * sin(TAU * i / 3.0)
		var w := x * cos(TAU * (i + 1) / 3.0) + z * sin(TAU * (i + 1) / 3.0)
		var fuera := (u + w).normalized()
		_tri(st, a + u * ra, a + w * ra, b + w * rb, fuera, color)
		_tri(st, a + u * ra, b + w * rb, b + u * rb, fuera, color)


## Un triángulo plano que mira hacia «fuera» (en Godot la cara de delante va en sentido horario).
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, fuera: Vector3, color: Color) -> void:
	var normal := (c - a).cross(b - a)
	if normal.dot(fuera) < 0.0:
		var t := b
		b = c
		c = t
		normal = -normal
	st.set_normal(normal.normalized())
	st.set_color(color)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
