class_name EsqueletoMago
extends Enemigo
## Esqueleto mago: no se mueve de su puesto (en la arena, cada uno sobre un pilar). Si el caballero entra en
## su zona, se encara con él y conjura una bola de fuego cada «cadencia» segundos. 2 de vida.
## El conjuro se avisa: junta las manos ante el pecho (ojos encendidos) y las empuja hacia delante; la bola sale
## en el fotograma 12 del clip «conjurar», entre las manos, hacia donde está el caballero en ese momento.
## Ver BolaFuego.lanzar_hostil(): quita «dano_bola» si acierta; el escudo la para de frente y rodar la esquiva.
##
## Tutorial (tarea t2-sala-foso): bajo un DirectorDisparos conjura solo cuando se le pide («tirar()»), y en la cinemática
## del foso hace el gesto con «guion_conjurar()» (las bolas de guion las suelta la secuencia).

signal bola_lanzada(bola: BolaFuego)  ## acaba de soltar esta bola contra el caballero

const CLIP := &"conjurar"
const F_SOLTAR := 12.0
const F_FIN := 24.0
const BORDE_MAX := 5.0  ## m: lo más lejos que se busca el borde (más allá, lo que tape es cobertura y se respeta)

@export var cadencia := 3.0  ## s entre bola y bola
@export var desfase := 0.0  ## s de retraso del primer conjuro (dos magos juntos no disparan a la vez)
@export var dano_bola := BolaFuego.DANO_HOSTIL  ## rombos que quita su bola
@export var vel_bola := BolaFuego.VEL_HOSTIL  ## m/s de su bola hasta que se la devuelven
@export var salva_el_borde := false  ## desde una cornisa: si la recta se queda en su borde, sale llana hasta pasarlo

var _t_desde_conjuro := 0.0
var _lanzada := false
var _manos: Array[Node3D] = []
var _cargando_guion := false  ## en una cinemática, hace el gesto y aún no ha llegado al fotograma de soltar


## ¿Está cargando un conjuro que aún no ha soltado? (también el gesto de una cinemática). Lo mira LuzConjuro.
func conjurando() -> bool:
	if estado == Estado.MUERTO:
		return false
	if estado == Estado.GUION:
		return _cargando_guion and anim.accion == CLIP
	return estado == Estado.ATAQUE and not _lanzada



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
		if not bajo_director and _t_desde_conjuro >= cadencia and de_frente:
			_empezar_conjuro()


## Lo pide el DirectorDisparos: conjura ya (la bola sale en el fotograma F_SOLTAR). El adelanto no se usa: apunta a
## donde está el caballero al soltar.
func tirar(_adelanto: float, _retardo := 0.0) -> void:
	if not esta_vivo() or estado == Estado.ATAQUE:
		return
	_empezar_conjuro()


func tirando() -> bool:
	return estado == Estado.ATAQUE


## Un conjuro que aún no ha soltado su bola se deshace.
func cancelar_tiro() -> void:
	if estado == Estado.ATAQUE and not _lanzada:
		volver_a_reposo(0.15)


## Gesto de conjurar de una cinemática (en guion, sin bola): el fotograma de soltar cae a los «hasta_soltar» s.
func guion_conjurar(hasta_soltar: float) -> void:
	anim.ritmo_accion = (F_SOLTAR / FPS) / maxf(hasta_soltar, 0.05)
	anim.poner(CLIP, 0.0, 0.1)
	_cargando_guion = true
	_brillar(3.5, minf(0.4, hasta_soltar))
	await esperar(hasta_soltar)
	_cargando_guion = false
	if estado != Estado.GUION:
		return
	anim.ritmo_accion = 1.0
	_brillar(1.0, 0.3)
	await esperar((F_FIN - F_SOLTAR) / FPS)
	if estado == Estado.GUION and anim.accion == CLIP:
		anim.soltar(0.15)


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
	b.dano_hostil = dano_bola
	b.vel_hostil = vel_bola
	get_parent().add_child(b)
	b.lanzar_hostil(desde, blanco - desde, self)
	var paso := _paso_sobre_el_borde(desde, blanco)
	if paso.is_finite():
		b.doblar_en(paso, blanco)
	bola_lanzada.emit(b)
	tiro_hecho.emit()


## Primer punto, saliendo a la altura de las manos, desde el que se ve el blanco por debajo de la cornisa. INF: tira
## recto (no hace falta, o no hay borde que salvar).
func _paso_sobre_el_borde(desde: Vector3, blanco: Vector3) -> Vector3:
	if not salva_el_borde or _despejado(desde, blanco):
		return Vector3.INF
	var llano := (blanco - desde) * Vector3(1, 0, 1)
	var s := 0.25
	while s <= minf(BORDE_MAX, llano.length()):
		var p := desde + llano.normalized() * s
		if _despejado(p + Vector3.DOWN * 0.2, blanco):  # con margen: la bola no roza el canto
			return p
		s += 0.25
	return Vector3.INF


func _despejado(desde: Vector3, hasta: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, Capas.ESCENARIO)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _al_ser_herido() -> void:
	_t_desde_conjuro = minf(_t_desde_conjuro, cadencia - 1.2)
