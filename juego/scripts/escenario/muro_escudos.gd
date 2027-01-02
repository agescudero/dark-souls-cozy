class_name MuroEscudos
extends Node3D
## El muro de escudos del tramo 5 (tarea t5-muro-escudos, beat ⑬): tres esqueletos con escudo en línea y cuatro arqueros
## detrás, y un mago arriba, al final de la senda alta. Los crea, les aplica las reglas de FormacionMuro, gobierna a los arqueros con un DirectorDisparos (salva,
## turnos si el caballero está encima y una salva de respuesta a cada bola contra el muro), frena al caballero en la línea
## mientras estén los tres, pone el tronco con su cuña (CunaTronco), abre el encuadre y lo reinicia todo (ReinicioMundo). Hijo de TramoDescenso: coordenadas locales.

const ESCENA_ESCUDO := preload("res://escenas/esqueleto.tscn")
const ESCENA_ARQUERO := preload("res://escenas/arquero.tscn")
const ESCENA_MAGO := preload("res://escenas/esqueleto_mago.tscn")
const MOTIVO := &"t5_muro"
const CLIP_ESCUDO := &"golpear_escudo"
const F_GOLPE_ESCUDO := 7  ## fotograma del clip en que la espada toca el escudo
const VISTA_SUELTOS := 22.0  ## m de vista y correa de los escudos con el muro roto

@export var dist_encima := 3.0  ## m a un arquero por debajo de los que disparan por turnos
@export var zoom := 1.15
@export var t_zoom := 0.8
@export var tope_holgura := 0.6  ## m que puede haberse ido atrás un escudo sin dejar hueco
@export var t_cerrar := 1.2  ## s en juntarse los dos que quedan
@export var largo_tronco := 3.0
@export var t_aviso_tronco := 0.6  ## s que cruje antes de rodar: la cuña se rompe desde su camino
@export var t_bola_tras_salva := 1.5  ## s tras empezar una salva en que conjura el mago: su bola cae en el hueco
@export var periodo_mago := 3.0  ## s entre bolas cuando no hay salvas (sin arqueros o por turnos)

var reglas := FormacionMuro.new()
var escudos: Array[Esqueleto] = []
var arqueros: Array[Arquero] = []
var mago: EsqueletoMago  ## arriba, al final de la senda alta: no cuenta para romper el muro
var director: DirectorDisparos
var cuna: CunaTronco
var apagado := false

var _casas := {}  ## Enemigo → su puesto de partida, en el mundo
var _x: Array[float] = []  ## la x (local) por la que va cada escudo
var _jugador: Jugador
var _golpes := 0
var _sonados := 0  ## golpes de escudo que ya han sonado
var _responder := false
var _encuadrando := false
var _t_paso := 0.0
var _t_bola := -1.0  ## s que faltan para que conjure el mago (< 0: nada pendiente)
var _salvas_vistas := 0


## Los pasos del montaje (Tramo.pasos()), ya colgado del tramo: un enemigo por paso.
func pasos() -> Array[Callable]:
	var r: Array[Callable] = [func() -> void:
		director = DirectorDisparos.new()
		director.name = "Director"
		add_child(director)]
	for i in FormacionMuro.X_TRES.size():
		r.append(_poner_escudo.bind(i))
	for i in MapaDescenso.MURO_ARQUEROS.size():
		r.append(_poner_arquero.bind(i))
	r.append(_poner_mago_y_tronco)
	return r


func _poner_escudo(i: int) -> void:
	var e := _crear(ESCENA_ESCUDO, "Escudo%d" % i, Vector2(FormacionMuro.X_TRES[i], reglas.z_ini)) as Esqueleto
	e.quemado.connect(_al_quemar)
	escudos.append(e)
	_x.append(FormacionMuro.X_TRES[i])


func _poner_arquero(i: int) -> void:
	var a := _crear(ESCENA_ARQUERO, "Arquero%d" % i, MapaDescenso.MURO_ARQUEROS[i]) as Arquero
	director.registrar(a)
	arqueros.append(a)


func _poner_mago_y_tronco() -> void:
	mago = _crear(ESCENA_MAGO, "Mago", MapaDescenso.MURO_MAGO) as EsqueletoMago
	mago.bajo_director = true  # no tira por su cuenta: se lo pide _tiros_del_mago()
	mago.salva_el_borde = true  # tira desde la cornisa
	cuna = CunaTronco.new()
	cuna.name = "Cuna"
	cuna.largo = largo_tronco
	cuna.lado = 1.0  # cuesta abajo, del lado de los esqueletos: se golpea desde delante del tronco
	cuna.solo_de_frente = true
	cuna.desde = MapaDescenso.MURO_TRONCO
	cuna.hasta = MapaDescenso.MURO_TRONCO_FIN
	cuna.suelo = MapaDescenso.altura
	cuna.soltado.connect(_soltar_tronco)
	add_child(cuna)
	add_to_group(ReinicioMundo.GRUPO)  # ya está entero
	_buscar.call_deferred()  # el jugador aún no está listo


