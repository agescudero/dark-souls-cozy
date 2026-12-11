class_name NivelTutorial
extends Node3D
## Construye por código el nivel tutorial «El campamento caído» a partir de los datos de MapaTutorial: el terreno
## (con el cauce del arroyo, la meseta de las ruinas y su rampa), los límites invisibles, el puente, el bosque, las
## rocas, los objetos (de momento cajas de greybox) y un Marker3D por cada beat.
##
## Cómo se hace el terreno: una rejilla de vértices cada 0,5 m. En cada vértice se mide la altura del suelo y la
## «distancia con signo» a lo transitable (MapaTutorial.transitable). La altura da la forma; la distancia se guarda
## en el color del vértice para que el sombreador pinte tierra en el camino y musgo fuera. Los límites invisibles se
## levantan donde esa distancia vale 0, con «marching squares» (cuadrados que marchan): en cada celda de la rejilla,
## según qué esquinas están dentro y cuáles fuera, se traza el trozo de borde que la cruza.

const CELDA := 0.5  ## m: lado de la rejilla del terreno
const ALTO_MURO := 4.0  ## m por encima del suelo de los límites invisibles (un salto sube 0,94)
const SEMILLA := 11
const SEPARACION_BORDE := 1.5  ## m mínimos entre árboles de la primera fila, junto al camino
const SEPARACION_BOSQUE := 1.7  ## m mínimos entre árboles del interior del bosque
const LEJOS_COLISION := -2.5  ## los árboles más cerca del camino que esto llevan tronco con colisión

## «hueso»: el montón del que se alza el esqueleto, en el tono del boj de sus huesos (tarea juguetes).
const COLORES := {
	"brasa": Color("5a2a1a"), "tela": Color("6e6656"), "madera": Color("4a3a2c"), "estandarte": Color("7a2424"),
	"cuerpo": Color("3a3c40"), "cuerpo_armas": Color("8a8d94"), "luz": Color("b07a3a"), "piedra": Color("5a5a60"),
	"hueso": Color("d9c28f"), "arbusto": Color("2c4433"),
}
const VERDES_COPA := [Color("1f3a2e"), Color("24423a"), Color("2b4836")]
const CORTEZA := Color("3a2e2a")

var _sombreador_suelo: Shader = load("res://arte/shaders/suelo_tutorial.gdshader")
var _sombreador_copa: Shader = load("res://arte/shaders/copa.gdshader")
var _sombreador_liso: Shader = load("res://arte/shaders/liso.gdshader")
var _sombreador_piedra: Shader = load("res://arte/shaders/escenario.gdshader")
var _sombreador_agua: Shader = load("res://arte/shaders/agua.gdshader")
var _ruido: Texture2D = load("res://arte/texturas/ruido.png")

## Los beats del despertar a la salida del campamento (① ② ③).
var inicio: TutorialInicio
## Del presagio al desvío (⑥ ⑧ ⑨ ⑩).
var combate: TutorialCombate
## De las ruinas al final (⑪ ⑫ ⑬ ⑭ ⑮).
var ruinas: SecuenciaRuinas
var atmosfera: AtmosferaTutorial
var copas := PackedVector2Array()  ## dónde hay un árbol con copa (para las pruebas: el MultiMesh no se lee sin ventana)
var esparcido := {}  ## piedras, hojas y matas: dónde quedó cada pieza, por tipo (EsparcidoTutorial.posiciones)
var _rng := RandomNumberGenerator.new()
var _vistas: Array = MapaTutorial.vistas()  ## vistas libres resueltas (MapaTutorial.vistas), calculadas una vez
var _zona_muerte: StringName  ## zona de enemigos donde cayó el caballero (sus enemigos se reinician al reaparecer)

# Rejilla: (nx + 1) × (nz + 1) vértices desde «_origen».
var _origen := Vector2.ZERO
var _nx := 0
var _nz := 0
var _s := PackedFloat32Array()  ## distancia con signo a lo transitable en cada vértice
var _h := PackedFloat32Array()  ## altura del suelo en cada vértice


