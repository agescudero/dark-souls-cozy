class_name CampoCamara
extends CampoRelieve
## El relieve del tramo 3, a partir de MapaCamara (el cálculo, en CampoRelieve): el pasillo, la escalinata, la cámara y
## la salida, con la ladera alrededor.


func _init(horneado: TerrenoHorneado = null) -> void:
	calcular(horneado)


func _zona() -> Rect2:
	return MapaCamara.MAPA.grow(MapaCamara.MARGEN)


func _lista_formas() -> Array:
	return MapaCamara.FORMAS


func _altura_forma(id: StringName, p: Vector2) -> float:
	return MapaCamara.altura_forma(id, p)


func _techo(id: StringName) -> float:
	return MapaCamara.techo(id)


func _es_pendiente(id: StringName) -> bool:
	return id in MapaCamara.PENDIENTES
