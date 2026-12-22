class_name Arquero
extends Enemigo
## Esqueleto arquero: no se mueve de su puesto. Si el caballero entra en su mitad del escenario
## (z < zona_z_max), se encara con él y dispara una flecha cada «cadencia» segundos.
## El tiro se avisa: se pone de perfil, tensa (ojos encendidos) y suelta en el fotograma 15 del clip.
##
## Tutorial (tarea t2-arqueros): con «usar_mitad» apagado manda solo su zona; «disparar_a()» es el tiro de guion del
## presagio; y bajo un DirectorDisparos no dispara por su cuenta (conserva el aviso: se encara, tensa y suelta cuando
## el director se lo pide con «tirar()»).

signal flecha_soltada(t_vuelo: float)  ## acaba de soltar una flecha; tardará «t_vuelo» s en llegar

const CLIP := &"disparar"
const F_SOLTAR := 15.0
const F_RECARGAR := 20.0  ## la flecha de la mano reaparece aquí
const F_FIN := 24.0

@export var zona_z_max := -3.6  ## el caballero está a tiro si su z es menor (la mitad del fondo)
@export var usar_mitad := true  ## false: solo cuenta su zona (el tutorial no tiene «mitad del escenario»)
@export var cadencia := 2.0  ## s entre flecha y flecha
@export var alcance := 0.0  ## m a los que empieza a tirar (0: sin límite): no dispara a un caballero que está lejos
@export var vel_flecha := 13.0
@export var gravedad_flecha := 4.0
@export var sonido_tensar := false  ## true: al empezar a tensar suena «arco_tensa» (las salvas del muro se oyen venir)
@export var escena_flecha: PackedScene = preload("res://escenas/flecha.tscn")

## Segundos de vuelo de la última flecha (lo lee quien quiere seguirla, como la cámara lenta de la primera salva).
var ultimo_t_vuelo := 0.0
## Finito: entre tiro y tiro anda hasta ese punto (los arqueros que siguen al muro de escudos).
var puesto_marcha := Vector3.INF
var vel_marcha := 1.2

var _t_desde_tiro := 1.0
var _disparada := false
var _flecha_mano: Node3D
var _mano: Node3D
var _adelanto := 0.0  ## fracción de la velocidad del caballero que se adelanta al apuntar
var _retardo := -1.0  ## s hasta empezar el clip de un tiro pedido (< 0: ninguno pendiente)
var _punto_guion := Vector3.ZERO
var _de_guion := false  ## el tiro en curso es de guion (disparar_a)


func _clips_accion() -> Array[StringName]:
	return [CLIP, &"recibir_dano", &"caer_bocabajo"]


## No camina; con una velocidad de carrera enorme el Animador nunca mezcla el clip correr
## (en ese clip el arco roza la calavera, ver docs/esqueleto.md).
func _vel_animacion() -> Vector2:
	return Vector2(1.0, 100.0)


func _ready() -> void:
	super()
	_flecha_mano = modelo.find_child("flecha_mano", true, false)
	_mano = modelo.find_child("mano_R", true, false)


func _physics_process(delta: float) -> void:
	_t_desde_tiro += delta
	super(delta)


## Alerta (tarea sigilo: desprevenido no dispara hasta verle u oírle), con el caballero al alcance y con línea de tiro libre.
func a_tiro() -> bool:
	return objetivo_vivo() and (not usar_mitad or objetivo.global_position.z < zona_z_max) and _al_alcance() \
			and en_mi_zona(objetivo.global_position) and not esta_desprevenido() and _linea_libre()


## ¿Puede verle? Sin escenario entre su mano y el caballero (el borde de una repisa, un muro): no tira, para no clavar flechas
## en el parapeto. Espera a tenerle despejado.
func _linea_libre() -> bool:
	if not objetivo:
		return false
	var desde := global_position + Vector3.UP * 1.0
	var hasta := objetivo.global_position + Vector3.UP * 0.5
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ESCENARIO)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## ¿Está el caballero dentro del alcance? (en el plano)
func _al_alcance() -> bool:
	return alcance <= 0.0 or vector_al_objetivo().length() <= alcance


