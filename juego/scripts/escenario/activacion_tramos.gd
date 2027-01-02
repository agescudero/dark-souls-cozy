class_name ActivacionTramos
extends Node
## Duerme los tramos lejanos (tarea solo-lo-que-se-ve): ocultos y sin procesar (PROCESS_MODE_DISABLED: personajes,
## partículas, luces, sonidos, guiones y colisiones). Lo crea NivelPorTramos y decide antes que nadie en cada tic, así
## un salto (reaparecer, «Avanzar») despierta el destino antes de que nadie pise. La espera antes de dormir deja que los
## guiones del tramo suelten lo global que tengan cogido (encuadre, niebla, luz ambiente). Reglas: ReglasActivacion.

const TICS_AL_ARRANCAR := 2  ## tics antes de dormir lo lejano al empezar (que todos hayan hecho su _ready)

var _nivel: NivelPorTramos
var _dormidos: Dictionary = {}  ## Tramo → true
var _t_lejos: Dictionary = {}  ## Tramo → s seguidos a más de DORMIR_TRAMO
var _tics := 0
var _por_procesar: Array[Tramo] = []  ## ya visibles; vuelven a procesar en el tic siguiente (no todo en un fotograma)


func _init(nivel: NivelPorTramos) -> void:
	_nivel = nivel
	name = "ActivacionTramos"
	process_physics_priority = -100


func dormido(t: Tramo) -> bool:
	return _dormidos.has(t)


## Un tramo recién montado lejos: se queda oculto y sin procesar, como los dormidos, hasta que toque despertarlo.
func dejar_dormido(t: Tramo) -> void:
	_dormidos[t] = true
	_t_lejos[t] = ReglasActivacion.ESPERA_DORMIR


func _physics_process(delta: float) -> void:
	for t in _por_procesar:
		t.process_mode = Node.PROCESS_MODE_INHERIT
	_por_procesar.clear()
	var puntos := puntos_de_vista(get_viewport())
	if puntos.is_empty() or _nivel.tramos.any(func(t: Tramo) -> bool: return t.bloquea_activacion()):
		return
	_tics += 1
	for t in _nivel.tramos:
		if not t.montado:
			continue
		var r := Rect2(t.mapa().position + t.desplazamiento(), t.mapa().size)
		var d := INF
		for p in puntos:
			d = minf(d, ReglasActivacion.distancia_a_rect(p, r))
		var lejos: float = _t_lejos.get(t, 0.0)
		lejos = lejos + delta if d > ReglasActivacion.DORMIR_TRAMO else 0.0
		if _tics == TICS_AL_ARRANCAR and d > ReglasActivacion.DORMIR_TRAMO:
			lejos = ReglasActivacion.ESPERA_DORMIR  # al arrancar no hay nada que soltar
		_t_lejos[t] = lejos
		var antes := dormido(t)
		var ahora := ReglasActivacion.tramo_dormido(antes, d, lejos, false)
		if ahora and not antes and _en_combate(t):
			ahora = false
		if ahora != antes:
			_aplicar(t, ahora)


func _aplicar(t: Tramo, dormir: bool) -> void:
	if dormir:
		_dormidos[t] = true
	else:
		_dormidos.erase(t)
	t.visible = not dormir
	if dormir:
		_por_procesar.erase(t)
		t.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		_por_procesar.append(t)


## Donde mira la cámara de juego y donde está el caballero (x, z): lo cercano a cualquiera de los dos está despierto.
static func puntos_de_vista(vista: Viewport) -> Array[Vector2]:
	var r: Array[Vector2] = []
	var j := vista.get_tree().get_first_node_in_group(&"jugador") as Node3D
	if j:
		r.append(Vector2(j.global_position.x, j.global_position.z))
	var c := vista.get_camera_3d() as CamaraIso
	if c:
		var foco := c.global_position - c.global_basis.z * c.distancia
		r.append(Vector2(foco.x, foco.z))
	return r


func _en_combate(t: Tramo) -> bool:
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		if t.is_ancestor_of(n) and (n as Enemigo).en_combate():
			return true
	return false
