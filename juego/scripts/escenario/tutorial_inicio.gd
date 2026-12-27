class_name TutorialInicio
extends Node3D
## Tutorial, del despertar a la salida del campamento (beats ① ② ③; ver juego/tasks/tutorial-v1/SPEC.md). Lo crea
## NivelTutorial. (El pergamino de ⑦ se quitó en la tarea mejora-tutorial: el aviso de atacar sale al alzarse el
## esqueleto del claro, en TutorialCombate.)
##   ① Despertar (tarea animacion-despertar): cinemática de ≈ 16 s, una vez por partida y sin poder saltarla. Fundido
##      desde negro y toma de cámara desde la hoguera; el caballero, tendido y sin arma ni escudo, despierta, se levanta
##      con dificultad, cojea 2 m hacia la hoguera con la mano en el hombro, mira a los caídos, niega con la cabeza y
##      queda en su pose normal. Con barras de cine; al acabar recupera el control y sale «{mover} Moverse».
##   ② Recoger: espada y escudo en el suelo junto a un cuerpo (copias de las mallas del caballero), con haz de luna y
##      destello; al interactuar se equipan.
##   ③ Salida: cruzar desarmado la salida del campamento le para, le hace retroceder 1 m y avisa.
## Los textos salen de datos/textos.csv con tr(): aquí no se escribe ningún texto visible.


@export_group("① Despertar")
@export var t_fundido := 2.0  ## s del fundido desde negro
@export var t_toma := 6.0  ## s de la toma de cámara hasta el encuadre normal (se abre mientras despierta)
@export var toma_alto := 4.5  ## m visibles al empezar la toma (más cerca que el encuadre normal, 8,5)
@export var toma_inclinacion := 58.0  ## grados al empezar la toma (más alta que la normal, 35)
@export var t_tendido := 2.0  ## s inmóvil (con el fundido) antes de despertar
@export var velocidad_cojera := 0.6  ## m/s al cojear hacia la hoguera
@export var metros_cojera := 2.0  ## m que anda cojeando, hacia la hoguera
@export var t_barras_fuera := 0.5  ## s antes del final en que se retiran las barras de cine
@export var t_aviso_mover := 4.0
@export var metros_aviso_mover := 2.0  ## andados estos metros, el aviso de mover se va

@export_group("② Recoger")
@export var t_bloqueo_recoger := 1.2  ## s sin control al recoger
@export var t_pose_guardia := 0.4  ## s de escudo alzado tras recoger, para que se vea

@export_group("③ Salida")
@export var retroceso := 1.0  ## m que retrocede por debajo de la línea
@export var t_retroceso := 0.4
@export var largo_salida := 6.0  ## m de largo de la línea de la salida

const HOGUERA := Vector2(12, 37)
## Las armas, del lado del cuerpo que da a la cámara (que mira hacia el noroeste): detrás del cuerpo no se verían.
const ARMAS := Vector2(14.65, 38.3)  ## donde flota el aviso de recoger, entre la espada y el escudo
const ESPADA_SUELO := [Vector2(13.95, 38.55), -98.0]  ## empuñadura y giro (la hoja, hacia el este)
const ESCUDO_SUELO := [Vector2(15.3, 37.95), 25.0]

## Fotograma (24 fps) en que acaba cada clip del despertar: uno menos que sus claves (ver animaciones_v3.py).
const F_DESPERTAR := 95.0
const F_LEVANTARSE := 95.0
const F_COJEAR := 36.0  ## el ciclo de la cojera: se repite a mano mientras anda
const F_LAMENTAR := 71.0
## Fases de la cinemática, en orden.
enum Fase { NINGUNA, TENDIDO, DESPERTAR, LEVANTARSE, COJEAR, LAMENTAR }

var recogido := false  ## ya recogió las armas: la salida ③ queda libre para siempre
var fase := Fase.NINGUNA  ## en qué punto está la cinemática del despertar

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso
var _armas: Node3D
var _omitido := false
var _t_cine := 0.0  ## s desde que empezó la cinemática
var _barras_fuera := false
var _vigilar_mover := false
var _t_mover := 0.0
var _desde_mover := Vector3.ZERO
var _retrocediendo := false