func _comportamiento(delta: float) -> void:
	_aplicar_empuje(delta)
	vigilancia.calma_fijo(delta)  # sigilo: sin el caballero en su zona, vuelve a estar desprevenido
	if estado == Estado.ATAQUE:
		_disparando(delta)
		return
	if _retardo >= 0.0:  # un tiro pedido por el director, a la espera de su turno dentro de la salva
		_retardo -= delta
		if objetivo:
			girar_hacia(vector_al_objetivo(), 8.0, delta)
		if _retardo < 0.0:
			_empezar_tiro()
		return
	if puesto_marcha.is_finite():
		var falta := (puesto_marcha - global_position) * Vector3(1, 0, 1)
		var v := (falta * 4.0).limit_length(vel_marcha)
		velocity.x += v.x
		velocity.z += v.z
		if falta.length() > 0.3:
			girar_hacia(falta, 6.0, delta)
			return
	if a_tiro():
		girar_hacia(vector_al_objetivo(), 6.0, delta)
		var de_frente := vector_al_objetivo().normalized().dot(frente_visual()) > 0.9
		if not bajo_director and _t_desde_tiro >= cadencia and de_frente:
			_adelanto = 0.0
			_empezar_tiro()


## El director pide un tiro: ojos encendidos ya y, tras «retardo» s, empieza el clip (suelta a los 0,6 s de eso).
## «adelanto» = fracción de la velocidad del caballero que se adelanta al apuntar (0 = a donde está).
func tirar(adelanto: float, retardo := 0.0) -> void:
	if not esta_vivo() or estado == Estado.ATAQUE or _retardo >= 0.0:
		return
	_adelanto = adelanto
	_de_guion = false
	_brillar(3.0, 0.4)
	if retardo <= 0.0:
		_empezar_tiro()
	else:
		_retardo = retardo


## Tiro de guion (el presagio): una flecha inofensiva y permanente al punto, sin necesidad de objetivo.
func disparar_a(punto: Vector3) -> void:
	if not esta_vivo() or estado == Estado.ATAQUE:
		return
	_punto_guion = punto
	_de_guion = true
	_empezar_tiro()


## Cancela un tiro pedido que aún no ha empezado (el caballero murió o salió de la zona) o que se está tensando y aún no ha
## soltado la flecha (una de guion no: la cinemática manda).
func cancelar_tiro() -> void:
	_retardo = -1.0
	if estado == Estado.ATAQUE and not _disparada and not _de_guion:
		volver_a_reposo(0.15)


## ¿Está a media acción de tiro (pedido, tensando o soltando)?
func tirando() -> bool:
	return estado == Estado.ATAQUE or _retardo >= 0.0


func _empezar_tiro() -> void:
	_retardo = -1.0
	_cambiar(Estado.ATAQUE)
	_t_desde_tiro = 0.0
	_disparada = false
	anim.poner(CLIP, 0.0, 0.1)
	_brillar(3.0, 0.4)
	if sonido_tensar:
		Sonidos.reproducir(&"arco_tensa", global_position)


func _disparando(delta: float) -> void:
	var f := anim.fotograma()
	if f < F_SOLTAR - 1.0:  # apunta mientras tensa
		if _de_guion:
			girar_hacia((_punto_guion - global_position) * Vector3(1, 0, 1), 8.0, delta)
		elif objetivo:
			girar_hacia(vector_al_objetivo(), 8.0, delta)
	if not _disparada and f >= F_SOLTAR:
		_disparada = true
		_soltar_flecha()
		_brillar(1.0, 0.3)
	if _flecha_mano:
		_flecha_mano.visible = f < F_SOLTAR or f >= F_RECARGAR
	if f >= F_FIN:
		volver_a_reposo(0.15)


func _soltar_flecha() -> void:
	Sonidos.reproducir(&"esqueleto_dispara", global_position)
	if not objetivo and not _de_guion:
		return
	var inicio := _mano.global_position + frente_visual() * 0.25 if _mano else global_position + Vector3.UP * 0.5
	var blanco := _punto_guion if _de_guion else objetivo.global_position + Vector3.UP * 0.5
	var t := _t_vuelo(inicio, blanco)
	if not _de_guion and _adelanto > 0.0:
		blanco = PlanDisparos.punto_de_mira(blanco, objetivo.velocity, t, _adelanto)
		t = _t_vuelo(inicio, blanco)
	# Compensa la caída: apunta un poco por encima según el tiempo de vuelo.
	var mira := blanco + Vector3.UP * (0.5 * gravedad_flecha * t * t)
	var f: Flecha = escena_flecha.instantiate()
	get_parent().add_child(f)
	f.lanzar(inicio, (mira - inicio).normalized() * vel_flecha, gravedad_flecha, self, _de_guion, _de_guion)
	ultimo_t_vuelo = t
	flecha_soltada.emit(t)
	tiro_hecho.emit()


func _t_vuelo(inicio: Vector3, blanco: Vector3) -> float:
	return Vector2(blanco.x - inicio.x, blanco.z - inicio.z).length() / vel_flecha


func _al_revivir() -> void:
	if _flecha_mano:
		_flecha_mano.visible = true


func _al_ser_herido() -> void:
	if _flecha_mano:
		_flecha_mano.visible = true
	_t_desde_tiro = minf(_t_desde_tiro, cadencia - 0.8)
