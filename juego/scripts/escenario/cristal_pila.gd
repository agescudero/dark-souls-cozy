class_name CristalPila
extends Node
## El cristal drazgo que resurge en la pila tras vencer al mago negro (tutorial 04, ①–③; tarea t3-cristal-pila; SPEC en juego/tasks/).
## Hijo de `DerrotaMago`. Lleva todo lo que gira alrededor del cristal:
##   surgir        la tercera llamita llega a la pila y de ella sube el `CristalDrazgo` (×1,25, centro a 1,3 m); la pila pasa a cobalto;
##   antes del sombrero   examinarlo o golpearlo da `t3_bloqueo_salida`, el caballero se gira al sombrero y la cámara va y vuelve (sin control);
##   después       examinar da `t4_cristal_examinar`; la espada rebota y da `t4_cristal_acero` (como mucho cada 4 s);
##   estallar      una bola del bastón lo rompe: la onda cobalto corre por el suelo a 8 m/s y apaga cada sello al tocarlo, primero el de salida;
##   avisos        `t4_atuendo` al cerrar el panel del sombrero (fijo hasta el primer cambio de atuendo) y la pista de 30 s (`PistaCristal`).
## `al_recargar()` monta la pila según `EstadoJuego` (cristal ya surgido, o roto y la pila vacía).

signal cristal_listo  ## el cristal acabó de surgir: ya se puede examinar, golpear y fijar
signal cristal_roto  ## estalló (la onda ya corre)
signal sellos_apagados  ## el sello de salida ya está apagado: la salida está abierta

const ESCENA := "res://escenas/cristal_drazgo.tscn"
const ESCALA := 1.25
const ALTURA_CENTRO := 1.3  ## m
const ALCANCE_FIJADO := 12.0  ## m

@export_group("Aparición")
@export var t_surgir := 1.2  ## s que tarda en subir de la pila
@export var hundimiento := 0.9  ## m por debajo de su sitio de los que empieza a subir
@export var t_pila_cobalto := 1.2  ## s que tarda la luz de la pila en pasar a cobalto
@export_group("Vuelta al sombrero")
@export var t_giro := 0.4  ## s que tarda el caballero en girarse hacia el sombrero
@export var t_ida := 0.6  ## s que tarda la cámara en ir al sombrero
@export var t_quieta := 1.0  ## s quieta
@export var t_vuelta := 0.6  ## s que tarda en volver
@export var enfriamiento_vuelta := 6.0  ## s mínimos entre dos vueltas completas
@export_group("Avisos")
@export var t_acero := 4.0  ## s mínimos entre dos avisos del acero (y lo que dura)
@export var t_aviso_fijar := 8.0  ## s que dura `t4_fijar`
@export var t_pista := 30.0  ## s de cuenta de la pista
@export_group("Estallido")
@export var velocidad_onda := 8.0  ## m/s
@export var t_sellos := 1.2  ## s que tarda cada sello en apagarse
@export var t_pila_apagada := 0.8  ## s que tarda la pila en quedarse a oscuras
@export_group("Cámara al estallar")
@export var t_cam_ida := 0.8  ## s que tarda la cámara en irse a las llamas de la salida
@export var t_cam_quieta := 0.6  ## s que se queda mirando la salida ya apagada
@export var t_cam_vuelta := 0.8  ## s que tarda en volver al caballero

var combate: CombateMagoNegro
var cristal: CristalDrazgo
var pista := PistaCristal.new()
var vueltas := 0  ## vueltas completas al sombrero (las cuenta el piloto)
var mensajes_vuelta := 0  ## veces que ha salido `t3_bloqueo_salida` por el cristal (las cuenta el piloto)
var avisos_acero := 0  ## veces que ha salido `t4_cristal_acero` (las cuenta el piloto)
var avisos_pista := 0  ## veces que ha tocado la pista (las cuenta el piloto)
var tipo_pista: StringName = &""  ## la última pista que tocó
var onda: OndaCristal
var cambio_atuendo_visto := false  ## ya cambió de atuendo desde que se cerró el panel
var en_vuelta := false  ## la vuelta al sombrero está en curso

var _t_vuelta := 0.0
var _t_acero := 0.0
var _mostrar_atuendo := false  ## `t4_atuendo` se queda en pantalla hasta el primer cambio
var _pista_activa := false


func _ready() -> void:
	pista.segundos = t_pista


# --- Surgir --------------------------------------------------------------------------------------------

