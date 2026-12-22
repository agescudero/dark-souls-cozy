class_name ArcanoIsla
extends VistaArcana
## El secreto del beat ⑧ del tramo 5 (tarea t5-isla-arcana): desde el borde oeste del terraplén, con la túnica, un puente
## y una isla flotante con siete vasijas y un altar vacío. Hijo de `Tramo5`, en sus coordenadas locales, con los datos de
## `MapaDescenso.ARCANO_*`. Activa desde el principio; no cuenta como «primera vez» (no mueve la cámara). Sin túnica hay
## una hondonada (`CampoDescenso`) y el `tapon` cierra la boca.

const ALCANCE_BARRIDO := 19.0  ## m de la boca al extremo de la isla

var altar: MeshInstance3D
var objeto_pendiente: Marker3D  ## sobre el altar, para el objeto que se decida: ni `Interactuable` ni brillo


func _ready() -> void:
	name = "ArcanoIsla"
	prefijo = "arcano_isla"
	altura = MapaDescenso.ALTURA_TERRAPLEN
	grueso = MapaDescenso.ARCANO_GRUESO
	ancho_puente = MapaDescenso.ARCANO_ANCHO_PUENTE
	boca = MapaDescenso.PUENTE[1]
	_montar()
	_tapon(MapaDescenso.ARCANO_TAPON_X, boca.y, MapaDescenso.ARCANO_ALTO_LIMITE)
	_enlazar_tapon()


func _montar() -> void:
	puente = ConjuntoArcano.new()
	puente.name = "PuenteArcano"
	puente.anuncia_primera_vez = false
	puente.activo = true
	puente.y_suelo = altura
	puente.huellas = MapaDescenso.huellas_arcanas()
	puente.origen_barrido = Vector3(MapaDescenso.ARCANO_BOCA, altura, boca.y)
	puente.alcance_barrido = ALCANCE_BARRIDO
	puente.punto_zumbido = Vector3(MapaDescenso.ARCANO_ZUMBIDO.x, altura + 1.0, MapaDescenso.ARCANO_ZUMBIDO.y)
	puente.radio_zumbido = MapaDescenso.ARCANO_RADIO_ZUMBIDO
	var c := puente.contenido
	_suelo_puente(c)
	_plataforma(c, "SueloIsla", MapaDescenso.ISLA, 2)
	_pretiles(c, MapaDescenso.ISLA, MapaDescenso.ARCANO_PRETIL)
	_pilares(c, MapaDescenso.ARCANO_PILARES)
	_limite_plataforma(c, MapaDescenso.ISLA, MapaDescenso.ARCANO_ALTO_LIMITE)
	_limite_puente(c, boca.x, MapaDescenso.ARCANO_BOCA + 0.2, boca.y, MapaDescenso.ARCANO_ALTO_LIMITE)
	_altar(c)
	_vasijas(c, MapaDescenso.ARCANO_VASIJAS, MapaDescenso.ARCANO_ORO)
	_adornos(c)
	add_child(puente)


## La losa empieza donde acaba el terreno llano (a ras, se pisarían las dos mallas) y el choque se mete un poco debajo.
func _suelo_puente(c: Node3D) -> void:
	var fin := boca.x
	var m := ancho_puente * 0.5
	var z := boca.y
	var x := MapaDescenso.ARCANO_BOCA + 0.05
	var poli := PackedVector2Array([Vector2(x, z + m), Vector2(fin, z + m), Vector2(fin, z - m), Vector2(x, z - m)])
	_losa(c, "SueloPuente", poli, PackedInt32Array([1, 3]), 1)
	var largo := MapaDescenso.ARCANO_BOCA + 0.2 - fin
	c.add_child(_cuerpo("SueloPuenteChoque", Capas.ESCENARIO, Vector3(largo, grueso, ancho_puente),
			Vector3(fin + largo * 0.5, altura - grueso * 0.5, z)))


func _altar(c: Node3D) -> void:
	var p := MapaDescenso.ARCANO_ALTAR
	var tam := Vector3(0.9, MapaDescenso.ARCANO_ALTO_ALTAR, 0.9)
	var malla := Recursos.obtener(&"arcano_altar",
			func() -> ArrayMesh: return RuinaArcana.altar(tam.x, tam.y)) as ArrayMesh
	altar = _pieza(c, "Altar", malla, tam, Vector3(p.x, altura + tam.y * 0.5, p.y))
	objeto_pendiente = Marker3D.new()
	objeto_pendiente.name = "ObjetoPendiente"
	objeto_pendiente.position = Vector3(p.x, altura + tam.y, p.y)
	c.add_child(objeto_pendiente)


## La luz y las volutas, en mitad de la isla (no sobre el altar: nada de él debe llamar la atención).
func _adornos(c: Node3D) -> void:
	var centro := Vector2(18.5, 120)
	_luz(c, "LuzIsla", Vector3(centro.x, altura + 2.0, centro.y), 8.0)
	_motas(c, Vector3(centro.x, altura + 0.4, centro.y), Vector3(4.2, 0.2, 4.2), 40)
	_niebla(c, "NieblaIsla", Vector3(18.0, altura + 0.08, 120), Vector3(4.8, 0.03, 4.8), 28)
	_niebla(c, "NieblaPuente", Vector3((boca.x + MapaDescenso.ARCANO_BOCA) * 0.5, altura + 0.08, boca.y), Vector3(2.7, 0.03, 0.8), 8)
