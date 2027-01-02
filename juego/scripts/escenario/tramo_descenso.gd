class_name TramoDescenso
extends Tramo
## Tramo 5 del tutorial, «El Descenso de los Caídos», en greybox, construido desde MapaDescenso: la bajada del mirador al
## poblado. Suelo (CampoDescenso), rocas, arroyo y orla del límite (DecoradoDescenso), el puente y la isla arcanos
## (ArcanoIsla), un bosque despejado que se inclina ladera abajo, un Marker3D por beat (T5_B01…T5_B14), sus encuentros
## (EncuentrosDescenso), el campo de los troncos (TramoDescensoTroncos), el «Continuará…» provisional, los enemigos del
## vado (EncuentroVado), el ejército de la explanada (Ejercito) y el muro de escudos (MuroEscudos). Es el último tramo
## de la lista.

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
var atmosfera: AtmosferaDescenso
var vegetacion: VegetacionDescenso
var poblado: PobladoLejos
var remate: RemateDescenso
var troncos: TramoDescensoTroncos  ## el campo de los troncos (⑥ y ⑦)
var entrada: EntradaDescenso
var vado: EncuentroVado
var muro: MuroEscudos
var decorado: DecoradoDescenso
var encuentros: EncuentrosDescenso  ## null si un guion lo ha apagado
var arcano: ArcanoIsla
var ejercito: Ejercito
var zarzal: ZarzalDescenso  ## null si un guion lo ha apagado
var refugio: RefugioDescenso  ## null si un guion lo ha apagado
var _relieve: CampoDescenso  ## se calcula la primera vez que se pregunta (también sin árbol de escena)


func _init() -> void:
	rng.seed = SEMILLA


func recursos() -> PackedStringArray:
	return PackedStringArray(["res://escenas/arquero.tscn", "res://escenas/esqueleto.tscn", "res://escenas/esqueleto_mago.tscn", "res://escenas/esqueleto_sin_escudo.tscn", "res://escenas/refugiado.tscn", "res://arte/drazgo/drazgo_brasero_v1.glb", "res://arte/esqueleto/atrezo_esqueleto_v1.glb"])


func pasos() -> Array[Callable]:
	return [pasos_suelo,
		func() -> Array[Callable]:
			decorado = DecoradoDescenso.new(self)
			return decorado.pasos(),
		construir_bosque, pasos_esparcido,
		func() -> void:
			arcano = ArcanoIsla.new()
			add_child(arcano),
		_marcadores,
		func() -> void:
			encuentros = EncuentrosDescenso.new(self)
			add_child(encuentros),
		func() -> void:
			troncos = TramoDescensoTroncos.new()
			troncos.name = "Troncos"
			add_child(troncos),
		func() -> void:
			zarzal = ZarzalDescenso.new()
			zarzal.name = "Zarzal"
			add_child(zarzal),
		func() -> void:
			refugio = RefugioDescenso.new(self)
			add_child(refugio),
		func() -> void:
			atmosfera = AtmosferaDescenso.new()
			atmosfera.name = "Atmosfera"
			add_child(atmosfera),
		func() -> Array[Callable]:
			vegetacion = VegetacionDescenso.new()
			vegetacion.name = "Vegetacion"
			add_child(vegetacion)
			return vegetacion.pasos(),
		func() -> void:
			poblado = PobladoLejos.new()
			poblado.name = "Poblado"
			add_child(poblado),
		_montar_final,
		func() -> void:
			vado = EncuentroVado.new()
			vado.name = "EncuentroVado"
			add_child(vado),
		func() -> void:
			entrada = EntradaDescenso.new()
			entrada.name = "Entrada"
			add_child(entrada),
		func() -> Array[Callable]:
			ejercito = Ejercito.new()
			ejercito.name = "Ejercito"
			ejercito.tramo = self
			ejercito.por_pasos = true
			add_child(ejercito)
			return ejercito.pasos(),
		func() -> Array[Callable]:
			muro = MuroEscudos.new()
			muro.name = "Muro"
			add_child(muro)
			return muro.pasos()]


## El «Continuará…» y el remate de cámara que va antes.
func _montar_final() -> void:
	fin = FinProvisional.new()
	fin.name = "FinProvisional"
	fin.a = MapaDescenso.FIN_A
	fin.b = MapaDescenso.FIN_B
	fin.permitido = func() -> bool:  # el remate empieza con los pies en el suelo
		var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
		return j != null and j.is_on_floor()
	add_child(fin)
	remate = RemateDescenso.new()
	remate.name = "Remate"
	remate.tramo = self
	add_child(remate)
	fin.antes = remate.mostrar


