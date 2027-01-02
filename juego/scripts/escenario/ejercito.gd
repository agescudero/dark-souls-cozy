class_name Ejercito
extends Node3D
## El ejército de la explanada (tarea t5-ejercito, tutorial 05, ⑨): dieciséis espadachines sin escudo que esperan en bloque,
## encienden los ojos, golpean el suelo, marchan y rompen filas para rodear al caballero; y, detrás, el caballero ocre al
## que mataron, con sus huesos, su haz de luna y su memorial. Las reglas sin motor están en FormacionMarcha.
## Todos llevan «reinicio_memorial = false»: los devuelve este nodo (grupo «reiniciables»), salvo que ya estén
## vencidos (EstadoJuego.ejercito_vencido): entonces no vuelven ni se crean.

const ESPADACHIN := "res://escenas/esqueleto_sin_escudo.tscn"
const ZONA := &"t5_ejercito"
const GRUPO_ATAQUE := &"ejercito"
const CLIP_GOLPE := &"golpear_suelo"
const T_GOLPE := 28.0 / 24.0  ## s que dura el aviso
const F_GOLPE_SUELO := 8  ## fotograma del clip en que la espada toca el suelo
const T_IMPACTO := F_GOLPE_SUELO / 24.0
const OCRE := Color("8a6a2a")
const GIRO_CAIDO := 100.0  ## grados
const RADIO_HAZ := 1.8
const OJOS_ESPERA := 0.25
const OJOS_AVISO := 4.0
const EN_PUESTO := 0.2  ## m: se da por formado
const VEL_PUESTO := 4.0  ## m/s como mucho para no perder el sitio al girar el bloque

@export var cuantos := 16
@export var separacion := 1.2  ## m entre puestos de una fila: con 1,2 una bola alcanza hasta cinco
@export var fondo := 1.2
@export var desfase := 0.6
@export var vel_marcha := 1.6
@export var vel_giro := 25.0  ## grados/s: con 9 m de frente, más deprisa las puntas no llegan a su puesto
@export var dist_rompe := 6.0
@export var t_huida := 1.5  ## s con el caballero fuera de la zona para volver a formar
@export var anillo_dentro := 1.4
@export var anillo_fuera := 2.8
@export var plazas_dentro := 4
@export var cadencia := 0.5  ## entre ataques de dos distintos (el turno es único: ver Esqueleto)
@export var paciencia := Vector2(0.0, 0.3)
@export var zoom := 1.35
@export var hueco_minimo := 0.8  ## m: sueltos, dos que estén más juntos se apartan
@export_group("Cerco")
@export var por_ala := 4  ## cuántos de cada extremo rodean al romper filas
@export var angulos_ala := PackedFloat32Array([100, 123, 147, 170])  ## grados desde su frente: el más abierto, detrás
@export var radio_viaje := 3.0  ## m a los que rodea una punta, por fuera
@export var radio_cierre := 1.8  ## m a los que se queda al llegar (ya alcanza)
@export var vel_envolver := 2.5  ## el caballero corre a 3,8
@export var giro_eje := 40.0  ## grados/s: un quiebro del caballero deja el cerco atrás
@export var plazas_ataque := 2
@export var separacion_ataque := 90.0  ## grados entre los dos que atacan a la vez
@export_group("")

var tramo: TramoDescenso
var por_pasos := false  ## lo monta su tramo, paso a paso (pasos()); si no, entero al entrar en el árbol
var estado := FormacionMarcha.Estado.ESPERA
var soldados: Array[Esqueleto] = []
var centro := MapaDescenso.EJERCITO_CENTRO  ## del bloque, local del tramo
var rumbo := MapaDescenso.EJERCITO_RUMBO
var caido: CuerpoCaido
var memorial: Memorial
var marcha_sonido: AudioStreamPlayer3D  ## «marcha_huesos»: mudo hasta t5-atmosfera
var abierto := false  ## encuadre abierto

var _dentro: Array[bool] = []  ## anillo interior, por soldado
var _puesto: Array[int] = []  ## puesto de cada soldado en el bloque (−1: caído)
var _papel: Array[int] = []  ## −1 y +1: las puntas del cerco; 0: el centro
var _destino: Array[float] = []  ## ángulo de cada punta, en radianes
var _eje := 0.0  ## del caballero hacia el centro del ejército
var _locales: Array[Vector2] = []
var _vida: Array[int] = []
var _mascara: Array[int] = []
var _t_estado := 0.0
var _t_fuera := 0.0
var _golpe_sonado := false
var _jugador: Jugador


