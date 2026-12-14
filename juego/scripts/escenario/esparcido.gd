class_name Esparcido
extends Node3D
## Piedrecitas, hojas secas y matas de hierba esparcidas por el suelo de un tramo (tarea mejora-tutorial): un
## MultiMeshInstance3D por tipo (miles de piezas en una sola llamada de dibujo), sin sombras propias ni colisión.
##
## Densidad por zona según la distancia con signo a lo transitable (s): bosque (s < 0), borde del camino
## (0 ≤ s ≤ 1) y centro del camino (s > 1). Qué queda prohibido (losas, agua, puentes) lo dice cada tramo
## (Tramo.admite_esparcido); nunca a < 0,3 m de un objeto con colisión. Solo en el dibujo más 3 m: más allá, el bosque
## ya lo tapa. Semilla fija.
##
## Como el bosque: el reparto al azar solo mira los datos del propio tramo; las celdas de un vecino y los caminos que
## abra se criban después, con otro azar, sin reordenar lo repartido.

const SEMILLA := 23
const MARGEN := 3.0
const HUECO_OBJETOS := 0.3  ## m mínimos hasta un objeto con colisión
const CELDA := 0.25  ## m: rejilla de celdas prohibidas por los objetos
## El centro del camino empieza a 1 m del borde; la distancia sale interpolada de la rejilla del terreno (de 0,5 m),
## que en las puntas de los caminos se desvía unos centímetros: 0,9 deja holgura.
const UMBRAL_CENTRO := 0.9

## Por tipo: densidades (piezas/m²) en el bosque, el borde y el centro del camino; tamaño (m) mínimo y máximo.
const TIPOS := {
	&"piedras": {"densidad": [1.5, 2.0, 0.3], "tam": [0.02, 0.06]},  # radio de 2 a 6 cm: de 4 a 12 de ancho
	&"hojas": {"densidad": [4.0, 3.0, 0.5], "tam": [0.06, 0.10]},
	&"matas": {"densidad": [1.0, 1.5, 0.0], "tam": [0.15, 0.30]},
}
const COLORES := {
	&"piedras": [Color("4d4943"), Color("5b564d"), Color("3f3d3a")],
	&"hojas": [Color("5c4223"), Color("553018"), Color("4a3a22"), Color("62351c")],  # ocre y rojizo apagados
	&"matas": [Color("26352a"), Color("2c3b2c"), Color("223026")],  # verde frío oscuro
}

## Dónde ha quedado cada pieza, por tipo, en locales del tramo (para las pruebas: sin ventana, el MultiMesh no se lee).
var posiciones := {}

var _tramo: Tramo
var _vecindad := Rect2()  ## ver NivelPorTramos.vecindad
var _prohibido := PackedByteArray()
var _origen := Vector2.ZERO
var _nx := 0
var _nz := 0


func _init(tramo: Tramo) -> void:
	name = "Esparcido"
	_tramo = tramo


func _ready() -> void:
	var zona := _tramo.mapa().grow(MARGEN)
	_vecindad = _tramo.nivel.vecindad(_tramo)
	_marcar_objetos(zona)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEMILLA
	var criba := RandomNumberGenerator.new()
	criba.seed = SEMILLA + 1
	var sombreador: Shader = load("res://arte/shaders/esparcido.gdshader")
	var ruido: Texture2D = load("res://arte/texturas/ruido.png")
	for tipo: StringName in TIPOS:
		var datos: Dictionary = TIPOS[tipo]
		var densidad: Array = datos["densidad"]
		var tam: Array = datos["tam"]
		var maxima: float = densidad.max()
		var cuantos := int(zona.get_area() * maxima)
		var pts := PackedVector2Array()
		var transformadas: Array[Transform3D] = []
		var colores: Array[Color] = []
		var hasta := _tramo.esparcido_hasta()
		for i in cuantos:
			var p := zona.position + Vector2(rng.randf(), rng.randf()) * zona.size
			var s := _tramo.terreno.s_propio_en(p)
			if s < -hasta:
				continue
			var d := _densidad(densidad, s)
			var hueco := tipo == &"matas" and _tramo.hueco_con_hierba(p)
			if hueco:  # hierba en el hueco de una losa que falta
				d = maxima
			if rng.randf() * maxima >= d or not _libre(p, hueco):
				continue
			var esc := rng.randf_range(tam[0] as float, tam[1] as float)
			var b := Basis(Vector3.UP, rng.randf() * TAU)
			if tipo == &"hojas":
				b = b * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
			var hundido := -0.3 * esc if tipo == &"piedras" else 0.004
			var paleta: Array = COLORES[tipo]
			var color := (paleta[rng.randi() % paleta.size()] as Color) * rng.randf_range(0.85, 1.15)
			if not _se_queda(p, s, d, densidad, criba):
				continue
			pts.append(p)
			transformadas.append(Transform3D(b.scaled(Vector3.ONE * esc), Vector3(p.x, _tramo.terreno.h_en(p) + hundido, p.y)))
			colores.append(color)
		posiciones[tipo] = pts
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _malla(tipo)
		mm.instance_count = pts.size()
		for i in pts.size():
			mm.set_instance_transform(i, transformadas[i])
			mm.set_instance_color(i, colores[i])
		var mat := ShaderMaterial.new()
		mat.shader = sombreador
		mat.set_shader_parameter(&"tipo", TIPOS.keys().find(tipo))
		mat.set_shader_parameter(&"ruido", ruido)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = String(tipo)
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)



