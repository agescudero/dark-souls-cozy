class_name TramoCamara
extends Tramo
## Tramo 3 del tutorial, «La cámara de la llama», construido desde MapaCamara: el pasillo tras la puerta drazga del foso,
## la escalinata, la cámara del jefe y la salida (CampoCamara), el decorado en greybox (DecoradoCamara), bosque, un
## Marker3D por beat. Con el combate del jefe (`CombateMagoNegro`) y sus dos sellos de brasas.

const SEMILLA := 23
const VISTA := 35.264  ## grados: lo que baja la cámara
const ALTO_ARBOL := 7.5  ## m: lo más alto que llega un árbol (copa incluida)
const ALCANCE_TAPA := 12.0  ## m: más lejos de lo pisable que esto, un árbol no tapa nada

var combate: CombateMagoNegro  ## el jefe, los nueve y los sellos (t3-ritual-fase1)
var sello_entrada: SelloBrasas
var sello_salida: SelloBrasas
var arcano: ArcanoCamara  ## la vista arcana: pretil, puente y oratorio (tarea vista-arcana)
var atmosfera: AtmosferaCamara  ## luz, partículas y sonido (t3-atmosfera)

var _relieve: CampoCamara  ## se calcula la primera vez que se pregunta (también sin árbol de escena)
var _decorado: DecoradoCamara


func _init() -> void:
	rng.seed = SEMILLA


func recursos() -> PackedStringArray:
	return PackedStringArray(["res://escenas/esqueleto.tscn", "res://escenas/esqueleto_mago.tscn", "res://escenas/esqueleto_sin_escudo.tscn", "res://escenas/llama_esperanza.tscn", "res://escenas/mago_negro.tscn", "res://arte/drazgo/drazgo_arco_v1.glb", "res://arte/drazgo/drazgo_brasero_v1.glb", "res://arte/drazgo/drazgo_circulo_ritual_v1.glb", "res://arte/drazgo/drazgo_columna_rota_v1.glb", "res://arte/drazgo/drazgo_contrafuerte_monumental_v1.glb", "res://arte/drazgo/drazgo_grabado_g1_ofrenda_v1.glb", "res://arte/drazgo/drazgo_grabado_g2_vigilia_v1.glb", "res://arte/drazgo/drazgo_grabado_g3_diosa_luna_v1.glb", "res://arte/drazgo/drazgo_grabado_g4_sombra_v1.glb", "res://arte/drazgo/drazgo_grabado_g5_ultima_llama_v1.glb", "res://arte/drazgo/drazgo_media_columna_v1.glb", "res://arte/drazgo/drazgo_muro_alto_2_v1.glb", "res://arte/drazgo/drazgo_muro_monumental_2_v1.glb", "res://arte/drazgo/drazgo_muro_monumental_4_v1.glb", "res://arte/drazgo/drazgo_panel_relieve_v1.glb", "res://arte/drazgo/drazgo_pila_ritual_v1.glb"])


func pasos() -> Array[Callable]:
	return [pasos_suelo,
		func() -> Array[Callable]:
			_decorado = DecoradoCamara.new(self)
			return _decorado.pasos(),
		construir_bosque, pasos_esparcido, _marcadores,
		func() -> void:
			sello_entrada = _sello("SelloEntrada", MapaCamara.SELLO_ENTRADA, MapaCamara.ALTO_SELLO_ENTRADA, Vector3(0, 0, -1))
			sello_salida = _sello("SelloSalida", MapaCamara.SELLO_SALIDA, MapaCamara.ALTO_SELLO_SALIDA, Vector3(0, 0, 1))
			sello_salida.encender(0.0),  # arde desde antes de que llegue el caballero
		func() -> void:
			atmosfera = AtmosferaCamara.new()  # antes del combate: crea las luces de los braseros y la llama de la pila que él busca
			atmosfera.name = "Atmosfera"
			add_child(atmosfera),
		func() -> void:
			var vegetacion := VegetacionCamara.new()
			vegetacion.name = "Vegetacion"
			add_child(vegetacion),
		func() -> void:
			arcano = ArcanoCamara.new()  # antes del combate: la derrota lo activa en su fotograma 84
			add_child(arcano),
		func() -> void:
			combate = CombateMagoNegro.new()
			combate.name = "Combate"
			combate.sello_entrada = sello_entrada
			combate.sello_salida = sello_salida
			add_child(combate)
			atmosfera.vincular(sello_salida, combate)]


