class_name ConstructorTerreno
extends RefCounted
## El suelo de un tramo: el terreno y los límites invisibles.
##
## Cómo se hace: una rejilla de vértices cada 0,5 m sobre el dibujo del tramo y su margen. En cada vértice se mide la
## altura y la «distancia con signo» a lo transitable, compuestas con las de los vecinos (NivelPorTramos.muestra). La
## altura da la forma; la distancia se guarda en el color del vértice para que el sombreador pinte tierra en el camino y
## musgo fuera. Los límites invisibles se levantan donde esa distancia vale 0, con «marching squares» (cuadrados que
## marchan): en cada celda de la rejilla, según qué esquinas están dentro y cuáles fuera, se traza el trozo de borde que
## la cruza. Cada celda la construye un solo tramo (NivelPorTramos.dueno): sin suelos ni límites dobles.
##
## La rejilla trabaja en coordenadas del mundo (los vértices de dos tramos vecinos coinciden) y los nodos que crea,
## en las del tramo.

const CELDA := 0.5  ## m: lado de la rejilla
const ALTO_MURO := 4.0  ## m por encima del suelo de los límites invisibles (un salto sube 0,94)
const CARAS_POR_FORMA := 8000  ## triángulos del choque del suelo por forma (≈ 4 ms al prepararla)
const SOLAPE_HUECO := 0.25  ## m que un hueco cuenta como pisable para los límites: sin pared en sus bordes

var _tramo: Tramo
var _suelo: StaticBody3D
# Rejilla: (nx + 1) × (nz + 1) vértices desde «_origen» (mundo).
var _origen := Vector2.ZERO
var _nx := 0
var _nz := 0
var _s := PackedFloat32Array()  ## distancia con signo compuesta en cada vértice
var _s_limite := PackedFloat32Array()  ## la que siguen los límites: un hueco sin suelo no lleva paredes
var _s_propio := PackedFloat32Array()  ## la del tramo solo (la usan los repartos al azar, que no dependen del vecino)
var _h := PackedFloat32Array()  ## altura compuesta del suelo en cada vértice (mundo)
var _propia := PackedByteArray()  ## 1 si la celda (i, j) es de este tramo
var _junto_hueco := Rect2()  ## donde hay que preguntar por el hueco (vacío si el tramo no tiene)
var _junto_paso := Rect2()  ## donde hay que preguntar por el paso de los límites (vacío si el tramo no tiene)
var _vecindad := Rect2()  ## fuera de aquí no hay nada que componer (casi todo el mundo): se mide directamente


func _init(tramo: Tramo) -> void:
	_tramo = tramo


func construir() -> void:
	var cocido := _tramo.cocido()
	if cocido.completo:
		for p in pasos_de_lectura(cocido):
			p.call()
		return
	_vecindad = _tramo.nivel.vecindad(_tramo)
	var hueco := _tramo.caja_hueco()
	_junto_hueco = hueco.grow(1.0) if hueco.has_area() else Rect2()
	_junto_paso = _tramo.caja_paso()
	_medir()
	_malla()
	_limites()
	cocido.origen = _origen
	cocido.nx = _nx
	cocido.nz = _nz
	cocido.s = _s
	cocido.s_limite = _s_limite
	cocido.s_propio = _s_propio
	cocido.h = _h
	cocido.propia = _propia


## Con el terreno horneado (tarea arranque-suelo): las rejillas y los nodos, sin medir nada. Cada nodo, en su paso
## (montarlo cuesta: tarea carga-por-proximidad).
func pasos_de_lectura(cocido: TerrenoHorneado) -> Array[Callable]:
	var r: Array[Callable] = [_leer_rejillas.bind(cocido), _poner_malla.bind(cocido.malla)]
	for caras in cocido.caras_suelo:
		r.append(_poner_suelo.bind(caras))
	if not cocido.caras_limites.is_empty():
		r.append(_poner_limites.bind(cocido.caras_limites))
	return r


func _leer_rejillas(cocido: TerrenoHorneado) -> void:
	_origen = cocido.origen
	_nx = cocido.nx
	_nz = cocido.nz
	_s = cocido.s
	_s_limite = cocido.s_limite
	_s_propio = cocido.s_propio
	_h = cocido.h
	_propia = cocido.propia


func _poner_malla(malla: ArrayMesh) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Terreno"
	mi.mesh = malla
	mi.material_override = _tramo.material_suelo()
	_tramo.add_child(mi)


## El choque del suelo va en trozos, todos en «SueloColision»: el motor prepara cada forma al asignarla y la entera tarda
## decenas de milisegundos (tarea carga-por-proximidad).
func _poner_suelo(caras: PackedVector3Array) -> void:
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(caras)
	if _suelo == null:
		_suelo = _tramo.cuerpo_estatico("SueloColision", forma, Transform3D.IDENTITY)
		return
	var col := CollisionShape3D.new()
	col.shape = forma
	_suelo.add_child(col)


