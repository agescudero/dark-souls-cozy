class_name ConstructorBosque
extends RefCounted
## El bosque de un tramo: árboles por todo lo que no es transitable. Primero una fila apretada junto al borde (con tronco
## que choca) y después el relleno. Cada variante se dibuja con un MultiMeshInstance3D: miles de copias de la misma
## malla en una sola llamada a la tarjeta gráfica (como un «batch»), en vez de miles de nodos.
##
## El reparto al azar solo mira los datos del propio tramo; lo que estorbe a un vecino (su camino, sus celdas) se criba
## DESPUÉS, sin alterar la secuencia: así añadir un tramo no reordena el bosque de los que ya están.

const SEPARACION_BORDE := 1.5  ## m mínimos entre árboles de la primera fila, junto al camino
const SEPARACION_BOSQUE := 1.7  ## m mínimos entre árboles del interior del bosque
const LEJOS_COLISION := -2.5  ## los árboles más cerca del camino que esto llevan tronco con colisión
const MARGEN_CRIBA := -0.6  ## un árbol no puede quedar más cerca que esto de lo que pisa un vecino
const VERDES_COPA := [Color("1f3a2e"), Color("24423a"), Color("2b4836")]
const CORTEZA := Color("3a2e2a")

var _tramo: Tramo
var _rng: RandomNumberGenerator
var _vecindad := Rect2()  ## ver NivelPorTramos.vecindad
var _ruido: Texture2D = load("res://arte/texturas/ruido.png")
var _sombreador_copa: Shader = load("res://arte/shaders/copa.gdshader")


func _init(tramo: Tramo) -> void:
	_tramo = tramo
	_rng = tramo.rng
	_vecindad = tramo.nivel.vecindad(tramo)


func construir() -> void:
	var cocido := _tramo.cocido()
	if cocido.completo:
		_rng.state = cocido.rng_estado
	else:
		_repartir(cocido)
	_dibujar(cocido)


## El reparto: dónde va cada árbol (lo que se hornea).
func _repartir(cocido: TerrenoHorneado) -> void:
	var terreno := _tramo.terreno
	var celdas := {}  ## Vector2i (celda de 2 m) → posiciones de los árboles que caen en ella
	var arboles: Array[Vector2] = []
	var fijos := _tramo.arboles_fijos()
	for p in fijos:
		_plantar(p, arboles, celdas)
	for p in _tramo.arboles_forzados():
		_plantar(p, arboles, celdas)
	# Primera fila: candidatos al azar en la franja de 0,6 a 1,4 m fuera del borde.
	var candidatos: Array[Vector2] = []
	for j in terreno.nz():
		for i in terreno.nx():
			var p := terreno.punto(i, j) + Vector2(_rng.randf(), _rng.randf()) * ConstructorTerreno.CELDA
			var s := terreno.s_propio_en(p)
			if s < -0.6 and s > -1.4:
				candidatos.append(p)
	_barajar(candidatos)
	for p in candidatos:
		if _libre_para_arbol(p, SEPARACION_BORDE, celdas):
			_plantar(p, arboles, celdas)
	# Relleno: rejilla con desorden por todo lo demás (también el margen de fondo).
	var zona := _tramo.mapa().grow(_tramo.margen())
	var paso := SEPARACION_BOSQUE * 0.9
	var y := zona.position.y
	while y < zona.end.y:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, y) + Vector2(_rng.randf_range(-0.6, 0.6), _rng.randf_range(-0.6, 0.6)) * paso
			if terreno.s_propio_en(p) < -1.0 and _libre_para_arbol(p, SEPARACION_BOSQUE, celdas):
				_plantar(p, arboles, celdas)
			x += paso
		y += paso
	_colocar(arboles, fijos, cocido)
	cocido.rng_estado = _rng.state


