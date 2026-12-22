class_name EncuentroVado
extends Node3D
## El vado del tramo 5 (beat ⑩, tarea t5-vado): dos magos en la orilla norte que tiran por turnos con un
## DirectorDisparos y un esqueleto con escudo que espera al final de las piedras. Es hijo de TramoDescenso (mismas
## coordenadas locales).
##
## El director corre con el caballero vivo, en «t5_vado» y con z ≤ MapaDescenso.VADO_TRIGGER_Z (la orilla sur pasada
## la línea, las piedras y la orilla norte). Mientras corre y quede un mago, la cámara se ve de lejos y desplazada hacia
## ellos (si no, desde la orilla sur quedan fuera de la pantalla).

const ESCENA_MAGO := "res://escenas/esqueleto_mago.tscn"
const ESCENA_ESQUELETO := "res://escenas/esqueleto.tscn"
const ZONA := &"t5_vado"

@export var cadencia := 2.6  ## s entre bolas en total, con dos magos o con uno
@export var t_primera_bola := 1.0  ## s desde que se cruza la línea (o se vuelve a la zona) hasta la siguiente bola
@export var t_espera_rescate := 1.5  ## s sin conjurar tras el rescate del agua
@export var peso_encuadre := 0.6  ## cuánto se va la cámara del caballero hacia los magos (0 = nada, 1 = a ellos)
@export var t_encuadre := 0.8  ## s que tarda en ir y en volver

var magos: Array[EsqueletoMago] = []
var escudo: Esqueleto
var director: DirectorDisparos
var encuadre: EncuadreZona
var apagado := false

var _jugador: Jugador
var _corriendo := false
var _encuadrando := false
var _espera := 0.0


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	for i in MapaDescenso.VADO_MAGOS.size():
		magos.append(_crear(ESCENA_MAGO, "M%d" % (i + 1), MapaDescenso.VADO_MAGOS[i]) as EsqueletoMago)
	escudo = _crear(ESCENA_ESQUELETO, "EscudoVado", MapaDescenso.VADO_ESCUDO) as Esqueleto
	director = DirectorDisparos.new()
	director.name = "Director"
	director.intervalo = cadencia
	director.adelanto = 0.0
	director.no_tapan = [escudo]  # tiran aunque esté en medio (su fuego también le quema); otro mago sí tapa
	add_child(director)
	for m in magos:
		director.registrar(m)
	# Sin rectángulo: solo de lejos mientras el combate la sostiene.
	encuadre = EncuadreZona.new()
	encuadre.name = "EncuadreVado"
	encuadre.motivo = &"vado"
	add_child(encuadre)
	_espera = t_primera_bola


## Mirando al sur, sin sigilo ni rearme; el memorial no los reinicia por su cuenta: lo hace este encuentro.
func _crear(escena: String, nombre: String, puesto: Vector2) -> Enemigo:
	var e := (load(escena) as PackedScene).instantiate() as Enemigo
	e.name = nombre
	e.position = Vector3(puesto.x, MapaDescenso.ALTURA_VADO, puesto.y)
	e.sigilo = false
	e.rearmarse = false
	e.reinicio_memorial = false
	e.suelta_esperanza = true
	add_child(e)
	return e


## Quita a los tres (los guiones que cruzan o se caen en el vado probando otra cosa).
func apagar() -> void:
	if apagado:
		return
	apagado = true
	director.pausar()
	_corriendo = false
	_encuadrar(false)
	for e: Enemigo in _todos():
		if is_instance_valid(e):
			e.queue_free()


## ¿Está el combate en marcha?
func en_marcha() -> bool:
	return _corriendo


func _todos() -> Array[Enemigo]:
	var todos: Array[Enemigo] = []
	todos.assign(magos)
	todos.append(escudo)
	return todos


func _physics_process(_delta: float) -> void:
	if apagado:
		return
	if not _jugador:
		_buscar_jugador()
		return
	var p := to_local(_jugador.global_position)
	var debe := _jugador.esta_vivo() and _jugador.con_control() and director.vivos() > 0 \
			and p.z <= MapaDescenso.VADO_TRIGGER_Z and _jugador.zona_en(_jugador.global_position) == ZONA
	if debe != _corriendo:
		_corriendo = debe
		if debe:
			director.activar(DirectorDisparos.Modo.TURNOS, _espera)
			_espera = t_primera_bola
		else:
			director.pausar()
		_encuadrar(debe)


# De lejos y hacia los magos mientras dura el combate. Solo suelta la cámara si la había cogido.
func _encuadrar(activo: bool) -> void:
	encuadre.sostener(activo)
	if activo == _encuadrando or not _jugador or not _jugador.camara:
		return
	_encuadrando = activo
	if activo:
		var medio := (MapaDescenso.VADO_MAGOS[0] + MapaDescenso.VADO_MAGOS[1]) * 0.5
		_jugador.camara.enfocar(to_global(Vector3(medio.x, MapaDescenso.ALTURA_VADO, medio.y)), t_encuadre, peso_encuadre)
	else:
		_jugador.camara.volver_al_jugador(t_encuadre)


func _buscar_jugador() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not _jugador:
		return
	for e: Enemigo in _todos():
		e.objetivo = _jugador
	_jugador.reaparecio.connect(_al_reaparecer)


# Tras el rescate del agua los magos dan un respiro. (Tras morir manda reiniciar_mundo().)
func _al_reaparecer(revivido: bool) -> void:
	if not revivido:
		director.pausar()
		_corriendo = false
		_encuadrar(false)
		_espera = t_espera_rescate


## Contrato «reiniciables» (ReinicioMundo): los tres a su puesto con la vida llena y hay que volver a cruzar la línea.
func reiniciar_mundo() -> void:
	if apagado:
		return
	director.pausar()
	_corriendo = false
	_espera = t_primera_bola
	_encuadrar(false)
	for e: Enemigo in _todos():
		e.revivir()