func _ready() -> void:
	_armas = _armas_en_el_suelo()
	_empezar.call_deferred()  # el jugador, la cámara y la interfaz aún no están listos


func _buscar() -> void:
	if _jugador:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	_jugador.levantado.connect(_al_levantarse)


func _empezar() -> void:
	var nivel := get_tree().get_first_node_in_group(&"nivel") as NivelPorTramos
	if nivel and nivel.por_partes:
		await nivel.completado  # nada suena ni se mueve mientras se ve la pantalla de carga
	_buscar()
	if _omitido:
		return
	_jugador.equipo.empezar_sin_armas()
	_jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)  # aplica el aspecto: sin espada ni escudo
	var b02: Vector2 = MapaTutorial.BEATS[&"B02"]
	_jugador.orientar(Vector3(b02.x, 0, b02.y) - _jugador.global_position)
	_jugador.modelo.rotation.y = _jugador.mirada
	if EstadoJuego.despertar_visto:
		return  # ya despertó en esta partida (p. ej. se recarga la escena): de pie, sin cinemática
	EstadoJuego.despertar_visto = true
	_jugador.guion.tumbar()
	_interfaz.poner_negro(1.0)
	_interfaz.fundido(0.0, t_fundido)
	_interfaz.cine().barras(true)
	_camara.toma_desde(Vector3(HOGUERA.x, MapaTutorial.altura_pisable(HOGUERA) + 0.45, HOGUERA.y),
			toma_alto, toma_inclinacion, t_toma)
	fase = Fase.TENDIDO
	_t_cine = 0.0
	_barras_fuera = false
	Sonidos.reproducir(&"despertar_respira")


## Para los guiones del piloto que no prueban el principio: de pie, armado, sin fundido ni toma de cámara.
func omitir() -> void:
	_omitido = true
	_buscar()
	if fase != Fase.NINGUNA:
		fase = Fase.NINGUNA
		_interfaz.cine().barras(false)
	if _jugador.guion.esta_tendido() or not _jugador.con_control():
		_jugador.devolver_control()
	_recoger_sin_escena()
	_interfaz.poner_negro(0.0)
	_camara.cortar_toma()


func _physics_process(delta: float) -> void:
	if not _jugador:
		return
	if fase != Fase.NINGUNA:
		_avanzar_cine(delta)
	if _vigilar_mover:
		_t_mover += delta
		if _jugador.global_position.distance_to(_desde_mover) >= metros_aviso_mover:
			_interfaz.ocultar_aviso()
			_vigilar_mover = false
		elif _t_mover > t_aviso_mover + 0.7:
			_vigilar_mover = false
	if not recogido and not _retrocediendo and _jugador.con_control() and _cruza_salida():
		_no_puedo_seguir()


# --- ① La cinemática del despertar ----------------------------------------------------------------

## Sonidos de la cinemática: [fase, fotograma del clip, evento, dB extra].
const SONIDOS_CINE := [
	[Fase.DESPERTAR, 24.0, &"despertar_quejido", 0.0],
	[Fase.DESPERTAR, 60.0, &"despertar_respira", 0.0],
	[Fase.LEVANTARSE, 18.0, &"guardar_armas", -8.0],  # el roce de la armadura al apoyarse
	[Fase.LEVANTARSE, 34.0, &"despertar_quejido", 0.0],
	[Fase.LEVANTARSE, 46.0, &"despertar_respira", 0.0],
	[Fase.LEVANTARSE, 66.0, &"despertar_quejido", -2.0],
	[Fase.LEVANTARSE, 80.0, &"guardar_armas", -8.0],
	[Fase.LAMENTAR, 34.0, &"despertar_respira", -2.0],  # el suspiro al negar
]
## Fotogramas del ciclo de la cojera en que apoya un pie (el paso largo y el corto).
const PASOS_COJERA := [1.0, 19.0]

