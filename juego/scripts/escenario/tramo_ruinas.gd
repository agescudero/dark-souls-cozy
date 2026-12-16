class_name TramoRuinas
extends Tramo
## Tramo 2 del tutorial, «El santuario de Elanda», construido desde MapaRuinas: el suelo en terrazas con su ladera y su
## foso (CampoRuinas), muros y objetos (DecoradoRuinas), estatuas, vasijas y llamitas (DesviosRuinas), bosque, un
## Marker3D por beat, los checkpoints y, en la salida, el «Continuará…» provisional.

const SEMILLA := 12

@export var dano_caida_vacio := 1  ## rombos que quita caer al foso (en el resto del juego, 0)

var fin: FinProvisional
var combates: TramoRuinasCombates
var arqueros: TramoRuinasArqueros
var encuadre_foso: EncuadreZona  ## la sala del foso se ve de lejos; el combate de los magos la sostiene
var foso: SecuenciaFoso
var puerta: PuertaDrazga
var atmosfera: AtmosferaRuinas

var _relieve: CampoRuinas  ## se calcula la primera vez que se pregunta (también sin árbol de escena)
var _decorado: DecoradoRuinas
var _desvios: DesviosRuinas


func _init() -> void:
	rng.seed = SEMILLA


func _ready() -> void:
	construir_suelo()
	_decorado = DecoradoRuinas.new(self)
	_decorado.construir()
	_desvios = DesviosRuinas.new()  # antes del bosque: su huella cuenta para lo esparcido
	_desvios.name = "Desvios"
	add_child(_desvios)
	construir_bosque()
	construir_esparcido()
	_marcadores()
	var vegetacion := VegetacionRuinas.new()
	vegetacion.name = "Vegetacion"
	add_child(vegetacion)
	atmosfera = AtmosferaRuinas.new()
	atmosfera.name = "Atmosfera"
	add_child(atmosfera)
	combates =TramoRuinasCombates.new()
	combates.name = "Combates"
	add_child(combates)
	arqueros = TramoRuinasArqueros.new()
	arqueros.name = "Arqueros"
	add_child(arqueros)
	fin = FinProvisional.new()
	fin.name = "FinProvisional"
	fin.a = MapaRuinas.FIN_A
	fin.b = MapaRuinas.FIN_B
	add_child(fin)
	encuadre_foso = EncuadreZona.new()
	encuadre_foso.name = "EncuadreFoso"
	encuadre_foso.zona = MapaRuinas.SALA_FOSO
	encuadre_foso.desplazamiento = desplazamiento()
	encuadre_foso.motivo = &"sala_foso"
	add_child(encuadre_foso)
	puerta = PuertaDrazga.new()
	puerta.name = "PuertaDrazga"
	var vano: Vector2 = (MapaRuinas.PUERTA[0] + MapaRuinas.PUERTA[1]) * 0.5
	puerta.position = TramoRuinasCombates.en(vano)
	add_child(puerta)
	fin.puerta = puerta
	foso = SecuenciaFoso.new()
	foso.name = "Foso"
	foso.puerta = puerta
	foso.encuadre = encuadre_foso
	add_child(foso)
	foso.magos_derrotados.connect(atmosfera.callar_ambiente)


func mapa() -> Rect2:
	return MapaRuinas.MAPA


func margen() -> float:
	return MapaRuinas.MARGEN


func campo() -> CampoRuinas:
	if not _relieve:
		_relieve = CampoRuinas.new()
	return _relieve


func transitable(p: Vector2) -> float:
	return campo().s(p)


func altura(p: Vector2) -> float:
	return campo().h(p)


## La ladera sigue más allá del dibujo, en el bosque de fondo.
func altura_fondo(p: Vector2) -> float:
	return altura(p)


func caja_hueco() -> Rect2:
	return MapaRuinas.FOSO


func hueco(p: Vector2) -> float:
	return MapaRuinas.en_foso(p)


func suelo_seguro(p: Vector2) -> bool:
	return MapaRuinas.en_foso(p) < -MapaRuinas.MARGEN_SEGURO


func dano_caida() -> int:
	return dano_caida_vacio


func zona_en(p: Vector2) -> StringName:
	return MapaRuinas.zona_en(p)


func suelo_en(p: Vector2) -> StringName:
	return MapaRuinas.suelo_en(p)


## En el santuario, el musgo se come más las juntas de las losas.
func material_suelo() -> ShaderMaterial:
	var m := super()
	m.set_shader_parameter(&"mas_musgo", 0.6)
	return m


func color_suelo(p: Vector2) -> Vector2:
	return Vector2(smoothstep(-0.25, 0.25, campo().losas(p)), 0.0)


func admite_arbol(p: Vector2) -> bool:
	return MapaRuinas.admite_arbol(p)


func arboles_forzados() -> PackedVector2Array:
	return MapaRuinas.SETO_REPISA


func estorba_arbol(p: Vector2) -> bool:
	# Después del reparto: el resto del bosque no cambia.
	return not MapaRuinas.admite_arbol(p) or MapaRuinas.tapa_desvio(p) or MapaRuinas.tapa_pasaje(p)


func objetos_solidos() -> Array:
	return _decorado.solidos + _desvios.solidos if _desvios else []


## En el bosque profundo no se ve entre los árboles (y el santuario tiene mucho).
func esparcido_hasta() -> float:
	return 4.0


## Nada sobre las losas ni en el foso.
func admite_esparcido(p: Vector2, _en_hueco: bool) -> bool:
	return campo().losas(p) < 0.0 and MapaRuinas.en_foso(p) < -0.3


# --- Marcadores ------------------------------------------------------------------------------------------

func _marcadores() -> void:
	for nombre: StringName in MapaRuinas.BEATS:
		_marcar(Marker3D.new(), nombre, MapaRuinas.BEATS[nombre])
	for datos: Array in MapaRuinas.CHECKPOINTS:
		var cp := Checkpoint.new()
		cp.orden = datos[2]
		cp.radio = MapaRuinas.RADIO_CHECKPOINT
		var mira: Vector2 = datos[3]
		cp.rotation.y = atan2(mira.x, mira.y)  # su frente (+Z local) mira hacia donde mirará el caballero
		_marcar(cp, datos[0], datos[1])


func _marcar(m: Node3D, nombre: StringName, p: Vector2) -> void:
	m.name = nombre
	m.position = Vector3(p.x, MapaRuinas.altura(p), p.y)
	add_child(m)
