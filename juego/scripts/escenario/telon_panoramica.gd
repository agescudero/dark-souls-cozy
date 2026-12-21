class_name TelonPanoramica
extends MeshInstance3D
## Un telón de la panorámica de Lordania (tarea t4-panoramica): sector de 195° (de −120° a +75°) a la distancia de su capa, con su centro en el punto de asomo. Sin arte definitivo lo forman siluetas planas
## (franja de horizonte + los lugares de la capa, de `MapaPanoramica`); si existe `res://arte/panoramica/c<N>.png`
## (RGBA 4096 × 1024, cilíndrica, de `arte-panoramica-lordania`: −120°…+75° × −15°…+30,24°, filas lineales en tan) se usa esa textura. La capa `&"cielo"` lleva las estrellas y
## el disco de luna. Material sin sombreado, sin niebla y sin escritura de profundidad: se dibujan de atrás adelante por
## `render_priority`. Los ángulos son exactos (esfera de radio la distancia), no tangentes de cilindro.

const PASO_RUMBO := 1.5  ## grados entre los cortes de la franja de horizonte
const ESTRELLAS := 220
const RUTA_AULLIDO := "res://arte/panoramica/aullido.png"  ## la forma del Aullido (capa propia con alfa, mismo sector que las demás)
const FILAS_ARTE := 24  ## filas de la malla con arte (repartidas por tan de la elevación)
const COLUMNAS_ARTE := 39  ## 5° por columna

var capa: StringName  ## C2…C5, `&"cielo"` o `&"aullido"` (la malla del arte para el Aullido; su material lo pone `Panoramica`)
var con_arte := false  ## verdadero si la malla es la del arte definitivo (no la de siluetas)
var _construido := false


func _init(capa_: StringName = &"C2") -> void:
	capa = capa_
	name = "Telon%s" % String(capa).capitalize()
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## La distancia del telón a su centro.
func distancia() -> float:
	if capa == &"cielo":
		return MapaPanoramica.DISTANCIA_CIELO
	if capa == &"aullido":
		return (MapaPanoramica.DISTANCIAS[&"C3"] as float) * 0.99  # justo delante de C3, donde está la Catedral
	return MapaPanoramica.DISTANCIAS[capa] as float


## Ruta de la textura definitiva de esta capa (`c2.png`… `c5.png`, tal como las exporta `panoramica.py`).
func ruta_textura() -> String:
	return RUTA_AULLIDO if capa == &"aullido" else "res://arte/panoramica/%s.png" % String(capa).to_lower()


## Construye la malla y el material la primera vez (a media pantalla del primer plano, no al arrancar). El Aullido solo
## recibe la malla: su material (sombreador) lo pone quien lo crea.
func construir() -> void:
	if _construido:
		return
	_construido = true
	if capa == &"aullido":
		con_arte = true
		mesh = Recursos.obtener(&"telon_aullido_arte", malla_con_arte)
		return
	var textura := ruta_textura()
	con_arte = capa != &"cielo" and ResourceLoader.exists(textura)
	mesh = Recursos.obtener(&"telon_%s_%s" % [capa, "arte" if con_arte else "siluetas"], malla_con_arte if con_arte else _malla_siluetas)
	material_override = Recursos.obtener(&"telon_mat_%s_%s" % [capa, "arte" if con_arte else "siluetas"], _material.bind(con_arte, textura))


func _prioridad() -> int:
	return -10 + (MapaPanoramica.CAPAS.find(capa) if capa != &"cielo" else -1)