var _f_prev := 0.0  ## fotograma del clip en el fotograma de física anterior


## Un fotograma de física de la cinemática: cada fase dura lo que su clip y pasa a la siguiente al acabar.
func _avanzar_cine(delta: float) -> void:
	_t_cine += delta
	var anim := _jugador.anim
	match fase:
		Fase.TENDIDO:
			if _t_cine >= t_tendido:
				_pasar_a(Fase.DESPERTAR, &"despertar", 0.0)
		Fase.DESPERTAR:
			if anim.fotograma() >= F_DESPERTAR:
				_pasar_a(Fase.LEVANTARSE, &"levantarse_dificil", 0.0)
		Fase.LEVANTARSE:
			if anim.fotograma() >= F_LEVANTARSE:
				_pasar_a(Fase.COJEAR, &"cojear", 0.3)
				var yo := _jugador.global_position
				var hacia := Vector3(HOGUERA.x - yo.x, 0.0, HOGUERA.y - yo.z).normalized()
				_jugador.guion.caminar_a(yo + hacia * metros_cojera, velocidad_cojera)
		Fase.COJEAR:
			if anim.fotograma() >= F_COJEAR:
				anim.buscar(0.0)  # el clip es un bucle: se repite a mano (primera y última clave iguales)
				_f_prev = 0.0
			if _jugador.guion.en_destino():
				_pasar_a(Fase.LAMENTAR, &"lamentar", 0.3)
		Fase.LAMENTAR:
			if not _barras_fuera and anim.fotograma() >= F_LAMENTAR - t_barras_fuera * Jugador.FPS:
				_barras_fuera = true
				_interfaz.cine().barras(false)
			if anim.fotograma() >= F_LAMENTAR:
				_terminar_cine()
	_sonar_cine(anim.fotograma())


func _pasar_a(nueva: Fase, clip: StringName, fundido: float) -> void:
	fase = nueva
	_f_prev = 0.0
	_jugador.anim.poner(clip, 0.0, fundido)


## Dispara los sonidos cuyo fotograma se acaba de cruzar en la fase actual (y los pasos de la cojera).
func _sonar_cine(f: float) -> void:
	for s: Array in SONIDOS_CINE:
		if s[0] == fase and _f_prev < (s[1] as float) and f >= (s[1] as float):
			Sonidos.reproducir(s[2] as StringName, null, s[3] as float)
	if fase == Fase.COJEAR:
		for p: float in PASOS_COJERA:
			if _f_prev < p and f >= p:
				Sonidos.reproducir(&"pasos_tierra", null, -2.0)
	_f_prev = f


## Acaba la cinemática: de pie en su pose normal, sin barras y con el control. Sale «{mover} Moverse».
func _terminar_cine() -> void:
	fase = Fase.NINGUNA
	if not _barras_fuera:
		_barras_fuera = true
		_interfaz.cine().barras(false)
	_jugador.devolver_control()
	_al_levantarse()


func _al_levantarse() -> void:
	if _omitido:
		return
	_interfaz.mostrar_aviso(tr(&"tut_mover"), t_aviso_mover)
	_vigilar_mover = true
	_t_mover = 0.0
	_desde_mover = _jugador.global_position


# --- ② Recoger las armas ------------------------------------------------------------------------

