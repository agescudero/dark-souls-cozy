class_name PasosTutorial
extends Node
## Pasos del caballero en el tutorial (F6): cada zancada que recorre por el suelo suena el paso de lo que pisa
## (MapaTutorial.suelo_en: madera en el puente, piedra en las ruinas, tierra en el resto). Va por distancia recorrida,
## no por fotogramas de la animación: así no toca al Jugador ni a sus clips, y al correr suenan más seguidos solos.

const ZANCADA := 0.62  ## m entre paso y paso (andando; corriendo la zancada es la misma y suenan más a menudo)
const VEL_MIN := 0.6  ## m/s: más despacio no suenan (girar en el sitio, empujes cortos)

var cuantos := {&"tierra": 0, &"madera": 0, &"piedra": 0}  ## pasos sonados por suelo (para las pruebas)
var ultimo: StringName  ## suelo del último paso
var _recorrido := 0.0
var _jugador: Jugador


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		return
	var v := Vector2(_jugador.velocity.x, _jugador.velocity.z)
	if not _jugador.is_on_floor() or not _jugador.esta_vivo() or v.length() < VEL_MIN:
		_recorrido = minf(_recorrido, ZANCADA * 0.5)  # el primer paso al arrancar, enseguida
		return
	_recorrido += v.length() * delta
	if _recorrido >= ZANCADA:
		_recorrido -= ZANCADA
		var p := _jugador.global_position
		ultimo = MapaTutorial.suelo_en(Vector2(p.x, p.z))
		cuantos[ultimo] = int(cuantos[ultimo]) + 1
		Sonidos.reproducir(StringName("pasos_%s" % ultimo), p)
