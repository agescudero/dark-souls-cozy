class_name EsparcidoTutorial
extends Node3D
## Piedrecitas, hojas secas y matas de hierba esparcidas por el suelo del tutorial (tarea mejora-tutorial): un
## MultiMeshInstance3D por tipo (miles de piezas en una sola llamada de dibujo), sin sombras propias ni colisión.
##
## Densidad por zona según la distancia con signo a lo transitable (s): bosque (s < 0), borde del camino
## (0 ≤ s ≤ 1) y centro del camino (s > 1). Nunca sobre losas, agua, el puente ni a < 0,3 m de un objeto con
## colisión. Solo en el mapa más 3 m: más allá, el bosque ya lo tapa. Semilla fija.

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

## Dónde ha quedado cada pieza, por tipo (para las pruebas: sin ventana, el MultiMesh no se lee).
var posiciones := {}

var _s_en: Callable
var _h_en: Callable
var _prohibido := PackedByteArray()
var _origen := Vector2.ZERO
var _nx := 0
var _nz := 0


## s_en(p) → distancia con signo a lo transitable; h_en(p) → altura del suelo dibujado.
func _init(s_en: Callable, h_en: Callable) -> void:
	name = "Esparcido"
	_s_en = s_en
	_h_en = h_en


func _ready() -> void:
	var zona := MapaTutorial.MAPA.grow(MARGEN)
	_marcar_objetos(zona)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEMILLA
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
		for i in cuantos:
			var p := zona.position + Vector2(rng.randf(), rng.randf()) * zona.size
			var s: float = _s_en.call(p)
			var d: float = densidad[0] if s < 0.0 else (densidad[1] if s <= UMBRAL_CENTRO else densidad[2])
			var hueco := tipo == &"matas" and p.x > 70.0 and MapaTutorial.en_hueco_de_losa(p, 0.15)
			if hueco:  # hierba en el hueco de una losa que falta
				d = maxima
			if rng.randf() * maxima >= d or not _libre(p, hueco):
				continue
			var esc := rng.randf_range(tam[0] as float, tam[1] as float)
			var b := Basis(Vector3.UP, rng.randf() * TAU)
			if tipo == &"hojas":
				b = b * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
			var hundido := -0.3 * esc if tipo == &"piedras" else 0.004
			pts.append(p)
			transformadas.append(Transform3D(b.scaled(Vector3.ONE * esc), Vector3(p.x, (_h_en.call(p) as float) + hundido, p.y)))
			var paleta: Array = COLORES[tipo]
			colores.append((paleta[rng.randi() % paleta.size()] as Color) * rng.randf_range(0.85, 1.15))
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


## Lo que queda prohibido por zona: losas (salvo el hueco de una losa que falta), agua y puente.
func _libre(p: Vector2, en_hueco := false) -> bool:
	var c := Vector2i(((p - _origen) / CELDA).floor())
	if c.x >= 0 and c.y >= 0 and c.x < _nx and c.y < _nz and _prohibido[c.y * _nx + c.x] == 1:
		return false
	if p.x > 70.0:  # solo allí hay losas (meseta de las ruinas y salida norte)
		var losa := maxf(MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS),
				MapaTutorial.caja_con_signo(p, MapaTutorial.SALIDA_NORTE))
		if losa > -0.6 and not en_hueco:
			return false
	if p.x > 48.0 and p.x < 70.0:  # el arroyo y el puente
		if MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO) < MapaTutorial.ANCHO_ARROYO * 0.5 + 0.05:
			return false
		if MapaTutorial.en_puente(p) > -0.25:
			return false
	return true


## Celdas a menos de HUECO_OBJETOS (más media diagonal de celda) de una caja con colisión: así cualquier punto de una
## celda libre queda lejos de verdad.
func _marcar_objetos(zona: Rect2) -> void:
	_origen = zona.position
	_nx = ceili(zona.size.x / CELDA)
	_nz = ceili(zona.size.y / CELDA)
	_prohibido.resize(_nx * _nz)
	_prohibido.fill(0)
	var hueco := HUECO_OBJETOS + CELDA * 0.71
	for o: Array in MapaTutorial.OBJETOS:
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
