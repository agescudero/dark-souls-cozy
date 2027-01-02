class_name VegetacionDescenso
extends Vegetacion
## El suelo que dibuja la bajada del tramo 5 (tarea t5-atmosfera), porque la cámara ortográfica aplana la pendiente:
## regueros secos que siguen la máxima pendiente, hierba peinada ladera abajo y raíces cruzadas a ras. Sin colisión. Los
## datos, en MapaDescensoAtmosfera. Tipa a su padre como Tramo, nunca TramoDescenso (ciclo entre scripts).

const PASO := 0.4  ## m entre secciones de un reguero
const CELDA_HIERBA := 0.6  ## m: rejilla de las matas
const FILAS_POR_PASO := 4  ## filas de matas por paso del montaje (≈ 4 ms)
const BANDA := 30.0  ## m de z de cada MultiMesh de hierba: para que la cámara descarte lo que no ve
const DESNIVEL := 0.15  ## m: entre dos puntos contiguos más que esto es un corte, no una ladera

var regueros: MeshInstance3D
var matas := 0  ## cuántas de hierba (las pruebas)
var _grava: Array[Transform3D] = []
var _manchas := FastNoiseLite.new()
var _tramo: Tramo
var _bandas := {}  ## banda → matas sorteadas, hasta que se dibujan


## Los pasos del montaje (Tramo.pasos()), ya colgado del tramo: la hierba, por filas.
func pasos() -> Array[Callable]:
	_tramo = get_parent() as Tramo
	_rng.seed = 55
	_manchas.seed = 12
	_manchas.frequency = 1.0
	var r: Array[Callable] = [_regueros]
	var z := MapaDescenso.MAPA.position.y
	var filas := PackedFloat32Array()
	while z < MapaDescenso.MAPA.end.y:
		filas.append(z)
		z += CELDA_HIERBA
	for desde in range(0, filas.size(), FILAS_POR_PASO):
		r.append(_sortear_hierba.bind(filas.slice(desde, desde + FILAS_POR_PASO)))
	r.append(_hierba)
	r.append(_raices)
	return r


func _suelo(p: Vector2) -> float:
	return _tramo.altura(p)


func _es_corte(p: Vector2) -> bool:
	var h := _suelo(p)
	return absf(_suelo(p + Vector2(0.3, 0)) - h) > DESNIVEL or absf(_suelo(p - Vector2(0.3, 0)) - h) > DESNIVEL \
			or absf(_suelo(p + Vector2(0, 0.3)) - h) > DESNIVEL or absf(_suelo(p - Vector2(0, 0.3)) - h) > DESNIVEL


func _en_el_agua(p: Vector2, margen: float) -> bool:
	var w := MapaDescenso.agua_en(p)
	return w.x < w.z + margen or MapaDescenso.AGUA_VADO.grow(margen).has_point(p)


func _regueros() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for datos: Array in MapaDescensoAtmosfera.REGUEROS:
		var puntos := _bajar(datos[0], datos[1])
		if puntos.size() < 3:
			continue
		var ancho := _rng.randf_range(0.65, 0.95)
		_cinta(st, puntos, ancho)
		for k in 2:  # dos brazos que se le juntan, uno por cada lado: la V apunta cuesta abajo
			var i := puntos.size() * (k + 1) / 3
			if i < 1:
				continue
			var p := puntos[i]
			var abajo := MapaDescensoAtmosfera.ladera_abajo(p)
			var lado := abajo.orthogonal() * (1.0 if k == 0 else -1.0)
			var brazo := PackedVector2Array([p + lado * 1.5 - abajo * 1.6, p + lado * 1.0 - abajo * 1.2,
					p + lado * 0.55 - abajo * 0.75, p + lado * 0.2 - abajo * 0.35, p])
			_cinta(st, brazo, ancho * 0.5)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	regueros = MeshInstance3D.new()
	regueros.name = "Regueros"
	regueros.mesh = st.commit()
	regueros.material_override = m
	regueros.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(regueros)
	var canto := StandardMaterial3D.new()
	canto.albedo_color = Color("6f675c")
	canto.roughness = 1.0
	_multi("Grava", Geometria.roca(19), canto, _grava)


