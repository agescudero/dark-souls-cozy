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

## Con un `PerfilAldeano`, la RUTINA se reparte en actividades por fases (ver PlanRutina): va a su puesto (IR_A_PUESTO), trabaja
## o descansa (TRABAJANDO), charla con un vecino (CHARLANDO) o saluda al caballero (SALUDANDO). Una reacción cancela la actividad.
enum Estado { RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO, IR_A_PUESTO, TRABAJANDO, CHARLANDO, SALUDANDO }

const Union := preload("res://arte/unir_personaje.gd")
const RADIO_SALUDO := 3.0  ## en personajes (Medidas): 1,75 m
const RADIO_ALARMA := 6.0  ## m: los vecinos a esta distancia de un ataque también huyen
const DIST_A_SALVO := 5.5  ## m: hostil, huye si el caballero está más cerca que esto
const F_FIN_REVERENCIA := 40.0
const F_FIN_SUSTO := 36.0
const CLIPS: Array[StringName] = [&"reverencia", &"asustarse", &"recibir_dano", &"caer_bocabajo"]
const CLIPS_BUCLE: Array[StringName] = [&"hablar", &"escuchar", &"sentado", &"comer", &"azadonar", &"sembrar", &"regar", &"talar", &"apilar",
		&"amasar", &"martillar", &"fuelle", &"pescar", &"apoyarse", &"tejer", &"corretear", &"dar_vueltas", &"comba", &"pregonar",
		&"contar", &"barrer", &"limpiar", &"vigilar"]  ## clips en bucle (los .glb no traen el bucle)
const VUELTA_PUESTO := 1.6  ## la marcha hacia un puesto, más viva que el paseo
const DIST_CHARLA := 1.1  ## m entre quienes charlan
const TURNO_CHARLA := 4.0  ## s por turno de palabra
const RITMO_FUERA := 8.0  ## Hz a los que se anima fuera de pantalla (tarea aligerar-vecinos)
const MARGEN_PANTALLA := 1.5  ## m: con este margen (cubre su sombra) todavía cuenta como a la vista
const SIGUE_DIST := 2.0  ## m a los que los niños siguen al caballero
const SIGUE_TIEMPO := 8.0  ## s

@export var objetivo: Jugador
@export var perfil: PerfilAldeano  ## el tipo de aldeano (si lo tiene, fija paseo y zancadas)
@export var vida_maxima := 2
@export var color_ropa := Color(0, 0, 0, 0)  ## tiñe el material «ropa» del modelo (cada vecino, el suyo); transparente = el del modelo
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
var _ap: AnimationPlayer
var _vida: VidaAldea
var _fase := PlanRutina.Fase.TRABAJO
var _t_fase := 0.0
var _t_siguiente := 0.0  ## s hasta pensar la próxima actividad
var _actividad: ActividadAldeano
var _ultima: StringName = &""
var _puesto: Puesto
var _pareja: Aldeano
var _inicia_charla := false
var _etapa := 0  ## 0 clip de entrada, 1 principal, 2 clip de salida
var _t_actividad := 0.0
var _t_camino := 0.0
var _volver := false  ## tras SALUDANDO, retoma su actividad
var _t_sigue := 0.0
var _turno_actual := -1


func _ready() -> void:
	add_to_group(&"aldeanos")
	collision_layer = Capas.NEUTRALES
	collision_mask = Capas.ANDAR | Capas.JUGADOR
	vida = vida_maxima
	_casa = global_position
	_destino = _casa
	zona = zona_en(_casa)
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	_ap = modelo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	anim = Animador.new(modelo, _clips_del_modelo() if perfil else CLIPS, 0.6, vel_huida)
	if not objetivo:
		objetivo = get_tree().get_first_node_in_group(&"jugador") as Jugador
	if perfil:
		vel_paseo = perfil.vel_paseo
		radio_paseo = perfil.radio_paseo
		anim.zancadas = perfil.zancadas
		for c: StringName in CLIPS_BUCLE:
			if _ap.has_animation(c):
				_ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR
		_vida = get_tree().get_first_node_in_group(&"vida_aldea") as VidaAldea
		_fase = randi() % PlanRutina.Fase.size()  # cada vecino, en su fase: no hacen todos lo mismo a la vez
		_t_fase = PlanRutina.duracion_fase(_fase, randf())
		_t_siguiente = randf_range(0.5, 6.0)
	_tenir_ropa()
	_t_pausa = randf_range(0.5, 3.0)


func _exit_tree() -> void:
	if _vida:
		_vida.liberar(self)


func esta_vivo() -> bool:
	return estado != Estado.MUERTO


