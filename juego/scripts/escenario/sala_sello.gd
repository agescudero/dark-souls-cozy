class_name SalaSello
extends Node3D
## La sala del sello (tutorial 04, ⑦–⑨; tarea t4-sala-sello; SPEC en juego/tasks/). Hija de `TramoSello`; reúne el puzle: la puerta grande
## (`PuertaDrazga`, que ya trae su sello partido), los dos cristales altos CO y CE sobre sus pedestales, un `HiloLuz` de cada uno a su mitad
## del sello y el anillo vedado de 0,9 m alrededor de cada plinto.
##   leer la puerta   `t4_puerta_sellada`; la primera vez arranca la cuenta de 60 s (`PistaSello`): sin fijar ningún cristal, sale `t4_fijar`;
##   romper un cristal   su hilo se recoge, su mitad del sello se apaga, la puerta cede 5 cm y el otro cristal se intensifica (orden libre);
##   romper el segundo   pausa, el sello se deshace y la losa se hunde con dos atascos, con la cámara asomándose a ella (sin quitar el control).
## Se monta según `EstadoJuego` (recarga, §5.7): cristal roto = ni cristal ni hilo y su mitad apagada; puerta abierta = hundida y sin sello.

signal puerta_abierta  ## la losa terminó de hundirse
signal cristal_roto(lado: int)

enum Lado { OESTE, ESTE }  ## coinciden con SelloPuerta.Lado (IZQ = oeste: visto desde la sala, mirando al norte)

const ESCENA := "res://escenas/cristal_drazgo.tscn"
const ESCALA := 1.0
const ALTURA_CENTRO := 3.6  ## m
const ALCANCE_FIJADO := 14.0  ## m
const MARGEN_PLINTO := 0.9  ## m entre el plinto y la cara interior del muro invisible (más cerca, la bola fijada revienta contra el plinto: medido)
const GROSOR_VEDADO := 0.2  ## m del muro invisible (fino: el caballero solo lo toca por fuera)
const ALTO_BORDILLO := 0.2  ## m
const LADO_PLINTO := 2.4  ## m
const RADIO_LEER := 1.8  ## m del interactuable de la puerta

@export_group("Cristales")
@export var t_hilo := 0.4  ## s que tarda el hilo en recogerse
@export var t_mitad := 0.6  ## s que tarda una mitad del sello en apagarse
@export var cm_estremece := 5.0  ## cm que cede la puerta por cada cristal
@export var t_estremece := 0.6  ## s que tarda en ceder
@export_group("Apertura")
@export var t_pausa := 0.6  ## s entre el segundo cristal y el sello que se deshace
@export var t_deshacer := 1.0  ## s que tarda el sello en deshacerse
@export var t_hundir := 7.0  ## s de movimiento de la losa (sin contar los atascos)
@export var atascos: Array = [[0.3, 0.5], [0.65, 0.7]]  ## [fracción, pausa] de cada atasco
@export var peso_camara := 0.5  ## cuánto se deja llevar la cámara hacia la puerta
@export var t_camara_ida := 1.0  ## s que tarda la cámara en asomarse
@export var t_camara_vuelta := 1.2  ## s que tarda en volver al caballero
@export_group("Pista")
@export var t_pista := 60.0  ## s desde la primera lectura de la puerta
@export var t_aviso_fijar := 8.0  ## s que dura `t4_fijar`

var puerta: PuertaDrazga  ## la pone `TramoSello` antes de añadirme
var cristales: Array[CristalDrazgo] = [null, null]  ## [oeste, este]; null si ya está roto
var hilos: Array[HiloLuz] = [null, null]
var sello: SelloPuerta
var interactuable: Interactuable
var pista := PistaSello.new()
var lecturas := 0  ## veces que se ha leído la puerta (las cuenta el piloto)
var avisos_pista := 0  ## veces que ha tocado la pista (las cuenta el piloto)
var abriendose := false  ## la secuencia de apertura está en curso o ya terminó
var vedados: Array[StaticBody3D] = []

var _fijado_visto := false
var _roto: Array[bool] = [false, false]
var _camara_asomada := false


