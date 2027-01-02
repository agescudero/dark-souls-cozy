class_name EscalerasRuinas
extends RefCounted
## Los escalones del santuario. Lo que se pisa sigue siendo la rampa: esto es solo lo que se ve. Cada huella es plana y
## queda a la altura del punto más alto de la rampa que cubre (así el suelo nunca asoma), y con CONTRAHUELLA pequeña el
## pie no se hunde más que un escalón. Cada huella se parte en lajas desiguales. Una malla por escalera.

const CONTRAHUELLA := 0.12  ## m que sube cada escalón
const HOLGURA := 0.02  ## m de la huella por encima de la rampa
const VUELO := 0.04  ## m que asoma la laja sobre el escalón de abajo
const FALDON := 0.3  ## m que baja la laja por debajo de su huella, para que no se le vea el canto
const JUNTA := 0.03
const PIEDRA := Color(0.43, 0.48, 0.47)
const CANTO := Color(0.66, 0.66, 0.58)  ## la nariz del escalón, gastada
const FRENTE := Color(0.2, 0.23, 0.25)  ## la contrahuella


## [forma de MapaRuinas, eje, ancho].
static func tramos() -> Array:
	return [
		[&"bajada", MapaRuinas.BAJADA, 2.7],
		[&"escalinata_1", MapaRuinas.ESCALINATA_1, 3.9],
		[&"rampa", MapaRuinas.RAMPA, MapaRuinas.ANCHO_RAMPA - 0.05],
		[&"escalinata", PackedVector2Array([Vector2(MapaRuinas.ESCALINATA_EJE, 51), Vector2(MapaRuinas.ESCALINATA_EJE, 18)]),
				MapaRuinas.ESCALINATA_X.y - MapaRuinas.ESCALINATA_X.x - 0.05],
	]


const ESCALONES_POR_PASO := 8
const MUESTRAS_POR_PASO := 60  ## puntos del eje que se miden por paso (medir la rampa es lo caro)


## Los pasos del montaje (Tramo.pasos()): por escalera, medir sus escalones y coser las lajas a trozos.
static func pasos(padre: Node3D) -> Array[Callable]:
	var r: Array[Callable] = []
	for t: Array in tramos():
		r.append(func() -> Array[Callable]: return _pasos_de_una(padre, t[0], t[1], t[2]))
	return r


static func _pasos_de_una(padre: Node3D, id: StringName, eje: PackedVector2Array, ancho: float) -> Array[Callable]:
	var medida := _preparar(id, eje)
	var r: Array[Callable] = []
	for desde in range(0, (medida.puntos as PackedVector2Array).size(), MUESTRAS_POR_PASO):
		r.append(_muestrear.bind(id, medida, desde, MUESTRAS_POR_PASO))
	r.append(func() -> Array[Callable]: return _pasos_de_coser(padre, id, _cortar(id, ancho, medida), ancho))
	return r


static func _pasos_de_coser(padre: Node3D, id: StringName, lista: Array, ancho: float) -> Array[Callable]:
	var azar := RandomNumberGenerator.new()
	azar.seed = hash(id)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r: Array[Callable] = []
	for desde in range(0, lista.size(), ESCALONES_POR_PASO):
		r.append(_coser.bind(st, azar, lista.slice(desde, desde + ESCALONES_POR_PASO), ancho))
	r.append(func() -> void:
		var nodo := MeshInstance3D.new()
		nodo.name = "Escalera_%s" % id
		nodo.mesh = st.commit()
		nodo.material_override = material()
		padre.add_child(nodo))
	return r


static func material() -> ShaderMaterial:
	return Recursos.obtener(&"piedra_ruina_mat", func() -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/shaders/piedra_ruina.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		return m)


## Los escalones de un tramo, de abajo arriba: [a la izquierda abajo, a la derecha abajo, a la derecha arriba, a la
## izquierda arriba, altura de la huella].
static func escalones(id: StringName, eje: PackedVector2Array, ancho: float) -> Array:
	var medida := _preparar(id, eje)
	_muestrear(id, medida, 0, (medida.puntos as PackedVector2Array).size())
	return _cortar(id, ancho, medida)


