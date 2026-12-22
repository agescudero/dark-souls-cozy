class_name TramoDescenso
extends Tramo
## Tramo 5 del tutorial, «El Descenso de los Caídos», en greybox, construido desde MapaDescenso: la bajada del mirador al
## poblado. Suelo (CampoDescenso), rocas, arroyo y orla del límite (DecoradoDescenso), un bosque despejado que se inclina
## ladera abajo, un Marker3D por beat (T5_B01…T5_B14), sus encuentros (EncuentrosDescenso), el campo de los troncos
## (TramoDescensoTroncos), el «Continuará…» provisional, los enemigos del vado (EncuentroVado) y el ejército de la
## explanada (Ejercito). Es el último tramo de la lista.

const SEMILLA := 21
const VISTA := 35.264  ## grados: lo que baja la cámara
const ALTO_ARBOL := 7.5  ## m: lo más alto que llega un árbol (copa incluida)
const ALTO_COPA := 5.0  ## m: a qué altura está la copa (lo que se desplaza al inclinarse)
const ALCANCE_TAPA := 12.0  ## m: más lejos de lo pisable que esto, un árbol no tapa nada
const RADIO_COPA := 1.4  ## m: medio ancho de una copa
const ARBOLES_QUE_QUEDAN := 55  ## % del bosque de los otros tramos
const MARGEN_CAUCE := 6.0  ## m alrededor del agua del vado en los que solo lo pisable es suelo seguro
const INCLINACION := Vector2(5.0, 10.0)  ## grados

var fin: FinProvisional
var troncos: TramoDescensoTroncos  ## el campo de los troncos (⑥ y ⑦)
var entrada: EntradaDescenso
var vado: EncuentroVado
var decorado: DecoradoDescenso
var encuentros: EncuentrosDescenso  ## null si un guion lo ha apagado
var ejercito: Ejercito
var _relieve: CampoDescenso  ## se calcula la primera vez que se pregunta (también sin árbol de escena)


func _init() -> void:
	rng.seed = SEMILLA


func _ready() -> void:
	construir_suelo()
	decorado = DecoradoDescenso.new(self)
	decorado.construir()
	decorado.construir_orla()
	construir_bosque()
	construir_esparcido()
	_marcadores()
	encuentros = EncuentrosDescenso.new(self)
	add_child(encuentros)
	troncos = TramoDescensoTroncos.new()
	troncos.name = "Troncos"
	add_child(troncos)
	fin = FinProvisional.new()
	fin.name = "FinProvisional"
	fin.a = MapaDescenso.FIN_A
	fin.b = MapaDescenso.FIN_B
	add_child(fin)
	vado = EncuentroVado.new()
	vado.name = "EncuentroVado"
	add_child(vado)
	entrada = EntradaDescenso.new()
	entrada.name = "Entrada"
	add_child(entrada)
	ejercito = Ejercito.new()
	ejercito.name = "Ejercito"
	ejercito.tramo = self
	add_child(ejercito)


## Para los guiones que cruzan este tramo probando otra cosa: sin «Continuará…» ni enemigos (cuerno, troncos, vado y
## ejército).
func apagar() -> void:
	fin.process_mode = Node.PROCESS_MODE_DISABLED
	troncos.apagar()
	vado.apagar()
	ejercito.apagar()
	if encuentros:
		encuentros.queue_free()
		encuentros = null


func mapa() -> Rect2:
	return MapaDescenso.MAPA


func margen() -> float:
	return MapaDescenso.MARGEN


func campo() -> CampoDescenso:
	if not _relieve:
		_relieve = CampoDescenso.new()
	return _relieve


func transitable(p: Vector2) -> float:
	return campo().s(p)


func altura(p: Vector2) -> float:
	return campo().h(p)


## La pasarela arcana va por encima del cauce.
func altura_pisable(p: Vector2) -> float:
	return MapaDescenso.ALTURA_TERRAPLEN if MapaDescenso.en_pasarela(p) else altura(p)


## La ladera sigue más allá del dibujo, en el bosque de fondo.
func altura_fondo(p: Vector2) -> float:
	return altura(p)


func zona_en(p: Vector2) -> StringName:
	return MapaDescenso.zona_en(p)


func suelo_en(p: Vector2) -> StringName:
	return MapaDescenso.suelo_en(p)


