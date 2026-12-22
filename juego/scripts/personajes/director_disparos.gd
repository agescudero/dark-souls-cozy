class_name DirectorDisparos
extends Node
## Reparte los tiros de un grupo de tiradores (arqueros o esqueletos magos) en lugar de que cada uno dispare por su
## cadencia (tareas t2-arqueros y t2-sala-foso). Dos modos:
##   SALVA:  todos encienden los ojos a la vez y sueltan con «desfase» s entre uno y otro; una salva cada «periodo» s.
##   TURNOS: uno cada vez, por rotación entre los vivos con la línea libre, uno cada «intervalo» s en total (o lo que
##           diga «intervalos_por_vivos»).
## Los del grupo no disparan por su cuenta (conservan el aviso: se encaran y preparan el tiro cuando se les pide); lo que
## les pide es el contrato de tirador de Enemigo. Las reglas puras (adelanto, instantes, rotación) están en PlanDisparos.

signal tiro_soltado(tirador: Enemigo)
signal grupo_derrotado

enum Modo { SALVA, TURNOS }

const ALTURA_LINEA := 0.5  ## m sobre los pies a los que se traza la línea de tiro (la cápsula de un esqueleto no llega a 1 m)

@export var periodo := 3.0  ## s entre salvas (de principio a principio)
@export var desfase := 0.15  ## s entre flecha y flecha de una salva
@export var intervalo := 2.0  ## s entre disparos en modo turnos (en total, no por tirador)
## Modo turnos: s entre disparos con 1, 2, 3… tiradores vivos. Vacío: siempre «intervalo».
@export var intervalos_por_vivos := PackedFloat32Array()
@export var adelanto := 0.7  ## fracción de la velocidad del caballero que se adelanta al apuntar

var modo := Modo.SALVA
var activo := false
var bloqueado := false  ## true: no avanza el reloj ni da turnos (alguien más tiene el fuego); no cancela un tiro ya pedido
var tiradores: Array[Enemigo] = []
var no_tapan: Array[Enemigo] = []  ## esqueletos que no cuentan para la línea libre: se tira aunque estén en medio
var salvas := 0  ## salvas empezadas desde que se activó (las cuenta el piloto)
var turnos := 0  ## disparos de turno pedidos

var _t := 0.0
var _ultimo := -1
var _primera_sin_adelanto := false
var _adelantada := false  ## hay una salva pedida fuera de reloj (adelantar_salva)


## Mete a un tirador en el grupo: desde ya no dispara por su cuenta.
func registrar(a: Enemigo) -> void:
	tiradores.append(a)
	a.bajo_director = true
	a.tiro_hecho.connect(func() -> void: tiro_soltado.emit(a))
	a.murio.connect(_al_morir_alguno)


## Empieza a repartir tiros en el modo dado. El primero sale tras «espera» s. «primera_sin_adelanto»: la primera salva
## apunta a donde está el caballero (la de ⑪, que se esquiva siempre).
func activar(nuevo_modo: Modo, espera := 0.0, primera_sin_adelanto := false) -> void:
	modo = nuevo_modo
	activo = true
	_primera_sin_adelanto = primera_sin_adelanto
	_t = (periodo if modo == Modo.SALVA else intervalo_actual()) - espera
	_ultimo = -1
	_adelantada = false
	salvas = 0
	turnos = 0


## Deja de repartir (el caballero salió de la zona o murió) y anula lo que estuviera pedido y sin soltar.
func pausar() -> void:
	activo = false
	_adelantada = false
	for a: Enemigo in tiradores:
		if is_instance_valid(a):
			a.cancelar_tiro()


## Una salva fuera de reloj (una bola contra el muro): sale ya o, si están tensando, al acabar. Como mucho una pendiente;
## el reloj de las salvas vuelve a empezar con ella.
func adelantar_salva() -> void:
	_adelantada = activo


## Regala «segundos» de calma (una bola devuelta): el siguiente turno se retrasa eso, y un tiro que se estuviera
## preparando y aún no haya salido se deshace y espera también.
func retrasar(segundos: float) -> void:
	var cuanto := periodo if modo == Modo.SALVA else intervalo_actual()
	var deshecho := false
	for a: Enemigo in tiradores:
		if is_instance_valid(a) and a.tirando():
			a.cancelar_tiro()
			deshecho = deshecho or not a.tirando()
	_t = (cuanto if deshecho else minf(_t, cuanto)) - segundos


func intervalo_actual() -> float:
	return PlanDisparos.intervalo_por_vivos(vivos(), intervalos_por_vivos, intervalo)


func vivos() -> int:
	var n := 0
	for a: Enemigo in tiradores:
		if is_instance_valid(a) and a.esta_vivo():
			n += 1
	return n


func _physics_process(delta: float) -> void:
	if not activo or bloqueado:
		return
	_t += delta
	if _adelantada and not tiradores.any(func(a: Enemigo) -> bool: return is_instance_valid(a) and a.tirando()):
		var antes := salvas
		_empezar_salva()
		_adelantada = salvas == antes
		return
	if modo == Modo.SALVA:
		if PlanDisparos.toca_salva(_t, periodo):
			_empezar_salva()
	elif _t >= intervalo_actual():
		_dar_turno()


func _empezar_salva() -> void:
	var listos: Array[Enemigo] = []
	for a: Enemigo in tiradores:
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
	for a: Enemigo in tiradores:
		if is_instance_valid(a) and a.tirando():
			return  # el turno anterior aún no ha soltado
	var vivos_: Array[bool] = []
	var linea: Array[bool] = []
	for a: Enemigo in tiradores:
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
func _linea_libre(a: Enemigo) -> bool:
	if not a.objetivo:
		return false
	var desde := a.global_position + Vector3.UP * ALTURA_LINEA
	var hasta := a.objetivo.global_position + Vector3.UP * ALTURA_LINEA
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ENEMIGOS)
	var fuera: Array[RID] = [a.get_rid()]
	for e: Enemigo in no_tapan:
		if is_instance_valid(e):
			fuera.append(e.get_rid())
	q.exclude = fuera
	return a.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _al_morir_alguno() -> void:
	if vivos() == 0:
		activo = false
		grupo_derrotado.emit()