## En su propia capa: paran a quien anda, pero no a las flechas ni a las bolas de fuego.
func _poner_limites(caras: PackedVector3Array) -> void:
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true  # las paredes paran por las dos caras
	forma.set_faces(caras)
	_tramo.cuerpo_estatico("Limites", forma, Transform3D.IDENTITY).collision_layer = Capas.LIMITES


func nx() -> int:
	return _nx


func nz() -> int:
	return _nz


## Esquina (i, j) de la rejilla, en locales del tramo.
func punto(i: int, j: int) -> Vector2:
	return _origen + Vector2(i, j) * CELDA - _tramo.desplazamiento()


## Distancia con signo compuesta en un punto local, interpolada de la rejilla (más rápido que medirla otra vez).
func s_en(p: Vector2) -> float:
	return _interpolar(_s, p)


## La del tramo solo, sin los vecinos.
func s_propio_en(p: Vector2) -> float:
	return _interpolar(_s_propio, p)


## Altura del suelo dibujado en un punto local (respecto al nodo).
func h_en(p: Vector2) -> float:
	return _interpolar(_h, p) - _tramo.position.y


func _interpolar(v: PackedFloat32Array, p: Vector2) -> float:
	var q := (p + _tramo.desplazamiento() - _origen) / CELDA
	var i := clampi(floori(q.x), 0, _nx - 1)
	var j := clampi(floori(q.y), 0, _nz - 1)
	var f := q - Vector2(i, j)
	var a := lerpf(v[j * (_nx + 1) + i], v[j * (_nx + 1) + i + 1], f.x)
	var b := lerpf(v[(j + 1) * (_nx + 1) + i], v[(j + 1) * (_nx + 1) + i + 1], f.x)
	return lerpf(a, b, f.y)


func _medir() -> void:
	var zona := _tramo.mapa().grow(_tramo.margen())
	_origen = zona.position + _tramo.desplazamiento()
	_nx = ceili(zona.size.x / CELDA)
	_nz = ceili(zona.size.y / CELDA)
	_s.resize((_nx + 1) * (_nz + 1))
	_s_propio.resize(_s.size())
	_s_limite.resize(_s.size())
	_h.resize(_s.size())
	var medible := _tramo.mapa().grow(NivelPorTramos.HOLGURA_MAPA)
	for j in _nz + 1:
		for i in _nx + 1:
			var k := j * (_nx + 1) + i
			var w := _origen + Vector2(i, j) * CELDA
			var m := Vector3(NivelPorTramos.FUERA, 0.0, NivelPorTramos.FUERA)
			if _vecindad.has_point(w):
				m = _tramo.nivel.muestra(w, _tramo)
			else:
				var p := punto(i, j)
				if medible.has_point(p):
					var s := _tramo.transitable(p)
					m = Vector3(s, _tramo.altura(p) + _tramo.position.y, s)
				else:
					m.y = _tramo.altura_fondo(p) + _tramo.position.y
			_s[k] = m.x
			var q := punto(i, j)
			_s_limite[k] = maxf(m.x, _tramo.hueco(q) + SOLAPE_HUECO) if _junto_hueco.has_point(q) else m.x
			_h[k] = m.y
			_s_propio[k] = m.z
	_propia.resize(_nx * _nz)
	for j in _nz:
		for i in _nx:
			var centro := _origen + (Vector2(i, j) + Vector2(0.5, 0.5)) * CELDA
			_propia[j * _nx + i] = 1 if not _vecindad.has_point(centro) or _tramo.nivel.dueno(centro) == _tramo else 0


func _v(i: int, j: int) -> Vector3:
	var p := punto(i, j)
	return Vector3(p.x, _h[j * (_nx + 1) + i] - _tramo.position.y, p.y)


