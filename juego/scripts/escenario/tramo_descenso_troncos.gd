class_name TramoDescensoTroncos
extends Node3D
## El campo de los troncos (tutorial 05 ⑥ y ⑦, tarea troncos-rodantes). Hijo de TramoDescenso, en sus coordenadas.
##   - L1 y L2 (leñeros, sin escudo) esperan en el terraplén y sueltan troncos por las calles z = 125 y z = 120, uno cada
##     «intervalo» s: por la calle en la que está o va el caballero y, si no, alternando (ReglasTronco.elegir_calle).
##     Sacan la espada si el caballero pisa el terraplén (los dos) o si les hieren (cada uno), y no tiran más.
##   - A1 y A2 (arqueros) disparan por turnos (DirectorDisparos); E (con escudo) cierra la salida.
##   - El tronco del caballero, con su cuña (CunaTronco). Al soltarlo, la cámara se va a medio camino del del escudo
##     para que se vea el atropello, y vuelve sola (antes si hieren al caballero).
## Muerte y descanso: reiniciar_mundo() lo devuelve todo a su estado inicial.

const ESQUELETO := "res://escenas/esqueleto.tscn"
const ESQUELETO_SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"
const ARQUERO := "res://escenas/arquero.tscn"
const ZONA := &"t5_troncos"
const CLIP_EMPUJAR := &"empujar"
const F_SOLTAR_TRONCO := 14  ## fotograma del clip en que el tronco echa a rodar
const F_FIN_EMPUJE := 23

@export var intervalo := 2.5  ## s entre tronco y tronco de los leñeros
@export var primer_turno := 0.15  ## s desde que empieza hasta el primer gesto
@export var espera_primero := 1.5  ## s que se aguarda como mucho el primero a que coincida con el caballero
@export var t_gesto := 0.8  ## s de aviso: el tronco a la vista, ojos encendidos y el gesto de empujar
@export var radio_calle := 2.0  ## m de una calle a los que se cuenta que el caballero está en ella
@export var anticipacion_max := 4.0  ## s que se adelanta como mucho al apuntar (el tronco tarda ≈ 2,7 s en llegar)
@export var intervalo_flechas := 2.5
@export var vista_lenero := 10.0  ## m, una vez saca la espada
@export_group("Atropello")
@export var peso_atropello := 0.5  ## del caballero (0) al del escudo (1): a medias se ven los dos
@export var apertura_atropello := 1.15  ## cuánto se abre además el encuadre: a medias solo, quedan pegados a los bordes
@export var t_camara := 0.6  ## s de ida y de vuelta del encuadre
@export var t_camara_herido := 0.3  ## s de vuelta si hieren al caballero
@export var pausa_atropello := 0.8  ## s que se queda el encuadre después de que pase el tronco
@export_group("")

var jugador: Jugador
var l1: Esqueleto
var l2: Esqueleto
var a1: Arquero
var a2: Arquero
var escudo: Esqueleto
var armas: Array[ArmasDejadas] = []  ## las espadas de L1 y L2: en el suelo mientras empujan
var director: DirectorDisparos
var cuna: CunaTronco
var iniciado := false
var apagado := false
var armados: Array[bool] = [false, false]  ## L1 y L2 ya han sacado la espada
var turnos: Array[int] = []  ## la calle (0 = L1, 1 = L2) de cada tronco soltado; la lee el piloto
var preparado: TroncoRodante  ## el que se está empujando

var _t := 0.0
var _t_gesto := 0.0
var _calle := 1  ## la última (así el primero de la alternancia es L1)
var _enfocando := false  ## el encuadre del atropello es nuestro (nunca se corta el de una cinemática)
var _mi_tronco: TroncoRodante  ## el que soltó el caballero, mientras se le mira
var _x_atropello := 0.0  ## dónde estaba el del escudo al soltarlo
var _t_pasado := -1.0  ## s desde que el tronco pasó por ahí (o se rompió); < 0, aún no
var _vida_antes := 0  ## la del caballero en el fotograma anterior


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	l1 = _crear(ESQUELETO_SIN_ESCUDO, "L1", MapaDescenso.LENEROS[0]) as Esqueleto
	l2 = _crear(ESQUELETO_SIN_ESCUDO, "L2", MapaDescenso.LENEROS[1]) as Esqueleto
	a1 = _crear(ARQUERO, "A1", MapaDescenso.ARQUEROS_TRONCOS[0]) as Arquero
	a2 = _crear(ARQUERO, "A2", MapaDescenso.ARQUEROS_TRONCOS[1]) as Arquero
	escudo = _crear(ESQUELETO, "E", MapaDescenso.ESCUDO_TRONCOS) as Esqueleto
	for l: Esqueleto in [l1, l2]:
		l.vista = 0.0  # no persigue: empuja troncos
		var a := ArmasDejadas.new()
		l.add_child(a)
		armas.append(a)
	escudo.vista = 8.0
	escudo.correa = 6.0
	director = DirectorDisparos.new()
	director.name = "Director"
	director.intervalo = intervalo_flechas
	add_child(director)
	for a: Arquero in [a1, a2]:
		director.registrar(a)
	cuna = CunaTronco.new()
	cuna.name = "Cuna"
	cuna.desde = MapaDescenso.TRONCO_CABALLERO
	cuna.hasta = Vector2(MapaDescenso.FIN_CALLE, MapaDescenso.TRONCO_CABALLERO.y)
	cuna.suelo = MapaDescenso.altura
	cuna.soltado.connect(_soltar_el_mio)
	add_child(cuna)


