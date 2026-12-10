class_name Funda
extends RefCounted
## Componente del caballero: guardar las armas a la espalda (tarea guardar-armas). Las reglas están en EstadoFunda
## (pura, con pruebas); aquí se conectan con el jugador, el nivel y la apariencia:
##   - lee la acción «guardar_armas» (cruceta abajo, ↓) y pregunta al nivel activo (grupo «nivel») si el caballero
##     está en una zona poblada;
##   - enseña las armas en la mano o a la espalda (AparienciaJugador) al pasar el fotograma de cambio;
##   - aparecer de golpe (reaparecer, que el piloto lo coloque, empezar el nivel) dentro de una zona poblada las
##     guarda al instante, sin clip.
## El jugador le pregunta antes de atacar, alzar la guardia o fijar (ver Jugador._estado_libre).

## m recorridos en un paso de física a partir de los cuales se considera que el caballero ha aparecido en otro sitio
const SALTO_TELETRANSPORTE := 1.5

var estado := EstadoFunda.new()
var _j: Jugador
var _poblada := false
var _ultima_pos := Vector3.INF  ## INF: aún no ha empezado (el primer paso cuenta como aparecer)
var _clip_en_curso := &""  ## clip de brazos que se está viendo (ver _sincronizar_anim)


func _init(jugador: Jugador) -> void:
	_j = jugador
	estado.tiene_armas = _tiene_armas()


## Una vez por paso de física, después de leer los botones. «puede»: estado libre, en el suelo, con control y sin la
## guardia alzada (ver Jugador._puede_funda).
func actualizar(delta: float, puede: bool, leer_boton: bool) -> void:
	estado.tiene_armas = _tiene_armas()
	var pos := _j.global_position
	var poblada := zona_poblada()
	if _ultima_pos == Vector3.INF or pos.distance_to(_ultima_pos) > SALTO_TELETRANSPORTE:
		aparecer(poblada)
	elif poblada != _poblada:
		estado.al_cambiar_zona(_poblada, poblada)
	_poblada = poblada
	_ultima_pos = pos
	if leer_boton and Input.is_action_just_pressed(&"guardar_armas"):
		pedir(EstadoFunda.Entrada.GUARDAR, puede)
	if estado.avanzar(delta, puede):
		_aplicar()
	_sincronizar_anim()


## Una entrada del jugador. Devuelve true si sigue haciendo lo suyo (atacar ataca...); false si era de la funda.
func pedir(entrada: EstadoFunda.Entrada, puede: bool) -> bool:
	var antes := estado.armas_en_espalda()
	var r := estado.pedir(entrada, puede)
	if estado.armas_en_espalda() != antes:
		_aplicar()
	_sincronizar_anim()
	return r == EstadoFunda.Respuesta.PASA


## Corta la transición (el jugador pasa a otra acción).
func cancelar() -> void:
	var antes := estado.armas_en_espalda()
	estado.cancelar()
	_sincronizar_anim()
	if estado.armas_en_espalda() != antes:
		_aplicar()


## Ha aparecido en otro sitio: armas en la mano, salvo dentro de una zona poblada (al instante, sin clip).
func aparecer(poblada: bool) -> void:
	_poblada = poblada
	if poblada:
		estado.guardar_al_instante()
	else:
		estado.sacar_al_instante()
	_aplicar()


## Cambió el equipo: lo nuevo va adonde estén las armas; sin nada que guardar, quedan «fuera».
func equipo_cambiado() -> void:
	estado.cambiar_equipo(_tiene_armas())
	_aplicar()


func zona_poblada() -> bool:
	var nivel := _j.get_tree().get_first_node_in_group(&"nivel")
	return nivel != null and nivel.has_method(&"zona_poblada_en") and bool(nivel.call(&"zona_poblada_en", _j.global_position))


func guardadas() -> bool:
	return estado.estado != EstadoFunda.Estado.FUERA


func _tiene_armas() -> bool:
	return _j.equipo.arma != Equipo.NADA or _j.equipo.defensa != Equipo.NADA


func _aplicar() -> void:
	_sincronizar_anim()
	if _j.apariencia:
		_j.apariencia.poner_en_espalda(estado.armas_en_espalda())


## La capa de brazos del animador sigue a la transición: «guardar» o «sacar» al empezarla; al acabar o cortarse, fuera.
func _sincronizar_anim() -> void:
	var clip := &""
	if estado.estado == EstadoFunda.Estado.GUARDANDO:
		clip = &"guardar"
	elif estado.estado == EstadoFunda.Estado.SACANDO:
		clip = &"sacar"
	if clip == _clip_en_curso or not _j.anim:
		return
	_clip_en_curso = clip
	if clip == &"":
		_j.anim.soltar_brazos()
	else:
		_j.anim.poner_brazos(clip)
		Sonidos.reproducir(&"guardar_armas" if clip == &"guardar" else &"sacar_armas", _j.global_position)