func _densidad(densidad: Array, s: float) -> float:
	return densidad[0] if s < 0.0 else (densidad[1] if s <= UMBRAL_CENTRO else densidad[2])


## Criba de una pieza ya sorteada: fuera si la celda es de otro tramo; donde un vecino ha abierto camino, solo queda la
## parte que corresponde a la densidad nueva.
func _se_queda(p: Vector2, propio: float, antes: float, densidad: Array, criba: RandomNumberGenerator) -> bool:
	if not _vecindad.has_point(p + _tramo.desplazamiento()):
		return true
	var dueno := _tramo.nivel.dueno(p + _tramo.desplazamiento())
	if dueno and dueno != _tramo:
		return false
	var s := _tramo.terreno.s_en(p)
	if s <= propio + 0.001 or s < 0.0:
		return true
	return criba.randf() * antes < _densidad(densidad, s)


func _malla(tipo: StringName) -> Mesh:
	match tipo:
		&"piedras":
			return Recursos.obtener(&"esparcido_piedra", Geometria.roca.bind(SEMILLA))
		&"matas":
			return Recursos.obtener(&"esparcido_mata", Geometria.mata.bind(1.0, 7, SEMILLA))
	return Recursos.obtener(&"esparcido_hoja", _hoja)


## Hoja seca: un rombo de 1 m de largo doblado por el nervio (el centro levantado), para escalar.
static func _hoja() -> ArrayMesh:
	var punta_a := Vector3(0, 0, -0.5)
	var punta_b := Vector3(0, 0, 0.5)
	var izq := Vector3(-0.22, 0, 0.05)
	var der := Vector3(0.22, 0, 0.05)
	var nervio := Vector3(0, 0.07, 0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t: Array in [[punta_a, nervio, izq], [nervio, punta_b, izq], [punta_a, der, nervio], [nervio, der, punta_b]]:
		for v: Vector3 in t:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Lo que queda prohibido: junto a los objetos con colisión y lo que diga el tramo.
func _libre(p: Vector2, en_hueco := false) -> bool:
	var c := Vector2i(((p - _origen) / CELDA).floor())
	if c.x >= 0 and c.y >= 0 and c.x < _nx and c.y < _nz and _prohibido[c.y * _nx + c.x] == 1:
		return false
	return _tramo.admite_esparcido(p, en_hueco)


## Celdas a menos de HUECO_OBJETOS (más media diagonal de celda) de una caja con colisión: así cualquier punto de una
## celda libre queda lejos de verdad.
func _marcar_objetos(zona: Rect2) -> void:
	_origen = zona.position
	_nx = ceili(zona.size.x / CELDA)
	_nz = ceili(zona.size.y / CELDA)
	_prohibido.resize(_nx * _nz)
	_prohibido.fill(0)
	var hueco := HUECO_OBJETOS + CELDA * 0.71
	for o: Array in _tramo.objetos_solidos():
		if not o[4]:
			continue
		var c: Vector2 = o[1]
		var tam: Vector3 = o[2]
		var giro := deg_to_rad(o[3] as float)
		var r := Vector2(tam.x, tam.z).length() * 0.5 + hueco
		for j in range(maxi(floori((c.y - r - _origen.y) / CELDA), 0), mini(ceili((c.y + r - _origen.y) / CELDA), _nz)):
			for i in range(maxi(floori((c.x - r - _origen.x) / CELDA), 0), mini(ceili((c.x + r - _origen.x) / CELDA), _nx)):
				var centro := _origen + (Vector2(i, j) + Vector2(0.5, 0.5)) * CELDA
				var l := (centro - c).rotated(giro)
				var q := Vector2(maxf(absf(l.x) - tam.x * 0.5, 0.0), maxf(absf(l.y) - tam.z * 0.5, 0.0))
				if q.length() < hueco:
					_prohibido[j * _nx + i] = 1