func _crear(escena: String, nombre: String, puesto: Vector2) -> Enemigo:
	var e := (load(escena) as PackedScene).instantiate() as Enemigo
	e.name = nombre
	e.position = Vector3(puesto.x, MapaDescenso.altura(puesto), puesto.y)
	e.rotation.y = PI * 0.5  # mirando al campo (+X)
	e.sigilo = false
	e.rearmarse = false
	e.reinicio_memorial = false  # lo reinicia este encuentro
	e.suelta_esperanza = true
	if e is Arquero:
		(e as Arquero).usar_mitad = false
	if e is Esqueleto:
		var s := e as Esqueleto
		s.ancla_correa = to_global(e.position)
		s.recupera_vida = false
	add_child(e)
	return e


func enemigos() -> Array[Enemigo]:
	return [l1, l2, a1, a2, escudo]


## Un tronco quieto en el arranque de su calle, que sale por ella hacia el este.
func _tronco(desde: Vector2) -> TroncoRodante:
	var t := TroncoRodante.new()
	t.desde = desde
	t.hasta = Vector2(MapaDescenso.FIN_CALLE, desde.y)
	t.suelo = MapaDescenso.altura
	t.rocas = MapaDescenso.ROCAS
	add_child(t)
	return t


## El tronco de la cuña. Si va a arrollar al del escudo (vivo y en su calle), la cámara se va a medio camino.
func _soltar_el_mio() -> void:
	var t := _tronco(cuna.desde)
	t.rodar()
	if not jugador or not jugador.camara or escudo.estado == Enemigo.Estado.MUERTO \
			or absf(escudo.position.z - cuna.desde.y) > t.largo * 0.5 + ReglasTronco.RADIO_PERSONAJE:
		return
	_enfocando = true
	_mi_tronco = t
	_x_atropello = escudo.position.x
	_t_pasado = -1.0
	_vida_antes = jugador.vida
	jugador.camara.enfocar(escudo.global_position, t_camara, peso_atropello)
	jugador.camara.ajustar_zoom(apertura_atropello, t_camara)


func _vigilar_atropello(delta: float) -> void:
	if not _enfocando:
		return
	if not jugador.esta_vivo() or jugador.vida < _vida_antes:
		_soltar_camara(t_camara_herido)
		return
	_vida_antes = jugador.vida
	if _t_pasado >= 0.0:
		_t_pasado += delta
		if _t_pasado >= pausa_atropello:
			_soltar_camara(t_camara)
	elif not is_instance_valid(_mi_tronco) or _mi_tronco.is_queued_for_deletion() or _mi_tronco.position.x > _x_atropello:
		_t_pasado = 0.0


func _soltar_camara(duracion: float) -> void:
	if not _enfocando:
		return
	_enfocando = false
	_mi_tronco = null
	jugador.camara.volver_al_jugador(duracion)
	jugador.camara.ajustar_zoom(1.0, maxf(duracion, 0.01))


## Para los guiones que cruzan este tramo probando otra cosa: sin nadie ni nada que ruede.
func apagar() -> void:
	if apagado:
		return
	apagado = true
	_soltar_camara(0.0)
	director.pausar()
	_quitar_troncos()
	for e: Enemigo in enemigos():
		e.queue_free()
	cuna.queue_free()
	if jugador and jugador.camara:
		jugador.camara.forzar_lejos(ZONA, false)


func _physics_process(delta: float) -> void:
	if apagado:
		return
	if not jugador:
		jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
		if not jugador:
			return
		for e: Enemigo in enemigos():
			e.objetivo = jugador
	var p := to_local(jugador.global_position)
	var en_zona := jugador.esta_vivo() and _en_el_campo(Vector2(p.x, p.z))
	if not iniciado and en_zona and p.x < MapaDescenso.TRONCOS_X_INICIO:
		iniciado = true
		_t = intervalo - primer_turno
	_vigilar_leneros(p)
	_vigilar_manos()
	_vigilar_atropello(delta)
	var corriendo := iniciado and en_zona
	if corriendo and not director.activo and director.vivos() > 0:
		director.activar(DirectorDisparos.Modo.TURNOS, intervalo_flechas - 1.0)
	elif not corriendo and director.activo:
		director.pausar()
	_empujar(delta, p, corriendo)
	if jugador.camara:
		jugador.camara.forzar_lejos(ZONA, corriendo and enemigos().any(
				func(e: Enemigo) -> bool: return e.estado != Enemigo.Estado.MUERTO))