## ¿Se queda un árbol ya repartido? Fuera si cae en el suelo de otro tramo, si un vecino ha abierto camino ahí o si
## estorba a algo puesto después del reparto. (El desorden del relleno saca algún árbol un poco más allá del margen:
## ese se queda, salvo que caiga en el dibujo de otro.)
func _se_queda(p: Vector2, fijo: bool) -> bool:
	var w := p + _tramo.desplazamiento()
	var dueno := _tramo.nivel.dueno(w) if _vecindad.has_point(w) else null
	if dueno and dueno != _tramo and (_tramo.mapa().grow(_tramo.margen()).has_point(p)
			or dueno.mapa().has_point(w - dueno.desplazamiento())):
		return false
	if _tramo.estorba_arbol(p):
		return false
	var compuesto := _tramo.terreno.s_en(p)
	return fijo or compuesto <= MARGEN_CRIBA or compuesto <= _tramo.terreno.s_propio_en(p) + 0.001


# Reparto en variantes y troncos con colisión cerca del camino.
func _colocar(arboles: Array[Vector2], fijos: PackedVector2Array, cocido: TerrenoHorneado) -> void:
	var forzados := _tramo.arboles_forzados()
	var por_variante: Array = [[], [], [], []]
	var troncos := PackedVector3Array()
	var copas := PackedVector2Array()
	for p in arboles:
		# Los tres sorteos se hacen siempre, también para los que la criba va a quitar.
		var esc := _rng.randf_range(0.8, 1.35)
		var giro := _rng.randf() * TAU
		var variante := _rng.randi() % 3
		var fijo := p in fijos
		var forzado := p in forzados
		if not forzado and not _se_queda(p, fijo):
			continue
		# Donde no hay vecino, la altura exacta del tramo (también más allá de su rejilla).
		var h := _tramo.altura(p)
		if _tramo.terreno.s_en(p) > _tramo.terreno.s_propio_en(p) + 0.001:
			h = _tramo.altura_mundo(p)
		var base := Basis(Vector3.UP, giro)
		var caida := _tramo.inclinacion_arbol(p)
		if caida != Vector2.ZERO:
			base = Basis(Vector3.UP.cross(Vector3(caida.x, 0.0, caida.y).normalized()), caida.length()) * base
		var t := Transform3D(base.scaled_local(Vector3.ONE * esc), Vector3(p.x, h - 0.05, p.y))
		if fijo or _tramo.arbol_muerto(p):
			variante = 3  # sin copa: la arboleda muerta y los árboles de los caballeros sentados (que no los tape)
		(por_variante[variante] as Array).append(t)
		if variante != 3:
			copas.append(p)
		if _tramo.terreno.s_en(p) > LEJOS_COLISION:
			troncos.append(Vector3(p.x, h + 1.5, p.y))
	cocido.arboles = por_variante
	cocido.troncos = troncos
	cocido.copas = copas


# Los nodos: troncos con choque y un MultiMesh por variante.
func _dibujar(cocido: TerrenoHorneado) -> void:
	_tramo.copas.append_array(cocido.copas)
	var variantes := _mallas_arbol()
	var troncos := StaticBody3D.new()
	troncos.name = "Troncos"
	troncos.collision_layer = Capas.ESCENARIO
	troncos.collision_mask = 0
	_tramo.add_child(troncos)
	var forma_tronco := CylinderShape3D.new()
	forma_tronco.radius = 0.25
	forma_tronco.height = 3.0
	for posicion in cocido.troncos:
		var col := CollisionShape3D.new()
		col.shape = forma_tronco
		col.position = posicion
		troncos.add_child(col)
	for v in variantes.size():
		var lista: Array = cocido.arboles[v]
		for parte: int in 2:  # 0 tronco, 1 copa
			if variantes[v][parte] == null or lista.is_empty():
				continue
			var copias: Array[Transform3D] = []
			copias.assign(lista)
			var nombre := "Arboles%d%s" % [v, "Tronco" if parte == 0 else "Copa"]
			var material := _mat_copa(CORTEZA if parte == 0 else VERDES_COPA[v], 0.0 if parte == 0 else 1.0)
			Trozos.multimallas(_tramo, nombre, variantes[v][parte], material, copias, _tramo.desplazamiento())


func _libre_para_arbol(p: Vector2, separacion: float, celdas: Dictionary) -> bool:
	if not _tramo.admite_arbol(p):
		return false
	var c := Vector2i((p / 2.0).floor())
	for dj in range(-1, 2):
		for di in range(-1, 2):
			for q: Vector2 in celdas.get(c + Vector2i(di, dj), []):
				if q.distance_to(p) < separacion:
					return false
	return true