func suelo_seguro(p: Vector2) -> bool:
	if MapaDescenso.AGUA_VADO.grow(MapaDescenso.MARGEN_SEGURO).has_point(p):
		return false
	# Junto al vado, fuera de lo pisable (el cauce que sigue) no se llega: tampoco vale para dejar una llamita.
	return not MapaDescenso.AGUA_VADO.grow(MARGEN_CAUCE).has_point(p) or transitable(p) >= 0.0


func cota_rescate(p: Vector2) -> float:
	return MapaDescenso.COTA_RESCATE if MapaDescenso.AGUA_VADO.grow(0.5).has_point(p) else super(p)


func admite_arbol(p: Vector2) -> bool:
	return MapaDescenso.admite_arbol(p, campo().s(p))


## Después del reparto: se aclara el bosque (según la posición, sin consumir azar) y se quitan los que taparían.
func estorba_arbol(p: Vector2) -> bool:
	return hash(Vector2i((p * 10.0).round())) % 100 >= ARBOLES_QUE_QUEDAN or not admite_arbol(p) or tapa_lo_pisable(p)


## Hacia el norte, que es hacia donde se baja, con algo de desorden.
func inclinacion_arbol(p: Vector2) -> Vector2:
	var azar := hash(Vector2i((p * 7.0).round()))
	var rumbo := Vector2(0, -1).rotated(deg_to_rad(float(azar % 51) - 25.0))
	return rumbo * deg_to_rad(lerpf(INCLINACION.x, INCLINACION.y, float((azar / 53) % 100) / 99.0))


## ¿Un árbol en «p» taparía a alguien que estuviera en lo pisable, de este tramo o de un vecino, mirando la cámara (al
## sureste, bajando 35°)? La copa mide ±RADIO_COPA de ancho y se desplaza al inclinarse el tronco: se miran las dos cosas.
func tapa_lo_pisable(p: Vector2) -> bool:
	var w := p + desplazamiento()
	if nivel.transitable(w) < -ALCANCE_TAPA:
		return false
	var h := nivel.altura(w) + ALTO_ARBOL
	var sube := tan(deg_to_rad(VISTA))
	var lado := Vector2(1, -1).normalized()
	var caida := inclinacion_arbol(p)
	var copa := w + caida.normalized() * ALTO_COPA * sin(caida.length())
	for ancho: float in [0.0, -RADIO_COPA, RADIO_COPA]:
		var d := 0.5
		while d < ALCANCE_TAPA:
			var q := copa + lado * ancho - Vector2(d, d) * sqrt(0.5)  # detrás del árbol, mirando desde la cámara
			# Lejos de la bajada del tramo 4 (que empieza en z = 180) aquí solo hay lo de este tramo: su relieve lo descarta
			# sin preguntar a todo el nivel, que es lo caro.
			if q.y - desplazamiento().y < 178.0 and campo().s(q - desplazamiento()) < -1.0:
				d += 0.5
				continue
			if nivel.transitable(q) > 0.0 and h - nivel.altura_pisable(q) > d * sube:
				return true
			d += 0.5
	return false


func objetos_solidos() -> Array:
	return decorado.solidos if decorado else []


## En el bosque profundo no se ve entre los árboles.
func esparcido_hasta() -> float:
	return 4.0


## Nada sobre lo pisable ni en el agua.
func admite_esparcido(p: Vector2, _en_hueco: bool) -> bool:
	var w := MapaDescenso.agua_en(p)
	return campo().s(p) < -0.3 and w.x > w.z


## El suelo se aclara arriba y se oscurece abajo (provisional, para leer la bajada; lo quita t5-atmosfera).
func material_suelo() -> ShaderMaterial:
	var m := super()
	m.set_shader_parameter(&"mas_musgo", 0.3)
	m.set_shader_parameter(&"tinte", Vector3(MapaDescenso.ALTURA_FIN, MapaDescenso.ALTURA_ENTRADA, 0.3))
	return m


# --- Marcadores ------------------------------------------------------------------------------------------

func _marcadores() -> void:
	for nombre: StringName in MapaDescenso.BEATS:
		var p: Vector2 = MapaDescenso.BEATS[nombre]
		var m := Marker3D.new()
		m.name = nombre
		var y := altura_pisable(p)
		for b: Array in MapaDescenso.BLOQUES:
			if Rect2((b[1] as Vector2) - (b[2] as Vector2) * 0.5, b[2]).has_point(p):
				y = b[3]
		m.position = Vector3(p.x, y, p.y)
		add_child(m)