func _soltar_tronco() -> void:
	var t := TroncoRodante.new()
	t.largo = largo_tronco
	t.revienta_en_escudos = true
	t.desde = cuna.desde
	t.hasta = cuna.hasta
	t.suelo = cuna.suelo
	t.rocas = MapaDescenso.ROCAS
	add_child(t)
	t.avisar(t_aviso_tronco)


## Cada intento es entero: sin troncos rodando y con el de la cuña otra vez en su sitio.
func _reponer_tronco() -> void:
	for n: Node in get_children():
		if n is TroncoRodante:
			n.queue_free()
	if cuna.gastado or cuna.dados > 0:
		cuna.reponer()


func _crear(escena: PackedScene, nombre: String, p: Vector2) -> Enemigo:
	var e := escena.instantiate() as Enemigo
	e.name = nombre
	e.position = _en(p)
	e.sigilo = false
	e.rearmarse = false
	e.reinicio_memorial = false  # lo reinicia este encuentro
	e.suelta_esperanza = true
	if e is Arquero:
		(e as Arquero).usar_mitad = false
		(e as Arquero).sonido_tensar = true
	add_child(e)
	e.zona = MapaDescenso.MURO_ZONA
	_casas[e] = e.global_position
	return e


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaDescenso.altura(p), p.y)


func _buscar() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	for e: Enemigo in _todos():
		e.objetivo = _jugador


## Para los guiones que cruzan el tramo probando otra cosa: sin muro.
func apagar() -> void:
	if apagado:
		return
	apagado = true
	director.pausar()
	_encuadrar(false)
	for e: Enemigo in _todos():
		e.queue_free()
	for n: Node in get_children():
		if n is TroncoRodante:
			n.queue_free()
	cuna.queue_free()
	escudos.clear()
	arqueros.clear()
	mago = null


func _todos() -> Array[Enemigo]:
	var todos: Array[Enemigo] = []
	todos.append_array(escudos)
	todos.append_array(arqueros)
	todos.append(mago)
	return todos


func escudos_vivos() -> int:
	return escudos.filter(func(e: Esqueleto) -> bool: return e.esta_vivo()).size()


func arqueros_vivos() -> int:
	return arqueros.filter(func(a: Arquero) -> bool: return a.esta_vivo()).size()


func _physics_process(delta: float) -> void:
	if apagado or not _jugador:
		return
	var p := to_local(_jugador.global_position)
	var p2 := Vector2(p.x, p.z)
	var vivo := _jugador.esta_vivo()
	var en_zona := vivo and MapaDescenso.zona_en(p2) == MapaDescenso.MURO_ZONA
	if reglas.huida(delta, vivo and not en_zona):
		_recomponer()
	if reglas.activar(en_zona, p.z):
		_golpes = 0
		_sonados = 0
		director.activar(DirectorDisparos.Modo.SALVA, reglas.t_golpes + 2.0)
	reglas.avanzar(delta)
	_tambores(delta)
	var a_ras := p.y < MapaDescenso.altura_garganta(p2) + 1.5
	if reglas.revisar(escudos_vivos(), arqueros_vivos(), en_zona and a_ras and reglas.detras(p2)):
		_soltar()
	_formar(delta)
	if en_zona:
		_frenar(p2)
	_disparos(en_zona)
	_tiros_del_mago(delta, en_zona)
	_encuadrar(en_zona and reglas.estado != FormacionMuro.Estado.ESPERA and escudos_vivos() + arqueros_vivos() > 0)


## Los tres golpes de escudo antes de echar a andar y, andando, el paso.
func _tambores(delta: float) -> void:
	if reglas.estado != FormacionMuro.Estado.AVANCE:
		return
	var marchando := reglas.t >= reglas.t_golpes
	if reglas.golpes_dados() > _golpes:
		_golpes = reglas.golpes_dados()
		for e: Esqueleto in escudos:
			if e.esta_vivo():
				e.anim.poner(CLIP_ESCUDO, 0.0, 0.04)
	if _sonados < _golpes and reglas.t >= _sonados * reglas.t_golpes / 3.0 + F_GOLPE_ESCUDO / Personaje.FPS:
		_sonados += 1
		Sonidos.reproducir(&"golpe_escudos", to_global(_en(Vector2(60, reglas.linea))), 4.0)
	if marchando:
		for e: Esqueleto in escudos:
			if e.anim.accion == CLIP_ESCUDO:
				e.anim.soltar(0.15)
		_t_paso -= delta
		if _t_paso <= 0.0:
			_t_paso = 0.6
			Sonidos.reproducir(&"marcha_huesos", to_global(_en(Vector2(60, reglas.linea))))


func _formar(delta: float) -> void:
	if reglas.estado == FormacionMuro.Estado.ROTO:
		return
	var vivos: Array[bool] = []
	for e: Esqueleto in escudos:
		vivos.append(e.esta_vivo())
	var xs := FormacionMuro.puestos_x(vivos)
	for i in escudos.size():
		if is_nan(xs[i]):
			continue
		_x[i] = move_toward(_x[i], xs[i], delta * 0.7 / t_cerrar)
		escudos[i].puesto_formacion = to_global(_en(Vector2(_x[i], reglas.linea)))
	for i in arqueros.size():
		arqueros[i].puesto_marcha = to_global(_en(Vector2(MapaDescenso.MURO_ARQUEROS[i].x, reglas.z_arqueros())))


