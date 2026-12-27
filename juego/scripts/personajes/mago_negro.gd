class_name MagoNegro
extends Enemigo
## El mago negro, jefe de la cámara de la llama (tarea mago-negro-jefe; `docs/mago_negro.md`, prompt del tutorial 03 §5).
##
## Vuela con su propia altura (`Enemigo` aplica gravedad siempre: aquí se sustituye el bucle de física), siempre
## encarado al caballero. Lanza bolas sueltas o en ráfaga, se aturde (fase 1), cambia de fase y cae derrotado. La vida,
## las fases y el daño por tipo de golpe los lleva `FasesJefe`; el vuelo, `PlanVuelo`. Quien lo gobierna (la pelea o la
## escena de muestra) le da órdenes con los métodos de abajo y escucha sus señales.

signal herido(dano: int)  ## le ha entrado daño (lo aplicado de verdad)
signal recuperado  ## acaba el aturdimiento: ahora es invulnerable hasta `retirarse_a()`
signal ha_llegado  ## termina un vuelo (volar_a, despegar, posarse, retirarse_a)
signal bola_lanzada(bola: BolaFuego)
signal rafaga_terminada
signal derrotado  ## se queda sin vida (empieza a caer cuando se llame a `derrotar()`)
signal vida_cambiada(vida: int, maxima: int)  ## la barra del jefe escucha esta
signal fase_cambiada(fase: int)  ## cruza 30, 20 o 10 de vida: el que gobierna decide la pausa del cambio
signal efecto_derrota(fotograma: int)  ## cada rayo o golpe de la derrota (fotogramas 6, 14, 22, 32, 54 y 66)
signal explosion_final  ## fotograma 54 de la derrota: la última explosión (aquí se rompe el farolillo)
signal encogimiento_empieza  ## fotograma 40 de la derrota: el sombrero empieza a tragárselo
signal sombrero_caido ## fotograma 84 de la derrota: el cuerpo se ha cambiado por el sombrero

const CLIPS: Array[StringName] = [&"reir", &"elevarse", &"posarse", &"flotar", &"flotar_avanzar", &"flotar_atras",
		&"flotar_der", &"flotar_izq", &"lanzar", &"conjuro_grande", &"recibir_dano", &"aturdido", &"derrota"]
## Fotogramas de los clips que se repiten (el modelo los trae sin bucle: se rebobinan al acabar).
const BUCLES := {&"flotar": 48.0, &"flotar_avanzar": 24.0, &"flotar_atras": 24.0, &"flotar_der": 24.0,
		&"flotar_izq": 24.0, &"aturdido": 48.0}
const F_SOLTAR := 12.0  ## fotograma de `lanzar` en que sale la bola
const F_LANZAR_FIN := 28.0
const F_CONJURO_FIN := 60.0
const F_ENCAJAR_FIN := 18.0  ## fotogramas de `recibir_dano`
const F_DERROTA_FIN := 84.0
const F_ENCOGE := 40  ## empieza a encogerse dentro del sombrero (hasta el 54; F_TRAGA de `clips_mago_negro.py`)
const F_DESLIZ_DERROTA := 40.0  ## durante los primeros, se desliza a su punto de caída
const F_EFECTOS_DERROTA: Array[int] = [6, 14, 22, 32]  ## rayo y explosión sobre el cuerpo, cada vez mayores
const F_ULTIMA_EXPLOSION := 54
const F_GOLPE_SOMBRERO := 66
const FUNDIDO_CLIP := 0.2
const T_CAMBIO_CLIP := 0.12  ## s que ha de pedirse otro clip de vuelo antes de cambiar (no parpadea)
const EMPUJE_QUINTO_GOLPE := 3.0  ## m que le despide el golpe que completa el aturdimiento

