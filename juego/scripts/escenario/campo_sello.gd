class_name CampoSello
extends CampoRelieve
## El relieve del tramo 4, a partir de MapaSello (el cálculo, en CampoRelieve): el pasillo, la escalinata, la sala del
## sello, el mirador y el arranque de la bajada, con la ladera alrededor (al norte del mirador, el acantilado).


func _init(horneado: TerrenoHorneado = null) -> void:
	calcular(horneado)


func _zona() -> Rect2:
	return MapaSello.MAPA.grow(MapaSello.MARGEN)


func _lista_formas() -> Array:
	return MapaSello.FORMAS


func _altura_forma(id: StringName, p: Vector2) -> float:
	return MapaSello.altura_forma(id, p)


func _techo(id: StringName) -> float:
	return MapaSello.techo(id)


func _es_pendiente(id: StringName) -> bool:
	return id in MapaSello.PENDIENTES


## La salida del tramo 3 es la costura: se funde a ras, sin ladera propia.
func _es_costura(id: StringName) -> bool:
	return id == &"salida3"
