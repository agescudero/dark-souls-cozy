class_name Arquero
extends Enemigo
## Esqueleto arquero: no se mueve de su puesto. Si el caballero entra en su mitad del escenario
## (z < zona_z_max), se encara con él y dispara una flecha cada «cadencia» segundos.
## El tiro se avisa: se pone de perfil, tensa (ojos encendidos) y suelta en el fotograma 15 del clip.

const CLIP := &"disparar"
const F_SOLTAR := 15.0
const F_RECARGAR := 20.0  ## la flecha de la mano reaparece aquí
const F_FIN := 24.0

@export var zona_z_max := -3.6  ## el caballero está a tiro si su z es menor (la mitad del fondo)
@export var cadencia := 2.0  ## s entre flecha y flecha
@export var vel_flecha := 13.0
@export var gravedad_flecha := 4.0
@export var escena_flecha: PackedScene = preload("res://escenas/flecha.tscn")

var _t_desde_tiro := 1.0
var _disparada := false
var _flecha_mano: Node3D
var _mano: Node3D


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


## Alerta (tarea sigilo: desprevenido no dispara hasta verle u oírle) y con el caballero a tiro.
func a_tiro() -> bool:
	return objetivo_vivo() and objetivo.global_position.z < zona_z_max and en_mi_zona(objetivo.global_position) \
			and not esta_desprevenido()


func _comportamiento(delta: float) -> void:
	_aplicar_empuje(delta)
	vigilancia.calma_fijo(delta)  # sigilo: sin el caballero en su zona, vuelve a estar desprevenido
	if estado == Estado.ATAQUE:
		_disparando(delta)
		return
	if a_tiro():
		girar_hacia(vector_al_objetivo(), 6.0, delta)
		var de_frente := vector_al_objetivo().normalized().dot(frente_visual()) > 0.9
		if _t_desde_tiro >= cadencia and de_frente:
			_empezar_tiro()


func _empezar_tiro() -> void:
	_cambiar(Estado.ATAQUE)
	_t_desde_tiro = 0.0
	_disparada = false
	anim.poner(CLIP, 0.0, 0.1)
	_brillar(3.0, 0.4)


func _disparando(delta: float) -> void:
	var f := anim.fotograma()
	if f < F_SOLTAR - 1.0 and objetivo:
		girar_hacia(vector_al_objetivo(), 8.0, delta)  # apunta mientras tensa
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
	if not objetivo:
		return
	var inicio := _mano.global_position + frente_visual() * 0.25 if _mano else global_position + Vector3.UP * 0.5
	var blanco := objetivo.global_position + Vector3.UP * 0.5
	# Compensa la caída: apunta un poco por encima según el tiempo de vuelo.
	var t := Vector2(blanco.x - inicio.x, blanco.z - inicio.z).length() / vel_flecha
	var mira := blanco + Vector3.UP * (0.5 * gravedad_flecha * t * t)
	var f: Flecha = escena_flecha.instantiate()
	get_parent().add_child(f)
	f.lanzar(inicio, (mira - inicio).normalized() * vel_flecha, gravedad_flecha, self)


func _al_revivir() -> void:
	if _flecha_mano:
		_flecha_mano.visible = true


func _al_ser_herido() -> void:
	if _flecha_mano:
		_flecha_mano.visible = true
	_t_desde_tiro = minf(_t_desde_tiro, cadencia - 0.8)