@export_group("Jefe")
@export var dano_bola := 1  ## rombos que quita su bola
@export var vel_bola := 9.0  ## m/s (las fases 3 y 4 la suben a 7)
@export var alcance_bola := 24.0  ## m antes de que la bola explote sola
@export var separacion_rafaga := 0.65  ## s entre una bola y la siguiente de una ráfaga
@export var altura_vuelo := 2.2  ## m sobre el suelo en las fases de vuelo
@export var t_aturdido := 3.0  ## s que dura el aturdimiento de la fase 1
@export var t_retirada := 1.2  ## s que tarda en volar al puesto más alejado tras recuperarse
@export var aturdible := false  ## true: un golpe le aturde (fase 1); false: nunca

var fases: FasesJefe
var invulnerable := false  ## el golpe rebota con chispas violetas y no quita vida
var en_vuelo := false  ## ¿está en mitad de un vuelo?

var _suelo := 0.0  ## y del suelo bajo él
var _v_desde := Vector3.ZERO
var _v_hasta := Vector3.ZERO
var _v_t := 0.0
var _v_dur := 1.0
var _v_lado := 1.0
var _vel_suave := Vector2.ZERO  ## m/s en el plano, suavizada (decide el clip)
var _antes := Vector3.ZERO
var _bucle := &""  ## clip repetido que suena ahora
var _bucle_libre := true  ## true: el clip se elige solo según el movimiento
var _t_cambio := 0.0
var _clip_pedido := &""
var _n_accion := 0  ## número de acción en curso: una espera a medias se calla si ya no es la suya
var _id_rafaga := 0
var _aturdiendo := false
var _n_aturdimiento := 0
var _derrotado := false
var _aro: MeshInstance3D
var _sombrero: Node3D


func _ready() -> void:
	fases = FasesJefe.new(vida_maxima)
	super._ready()
	_marcador.visible = false  # el jefe no lleva rombos: su vida va en la barra
	vida = fases.vida()
	_apoyar_en(global_position)
	_antes = global_position
	_crear_aro()
	_poner_bucle(&"flotar", 0.0, 0.0)


# --- Para sobrescribir ------------------------------------------------------------

func _clips_accion() -> Array[StringName]:
	return CLIPS


func _actualizar_marcador() -> void:
	pass  # sin rombos sobre la cabeza


## No hay gravedad ni IA propia: el bucle es el suyo (ver más abajo).
func _comportamiento(_delta: float) -> void:
	pass


# --- Órdenes (§5.2) -----------------------------------------------------------------

## Vuela suave a «punto» (solo cuenta x y z) y a «altura» m sobre el suelo en «segundos». Emite `ha_llegado`.
func volar_a(punto: Vector3, altura: float, segundos: float) -> void:
	_v_desde = global_position
	_v_hasta = Vector3(punto.x, _suelo + altura, punto.z)
	_v_dur = maxf(segundos, 0.05)
	_v_t = 0.0
	_v_lado = -_v_lado  # curva alternando de lado
	en_vuelo = true


## Se eleva a `altura` m en el sitio con el clip `elevarse` (acaba en `flotar`).
func despegar(altura := -1.0, segundos := 30.0 / FPS) -> void:
	var n := _empezar_accion(&"elevarse", 0.1)
	volar_a(global_position, altura if altura >= 0.0 else altura_vuelo, segundos)
	await ha_llegado
	_terminar_accion(n)


## Baja al suelo en el sitio con el clip `posarse`.
func posarse(segundos := 24.0 / FPS) -> void:
	var n := _empezar_accion(&"posarse", 0.1)
	volar_a(global_position, 0.0, segundos)
	await ha_llegado
	_terminar_accion(n)


## Una bola, apuntada a donde esté el caballero al soltarla (fotograma 12 de `lanzar`).
func lanzar_bola() -> void:
	var n := _empezar_accion(&"lanzar", 0.1)
	await _soltar_bola(n, -1)
	await esperar((F_LANZAR_FIN - F_SOLTAR) / FPS)
	_terminar_accion(n)


