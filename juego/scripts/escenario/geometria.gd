class_name Geometria
extends Object
## Mallas del escenario hechas por código (funciones estáticas puras: no guardan nada). Quien las use las
## reparte desde una caché (Nivel y Decorado tienen la suya: son @tool y en el editor no hay autoloads).
## Ojo: Decorado no puede usar Nivel (ni al revés por dos caminos): dos scripts que se nombran el uno al otro no se
## liberan al cerrar (fuga). Lo que comparten va aquí.


## Le dice al sombreador del escenario (arte/shaders/escenario.gdshader) dónde está el borde de arriba y la base de esta malla, qué la cubre y su tono.
static func marcar(mi: MeshInstance3D, tope: float, base: float, cubierta: float, semilla: String) -> void:
	mi.set_instance_shader_parameter(&"tope", tope)
	mi.set_instance_shader_parameter(&"base", base)
	mi.set_instance_shader_parameter(&"cubierta", cubierta)
	mi.set_instance_shader_parameter(&"tono", float(hash(semilla) % 200) / 100.0 - 1.0)




## Caja con los cantos biselados: las aristas atrapan la luz y la piedra deja de parecer cartón.
## Normales planas por cara (bisel nítido, estilo low-poly).
static func caja_biselada(tam: Vector3, bisel: float) -> ArrayMesh:
	var h := tam * 0.5
	var b := minf(bisel, minf(h.x, minf(h.y, h.z)) * 0.9)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Para cada esquina (signos sx, sy, sz), el punto que toca cada una de las tres caras (ver _esquina).
	for e: float in [-1.0, 1.0]:
		# caras
		_poligono(st, [_esquina(Vector3(e, -1, -1), h, b, 0), _esquina(Vector3(e, 1, -1), h, b, 0), _esquina(Vector3(e, 1, 1), h, b, 0), _esquina(Vector3(e, -1, 1), h, b, 0)])
		_poligono(st, [_esquina(Vector3(-1, e, -1), h, b, 1), _esquina(Vector3(1, e, -1), h, b, 1), _esquina(Vector3(1, e, 1), h, b, 1), _esquina(Vector3(-1, e, 1), h, b, 1)])
		_poligono(st, [_esquina(Vector3(-1, -1, e), h, b, 2), _esquina(Vector3(1, -1, e), h, b, 2), _esquina(Vector3(1, 1, e), h, b, 2), _esquina(Vector3(-1, 1, e), h, b, 2)])
		for f: float in [-1.0, 1.0]:
			# aristas: a lo largo de Z (entre caras X e Y), de X (entre Y y Z) y de Y (entre X y Z)
			_poligono(st, [_esquina(Vector3(e, f, -1), h, b, 0), _esquina(Vector3(e, f, 1), h, b, 0), _esquina(Vector3(e, f, 1), h, b, 1), _esquina(Vector3(e, f, -1), h, b, 1)])
			_poligono(st, [_esquina(Vector3(-1, e, f), h, b, 1), _esquina(Vector3(1, e, f), h, b, 1), _esquina(Vector3(1, e, f), h, b, 2), _esquina(Vector3(-1, e, f), h, b, 2)])
			_poligono(st, [_esquina(Vector3(e, -1, f), h, b, 0), _esquina(Vector3(e, 1, f), h, b, 0), _esquina(Vector3(e, 1, f), h, b, 2), _esquina(Vector3(e, -1, f), h, b, 2)])
			for g: float in [-1.0, 1.0]:
				var s := Vector3(e, f, g)
				_poligono(st, [_esquina(s, h, b, 0), _esquina(s, h, b, 1), _esquina(s, h, b, 2)])
	return st.commit()


## Punto de la esquina de signos «s» que toca la cara del eje «eje» (0 X, 1 Y, 2 Z): en ese eje llega al borde;
## en los otros dos se queda a «b» del borde (el bisel).
static func _esquina(s: Vector3, h: Vector3, b: float, eje: int) -> Vector3:
	var p := s * (h - Vector3.ONE * b)
	p[eje] = s[eje] * h[eje]
	return p


## Añade un polígono convexo con su normal plana, orientado hacia fuera (la caja está centrada en el origen).
static func _poligono(st: SurfaceTool, pts: Array) -> void:
	var c := Vector3.ZERO
	for q: Vector3 in pts:
		c += q
	c /= pts.size()
	var n := (pts[1] - pts[0] as Vector3).cross(pts[2] - pts[0] as Vector3).normalized()
	if n.dot(c) < 0.0:
		pts.reverse()
		n = -n
	st.set_normal(n)
	for i in range(1, pts.size() - 1):
		# Godot pinta las caras con los vértices en sentido horario vistos desde fuera
		st.add_vertex(pts[0])
		st.add_vertex(pts[i + 1])
		st.add_vertex(pts[i])