## Para los guiones que cruzan este tramo probando otra cosa: sin «Continuará…», enemigos (cuerno, troncos, vado,
## ejército y muro), zarzal (hoyo abierto y paso libre) ni refugiado.
func apagar() -> void:
	fin.process_mode = Node.PROCESS_MODE_DISABLED
	troncos.apagar()
	vado.apagar()
	ejercito.apagar()
	muro.apagar()
	if encuentros:
		encuentros.queue_free()
		encuentros = null
	if zarzal:
		zarzal.queue_free()
		zarzal = null
	if refugio:
		refugio.queue_free()
		refugio = null


func mapa() -> Rect2:
	return MapaDescenso.MAPA


func margen() -> float:
	return MapaDescenso.MARGEN


func campo() -> CampoDescenso:
	if not _relieve:
		_relieve = CampoDescenso.new(cocido())
	return _relieve


func transitable(p: Vector2) -> float:
	return campo().s(p)


func altura(p: Vector2) -> float:
	return campo().h(p)


## Lo arcano flota por encima del terreno.
func altura_pisable(p: Vector2) -> float:
	return MapaDescenso.ALTURA_TERRAPLEN if MapaDescenso.distancia_arcana(p) <= 0.5 else altura(p)


## La ladera sigue más allá del dibujo, en el bosque de fondo.
func altura_fondo(p: Vector2) -> float:
	return altura(p)


func zona_en(p: Vector2) -> StringName:
	return MapaDescenso.zona_en(p)


func suelo_en(p: Vector2) -> StringName:
	return &"piedra" if MapaDescenso.distancia_arcana(p) <= 0.0 else MapaDescenso.suelo_en(p)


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
	return hash(Vector2i((p * 10.0).round())) % 100 >= ARBOLES_QUE_QUEDAN or not admite_arbol(p) \
			or MapaDescenso.distancia_arcana(p) < MapaDescenso.ARCANO_MARGEN_ARBOL \
			or MapaDescenso.distancia_huida(p) < MapaDescenso.DESPEJE_HUIDA \
			or MapaDescensoAtmosfera.en_hondonada(p) or tapa_lo_pisable(p)


## Hacia el norte, que es hacia donde se baja, con algo de desorden.
func inclinacion_arbol(p: Vector2) -> Vector2:
	var azar := hash(Vector2i((p * 7.0).round()))
	var rumbo := Vector2(0, -1).rotated(deg_to_rad(float(azar % 51) - 25.0))
	return rumbo * deg_to_rad(lerpf(INCLINACION.x, INCLINACION.y, float((azar / 53) % 100) / 99.0))


## ¿Un árbol en «p» taparía a alguien que estuviera en lo pisable, de este tramo o de un vecino, mirando la cámara (al
## sureste, bajando 35°)? La copa mide ±RADIO_COPA de ancho y se desplaza al inclinarse el tronco: se miran las dos cosas.
func tapa_lo_pisable(p: Vector2) -> bool:
	var w := p + desplazamiento()
	if nivel.transitable(w) < -ALCANCE_TAPA and MapaDescenso.distancia_arcana(p) > ALCANCE_TAPA:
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
			var local := q - desplazamiento()
			# Lo arcano no está en el relieve y cuenta como pisable.
			if MapaDescenso.distancia_arcana(local) <= 0.0:
				if h - MapaDescenso.ALTURA_TERRAPLEN > d * sube:
					return true
				d += 0.5
				continue
			if local.y < 178.0 and campo().s(local) < -1.0:
				d += 0.5
				continue
			if nivel.transitable(q) > 0.0 and h - nivel.altura_pisable(q) > d * sube:
				return true
			d += 0.5
	return false


## La boca del puente arcano, en el borde del terraplén: ahí el terreno no levanta su pared (la pone `ArcanoIsla`).
func caja_paso() -> Rect2:
	var medio := MapaDescenso.ARCANO_ANCHO_PUENTE * 0.5 + 0.35
	return Rect2(MapaDescenso.ARCANO_BOCA - 1.0, MapaDescenso.PUENTE[0].y - medio, 2.0, medio * 2.0)


func paso_limites(p: Vector2) -> bool:
	return caja_paso().has_point(p)


func objetos_solidos() -> Array:
	return decorado.solidos if decorado else []


## En el bosque profundo no se ve entre los árboles.
func esparcido_hasta() -> float:
	return 4.0


## Nada sobre lo pisable ni en el agua.
func admite_esparcido(p: Vector2, _en_hueco: bool) -> bool:
	var w := MapaDescenso.agua_en(p)
	return campo().s(p) < -0.3 and w.x > w.z and MapaDescenso.distancia_arcana(p) >= MapaDescenso.ARCANO_MARGEN_ARBOL \
			and not MapaDescensoAtmosfera.en_hondonada(p)


## Más verdín que en el resto: es el fondo de un barranco.
func material_suelo() -> ShaderMaterial:
	var m := super()
	m.set_shader_parameter(&"mas_musgo", 0.3)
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