## «n» bolas con «separacion» s entre una y otra, cada una apuntada a donde esté el caballero al salir. Comparten un
## id de ráfaga (el jefe cuenta las devueltas de cada una). Emite `bola_lanzada` por bola y `rafaga_terminada` al final.
func lanzar_rafaga(n_bolas := 3, separacion := -1.0) -> void:
	var sep := separacion if separacion > 0.0 else separacion_rafaga
	_id_rafaga += 1
	var id := _id_rafaga
	var n := _empezar_accion(&"lanzar", 0.1)
	for i in n_bolas:
		if i > 0:
			anim.poner(&"lanzar", 0.0, 0.05)  # el clip vuelve a empezar para cada bola
		await _soltar_bola(n, id)
		if n != _n_accion:
			return
		if i < n_bolas - 1:
			await esperar(maxf(sep - F_SOLTAR / FPS, 0.0))
	rafaga_terminada.emit()  # en cuanto sale la última bola: el brazo aún baja mientras quien manda decide qué sigue
	await esperar((F_LANZAR_FIN - F_SOLTAR) / FPS)
	_terminar_accion(n)


## Corta lo que esté haciendo (bolas a medias, aturdimiento, vuelo) y vuelve a flotar en el sitio.
func cancelar() -> void:
	if _derrotado:
		return
	_n_accion += 1
	_n_aturdimiento += 1
	_aturdiendo = false
	en_vuelo = false
	_estrellas.visible = false
	_bucle_libre = true
	_poner_bucle(&"flotar", 0.0, FUNDIDO_CLIP)


## Vuelve a empezar (el caballero ha reaparecido): vida llena, en pie en «puesto», sin bolas en el aire.
func reiniciar_jefe(puesto: Vector3) -> void:
	_derrotado = false
	cancelar()
	fases.reiniciar()
	vida = fases.vida()
	invulnerable = false
	aturdible = false
	empujar(Vector3.ZERO, 0.0)
	_cambiar(Estado.REPOSO)
	collision_layer = Capas.ENEMIGOS
	if is_instance_valid(_sombrero):
		_sombrero.queue_free()
	_sombrero = null
	modelo.visible = true
	_borrar_bolas()
	_apoyar_en(puesto)
	reset_physics_interpolation()
	vida_cambiada.emit(vida, vida_maxima)


## En el suelo y de pie con el clip `reposo` (el corro del ritual): no flota ni elige clips de vuelo. Cualquier acción
## (`despegar`, `lanzar_bola`, `cancelar`) lo saca de ahí.
func reposar() -> void:
	_n_accion += 1
	_bucle_libre = false
	_bucle = &""
	anim.soltar(0.2)


## Un manotazo hacia delante: el clip `lanzar` sin bola (la cinemática del ritual manda a los lacayos con él).
func manotazo() -> void:
	var n := _empezar_accion(&"lanzar", 0.1)
	await esperar(F_LANZAR_FIN / FPS)
	_terminar_accion(n)


## La punta del bastón (va en la mano derecha, vertical): de ahí sale el hilo de las resurrecciones.
func punto_baston() -> Vector3:
	var mano := modelo.find_child("mano_R", true, false) as Node3D
	if mano:
		return mano.global_position + Vector3.UP * 0.7
	return punto_conjuro() + Vector3.UP * 0.5


## Carga en la brasa del bastón y suelta (60 fotogramas): lo que hace al cambiar de fase.
func conjurar_grande() -> void:
	var n := _empezar_accion(&"conjuro_grande", 0.15)
	await esperar(F_CONJURO_FIN / FPS)
	_terminar_accion(n)


## Lo deja aturdido `t_aturdido` s (clip `aturdido`): le entra todo hasta el tope de 5. Se llama solo al herirle si
## `aturdible`; también se puede pedir a mano.
func aturdir_jefe() -> void:
	if _aturdiendo or _derrotado:
		return
	if not fases.aturdido():
		fases.empezar_aturdimiento()
	_aturdiendo = true
	_n_aturdimiento += 1
	var n := _n_aturdimiento
	_n_accion += 1  # cancela lo que estuviera haciendo
	_bucle_libre = false
	_poner_bucle(&"aturdido", 0.0, 0.1)
	_estrellas.visible = true
	await esperar(t_aturdido)
	if n == _n_aturdimiento and _aturdiendo and not _derrotado:
		_recuperarse()