func _physics_process(delta: float) -> void:
	t_estado += delta
	# El encuentro termina cuando el caballero se aleja, aunque sea en mitad de una reverencia o de un susto.
	if objetivo and _cerca and _distancia_al_objetivo() > Medidas.radio(RADIO_SALUDO) + 0.4:
		_cerca = false
	match estado:
		Estado.RUTINA: _rutina(delta)
		Estado.REVERENCIA: _reaccionando(delta, _fin_clip(anim.accion, F_FIN_REVERENCIA))
		Estado.SUSTO: _reaccionando(delta, F_FIN_SUSTO)
		Estado.SALUDANDO: _reaccionando(delta, _fin_clip(anim.accion, 36.0))
		Estado.IR_A_PUESTO: _ir_a_puesto(delta)
		Estado.TRABAJANDO: _trabajando(delta)
		Estado.CHARLANDO: _charlando(delta)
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
	anim.intervalo = 1.0 / RITMO_FUERA if _puede_ir_a_saltos() and not en_pantalla() else 0.0
	anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), is_on_floor())
	_girar_modelo(delta, 8.0)


## En su rutina nadie nota que se anime a saltos; reaccionando, huyendo, herido o muerto, siempre a ritmo completo.
func _puede_ir_a_saltos() -> bool:
	return estado in [Estado.RUTINA, Estado.IR_A_PUESTO, Estado.TRABAJANDO, Estado.CHARLANDO]


## ¿Cae dentro de lo que enseña la cámara, con su margen?
func en_pantalla() -> bool:
	var camara := get_viewport().get_camera_3d()
	if not camara:
		return true
	var p := global_position + Vector3.UP * 0.6
	for plano: Plane in camara.get_frustum():
		if plano.distance_to(p) > MARGEN_PANTALLA:
			return false
	return true


func _cambiar(nuevo: Estado) -> void:
	if nuevo in [Estado.REVERENCIA, Estado.SUSTO, Estado.HUIDA, Estado.HERIDO, Estado.MUERTO]:
		_abandonar_actividad()
	estado = nuevo
	t_estado = 0.0


# --- Rutina y reacciones ------------------------------------------------------------

func _rutina(delta: float) -> void:
	_vigilar()
	if estado != Estado.RUTINA:
		return
	if perfil and _pensar_actividad(delta):
		return
	var v := Vector3.ZERO
	if _t_sigue > 0.0 and objetivo:  # los niños: siguen al caballero con curiosidad, a su distancia
		_t_sigue -= delta
		var hacia := (objetivo.global_position - global_position) * Vector3(1, 0, 1)
		girar_hacia(hacia, 5.0, delta)
		if hacia.length() > SIGUE_DIST + 0.4 and paso_libre(hacia.normalized(), zona):
			v = hacia.normalized() * vel_paseo * 1.5
		andar(v, delta)
		return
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
		var ocupado := estado in [Estado.TRABAJANDO, Estado.CHARLANDO]
		match objetivo.equipo.vestimenta:
			Equipo.CORAZA:
				var cuadra := perfil != null and perfil.se_cuadra and _ap.has_animation(&"firmes")
				_reaccionar(Estado.REVERENCIA, &"firmes" if cuadra else &"reverencia", &"aldeano_reverencia", hacia)
			Equipo.TUNICA: _reaccionar(Estado.SUSTO, &"asustarse", &"aldeano_susto", hacia)
			_:
				if perfil == null or ocupado and estado != Estado.TRABAJANDO:
					return
				# Otro equipo: un saludo con la mano; quien trabaja solo levanta la vista y sigue; los niños, lo siguen
				if estado == Estado.IR_A_PUESTO:
					_abandonar_actividad()
				_volver = estado == Estado.TRABAJANDO and _etapa == 1
				_reaccionar(Estado.SALUDANDO, &"asombro" if _volver or perfil.sigue_al_caballero else &"saludar", &"", hacia)
				if perfil.sigue_al_caballero:
					_t_sigue = SIGUE_TIEMPO


func _distancia_al_objetivo() -> float:
	return ((objetivo.global_position - global_position) * Vector3(1, 0, 1)).length()


func _reaccionar(nuevo: Estado, clip: StringName, sonido: StringName, hacia: Vector3) -> void:
	_cambiar(nuevo)
	orientar(hacia)
	anim.poner(clip, 0.0, 0.12)
	if sonido != &"":
		Sonidos.reproducir(sonido, global_position)


