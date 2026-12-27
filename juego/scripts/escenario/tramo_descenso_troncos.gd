class_name TramoDescensoTroncos
extends Node3D
## El campo de los troncos (tutorial 05 ⑥ y ⑦, tarea troncos-rodantes). Hijo de TramoDescenso, en sus coordenadas.
##   - L1 y L2 (leñeros, sin escudo) esperan en el terraplén y sueltan troncos, cada uno por su calle (z = 125 y
##     z = 120) y cada «intervalo» s, a contratiempo. El primer tronco te busca: lo tira el de la calle en la que estás o
##     a la que vas (ReglasTronco.elegir_calle).
##     Sacan la espada si el caballero pisa el terraplén (los dos) o si les hieren (cada uno), y no tiran más.
##   - A1–A4 (arqueros) disparan por turnos (DirectorDisparos).
##   - E1–E4 (con escudo) patrullan en fila el carril de tu tronco, delante de la salida (PatrullaCarril).
##   - El tronco del caballero, con su cuña (CunaTronco): a los de la franja los mata. Al soltarlo, la cámara se va a medio
##     camino del más lejano para que se vea el atropello, y vuelve sola (antes si hieren al caballero).
## Muerte y descanso: reiniciar_mundo() lo devuelve todo a su estado inicial.

const ESQUELETO := "res://escenas/esqueleto.tscn"
const ESQUELETO_SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"
const ARQUERO := "res://escenas/arquero.tscn"
const ZONA := &"t5_troncos"
const CLIP_EMPUJAR := &"empujar"
const F_SOLTAR_TRONCO := 14  ## fotograma del clip en que el tronco echa a rodar
const F_FIN_EMPUJE := 23

@export var intervalo := 1.7  ## s entre tronco y tronco de cada leñero
@export var primer_turno := 0.15  ## s desde que empieza hasta el primer gesto
@export var espera_primero := 1.5  ## s que se aguarda como mucho el primero a que coincida con el caballero
@export var t_gesto := 0.8  ## s de aviso: el tronco a la vista, ojos encendidos y el gesto de empujar
@export var radio_calle := 2.0  ## m de una calle a los que se cuenta que el caballero está en ella
@export var anticipacion_max := 4.0  ## s que se adelanta como mucho al apuntar (el tronco tarda ≈ 2,7 s en llegar)
@export var intervalo_flechas := 1.25  ## s entre flechas con los cuatro arqueros vivos
## s entre flechas con 1, 2, 3 y 4 vivos: cada uno mantiene su ritmo (con uno solo, el de antes con dos).
@export var flechas_por_vivos := PackedFloat32Array([2.5, 2.5, 1.7, 1.25])
@export var vista_lenero := 10.0  ## m, una vez saca la espada
@export_group("Atropello")
@export var peso_atropello := 0.5  ## del caballero (0) al más lejano de la franja (1): a medias se ven todos
@export var apertura_atropello := 1.3  ## cuánto se abre además el encuadre: a medias solo, quedan pegados a los bordes
@export var t_camara := 0.6  ## s de ida y de vuelta del encuadre
@export var t_camara_herido := 0.3  ## s de vuelta si hieren al caballero
@export var pausa_atropello := 0.8  ## s que se queda el encuadre después de que pase el tronco
@export_group("")

var jugador: Jugador
var l1: Esqueleto
var l2: Esqueleto
var a1: Arquero
var a2: Arquero
var arqueros: Array[Arquero] = []
var escudos: Array[Esqueleto] = []  ## los de la franja, de oeste a este
var fila := PatrullaCarril.Fila.new()  ## la de la franja
var armas: Array[ArmasDejadas] = []  ## las espadas de L1 y L2: en el suelo mientras empujan
var director: DirectorDisparos
var cuna: CunaTronco
var iniciado := false
var apagado := false
var armados: Array[bool] = [false, false]  ## L1 y L2 ya han sacado la espada
var turnos: Array[int] = []  ## la calle (0 = L1, 1 = L2) de cada tronco soltado; la lee el piloto
var preparados: Array[TroncoRodante] = [null, null]  ## el que está empujando cada leñero

