class_name TramoRuinas
extends Tramo
## Tramo 2 del tutorial, «El santuario de Elanda», construido desde MapaRuinas: el suelo en terrazas con su ladera y su
## foso (CampoRuinas), muros y objetos (DecoradoRuinas), estatuas, vasijas y llamitas (DesviosRuinas), bosque, un
## Marker3D por beat. El «Continuará…» está ahora en el tramo 3 (TramoCamara).

const SEMILLA := 12

@export var dano_caida_vacio := 1  ## rombos que quita caer al foso (en el resto del juego, 0)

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


func recursos() -> PackedStringArray:
	return PackedStringArray(["res://escenas/flecha.tscn", "res://escenas/aliado.tscn", "res://escenas/arquero.tscn", "res://escenas/esqueleto.tscn", "res://escenas/esqueleto_mago.tscn", "res://escenas/esqueleto_sin_escudo.tscn", "res://escenas/estatua_elanda_musgo.tscn", "res://escenas/estatua_elanda_rota.tscn", "res://escenas/llama_esperanza.tscn", "res://arte/drazgo/drazgo_arco_v1.glb", "res://arte/drazgo/drazgo_brasero_v1.glb", "res://arte/drazgo/drazgo_columna_v1.glb", "res://arte/drazgo/drazgo_columna_rota_v1.glb", "res://arte/drazgo/drazgo_muro_alto_4_v1.glb", "res://arte/drazgo/drazgo_muro_bajo_4_v1.glb", "res://arte/drazgo/drazgo_muro_roto_v1.glb", "res://arte/drazgo/drazgo_panel_relieve_v1.glb", "res://arte/drazgo/drazgo_puerta_losa_v1.glb"])


func pasos() -> Array[Callable]:
	return [pasos_suelo,
		func() -> Array[Callable]:
			_decorado = DecoradoRuinas.new(self)
			return _decorado.pasos(),
		func() -> void:
			_desvios = DesviosRuinas.new()  # antes del bosque: su huella cuenta para lo esparcido
			_desvios.name = "Desvios"
			add_child(_desvios),
		construir_bosque, pasos_esparcido, _marcadores,
		func() -> void:
			var vegetacion := VegetacionRuinas.new()
			vegetacion.name = "Vegetacion"
			add_child(vegetacion),
		func() -> void:
			atmosfera = AtmosferaRuinas.new()
			atmosfera.name = "Atmosfera"
			add_child(atmosfera),
		func() -> void:
			combates = TramoRuinasCombates.new()
			combates.name = "Combates"
			add_child(combates),
		func() -> void:
			arqueros = TramoRuinasArqueros.new()
			arqueros.name = "Arqueros"
			add_child(arqueros),
		_montar_foso]


func _montar_foso() -> void:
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
		_relieve = CampoRuinas.new(cocido())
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


func _marcar(m: Node3D, nombre: StringName, p: Vector2) -> void:
	m.name = nombre
	m.position = Vector3(p.x, MapaRuinas.altura(p), p.y)
	add_child(m)
