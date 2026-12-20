class_name InspeccionSombrero
extends Node
## Inspeccionar el sombrero del mago negro (tutorial 03, ⑨; tarea t3-derrota-sombrero): el caballero guarda las armas, anda hasta
## su puesto, se arrodilla, hurga, se incorpora y sale el panel «Has obtenido la túnica y el bastón de mago.» Al cerrarlo, se
## **obtienen** (no se equipan) la túnica y el bastón, el sombrero se queda sin brillo ni aviso y se devuelve el control.
## Es el patrón de `Memorial.usar()` sin túmulo, sin fundido y sin punto de reaparición.
##   `preparar(sombrero)` le pone el aviso (`Interactuable`) y el brillo (`BrilloUsable`); `quitar()` se los quita.
##   Señales: `panel_cerrado` (aquí se apagan los sellos) y `terminada` (ya con el control devuelto).

signal panel_cerrado
signal terminada

const CICLO_HURGAR := 1.0  ## s: «hurgar» dura 24 fotogramas y su último es igual al primero
const T_MAX_LLEGAR := 6.0  ## s que se espera al caballero en el puesto antes de colocarlo a mano

@export var dist_puesto := 0.9  ## m de rodillas, al lado del sombrero
@export var t_arrodillarse := 1.0  ## clip «arrodillarse», 24 fotogramas
@export var t_hurgar := 1.5
@export var t_incorporarse := 0.75  ## clip «incorporarse», 18 fotogramas

var interactuable: Interactuable
var en_ritual := false
var fase: StringName = &""  ## andar, arrodillarse, hurgar, incorporarse, panel (lo lee el piloto)

var _sombrero: Node3D
var _brillo: BrilloUsable
var _jugador: Jugador
var _interfaz: Interfaz


## Pone el aviso y el brillo al sombrero (hijos suyos: se van con él al borrarlo).
func preparar(sombrero: Node3D) -> void:
	quitar()
	_sombrero = sombrero
	interactuable = Interactuable.new()
	interactuable.name = "Interactuable"
	interactuable.texto_clave = &"t3_inspeccionar"
	interactuable.altura_aviso = 0.9
	interactuable.interactuado.connect(func(_quien: Node3D) -> void: usar())
	sombrero.add_child(interactuable)
	_brillo = BrilloUsable.new()
	_brillo.name = "Brillo"
	sombrero.add_child(_brillo)


## Sin aviso ni brillo: ya se ha inspeccionado (o se rehace).
func quitar() -> void:
	for n: Node in [interactuable, _brillo]:
		if is_instance_valid(n):
			n.queue_free()
	interactuable = null
	_brillo = null


func usar() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if en_ritual or not _jugador or not is_instance_valid(_sombrero):
		return
	en_ritual = true
	if interactuable:
		interactuable.activo = false
	var armas_fuera := _jugador.funda.estado.tiene_armas \
			and _jugador.funda.estado.estado in [EstadoFunda.Estado.FUERA, EstadoFunda.Estado.SACANDO]
	_jugador.tomar_control()
	_jugador.invulnerable_guion = true
	_jugador.fijado = null
	if _interfaz:
		_interfaz.menu_bloqueado = true
		_interfaz.ocultar_aviso()

	# Armas a la espalda mientras anda al puesto, a dist_puesto del sombrero y del lado por el que llega.
	fase = &"andar"
	var centro := _sombrero.global_position
	var puesto := ReglasMemorial.puesto_formar(centro, _jugador.global_position, dist_puesto)
	_jugador.guion.caminar_a(puesto.origin)
	var t := 0.0
	while t < T_MAX_LLEGAR and not (_jugador.guion.en_destino() and _armas_guardadas()):
		if _jugador.funda.estado.estado == EstadoFunda.Estado.FUERA and _jugador.funda.estado.tiene_armas:
			_jugador.funda.pedir(EstadoFunda.Entrada.GUARDAR, true)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	if not _jugador.guion.en_destino():  # algo lo atascó: se coloca
		_jugador.guion.soltar()
		_jugador.global_position = Vector3(puesto.origin.x, _jugador.global_position.y, puesto.origin.z)
		await get_tree().physics_frame  # la Funda toma el salto por una aparición y saca las armas: se vuelven a guardar
		if _jugador.funda.estado.tiene_armas:
			_jugador.funda.aparecer(true)
	_jugador.orientar(centro - _jugador.global_position)

	fase = &"arrodillarse"
	_jugador.anim.poner(&"arrodillarse", 0.0, 0.25)
	await esperar(t_arrodillarse)
	fase = &"hurgar"
	var h := 0.0
	while h < t_hurgar:
		_jugador.anim.poner(&"hurgar", 0.0, 0.1 if h == 0.0 else 0.0)
		await esperar(minf(CICLO_HURGAR, t_hurgar - h))
		h += CICLO_HURGAR
	fase = &"incorporarse"
	_jugador.anim.poner(&"incorporarse", 0.0, 0.1)
	await esperar(t_incorporarse)
	fase = &"panel"
	if _interfaz:
		await _interfaz.mostrar_panel(tr(&"t3_tunica"), &"memorial")

	# Se obtienen al cerrar el panel (no se equipan: cambiar de equipo es la siguiente lección).
	_jugador.equipo.obtener(Equipo.TUNICA)
	_jugador.equipo.obtener(Equipo.BASTON)
	EstadoJuego.sombrero_inspeccionado = true
	quitar()
	panel_cerrado.emit()
	# Las armas vuelven a como estaban: si las llevaba en la mano, las saca (en una zona poblada, no).
	if armas_fuera and _jugador.funda.estado.guardadas() and not _jugador.funda.zona_poblada():
		_jugador.funda.pedir(EstadoFunda.Entrada.GUARDAR, true)
	fase = &""
	_jugador.invulnerable_guion = false
	if _interfaz:
		_interfaz.menu_bloqueado = false
	_jugador.devolver_control()
	en_ritual = false
	terminada.emit()


func _armas_guardadas() -> bool:
	return not _jugador.funda.estado.tiene_armas or _jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