## Tras recuperarse: invulnerable, vuela a «punto» en `t_retirada` s y vuelve a poder ser herido al llegar.
func retirarse_a(punto: Vector3) -> void:
	invulnerable = true
	volar_a(punto, 0.0, t_retirada)
	await ha_llegado
	if not _derrotado:
		invulnerable = false


## Cae derrotado: se desliza a «punto_caida», cuatro rayos lo sacuden, el sombrero se traga el cuerpo y cae; en el
## fotograma 84 se cambia por `sombrero_caido_v1.glb` (`DerrotaMago` le pone el aviso y el brillo para inspeccionarlo).
func derrotar(punto_caida: Vector3) -> void:
	if _derrotado:
		return
	_derrotado = true
	_n_accion += 1
	_n_aturdimiento += 1
	_aturdiendo = false
	invulnerable = true
	en_vuelo = false
	_cambiar(Estado.MUERTO)  # ya no se le fija ni es un objetivo
	_aro.visible = false  # el aro del suelo se queda atrás mientras se desliza
	collision_layer = 0
	_estrellas.visible = false
	_borrar_bolas()
	_bucle_libre = false
	_bucle = &""
	anim.poner(&"derrota", 0.0, 0.1)
	var desde := global_position
	var y0 := desde.y
	var hasta := Vector3(punto_caida.x, y0, punto_caida.z)
	_suelo = _suelo_en(hasta)  # el del punto de caída: donde estaba (sobre un barril o un pilar) no vale
	var hecho: Array[int] = []
	var encoge_avisado := false
	var t := 0.0
	while t < F_DERROTA_FIN / FPS:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		if get_tree().paused:
			continue
		var delta := get_physics_process_delta_time()
		t += delta
		var f := t * FPS
		if f <= F_DESLIZ_DERROTA:
			global_position = desde.lerp(hasta, PlanVuelo.suavizado(f / F_DESLIZ_DERROTA))
		if f >= F_ENCOGE and not encoge_avisado:
			encoge_avisado = true
			encogimiento_empieza.emit()
		for fe: int in F_EFECTOS_DERROTA + [F_ULTIMA_EXPLOSION, F_GOLPE_SOMBRERO]:
			if f >= fe and fe not in hecho:
				hecho.append(fe)
				_efecto_derrota(fe)
		if f >= F_ULTIMA_EXPLOSION and f <= F_GOLPE_SOMBRERO:  # el sombrero, ya solo, cae desde su altura
			var k := (f - F_ULTIMA_EXPLOSION) / (F_GOLPE_SOMBRERO - F_ULTIMA_EXPLOSION)
			global_position.y = lerpf(y0, _suelo, k * k)
		elif f > F_GOLPE_SOMBRERO:
			global_position.y = _suelo
		anim.actualizar(delta, 0.0, true, Vector2(0, 1))
	_cambiar_por_sombrero()
	sombrero_caido.emit()


# --- Contrato golpeable -------------------------------------------------------------

func recibir_golpe(golpe: Golpe) -> StringName:
	if _derrotado or estado == Estado.MUERTO:
		return Golpe.ESQUIVADO
	if invulnerable or fases.en_cambio():
		_rebote(golpe)
		return Golpe.BLOQUEADO
	if aturdible and not fases.aturdido() and not _aturdiendo:
		fases.empezar_aturdimiento()  # el golpe que lo aturde ya cuenta para el tope de 5
	var r := fases.golpear(_tipo_de(golpe), golpe.id_rafaga, golpe.dano)
	if r[&"dano"] <= 0:
		if not _aturdiendo:
			fases.terminar_aturdimiento()
		_rebote(golpe)
		return Golpe.BLOQUEADO
	vida = fases.vida()
	herido.emit(r[&"dano"])
	vida_cambiada.emit(vida, vida_maxima)
	Efectos.destello(modelo)
	Sonidos.reproducir(&"impacto", global_position, -3.0)
	if r[&"derrotado"]:
		_cancelar_aturdimiento()
		invulnerable = true
		derrotado.emit()
	elif r[&"cambio_de_fase"]:
		_cancelar_aturdimiento()  # prima el cambio de fase
		fase_cambiada.emit(fases.fase())
	elif r[&"fin_aturdimiento"]:  # el golpe que completa los 5 lo despide y corta el aturdimiento
		empujar(-direccion_hacia(golpe.origen), EMPUJE_QUINTO_GOLPE)
		_recuperarse()
	elif fases.aturdido() and not _aturdiendo:
		aturdir_jefe()
	else:
		_encajar()
	return Golpe.HERIDO


