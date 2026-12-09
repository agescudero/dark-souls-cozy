class_name Aldeano
extends Personaje
## Vecino de la aldea: no ataca ni se defiende. Comportamiento:
##   RUTINA      pasea despacio alrededor de su sitio, parándose de vez en cuando.
##   REVERENCIA  si el caballero se le acerca (radio 3, ver Medidas) con la coraza: le mira, inclina la cabeza con
##               la mano derecha en el corazón y un «hum» grave, y vuelve a lo suyo.
##   SUSTO       si se le acerca con la túnica de mago: se cubre la cara con los brazos, se ladea con un «uoooh»
##               grave, y vuelve a lo suyo.
##               (Cada encuentro reacciona una sola vez: para repetirlo hay que alejarse y volver.)
##   HERIDO      al recibir un golpe. Desde el primero se vuelve HOSTIL para siempre (ya no saluda ni se asusta:
##               huye), y los vecinos cercanos que lo ven, también.
##   HUIDA       hostil y con el caballero cerca: corre en dirección contraria, esquivando paredes y sin salir de la
##               aldea; a salvo, se para.
##   MUERTO      2 golpes de vida. Cae bocabajo y el cuerpo se queda ahí (no estorba ni recibe más golpes).
## Contrato «golpeable» (ver Golpe). No está en el grupo «enemigos»: no se le puede fijar.

enum Estado { RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO }

const RADIO_SALUDO := 3.0  ## en personajes (Medidas): 1,75 m
const RADIO_ALARMA := 6.0  ## m: los vecinos a esta distancia de un ataque también huyen
const DIST_A_SALVO := 5.5  ## m: hostil, huye si el caballero está más cerca que esto
const F_FIN_REVERENCIA := 40.0
const F_FIN_SUSTO := 36.0
const CLIPS: Array[StringName] = [&"reverencia", &"asustarse", &"recibir_dano", &"caer_bocabajo"]

@export var objetivo: Jugador
@export var vida_maxima := 2
@export var color_ropa := Color("8A6A44")  ## tiñe el material «ropa» del modelo (cada vecino, el suyo)
@export var radio_paseo := 1.3  ## m alrededor de su sitio
@export var vel_paseo := 0.55
@export var vel_huida := 2.4

var estado := Estado.RUTINA
var hostil := false
var zona: StringName

var _casa: Vector3
var _destino: Vector3
var _t_pausa := 0.0
var _cerca := false  ## el caballero está dentro del radio de saludo (ya ha reaccionado a este encuentro)
var _t_herido := 0.45


func _ready() -> void:
	add_to_group(&"aldeanos")
	collision_layer = Capas.NEUTRALES
	collision_mask = Capas.ESCENARIO | Capas.JUGADOR
	vida = vida_maxima
	_casa = global_position
	_destino = _casa
	zona = Nivel.zona_en(_casa)
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, CLIPS, 0.6, vel_huida)
	if not objetivo:
		objetivo = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_tenir_ropa()
	_t_pausa = randf_range(0.5, 3.0)


func esta_vivo() -> bool:
	return estado != Estado.MUERTO


func _physics_process(delta: float) -> void:
	t_estado += delta
	# El encuentro termina cuando el caballero se aleja, aunque sea en mitad de una reverencia o de un susto.
	if objetivo and _cerca and _distancia_al_objetivo() > Medidas.radio(RADIO_SALUDO) + 0.4:
		_cerca = false
	match estado:
		Estado.RUTINA: _rutina(delta)
		Estado.REVERENCIA: _reaccionando(delta, F_FIN_REVERENCIA)
		Estado.SUSTO: _reaccionando(delta, F_FIN_SUSTO)
		Estado.HUIDA: _huir(delta)
		Estado.HERIDO:
			_aplicar_empuje(delta)
			if t_estado >= _t_herido:
				_cambiar(Estado.HUIDA)
				anim.soltar(0.15)
		Estado.MUERTO:
			_aplicar_empuje(delta)
	if not is_on_floor():
		velocity.y -= 30.0 * delta
	move_and_slide()
	anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), is_on_floor())
	_girar_modelo(delta, 8.0)


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	t_estado = 0.0


# --- Rutina y reacciones ------------------------------------------------------------

func _rutina(delta: float) -> void:
	_vigilar()
	if estado != Estado.RUTINA:
		return
	var v := Vector3.ZERO
	var d := (_destino - global_position) * Vector3(1, 0, 1)
	if _t_pausa > 0.0:
		_t_pausa -= delta
	elif d.length() < 0.15:
		_t_pausa = randf_range(1.5, 4.0)
		_destino = punto_de_paseo(_casa, radio_paseo, zona)
	elif not paso_libre(d.normalized(), zona):
		_destino = punto_de_paseo(_casa, radio_paseo, zona)
	else:
		v = d.normalized() * vel_paseo
		girar_hacia(d, 5.0, delta)
	andar(v, delta)