func _reaccionando(delta: float, fin: float) -> void:
	andar(Vector3.ZERO, delta)
	if objetivo:
		girar_hacia(objetivo.global_position - global_position, 4.0, delta)
	if anim.fotograma() >= fin:
		if estado == Estado.SALUDANDO and _volver and _actividad and _puesto_vigente():
			_volver = false
			_cambiar(Estado.TRABAJANDO)  # levantó la vista y sigue con lo suyo
			_poner(_actividad.clip)
			return
		_volver = false
		var corre := estado == Estado.SUSTO and perfil != null and perfil.se_esconde
		_cambiar(Estado.HUIDA if corre else Estado.RUTINA)  # los niños, con la túnica, se esconden corriendo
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


## Cada vecino con su color: copia (compartida por color y clase de material, en Recursos) de los materiales «ropa»
## del modelo, el de la tela y el de las piezas unidas.
func _tenir_ropa() -> void:
	if color_ropa.a <= 0.0:
		return
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			if mat and mat.resource_name == "ropa" and Union.color_de(mat) != null:
				var color := color_ropa
				mi.set_surface_override_material(i, Recursos.obtener(StringName("ropa_%s_%s" % [mat.get_class(), color.to_html()]),
						func() -> Material: return Union.con_color(mat, color)))


## ¿Puede unirse ahora a una charla? (lo pregunta VidaAldea al emparejar)
func puede_charlar() -> bool:
	return estado == Estado.RUTINA and not hostil


# --- Oficio, descanso y charla (solo con perfil) ------------------------------------------

## Todos los clips del modelo menos los de la marcha: los que puede pedir una actividad o una reacción.
func _clips_del_modelo() -> Array[StringName]:
	var lista: Array[StringName] = []
	for c: StringName in _ap.get_animation_list():
		if c not in [&"reposo", &"caminar", &"correr", &"RESET"]:
			lista.append(c)
	return lista


## Fotograma en que acaba un clip (su largo a 24 fps).
func _fin_clip(clip: StringName, por_defecto: float) -> float:
	if _ap and _ap.has_animation(clip):
		return _ap.get_animation(clip).length * 24.0
	return por_defecto


func _poner(clip: StringName) -> void:
	anim.poner(clip, 0.0, 0.2)


func _puesto_vigente() -> bool:
	return _puesto == null or is_instance_valid(_puesto)


## Cuenta la fase y, cuando toca, elige y empieza la siguiente actividad. true si ha cambiado de estado.
func _pensar_actividad(delta: float) -> bool:
	_t_fase -= delta
	if _t_fase <= 0.0:
		_fase = PlanRutina.fase_siguiente(_fase)
		_t_fase = PlanRutina.duracion_fase(_fase, randf())
		_ultima = &""
	_t_siguiente -= delta
	if _t_siguiente > 0.0 or hostil:
		return false
	_t_siguiente = randf_range(2.0, 5.0)
	var libres: Dictionary = _vida.libres_por_tipo() if _vida else {}
	var a := PlanRutina.elegir(perfil.actividades, _fase, libres, _ultima, randf())
	if a == null:
		return false
	_ultima = a.nombre
	_actividad = a
	if a.nombre == &"charla":
		return _empezar_charla()
	if a.puesto == &"":
		_empezar_trabajo()
		return true
	_puesto = _vida.reservar(a.puesto, self) if _vida else null
	if _puesto == null:
		_actividad = null
		return false
	var dist := (_puesto.punto_de_uso() - global_position).length()
	_t_camino = maxf(6.0, dist / (vel_paseo * VUELTA_PUESTO) * 1.5)  # tiempo máximo: si no llega, desiste
	_cambiar(Estado.IR_A_PUESTO)
	return true


func _empezar_trabajo() -> void:
	_cambiar(Estado.TRABAJANDO)
	_t_actividad = PlanRutina.duracion_actividad(_actividad, randf())
	_etapa = 0
	if _actividad.clip_entrada != &"" and _ap.has_animation(_actividad.clip_entrada):
		_poner(_actividad.clip_entrada)
	else:
		_etapa = 1
		_poner(_actividad.clip)