## Contrato de los niveles (grupo «nivel», ver Nivel.zona_poblada_en): el tutorial no tiene zonas pobladas.
func zona_poblada_en(_p: Vector3) -> bool:
	return false


func _ready() -> void:
	add_to_group(&"nivel")
	_rng.seed = SEMILLA
	var t0 := Time.get_ticks_msec()
	_medir_rejilla()
	_terreno()
	_limites()
	_puente()
	_agua()
	_bosque()
	_rocas()
	_objetos()
	_esparcir()
	_marcadores()
	inicio = TutorialInicio.new()
	inicio.name = "TutorialInicio"
	add_child(inicio)
	combate = TutorialCombate.new()
	combate.name = "TutorialCombate"
	add_child(combate)
	ruinas = SecuenciaRuinas.new()
	ruinas.name = "SecuenciaRuinas"
	ruinas.combate = combate
	add_child(ruinas)
	atmosfera = AtmosferaTutorial.new()
	atmosfera.name = "Atmosfera"
	atmosfera.ruinas = ruinas
	add_child(atmosfera)
	_conectar_jugador.call_deferred()  # el jugador aún no está listo
	print_verbose("NivelTutorial: construido en %d ms" % (Time.get_ticks_msec() - t0))


## Grupo «mapa»: los personajes le preguntan su zona (Personaje.zona_en). En _enter_tree, antes de cualquier _ready.
func _enter_tree() -> void:
	add_to_group(&"mapa")


## La zona de enemigos de un punto (ver MapaTutorial.zona_en).
static func zona_en(p: Vector3) -> StringName:
	return MapaTutorial.zona_en(Vector2(p.x, p.z))


## Qué se pisa en un punto (sonido de los pasos, PasosJugador): madera en el puente, piedra en las ruinas, tierra en
## el resto.
static func suelo_en(p: Vector3) -> StringName:
	return MapaTutorial.suelo_en(Vector2(p.x, p.z))


# --- Muerte y reaparición (F5) -----------------------------------------------------------------------
# Al morir, el caballero reaparece en el último checkpoint (Jugador._reaparecer). Mientras la pantalla sigue en negro,
# los enemigos que siguen en pie en la zona donde cayó vuelven a su puesto con la vida llena; los muertos siguen
# muertos y las llamitas sin recoger, donde cayeron.

func _conectar_jugador() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not j:
		return
	j.murio.connect(func() -> void: _zona_muerte = zona_en(j.global_position))
	j.reaparecio.connect(_al_reaparecer)


func _al_reaparecer(revivido: bool) -> void:
	if not revivido or _zona_muerte == &"":
		return
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var enemigo := e as Enemigo
		if enemigo and enemigo.zona == _zona_muerte:
			enemigo.reiniciar()



# --- Rejilla --------------------------------------------------------------------------------------

func _medir_rejilla() -> void:
	var zona := MapaTutorial.MAPA.grow(MapaTutorial.MARGEN)
	_origen = zona.position
	_nx = ceili(zona.size.x / CELDA)
	_nz = ceili(zona.size.y / CELDA)
	_s.resize((_nx + 1) * (_nz + 1))
	_h.resize((_nx + 1) * (_nz + 1))
	var mapa := MapaTutorial.MAPA.grow(2.0)
	for j in _nz + 1:
		for i in _nx + 1:
			var p := _punto(i, j)
			var k := j * (_nx + 1) + i
			# Fuera del dibujo solo hay bosque de fondo, llano: no hace falta medir.
			if mapa.has_point(p):
				_s[k] = MapaTutorial.transitable(p)
				_h[k] = MapaTutorial.altura(p)
			else:
				_s[k] = -10.0
				_h[k] = 0.0


func _punto(i: int, j: int) -> Vector2:
	return _origen + Vector2(i, j) * CELDA


func _v(i: int, j: int) -> Vector3:
	var p := _punto(i, j)
	return Vector3(p.x, _h[j * (_nx + 1) + i], p.y)