## Espada y escudo tirados junto al cuerpo: copias de las mallas que el caballero lleva en las manos (el .glb no se
## toca), tumbadas en el suelo. Con destello y su Interactuable (el haz de luna lo pone AtmosferaTutorial).
func _armas_en_el_suelo() -> Node3D:
	var armas := Node3D.new()
	armas.name = "ArmasDelCuerpo"
	add_child(armas)
	var caballero := (load("res://arte/caballero/caballero_v3_animado.glb") as PackedScene).instantiate() as Node3D
	var piezas := {&"Espada": [caballero.find_child("mano_R", true, false), ESPADA_SUELO, 0.03],
			&"Escudo": [caballero.find_child("mano_L", true, false), ESCUDO_SUELO, 0.02]}
	for nombre: StringName in piezas:
		var datos: Array = piezas[nombre]
		var donde: Vector2 = datos[1][0]
		var pieza := Node3D.new()
		pieza.name = nombre
		# Tumbada: lo que en la mano apunta hacia arriba (la hoja; el escudo, de canto) queda horizontal.
		pieza.basis = Basis(Vector3.UP, deg_to_rad(datos[1][1] as float)) * Basis(Vector3.RIGHT, -PI / 2.0)
		pieza.position = Vector3(donde.x, MapaTutorial.altura_pisable(donde) + (datos[2] as float), donde.y)
		armas.add_child(pieza)
		for mi in Piezas.armas_de(caballero, String((datos[0] as Node).name)):
			pieza.add_child(mi)
	caballero.free()
	armas.add_child(BrilloUsable.new())
	var i := Interactuable.new()
	i.name = "Recoger"
	i.texto_clave = &"tut_recoger"
	i.altura_aviso = 0.8
	i.position = Vector3(ARMAS.x, MapaTutorial.altura_pisable(ARMAS), ARMAS.y)
	i.interactuado.connect(func(_quien: Node3D) -> void: _recoger())
	add_child(i)
	return armas


func _recoger() -> void:
	recogido = true
	_jugador.tomar_control()
	_jugador.orientar(_armas_pos() - _jugador.global_position)
	await esperar(0.3)
	_recoger_sin_escena()
	Efectos.destello(_jugador.modelo, Color(1.0, 0.95, 0.8, 0.8))
	Sonidos.reproducir(&"armas_recoger", _jugador.global_position)
	_jugador.guardia_alta = true  # el escudo en alto un momento, para que se vea que lo lleva
	await esperar(t_pose_guardia)
	_jugador.guardia_alta = false
	await esperar(maxf(t_bloqueo_recoger - 0.3 - t_pose_guardia, 0.0))
	_jugador.devolver_control()
	_interfaz.mostrar_aviso(tr(&"tut_equipado"), 3.0)


## Las armas del suelo desaparecen y pasan al caballero.
func _recoger_sin_escena() -> void:
	recogido = true
	var i := get_node_or_null(^"Recoger") as Interactuable
	if i:
		i.queue_free()
	if is_instance_valid(_armas):
		_armas.queue_free()
	_jugador.obtener_y_equipar([Equipo.ESPADA, Equipo.ESCUDO])


func _armas_pos() -> Vector3:
	return Vector3(ARMAS.x, _jugador.global_position.y, ARMAS.y)


# --- ③ No salir desarmado ---------------------------------------------------------------------

## Ha pasado la línea de la salida del campamento (perpendicular al sendero en ③).
func _cruza_salida() -> bool:
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
	var rel := p - (MapaTutorial.BEATS[&"B03"] as Vector2)
	var dir := direccion_salida()
	var lado := absf(rel.dot(Vector2(-dir.y, dir.x)))
	var avance := rel.dot(dir)
	return avance > 0.0 and avance < 4.0 and lado < largo_salida * 0.5


## Hacia dónde sale el sendero del campamento (primer tramo de MapaTutorial.SENDERO).
static func direccion_salida() -> Vector2:
	return (MapaTutorial.SENDERO[1] - MapaTutorial.SENDERO[0]).normalized()


func _no_puedo_seguir() -> void:
	_retrocediendo = true
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
	var dir := direccion_salida()
	var pasado := (p - (MapaTutorial.BEATS[&"B03"] as Vector2)).dot(dir)
	_jugador.tomar_control()
	_interfaz.mostrar_aviso(tr(&"tut_desarmado"), 2.5)
	_jugador.empujar(Vector3(-dir.x, 0.0, -dir.y), pasado + retroceso, t_retroceso)
	await esperar(t_retroceso + 0.1)
	_jugador.devolver_control()
	_retrocediendo = false


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(segundos)
	return t.finished