func _material(con_arte: bool, textura: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.no_depth_test = false
	m.render_priority = _prioridad()
	if con_arte:
		m.albedo_texture = load(textura) as Texture2D
		m.texture_repeat = false  # los bordes se sujetan: nada de costuras al otro lado
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	else:
		m.vertex_color_use_as_albedo = true
	return m


func _p(rumbo: float, elevacion: float) -> Vector3:
	return GuionPanoramica.punto_en_cilindro(Vector3.ZERO, distancia(), rumbo, elevacion)


# --- Siluetas provisionales --------------------------------------------------------------------------

func _malla_siluetas() -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	if capa == &"cielo":
		_cielo(v, c)
	else:
		_horizonte(v, c)
		for l: Array in MapaPanoramica.LUGARES:
			if l[2] == capa:
				var color: Color = l[7] if l[7] != null else (MapaPanoramica.COLORES[capa] as Color)
				for poli: PackedVector2Array in MapaPanoramica.poligonos(l[0] as StringName):
					_poligono(v, c, poli, color)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


## La franja de cordillera: del fondo del telón al horizonte, cortada cada PASO_RUMBO grados.
func _horizonte(v: PackedVector3Array, c: PackedColorArray) -> void:
	var color: Color = MapaPanoramica.COLORES[capa]
	var abajo := color.darkened(0.25)
	var r := MapaPanoramica.ARCO_DESDE
	while r < MapaPanoramica.ARCO_HASTA - 0.001:
		var r2 := minf(r + PASO_RUMBO, MapaPanoramica.ARCO_HASTA)
		var a1 := _p(r, MapaPanoramica.ELEV_MIN)
		var a2 := _p(r2, MapaPanoramica.ELEV_MIN)
		var b1 := _p(r, MapaPanoramica.horizonte(capa, r))
		var b2 := _p(r2, MapaPanoramica.horizonte(capa, r2))
		v.append_array([a1, b1, b2, a1, b2, a2])
		c.append_array([abajo, color, color, abajo, color, abajo])
		r = r2


func _poligono(v: PackedVector3Array, c: PackedColorArray, poli: PackedVector2Array, color: Color) -> void:
	var tri := Geometry2D.triangulate_polygon(poli)
	for i in tri:
		v.append(_p(poli[i].x, poli[i].y))
		c.append(color)


## Estrellas (cuadraditos pálidos, deterministas) y el disco de luna con su halo.
func _cielo(v: PackedVector3Array, c: PackedColorArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for k in ESTRELLAS:
		var r := rng.randf_range(MapaPanoramica.ARCO_DESDE, MapaPanoramica.ARCO_HASTA)
		var e := rng.randf_range(-3.0, MapaPanoramica.ELEV_MAX)
		var brillo := rng.randf_range(0.35, 0.85)
		var tam := rng.randf_range(0.05, 0.13)
		_disco(v, c, r, e, tam, 4, Color(0.7 * brillo, 0.78 * brillo, 0.95 * brillo, 1.0))
	var luna: Dictionary = MapaPanoramica.LUNA
	var color: Color = luna["color"]
	var radio: float = (luna["diametro"] as float) * 0.5
	# El halo: tres anillos cada vez más tenues y grandes.
	for k in 3:
		var f := 4.0 - k * 1.1
		_disco(v, c, luna["rumbo"] as float, luna["elevacion"] as float, radio * f, 24, Color(color.r, color.g, color.b, 0.05 + 0.03 * k))
	_disco(v, c, luna["rumbo"] as float, luna["elevacion"] as float, radio, 24, color)


## Un disco plano (n lados) de «radio» grados centrado en rumbo/elevación.
func _disco(v: PackedVector3Array, c: PackedColorArray, rumbo: float, elevacion: float, radio: float, n: int, color: Color) -> void:
	var dir := GuionPanoramica.direccion(rumbo, elevacion)
	var este := Vector3.UP.cross(dir).normalized()
	var arriba := dir.cross(este).normalized()
	var rad := deg_to_rad(radio) * distancia()
	var centro := dir * distancia()
	for i in n:
		var a1 := TAU * i / n
		var a2 := TAU * (i + 1) / n
		v.append(centro)
		v.append(centro + (este * cos(a1) + arriba * sin(a1)) * rad)
		v.append(centro + (este * cos(a2) + arriba * sin(a2)) * rad)
		c.append_array([color, color, color])


# --- Con el arte definitivo --------------------------------------------------------------------------

## El sector del arte con UV: u de −120° a +75° (lineal en el rumbo) y v de +30,24° (arriba) a −15° (abajo), lineal en
## tan(elevación) como las filas del PNG (cilindro verdadero). Los vértices son exactos sobre la esfera de radio la distancia.
func malla_con_arte() -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var ancho := MapaPanoramica.ARCO_HASTA - MapaPanoramica.ARCO_DESDE
	var tan_bajo := tan(deg_to_rad(MapaPanoramica.ARTE_ELEV_MIN))
	var tan_alto := tan(deg_to_rad(MapaPanoramica.ARTE_ELEV_MAX))
	for j in FILAS_ARTE:
		for i in COLUMNAS_ARTE:
			for d: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var q := Vector2(float(i + d.x) / COLUMNAS_ARTE, float(j + d.y) / FILAS_ARTE)
				var elevacion := rad_to_deg(atan(tan_alto - q.y * (tan_alto - tan_bajo)))
				v.append(_p(MapaPanoramica.ARCO_DESDE + q.x * ancho, elevacion))
				uv.append(q)
	# La prolongación hacia abajo: una tira con v = 1 (la textura se sujeta y repite su última fila).
	for i in COLUMNAS_ARTE:
		for d: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
			var u := float(i + d.x) / COLUMNAS_ARTE
			v.append(_p(MapaPanoramica.ARCO_DESDE + u * ancho, MapaPanoramica.ARTE_ELEV_MIN if d.y == 0 else MapaPanoramica.ARTE_ELEV_PROLONGA))
			uv.append(Vector2(u, 1.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