func _ready() -> void:
	pista.segundos = t_pista
	sello = SelloPuerta.new()
	sello.name = "Sello"
	add_child(sello)
	sello.global_position = puerta.centro_sello.global_position
	sello.montar(puerta.sello_izq, puerta.sello_der)
	_roto = [EstadoJuego.cristal_sello_oeste_roto, EstadoJuego.cristal_sello_este_roto]
	if EstadoJuego.puerta_sello_abierta or (_roto[0] and _roto[1]):
		_montar_abierta()
		return
	for lado: int in 2:
		_vedar(lado)
		if _roto[lado]:
			sello.apagar_mitad(lado, 0.0)
		else:
			_crear_cristal(lado)
	if _roto[0] != _roto[1]:
		_intensificar(1 if _roto[0] else 0)
	_poner_interactuable()


## Recarga con la puerta ya abierta (o con los dos cristales rotos): sin cristales, sin sello y la losa hundida.
func _montar_abierta() -> void:
	EstadoJuego.cristal_sello_oeste_roto = true
	EstadoJuego.cristal_sello_este_roto = true
	EstadoJuego.puerta_sello_abierta = true
	abriendose = true
	sello.deshacer_ya()
	puerta.abrir_ya()


func punto_cristal(lado: int) -> Vector3:
	var c: Vector2 = MapaSello.PEDESTALES[lado][0]
	return Vector3(c.x, MapaSello.altura(c), c.y)


func _crear_cristal(lado: int) -> void:
	var c := (load(ESCENA) as PackedScene).instantiate() as CristalDrazgo
	c.name = "CristalOeste" if lado == Lado.OESTE else "CristalEste"
	c.escala = ESCALA
	c.altura_centro = ALTURA_CENTRO
	c.alcance_luz = MapaSelloAtmosfera.ALCANCE_LUZ_CRISTAL
	c.alcance_fijado = ALCANCE_FIJADO
	c.interactuable = false
	c.periodo_pulso = 2.0
	c.position = punto_cristal(lado)
	add_child(c)
	cristales[lado] = c
	c.roto.connect(_al_romper.bind(lado))
	var h := HiloLuz.new()
	h.name = "HiloOeste" if lado == Lado.OESTE else "HiloEste"
	h.unir(c.punto_fijado(), puerta.centro_sello.global_position)
	add_child(h)
	hilos[lado] = h


## Un borde bajo de piedra (solo se ve) y, justo en él, un muro invisible fino (capa LIMITES: lo atraviesan los proyectiles, no el caballero) a 0,9 m del plinto. Más cerca la bola nace dentro del plinto
## o lo roza y su explosión no llega al cristal (ver MuestraCristal y tasks/fijar-blancos/SPEC.md).
func _vedar(lado: int) -> void:
	_vedar_en(punto_cristal(lado))


func _vedar_en(c: Vector3) -> void:
	var lado_v := LADO_PLINTO + 2.0 * MARGEN_PLINTO
	var d := lado_v * 0.5 + GROSOR_VEDADO * 0.5
	for s: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		_caja_vedada(c + s * d + Vector3(0, 1.5, 0), Vector3(lado_v + 2.0 * GROSOR_VEDADO, 3, GROSOR_VEDADO))
	for s: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		_caja_vedada(c + s * d + Vector3(0, 1.5, 0), Vector3(GROSOR_VEDADO, 3, lado_v))
	_bordillo(c, lado_v)


## El borde bajo de piedra que dibuja hasta dónde se llega (0,2 m de alto, 0,3 de ancho, sin choque: el choque es el muro invisible).
func _bordillo(c: Vector3, lado_v: float) -> void:
	var ancho := GROSOR_VEDADO + 0.1
	var mitad := lado_v * 0.5 - 0.1 + ancho * 0.5  # centro de cada tramo, desde el centro del pilar
	var tramos: Array[Array] = [[Vector3(0, 0, 1), Vector3(lado_v + 2.0 * ancho, ALTO_BORDILLO, ancho)], [Vector3(0, 0, -1), Vector3(lado_v + 2.0 * ancho, ALTO_BORDILLO, ancho)],
			[Vector3(1, 0, 0), Vector3(ancho, ALTO_BORDILLO, lado_v)], [Vector3(-1, 0, 0), Vector3(ancho, ALTO_BORDILLO, lado_v)]]
	for t in tramos:
		var tam: Vector3 = t[1]
		var mi := MeshInstance3D.new()
		mi.name = "Bordillo"
		mi.mesh = Recursos.obtener(StringName("bordillo_sello_%d_%d" % [roundi(tam.x * 100), roundi(tam.z * 100)]), func() -> BoxMesh:
			var m := BoxMesh.new()
			m.size = tam
			return m)
		mi.material_override = KitDrazgo.material("drazgo_verde_osc")
		mi.position = c + (t[0] as Vector3) * mitad + Vector3(0, ALTO_BORDILLO * 0.5, 0)
		add_child(mi)


