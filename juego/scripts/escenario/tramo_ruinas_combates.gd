class_name TramoRuinasCombates
extends Node3D
## Combates del santuario de Elanda (tarea t2-emboscada; ver juego/tasks/t2-emboscada/SPEC.md). Lo crea TramoRuinas;
## sus coordenadas son las locales del tramo.
##   ③ Patio de las raíces: P1 (con escudo, de pie) y P2 (sin escudo, dormido: se alza la primera vez que el caballero
##      entra en t2_patio).
##   ⑥ Plaza: al cruzar la línea z = 27, F1 (con escudo) rodea la estatua hacia el caballero; a los 0,6 s se alzan F2 y F3
##      (sin escudo) y buscan sus flancos (Esqueleto.FLANQUEAR); y tras 5 s de tiempo en la plaza se alza F4 (sin escudo)
##      junto al pilar sur más lejano al caballero, para cerrarle la retirada. Cámara a ×1,15 mientras dura. F1 suelta
##      una llamita. Todos respetan la cadencia de grupo (0,9 s) y solo ataca uno a la vez (Esqueleto._turno).
## Muerte y descanso (muerte-souls): reiniciar_mundo() lo devuelve todo a su estado inicial (ver su comentario).

const ESQUELETO := "res://escenas/esqueleto.tscn"
const ESQUELETO_SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"
const GRUPO_PLAZA := &"t2_plaza"
const TAM_HUESOS := Vector3(1.2, 0.2, 1.2)

@export var vista_patio := 14.0  ## m: toda la zona (la entrada está a 13 m de P1)
@export var vista_plaza := 10.0  ## m: más que los 7 de siempre; F1 (a 11 m de la línea del trigger) no se activa antes de tiempo
@export var correa := 14.0  ## m desde el centro de su zona
@export var retardo_flancos := 0.6  ## s tras el trigger hasta que se alzan F2 y F3
@export var retardo_f4 := 5.0  ## s de tiempo en la plaza (desde el trigger) hasta que se alza F4
@export var zoom_emboscada := 1.15
@export var t_zoom := 0.6
@export var distancia_traspaso := 2.5  ## m del caballero a los que F1 deja su recorrido y pelea

var p1: Esqueleto
var p2: Esqueleto
var f1: Esqueleto
var f2: Esqueleto
var f3: Esqueleto
var f4: Esqueleto
var patio_activado := false
var plaza_activada := false
var f4_salio := false
var combate_activo := false  ## el zoom de la emboscada está puesto
var apagado := false

var _jugador: Jugador
var _camara: CamaraIso
var _t_plaza := -1.0  ## s desde el trigger (-1: sin disparar)
var _flancos_alzados := false
var _t_en_plaza := 0.0
var _ruta := -1  ## punto de la ruta de F1 al que va (-1: no recorre nada)
var _huesos: Array[Node3D] = []


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	var t0 := Time.get_ticks_msec()
	_crear_patio()
	_crear_plaza()
	print_verbose("TramoRuinasCombates: construido en %d ms" % (Time.get_ticks_msec() - t0))
	_buscar.call_deferred()  # el jugador y la cámara aún no están listos


func _buscar() -> void:
	if _jugador or apagado:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	for e: Esqueleto in _todos():
		e.objetivo = _jugador


static func en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaRuinas.altura(p), p.y)


func _todos() -> Array[Esqueleto]:
	return [p1, p2, f1, f2, f3, f4]


# --- Construcción -------------------------------------------------------------------------------

func _crear(escena: String, nombre: String, puesto: Vector2, mira: Vector2, centro: Vector2, vista: float) -> Esqueleto:
	return crear(self, escena, nombre, puesto, mira, centro, vista, correa) as Esqueleto


## Pone un enemigo del tutorial en su puesto (lo comparten los combates del patio y la plaza y los arqueros): mirando a
## «mira», con la correa anclada en «centro», sin sigilo, sin rearme y sin que el memorial ni salir de la zona lo reinicien.
static func crear(padre: Node3D, escena: String, nombre: String, puesto: Vector2, mira: Vector2, centro: Vector2,
		vista: float, correa: float) -> Enemigo:
	var e := (load(escena) as PackedScene).instantiate() as Enemigo
	e.name = nombre
	e.position = en(puesto)
	e.rotation.y = atan2(mira.x - puesto.x, mira.y - puesto.y)
	e.sigilo = false  # el tutorial no usa el sigilo
	e.rearmarse = false
	e.reinicio_memorial = false  # el memorial no reinicia a los del tutorial
	if e is Esqueleto:
		var s := e as Esqueleto
		s.vista = vista
		s.correa = correa
		s.ancla_correa = padre.to_global(en(centro))
		s.recupera_vida = false  # salir de la zona no los cura
	padre.add_child(e)
	return e