## Mira si el caballero acaba de llegar a su lado (y cómo va vestido) o, si es hostil, si está demasiado cerca.
func _vigilar() -> void:
	if not objetivo or not objetivo.esta_vivo():
		_cerca = false
		return
	var hacia := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
	var dist := _distancia_al_objetivo()
	if hostil:
		if dist < DIST_A_SALVO:
			_cambiar(Estado.HUIDA)
		return
	var r := Medidas.radio(RADIO_SALUDO)
	var mismo_nivel := absf(objetivo.global_position.y - global_position.y) < 1.0
	if dist < r and mismo_nivel and not _cerca:
		_cerca = true
		match objetivo.equipo.vestimenta:
			Equipo.CORAZA: _reaccionar(Estado.REVERENCIA, &"reverencia", &"aldeano_reverencia", hacia)
			Equipo.TUNICA: _reaccionar(Estado.SUSTO, &"asustarse", &"aldeano_susto", hacia)


func _distancia_al_objetivo() -> float:
	return ((objetivo.global_position - global_position) * Vector3(1, 0, 1)).length()


func _reaccionar(nuevo: Estado, clip: StringName, sonido: StringName, hacia: Vector3) -> void:
	_cambiar(nuevo)
	orientar(hacia)
	anim.poner(clip, 0.0, 0.12)
	Sonidos.reproducir(sonido, global_position)


func _reaccionando(delta: float, fin: float) -> void:
	andar(Vector3.ZERO, delta)
	if objetivo:
		girar_hacia(objetivo.global_position - global_position, 4.0, delta)
	if anim.fotograma() >= fin:
		_cambiar(Estado.RUTINA)
		anim.soltar(0.25)
		_t_pausa = randf_range(0.8, 2.0)


func _huir(delta: float) -> void:
	if not objetivo:
		_cambiar(Estado.RUTINA)
		return
	var lejos := (global_position - objetivo.global_position) * Vector3(1, 0, 1)
	if lejos.length() > DIST_A_SALVO + 1.0 or not objetivo.esta_vivo():
		_cambiar(Estado.RUTINA)  # a salvo: se para (sigue siendo hostil)
		_destino = global_position
		_t_pausa = randf_range(2.0, 4.0)
		return
	var dir := Vector3.ZERO
	var base := lejos.normalized() if lejos.length() > 0.01 else -frente_visual()
	for grados: float in [0.0, 35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 150.0, -150.0]:
		var prueba := base.rotated(Vector3.UP, deg_to_rad(grados))
		if paso_libre(prueba, zona):
			dir = prueba
			break
	if dir != Vector3.ZERO:
		girar_hacia(dir, 10.0, delta)
	andar(dir * vel_huida, delta)


# --- Contrato «golpeable» (ver Golpe) -------------------------------------------------

func recibir_golpe(golpe: Golpe) -> StringName:
	if estado == Estado.MUERTO:
		return Golpe.ESQUIVADO
	vida -= golpe.dano
	var desde := -direccion_hacia(golpe.origen)
	empujar(desde, golpe.empuje_m if golpe.empuje_m >= 0.0 else 0.35, golpe.duracion_empuje)
	_t_herido = maxf(0.45, golpe.duracion_empuje)
	Efectos.destello(modelo)
	Sonidos.reproducir(&"impacto", global_position, -3.0)
	_dar_la_alarma()
	if vida <= 0:
		_morir()
	else:
		Sonidos.reproducir(&"aldeano_herido", global_position)
		orientar(-desde)
		_cambiar(Estado.HERIDO)
		anim.poner(&"recibir_dano", 0.0, 0.05)
	return Golpe.HERIDO


## Él y los vecinos que lo ven pasan a considerar hostil al caballero.
func _dar_la_alarma() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"aldeanos"):
		var a := n as Aldeano
		if a.esta_vivo() and a.global_position.distance_to(global_position) <= RADIO_ALARMA:
			a.hostil = true


func _morir() -> void:
	_cambiar(Estado.MUERTO)
	collision_layer = 0  # el cuerpo se queda, pero ya no estorba ni recibe golpes
	Sonidos.reproducir(&"aldeano_muere", global_position)
	anim.poner(&"caer_bocabajo", 0.0, 0.05)
	await esperar(1.7)
	anim.ritmo_accion = 0.0  # tendido para siempre


## Cada vecino con su color: copia (compartida por color, en Recursos) del material «ropa» del modelo.
func _tenir_ropa() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and mat.resource_name == "ropa":
				var color := color_ropa
				var tenido: StandardMaterial3D = Recursos.obtener("ropa_" + color.to_html(), func() -> StandardMaterial3D:
					var copia: StandardMaterial3D = mat.duplicate()
					copia.albedo_color = color
					return copia)
				mi.set_surface_override_material(i, tenido)