## Distancia con signo en cualquier punto, interpolada de la rejilla (más rápido que medirla otra vez).
func _s_en(p: Vector2) -> float:
	var q := (p - _origen) / CELDA
	var i := clampi(floori(q.x), 0, _nx - 1)
	var j := clampi(floori(q.y), 0, _nz - 1)
	var f := q - Vector2(i, j)
	var a := lerpf(_s[j * (_nx + 1) + i], _s[j * (_nx + 1) + i + 1], f.x)
	var b := lerpf(_s[(j + 1) * (_nx + 1) + i], _s[(j + 1) * (_nx + 1) + i + 1], f.x)
	return lerpf(a, b, f.y)


## Piedra del escenario ya colocada (tarea mejora-tutorial): el sombreador quiere el borde de arriba y la base de cada
## pieza en alturas del mundo, que solo se saben aquí. Cada pieza de piedra trae la meta «piedra» (su semilla).
func _marcar_piedra(raiz: Node, nombre: String) -> void:
	for n: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.has_meta(&"piedra"):
			var caja := mi.global_transform * mi.mesh.get_aabb()
			Geometria.marcar(mi, caja.end.y, caja.position.y, 0.0, nombre + String(mi.name))


## Altura del suelo dibujado en cualquier punto, interpolada de la rejilla (la misma que se ve).
func _h_en(p: Vector2) -> float:
	var q := (p - _origen) / CELDA
	var i := clampi(floori(q.x), 0, _nx - 1)
	var j := clampi(floori(q.y), 0, _nz - 1)
	var f := q - Vector2(i, j)
	var a := lerpf(_h[j * (_nx + 1) + i], _h[j * (_nx + 1) + i + 1], f.x)
	var b := lerpf(_h[(j + 1) * (_nx + 1) + i], _h[(j + 1) * (_nx + 1) + i + 1], f.x)
	return lerpf(a, b, f.y)


## Piedrecitas, hojas y matas por el suelo (tarea mejora-tutorial).
func _esparcir() -> void:
	var t0 := Time.get_ticks_msec()
	var e := EsparcidoTutorial.new(_s_en, _h_en)
	add_child(e)
	esparcido = e.posiciones
	print_verbose("NivelTutorial: esparcido en %d ms (%s)" % [Time.get_ticks_msec() - t0, esparcido.values().map(func(v: PackedVector2Array) -> int: return v.size())])


# --- Terreno --------------------------------------------------------------------------------------

func _terreno() -> void:
	var verts := PackedVector3Array()
	var normales := PackedVector3Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	verts.resize((_nx + 1) * (_nz + 1))
	normales.resize(verts.size())
	colores.resize(verts.size())
	for j in _nz + 1:
		for i in _nx + 1:
			var k := j * (_nx + 1) + i
			var p := _punto(i, j)
			verts[k] = _v(i, j)
			var hx := _h[j * (_nx + 1) + mini(i + 1, _nx)] - _h[j * (_nx + 1) + maxi(i - 1, 0)]
			var hz := _h[mini(j + 1, _nz) * (_nx + 1) + i] - _h[maxi(j - 1, 0) * (_nx + 1) + i]
			normales[k] = Vector3(-hx, 2.0 * CELDA, -hz).normalized()
			# Color del vértice = datos para el sombreador: r camino, g losas de las ruinas, b barro de la orilla.
			var losas := 0.0
			var barro := 0.0
			if MapaTutorial.MAPA.has_point(p):
				var m := maxf(MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS),
						MapaTutorial.caja_con_signo(p, MapaTutorial.SALIDA_NORTE))
				losas = smoothstep(-0.6, 0.4, m)
				var da := MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO) - MapaTutorial.ANCHO_ARROYO * 0.5
				barro = 1.0 - smoothstep(0.0, MapaTutorial.TALUD + 0.8, da)
			colores[k] = Color(smoothstep(-0.7, 0.5, _s[k]), losas, barro)
	for j in _nz:
		for i in _nx:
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
	var mat := ShaderMaterial.new()
	mat.shader = _sombreador_suelo
	mat.set_shader_parameter(&"ruido", _ruido)
	# Surcos de derrape ante el carro y rodadas del sendero (tarea mejora-tutorial): tramos para el sombreador.
	var segs := PackedVector4Array()
	for s: PackedVector2Array in MapaTutorial.surcos():
		for i in s.size() - 1:
			segs.append(Vector4(s[i].x, s[i].y, s[i + 1].x, s[i + 1].y))
	mat.set_shader_parameter(&"surcos", segs)
	mat.set_shader_parameter(&"n_surcos", segs.size())
	mat.set_shader_parameter(&"sendero", MapaTutorial.SENDERO)
	mat.set_shader_parameter(&"n_sendero", MapaTutorial.SENDERO.size())
	var mi := MeshInstance3D.new()
	mi.name = "Terreno"
	mi.mesh = malla
	mi.material_override = mat
	add_child(mi)
	# Colisión: solo la parte del dibujo (el margen de bosque de fondo no se pisa nunca).
	var caras := PackedVector3Array()
	for j in _nz:
		for i in _nx:
			var p := _punto(i, j)
			if not MapaTutorial.MAPA.grow(1.0).has_point(p):
				continue
			var a := _v(i, j)
			var b := _v(i + 1, j)
			var c := _v(i, j + 1)
			var d := _v(i + 1, j + 1)
			caras.append_array([a, b, c, b, d, c])
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(caras)
	_cuerpo_estatico("SueloColision", forma, Transform3D.IDENTITY)


