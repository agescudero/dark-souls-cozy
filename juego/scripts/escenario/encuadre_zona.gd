class_name EncuadreZona
extends Node
## Una zona en la que la cámara se pone sola de lejos y no deja acercarse (CamaraIso.forzar_lejos). Se activa al pisar
## «zona» y se suelta al alejarse «holgura» m de ella, para que no parpadee en el borde. Con sostener(true) sigue
## activa aunque el caballero salga (un combate que dura mientras quede alguien vivo).

var zona := Rect2()  ## en coordenadas locales del tramo (las de «desplazamiento»)
var desplazamiento := Vector2.ZERO
var holgura := 1.0
var motivo := &""

var _dentro := false
var _sostenido := false


func sostener(activo: bool) -> void:
	_sostenido = activo


func _physics_process(_delta: float) -> void:
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not jugador or not jugador.camara:
		return
	var p := Vector2(jugador.global_position.x, jugador.global_position.z) - desplazamiento
	_dentro = zona.grow(holgura if _dentro else 0.0).has_point(p)
	jugador.camara.forzar_lejos(motivo, _dentro or _sostenido)