## ¿Pisa el campo, el pie de las rocas o el terraplén? (No vale zona_en(): la barranquera se solapa con el campo y gana,
## y los troncos tienen que empezar al entrar por z = 130.)
static func _en_el_campo(p: Vector2) -> bool:
	return MapaDescenso.FORMAS.any(func(f: Array) -> bool:
		return f[0] in MapaDescenso.ZONAS[ZONA] and Geometria.distancia_forma(f, p) >= 0.0)


func _vigilar_leneros(p: Vector3) -> void:
	var arriba := jugador.esta_vivo() and p.y > MapaDescenso.ALTURA_TERRAPLEN - 0.2 \
			and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), MapaDescenso.TERRAPLEN) and jugador.is_on_floor()
	var leneros: Array[Esqueleto] = [l1, l2]
	for i in 2:
		if not armados[i] and (arriba or leneros[i].vida < leneros[i].vida_maxima):
			armados[i] = true
			leneros[i].vista = vista_lenero


func _puede_empujar(i: int) -> bool:
	var l: Esqueleto = l1 if i == 0 else l2
	return not armados[i] and l.estado == Enemigo.Estado.REPOSO


func _empujar(delta: float, p: Vector3, corriendo: bool) -> void:
	if preparado:
		_t_gesto += delta
		if not corriendo or not _puede_empujar(_calle):
			preparado.queue_free()
			preparado = null
		elif _t_gesto >= t_gesto:
			preparado.rodar()
			preparado = null
			turnos.append(_calle)
	if not corriendo:
		return
	_t += delta
	if _t < intervalo or preparado:
		return
	var calles := PackedFloat32Array([MapaDescenso.LENEROS[0].y, MapaDescenso.LENEROS[1].y])
	# El primero apunta: aguarda a que, a su paso, el caballero vaya a coincidir con él.
	if turnos.is_empty() and _t < intervalo + espera_primero and ReglasTronco.conviene_esperar(p.z, jugador.velocity.z,
			calles, t_gesto + (p.x - MapaDescenso.X_CALLES) / 5.0):
		return
	_t = 0.0
	var elegida := ReglasTronco.elegir_calle(Vector2(p.x, p.z), jugador.velocity.z, calles, MapaDescenso.X_CALLES, 5.0,
			t_gesto, radio_calle, anticipacion_max)
	_calle = elegida if elegida >= 0 else 1 - _calle
	if _puede_empujar(_calle):
		_gesto(l1 if _calle == 0 else l2, Vector2(MapaDescenso.X_CALLES, calles[_calle]))


## El leñero deja la espada, enciende los ojos y empuja: el clip suelta el tronco a los «t_gesto» s.
func _gesto(l: Esqueleto, desde: Vector2) -> void:
	preparado = _tronco(desde)
	_t_gesto = 0.0
	l.orientar(Vector3.RIGHT)
	armas[_calle].dejar()
	l.anim.poner(CLIP_EMPUJAR, 0.0, 0.08)
	l.anim.ritmo_accion = F_SOLTAR_TRONCO / Personaje.FPS / t_gesto
	l.brillar(l.brillo_aviso, 0.2)
	Sonidos.reproducir(&"tronco_astillas", preparado.global_position, -8.0)
	await l.esperar(t_gesto)
	if l.anim.accion == CLIP_EMPUJAR:
		l.anim.ritmo_accion = 1.0


## Recupera la espada al acabar de empujar, al armarse, o si el gesto se corta (le hieren o cae).
func _vigilar_manos() -> void:
	for i in 2:
		var l: Esqueleto = l1 if i == 0 else l2
		if not armas[i].dejadas:
			continue
		if l.anim.accion == CLIP_EMPUJAR and not armados[i] and l.anim.fotograma() < F_FIN_EMPUJE:
			continue
		armas[i].tomar()
		l.brillar(1.0, 0.3)
		if l.anim.accion == CLIP_EMPUJAR:
			l.anim.soltar(0.2)

func _quitar_troncos() -> void:
	preparado = null
	for n: Node in get_children():
		if n is TroncoRodante:
			n.queue_free()


## Contrato «reiniciables» (ReinicioMundo).
func reiniciar_mundo() -> void:
	if apagado:
		return
	_soltar_camara(0.0)
	director.pausar()
	_quitar_troncos()
	for e: Enemigo in enemigos():
		if not ReinicioMundo.zona_protegida(get_tree(), e.zona):
			e.revivir()
			e.orientar(Vector3.RIGHT)
	for i in 2:
		armados[i] = false
		armas[i].tomar()
	l1.vista = 0.0
	l2.vista = 0.0
	cuna.reponer()
	iniciado = false
	turnos.clear()
	_calle = 1
	_t = 0.0