func _frenar(p: Vector2) -> void:
	# Con uno de guardia rota o fuera de su sitio (estocada, defensa perfecta) hay hueco: se puede colar hasta que vuelva.
	var firmes := escudos.filter(func(e: Esqueleto) -> bool: return e.esta_vivo() and e.estado != Enemigo.Estado.ATURDIDO \
			and to_local(e.global_position).z > reglas.linea - tope_holgura).size()
	var z := reglas.tope(p, firmes)
	if z <= p.y:
		return
	_jugador.global_position.z = to_global(Vector3(0, 0, z)).z
	_jugador.velocity.z = maxf(_jugador.velocity.z, 0.0)


func _disparos(en_zona: bool) -> void:
	var responder := _responder
	_responder = false
	if not en_zona or arqueros_vivos() == 0 or (reglas.estado == FormacionMuro.Estado.ESPERA and not responder):
		if director.activo:
			director.pausar()
		return
	if not director.activo:
		director.activar(DirectorDisparos.Modo.SALVA, 1.0)
	var cerca := INF
	for a: Arquero in arqueros:
		if a.esta_vivo():
			cerca = minf(cerca, a.global_position.distance_to(_jugador.global_position))
	# Por turnos solo con el muro roto (§5.7): pegado a la línea ya se está a menos de 3 m, y ahí siguen las salvas.
	var encima := reglas.estado == FormacionMuro.Estado.ROTO and cerca < dist_encima
	director.modo = DirectorDisparos.Modo.TURNOS if encima else DirectorDisparos.Modo.SALVA
	if responder:
		director.adelantar_salva()


## El mago no va con el director de los arqueros (saldría dentro de la salva): conjura a mitad de cada periodo, y a su
## aire cuando no hay salvas.
func _tiros_del_mago(delta: float, en_zona: bool) -> void:
	if not director.activo:
		_salvas_vistas = 0
	if not en_zona or reglas.estado == FormacionMuro.Estado.ESPERA or not mago.esta_vivo():
		_t_bola = -1.0
		mago.cancelar_tiro()
		return
	if director.activo and director.modo == DirectorDisparos.Modo.SALVA:
		if director.salvas > 0 and director.salvas != _salvas_vistas:
			_salvas_vistas = director.salvas
			_t_bola = t_bola_tras_salva
		if _t_bola < 0.0:
			return
	elif _t_bola < 0.0:
		_t_bola = periodo_mago
	_t_bola -= delta
	if _t_bola <= 0.0 and mago.a_tiro():
		_t_bola = -1.0
		mago.tirar(0.0)


func _al_quemar() -> void:
	if reglas.estado != FormacionMuro.Estado.ROTO:
		_responder = true


## Muro roto: cada uno pelea como siempre, desde donde está.
func _soltar() -> void:
	for e: Esqueleto in escudos:
		e.puesto_formacion = Vector3.INF
		if e.esta_vivo():
			e.cambiar_puesto(e.global_position)
		e.vista = VISTA_SUELTOS
		e.correa = VISTA_SUELTOS
		e.ancla_correa = to_global(_en(Vector2(60, reglas.linea)))
	for a: Arquero in arqueros:
		a.puesto_marcha = Vector3.INF


## El caballero se ha ido: los vivos se curan del todo y vuelven andando a su sitio; los muertos siguen muertos.
func _recomponer() -> void:
	_t_bola = -1.0
	if mago.esta_vivo():
		mago.cancelar_tiro()
	director.pausar()
	_reponer_tronco()
	reglas.recomponer(escudos_vivos(), arqueros_vivos())
	_golpes = 0
	_sonados = 0
	_responder = false
	for i in escudos.size():
		var e := escudos[i]
		_x[i] = to_local(e.global_position).x
		e.puesto_formacion = Vector3.INF
		e.cambiar_puesto(_casas[e])
		e.ancla_correa = _casas[e]
		e.vista = 7.0
		e.correa = 10.0
	for e: Enemigo in _todos():
		if e.esta_vivo():
			e.curar_del_todo()
	for a: Arquero in arqueros:
		a.puesto_marcha = _casas[a]


func _encuadrar(quiere: bool) -> void:
	if quiere == _encuadrando or not _jugador or not _jugador.camara:
		return
	_encuadrando = quiere
	_jugador.camara.forzar_lejos(MOTIVO, quiere)
	_jugador.camara.ajustar_zoom(zoom if quiere else 1.0, t_zoom)


## Muerte o descanso: los siete a su sitio, el muro a la espera.
func reiniciar_mundo() -> void:
	if apagado:
		return
	director.pausar()
	_encuadrar(false)
	_recomponer()
	reglas.recomponer(escudos.size(), arqueros.size())
	for i in escudos.size():
		_x[i] = FormacionMuro.X_TRES[i]
	for e: Enemigo in _todos():
		e.cambiar_puesto(_casas[e])
		e.revivir()
	for a: Arquero in arqueros:
		a.puesto_marcha = Vector3.INF
