class_name RemateDescenso
extends Node
## El remate de ⑭ (tarea t5-atmosfera, tutorial 05): en el último recodo el viento se apaga y quedan los grillos; al
## cruzar la línea del final, antes del «Continuará…», el caballero se para mirando al norte, la cámara se abre y va al
## poblado, y se queda quieta. No se salta; la pausa lo congela. Es el paso previo de FinProvisional (`antes`), que ya ha
## quitado el control y bloqueado el menú. Hijo de TramoDescenso (sus coordenadas).

const Z_SILENCIO := 7.0  ## m: más al norte de aquí (en el último recodo) calla el viento
const ZONA := Rect2(54, -4, 14, 11)  ## el último recodo
const T_SILENCIO := 1.5
const CALLADO := -60.0  ## dB
const FOCO := Vector2(62, -6)  ## hacia donde mira la cámara: el poblado

@export var t_viaje := 2.0
@export var t_quieta := 4.0

var tramo: TramoDescenso
var en_marcha := false
var _silencio := 0.0  ## 0 = viento normal, 1 = callado


func _process(delta: float) -> void:
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not jugador:
		return
	var p := tramo.to_local(jugador.global_position)
	var dentro := en_marcha or (jugador.esta_vivo() and ZONA.has_point(Vector2(p.x, p.z)) and p.z <= Z_SILENCIO)
	_silencio = move_toward(_silencio, 1.0 if dentro else 0.0, delta / T_SILENCIO)
	for e: Node in tramo.atmosfera.emisores:
		var sonido := e as AudioStreamPlayer3D
		if String(sonido.get_parent().name).begins_with("Viento"):
			sonido.volume_db = lerpf(sonido.get_meta(&"base_db"), CALLADO, _silencio)


## Lo que espera FinProvisional antes del «Continuará…».
func mostrar(jugador: Jugador) -> void:
	en_marcha = true
	jugador.invulnerable_guion = true
	jugador.orientar(Vector3.FORWARD)
	var camara := get_tree().get_first_node_in_group(&"camara") as CamaraIso
	camara.forzar_lejos(&"remate", true)
	camara.enfocar(tramo.to_global(Vector3(FOCO.x, MapaDescenso.ALTURA_FIN, FOCO.y)), t_viaje)
	var espera := create_tween()  # del nodo: se congela con la pausa y muere con él
	espera.tween_interval(t_viaje + t_quieta)
	await espera.finished