func _ready() -> void:
	if not por_pasos:
		for paso in pasos():
			paso.call()


## Los pasos del montaje (Tramo.pasos()), ya colgado del tramo: un soldado por paso.
func pasos() -> Array[Callable]:
	var r: Array[Callable] = [_poner_caido, _poner_sonido]
	if not EstadoJuego.ejercito_vencido:
		_locales = FormacionMarcha.puestos(cuantos, separacion, fondo, desfase)
		var escena := load(ESPADACHIN) as PackedScene
		for i in cuantos:
			r.append(_crear.bind(escena, i))
	r.append(add_to_group.bind(ReinicioMundo.GRUPO))  # ya está entero
	return r


func _poner_sonido() -> void:
	marcha_sonido = AudioStreamPlayer3D.new()
	marcha_sonido.name = "marcha_huesos"
	marcha_sonido.position = _sitio(centro)
	add_child(marcha_sonido)


## Para los guiones que cruzan la explanada probando otra cosa: sin ejército.
func apagar() -> void:
	_encuadrar(false)
	for e in soldados:
		e.queue_free()
	soldados.clear()
	process_mode = Node.PROCESS_MODE_DISABLED


func vivos() -> int:
	var n := 0
	for e in soldados:
		if e.esta_vivo():
			n += 1
	return n


## Morir o descansar en un memorial: con alguno en pie vuelven todos a su puesto, con la vida llena.
func reiniciar_mundo() -> void:
	if EstadoJuego.ejercito_vencido:
		return
	for e in soldados:
		e.revivir()
	_formar_de_nuevo(true)


# --- Montaje -----------------------------------------------------------------------------------------

func _sitio(p: Vector2, alza := 0.0) -> Vector3:
	return Vector3(p.x, tramo.altura(p) + alza, p.y)


func _en_mundo(p: Vector2) -> Vector3:
	return to_global(_sitio(p))


func _crear(escena: PackedScene, i: int) -> void:
	var e := escena.instantiate() as Esqueleto
	e.name = "Espadachin%d" % (i + 1)
	e.sigilo = false
	e.vista = 22.0
	e.correa = 22.0
	e.desnivel_max = 2.0  # la explanada baja 1 m de punta a punta
	e.ancla_correa = tramo.global_position + _sitio(MapaDescenso.EJERCITO_ANCLA)
	e.reinicio_memorial = false
	e.suelta_esperanza = true
	e.grupo_ataque = GRUPO_ATAQUE
	e.cadencia_grupo = cadencia
	e.paciencia = paciencia
	e.plazas_ataque = plazas_ataque
	e.separacion_ataque = separacion_ataque
	e.vel_cerco = vel_envolver
	e.position = _sitio(FormacionMarcha.en_mundo(centro, rumbo, _locales[i]), 0.02)
	e.rotation.y = rumbo
	add_child(e)
	e.zona = ZONA
	e.en_formacion = true
	e.mirada_formacion = _dir(rumbo)
	e.murio.connect(_al_caer_uno)
	e.brillar(OJOS_ESPERA, 0.01)
	soldados.append(e)
	_dentro.append(false)
	_papel.append(0)
	_destino.append(0.0)
	_puesto.append(i)
	_vida.append(e.vida)
	_mascara.append(e.collision_mask)