# --- Límites invisibles (marching squares sobre la distancia con signo) --------------------------

func _limites() -> void:
	var caras := PackedVector3Array()
	for j in _nz:
		for i in _nx:
			for seg: PackedVector2Array in _segmentos_celda(i, j):
				var a := seg[0]
				var b := seg[1]
				var base := minf(MapaTutorial.altura_pisable(a), MapaTutorial.altura_pisable(b)) - 1.0
				var tope := maxf(MapaTutorial.altura_pisable(a), MapaTutorial.altura_pisable(b)) + ALTO_MURO
				var a0 := Vector3(a.x, base, a.y)
				var b0 := Vector3(b.x, base, b.y)
				var a1 := Vector3(a.x, tope, a.y)
				var b1 := Vector3(b.x, tope, b.y)
				caras.append_array([a0, b0, a1, b0, b1, a1])
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true  # las paredes paran por las dos caras
	forma.set_faces(caras)
	_cuerpo_estatico("Limites", forma, Transform3D.IDENTITY)


## Trozos del borde (s = 0) que cruzan la celda (i, j). Esquinas: 0 (i, j), 1 (i+1, j), 2 (i+1, j+1), 3 (i, j+1).
func _segmentos_celda(i: int, j: int) -> Array[PackedVector2Array]:
	var esq := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
	var val: Array[float] = []
	var caso := 0
	for n in 4:
		var e: Vector2i = esq[n]
		var v := _s[e.y * (_nx + 1) + e.x]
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
		return _punto(e0.x, e0.y).lerp(_punto(e1.x, e1.y), t)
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


# --- Puente y agua -----------------------------------------------------------------------------------

func _puente() -> void:
	var u := MapaTutorial.PUENTE_DIR.normalized()
	var giro := atan2(-u.y, u.x)  # giro Y de Godot que lleva el eje x local a la dirección del puente
	var base := Transform3D(Basis(Vector3.UP, giro), Vector3(MapaTutorial.PUENTE.x, MapaTutorial.PUENTE_Y,
			MapaTutorial.PUENTE.y))
	var tam := MapaTutorial.PUENTE_TAM
	var nodo := Node3D.new()
	nodo.name = "Puente"
	nodo.transform = base
	add_child(nodo)
	var madera := _mat_liso(COLORES["madera"])
	_caja_con_colision(nodo, "Tablero", Vector3(tam.x, 0.3, tam.y), Vector3(0, -0.15, 0), madera, true)
	# Su colisión, 1 cm por debajo de lo que se ve: así sus aristas de los extremos quedan enterradas bajo el terreno
	# de las orillas (que está justo a la altura del tablero). A ras, el cilindro del caballero rozaba la arista como
	# si fuera una pared y se quedaba resbalando al bajar del puente (según dónde pisara, al milímetro).
	(nodo.get_node(^"TableroColision") as Node3D).position.y -= 0.01
	# Lo que se ve (tarea mejora-tutorial): tablones sobre vigas, postes y barandilla de cuerda. La tabla lisa queda
	# oculta (solo su colisión cuenta); la barandilla nunca tuvo colisión (los límites son muros invisibles).
	(nodo.get_node(^"Tablero") as Node3D).visible = false
	nodo.add_child(DecoradoTutorial.puente(Vector3(tam.x, 0.3, tam.y)))


