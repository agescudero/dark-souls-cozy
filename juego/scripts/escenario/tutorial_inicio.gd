class_name TutorialInicio
extends Node3D
## Tutorial, del despertar al pergamino (beats ① ② ③ ⑦; ver juego/tasks/tutorial-v1/SPEC.md). Lo crea NivelTutorial.
##   ① Despertar: fundido desde negro, toma de cámara desde la hoguera, el caballero tendido sin arma ni escudo; se
##      levanta con el primer movimiento o a los 4 s y sale «{mover} Moverse».
##   ② Recoger: espada y escudo en el suelo junto a un cuerpo (copias de las mallas del caballero), con haz de luna y
##      destello; al interactuar se equipan.
##   ③ Salida: cruzar desarmado la salida del campamento le para, le hace retroceder 1 m y avisa.
##   ⑦ Pergamino: «{interactuar} Leer» abre el panel de pergamino, que pausa el juego.
## Los textos salen de datos/textos.csv con tr(): aquí no se escribe ningún texto visible.

signal leyo_pergamino

@export_group("① Despertar")
@export var t_fundido := 2.0  ## s del fundido desde negro
@export var t_toma := 3.0  ## s de la toma de cámara hasta el encuadre normal
@export var toma_alto := 4.5  ## m visibles al empezar la toma (más cerca que el encuadre normal, 8,5)
@export var toma_inclinacion := 58.0  ## grados al empezar la toma (más alta que la normal, 35)
@export var t_levantarse_solo := 4.0  ## s tendido sin tocar nada antes de levantarse solo
@export var ritmo_levantarse := 0.8  ## «caer_bocabajo» al revés a este ritmo (≈ 2,1 s)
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
const PERGAMINO := Vector2(32.2, 9.4)
const ALTO_PIEDRA_PERGAMINO := 0.35

var pergamino_leido := false  ## lo leyó alguna vez (la red de seguridad de ⑧ lo mira)
var recogido := false  ## ya recogió las armas: la salida ③ queda libre para siempre

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso
var _armas: Node3D
var _omitido := false
var _despertando := false
var _t_despertar := 0.0
var _vigilar_mover := false
var _t_mover := 0.0
var _desde_mover := Vector3.ZERO
var _retrocediendo := false


func _ready() -> void:
	_armas = _armas_en_el_suelo()
	_pergamino()
	_empezar.call_deferred()  # el jugador, la cámara y la interfaz aún no están listos


func _buscar() -> void:
	if _jugador:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	_jugador.levantado.connect(_al_levantarse)


func _empezar() -> void:
	_buscar()
	if _omitido:
		return
	_jugador.equipo.empezar_sin_armas()
	_jugador.equipar(Equipo.Ranura.ARMA, Equipo.NADA)  # aplica el aspecto: sin espada ni escudo
	var b02: Vector2 = MapaTutorial.BEATS[&"B02"]
	_jugador.orientar(Vector3(b02.x, 0, b02.y) - _jugador.global_position)
	_jugador.modelo.rotation.y = _jugador.mirada
	_jugador.guion.tumbar()
	_interfaz.poner_negro(1.0)
	_interfaz.fundido(0.0, t_fundido)
	_camara.toma_desde(Vector3(HOGUERA.x, MapaTutorial.altura_pisable(HOGUERA) + 0.45, HOGUERA.y),
			toma_alto, toma_inclinacion, t_toma)
	_despertando = true
	_t_despertar = 0.0


## Para los guiones del piloto que no prueban el principio: de pie, armado, sin fundido ni toma de cámara.
func omitir() -> void:
	_omitido = true
	_despertando = false
	_buscar()
	if _jugador.guion.esta_tendido():
		_jugador.devolver_control()
	_recoger_sin_escena()
	_interfaz.poner_negro(0.0)
	_camara.cortar_toma()


func _physics_process(delta: float) -> void:
	if not _jugador:
		return
	if _despertando:
		_t_despertar += delta
		if _jugador.entrada_movimiento().length() > 0.2 or _t_despertar >= t_levantarse_solo:
			_despertando = false
			_jugador.guion.levantarse(ritmo_levantarse)
	if _vigilar_mover:
		_t_mover += delta
		if _jugador.global_position.distance_to(_desde_mover) >= metros_aviso_mover:
			_interfaz.ocultar_aviso()
			_vigilar_mover = false
		elif _t_mover > t_aviso_mover + 0.7:
			_vigilar_mover = false
	if not recogido and not _retrocediendo and _jugador.con_control() and _cruza_salida():
		_no_puedo_seguir()


func _al_levantarse() -> void:
	if _omitido:
		return
	_interfaz.mostrar_aviso(tr(&"tut_mover"), t_aviso_mover)
	_vigilar_mover = true
	_t_mover = 0.0
	_desde_mover = _jugador.global_position


# --- ② Recoger las armas ------------------------------------------------------------------------

## Espada y escudo tirados junto al cuerpo: copias de las mallas que el caballero lleva en las manos (el .glb no se
## toca), tumbadas en el suelo. Con haz de luna, destello y su Interactuable.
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
		for n: Node in (datos[0] as Node).get_children():
			if n is MeshInstance3D:
				pieza.add_child(n.duplicate())
	caballero.free()
	armas.add_child(BrilloUsable.new())
	var haz := SpotLight3D.new()
	haz.name = "HazDeLuna"
	haz.light_color = Color(0.72, 0.82, 1.0)
	haz.light_energy = 5.0
	haz.spot_range = 12.0
	haz.spot_angle = 15.0
	haz.position = Vector3(ARMAS.x, MapaTutorial.altura_pisable(ARMAS) + 8.0, ARMAS.y)
	haz.rotation.x = -PI / 2.0
	armas.add_child(haz)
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


# --- ⑦ Pergamino --------------------------------------------------------------------------------

func _pergamino() -> void:
	var base := Vector3(PERGAMINO.x, MapaTutorial.altura_pisable(PERGAMINO) + ALTO_PIEDRA_PERGAMINO, PERGAMINO.y)
	var rollo := MeshInstance3D.new()
	rollo.name = "Pergamino"
	var malla := CylinderMesh.new()
	malla.top_radius = 0.06
	malla.bottom_radius = 0.06
	malla.height = 0.42
	malla.radial_segments = 10
	rollo.mesh = malla
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("d6c296")
	mat.roughness = 0.9
	rollo.material_override = mat
	rollo.position = base + Vector3.UP * 0.06
	rollo.rotation = Vector3(0, deg_to_rad(15.0), PI / 2.0)
	add_child(rollo)
	rollo.add_child(BrilloUsable.new())
	var i := Interactuable.new()
	i.name = "Leer"
	i.texto_clave = &"tut_leer"
	i.altura_aviso = 0.7
	i.position = base
	i.interactuado.connect(func(_quien: Node3D) -> void: _leer())
	add_child(i)


func _leer() -> void:
	await _interfaz.mostrar_panel(texto_pergamino(), &"pergamino")
	if not pergamino_leido:
		pergamino_leido = true
		leyo_pergamino.emit()


## Línea de ambiente en cursiva y la instrucción.
static func texto_pergamino() -> String:
	return "[i]%s[/i]\n\n%s" % [TranslationServer.translate(&"perg_01_ambiente"), TranslationServer.translate(&"perg_01")]


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(segundos)
	return t.finished