## Reacción al daño (tarea pulido-tutorial): mientras flota, el clip `recibir_dano` (18 fotogramas) sin parar el vuelo, y vuelve
## a flotar. No entra si hace otra cosa (lanzar, conjurar, aturdido, derrota) ni si ya está encajando un golpe.
func _encajar() -> void:
	if not _bucle_libre or _derrotado or _aturdiendo:
		return
	var n := _empezar_accion(&"recibir_dano", 0.05)
	await esperar(F_ENCAJAR_FIN / FPS)
	_terminar_accion(n)


func esta_vivo() -> bool:
	return not _derrotado and estado != Estado.MUERTO


func _cancelar_aturdimiento() -> void:
	if not _aturdiendo:
		return
	_aturdiendo = false
	_n_aturdimiento += 1
	_estrellas.visible = false
	_bucle_libre = true
	_poner_bucle(&"flotar", 0.0, FUNDIDO_CLIP)


func _tipo_de(golpe: Golpe) -> FasesJefe.Tipo:
	match golpe.tipo:
		Golpe.TIPO_TAJO:
			return FasesJefe.Tipo.TAJO
		Golpe.TIPO_CAIDA:
			return FasesJefe.Tipo.CAIDA
		Golpe.TIPO_BOLA_DEVUELTA:
			return FasesJefe.Tipo.BOLA_DEVUELTA
	return FasesJefe.Tipo.OTRO


func _rebote(golpe: Golpe) -> void:
	Efectos.chispas(get_parent(), global_position + Vector3.UP * 0.6 - direccion_hacia(golpe.origen) * 0.3)
	Sonidos.reproducir(&"bloqueo_espada", global_position, -4.0)


func _recuperarse() -> void:
	if not _aturdiendo:
		return
	_aturdiendo = false
	_n_aturdimiento += 1
	fases.terminar_aturdimiento()
	_estrellas.visible = false
	invulnerable = true  # hasta que `retirarse_a()` lo deje en su puesto
	_bucle_libre = true
	_poner_bucle(&"flotar", 0.0, FUNDIDO_CLIP)
	recuperado.emit()


## Lo que pasa cuando una bola de fuego sale o el jefe se detiene: ver BolaFuego.
func _soltar_bola(n: int, id: int) -> void:
	# Mira al caballero mientras carga: gira hacia él durante el medio segundo previo.
	await esperar(F_SOLTAR / FPS)
	if n != _n_accion or _derrotado or not objetivo_vivo():
		return
	var desde := punto_conjuro()
	var blanco := objetivo.global_position + Vector3.UP * 0.45
	var b := BolaFuego.new()
	b.dano_hostil = dano_bola
	b.vel_hostil = vel_bola
	b.alcance = alcance_bola
	b.persigue_a_origen = true
	b.id_rafaga = id
	get_parent().add_child(b)
	b.lanzar_hostil(desde, blanco - desde, self)
	bola_lanzada.emit(b)
	tiro_hecho.emit()


## De dónde sale la bola: la mano izquierda (el bastón va en la derecha).
func punto_conjuro() -> Vector3:
	var mano := modelo.find_child("mano_L", true, false) as Node3D
	if mano:
		return mano.global_position + frente_visual() * 0.15
	return global_position + Vector3.UP * 0.8 + frente_visual() * 0.3


## Quita del aire las bolas que él lanzó (al cambiar de fase y al reiniciarse).
func quitar_bolas() -> void:
	_borrar_bolas()