func _agua() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2(40, 70)
	var m := ShaderMaterial.new()
	m.shader = _sombreador_agua
	m.set_shader_parameter(&"ruido", _ruido)
	var mi := MeshInstance3D.new()
	mi.name = "Arroyo"
	mi.mesh = plano
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(56, -0.8, 25)
	add_child(mi)


# --- Bosque ---------------------------------------------------------------------------------------

## Árboles por todo lo que no es transitable: primero una fila apretada junto al borde (con tronco que choca) y
## después el relleno. Cada variante se dibuja con un MultiMeshInstance3D: miles de copias de la misma malla en una
## sola llamada a la tarjeta gráfica (como un «batch»), en vez de miles de nodos.
func _bosque() -> void:
	var celdas := {}  ## Vector2i (celda de 2 m) → posiciones de los árboles que caen en ella
	var arboles: Array[Vector2] = []
	# Árboles de los caballeros sentados (④ y los de la tarea mas-mejoras-tutorial): siempre.
	var de_sentados := MapaTutorial.arboles_sentados()
	for p in de_sentados:
		_plantar(p, arboles, celdas)
	# Primera fila: candidatos al azar en la franja de 0,6 a 1,4 m fuera del borde.
	var candidatos: Array[Vector2] = []
	for j in _nz:
		for i in _nx:
			var p := _punto(i, j) + Vector2(_rng.randf(), _rng.randf()) * CELDA
			var s := _s_en(p)
			if s < -0.6 and s > -1.4:
				candidatos.append(p)
	_barajar(candidatos)
	for p in candidatos:
		if _libre_para_arbol(p, SEPARACION_BORDE, celdas):
			_plantar(p, arboles, celdas)
	# Relleno: rejilla con desorden por todo lo demás (también el margen de fondo).
	var zona := MapaTutorial.MAPA.grow(MapaTutorial.MARGEN)
	var paso := SEPARACION_BOSQUE * 0.9
	var y := zona.position.y
	while y < zona.end.y:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, y) + Vector2(_rng.randf_range(-0.6, 0.6), _rng.randf_range(-0.6, 0.6)) * paso
			if _s_en(p) < -1.0 and _libre_para_arbol(p, SEPARACION_BOSQUE, celdas):
				_plantar(p, arboles, celdas)
			x += paso
		y += paso
	# Reparto en variantes y troncos con colisión cerca del camino.
	var variantes := _mallas_arbol()
	var por_variante: Array = [[], [], [], []]
	var troncos := StaticBody3D.new()
	troncos.name = "Troncos"
	troncos.collision_layer = Capas.ESCENARIO
	troncos.collision_mask = 0
	add_child(troncos)
	var forma_tronco := CylinderShape3D.new()
	forma_tronco.radius = 0.25
	forma_tronco.height = 3.0
	for p in arboles:
		var esc := _rng.randf_range(0.8, 1.35)
		var t := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * esc),
				Vector3(p.x, MapaTutorial.altura(p) - 0.05, p.y))
		var variante := _rng.randi() % 3
		if MapaTutorial.en_arboleda_muerta(p) or p in de_sentados:
			variante = 3  # arboleda muerta (⑥ ⑩) y los de los sentados (que no los tape su copa): solo el tronco
		(por_variante[variante] as Array).append(t)
		if variante != 3:
			copas.append(p)
		if _s_en(p) > LEJOS_COLISION:
			var col := CollisionShape3D.new()
			col.shape = forma_tronco
			col.position = Vector3(p.x, MapaTutorial.altura(p) + 1.5, p.y)
			troncos.add_child(col)
	for v in variantes.size():
		var lista: Array = por_variante[v]
		for parte: int in 2:  # 0 tronco, 1 copa
			if variantes[v][parte] == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = variantes[v][parte]
			mm.instance_count = lista.size()
			for n in lista.size():
				mm.set_instance_transform(n, lista[n])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Arboles%d%s" % [v, "Tronco" if parte == 0 else "Copa"]
			mmi.multimesh = mm
			mmi.material_override = _mat_copa(CORTEZA if parte == 0 else VERDES_COPA[v], 0.0 if parte == 0 else 1.0)
			add_child(mmi)