## El eje suavizado y de abajo arriba, en puntos cada 10 cm, con lo que cuesta medir una sola vez.
static func _preparar(id: StringName, eje: PackedVector2Array) -> Dictionary:
	var largo := MapaRuinas.largo_rampa() if id == &"rampa" else 0.0  # es cara: una vez, no en cada muestra
	var base := MapaRuinas.base_rampa() if id == &"rampa" else []
	var linea := _suavizar(eje)
	if _altura(id, linea[0], largo, base) > _altura(id, linea[linea.size() - 1], largo, base):
		linea.reverse()
	var puntos := PackedVector2Array()
	for i in linea.size() - 1:
		var n := ceili(linea[i].distance_to(linea[i + 1]) / 0.1)
		for k in n:
			puntos.append(linea[i].lerp(linea[i + 1], float(k) / n))
	puntos.append(linea[linea.size() - 1])
	var alturas: Array[float] = []
	alturas.resize(puntos.size())
	return {"puntos": puntos, "alturas": alturas, "largo": largo, "base": base}


static func _muestrear(id: StringName, medida: Dictionary, desde: int, cuantos: int) -> void:
	var puntos: PackedVector2Array = medida.puntos
	for i in range(desde, mini(desde + cuantos, puntos.size())):
		medida.alturas[i] = _altura(id, puntos[i], medida.largo, medida.base)


static func _cortar(id: StringName, ancho: float, medida: Dictionary) -> Array:
	var puntos: PackedVector2Array = medida.puntos
	var largo: float = medida.largo
	var base: Array = medida.base
	var bajo := _altura(id, puntos[0], largo, base)
	var alto := _altura(id, puntos[puntos.size() - 1], largo, base)
	var cuantos := ceili((alto - bajo) / CONTRAHUELLA)
	var sube := (alto - bajo) / cuantos
	var cortes := PackedInt32Array()
	var k := 0
	for i in puntos.size():
		var h: float = medida.alturas[i]
		if k == 0 and h > bajo + 0.005:
			cortes.append(maxi(i - 1, 0))
			k = 1
		elif k > 0 and k <= cuantos and h >= bajo + sube * k - 0.001:
			cortes.append(i)
			k += 1
	var res: Array = []
	for c in cortes.size() - 1:
		var a := cortes[c]
		var b := cortes[c + 1]
		var la := _lado(puntos, a) * ancho * 0.5
		var lb := _lado(puntos, b) * ancho * 0.5
		var esquinas := [puntos[a] - la, puntos[a] + la, puntos[b] + lb, puntos[b] - lb]
		var techo := -INF
		for u in 3:
			for v in 2:
				var q: Vector2 = (esquinas[0] as Vector2).lerp(esquinas[1], u / 2.0).lerp(
						(esquinas[3] as Vector2).lerp(esquinas[2], u / 2.0), float(v))
				techo = maxf(techo, _altura(id, q, largo, base))
		# En un codo, las esquinas pueden caer fuera de la rampa y medir otra altura: manda la del eje.
		techo = minf(techo, minf(_altura(id, puntos[b], largo, base) + 0.02, alto))
		res.append([esquinas[0], esquinas[1], esquinas[2], esquinas[3], techo + HOLGURA])
	return res


static func malla(id: StringName, eje: PackedVector2Array, ancho: float) -> ArrayMesh:
	var azar := RandomNumberGenerator.new()
	azar.seed = hash(id)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_coser(st, azar, escalones(id, eje, ancho), ancho)
	return st.commit()