func _caja_vedada(donde: Vector3, tam: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Vedado"
	cuerpo.collision_layer = Capas.LIMITES
	cuerpo.collision_mask = 0
	cuerpo.position = donde
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	cuerpo.add_child(col)
	add_child(cuerpo)
	vedados.append(cuerpo)


func _poner_interactuable() -> void:
	interactuable = Interactuable.new()
	interactuable.name = "LeerPuerta"
	interactuable.texto_clave = &"t4_abrir"
	interactuable.altura_aviso = 1.0
	interactuable.radio = RADIO_LEER
	interactuable.interactuado.connect(func(_quien: Node3D) -> void: leer_puerta())
	add_child(interactuable)
	interactuable.global_position = puerta.global_position + Vector3(0, 0, 1.3)


## «Un conjuro poderoso sella la puerta.» La primera vez arranca la cuenta de la pista.
func leer_puerta() -> void:
	if abriendose:
		return
	lecturas += 1
	pista.empezar()
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if interfaz:
		interfaz.mostrar_mensaje_narrativo(tr(&"t4_puerta_sellada"))


func _process(delta: float) -> void:
	for lado: int in 2:
		var c := cristales[lado]
		if is_instance_valid(c):
			if c.fijado_alguna_vez:
				_fijado_visto = true
			# Cada mitad del sello late con su cristal (y se intensifica con él).
			sello.set(&"periodo_izq" if lado == Lado.OESTE else &"periodo_der", c.periodo_actual())
			sello.set(&"brillo_izq" if lado == Lado.OESTE else &"brillo_der", c.brillo_base())
	if pista.avanzar(delta, _fijado_visto, puerta.esta_abierta or abriendose):
		avisos_pista += 1
		var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
		if interfaz:
			interfaz.mostrar_aviso(tr(&"t4_fijar"), t_aviso_fijar)


func _al_romper(lado: int) -> void:
	if _roto[lado]:
		return
	_roto[lado] = true
	_fijado_visto = true
	cristales[lado] = null
	if lado == Lado.OESTE:
		EstadoJuego.cristal_sello_oeste_roto = true
	else:
		EstadoJuego.cristal_sello_este_roto = true
	if hilos[lado]:
		hilos[lado].recoger(t_hilo)
		hilos[lado] = null
	sello.apagar_mitad(lado, t_mitad)
	puerta.estremecer(cm_estremece, t_estremece)
	cristal_roto.emit(lado)
	if _roto[0] and _roto[1]:
		_abrir()
	else:
		_intensificar(1 - lado)


## El que queda brilla más, late cada 1,0 s, zumba más y su hilo engorda ×1,5.
func _intensificar(lado: int) -> void:
	var c := cristales[lado]
	if not is_instance_valid(c):
		return
	c.intensificar()
	if hilos[lado]:
		hilos[lado].engordar(c.hilo_intensidad)


## El segundo cristal ha caído: pausa, el sello se deshace y la losa se hunde; la cámara se asoma sin quitar el control.
func _abrir() -> void:
	abriendose = true
	if interactuable:
		interactuable.activo = false
	var camara := get_tree().get_first_node_in_group(&"camara") as CamaraIso
	if camara:
		camara.enfocar(puerta.global_position + Vector3.UP * (puerta.tam.y * 0.5), t_camara_ida, peso_camara)
		_camara_asomada = true
	await esperar(t_pausa)
	sello.deshacer(t_deshacer)
	await esperar(t_deshacer)
	puerta.abrir_con_atascos(t_hundir, atascos)
	await puerta.abierta
	EstadoJuego.puerta_sello_abierta = true
	if _camara_asomada and is_instance_valid(camara):
		camara.volver_al_jugador(t_camara_vuelta)
	_camara_asomada = false
	puerta_abierta.emit()


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished


## Abierta de golpe (avance «mirador» y tecla F9): sin cristales ni hilos, el sello fuera y la losa hundida. Deja los indicadores como si se hubiera jugado.
func abrir_ya() -> void:
	for lado: int in 2:
		if is_instance_valid(cristales[lado]):
			cristales[lado].queue_free()
		cristales[lado] = null
		if is_instance_valid(hilos[lado]):
			hilos[lado].queue_free()
		hilos[lado] = null
	_roto = [true, true]
	if interactuable:
		interactuable.activo = false
	_montar_abierta()
