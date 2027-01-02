class_name CampoDescenso
extends CampoRelieve
## El relieve del tramo 5, a partir de MapaDescenso (el cálculo, en CampoRelieve): además, el cauce del arroyo (con sus
## orillas donde la ladera quedaría por debajo del agua) y la hondonada bajo el puente y la isla arcanos.

const HONDO_CAUCE := 0.8  ## m de agua bajo la superficie
const ORILLA := 1.0  ## m a cada lado del cauce en los que el terreno asoma sobre el agua

var _techos := {}


func _init(horneado: TerrenoHorneado = null) -> void:
	calcular(horneado)


func _zona() -> Rect2:
	return MapaDescenso.MAPA.grow(MapaDescenso.MARGEN)


func _lista_formas() -> Array:
	return MapaDescenso.FORMAS


func _altura_forma(id: StringName, p: Vector2) -> float:
	return MapaDescenso.altura_forma(id, p)


func _techo(id: StringName) -> float:
	if not _techos.has(id):
		_techos[id] = MapaDescenso.techo(id)
	return _techos[id]


func _es_pendiente(id: StringName) -> bool:
	return id in MapaDescenso.PENDIENTES


func _retocar(p: Vector2, s_p: float, h: float) -> float:
	if s_p >= -0.25:  # lo pisable (y su celda del borde) no se toca
		return h
	var w := MapaDescenso.agua_en(p)
	if w.x > w.z + ORILLA:  # las hondonadas del poblado lejano (t5-atmosfera), sin tocar el cauce
		h -= MapaDescensoAtmosfera.hundido(p)
	if w.x <= w.z + 0.25:
		h = minf(h, w.y - HONDO_CAUCE)
	elif w.x <= w.z + ORILLA:
		h = maxf(h, w.y + 0.1)
	# Bajo lo arcano, una hondonada vacía: sin túnica se ve caer el terreno.
	var d := MapaDescenso.distancia_arcana(p)
	return minf(h, MapaDescenso.ARCANO_FONDO + maxf(0.0, d - MapaDescenso.ARCANO_MARGEN_HONDO))
