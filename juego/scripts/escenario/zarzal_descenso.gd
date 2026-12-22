class_name ZarzalDescenso
extends Node3D
## El zarzal del tramo 5 (tarea t5-zarzal, tutorial 05 ⑪), montado desde MapaDescenso en coordenadas del tramo: las
## tres zarzas, los tablones sobre el hoyo y lo que hay dentro (vasijas y una llamita, una por partida). Con las tablas
## enteras, lo de abajo está inactivo: las vasijas no se rompen y de la llamita solo se ve su luz.
## Bajo las zarzas que no cierran el paso duerme un esqueleto: se alza si el caballero se acerca; si su zarza arde antes de
## que esté de pie, asoma, se desmorona y queda un montoncito. Los dormidos los reinicia este nodo (ReinicioMundo).

const ID_LLAMITA := &"LlamitaHoyo"
const T_ACTIVAR := 0.6  ## s tras romperse: el mandoble que las rompe no rompe también las vasijas
const ESQUELETO := "res://escenas/esqueleto_sin_escudo.tscn"
const MIRA := Vector2(61, 44)  ## hacia el camino, que es por donde se llega

var zarzas: Array[Zarza] = []
var tablones: TablonesPodridos
var vasijas: Array[Destructible] = []
var dormidos: Array[Esqueleto] = []
var distancia_alzar := 3.0  ## m en planta
var llamita: LlamaEsperanza  ## solo con el hoyo abierto y sin recoger
var _reclamo: Node3D  ## la luz que se ve entre las rendijas
var _montones: Array[MontonHuesos] = []


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	for d: Array in MapaDescenso.ZARZAS:
		var z := Zarza.new()
		z.name = "Zarza%d" % (zarzas.size() + 1)
		z.radio = d[1]
		z.cierra_paso = d[2]
		var p: Vector2 = d[0]
		z.position = Vector3(p.x, MapaDescenso.ALTURA_ZARZAL, p.y)
		if z.cierra_paso:  # la pared, cruzada al paso
			var rumbo := MapaDescenso.PASO_ZARZAS[1] - MapaDescenso.PASO_ZARZAS[0]
			z.rotation.y = -rumbo.angle() + PI * 0.5
		add_child(z)
		zarzas.append(z)
		if z.cierra_paso:  # la del rincón: con el refugiado a salvo, no vuelve
			z.no_vuelve = func() -> bool: return EstadoJuego.refugiado_descenso
			z.reiniciar_mundo()
		if not z.cierra_paso:
			_crear_dormido(z)
	var reposo := ReposoLejanos.new()
	reposo.name = "ReposoLejanos"
	reposo.enemigos.assign(dormidos)
	add_child(reposo)
	_buscar.call_deferred()  # el tramo se construye antes que el caballero
	var hoyo := MapaDescenso.HOYO
	tablones = TablonesPodridos.new()
	tablones.name = "Tablones"
	tablones.tam = hoyo.size
	tablones.hueco = MapaDescenso.HOYO_HUECO - hoyo.get_center()
	tablones.position = Vector3(hoyo.get_center().x, MapaDescenso.ALTURA_ZARZAL, hoyo.get_center().y)
	tablones.roto_ahora.connect(_al_romperse)
	add_child(tablones)
	for d: Array in MapaDescenso.VASIJAS_HOYO:
		var v := Destructible.new()
		v.name = "VasijaHoyo%d" % (vasijas.size() + 1)
		v.tipo = Destructible.Tipo.VASIJA
		v.oro = d[1]
		var p: Vector2 = d[0]
		v.position = Vector3(p.x, MapaDescenso.ALTURA_HOYO, p.y)
		add_child(v)
		vasijas.append(v)
	if tablones.roto:
		_activar()
		return
	for v in vasijas:
		v.collision_layer = 0
		v.remove_from_group(&"destructibles")
	if not _recogida():
		_reclamo = LlamaEsperanza.crear_llama(1.6, 3.2)
		_reclamo.name = "Reclamo"
		_reclamo.position = _sitio_llamita() + Vector3.UP * 0.8
		add_child(_reclamo)