static func _coser(st: SurfaceTool, azar: RandomNumberGenerator, lista: Array, ancho: float) -> void:
	for e: Array in lista:
		var cortes: Array[float] = [0.0]
		var lajas := azar.randi_range(2, 3) if ancho < 3.0 else azar.randi_range(3, 5)
		for n in range(1, lajas):
			cortes.append((n + azar.randf_range(-0.3, 0.3)) / lajas)
		cortes.append(1.0)
		var junta := JUNTA * 0.5 / ancho
		for n in lajas:
			var u0 := cortes[n] + junta
			var u1 := cortes[n + 1] - junta
			var a: Vector2 = (e[0] as Vector2).lerp(e[1], u0)
			var b: Vector2 = (e[0] as Vector2).lerp(e[1], u1)
			var c: Vector2 = (e[3] as Vector2).lerp(e[2], u1)
			var d: Vector2 = (e[3] as Vector2).lerp(e[2], u0)
			var vuela := VUELO + azar.randf_range(-0.02, 0.03)
			a += (a - d).normalized() * vuela
			b += (b - c).normalized() * vuela
			var y: float = e[4] + azar.randf_range(0.0, 0.015)
			var tono := azar.randf_range(0.78, 1.12)
			var na := a.move_toward(d, 0.09)
			var nb := b.move_toward(c, 0.09)
			_cara(st, [_v(na, y), _v(nb, y), _v(c, y), _v(d, y)], PIEDRA * tono, Vector3.UP)
			_cara(st, [_v(a, y), _v(b, y), _v(nb, y), _v(na, y)], CANTO * tono, Vector3.UP)
			var centro := (_v(a, y) + _v(c, y)) * 0.5 + Vector3.DOWN * FALDON * 0.5
			var borde := [a, b, c, d]
			for i in 4:
				var p: Vector2 = borde[i]
				var q: Vector2 = borde[(i + 1) % 4]
				var fuera := (_v(p, y) + _v(q, y)) * 0.5 - centro
				fuera.y = 0.0
				_cara(st, [_v(p, y), _v(q, y), _v(q, y - FALDON), _v(p, y - FALDON)], FRENTE * tono, fuera)


static func _altura(id: StringName, p: Vector2, largo: float, base: Array) -> float:
	if id == &"rampa":
		return 2.5 + 3.0 * clampf(MapaRuinas.recorrido_rampa(p, base) / largo, 0.0, 1.0)
	return MapaRuinas.altura_forma(id, p)



static func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


# Un cuadrilátero plano que mira hacia «fuera» (Godot pinta las caras en sentido horario).
static func _cara(st: SurfaceTool, v: Array, color: Color, fuera: Vector3) -> void:
	var p0: Vector3 = v[0]
	var p1: Vector3 = v[1]
	var p2: Vector3 = v[2]
	var normal := (p1 - p0).cross(p2 - p0)
	if normal.length_squared() < 1e-12:
		normal = (p2 - p0).cross((v[3] as Vector3) - p0)
	if normal.length_squared() < 1e-12:
		return
	normal = normal.normalized()
	if normal.dot(fuera) < 0.0:
		v.reverse()
		normal = -normal
	st.set_normal(normal)
	st.set_color(color)
	for i: int in [0, 2, 1, 0, 3, 2]:
		st.add_vertex(v[i])


static func _lado(puntos: PackedVector2Array, i: int) -> Vector2:
	var t := puntos[mini(i + 3, puntos.size() - 1)] - puntos[maxi(i - 3, 0)]
	return t.normalized().orthogonal()


# Redondea los codos (Chaikin), para que los escalones giren poco a poco; los extremos no se mueven.
static func _suavizar(eje: PackedVector2Array) -> PackedVector2Array:
	var linea := eje.duplicate()
	for vez in 3:
		if linea.size() < 3:
			break
		var nueva := PackedVector2Array([linea[0]])
		for i in linea.size() - 1:
			nueva.append(linea[i].lerp(linea[i + 1], 0.25))
			nueva.append(linea[i].lerp(linea[i + 1], 0.75))
		nueva.append(linea[linea.size() - 1])
		linea = nueva
	return linea