## La tercera llamita llegó a la pila (⑩ → ①): de ella resurge el cristal. En la recarga (`animar` falso) ya está arriba.
func surgir(animar: bool) -> void:
	if is_instance_valid(cristal):
		return
	var escena := load(ESCENA) as PackedScene
	cristal = escena.instantiate() as CristalDrazgo
	cristal.name = "CristalPila"
	cristal.escala = ESCALA
	cristal.altura_centro = ALTURA_CENTRO
	cristal.alcance_fijado = ALCANCE_FIJADO
	cristal.interactuable = true
	cristal.texto_clave = &"t4_examinar"
	cristal.periodo_pulso = MapaCamaraAtmosfera.LATIDO_CRISTAL
	cristal.position = combate.punto(MapaCamara.PILA)
	combate.add_child(cristal)
	cristal.examinado.connect(_al_examinar)
	cristal.golpeado_con_acero.connect(_al_acero)
	cristal.roto.connect(_al_romper)
	cristal.listo.connect(func() -> void: cristal_listo.emit())
	var atm := _atmosfera()
	if animar:
		cristal.surgir(t_surgir, hundimiento)
		Sonidos.reproducir(&"cristal_surge", cristal.global_position + Vector3.UP * ALTURA_CENTRO)
		if atm:
			atm.pila_cobalto(t_pila_cobalto)
	else:
		cristal_listo.emit()
		if atm:
			atm.pila_cobalto(0.01)


func _atmosfera() -> AtmosferaCamara:
	var tramo := combate.get_parent() as TramoCamara
	return tramo.atmosfera if tramo else null


# --- El sombrero primero --------------------------------------------------------------------------------

func _al_examinar(_quien: Node3D) -> void:
	if not EstadoJuego.sombrero_inspeccionado:
		_vuelta_al_sombrero()
	elif combate.interfaz:
		combate.interfaz.mostrar_mensaje_narrativo(tr(&"t4_cristal_examinar"))


func _al_acero() -> void:
	if not EstadoJuego.sombrero_inspeccionado:
		_vuelta_al_sombrero()
		return
	if _t_acero > 0.0:
		return
	_t_acero = t_acero
	avisos_acero += 1
	if combate.interfaz:
		combate.interfaz.mostrar_aviso(tr(&"t4_cristal_acero"), t_acero)


## Antes de inspeccionar el sombrero: el mensaje siempre; el giro y la vuelta de la cámara, solo si han pasado 6 s de la anterior.
func _vuelta_al_sombrero() -> void:
	var j := combate.jugador
	var ins := (get_parent() as DerrotaMago).inspeccion
	if combate.interfaz:
		combate.interfaz.mostrar_mensaje_narrativo(tr(&"t3_bloqueo_salida"))
		mensajes_vuelta += 1
	var sombrero := combate.mago.sombrero() if is_instance_valid(combate.mago) else null
	if _t_vuelta > 0.0 or en_vuelta or not sombrero or not j or not j.esta_vivo() or not j.con_control() or (ins and ins.en_ritual):
		return
	_t_vuelta = enfriamiento_vuelta
	en_vuelta = true
	vueltas += 1
	j.tomar_control()
	var cam := combate.camara
	var hacia := (sombrero.global_position - j.global_position) * Vector3(1, 0, 1)
	var t := 0.0
	while t < t_giro and hacia.length() > 0.1:
		j.girar_hacia(hacia, 14.0, get_physics_process_delta_time())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	if cam and is_instance_valid(sombrero):
		cam.enfocar(sombrero.global_position, t_ida)
	await esperar(t_ida + t_quieta)
	if cam:
		cam.volver_al_jugador(t_vuelta)
	await esperar(t_vuelta)
	en_vuelta = false
	if is_instance_valid(j) and j.esta_vivo() and not (ins and ins.en_ritual):
		j.devolver_control()


# --- Estallar -------------------------------------------------------------------------------------------

## El cristal estalló (ya ha hecho su fogonazo, la pausa de golpe y las esquirlas): onda, sellos y pila a oscuras.
func _al_romper() -> void:
	EstadoJuego.cristal_pila_roto = true
	_mostrar_atuendo = false
	_pista_activa = false
	var centro := combate.to_global(combate.punto(MapaCamara.PILA))
	var atm := _atmosfera()
	if atm:
		atm.pila_apagada(t_pila_apagada)
	onda = OndaCristal.new()
	onda.name = "OndaCristal"
	onda.velocidad = velocidad_onda
	combate.get_parent().add_child(onda)
	onda.global_position = centro + Vector3.UP * 0.05
	Sonidos.reproducir(&"onda_cristal", centro, 0.0)
	if combate.interfaz and _atuendo_en_pantalla():
		combate.interfaz.ocultar_aviso()
	cristal_roto.emit()
	_apagar_sello(combate.sello_salida, true)
	_apagar_sello(combate.sello_entrada, false)
	_asomar_a_la_salida()