func reiniciar_mundo() -> void:
	for e in dormidos:
		e.volver_a_dormir()
	for m in _montones:
		m.queue_free()
	_montones.clear()


func _physics_process(_delta: float) -> void:
	for e in dormidos:
		if e.esta_dormido() and not e.esta_alzandose() and e.objetivo \
				and ((e.objetivo.global_position - e.global_position) * Vector3(1, 0, 1)).length() < distancia_alzar:
			e.alzarse()


func _buscar() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	for e in dormidos:
		e.objetivo = j


func _crear_dormido(zarza: Zarza) -> void:
	var e := (load(ESQUELETO) as PackedScene).instantiate() as Esqueleto
	e.name = "DormidoZarza%d" % (dormidos.size() + 1)
	e.position = zarza.position
	e.rotation.y = atan2(MIRA.x - zarza.position.x, MIRA.y - zarza.position.z)
	e.rearmarse = false
	e.suelta_esperanza = true
	e.sigilo = false
	e.reinicio_memorial = false
	e.delatable = true
	add_child(e)
	e.dormir()
	dormidos.append(e)
	zarza.prendida.connect(_quemar_dormido.bind(e))


## Solo si aún no está de pie (dormido o a medio alzarse).
func _quemar_dormido(e: Esqueleto) -> void:
	if not e.esta_dormido():
		return
	if await e.morir_asomando():
		_amontonar(e)


## Se desmorona: el cuerpo desaparece y sus huesos caen a la ceniza.
func _amontonar(e: Esqueleto) -> void:
	e.modelo.visible = false
	Efectos.polvo(self, e.global_position + Vector3.UP * 0.1)
	var m := MontonHuesos.new()
	m.name = "Monton%s" % e.name
	m.position = e.position + Vector3.UP * 0.45
	m.rotation.y = e.mirada
	m.scale = Vector3.ONE * 0.9
	add_child(m)
	_montones.append(m)
	m.create_tween().tween_property(m, "position:y", e.position.y, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _sitio_llamita() -> Vector3:
	return Vector3(MapaDescenso.LLAMITA_HOYO.x, MapaDescenso.ALTURA_HOYO, MapaDescenso.LLAMITA_HOYO.y)


func _recogida() -> bool:
	return EstadoJuego.llamita_fija_soltada(MontonEsperanza.escena_actual(get_tree()), ID_LLAMITA)


func _al_romperse() -> void:
	_bajar_lo_de_encima()
	await get_tree().create_timer(T_ACTIVAR, false, true).timeout
	if is_inside_tree():
		_activar()


func _activar() -> void:
	for v in vasijas:
		if not v.esta_roto():
			v.collision_layer = Capas.DESTRUCTIBLES
			v.add_to_group(&"destructibles")
	if _reclamo:
		_reclamo.queue_free()
		_reclamo = null
	if llamita or _recogida():
		return
	llamita = LlamaEsperanza.soltar(self, _sitio_llamita())
	llamita.name = String(ID_LLAMITA)
	llamita.recogida.connect(func(_v: int) -> void:
		EstadoJuego.soltar_llamita_fija(MontonEsperanza.escena_actual(get_tree()), ID_LLAMITA)
		llamita = null)


## Lo que estuviera sobre las tablas (montón, llamitas y monedas) cae al fondo: nada flota ni queda inalcanzable.
func _bajar_lo_de_encima() -> void:
	var fondo := to_global(Vector3(0, MapaDescenso.ALTURA_HOYO, 0)).y
	for n: Node in get_tree().get_nodes_in_group(&"llamas_esperanza"):
		var l := n as LlamaEsperanza
		if l and tablones.encima(l.global_position) and l.global_position.y > fondo + 0.5:
			l.global_position.y = fondo
			if l.es_monton and not EstadoJuego.monton.is_empty():
				EstadoJuego.monton["posicion"] = l.global_position
	for n: Node in get_tree().get_nodes_in_group(&"monedas"):
		var m := n as MonedaOro
		if m and tablones.encima(m.global_position) and m.global_position.y > fondo + 0.5:
			m.lanzar(m.global_position, Vector3.ZERO)
