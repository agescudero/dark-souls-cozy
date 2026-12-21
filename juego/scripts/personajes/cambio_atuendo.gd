class_name CambioAtuendo
extends RefCounted
## Componente del Jugador (como Curarse): el cambio rápido de atuendo con la cruceta (tarea atuendo-rapido). Las reglas
## (qué atuendo toca) están en RuletaAtuendos y las de vida en VidaPorEquipo; aquí solo el gesto.
##
## Dura DURACION s en el estado ATUENDO: el caballero se frena, no ataca ni bloquea ni salta y no hay búfer (una
## pulsación que no se puede atender se ignora, sin ruido). A los T_INTERCAMBIO s, en el pico del destello cálido,
## se cambia el equipo (una sola aplicación de efectos) y se emite Jugador.atuendo_cambiado(id). Si antes le golpean o
## muere (cambia de estado), el cambio no llega a hacerse.

const DURACION := 0.35  ## s que dura el cambio
const T_INTERCAMBIO := 0.12  ## s en que cambia el aspecto (el pico del destello)
const COLOR_DESTELLO := Color(1.0, 0.72, 0.3, 0.6)  ## ámbar cálido; nunca blanco

var _j: Jugador
var _destino: StringName = &""
var _hecho := false


func _init(jugador: Jugador) -> void:
	_j = jugador


## Lo llama Jugador al pulsar atuendo_sig (+1) o atuendo_ant (−1). Devuelve true si empieza el cambio.
func intentar(sentido: int) -> bool:
	if not _j.puede_cambiar_atuendo_libre():
		return false
	if _j.sobre_suelo_arcano():  # vista arcana: allí se va de mago; se niega con ruido, no se ignora
		_j.negar_arcano()
		return false
	var id := RuletaAtuendos.destino(_j.equipo, sentido)
	if id == &"":
		return false
	_destino = id
	_hecho = false
	_j._cambiar(Jugador.Estado.ATUENDO)
	_j.carrera.parar()
	_j._t_buffer_ataque = 0.0
	_j._t_buffer_rodar = 0.0
	_j._t_buffer_salto = 0.0
	# Antes del cambio, el cuerpo se carga de luz (sube hasta el instante del intercambio)
	Efectos.brillo(_mallas_visibles(), COLOR_DESTELLO, T_INTERCAMBIO)
	return true


## Estado ATUENDO del Jugador. Devuelve true cuando acaba (vuelve a LIBRE).
func estado_atuendo(delta: float, _dir: Vector3) -> bool:
	_j._t_buffer_ataque = 0.0
	_j._t_buffer_rodar = 0.0
	_j._t_buffer_salto = 0.0
	_j._frenar(delta, _j.frenada_suelo)
	if _j.fijado:
		_j._mirar_fijado()
	if not _hecho and _j.t_estado >= T_INTERCAMBIO:
		_hecho = true
		_j.equipar_atuendo(_destino)
		Efectos.destello(_j.modelo, COLOR_DESTELLO)
		Sonidos.reproducir(&"atuendo_cambio", _j.global_position)
		_j.atuendo_cambiado.emit(_destino)
	return _j.t_estado >= DURACION


func _mallas_visibles() -> Array[MeshInstance3D]:
	var mallas: Array[MeshInstance3D] = []
	for m: Node in _j.modelo.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).is_visible_in_tree():
			mallas.append(m as MeshInstance3D)
	return mallas
