class_name TramoRuinas
extends Tramo
## Tramo 2 del tutorial, construido desde MapaRuinas. De momento, el camino de entrada con su bosque y, al final, el
## «Continuará…» provisional.

const SEMILLA := 12

var fin: FinProvisional


func _init() -> void:
	rng.seed = SEMILLA


func _ready() -> void:
	construir_suelo()
	construir_bosque()
	construir_esparcido()
	fin = FinProvisional.new()
	fin.name = "FinProvisional"
	fin.a = MapaRuinas.FIN_A
	fin.b = MapaRuinas.FIN_B
	add_child(fin)


func mapa() -> Rect2:
	return MapaRuinas.MAPA


func margen() -> float:
	return MapaRuinas.MARGEN


func transitable(p: Vector2) -> float:
	return MapaRuinas.transitable(p)


func altura(p: Vector2) -> float:
	return MapaRuinas.altura(p)