func _libre_para_arbol(p: Vector2, separacion: float, celdas: Dictionary) -> bool:
	# Lejos del agua y de las rocas, el árbol hueco y los objetos con colisión.
	if MapaTutorial.MAPA.grow(1.0).has_point(p):
		var da := MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO)
		if da < MapaTutorial.ANCHO_ARROYO * 0.5 + MapaTutorial.TALUD + 0.4:
			return false
		for r: Array in MapaTutorial.ROCAS:
			if p.distance_to(r[0]) < float(r[1]) + 0.4:
				return false
		if p.distance_to(MapaTutorial.ARBOL_HUECO[0]) < float(MapaTutorial.ARBOL_HUECO[1]) + 0.8:
			return false
		for o: Array in MapaTutorial.OBJETOS:
			var tam: Vector3 = o[2]
			if p.distance_to(o[1]) < maxf(tam.x, tam.z) * 0.5 + 0.4:
				return false
		# Vista libre: ninguna copa entre la cámara (al sureste) y lo que tiene que verse de lejos (MapaTutorial.VISTAS).
		if MapaTutorial.copa_tapa_vista(p, _vistas):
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


# --- Rocas, objetos y marcadores ----------------------------------------------------------------------

func _rocas() -> void:
	var piedra := ShaderMaterial.new()
	piedra.shader = _sombreador_piedra
	piedra.set_shader_parameter(&"ruido", _ruido)
	piedra.set_shader_parameter(&"tipo", 0)
	var nodo := Node3D.new()
	nodo.name = "Rocas"
	add_child(nodo)
	for n in MapaTutorial.ROCAS.size():
		var datos: Array = MapaTutorial.ROCAS[n]
		var c: Vector2 = datos[0]
		var r: float = datos[1]
		var pos := Vector3(c.x, MapaTutorial.altura(c), c.y)
		var mi := MeshInstance3D.new()
		mi.name = "Roca%d" % (n + 1)
		mi.mesh = Geometria.roca(SEMILLA + n)
		mi.material_override = piedra
		mi.position = pos
		mi.scale = Vector3(r, r * 1.3, r)
		mi.rotation.y = _rng.randf() * TAU
		Geometria.marcar(mi, pos.y + r * 0.8, pos.y - 1.0, 4.0, str(pos))
		nodo.add_child(mi)
		var forma := CylinderShape3D.new()
		forma.radius = r * 0.95
		forma.height = 3.0
		_cuerpo_estatico("Roca%dColision" % (n + 1), forma, Transform3D(Basis(), pos + Vector3.UP * 1.5))


func _objetos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Objetos"
	add_child(nodo)
	for o: Array in MapaTutorial.OBJETOS:
		var c: Vector2 = o[1]
		var tam: Vector3 = o[2]
		var pie := Node3D.new()
		pie.name = o[0]
		pie.position = Vector3(c.x, MapaTutorial.altura_pisable(c), c.y)
		pie.rotation.y = deg_to_rad(o[3] as float)
		nodo.add_child(pie)
		_caja_con_colision(pie, "Caja", tam, Vector3(0, tam.y * 0.5, 0), _mat_liso(COLORES[o[5]]), o[4])
		# Decorado definitivo (F6): la caja de greybox se oculta y solo deja su colisión.
		var visto: Node3D = null
		if o[5] == "cuerpo" or o[5] == "cuerpo_armas":
			var cuerpo := CuerpoCaido.new()
			cuerpo.name = "Cuerpo"
			var sentado := MapaTutorial.sentado(o[0])
			cuerpo.sentado = not sentado.is_empty()
			cuerpo.armas_rotas = o[5] == "cuerpo" and (not cuerpo.sentado or bool(sentado[3]))
			if cuerpo.sentado:
				cuerpo.pose = sentado[2]
			if not cuerpo.sentado:
				cuerpo.position.z = -0.45  # cae hacia delante: así queda centrado en su sitio
			visto = cuerpo
		else:
			visto = DecoradoTutorial.pieza(o[0], tam)
		if visto:
			(pie.get_node(^"Caja") as Node3D).visible = false
			pie.add_child(visto)
			_marcar_piedra(visto, String(o[0]))
	# Árbol hueco del desvío (⑩): un tronco enorme.
	var hueco := Node3D.new()
	hueco.name = "ArbolHueco"
	var ch: Vector2 = MapaTutorial.ARBOL_HUECO[0]
	var rh: float = MapaTutorial.ARBOL_HUECO[1]
	hueco.position = Vector3(ch.x, MapaTutorial.altura(ch), ch.y)
	nodo.add_child(hueco)
	hueco.add_child(DecoradoTutorial.arbol_hueco(rh, 5.0))
	var forma := CylinderShape3D.new()
	forma.radius = rh
	forma.height = 5.0
	_cuerpo_estatico("ArbolHuecoColision", forma, Transform3D(Basis(), hueco.position + Vector3.UP * 2.5))
	_cajas_oro()