func _poner_caido() -> void:
	caido = CuerpoCaido.new()
	caido.name = "CaidoOcre"
	caido.armas_rotas = false
	caido.tinte_capa = OCRE
	caido.position = _sitio(MapaDescenso.CAIDO_OCRE)
	caido.rotation.y = deg_to_rad(GIRO_CAIDO)
	add_child(caido)
	caido.add_child(CuerpoCaido.armas_enteras(
			Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.48, 0.03, 0.15)),
			Transform3D(Basis(Vector3.UP, -0.9), Vector3(-0.45, 0.02, -0.25))))
	for i in MapaDescenso.HUESOS.size():
		var h := MontonHuesos.new()
		h.name = "Huesos%d" % (i + 1)
		h.position = _sitio(MapaDescenso.HUESOS[i])
		h.rotation.y = i * 2.3
		add_child(h)
	_poner_haz()
	memorial = Memorial.new()
	memorial.name = "MemorialEjercito"
	memorial.id = &"ejercito"
	memorial.color_cinta = OCRE
	var tam := ((caido.colision.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
	memorial.cuerpos = [caido]
	# Colocado antes de entrar en el árbol: si ya estaba formado, su _ready pone el túmulo, que nace ya en su sitio.
	memorial.transform = global_transform.affine_inverse() * Memorial.transform_sobre(caido,
			AABB(caido.colision.position - tam * 0.5, tam), _en_mundo(MapaDescenso.EJERCITO_ANCLA))
	add_child(memorial)


## Un haz de luna pequeño sobre el caído, sin sombra (como los de Atmosfera).
func _poner_haz() -> void:
	var haz := SpotLight3D.new()
	haz.name = "HazCaido"
	haz.light_color = Atmosfera.COLOR_HAZ
	haz.light_energy = 3.0
	haz.light_volumetric_fog_energy = 4.0
	haz.spot_range = Atmosfera.ALTURA_HAZ + 4.0
	haz.spot_attenuation = 0.0
	haz.spot_angle = rad_to_deg(atan(RADIO_HAZ / Atmosfera.ALTURA_HAZ))
	haz.spot_angle_attenuation = 0.5
	haz.shadow_enabled = false
	haz.position = _sitio(MapaDescenso.CAIDO_OCRE, Atmosfera.ALTURA_HAZ)
	haz.rotation.x = -PI / 2.0
	add_child(haz)


# --- Bucle -------------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if soldados.is_empty() or EstadoJuego.ejercito_vencido:
		_encuadrar(false)
		return
	if not _jugador:
		_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		if not _jugador:
			return
		for e in soldados:
			e.objetivo = _jugador  # se crean antes que él
	_t_estado += delta
	var local := to_local(_jugador.global_position)
	var p := Vector2(local.x, local.z)
	var vivo := _jugador.esta_vivo()
	var en_zona := vivo and MapaDescenso.zona_en(p) == ZONA
	_t_fuera = 0.0 if en_zona or not vivo else _t_fuera + delta
	var dist_min := INF
	var herido := false
	for i in soldados.size():
		var e := soldados[i]
		if e.vida < _vida[i]:
			herido = true
		_vida[i] = e.vida
		if e.esta_vivo():
			dist_min = minf(dist_min, e.vector_al_objetivo().length())
	var nuevo := FormacionMarcha.siguiente(estado, en_zona, p.y, _t_fuera, dist_min, herido,
			_t_estado >= T_GOLPE, estado == FormacionMarcha.Estado.REGRESO and _formados(),
			{"linea_z": MapaDescenso.EJERCITO_LINEA_Z, "dist_rompe": dist_rompe, "t_huida": t_huida})
	if nuevo != estado:
		_entrar(nuevo)
	match estado:
		FormacionMarcha.Estado.AVISO:
			if not _golpe_sonado and _t_estado >= T_IMPACTO:
				_golpe_sonado = true
				Sonidos.reproducir(&"bloqueo_espada", _en_mundo(centro), 2.0)
		FormacionMarcha.Estado.MARCHA:
			_marchar(p, delta)
		FormacionMarcha.Estado.SUELTOS:
			_rodear()
			_envolver(delta)
			_separar(delta)
		FormacionMarcha.Estado.REGRESO:
			_volver()
	_encuadrar(estado != FormacionMarcha.Estado.ESPERA and en_zona and vivos() >= 2)


func _entrar(nuevo: FormacionMarcha.Estado) -> void:
	var antes := estado
	estado = nuevo
	_t_estado = 0.0
	match nuevo:
		FormacionMarcha.Estado.AVISO:
			_golpe_sonado = false
			for e in soldados:
				if e.esta_vivo():
					e.brillar(OJOS_AVISO, 0.15)
					e.anim.poner(CLIP_GOLPE, 0.0, 0.08)
		FormacionMarcha.Estado.MARCHA:
			for e in soldados:
				if e.esta_vivo():
					e.anim.soltar(0.15)
					e.brillar(1.5, 0.3)
		FormacionMarcha.Estado.SUELTOS:
			_romper(antes)
		FormacionMarcha.Estado.REGRESO:
			_recompactar()
		FormacionMarcha.Estado.ESPERA:
			for e in soldados:
				if e.esta_vivo():
					e.brillar(OJOS_ESPERA, 0.5)


func _dir(r: float) -> Vector3:
	var f := FormacionMarcha.frente(r)
	return Vector3(f.x, 0.0, f.y)


func _puesto_de(i: int) -> Vector3:
	return _en_mundo(FormacionMarcha.en_mundo(centro, rumbo, _locales[_puesto[i]]))


## El bloque avanza hacia donde mira, girando despacio hacia el caballero; cada uno va a su puesto.
func _marchar(p: Vector2, delta: float) -> void:
	var antes: Array[Vector3] = []
	for i in soldados.size():
		antes.append(_puesto_de(i) if soldados[i].esta_vivo() else Vector3.ZERO)
	rumbo = FormacionMarcha.girar(rumbo, p - centro, deg_to_rad(vel_giro), delta)
	centro += FormacionMarcha.frente(rumbo) * vel_marcha * delta
	for i in soldados.size():
		var e := soldados[i]
		if not e.esta_vivo():
			continue
		# Lo que se mueve su puesto (avance y giro) y, además, lo que se haya quedado atrás.
		var sitio := _puesto_de(i)
		var paso := (sitio - antes[i]) / delta + (sitio - e.global_position) * 4.0
		e.paso_formacion = (paso * Vector3(1, 0, 1)).limit_length(VEL_PUESTO)
		e.mirada_formacion = _dir(rumbo)


func _romper(antes: FormacionMarcha.Estado) -> void:
	for i in soldados.size():
		var e := soldados[i]
		if not e.esta_vivo():
			continue
		e.en_formacion = false
		e.paso_formacion = Vector3.ZERO
		e.collision_mask = _mascara[i]
		if e.anim.accion == CLIP_GOLPE and antes == FormacionMarcha.Estado.AVISO:
			e.anim.soltar(0.1)
		e.brillar(1.0, 0.2)
		_dentro[i] = false
	_repartir()
	_rodear()


## Al romper: el eje y quién va en cada punta, según por dónde le queda a cada uno al caballero.
func _repartir() -> void:
	var j := _plano(_jugador)
	var suma := Vector2.ZERO
	for e in soldados:
		if e.esta_vivo():
			suma += _plano(e)
	var hacia := suma / maxi(vivos(), 1) - j
	_eje = atan2(hacia.x, hacia.y)
	var angulos: Array[float] = []
	var en_pie: Array[bool] = []
	for e in soldados:
		angulos.append(TacticaCerco.angulo(j, _plano(e), _eje))
		en_pie.append(e.esta_vivo())
	var radianes := PackedFloat32Array()
	for a in angulos_ala:
		radianes.append(deg_to_rad(a))
	var r := TacticaCerco.papeles(angulos, en_pie, radianes, por_ala)
	_papel = r["papel"]
	_destino = r["destino"]


func _plano(n: Node3D) -> Vector2:
	return Vector2(n.global_position.x, n.global_position.z)


## Del caballero al centro de los que quedan en el medio (si no queda ninguno, el eje no cambia).
func _rumbo_al_centro(j: Vector2) -> float:
	var suma := Vector2.ZERO
	var n := 0
	for i in soldados.size():
		if soldados[i].esta_vivo() and _papel[i] == 0:
			suma += _plano(soldados[i])
			n += 1
	if n == 0:
		return _eje
	var d := suma / n - j
	return atan2(d.x, d.y) if d.length() > 0.1 else _eje


## Cada fotograma, sueltos: a cada uno su punto alrededor del caballero.
func _envolver(delta: float) -> void:
	var j := _plano(_jugador)
	_eje = rotate_toward(_eje, _rumbo_al_centro(j), deg_to_rad(giro_eje) * delta)
	for i in soldados.size():
		var e := soldados[i]
		if not e.esta_vivo():
			continue
		var p := TacticaCerco.punto(j, _eje, _papel[i], TacticaCerco.angulo(j, _plano(e), _eje), _destino[i], radio_viaje,
				e.dist_acecho)
		e.punto_cerco = Vector3(p.x, e.global_position.y, p.y)


func _soltar_cerco() -> void:
	for e in soldados:
		e.punto_cerco = Vector3.INF


## Los anillos del centro: cuatro acechan cerca y el resto espera más atrás (el hueco del que cae lo ocupa el más
## cercano). Las puntas se cierran a «radio_cierre».
func _rodear() -> void:
	var distancias: Array[float] = []
	var en_pie: Array[bool] = []
	for e in soldados:
		distancias.append(e.vector_al_objetivo().length())
		en_pie.append(e.esta_vivo())
	for i in soldados.size():
		if _papel[i] != 0:
			en_pie[i] = false
	_dentro = FormacionMarcha.interiores(distancias, en_pie, _dentro, plazas_dentro)
	for i in soldados.size():
		soldados[i].dist_acecho = radio_cierre if _papel[i] != 0 else (anillo_dentro if _dentro[i] else anillo_fuera)


## Acechando todos al mismo sitio, las cápsulas solas dejan que se metan unos en otros.
func _separar(delta: float) -> void:
	for i in soldados.size():
		var a := soldados[i]
		if not a.esta_vivo():
			continue
		for j in range(i + 1, soldados.size()):
			var b := soldados[j]
			if not b.esta_vivo():
				continue
			var d := (b.global_position - a.global_position) * Vector3(1, 0, 1)
			var falta := hueco_minimo - d.length()
			if falta <= 0.0:
				continue
			var paso := (d.normalized() if d.length() > 0.01 else Vector3.RIGHT) * falta * minf(1.0, 8.0 * delta) * 0.5
			a.move_and_collide(-paso)
			b.move_and_collide(paso)


## Huida: el bloque se rehace en su sitio con los que quedan; cada uno al puesto que tiene más cerca.
func _recompactar() -> void:
	_soltar_cerco()
	centro = MapaDescenso.EJERCITO_CENTRO
	rumbo = MapaDescenso.EJERCITO_RUMBO
	_locales = FormacionMarcha.puestos(vivos(), separacion, fondo, desfase)
	var libres: Array[int] = []
	for k in _locales.size():
		libres.append(k)
	for i in soldados.size():
		var e := soldados[i]
		_puesto[i] = -1
		if not e.esta_vivo():
			continue
		var mejor := 0
		for k in libres.size():
			var sitio := _en_mundo(FormacionMarcha.en_mundo(centro, rumbo, _locales[libres[k]]))
			var otro := _en_mundo(FormacionMarcha.en_mundo(centro, rumbo, _locales[libres[mejor]]))
			if e.global_position.distance_to(sitio) < e.global_position.distance_to(otro):
				mejor = k
		_puesto[i] = libres[mejor]
		libres.remove_at(mejor)
		e.en_formacion = true
		e.collision_mask = Capas.ESCENARIO  # al volver no se estorban entre ellos


func _volver() -> void:
	for i in soldados.size():
		var e := soldados[i]
		if not e.esta_vivo() or _puesto[i] < 0:
			continue
		var hacia := (_puesto_de(i) - e.global_position) * Vector3(1, 0, 1)
		e.paso_formacion = hacia.limit_length(vel_marcha) if hacia.length() > 0.05 else Vector3.ZERO
		e.mirada_formacion = hacia if hacia.length() > 0.4 else _dir(rumbo)


func _formados() -> bool:
	for i in soldados.size():
		var e := soldados[i]
		if e.esta_vivo() and (_puesto[i] < 0 or ((_puesto_de(i) - e.global_position) * Vector3(1, 0, 1)).length() > EN_PUESTO):
			return false
	for i in soldados.size():
		if soldados[i].esta_vivo():
			soldados[i].paso_formacion = Vector3.ZERO
			soldados[i].mirada_formacion = _dir(rumbo)
			soldados[i].collision_mask = _mascara[i]
	return true


func _formar_de_nuevo(todos: bool) -> void:
	_soltar_cerco()
	estado = FormacionMarcha.Estado.ESPERA
	_t_estado = 0.0
	_t_fuera = 0.0
	centro = MapaDescenso.EJERCITO_CENTRO
	rumbo = MapaDescenso.EJERCITO_RUMBO
	_locales = FormacionMarcha.puestos(cuantos, separacion, fondo, desfase)
	for i in soldados.size():
		var e := soldados[i]
		_puesto[i] = i
		_dentro[i] = false
		_vida[i] = e.vida
		e.collision_mask = _mascara[i]
		e.en_formacion = todos
		e.paso_formacion = Vector3.ZERO
		e.mirada_formacion = _dir(rumbo)
		e.orientar(_dir(rumbo))
		e.brillar(OJOS_ESPERA, 0.01)
	_encuadrar(false)


func _al_caer_uno() -> void:
	if vivos() == 0:
		EstadoJuego.ejercito_vencido = true


func _encuadrar(abrir: bool) -> void:
	if abrir == abierto or not _jugador or not _jugador.camara:
		return
	abierto = abrir
	_jugador.camara.forzar_lejos(ZONA, abrir)
	_jugador.camara.ajustar_zoom(zoom if abrir else 1.0, 0.8)
