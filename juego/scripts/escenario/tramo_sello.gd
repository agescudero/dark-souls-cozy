class_name TramoSello
extends Tramo
## Tramo 4 del tutorial, «El sello drazgo», construido desde MapaSello: el pasillo del relieve, la escalinata, la sala del
## sello con su puerta grande, el mirador y el arranque de la bajada (CampoSello), el decorado en greybox (DecoradoSello),
## bosque, un Marker3D por beat (T4_B06…T4_B11) y el arranque de la bajada. Sin enemigos ni checkpoint.
## Es el último tramo de la lista; el dibujo acaba en z = 46, donde empieza el del tramo 3 (ver MapaSello.MAPA).

const SEMILLA := 29
const VISTA := 35.264  ## grados: lo que baja la cámara
const ALTO_ARBOL := 7.5  ## m: lo más alto que llega un árbol (copa incluida)
const ALCANCE_TAPA := 12.0  ## m: más lejos de lo pisable que esto, un árbol no tapa nada
const RADIO_COPA := 1.4  ## m: medio ancho de una copa

var panoramica: Panoramica  ## el plano de Lordania del mirador (t4-panoramica)
var puerta: PuertaDrazga  ## la puerta grande de la sala (cerrada); `abrir_ya()` es el atajo de los guiones y de la tecla F9
var sala: SalaSello  ## el puzle de la sala (cristales, hilos, sello y secuencia de apertura)
var atmosfera: AtmosferaSello  ## luz, partículas y sonido de la noche (t4-atmosfera)

var _relieve: CampoSello  ## se calcula la primera vez que se pregunta (también sin árbol de escena)
var _decorado: DecoradoSello


func _init() -> void:
	rng.seed = SEMILLA


func recursos() -> PackedStringArray:
	return PackedStringArray(["res://escenas/cristal_drazgo.tscn", "res://arte/drazgo/drazgo_balaustrada_caida_2_v1.glb", "res://arte/drazgo/drazgo_balaustrada_entera_2_v1.glb", "res://arte/drazgo/drazgo_contrafuerte_monumental_v1.glb", "res://arte/drazgo/drazgo_muro_alto_2_v1.glb", "res://arte/drazgo/drazgo_muro_bajo_2_v1.glb", "res://arte/drazgo/drazgo_muro_monumental_2_v1.glb", "res://arte/drazgo/drazgo_muro_monumental_4_v1.glb", "res://arte/drazgo/drazgo_pedestal_alto_v1.glb", "res://arte/drazgo/drazgo_puerta_losa_grande_v1.glb", "res://arte/drazgo/drazgo_relieve_baston_v1.glb"])


func pasos() -> Array[Callable]:
	return [pasos_suelo,
		func() -> Array[Callable]:
			_decorado = DecoradoSello.new(self)
			return _decorado.pasos(),
		func() -> void: puerta = _decorado.puerta,
		func() -> void:
			sala = SalaSello.new()
			sala.name = "SalaSello"
			sala.puerta = puerta
			add_child(sala),
		construir_bosque, pasos_esparcido, _marcadores,
		func() -> void:
			atmosfera = AtmosferaSello.new()
			atmosfera.name = "Atmosfera"
			add_child(atmosfera),
		func() -> void:
			var vegetacion := VegetacionSello.new()
			vegetacion.name = "Vegetacion"
			add_child(vegetacion),
		func() -> void:
			panoramica = Panoramica.new()
			add_child(panoramica)]


## Para los guiones que cruzan este tramo probando otra cosa: sin panorámica.
func apagar() -> void:
	panoramica.apagar()


func mapa() -> Rect2:
	return MapaSello.MAPA


func cede(p: Vector2) -> bool:
	return p.x < MapaSello.CEDE_OESTE


func margen() -> float:
	return MapaSello.MARGEN


func campo() -> CampoSello:
	if not _relieve:
		_relieve = CampoSello.new(cocido())
	return _relieve


func transitable(p: Vector2) -> float:
	return campo().s(p)


func altura(p: Vector2) -> float:
	return campo().h(p)


## La ladera sigue más allá del dibujo, en el bosque de fondo.
func altura_fondo(p: Vector2) -> float:
	return altura(p)


func bloquea_activacion() -> bool:
	return panoramica != null and panoramica.en_curso


func zona_en(p: Vector2) -> StringName:
	return MapaSello.zona_en(p)


func suelo_en(p: Vector2) -> StringName:
	return MapaSello.suelo_en(p)


func color_suelo(p: Vector2) -> Vector2:
	return Vector2(smoothstep(-0.25, 0.25, campo().losas(p)), 0.0)


func admite_arbol(p: Vector2) -> bool:
	return MapaSello.admite_arbol(p)


## Después del reparto: el resto del bosque no cambia. Fuera, los árboles que se pondrían entre la cámara y lo pisable.
func estorba_arbol(p: Vector2) -> bool:
	return not MapaSello.admite_arbol(p) or tapa_lo_pisable(p)

## ¿Un árbol en «p» taparía a alguien que estuviera en lo pisable, mirando la cámara (al sureste, bajando 35°)? La copa mide
## ±RADIO_COPA de ancho: se mira el eje y los dos lados.
func tapa_lo_pisable(p: Vector2) -> bool:
	var c := campo()
	var w := p + desplazamiento()
	if c.s(p) < -ALCANCE_TAPA and nivel.transitable(w) < -ALCANCE_TAPA:
		return false
	var h := c.h(p) + ALTO_ARBOL
	var sube := tan(deg_to_rad(VISTA))
	var lado := Vector2(1, -1).normalized()
	for ancho: float in [0.0, -RADIO_COPA, RADIO_COPA]:
		var d := 0.5
		while d < ALCANCE_TAPA:
			var q := p + lado * ancho - Vector2(d, d) * sqrt(0.5)  # detrás del árbol, mirando desde la cámara
			if c.s(q) > 0.0 and h - c.h(q) > d * sube:
				return true
			var qm := q + desplazamiento()  # y lo pisable de los vecinos (la entrada del tramo 5 queda detrás)
			if nivel.transitable(qm) > 0.0 and h + position.y - nivel.altura_pisable(qm) > d * sube:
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
	for nombre: StringName in MapaSello.BEATS:
		var p: Vector2 = MapaSello.BEATS[nombre]
		var m := Marker3D.new()
		m.name = nombre
		m.position = Vector3(p.x, MapaSello.altura(p), p.y)
		add_child(m)