func _borrar_bolas() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
		var b := n as BolaFuego
		if b and b.es_de(self):
			b.queue_free()


# --- Bucle de física propio ----------------------------------------------------------

func _physics_process(delta: float) -> void:
	t_estado += delta
	if _derrotado:
		return  # `derrotar()` lo mueve y lo anima
	_suelo = _buscar_suelo()
	_antes = global_position
	if en_vuelo:
		_paso_vuelo(delta)
	else:
		_paso_libre(delta)
	var v := (global_position - _antes) / maxf(delta, 0.0001)
	_vel_suave = _vel_suave.lerp(Vector2(v.x, v.z), 1.0 - exp(-10.0 * delta))
	if not _aturdiendo and objetivo_vivo():
		girar_hacia(vector_al_objetivo(), 6.0, delta)  # mira siempre al caballero
	_elegir_clip(delta)
	anim.actualizar(delta, 0.0, true, Vector2(0, 1))
	_girar_modelo(delta, 8.0)
	_actualizar_aro()


func _paso_vuelo(delta: float) -> void:
	_v_t += delta
	var s := _v_t / _v_dur
	global_position = PlanVuelo.posicion(_v_desde, _v_hasta, s, _v_lado)
	if s >= 1.0:
		global_position = _v_hasta
		en_vuelo = false
		ha_llegado.emit()


## Quieto (o empujado por un golpe): conserva su altura sobre el suelo.
func _paso_libre(delta: float) -> void:
	var altura := global_position.y - _suelo
	_aplicar_empuje(delta)
	velocity.y = 0.0
	move_and_slide()
	global_position.y = _suelo + maxf(altura, 0.0)


## Lo pone de pie en «puesto», que trae la altura de su suelo: el rayo solo la afina. No puede depender de él: en la
## carga por partes la escena está parada, el suelo aún no está en la física y el rayo no encuentra nada (error-jefe).
func _apoyar_en(puesto: Vector3) -> void:
	global_position = puesto
	_suelo = puesto.y
	_suelo = _buscar_suelo()
	global_position.y = _suelo


## La y del suelo bajo «punto», sin contar los destructibles (barriles, vasijas): el sombrero cae al suelo de verdad.
func _suelo_en(punto: Vector3) -> float:
	var desde := punto + Vector3.UP * 0.5
	var q := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 40.0, Capas.ESCENARIO)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return (r["position"] as Vector3).y if not r.is_empty() else _suelo


func _buscar_suelo() -> float:
	var desde := global_position + Vector3.UP * 0.5
	var q := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 40.0, Capas.SUELO)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return (r["position"] as Vector3).y if not r.is_empty() else _suelo


# --- Clips -----------------------------------------------------------------------------

func _empezar_accion(clip: StringName, fundido: float) -> int:
	_n_accion += 1
	_bucle_libre = false
	_bucle = &""
	anim.poner(clip, 0.0, fundido)
	return _n_accion


## Fin de una acción suelta: vuelve a flotar (si no ha empezado otra cosa entretanto).
func _terminar_accion(n: int) -> void:
	if n != _n_accion or _derrotado:
		return
	_bucle_libre = true
	_poner_bucle(&"flotar", 0.0, FUNDIDO_CLIP)


func _poner_bucle(clip: StringName, desde: float, fundido: float) -> void:
	_bucle = clip
	_clip_pedido = clip
	_t_cambio = 0.0
	anim.poner(clip, desde, fundido)


func _elegir_clip(delta: float) -> void:
	if _bucle == &"":
		return
	if _bucle_libre:
		var f := frente_visual()
		var dir := Vector2(_vel_suave.x * f.cross(Vector3.UP).x + _vel_suave.y * f.cross(Vector3.UP).z,
				_vel_suave.x * f.x + _vel_suave.y * f.z)
		var pedido := PlanVuelo.clip_para(dir, _vel_suave.length(), _bucle)
		if pedido != _bucle:
			_t_cambio = _t_cambio + delta if pedido == _clip_pedido else 0.0
			_clip_pedido = pedido
			if _t_cambio >= T_CAMBIO_CLIP:
				var largo: float = BUCLES[_bucle]
				_poner_bucle(pedido, fmod(anim.fotograma(), largo) * (24.0 / largo if pedido != &"flotar" else 1.0),
						FUNDIDO_CLIP)
		else:
			_t_cambio = 0.0
	var largo_b: float = BUCLES.get(_bucle, 0.0)
	if largo_b > 0.0 and anim.fotograma() >= largo_b:
		anim.buscar(fmod(anim.fotograma(), largo_b))  # el modelo no los trae en bucle: se rebobinan


