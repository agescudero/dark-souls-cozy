class_name TutorialCombate
extends Node3D
## Tutorial, del presagio al desvío (beats ⑥ ⑧ ⑨ ⑩; ver juego/tasks/tutorial-v1/SPEC.md). Lo crea NivelTutorial.
##   ⑥ Presagio: al cruzar un tramo del sendero, un esqueleto cruza a lo lejos entre los árboles, sin fijarse en el
##      caballero, y desaparece. Presenta al enemigo antes de la pelea.
##   ⑧ Umbral: al cruzar la entrada del claro, el esqueleto se alza de su montón de huesos (1,5 s) y la cámara abre el
##      encuadre un 15 % mientras dura el combate.
##   ⑨ Combate 1: un esqueleto sin escudo, lento y de aviso largo, con correa (si el caballero se va del claro, vuelve
##      a su sitio y recupera la vida). Al morir suelta una llamita de esperanza. En cuanto se alza sale «{atacar}
##      Atacar», que se quita al primer ataque (y no vuelve: ya sabe atacar) o si el combate se corta.
##   ⑩ Desvío: una llamita oculta (vale 1, como las demás) junto al árbol hueco; su luz se ve desde el camino.
## La primera llamita recogida enseña el contador (lo hace ContadorEsperanza) y el mensaje «esperanza_01», una vez (lo saca Interfaz).

const ESQUELETO_SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"

@export_group("⑥ Presagio")
@export var t_presagio := 6.5  ## s que tarda en cruzar (17 m: corre como el caballero, que va por el sendero a su lado)

@export_group("⑧ ⑨ Combate 1")
@export var vida := 3
@export var vel_persecucion := 1.6  ## m/s (el caballero armado corre a 2,66)
@export var ritmo_aviso := 0.5  ## como en la demo (preparación ≈ 0,4 s): más lento costaba más hacer el parry
@export var cadencia := 2.0  ## s entre ataques
@export var correa := 9.0  ## m alrededor del centro del claro
@export var vista := 12.0  ## m: dentro del claro siempre le ve
@export var brillo_aviso := 6.0  ## ojos al preparar el tajo (× el brillo normal; los demás esqueletos, 4)
@export var zoom_combate := 1.15  ## encuadre durante el combate (× el normal)
@export var t_zoom := 0.6

## Trigger de un solo uso del presagio: de (17,6, 15) a (22,4, 17).
const TRIGGER_PRESAGIO := Rect2(17.6, 15.0, 4.8, 2.0)
## Umbral del claro: la línea x = 37, de z = 2,6 a z = 13,4.
const UMBRAL_X := 37.0
const UMBRAL_Z := Vector2(2.6, 13.4)
## Donde se alza el esqueleto (el montón de huesos) y centro de su correa (el del claro).
const PUESTO := Vector2(45, 8.5)
const CENTRO_CLARO := Vector2(42, 8)
## Llamita extra del desvío, junto al árbol hueco.
const LLAMITA_DESVIO := Vector2(46, 25.4)
const VALOR_DESVIO := 1
const AVISO_SIN_FIN := 3600.0  ## s: el aviso de atacar se queda hasta que se quita
const LUZ_DESVIO := Vector2(6.0, 2.2)  ## alcance (m) y energía: su brillo tiene que verse desde el camino


var esqueleto: Esqueleto
var presagio: Esqueleto  ## el del presagio, mientras cruza (null antes y después)
var presagio_visto := false
var umbral_cruzado := false
var combate_activo := false
var ha_atacado := false  ## atacó alguna vez en el combate del claro: el aviso no vuelve
var aviso_atacar_visible := false
var aviso_fijar_visible := false  ## «Fija al enemigo»: desde que el esqueleto se alza hasta que lo fija (o ataca)
var _alzado := false

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso

var _tramo := 0


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	esqueleto = _crear_esqueleto()
	soltar_llamita(LLAMITA_DESVIO, VALOR_DESVIO, LUZ_DESVIO.x, LUZ_DESVIO.y).name = "LlamitaDesvio"
	_buscar.call_deferred()  # el jugador, la cámara y la interfaz aún no están listos


func _buscar() -> void:
	if _jugador:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	esqueleto.objetivo = _jugador



## Contrato «reiniciables» (ReinicioMundo): el presagio en marcha se quita; el esqueleto del claro vuelve a dormir bajo
## su montón de huesos y el umbral se puede cruzar otra vez. El aviso de atacar, si ya se aprendió, no vuelve.
func reiniciar_mundo() -> void:
	if is_instance_valid(presagio):
		presagio.queue_free()
		presagio = null
	if ReinicioMundo.zona_protegida(get_tree(), esqueleto.zona):
		return
	esqueleto.volver_a_dormir()
	umbral_cruzado = false
	_alzado = false

