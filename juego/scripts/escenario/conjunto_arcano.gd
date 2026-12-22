class_name ConjuntoArcano
extends Node3D
## La vista arcana (tarea vista-arcana): un contenedor cuyo contenido existe solo con la túnica puesta (`CON_TUNICA`) o es
## lo que la vista arcana quita (`SIN_TUNICA`: el pretil que se esfuma). «Existe» = se ve, choca y responde (vasijas,
## monedas, llamitas, interactuables...). Todo lo del conjunto cuelga de `contenido`: apagar ese nodo (`process_mode`
## desactivado) saca a sus cuerpos del espacio físico y para sus procesos, sin tocar su estado de juego.
##
## - `activo` (falso por defecto): con la vista apagada no suena nada, nada `CON_TUNICA` existe y lo `SIN_TUNICA` es el
##   mundo de siempre (existe). El tramo lo enciende cuando toca (tramo 3: la derrota del mago).
## - Transición de `fundido` s con un sombreador de niebla (arcano.gdshader) que avanza desde `origen_barrido`.
## - Zumbido propio (`zumbido_arcano`) que suena mientras `activo`, con túnica o sin ella.
## - Escucha `Jugador.atuendo_cambiado` y `Jugador.equipo_cambiado` y mira `equipo.vestimenta == TUNICA`: el menú de
##   equipo también cambia la túnica sin pasar por la ruleta.
## - Red de seguridad: lo que reaparece no choca con quien está dentro (hasta que salga) y lo que se esfuma no se va
##   mientras alguien lo pisa. `pisa(quien)` lo usan `Jugador` (negar el cambio de atuendo) y `PistaCristal`.
## - Grupo `&"arcanos"`. Nada de `static var`. Las reglas puras están en `ReglasArcano`.

signal revelado  ## empieza a existir (cada vez)
signal revelado_por_primera_vez  ## la primera vez en la partida que algo `CON_TUNICA` se revela (`EstadoJuego.vista_arcana_vista`)
signal colision_cambiada(activa: bool)  ## su colisión se enciende o se apaga (el tapón del paso del tramo 3 lo escucha)

enum Modo { CON_TUNICA, SIN_TUNICA }

const SOMBREADOR := "res://arte/shaders/arcano.gdshader"
const ALTO_DENTRO := 3.0  ## m sobre el suelo hasta los que alguien cuenta como «dentro» al reaparecer

@export var modo := Modo.CON_TUNICA
@export var fundido := 0.6  ## s que dura la transición
@export var radio_zumbido := 9.0  ## m del caballero a `punto_zumbido` a los que deja de oírse el zumbido
@export var anuncia_primera_vez := true  ## falso: revelarlo no cuenta como la primera vez de la partida (`vista_arcana_vista`)
@export var punto_zumbido := Vector3.ZERO  ## de dónde suena (local)
@export var origen_barrido := Vector3.ZERO  ## de dónde parte la disolución (local)
@export var alcance_barrido := 14.0  ## m hasta el borde más lejano del conjunto
@export var y_suelo := 0.0  ## altura local del suelo del conjunto (para `pisa`)
@export var activo := false:
	set(v):
		activo = v
		if _listo:
			_evaluar()

## Lo que está encima de lo arcano o dentro de su volumen, en planta y locales (polígonos XZ).
var huellas: Array[PackedVector2Array] = []
var contenido: Node3D  ## de él cuelga todo lo del conjunto
var progreso := 0.0  ## 0 = ausente, 1 = existe
var con_colision := false  ## ahora mismo su contenido está en el espacio físico

var _quiere := false  ## lo que toca ahora (según atuendo y `activo`)
var _listo := false
var _jugador: Jugador
var _materiales: Array[ShaderMaterial] = []
var _propias: Array[MeshInstance3D] = []  ## mallas con el material arcano propio (las demás reciben un velo durante el fundido)
var _velo := false
var _zumbido: AudioStreamPlayer3D
var _zumbido_db := 0.0  ## su volumen sin distancia


func _init() -> void:
	contenido = Node3D.new()
	contenido.name = "Contenido"
	add_child(contenido)
	add_to_group(&"arcanos")


func _ready() -> void:
	_zumbido = Sonidos.reproducir_bucle(&"zumbido_arcano", self, 0.0, radio_zumbido)
	if _zumbido:
		_zumbido.position = punto_zumbido
		# La distancia la pone `_oir()`, medida desde el caballero: el oyente es la cámara y aquí no vale.
		_zumbido.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		_zumbido.max_distance = 0.0
		_zumbido_db = _zumbido.volume_db
		_oir()
		if not activo:
			_zumbido.stop()  # el emisor arranca solo al entrar en el árbol: callado hasta que se active la vista
	_listo = true
	_fijar(ReglasArcano.existe(modo == Modo.SIN_TUNICA, false, activo))  # sin fundido: la escena empieza como está


## Una malla con el aspecto arcano propio (piedra espectral; `suelo`: losas, niebla debajo y fondo deformado).
func vestir(malla: MeshInstance3D, suelo := false) -> void:
	malla.material_override = _material(suelo)
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not _propias.has(malla):
		_propias.append(malla)


## ¿Está `quien` sobre suelo de este conjunto? Solo cuenta lo `CON_TUNICA` mientras algo de él se ve.
func pisa(quien: Node3D) -> bool:
	if modo != Modo.CON_TUNICA or progreso <= 0.0 or quien == null:
		return false
	var l := to_local(quien.global_position)
	return ReglasArcano.pisa(Vector2(l.x, l.z), l.y, huellas, y_suelo)