func _plantar(p: Vector2, arboles: Array[Vector2], celdas: Dictionary) -> void:
	arboles.append(p)
	var c := Vector2i((p / 2.0).floor())
	if not celdas.has(c):
		celdas[c] = []
	(celdas[c] as Array).append(p)


func _barajar(lista: Array[Vector2]) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t := lista[i]
		lista[i] = lista[j]
		lista[j] = t


## Tres variantes low-poly: abeto, abeto alto y estrecho, y árbol de copa redonda facetada. [tronco, copa] cada una.
func _mallas_arbol() -> Array:
	return [
		[_tronco(1.2, 0.2), _conos([[1.4, 1.8, 1.0], [1.1, 1.6, 2.0], [0.75, 1.4, 2.9]])],
		[_tronco(1.4, 0.18), _conos([[1.0, 2.2, 1.2], [0.8, 2.0, 2.4], [0.55, 1.8, 3.6]])],
		[_tronco(1.8, 0.22), _bolas([[1.4, 2.2, Vector3(0, 2.7, 0)], [0.9, 1.4, Vector3(0.5, 3.4, 0.3)]])],
		[_tronco_muerto(), null],  # arboleda muerta (⑥): sin copa
	]


## Árbol muerto: tronco alto y fino con dos ramas peladas.
func _tronco_muerto() -> ArrayMesh:
	var partes := []
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.05
	tronco.bottom_radius = 0.17
	tronco.height = 2.9
	tronco.radial_segments = 7
	tronco.rings = 2
	partes.append([tronco, Transform3D(Basis(), Vector3(0, 1.45, 0))])
	for r: Array in [[1.7, 0.8, 0.0], [2.2, -0.9, 2.2]]:  # altura, inclinación, giro
		var rama := CylinderMesh.new()
		rama.top_radius = 0.02
		rama.bottom_radius = 0.06
		rama.height = 0.9
		rama.radial_segments = 5
		rama.rings = 1
		var b := Basis(Vector3.UP, r[2] as float) * Basis(Vector3.BACK, r[1] as float)
		partes.append([rama, Transform3D(b, Vector3(0, r[0] as float, 0) + b.y * 0.45)])
	return _fusionar(partes)


func _tronco(alto: float, radio: float) -> ArrayMesh:
	var c := CylinderMesh.new()
	c.top_radius = radio * 0.6
	c.bottom_radius = radio
	c.height = alto
	c.radial_segments = 7
	c.rings = 1
	return _fusionar([[c, Transform3D(Basis(), Vector3(0, alto * 0.5, 0))]])


## Conos apilados: [radio de la base, alto, altura de la base].
func _conos(pisos: Array) -> ArrayMesh:
	var partes := []
	for piso: Array in pisos:
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = piso[0]
		c.height = piso[1]
		c.radial_segments = 7
		c.rings = 1
		partes.append([c, Transform3D(Basis(), Vector3(0, float(piso[2]) + float(piso[1]) * 0.5, 0))])
	return _fusionar(partes)


## Bolas facetadas: [radio, alto, centro].
func _bolas(bolas: Array) -> ArrayMesh:
	var partes := []
	for b: Array in bolas:
		var e := SphereMesh.new()
		e.radius = b[0]
		e.height = b[1]
		e.radial_segments = 8
		e.rings = 5
		partes.append([e, Transform3D(Basis(), b[2])])
	return _fusionar(partes)


func _fusionar(partes: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for parte: Array in partes:
		st.append_from(parte[0] as Mesh, 0, parte[1] as Transform3D)
	return st.commit()


func _mat_copa(color: Color, aclara: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sombreador_copa
	m.set_shader_parameter(&"color", color)
	m.set_shader_parameter(&"variacion", 0.18 * aclara)
	m.set_shader_parameter(&"parte", 0 if aclara == 0.0 else 1)  # aclara 0: el tronco
	m.set_shader_parameter(&"ruido", _ruido)
	return m