var _t: Array[float] = [0.0, 0.0]  ## el reloj de cada leñero
var _t_gesto: Array[float] = [0.0, 0.0]
var _en_marcha := false  ## ya ha salido el primer turno: cada uno va a su ritmo
var _enfocando := false  ## el encuadre del atropello es nuestro (nunca se corta el de una cinemática)
var _mi_tronco: TroncoRodante  ## el que soltó el caballero, mientras se le mira
var _x_atropello := 0.0  ## dónde estaba el más lejano de la franja al soltarlo
var _t_pasado := -1.0  ## s desde que el tronco pasó por ahí (o se rompió); < 0, aún no
var _vida_antes := 0  ## la del caballero en el fotograma anterior


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	l1 = _crear(ESQUELETO_SIN_ESCUDO, "L1", MapaDescenso.LENEROS[0]) as Esqueleto
	l2 = _crear(ESQUELETO_SIN_ESCUDO, "L2", MapaDescenso.LENEROS[1]) as Esqueleto
	for i in MapaDescenso.ARQUEROS_TRONCOS.size():
		arqueros.append(_crear(ARQUERO, "A%d" % (i + 1), MapaDescenso.ARQUEROS_TRONCOS[i]) as Arquero)
	a1 = arqueros[0]
	a2 = arqueros[1]
	for i in MapaDescenso.FRANJA_HUECOS.size():
		escudos.append(_crear_caballero(i))
	for l: Esqueleto in [l1, l2]:
		l.vista = 0.0  # no persigue: empuja troncos
		var a := ArmasDejadas.new()
		l.add_child(a)
		armas.append(a)
	director = DirectorDisparos.new()
	director.name = "Director"
	director.intervalo = intervalo_flechas
	director.intervalos_por_vivos = flechas_por_vivos
	add_child(director)
	for a: Arquero in arqueros:
		director.registrar(a)
	director.no_tapan.assign(escudos)  # las flechas los atraviesan: que no le hagan perder el turno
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
	var todos: Array[Enemigo] = [l1, l2]
	todos.append_array(arqueros)
	todos.append_array(escudos)
	return todos


## Donde empieza cada uno de la franja.
func puesto_de_franja(i: int) -> Vector2:
	return Vector2(MapaDescenso.FRANJA_CENTRO + MapaDescenso.FRANJA_HUECOS[i], MapaDescenso.TRONCO_CABALLERO.y)


func _crear_caballero(i: int) -> Esqueleto:
	var s := _crear(ESQUELETO, "E%d" % (i + 1), puesto_de_franja(i)) as Esqueleto
	var c := PatrullaCarril.new()
	c.name = "Patrulla"
	c.fila = fila
	c.hueco = MapaDescenso.FRANJA_HUECOS[i]
	var origen := to_global(Vector3.ZERO)
	c.centro = origen.x + MapaDescenso.FRANJA_CENTRO
	c.z = origen.z + MapaDescenso.TRONCO_CABALLERO.y
	c.x_min = origen.x + MapaDescenso.FRANJA_X.x
	c.x_max = origen.x + MapaDescenso.FRANJA_X.y
	s.add_child(c)
	s.carril = c
	s.mirada = -PI * 0.5  # la fila sale hacia el oeste
	s.modelo.rotation.y = s.mirada
	return s


## Los de la franja en pie y donde les alcanza tu tronco.
func en_la_franja() -> Array[Esqueleto]:
	var medio := TroncoRodante.new()
	var alcance := medio.largo * 0.5 + ReglasTronco.RADIO_PERSONAJE
	medio.free()
	return escudos.filter(func(e: Esqueleto) -> bool:
		return e.estado != Enemigo.Estado.MUERTO and absf(e.position.z - MapaDescenso.TRONCO_CABALLERO.y) <= alcance)


## Un tronco quieto en el arranque de su calle, que sale por ella hacia el este.
func _tronco(desde: Vector2) -> TroncoRodante:
	var t := TroncoRodante.new()
	t.desde = desde
	t.hasta = Vector2(MapaDescenso.FIN_CALLE, desde.y)
	t.suelo = MapaDescenso.altura
	t.rocas = MapaDescenso.ROCAS
	add_child(t)
	return t