func _ir_a_puesto(delta: float) -> void:
	_vigilar()
	if estado != Estado.IR_A_PUESTO:
		return
	var meta: Vector3
	var llega := 0.12
	if _pareja:
		if not _pareja_valida():
			_terminar()
			return
		var hacia_ella := (_pareja.global_position - global_position) * Vector3(1, 0, 1)
		meta = _pareja.global_position - hacia_ella.normalized() * DIST_CHARLA
		llega = 0.25
	else:
		if not _puesto_vigente() or _puesto == null:
			_terminar()
			return
		meta = _puesto.punto_de_uso()
	var d := (meta - global_position) * Vector3(1, 0, 1)
	if d.length() < llega:
		if _pareja:
			_cambiar(Estado.CHARLANDO)
			_t_actividad = PlanRutina.duracion_actividad(_actividad, randf())
			_turno_actual = -1
			_pareja.orientar(global_position - _pareja.global_position)
		else:
			global_position.x = meta.x
			global_position.z = meta.z
			orientar(_puesto.direccion_de_uso())
			_empezar_trabajo()
		return
	if t_estado > _t_camino or not paso_libre(d.normalized(), zona):
		_terminar()  # camino cortado o demasiado largo: desiste
		return
	girar_hacia(d, 6.0, delta)
	andar(d.normalized() * vel_paseo * VUELTA_PUESTO, delta)


func _trabajando(delta: float) -> void:
	andar(Vector3.ZERO, delta)
	_vigilar()
	if estado != Estado.TRABAJANDO:
		return
	match _etapa:
		0:
			if anim.fotograma() >= _fin_clip(_actividad.clip_entrada, 24.0):
				_etapa = 1
				_poner(_actividad.clip)
		1:
			_t_actividad -= delta
			if _t_actividad <= 0.0:
				if _actividad.clip_salida != &"" and _ap.has_animation(_actividad.clip_salida):
					_etapa = 2
					_poner(_actividad.clip_salida)
				else:
					_terminar()
		2:
			if anim.fotograma() >= _fin_clip(_actividad.clip_salida, 24.0):
				_terminar()


## Busca compañero; si lo hay, camina hacia él y él la espera. false si no hay nadie libre.
func _empezar_charla() -> bool:
	var otro := _vida.buscar_pareja(self) if _vida else null
	if otro == null:
		_actividad = null
		return false
	_pareja = otro
	_inicia_charla = true
	otro._aceptar_charla(self, _actividad)
	_cambiar(Estado.IR_A_PUESTO)
	_t_camino = 10.0
	return true


func _aceptar_charla(con: Aldeano, actividad: ActividadAldeano) -> void:
	_pareja = con
	_inicia_charla = false
	_actividad = actividad
	_ultima = actividad.nombre
	_cambiar(Estado.CHARLANDO)
	anim.soltar(0.25)


func _pareja_valida() -> bool:
	return is_instance_valid(_pareja) and _pareja.esta_vivo() and not _pareja.hostil and _pareja._pareja == self \
			and _pareja.estado in [Estado.IR_A_PUESTO, Estado.CHARLANDO]


func _charlando(delta: float) -> void:
	andar(Vector3.ZERO, delta)
	_vigilar()
	if estado != Estado.CHARLANDO:
		return
	if not _pareja_valida():
		_terminar()
		return
	girar_hacia(_pareja.global_position - global_position, 6.0, delta)
	var cerca := (_pareja.global_position - global_position).length() < DIST_CHARLA + 0.6
	if not cerca:
		anim.soltar(0.25)  # el otro aún viene
		_turno_actual = -1
		return
	if _inicia_charla:
		_t_actividad -= delta
		if _t_actividad <= 0.0:
			_terminar()
			return
	var habla := PlanRutina.quien_habla(t_estado if _inicia_charla else _pareja.t_estado, TURNO_CHARLA, 0)
	var yo := 0 if _inicia_charla else 1
	var turno := habla * 2 + yo  # cambia cuando cambia quien habla o cuando acaba de llegar
	if turno != _turno_actual:
		_turno_actual = turno
		if habla == yo:
			_poner(&"hablar")
		elif randf() < 0.25 and _ap.has_animation(&"reir"):
			_poner(&"reir")
		else:
			_poner(&"escuchar")


## Suelta el puesto y la charla y vuelve a pasear.
func _terminar() -> void:
	_abandonar_actividad()
	if estado in [Estado.IR_A_PUESTO, Estado.TRABAJANDO, Estado.CHARLANDO, Estado.SALUDANDO]:
		_cambiar(Estado.RUTINA)
		anim.soltar(0.25)
		_t_pausa = randf_range(0.5, 2.0)
	_t_siguiente = randf_range(2.0, 6.0)


## Libera lo que tenía reservado (puesto, charla) sin tocar el estado: lo usa cualquier reacción o muerte.
func _abandonar_actividad() -> void:
	if _vida:
		_vida.liberar(self)
	_puesto = null
	_actividad = null
	var otra := _pareja
	_pareja = null
	if is_instance_valid(otra) and otra._pareja == self:
		otra._terminar()  # quien charlaba con él, también acaba
	_inicia_charla = false
	_volver = false