## Roca baja y facetada: una esfera de pocos lados, aplastada y con los vértices desplazados al azar.
static func roca(semilla: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var esfera := SphereMesh.new()
	esfera.radial_segments = 7
	esfera.rings = 4
	var arr := esfera.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var desplaz := {}  # mismo punto, mismo desplazamiento (si no, se abren grietas en las costuras)
	for i in v.size():
		var k := Vector3i((v[i] * 1000.0).round())
		if not desplaz.has(k):
			desplaz[k] = Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(0.75, 1.15), rng.randf_range(0.8, 1.2))
		v[i] = v[i] * (desplaz[k] as Vector3) * Vector3(1.0, 0.6, 1.0)
		v[i].y = maxf(v[i].y, -0.05)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for i in range(0, idx.size(), 3):
		var a := v[idx[i]]
		var b := v[idx[i + 1]]
		var c := v[idx[i + 2]]
		if (c - a).cross(b - a).length_squared() < 1e-10:
			continue  # los polos de la esfera traen triángulos sin área: dejarían aristas sueltas
		st.set_normal((c - a).cross(b - a).normalized())
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)
	return st.commit()


## Mata de hierba: hojas finas en abanico (triángulos alargados), de «alto» metros.
static func mata(alto: float, hojas: int, semilla: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in hojas:
		var ang := TAU * i / hojas + rng.randf_range(-0.3, 0.3)
		var dir := Vector3(cos(ang), 0, sin(ang))
		var lado := dir.cross(Vector3.UP) * rng.randf_range(0.018, 0.03)
		var h := alto * rng.randf_range(0.6, 1.0)
		var punta := dir * h * rng.randf_range(0.25, 0.5) + Vector3.UP * h
		var base := dir * 0.02
		st.set_normal((Vector3.UP + dir * 0.5).normalized())
		st.add_vertex(base - lado)
		st.add_vertex(punta)
		st.add_vertex(base + lado)
	return st.commit()


## Florecilla: cuatro pétalos en cruz sobre un tallo corto (blanca o rosa según el material).
static func flor() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := 0.07
	st.set_normal(Vector3.UP)
	for i in 4:
		var a := TAU * i / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		var l := d.cross(Vector3.UP)
		var c := Vector3(0, y, 0)
		st.add_vertex(c)
		st.add_vertex(c + d * 0.035 + l * 0.018)
		st.add_vertex(c + d * 0.035 - l * 0.018)
	st.add_vertex(Vector3(-0.004, 0, 0))
	st.add_vertex(Vector3(0, y, 0))
	st.add_vertex(Vector3(0.004, 0, 0))
	return st.commit()


## Grano y relieve por código en un material normal (vasijas, cajas, árboles), proyectados desde los ejes: la misma
## receta que los personajes (arte/importar_personaje.gd, que no se puede usar en el juego por ser del editor).
## «escala»: repeticiones por metro de la capa base; la de detalle va a 4,5 veces eso.
static func con_grano(mat: StandardMaterial3D, escala: float, relieve: float, mundo := false) -> void:
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.albedo_texture = load("res://arte/texturas/grano.png")
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = mundo
	mat.uv1_scale = Vector3.ONE * escala
	mat.normal_enabled = relieve > 0.0
	mat.normal_texture = load("res://arte/texturas/relieve_n.png")
	mat.normal_scale = relieve
	mat.detail_enabled = true
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.detail_albedo = load("res://arte/texturas/poro.png")
	mat.detail_normal = mat.normal_texture
	mat.uv2_triplanar = true
	mat.uv2_world_triplanar = mundo
	mat.uv2_scale = Vector3.ONE * escala * 4.5


# --- Distancias en el plano (x, z): las usan los mapas de los tramos ------------------------------------

static func distancia_segmento(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## Distancia con signo a un polígono: > 0 dentro.
static func distancia_poligono(p: Vector2, poli: PackedVector2Array) -> float:
	var d := INF
	for i in poli.size():
		d = minf(d, distancia_segmento(p, poli[i], poli[(i + 1) % poli.size()]))
	return d if Geometry2D.is_point_in_polygon(p, poli) else -d


static func distancia_polilinea(p: Vector2, linea: PackedVector2Array) -> float:
	var d := INF
	for i in linea.size() - 1:
		d = minf(d, distancia_segmento(p, linea[i], linea[i + 1]))
	return d


## Distancia con signo (> 0 dentro) a una «forma» de los mapas de tramo: [id, tipo, datos, ancho o radio, suelo], con
## tipo «camino» (polilínea con ancho), «claro» (disco) o polígono.
static func distancia_forma(f: Array, p: Vector2) -> float:
	match f[1]:
		&"camino":
			return float(f[3]) * 0.5 - distancia_polilinea(p, f[2])
		&"claro":
			return float(f[3]) - p.distance_to(f[2])
	return distancia_poligono(p, f[2])


## El rectángulo que encierra una forma.
static func caja_forma(f: Array) -> Rect2:
	if f[1] == &"claro":
		return Rect2(f[2] as Vector2, Vector2.ZERO).grow(float(f[3]))
	var pts: PackedVector2Array = f[2]
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r.grow(float(f[3]) * 0.5)
