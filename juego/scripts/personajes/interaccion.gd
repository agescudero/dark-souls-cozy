class_name Interaccion
extends RefCounted
## Componente del caballero: qué objeto Interactuable tiene elegido (el más cercano que tenga delante) y activarlo.
## Avisa con «cambiado» cuando cambia el elegido, para que la interfaz mueva o quite el aviso flotante.
## Quien decide cuándo se interactúa es Interfaz: en el mando, Y sirve para interactuar y para curarse; si hay algo
## elegido, interactúa y no cura (en el teclado son teclas distintas: E interactúa y F cura).

signal cambiado(elegido: Interactuable)

var elegido: Interactuable

var _jugador: Personaje


func _init(jugador: Personaje) -> void:
	_jugador = jugador


## Cada fotograma de física. «puede» = el caballero tiene el control y está en el suelo.
func actualizar(puede: bool) -> void:
	var nuevo: Interactuable = null
	if puede:
		var frente := Vector3(sin(_jugador.mirada), 0.0, cos(_jugador.mirada))
		nuevo = Interactuable.elegir(_jugador.global_position, frente,
				_jugador.get_tree().get_nodes_in_group(&"interactuables"))
	if nuevo != elegido:
		elegido = nuevo
		cambiado.emit(nuevo)


## Activa el elegido. Devuelve si había algo que activar.
func interactuar() -> bool:
	if not is_instance_valid(elegido) or not elegido.activo:
		return false
	var i := elegido
	elegido = null
	cambiado.emit(null)
	i.activar(_jugador)
	return true