# --- Aro naranja y efectos ---------------------------------------------------------------

## Un aro en el suelo debajo de él mientras vuela: dice dónde está de verdad.
func _crear_aro() -> void:
	_aro = MeshInstance3D.new()
	_aro.name = "AroSuelo"
	_aro.mesh = Recursos.obtener(&"aro_mago", func() -> Mesh:
		var m := TorusMesh.new()
		m.inner_radius = 0.58
		m.outer_radius = 0.72
		m.rings = 24
		m.ring_segments = 6
		return m)
	_aro.scale = Vector3(1.0, 0.2, 1.0)
	_aro.material_override = Recursos.obtener(&"aro_mago_mat", func() -> Material:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.5, 0.12)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.45, 0.08)
		mat.emission_energy_multiplier = 2.5
		return mat)
	_aro.top_level = true  # no gira ni sube con él
	_aro.visible = false
	_aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_aro)


func _actualizar_aro() -> void:
	if not _aro:
		return
	var altura := global_position.y - _suelo
	_aro.visible = altura > 0.3 and not _derrotado
	if _aro.visible:
		_aro.global_position = Vector3(global_position.x, _suelo + 0.04, global_position.z)
		_aro.scale = Vector3.ONE * clampf(1.0 + (altura - 1.0) * 0.1, 0.9, 1.4) * Vector3(1.0, 0.2, 1.0)


## Rayo y explosión sobre el cuerpo (fotogramas 6, 14, 22 y 32, cada vez mayores), última explosión (54) y golpe del
## sombrero (66).
func _efecto_derrota(f: int) -> void:
	var centro := global_position + Vector3.UP * 0.7
	var idx := F_EFECTOS_DERROTA.find(f)
	efecto_derrota.emit(f)
	if f == F_GOLPE_SOMBRERO:
		Efectos.polvo(get_parent(), Vector3(global_position.x, _suelo, global_position.z))
		Sonidos.reproducir(&"impacto", global_position, 0.0)
		Efectos.sacudir(get_tree(), 0.1)
		return
	var fuerza := 1.0 + 0.5 * (idx if idx >= 0 else 4)
	Efectos.onda(get_parent(), centro, 0.8 * fuerza)
	Efectos.chispas(get_parent(), centro)
	Efectos.destello(modelo, Color(0.8, 0.5, 1.0, 0.8))
	Sonidos.reproducir(&"fuego_explota", global_position, -2.0 + idx)
	Efectos.sacudir(get_tree(), 0.06 * fuerza)
	if f == F_ULTIMA_EXPLOSION:  # tapa que el cuerpo ya no está
		Efectos.humo(get_parent(), centro)
		explosion_final.emit()


## Fotograma 84: el cuerpo desaparece y queda el sombrero rígido, en el mismo sitio y giro.
func _cambiar_por_sombrero() -> void:
	var ps := load("res://arte/mago_negro/sombrero_caido_v1.glb") as PackedScene
	if not ps:
		return
	_sombrero = ps.instantiate() as Node3D
	get_parent().add_child(_sombrero)
	_sombrero.global_transform = modelo.global_transform
	_sombrero.reset_physics_interpolation()
	modelo.visible = false
	_aro.visible = false
	_marcador.visible = false


## El sombrero caído (null hasta el fotograma 84 de la derrota).
func sombrero() -> Node3D:
	return _sombrero if is_instance_valid(_sombrero) else null


## ¿Está aturdido (fase 1)?
func aturdido() -> bool:
	return _aturdiendo