## Cajas rompibles del campamento con oro (tarea mas-mejoras-tutorial): Destructible de tipo caja, vestido con la
## madera con veta del decorado (como las cajas caídas del carro).
func _cajas_oro() -> void:
	var nodo := Node3D.new()
	nodo.name = "CajasOro"
	add_child(nodo)
	for i in MapaTutorial.CAJAS_ORO.size():
		var datos: Array = MapaTutorial.CAJAS_ORO[i]
		var c: Vector2 = datos[0]
		var caja := Destructible.new()
		caja.name = "CajaOro%d" % (i + 1)
		caja.tipo = Destructible.Tipo.CAJA
		caja.oro = MapaTutorial.ORO_POR_CAJA
		caja.position = Vector3(c.x, MapaTutorial.altura_pisable(c), c.y)
		caja.rotation.y = deg_to_rad(datos[1] as float)
		nodo.add_child(caja)
		caja.vestir(DecoradoTutorial.caja(Vector3.ONE * MapaTutorial.LADO_CAJA))


## Un Marker3D por beat (B01…B15) y el inicio, y un Checkpoint por checkpoint, a la altura de lo que se pisa.
func _marcadores() -> void:
	var nodo := Node3D.new()
	nodo.name = "Marcadores"
	add_child(nodo)
	var checkpoints := {}
	for i in MapaTutorial.CHECKPOINTS.size():
		checkpoints[MapaTutorial.CHECKPOINTS[i][0]] = i
	for b: StringName in MapaTutorial.BEATS:
		var p: Vector2 = MapaTutorial.BEATS[b]
		var m: Node3D
		if b in checkpoints:
			var datos: Array = MapaTutorial.CHECKPOINTS[checkpoints[b]]
			var cp := Checkpoint.new()
			cp.orden = checkpoints[b] + 1
			cp.radio = MapaTutorial.RADIO_CHECKPOINT
			var mira: Vector2 = datos[1]
			cp.rotation.y = atan2(mira.x, mira.y)  # su frente (+Z local) mira hacia donde mirará el caballero
			m = cp
		else:
			m = Marker3D.new()
		m.name = b
		m.position = Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)
		nodo.add_child(m)


# --- Utilidades -----------------------------------------------------------------------------------------

func _cuerpo_estatico(nombre: String, forma: Shape3D, t: Transform3D) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	col.transform = t
	cuerpo.add_child(col)
	add_child(cuerpo)
	return cuerpo


func _caja_con_colision(padre: Node3D, nombre: String, tam: Vector3, pos: Vector3, mat: Material,
		colision: bool) -> void:
	var malla := BoxMesh.new()
	malla.size = tam
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	padre.add_child(mi)
	if not colision:
		return
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre + "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	cuerpo.add_child(col)
	padre.add_child(cuerpo)


## Un color liso que también se vuelve transparente si tapa al caballero (arte/shaders/liso.gdshader).
func _mat_liso(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sombreador_liso
	m.set_shader_parameter(&"color", color)
	return m