static func en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func _crear_esqueleto() -> Esqueleto:
	var e := (load(ESQUELETO_SIN_ESCUDO) as PackedScene).instantiate() as Esqueleto
	e.name = "EsqueletoClaro"
	e.position = en(PUESTO)
	e.rotation.y = atan2(-1.0, 0.0)  # mira hacia la entrada del claro (oeste)
	e.vida_maxima = vida
	e.vel_persecucion = vel_persecucion
	e.ritmo_aviso = ritmo_aviso
	e.cadencia = cadencia
	e.correa = correa
	e.vista = vista
	e.brillo_aviso = brillo_aviso
	e.avisa_con_sonido = true
	e.recupera_vida = true
	e.sigilo = false  # tarea sigilo: el tutorial no lo usa (se alza ya en pelea)
	e.rearmarse = false
	e.reinicio_memorial = false  # el memorial no reinicia a los del tutorial
	e.ancla_correa = en(CENTRO_CLARO)
	add_child(e)
	e.dormir()
	e.murio.connect(_al_morir_esqueleto)
	e.alzado.connect(_al_alzarse_esqueleto)
	return e


## Una llamita de esperanza en el suelo, en p (flota sola a su altura).
func soltar_llamita(p: Vector2, valor := 1, alcance_luz := 3.2, energia_luz := 0.9) -> LlamaEsperanza:
	return LlamaEsperanza.soltar(self, en(p), valor, alcance_luz, energia_luz)


func _physics_process(delta: float) -> void:
	if not _jugador:
		return
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
	if not presagio_visto and TRIGGER_PRESAGIO.has_point(p):
		_empezar_presagio()
	_mover_presagio(delta)
	if not umbral_cruzado and p.x >= UMBRAL_X and p.y >= UMBRAL_Z.x and p.y <= UMBRAL_Z.y:
		umbral_cruzado = true
		esqueleto.alzarse()
	_vigilar_combate(p)


# --- ⑥ Presagio ---------------------------------------------------------------------------------

func _empezar_presagio() -> void:
	presagio_visto = true
	presagio = (load(ESQUELETO_SIN_ESCUDO) as PackedScene).instantiate() as Esqueleto
	presagio.name = "Presagio"
	presagio.position = en(MapaTutorial.RUTA_PRESAGIO[0])
	presagio.ataca = false
	presagio.reinicio_memorial = false
	presagio.sigilo = false
	add_child(presagio)
	presagio.guionizar()
	_tramo = 1
	Sonidos.reproducir(&"huesos", presagio.global_position, -4.0)


## Lo lleva de punto en punto de la ruta a velocidad constante; al llegar al último, desaparece.
func _mover_presagio(delta: float) -> void:
	if not is_instance_valid(presagio):
		return
	var vel := MapaTutorial.largo_polilinea(MapaTutorial.RUTA_PRESAGIO) / t_presagio
	var meta := en(MapaTutorial.RUTA_PRESAGIO[_tramo])
	var d := meta - presagio.global_position
	d.y = 0.0
	if d.length() <= vel * delta:
		presagio.global_position = meta
		_tramo += 1
		if _tramo >= MapaTutorial.RUTA_PRESAGIO.size():
			presagio.queue_free()
			presagio = null
		return
	presagio.velocity = d.normalized() * vel
	presagio.mirada = atan2(d.x, d.z)


# --- ⑧ ⑨ Combate 1 ------------------------------------------------------------------------------

## El combate está activo desde que cruza el umbral mientras el esqueleto siga en pie y el caballero dentro de la
## correa. Mientras tanto, encuadre más abierto y, mientras no haya atacado nunca, el aviso de atacar (desde que el
## esqueleto termina de alzarse hasta el primer ataque o hasta que el combate se corta).
func _vigilar_combate(p: Vector2) -> void:
	var activo := umbral_cruzado and esqueleto.estado != Enemigo.Estado.MUERTO \
			and p.distance_to(CENTRO_CLARO) <= correa
	if activo != combate_activo:
		combate_activo = activo
		_camara.ajustar_zoom(zoom_combate if activo else 1.0, t_zoom)
	if activo and _jugador.estado in [Jugador.Estado.ATAQUE, Jugador.Estado.ESTOCADA, Jugador.Estado.CAIDA]:
		ha_atacado = true
	if activo and _jugador.fijado:
		EstadoJuego.fijar_visto = true
	# En secuencia (solo hay un hueco de aviso): primero fijar y, fijado, atacar.
	var quiere_fijar := activo and _alzado and not ha_atacado and not EstadoJuego.fijar_visto
	var quiere_atacar := activo and _alzado and not ha_atacado and not quiere_fijar
	if quiere_fijar != aviso_fijar_visible:
		aviso_fijar_visible = quiere_fijar
		if quiere_fijar:
			_interfaz.mostrar_aviso(tr(&"tut_fijar"), AVISO_SIN_FIN)
		elif not quiere_atacar:
			_interfaz.ocultar_aviso()
	if quiere_atacar != aviso_atacar_visible:
		aviso_atacar_visible = quiere_atacar
		if quiere_atacar:
			_interfaz.mostrar_aviso(tr(&"tut_atacar"), AVISO_SIN_FIN)
		else:
			_interfaz.ocultar_aviso()


func _al_alzarse_esqueleto() -> void:
	_alzado = true


func _al_morir_esqueleto() -> void:
	var p := Vector2(esqueleto.global_position.x, esqueleto.global_position.z)
	if not ReinicioMundo.toca_soltar_fija(get_tree(), &"LlamitaClaro"):
		return  # cada llamita fija cae una sola vez por partida
	soltar_llamita(p).name = "LlamitaClaro"