func _malla() -> void:
	var verts := PackedVector3Array()
	var normales := PackedVector3Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	verts.resize((_nx + 1) * (_nz + 1))
	normales.resize(verts.size())
	colores.resize(verts.size())
	var dibujo_entero := _tramo.mapa()
	for j in _nz + 1:
		for i in _nx + 1:
			var k := j * (_nx + 1) + i
			verts[k] = _v(i, j)
			var hx := _h[j * (_nx + 1) + mini(i + 1, _nx)] - _h[j * (_nx + 1) + maxi(i - 1, 0)]
			var hz := _h[mini(j + 1, _nz) * (_nx + 1) + i] - _h[maxi(j - 1, 0) * (_nx + 1) + i]
			normales[k] = Vector3(-hx, 2.0 * CELDA, -hz).normalized()
			# Color del vértice = datos para el sombreador: r camino, g losas, b barro de la orilla.
			var w := _origen + Vector2(i, j) * CELDA
			var c := Vector2.ZERO
			if _vecindad.has_point(w):
				c = _tramo.nivel.color_suelo(w)
			elif dibujo_entero.has_point(punto(i, j)):
				c = _tramo.color_suelo(punto(i, j))
			colores[k] = Color(smoothstep(-0.7, 0.5, _s[k]), c.x, c.y)
	for j in _nz:
		for i in _nx:
			if _propia[j * _nx + i] == 0 or _en_hueco(i, j):
				continue
			var a := j * (_nx + 1) + i
			var b := a + 1
			var c := a + _nx + 1
			var d := c + 1
			# Sentido horario visto desde arriba (la cara delantera mira hacia +Y).
			indices.append_array([a, b, c, b, d, c])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normales
	arrays[Mesh.ARRAY_COLOR] = colores
	arrays[Mesh.ARRAY_INDEX] = indices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_tramo.cocido().malla = malla
	_poner_malla(malla)
	# Colisión: solo la parte del dibujo (el margen de bosque de fondo no se pisa nunca).
	var caras := PackedVector3Array()
	var dibujo := _tramo.mapa().grow(1.0)
	for j in _nz:
		for i in _nx:
			if _propia[j * _nx + i] == 0 or not dibujo.has_point(punto(i, j)) or _en_hueco(i, j):
				continue
			var a := _v(i, j)
			var b := _v(i + 1, j)
			var c := _v(i, j + 1)
			var d := _v(i + 1, j + 1)
			caras.append_array([a, b, c, b, d, c])
	var trozos: Array[PackedVector3Array] = []
	for desde in range(0, caras.size(), CARAS_POR_FORMA * 3):
		trozos.append(caras.slice(desde, desde + CARAS_POR_FORMA * 3))
		_poner_suelo(trozos[-1])
	_tramo.cocido().caras_suelo = trozos


func _en_hueco(i: int, j: int) -> bool:
	var p := punto(i, j) + Vector2(0.5, 0.5) * CELDA
	return _junto_hueco.has_point(p) and _tramo.hueco(p) > 0.0


# --- Límites invisibles (marching squares sobre la distancia con signo) --------------------------

func _limites() -> void:
	var caras := PackedVector3Array()
	var d := _tramo.desplazamiento()
	for j in _nz:
		for i in _nx:
			if _propia[j * _nx + i] == 0:
				continue
			for seg: PackedVector2Array in _segmentos_celda(i, j):
				var a := seg[0]
				var b := seg[1]
				if _junto_paso.has_point((a + b) * 0.5) and _tramo.paso_limites((a + b) * 0.5):
					continue  # el paso arcano: ahí el borde queda abierto (lo cierra ConjuntoArcano cuando toca)
				var ha := _tramo.nivel.altura_pisable(a + d) - _tramo.position.y
				var hb := _tramo.nivel.altura_pisable(b + d) - _tramo.position.y
				var base := minf(ha, hb) - 1.0
				var tope := maxf(ha, hb) + ALTO_MURO
				var a0 := Vector3(a.x, base, a.y)
				var b0 := Vector3(b.x, base, b.y)
				var a1 := Vector3(a.x, tope, a.y)
				var b1 := Vector3(b.x, tope, b.y)
				caras.append_array([a0, b0, a1, b0, b1, a1])
	if caras.is_empty():
		return
	_tramo.cocido().caras_limites = caras
	_poner_limites(caras)


## Trozos del borde (s = 0) que cruzan la celda (i, j). Esquinas: 0 (i, j), 1 (i+1, j), 2 (i+1, j+1), 3 (i, j+1).
func _segmentos_celda(i: int, j: int) -> Array[PackedVector2Array]:
	var esq := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
	var val: Array[float] = []
	var caso := 0
	for n in 4:
		var e: Vector2i = esq[n]
		var v := _s_limite[e.y * (_nx + 1) + e.x]
		val.append(v)
		if v > 0.0:
			caso |= 1 << n
	var res: Array[PackedVector2Array] = []
	if caso == 0 or caso == 15:
		return res
	# Punto del borde en cada lado de la celda (lado n va de la esquina n a la n+1), donde la distancia cruza 0.
	var cruce := func(n: int) -> Vector2:
		var e0: Vector2i = esq[n]
		var e1: Vector2i = esq[(n + 1) % 4]
		var t := val[n] / (val[n] - val[(n + 1) % 4])
		return punto(e0.x, e0.y).lerp(punto(e1.x, e1.y), t)
	var lados: Array[int] = []
	for n in 4:
		if (val[n] > 0.0) != (val[(n + 1) % 4] > 0.0):
			lados.append(n)
	if lados.size() == 2:
		res.append(PackedVector2Array([cruce.call(lados[0]), cruce.call(lados[1])]))
	elif lados.size() == 4:
		# Silla de montar (dos esquinas opuestas dentro): decide el centro de la celda.
		var centro := (val[0] + val[1] + val[2] + val[3]) * 0.25
		if (centro > 0.0) == (val[0] > 0.0):
			res.append(PackedVector2Array([cruce.call(0), cruce.call(1)]))
			res.append(PackedVector2Array([cruce.call(2), cruce.call(3)]))
		else:
			res.append(PackedVector2Array([cruce.call(3), cruce.call(0)]))
			res.append(PackedVector2Array([cruce.call(1), cruce.call(2)]))
	return res