## El tronco de la cuña, que mata a los de la franja. Si va a arrollar a alguno, la cámara se va a medio camino del más
## lejano.
func _soltar_el_mio() -> void:
	var t := _tronco(cuna.desde)
	t.dano_esqueleto = escudos[0].vida_maxima
	var caen := en_la_franja()
	t.rodar()
	if not jugador or not jugador.camara or caen.is_empty():
		return
	var lejos := caen[0]
	for e: Esqueleto in caen:
		if e.position.x > lejos.position.x:
			lejos = e
	_enfocando = true
	_mi_tronco = t
	_x_atropello = lejos.position.x
	_t_pasado = -1.0
	_vida_antes = jugador.vida
	jugador.camara.enfocar(lejos.global_position, t_camara, peso_atropello)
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
	fila.t += delta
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
		_t[0] = intervalo - primer_turno
	_vigilar_leneros(p)
	_vigilar_manos()
	_vigilar_franja()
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
	for i in 2:
		if preparados[i]:
			_t_gesto[i] += delta
			if not corriendo or not _puede_empujar(i):
				preparados[i].queue_free()
				preparados[i] = null
			elif _t_gesto[i] >= t_gesto:
				preparados[i].rodar()
				preparados[i] = null
				turnos.append(i)
	if not corriendo:
		return
	if not _en_marcha:
		_primer_turno(delta, p)
		return
	for i in 2:
		_t[i] += delta
		if _t[i] >= intervalo and not preparados[i]:
			_t[i] = 0.0
			if _puede_empujar(i):
				_gesto(i, Vector2(MapaDescenso.X_CALLES, MapaDescenso.LENEROS[i].y))


## El primero apunta: aguarda a que, a su paso, el caballero vaya a coincidir con él, y lo tira el de su calle. El otro
## arranca a contratiempo, medio intervalo después.
func _primer_turno(delta: float, p: Vector3) -> void:
	_t[0] += delta
	if _t[0] < intervalo:
		return
	var calles := PackedFloat32Array([MapaDescenso.LENEROS[0].y, MapaDescenso.LENEROS[1].y])
	if _t[0] < intervalo + espera_primero and ReglasTronco.conviene_esperar(p.z, jugador.velocity.z, calles,
			t_gesto + (p.x - MapaDescenso.X_CALLES) / 5.0):
		return
	var i := maxi(ReglasTronco.elegir_calle(Vector2(p.x, p.z), jugador.velocity.z, calles, MapaDescenso.X_CALLES, 5.0,
			t_gesto, radio_calle, anticipacion_max), 0)
	_en_marcha = true
	_t[i] = 0.0
	_t[1 - i] = intervalo * 0.5
	if _puede_empujar(i):
		_gesto(i, Vector2(MapaDescenso.X_CALLES, calles[i]))


## El leñero deja la espada, enciende los ojos y empuja: el clip suelta el tronco a los «t_gesto» s.
func _gesto(i: int, desde: Vector2) -> void:
	var l: Esqueleto = l1 if i == 0 else l2
	preparados[i] = _tronco(desde)
	_t_gesto[i] = 0.0
	l.orientar(Vector3.RIGHT)
	armas[i].dejar()
	l.anim.poner(CLIP_EMPUJAR, 0.0, 0.08)
	l.anim.ritmo_accion = F_SOLTAR_TRONCO / Personaje.FPS / t_gesto
	l.brillar(l.brillo_aviso, 0.2)
	Sonidos.reproducir(&"tronco_astillas", preparados[i].global_position, -8.0)
	await l.esperar(t_gesto)
	if l.anim.accion == CLIP_EMPUJAR:
		l.anim.ritmo_accion = 1.0


## Si uno de la franja ve al caballero, van todos; lo dejan cuando ninguno lo tiene ya cerca.
func _vigilar_franja() -> void:
	var cerca := INF
	for e: Esqueleto in escudos:
		cerca = minf(cerca, e.distancia_vista())
	var c := escudos[0].carril
	fila.alerta = PatrullaCarril.pelea(fila.alerta, cerca, c.radio_entrar, c.radio_salir)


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
	preparados.fill(null)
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
	fila.t = 0.0
	fila.alerta = false
	for i in 2:
		armados[i] = false
		armas[i].tomar()
	l1.vista = 0.0
	l2.vista = 0.0
	cuna.reponer()
	iniciado = false
	turnos.clear()
	_en_marcha = false
	_t.fill(0.0)
