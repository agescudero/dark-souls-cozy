class_name TramoCamara
extends Tramo
## Tramo 3 del tutorial, «La cámara de la llama», construido desde MapaCamara: el pasillo tras la puerta drazga del foso,
## la escalinata, la cámara del jefe y la salida (CampoCamara), el decorado en greybox (DecoradoCamara), bosque, un
## Marker3D por beat y, en la salida, el «Continuará…» provisional. De momento sin jefe ni sellos (t3-ritual-fase1…).

const SEMILLA := 23
const VISTA := 35.264  ## grados: lo que baja la cámara
const ALTO_ARBOL := 7.5  ## m: lo más alto que llega un árbol (copa incluida)
const ALCANCE_TAPA := 12.0  ## m: más lejos de lo pisable que esto, un árbol no tapa nada

var fin: FinProvisional

var _relieve: CampoCamara  ## se calcula la primera vez que se pregunta (también sin árbol de escena)
var _decorado: DecoradoCamara


func _init() -> void:
	rng.seed = SEMILLA


func _ready() -> void:
	construir_suelo()
	_decorado = DecoradoCamara.new(self)
	_decorado.construir()
	construir_bosque()
	construir_esparcido()
	_marcadores()
	fin = FinProvisional.new()
	fin.name = "FinProvisional"
	fin.a = MapaCamara.FIN_A
	fin.b = MapaCamara.FIN_B
	add_child(fin)


## Para los guiones que cruzan este tramo probando otra cosa: sin «Continuará…».
func apagar() -> void:
	fin.process_mode = Node.PROCESS_MODE_DISABLED


func mapa() -> Rect2:
	return MapaCamara.MAPA


func margen() -> float:
	return MapaCamara.MARGEN


func campo() -> CampoCamara:
	if not _relieve:
		_relieve = CampoCamara.new()
	return _relieve


func transitable(p: Vector2) -> float:
	return campo().s(p)


func altura(p: Vector2) -> float:
	return campo().h(p)


## La ladera sigue más allá del dibujo, en el bosque de fondo.
func altura_fondo(p: Vector2) -> float:
	return altura(p)


func zona_en(p: Vector2) -> StringName:
	return MapaCamara.zona_en(p)


func suelo_en(p: Vector2) -> StringName:
	return MapaCamara.suelo_en(p)


func color_suelo(p: Vector2) -> Vector2:
	return Vector2(smoothstep(-0.25, 0.25, campo().losas(p)), 0.0)


func admite_arbol(p: Vector2) -> bool:
	return MapaCamara.admite_arbol(p)


## Después del reparto: el resto del bosque no cambia. Fuera, los árboles que se pondrían entre la cámara y lo pisable.
func estorba_arbol(p: Vector2) -> bool:
	return not MapaCamara.admite_arbol(p) or tapa_lo_pisable(p)


## ¿Un árbol en «p» taparía a alguien que estuviera en lo pisable, mirando la cámara (al sureste, bajando 35°)?
func tapa_lo_pisable(p: Vector2) -> bool:
	var c := campo()
	if c.s(p) < -ALCANCE_TAPA:
		return false
	var h := c.h(p) + ALTO_ARBOL
	var sube := tan(deg_to_rad(VISTA))
	var d := 0.5
	while d < ALCANCE_TAPA:
		var q := p - Vector2(d, d) * sqrt(0.5)  # detrás del árbol, mirando desde la cámara
		if c.s(q) > 0.0 and h - c.h(q) > d * sube:
			return true
		d += 0.5
	return false


func objetos_solidos() -> Array:
	return _decorado.solidos if _decorado else []


## En el bosque profundo no se ve entre los árboles.
func esparcido_hasta() -> float:
	return 4.0


## Nada sobre lo pisable.
func admite_esparcido(p: Vector2, _en_hueco: bool) -> bool:
	return campo().s(p) < -0.3


func material_suelo() -> ShaderMaterial:
	var m := super()
	m.set_shader_parameter(&"mas_musgo", 0.3)
	return m


# --- Marcadores ------------------------------------------------------------------------------------------

func _marcadores() -> void:
	for nombre: StringName in MapaCamara.BEATS:
		var p: Vector2 = MapaCamara.BEATS[nombre]
		var m := Marker3D.new()
		m.name = nombre
		m.position = Vector3(p.x, MapaCamara.altura(p), p.y)
		add_child(m)