## Para los guiones que cruzan este tramo probando otra cosa: sin jefe, esqueletos ni sellos (el «Continuará…» es del tramo 4).
func apagar() -> void:
	apagar_combate()


## Sin jefe, sin esqueletos, sin sellos y sin trigger (los guiones que recorren la cámara probando otra cosa).
func apagar_combate() -> void:
	combate.apagar()
	sello_entrada.apagar(0.0)
	sello_salida.apagar(0.0)


func mapa() -> Rect2:
	return MapaCamara.MAPA


func margen() -> float:
	return MapaCamara.MARGEN


func campo() -> CampoCamara:
	if not _relieve:
		_relieve = CampoCamara.new(cocido())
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
	return not MapaCamara.admite_arbol(p) or tapa_lo_pisable(p) or MapaCamara.en_huella_arcana(p, MapaCamara.ARCANO_MARGEN_ARBOL)


## ¿Un árbol en «p» taparía a alguien que estuviera en lo pisable, mirando la cámara (al sureste, bajando 35°)?
func tapa_lo_pisable(p: Vector2) -> bool:
	var c := campo()
	if c.s(p) < -ALCANCE_TAPA and not MapaCamara.en_huella_arcana(p, ALCANCE_TAPA):
		return false
	var h := c.h(p) + ALTO_ARBOL
	var sube := tan(deg_to_rad(VISTA))
	var d := 0.5
	while d < ALCANCE_TAPA:
		var q := p - Vector2(d, d) * sqrt(0.5)  # detrás del árbol, mirando desde la cámara
		if c.s(q) > 0.0 and h - c.h(q) > d * sube:
			return true
		if h - MapaCamara.ARCANO_ALTURA > d * sube and MapaCamara.en_huella_arcana(q, 0.0):
			return true  # el puente y el oratorio (flotan a +10) cuentan como pisables
		if nivel:  # lo pisable de los demás tramos (el pasillo del tramo 4 empieza donde acaba la salida de este)
			var w := q + desplazamiento()
			if nivel.transitable(w) > 0.0 and h + position.y - nivel.altura_pisable(w) > d * sube:
				return true
		d += 0.5
	return false


## El paso del borde de la cámara por el que el terreno no levanta su pared invisible: la boca del puente arcano.
func caja_paso() -> Rect2:
	return Rect2(27.0, 16.5, 2.0, 3.0)


func paso_limites(p: Vector2) -> bool:
	return p.x >= 27.0 and p.x <= 29.0 and p.y >= 16.6 and p.y <= 19.4


func objetos_solidos() -> Array:
	return _decorado.solidos if _decorado else []


## En el bosque profundo no se ve entre los árboles.
func esparcido_hasta() -> float:
	return 4.0


## Nada sobre lo pisable.
func admite_esparcido(p: Vector2, _en_hueco: bool) -> bool:
	return campo().s(p) < -0.3 and not MapaCamara.en_huella_arcana(p, 1.0)


func material_suelo() -> ShaderMaterial:
	var m := super()
	m.set_shader_parameter(&"mas_musgo", 0.3)
	return m


## Un sello de brasas entre dos puntos locales (a ras del suelo de la cámara), empujando hacia «hacia».
func _sello(nombre: String, extremos: Array[Vector2], alto: float, hacia: Vector3) -> SelloBrasas:
	var s := SelloBrasas.new()
	s.name = nombre
	s.ancho = extremos[0].distance_to(extremos[1])
	s.alto_visible = alto
	s.hacia = hacia
	s.position = Vector3((extremos[0].x + extremos[1].x) / 2.0, MapaCamara.ALTURA_CAMARA, extremos[0].y)
	add_child(s)
	return s

# --- Marcadores ------------------------------------------------------------------------------------------

func _marcadores() -> void:
	for nombre: StringName in MapaCamara.BEATS:
		var p: Vector2 = MapaCamara.BEATS[nombre]
		var m := Marker3D.new()
		m.name = nombre
		m.position = Vector3(p.x, MapaCamara.altura(p), p.y)
		add_child(m)
