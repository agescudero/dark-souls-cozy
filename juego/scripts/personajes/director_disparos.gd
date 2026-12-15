class_name DirectorDisparos
extends Node
## Reparte los tiros de un grupo de arqueros en lugar de que cada uno dispare por su cadencia (tarea t2-arqueros;
## luego servirá también para los magos). Dos modos:
##   SALVA:  todos encienden los ojos a la vez y sueltan con «desfase» s entre uno y otro; una salva cada «periodo» s.
##   TURNOS: uno cada vez, por rotación entre los vivos con la línea libre, uno cada «intervalo» s en total.
## Los arqueros del grupo no disparan por su cuenta (conservan el aviso: se encaran, tensan y sueltan cuando se les pide).
## Las reglas puras (adelanto, instantes, rotación) están en PlanDisparos.

signal tiro_soltado(tirador: Arquero)
signal grupo_derrotado

enum Modo { SALVA, TURNOS }

const ALTURA_LINEA := 0.5  ## m sobre los pies a los que se traza la línea de tiro (la cápsula de un esqueleto no llega a 1 m)

@export var periodo := 3.0  ## s entre salvas (de principio a principio)
@export var desfase := 0.15  ## s entre flecha y flecha de una salva
@export var intervalo := 2.0  ## s entre disparos en modo turnos (en total, no por tirador)
@export var adelanto := 0.7  ## fracción de la velocidad del caballero que se adelanta al apuntar

var modo := Modo.SALVA
var activo := false
var tiradores: Array[Arquero] = []
var salvas := 0  ## salvas empezadas desde que se activó (las cuenta el piloto)
var turnos := 0  ## disparos de turno pedidos

var _t := 0.0
var _ultimo := -1
var _primera_sin_adelanto := false


## Mete a un arquero en el grupo: desde ya no dispara por su cuenta.
func registrar(a: Arquero) -> void:
	tiradores.append(a)
	a.bajo_director = true
	a.flecha_soltada.connect(func(_t_vuelo: float) -> void: tiro_soltado.emit(a))
	a.murio.connect(_al_morir_alguno)


## Empieza a repartir tiros en el modo dado. El primero sale tras «espera» s. «primera_sin_adelanto»: la primera salva
## apunta a donde está el caballero (la de ⑪, que se esquiva siempre).
func activar(nuevo_modo: Modo, espera := 0.0, primera_sin_adelanto := false) -> void:
	modo = nuevo_modo
	activo = true
	_primera_sin_adelanto = primera_sin_adelanto
	_t = (periodo if modo == Modo.SALVA else intervalo) - espera
	_ultimo = -1
	salvas = 0
	turnos = 0


## Deja de repartir (el caballero salió de la zona o murió) y anula lo que estuviera pedido y sin empezar.
func pausar() -> void:
	activo = false
	for a: Arquero in tiradores:
		if is_instance_valid(a):
			a.cancelar_tiro()


func vivos() -> int:
	var n := 0
	for a: Arquero in tiradores:
		if is_instance_valid(a) and a.esta_vivo():
			n += 1
	return n


func _physics_process(delta: float) -> void:
	if not activo:
		return
	_t += delta
	if modo == Modo.SALVA:
		if PlanDisparos.toca_salva(_t, periodo):
			_empezar_salva()
	elif _t >= intervalo:
		_dar_turno()


func _empezar_salva() -> void:
	var listos: Array[Arquero] = []
	for a: Arquero in tiradores:
		if is_instance_valid(a) and a.esta_vivo() and a.a_tiro() and not a.tirando():
			listos.append(a)
	if listos.is_empty():
		return  # nadie puede tirar: se queda a punto y sale en cuanto alguien pueda
	_t = 0.0
	salvas += 1
	var quita := 0.0 if _primera_sin_adelanto else adelanto
	_primera_sin_adelanto = false
	var instantes := PlanDisparos.instantes_de_salva(listos.size(), desfase)
	for i in listos.size():
		listos[i].tirar(quita, instantes[i])


func _dar_turno() -> void:
	for a: Arquero in tiradores:
		if is_instance_valid(a) and a.tirando():
			return  # el turno anterior aún no ha soltado
	var vivos_: Array[bool] = []
	var linea: Array[bool] = []
	for a: Arquero in tiradores:
		var v := is_instance_valid(a) and a.esta_vivo()
		vivos_.append(v)
		linea.append(v and a.a_tiro() and _linea_libre(a))
	var i := PlanDisparos.siguiente_turno(vivos_, linea, _ultimo)
	if i < 0:
		return  # nadie con línea: espera
	_ultimo = i
	_t = 0.0
	turnos += 1
	tiradores[i].tirar(adelanto)


## ¿Ve el tirador al caballero sin otro esqueleto en medio? (rayo del pecho al pecho sobre la capa de enemigos)
func _linea_libre(a: Arquero) -> bool:
	if not a.objetivo:
		return false
	var desde := a.global_position + Vector3.UP * ALTURA_LINEA
	var hasta := a.objetivo.global_position + Vector3.UP * ALTURA_LINEA
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ENEMIGOS)
	q.exclude = [a.get_rid()]
	return a.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _al_morir_alguno() -> void:
	if vivos() == 0:
		activo = false
		grupo_derrotado.emit()
