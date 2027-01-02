class_name CampoRuinas
extends CampoRelieve
## El relieve del tramo 2, a partir de MapaRuinas (el cálculo, en CampoRelieve): lo pisable en terrazas, una ladera
## alrededor, el muro de contención de la escalinata y el borde del foso.


func _init(horneado: TerrenoHorneado = null) -> void:
	calcular(horneado)


func _zona() -> Rect2:
	return MapaRuinas.MAPA.grow(MapaRuinas.MARGEN)


func _lista_formas() -> Array:
	return MapaRuinas.FORMAS


func _distancia(f: Array, p: Vector2) -> float:
	return MapaRuinas.distancia_forma(f, p)


func _caja(f: Array) -> Rect2:
	return MapaRuinas.caja_forma(f)


func _altura_forma(id: StringName, p: Vector2) -> float:
	return MapaRuinas.altura_forma(id, p)


func _techo(id: StringName) -> float:
	return MapaRuinas.techo(id)


func _es_pendiente(id: StringName) -> bool:
	return id in MapaRuinas.PENDIENTES


## La costura con el vecino («entrada») no levanta ladera.
func _levanta_ladera(id: StringName) -> bool:
	return id != &"entrada"


## (la rampa levanta ladera como si fuera llana a su altura baja: calcular la suya lejos no aporta)
func _alto_ladera(id: StringName, p: Vector2) -> float:
	return 2.5 if id == &"rampa" else MapaRuinas.altura_forma(id, p)


func _es_costura(id: StringName) -> bool:
	return id == &"entrada"


## Bajo el muro de contención, el suelo va a la altura de la escalinata; junto al foso, al de su borde.
func _retocar(p: Vector2, s_p: float, h: float) -> float:
	if p.x > MapaRuinas.MURO_RETEN_X.x + 0.01 and p.x < MapaRuinas.MURO_RETEN_X.y - 0.01 \
			and p.y >= MapaRuinas.MURO_RETEN_Z.x and p.y <= MapaRuinas.MURO_RETEN_Z.y:
		return MapaRuinas.altura_escalinata(p.y)
	if s_p < 0.0 and MapaRuinas.FOSO.grow(1.0).has_point(p):
		return 9.0 if p.y < MapaRuinas.FOSO.get_center().y else 8.5
	return h
