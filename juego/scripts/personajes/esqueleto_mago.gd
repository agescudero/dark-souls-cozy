class_name EsqueletoMago
extends Enemigo
## Esqueleto mago: no se mueve de su puesto (en la arena, cada uno sobre un pilar). Si el caballero entra en
## su zona, se encara con él y conjura una bola de fuego cada «cadencia» segundos. 2 de vida.
## El conjuro se avisa: junta las manos ante el pecho (ojos encendidos) y las empuja hacia delante; la bola sale
## en el fotograma 12 del clip «conjurar», entre las manos, hacia donde está el caballero en ese momento.
## Ver BolaFuego.lanzar_hostil(): quita 2 si acierta; el escudo la para de frente y rodar la esquiva.

const CLIP := &"conjurar"
const F_SOLTAR := 12.0
const F_FIN := 24.0

@export var cadencia := 3.0  ## s entre bola y bola
@export var desfase := 0.0  ## s de retraso del primer conjuro (dos magos juntos no disparan a la vez)

var _t_desde_conjuro := 0.0
var _lanzada := false
var _manos: Array[Node3D] = []


func _clips_accion() -> Array[StringName]:
	return [CLIP, &"recibir_dano", &"caer_bocabajo"]


func _ready() -> void:
	super()
	_t_desde_conjuro = cadencia - 1.0 - desfase
	for n: String in ["mano_R", "mano_L"]:
		var m := modelo.find_child(n, true, false) as Node3D
		if m:
			_manos.append(m)


func _physics_process(delta: float) -> void:
	_t_desde_conjuro += delta
	super(delta)


## Alerta (tarea sigilo: desprevenido no dispara hasta verle u oírle) y con el caballero a tiro.
func a_tiro() -> bool:
	return objetivo_vivo() and en_mi_zona(objetivo.global_position) and not esta_desprevenido()


func _comportamiento(delta: float) -> void:
	_aplicar_empuje(delta)
	vigilancia.calma_fijo(delta)  # sigilo: sin el caballero en su zona, vuelve a estar desprevenido
	if estado == Estado.ATAQUE:
		_conjurando(delta)
		return
	if a_tiro():
		girar_hacia(vector_al_objetivo(), 6.0, delta)
		var de_frente := vector_al_objetivo().normalized().dot(frente_visual()) > 0.9
		if _t_desde_conjuro >= cadencia and de_frente:
			_empezar_conjuro()


func _empezar_conjuro() -> void:
	_cambiar(Estado.ATAQUE)
	_t_desde_conjuro = 0.0
	_lanzada = false
	anim.poner(CLIP, 0.0, 0.1)
	_brillar(3.5, 0.4)


func _conjurando(delta: float) -> void:
	var f := anim.fotograma()
	if f < F_SOLTAR - 1.0 and objetivo:
		girar_hacia(vector_al_objetivo(), 8.0, delta)  # apunta mientras carga
	if not _lanzada and f >= F_SOLTAR:
		_lanzada = true
		_lanzar_bola()
		_brillar(1.0, 0.3)
	if f >= F_FIN:
		volver_a_reposo(0.15)


## Punto entre las manos, un poco por delante: de ahí sale la bola.
func punto_conjuro() -> Vector3:
	var p := global_position + Vector3.UP * 0.5
	if not _manos.is_empty():
		p = Vector3.ZERO
		for m in _manos:
			p += m.global_position
		p /= _manos.size()
	return p + frente_visual() * 0.2


func _lanzar_bola() -> void:
	if not objetivo:
		return
	var desde := punto_conjuro()
	var blanco := objetivo.global_position + Vector3.UP * 0.45
	var b := BolaFuego.new()
	get_parent().add_child(b)
	b.lanzar_hostil(desde, blanco - desde, self)


func _al_ser_herido() -> void:
	_t_desde_conjuro = minf(_t_desde_conjuro, cadencia - 1.2)