func _dormido(e: Esqueleto) -> void:
	e.dormir()
	var h := DecoradoTutorial.huesos(TAM_HUESOS)
	h.name = "Huesos" + String(e.name)
	h.position = en(Vector2(e.position.x, e.position.z))
	add_child(h)
	_huesos.append(h)


func _crear_patio() -> void:
	p1 = _crear(ESQUELETO, "P1", MapaRuinas.PATIO_P1, MapaRuinas.PATIO_P1_MIRA, MapaRuinas.PATIO_CENTRO, vista_patio)
	p2 = _crear(ESQUELETO_SIN_ESCUDO, "P2", MapaRuinas.PATIO_P2, MapaRuinas.PATIO_P1_MIRA, MapaRuinas.PATIO_CENTRO, vista_patio)
	_dormido(p2)


func _crear_plaza() -> void:
	var c := MapaRuinas.PLAZA
	f1 = _crear(ESQUELETO, "F1", MapaRuinas.PLAZA_F1, MapaRuinas.PLAZA_F1 + Vector2(0, 1), c, vista_plaza)
	f2 = _crear(ESQUELETO_SIN_ESCUDO, "F2", MapaRuinas.PLAZA_F2, c, c, vista_plaza)
	f3 = _crear(ESQUELETO_SIN_ESCUDO, "F3", MapaRuinas.PLAZA_F3, c, c, vista_plaza)
	f4 = _crear(ESQUELETO_SIN_ESCUDO, "F4", MapaRuinas.PLAZA_F4[0], MapaRuinas.PLAZA_F4[0] + Vector2(0, -1), c, vista_plaza)
	for e: Esqueleto in [f1, f2, f3, f4]:
		e.grupo_ataque = GRUPO_PLAZA
	for e: Esqueleto in [f2, f3]:
		e.tactica = Esqueleto.Tactica.FLANQUEAR
		e.frontal = f1
	f2.lado = -1.0  # el flanco oeste
	f3.lado = 1.0  # el flanco este
	_dormido(f2)
	_dormido(f3)
	_dormido(f4)
	for p: Vector2 in MapaRuinas.PLAZA_F4:  # los dos sitios posibles de F4 llevan su montón de huesos
		if p != MapaRuinas.PLAZA_F4[0]:
			var h := DecoradoTutorial.huesos(TAM_HUESOS)
			h.name = "HuesosF4b"
			h.position = en(p)
			add_child(h)
			_huesos.append(h)
	f1.murio.connect(_al_morir_f1)


## Apaga los combates (los guiones del recorrido y de los límites juegan el santuario sin enemigos).
func apagar() -> void:
	apagado = true
	for e: Esqueleto in _todos():
		if is_instance_valid(e):
			e.queue_free()
	for h: Node3D in _huesos:
		h.queue_free()
	if combate_activo and _camara:
		_camara.ajustar_zoom(1.0, t_zoom)
	combate_activo = false


# --- Bucle --------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if apagado or not _jugador:
		return
	var vivo := _jugador.esta_vivo()
	var q := to_local(_jugador.global_position)
	var p := Vector2(q.x, q.z)
	var zona := MapaRuinas.zona_en(p)
	if vivo and not patio_activado and zona == &"t2_patio":
		patio_activado = true
		p2.alzarse()
	if vivo and not plaza_activada and zona == &"t2_plaza" and _en_trigger(p):
		_disparar_plaza()
	if plaza_activada:
		_t_plaza += delta
		if not _flancos_alzados and _t_plaza >= retardo_flancos:
			_flancos_alzados = true
			f2.alzarse()
			f3.alzarse()
		if vivo and not f4_salio and zona == &"t2_plaza":
			_t_en_plaza += delta
			if _t_en_plaza >= retardo_f4:
				_sacar_f4(p)
	_mover_ruta(delta)
	_vigilar_zoom(vivo and zona == &"t2_plaza")