## ¿Hay alguien (el caballero o un enemigo) dentro de su huella, un poco ensanchada?
func ocupado() -> bool:
	for n in _personajes():
		var l := to_local(n.global_position)
		if l.y < y_suelo - 1.0 or l.y > y_suelo + ALTO_DENTRO:
			continue
		for h in huellas:
			if ReglasArcano.en_huella(Vector2(l.x, l.z), h, ReglasArcano.MARGEN_HUELLA):
				return true
	return false


func _process(delta: float) -> void:
	if _jugador == null:
		_buscar_jugador()
	var objetivo := _quiere
	if not objetivo and progreso > 0.0 and pisa(_jugador):
		objetivo = true  # no se esfuma bajo los pies de nadie
	var nuevo := ReglasArcano.avanzar(progreso, objetivo, delta, fundido)
	if nuevo != progreso:
		progreso = nuevo
		_aplicar()
	_actualizar_colision()
	_oir()


## El volumen del zumbido según lo lejos que esté el caballero.
func _oir() -> void:
	if _zumbido == null or not activo:
		return
	var f := 0.0
	if _jugador:
		f = ReglasArcano.volumen_zumbido(_jugador.global_position.distance_to(to_global(punto_zumbido)), radio_zumbido)
	_zumbido.volume_db = _zumbido_db + linear_to_db(maxf(f, 0.0001))


func _buscar_jugador() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	if _jugador == null:
		return
	_jugador.atuendo_cambiado.connect(_al_cambiar_atuendo)
	_jugador.equipo_cambiado.connect(_evaluar)
	_fijar(ReglasArcano.existe(modo == Modo.SIN_TUNICA, _con_tunica(), activo))  # la escena ya empezaba con ese equipo


func _al_cambiar_atuendo(_id: StringName) -> void:
	_evaluar()


func _con_tunica() -> bool:
	return _jugador != null and _jugador.equipo.vestimenta == Equipo.TUNICA


## Qué toca ahora; si cambia, arranca el fundido (con su sonido y sus señales).
func _evaluar() -> void:
	if _zumbido:
		if activo and not _zumbido.playing:
			_zumbido.play()
		elif not activo and _zumbido.playing:
			_zumbido.stop()
	var quiere := ReglasArcano.existe(modo == Modo.SIN_TUNICA, _con_tunica(), activo)
	if quiere == _quiere:
		return
	_quiere = quiere
	if quiere:
		Sonidos.reproducir(&"arcano_aparece", to_global(origen_barrido))
		revelado.emit()
		if modo == Modo.CON_TUNICA and anuncia_primera_vez and not EstadoJuego.vista_arcana_vista:
			EstadoJuego.vista_arcana_vista = true
			revelado_por_primera_vez.emit()
	elif progreso > 0.0:
		Sonidos.reproducir(&"arcano_desaparece", to_global(origen_barrido))


## Sin fundido: pone el conjunto ya en su estado final (arranque de la escena y recarga).
func _fijar(existe: bool) -> void:
	_quiere = existe
	progreso = 1.0 if existe else 0.0
	_aplicar()
	_poner_colision(ReglasArcano.con_colision(progreso))


## Enciende o apaga, según el fundido, la colisión del contenido; al reaparecer espera a que nadie esté dentro.
func _actualizar_colision() -> void:
	var toca := ReglasArcano.con_colision(progreso)
	if toca == con_colision:
		return
	if toca and ocupado():
		return  # lo que reaparece no choca con quien está dentro: espera a que salga
	_poner_colision(toca)


func _poner_colision(activa: bool) -> void:
	var cambio := activa != con_colision
	con_colision = activa
	contenido.process_mode = Node.PROCESS_MODE_INHERIT if activa else Node.PROCESS_MODE_DISABLED
	for n: Node in get_tree().get_nodes_in_group(&"interactuables"):
		if contenido.is_ancestor_of(n):
			(n as Interactuable).activo = activa
	if cambio:
		colision_cambiada.emit(activa)


func _aplicar() -> void:
	var origen := to_global(origen_barrido)
	for m in _materiales:
		m.set_shader_parameter(&"progreso", progreso)
		m.set_shader_parameter(&"origen", origen)
		m.set_shader_parameter(&"alcance", alcance_barrido)
	contenido.visible = progreso > 0.0
	var con_velo := progreso > 0.0 and progreso < 1.0
	if con_velo != _velo:
		_velo = con_velo
		for m: MeshInstance3D in contenido.find_children("*", "MeshInstance3D", true, false):
			if not _propias.has(m):
				m.material_overlay = _material(false) if con_velo else null


func _material(suelo: bool) -> ShaderMaterial:
	for m in _materiales:
		if (m.get_shader_parameter(&"suelo") as float) == (1.0 if suelo else 0.0):
			return m
	var m := ShaderMaterial.new()
	m.shader = Recursos.obtener(&"arcano_sombreador", func() -> Shader: return load(SOMBREADOR) as Shader) as Shader
	m.set_shader_parameter(&"suelo", 1.0 if suelo else 0.0)
	# El suelo compone él mismo el fondo (lo deforma): se pinta antes que los demás transparentes para no taparlos.
	m.render_priority = -1 if suelo else 0
	m.set_shader_parameter(&"progreso", progreso)
	m.set_shader_parameter(&"origen", to_global(origen_barrido) if is_inside_tree() else origen_barrido)
	m.set_shader_parameter(&"alcance", alcance_barrido)
	_materiales.append(m)
	return m


func _personajes() -> Array[Node3D]:
	var lista: Array[Node3D] = []
	if _jugador:
		lista.append(_jugador)
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		lista.append(e as Node3D)
	return lista