## El recorrido de un reguero: ladera abajo, serpenteando, hasta donde se acabe lo pisable o haya un corte.
func _bajar(desde: Vector2, largo: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	var p := desde
	var fase := _rng.randf() * TAU
	for i in int(largo / PASO):
		if _tramo.transitable(p) < 0.0 or _es_corte(p) or _en_el_agua(p, 0.1):
			break
		puntos.append(p)
		p += MapaDescensoAtmosfera.ladera_abajo(p).rotated(sin(fase + i * 0.55) * 0.5 + _rng.randf_range(-0.25, 0.25)) * PASO
	return puntos


## Una franja de borde a borde transparente, oscura en el centro, que nace fina y se abre ladera abajo.
func _cinta(st: SurfaceTool, puntos: PackedVector2Array, ancho: float) -> void:
	var n := puntos.size()
	var filas: Array[Array] = []
	for i in n:
		var dir := (puntos[mini(i + 1, n - 1)] - puntos[maxi(i - 1, 0)]).normalized()
		var t := float(i) / (n - 1)
		var medio := ancho * 0.5 * lerpf(0.35, 1.0, minf(t * 2.0, 1.0)) * (1.0 - 0.5 * maxf(0.0, t - 0.8) * 5.0)
		var fila: Array[Vector3] = []
		for lado: float in [-1.0, 0.0, 1.0]:
			var q := puntos[i] + dir.orthogonal() * medio * lado
			fila.append(Vector3(q.x, _suelo(q) + 0.015, q.y))
		filas.append(fila)
		if _rng.randf() < 0.7:  # cantos que ha ido dejando el agua
			var c := puntos[i] + dir.orthogonal() * _rng.randf_range(-0.8, 0.8) * medio
			var g := _rng.randf_range(0.06, 0.15)
			_grava.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled_local(Vector3(g, g * 0.55, g)),
					Vector3(c.x, _suelo(c) + g * 0.12, c.y)))
	for i in n - 1:
		for c in 2:
			var alfa := [0.0, 0.6, 0.0]
			for v: Array in [[i, c], [i + 1, c], [i, c + 1], [i, c + 1], [i + 1, c], [i + 1, c + 1]]:
				st.set_color(Color(0.07, 0.05, 0.035, alfa[v[1]]))
				st.add_vertex(filas[v[0]][v[1]])


func _sortear_hierba(filas: PackedFloat32Array) -> void:
	var zona := MapaDescenso.MAPA
	for z: float in filas:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, z) + Vector2(_rng.randf(), _rng.randf()) * CELDA_HIERBA
			x += CELDA_HIERBA
			var s := _tramo.transitable(p)
			if s < -2.0 or MapaDescenso.distancia_arcana(p) < 0.5 or MapaDescensoAtmosfera.en_hondonada(p) and s < -0.3 \
					or _en_el_agua(p, 0.5) or _es_corte(p):
				continue
			var densidad := MapaDescensoAtmosfera.HIERBA_LADERA
			if s >= -0.1:
				densidad = MapaDescensoAtmosfera.HIERBA_ANCHA if MapaDescenso.forma_en(p)[0] in MapaDescensoAtmosfera.FORMAS_ANCHAS \
						else MapaDescensoAtmosfera.HIERBA
			var cuesta := MapaDescensoAtmosfera.ladera_abajo(p)
			if _manchas.get_noise_2d(p.dot(cuesta.orthogonal()) * MapaDescensoAtmosfera.MANCHA_HIERBA.x,
					p.dot(cuesta) * MapaDescensoAtmosfera.MANCHA_HIERBA.y) < MapaDescensoAtmosfera.MANCHA_DESDE:
				continue
			if _rng.randf() > densidad * CELDA_HIERBA * CELDA_HIERBA:
				continue
			var abajo := MapaDescensoAtmosfera.ladera_abajo(p).rotated(_rng.randf_range(-0.2, 0.2))
			var t := _rng.randf_range(0.75, 1.3)
			var base := Basis(Vector3.UP, -abajo.angle()).scaled_local(Vector3(t, t, t))
			var banda := int(p.y / BANDA)
			if not _bandas.has(banda):
				_bandas[banda] = [] as Array[Transform3D]
			(_bandas[banda] as Array[Transform3D]).append(Transform3D(base, Vector3(p.x, _suelo(p), p.y)))
			matas += 1


func _hierba() -> void:
	var malla: Mesh = Recursos.obtener(&"descenso_hierba", _malla_hierba)
	var material: StandardMaterial3D = Recursos.obtener(&"descenso_hierba_mat", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		return m)
	for banda: int in _bandas:
		_multi("Hierba%d" % banda, malla, material, _bandas[banda])
	_bandas.clear()


## Una mata peinada: briznas que salen de un punto y se tumban hacia +X (ladera abajo al colocarla), oscuras en el pie.
static func _malla_hierba() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var azar := RandomNumberGenerator.new()
	azar.seed = 3
	for i in 7:
		var pie := Vector3(azar.randf_range(-0.09, 0.09), 0.0, azar.randf_range(-0.12, 0.12))
		var punta := pie + Vector3(azar.randf_range(0.3, 0.55), azar.randf_range(0.04, 0.11), azar.randf_range(-0.07, 0.07))
		st.set_color(Color(0.13, 0.15, 0.09))
		st.add_vertex(pie + Vector3(0, 0, 0.018))  # en este orden la brizna mira al cielo
		st.add_vertex(pie + Vector3(0, 0, -0.018))
		st.set_color(Color(0.33, 0.32, 0.19))
		st.add_vertex(punta)
	return st.commit()


func _raices() -> void:
	var copias: Array[Transform3D] = []
	for datos: Array in MapaDescensoAtmosfera.RAICES:
		var a: Vector2 = datos[0]
		var b: Vector2 = datos[1]
		var radio := _rng.randf_range(0.14, 0.2)
		var puntos: Array[Vector3] = []
		for i in 7:
			var t := i / 6.0
			var q := a.lerp(b, t) + (b - a).orthogonal().normalized() * sin(t * 7.0 + a.x) * 0.35
			puntos.append(Vector3(q.x, _suelo(q) - radio * 0.5, q.y))  # medio enterrada
		_tubo(copias, puntos, radio)
	_multi("Raices", Recursos.obtener(&"veg_descenso_tramo", _malla_tramo), _material_madera(), copias)