## La banda de 1,5 m al norte de la línea z = 27, de x = 28 a x = 40 (se cruza yendo al norte).
func _en_trigger(p: Vector2) -> bool:
	return p.x >= MapaRuinas.PLAZA_TRIGGER_X.x and p.x <= MapaRuinas.PLAZA_TRIGGER_X.y \
			and p.y <= MapaRuinas.PLAZA_TRIGGER_Z and p.y >= MapaRuinas.PLAZA_TRIGGER_Z - 1.5


func _disparar_plaza() -> void:
	plaza_activada = true
	_t_plaza = 0.0
	f1.guionizar(false)
	_ruta = 1


## F1 rodea la estatua por la ruta a velocidad de persecución; a distancia_traspaso del caballero, o al final, pelea.
func _mover_ruta(delta: float) -> void:
	if _ruta < 0:
		return
	if f1.estado != Enemigo.Estado.GUION:
		_ruta = -1
		return
	var vel := f1.vel_persecucion
	var meta := to_global(en(MapaRuinas.PLAZA_RUTA_F1[_ruta]))
	var d := meta - f1.global_position
	d.y = 0.0
	if d.length() > 0.01:
		f1.mirada = atan2(d.x, d.z)
	if d.length() <= vel * delta:
		f1.global_position = Vector3(meta.x, f1.global_position.y, meta.z)
		f1.velocity = Vector3.ZERO
		_ruta += 1
		if _ruta >= MapaRuinas.PLAZA_RUTA_F1.size():
			_terminar_ruta()
		return
	f1.velocity = d.normalized() * vel
	if ((_jugador.global_position - f1.global_position) * Vector3(1, 0, 1)).length() < distancia_traspaso:
		_terminar_ruta()


func _terminar_ruta() -> void:
	_ruta = -1
	f1.desguionizar()


## F4 se alza en el puesto sur más lejano al caballero: se une a los demás como si hubiera estado allí desde el principio.
func _sacar_f4(caballero: Vector2) -> void:
	f4_salio = true
	var lejos := MapaRuinas.PLAZA_F4[0]
	for c: Vector2 in MapaRuinas.PLAZA_F4:
		if c.distance_to(caballero) > lejos.distance_to(caballero):
			lejos = c
	var sitio := to_global(en(lejos))
	f4.cambiar_puesto(sitio)
	f4.global_position = sitio
	f4.reset_physics_interpolation()
	f4.alzarse()


## ¿Queda algo de la emboscada por vencer o por salir?
func _queda_combate() -> bool:
	for e: Esqueleto in [f1, f2, f3]:
		if e.estado != Enemigo.Estado.MUERTO:
			return true
	return not f4_salio or f4.estado != Enemigo.Estado.MUERTO


func _vigilar_zoom(en_plaza: bool) -> void:
	var quiere := plaza_activada and en_plaza and _queda_combate()
	if quiere != combate_activo:
		combate_activo = quiere
		if _camara:
			_camara.ajustar_zoom(zoom_emboscada if quiere else 1.0, t_zoom)


func _al_morir_f1() -> void:
	var q := to_local(f1.global_position)
	if ReinicioMundo.toca_soltar_fija(get_tree(), &"LlamitaF1"):
		LlamaEsperanza.soltar(self, en(Vector2(q.x, q.z)), 1).name = "LlamitaF1"


## Contrato «reiniciables» (ReinicioMundo): el patio y la plaza vuelven a su estado inicial. P1 y F1 (de pie) vuelven a su
## puesto con la vida llena; P2, F2, F3 y F4 vuelven a dormir bajo sus huesos; los triggers y los temporizadores, a cero.
## Lo que esté en la zona de un memorial formado se queda como estaba.
func reiniciar_mundo() -> void:
	if apagado:
		return
	if _ruta >= 0:
		_ruta = -1
		f1.desguionizar()
	for e: Esqueleto in [p1, f1]:
		if not ReinicioMundo.zona_protegida(get_tree(), e.zona):
			e.revivir()
	f4.cambiar_puesto(to_global(en(MapaRuinas.PLAZA_F4[0])))  # puede haber salido por el otro lado
	for e: Esqueleto in [p2, f2, f3, f4]:
		if not ReinicioMundo.zona_protegida(get_tree(), e.zona):
			e.volver_a_dormir()
	patio_activado = false
	plaza_activada = false
	f4_salio = false
	_t_plaza = -1.0
	_flancos_alzados = false
	_t_en_plaza = 0.0
