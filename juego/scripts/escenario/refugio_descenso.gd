class_name RefugioDescenso
extends Node3D
## El rincón del refugiado del tramo 5 (tarea t5-refugiado, tutorial 05 ⑫), en coordenadas del tramo: pone al niño en el
## árbol hueco (DecoradoDescenso) mientras no se le haya puesto a salvo (EstadoJuego.refugiado_descenso) y le da la
## ruta de huida. Su zarza, la que cierra el paso, la gobierna ZarzalDescenso.

const ESCENA := preload("res://escenas/refugiado.tscn")

var refugiado: Refugiado  ## null si ya está a salvo
var _tramo: Tramo


func _init(tramo: Tramo) -> void:
	_tramo = tramo
	name = "Refugio"


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	_poner()


## Al morir o descansar: salvado, ya no está (aunque aún se le viera irse); si no, sigue o vuelve.
func reiniciar_mundo() -> void:
	if EstadoJuego.refugiado_descenso:
		if is_instance_valid(refugiado):
			refugiado.queue_free()
		refugiado = null
	else:
		_poner()


func _poner() -> void:
	if EstadoJuego.refugiado_descenso or is_instance_valid(refugiado):
		return
	refugiado = ESCENA.instantiate() as Refugiado
	var p := MapaDescenso.REFUGIADO
	refugiado.position = Vector3(p.x, MapaDescenso.ALTURA_ZARZAL, p.y)
	refugiado.rotation.y = atan2(MapaDescenso.BOCA_ARBOL.x, MapaDescenso.BOCA_ARBOL.y)
	refugiado.ruta = MapaDescenso.RUTA_REFUGIADO
	refugiado.altura = _tramo.altura
	add_child(refugiado)