## La cámara se va a las llamas de la salida (sin quitar el control), las ve retirarse y vuelve al caballero. Si no hay cámara, no hace nada.
func _asomar_a_la_salida() -> void:
	var cam := combate.camara
	if cam == null:
		return
	var sello := combate.sello_salida
	cam.enfocar(sello.global_position, t_cam_ida)
	var b := combate.to_global(combate.punto(MapaCamara.PILA))
	var d := Vector2(sello.global_position.x - b.x, sello.global_position.z - b.z).length()
	await esperar(d / velocidad_onda + t_sellos + t_cam_quieta)
	if is_instance_valid(cam):
		cam.volver_al_jugador(t_cam_vuelta)


## Cada sello se apaga cuando le toca la onda: su distancia a la pila entre la velocidad.
func _apagar_sello(sello: SelloBrasas, es_la_salida: bool) -> void:
	var a := sello.global_position
	var b := combate.to_global(combate.punto(MapaCamara.PILA))
	var d := Vector2(a.x - b.x, a.z - b.z).length()
	await esperar(d / velocidad_onda)
	sello.apagar_al_centro(t_sellos)
	if es_la_salida:
		Sonidos.reproducir(&"fuego_explota", sello.global_position, -8.0)
		await esperar(t_sellos)
		sellos_apagados.emit()


# --- Avisos y pista ---------------------------------------------------------------------------------------

## El panel del sombrero se cerró (②): `t4_atuendo` hasta el primer cambio, y empieza la cuenta de la pista.
func al_cerrar_panel() -> void:
	if EstadoJuego.cristal_pila_roto:
		return
	_mostrar_atuendo = true
	_empezar_pista()
	var j := combate.jugador
	if j and not j.atuendo_cambiado.is_connected(_al_cambiar_atuendo):
		j.atuendo_cambiado.connect(_al_cambiar_atuendo, CONNECT_ONE_SHOT)


func _empezar_pista() -> void:
	pista.segundos = t_pista
	pista.reiniciar()
	_pista_activa = true


func _al_cambiar_atuendo(_id: StringName) -> void:
	cambio_atuendo_visto = true
	_mostrar_atuendo = false
	if combate.interfaz and _atuendo_en_pantalla():
		combate.interfaz.ocultar_aviso()


func _atuendo_en_pantalla() -> bool:
	return combate.interfaz != null and IconosEntrada.formatear(tr(&"t4_atuendo")) in combate.interfaz.aviso_visible()


func _process(delta: float) -> void:
	_t_vuelta = maxf(_t_vuelta - delta, 0.0)
	_t_acero = maxf(_t_acero - delta, 0.0)
	var j := combate.jugador
	var interfaz := combate.interfaz
	if not j or not interfaz or EstadoJuego.cristal_pila_roto:
		return
	if _mostrar_atuendo and j.con_control() and not interfaz.panel_abierto() and interfaz.aviso_visible() == "":
		interfaz.mostrar_aviso(tr(&"t4_atuendo"), 3600.0)  # fijo: se retira al cambiar de atuendo
	if _pista_activa and j.esta_vivo():
		var local := combate.to_local(j.global_position)
		var dentro := MapaCamara.zona_en(Vector2(local.x, local.z)) != &""
		var que := pista.avanzar(delta, dentro, PistaCristal.pisa_arcano(get_tree(), j), false, cambio_atuendo_visto)
		if que != &"":
			_dar_pista(que)


func _dar_pista(que: StringName) -> void:
	avisos_pista += 1
	tipo_pista = que
	var interfaz := combate.interfaz
	if que == PistaCristal.PISTA_FIJAR:
		interfaz.mostrar_aviso(tr(&"t4_fijar"), t_aviso_fijar)
	else:
		interfaz.mostrar_aviso(tr(&"t4_atuendo"), 3600.0)


# --- Recarga (§5.7) ---------------------------------------------------------------------------------------

## Monta la pila según `EstadoJuego`: cristal ya surgido y la pila cobalto, o roto y vacía. Con el sombrero ya hecho y el cristal entero,
## la pista empieza a contar otra vez (y `t4_atuendo` no se repite: solo sale tras cerrar el panel o en la pista).
func al_recargar() -> void:
	if EstadoJuego.cristal_pila_roto:
		var atm := _atmosfera()
		if atm:
			atm.pila_apagada(0.01)
		return
	surgir(false)
	if EstadoJuego.sombrero_inspeccionado:
		_empezar_pista()
		var j := combate.jugador
		if j and not j.atuendo_cambiado.is_connected(_al_cambiar_atuendo):
			j.atuendo_cambiado.connect(_al_cambiar_atuendo, CONNECT_ONE_SHOT)


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
