class_name TramoRuinasMagos
extends Node3D
## El combate de la sala del foso (⑱, tarea t2-sala-foso): reparte los turnos de los magos que quedan tras la cinemática
## con un DirectorDisparos, enseña y recuerda cómo se devuelve el fuego y mantiene la cámara de lejos mientras quede
## alguno. Lo crea y lo pone en marcha SecuenciaFoso, que es quien tiene a los magos (preparar()).
##
## El director corre solo con el caballero vivo, en «t2_foso» y habiendo cruzado la línea de entrada en esta vida; se
## pausa si muere, se cae o sale a la antesala.

const AVISO_SIN_FIN := 3600.0  ## s: el aviso de devolver se queda hasta que se quita
const ZONA := &"t2_foso"

@export var intervalos := PackedFloat32Array([1.8, 2.0, 2.4])  ## s entre bolas con 1, 2 y 3 magos vivos
@export var pausa_devolucion := 1.0  ## s de calma tras cada bola devuelta
@export var t_primera_bola := 1.5  ## s desde que vuelve el control hasta que sale la primera bola
@export var t_espera_rescate := 1.5  ## s sin conjurar tras el rescate del foso
@export var t_espera_entrada := 1.0  ## s hasta el primer conjuro al volver a entrar
@export var t_aviso_devolver := 10.0  ## s que se queda «t2_devolver» si no se devuelve ninguna
@export var t_recordatorio := 4.0  ## s que se queda «t2_devolver_recordatorio»

var director: DirectorDisparos
var recordatorio := RecordatorioDevolucion.new()
var cruzado := false  ## ha cruzado la línea de entrada en esta vida
var aviso: StringName = &""  ## clave del texto que este combate tiene en pantalla (&"" si ninguno)
var recordatorios := 0  ## veces que ha salido el recordatorio (lo cuenta el piloto)

var _jugador: Jugador
var _interfaz: Interfaz
var _encuadre: EncuadreZona
var _listo := false
var _corriendo := false
var _sosteniendo := false
var _espera := 0.0
var _t_aviso := 0.0


func _ready() -> void:
	director = DirectorDisparos.new()
	director.name = "Director"
	director.intervalos_por_vivos = intervalos
	director.adelanto = 0.0
	add_child(director)
	_espera = t_espera_entrada


## Pone en marcha el combate con estos magos (ya fuera de guion). «recien»: acaba de terminar la cinemática, con el
## caballero dentro: la primera bola sale a su tiempo y se enseña a devolverla.
func preparar(magos: Array[EsqueletoMago], jugador: Jugador, interfaz: Interfaz, encuadre: EncuadreZona,
		recien: bool) -> void:
	_jugador = jugador
	_interfaz = interfaz
	_encuadre = encuadre
	for m in magos:
		director.registrar(m)
		m.bola_lanzada.connect(_al_lanzar)
	_jugador.murio.connect(_al_morir)
	_jugador.reaparecio.connect(_al_reaparecer)
	_listo = true
	if recien:
		cruzado = true
		# El director pide el conjuro; la bola sale EsqueletoMago.F_SOLTAR fotogramas después.
		_espera = maxf(t_primera_bola - EsqueletoMago.F_SOLTAR / Personaje.FPS, 0.0)
		_poner_aviso(&"t2_devolver", AVISO_SIN_FIN)
		_t_aviso = t_aviso_devolver


func apagar() -> void:
	_listo = false
	director.pausar()
	_corriendo = false
	_quitar_aviso()
	_sostener(false)


func _physics_process(delta: float) -> void:
	if not _listo:
		return
	var vivo := _jugador.esta_vivo()
	var zona: StringName = get_tree().get_first_node_in_group(&"mapa").call(&"zona_en", _jugador.global_position)
	if not cruzado and vivo and _jugador.con_control() and zona == ZONA and _pasada_la_linea():
		cruzado = true
	var quedan := director.vivos() > 0
	var debe := cruzado and vivo and _jugador.con_control() and zona == ZONA and quedan
	if debe != _corriendo:
		_corriendo = debe
		if debe:
			director.activar(DirectorDisparos.Modo.TURNOS, _espera)
			_espera = t_espera_entrada
		else:
			director.pausar()
	_sostener(cruzado and quedan)
	_vigilar_aviso(delta)


func _pasada_la_linea() -> bool:
	var local := to_local(_jugador.global_position)
	return local.x >= MapaRuinas.FOSO_TRIGGER_X


func _sostener(activo: bool) -> void:
	if _encuadre and activo != _sosteniendo:
		_sosteniendo = activo
		_encuadre.sostener(activo)


func _al_lanzar(bola: BolaFuego) -> void:
	bola.resuelta.connect(_al_resolver)


func _al_resolver(resultado: StringName) -> void:
	recordatorio.anotar(resultado)
	if resultado == Golpe.PARRY:
		director.retrasar(pausa_devolucion)
		if aviso == &"t2_devolver":
			_quitar_aviso()


func _vigilar_aviso(delta: float) -> void:
	if aviso != &"":
		_t_aviso -= delta
		if _t_aviso <= 0.0:
			if aviso == &"t2_devolver":
				_quitar_aviso()
			else:
				aviso = &""  # el recordatorio se va solo
		return
	if recordatorio.toca() and _corriendo:
		recordatorio.reiniciar()
		recordatorios += 1
		_poner_aviso(&"t2_devolver_recordatorio", t_recordatorio)
		_t_aviso = t_recordatorio


func _poner_aviso(clave: StringName, segundos: float) -> void:
	aviso = clave
	_interfaz.mostrar_aviso(tr(clave), segundos)


func _quitar_aviso() -> void:
	if aviso != &"" and _interfaz:
		_interfaz.ocultar_aviso()
	aviso = &""


func _al_morir() -> void:
	cruzado = false
	director.pausar()
	_corriendo = false
	_espera = t_espera_entrada
	_quitar_aviso()
	for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
		if n is BolaFuego:
			n.queue_free()


func _al_reaparecer(revivido: bool) -> void:
	if not revivido:
		director.pausar()
		_corriendo = false
		_espera = t_espera_rescate
