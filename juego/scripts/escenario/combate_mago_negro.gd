class_name CombateMagoNegro
extends Node3D
## El combate de la cámara de la llama (tutorial 03, ③–⑤; tarea t3-ritual-fase1; SPEC en juego/tasks/t3-ritual-fase1/).
## Hijo de `TramoCamara`, en su origen: todo en coordenadas locales del tramo. Gobierna al mago negro, a los nueve
## esqueletos (`LacayosMago`), los dos sellos, la barra del jefe, el aviso y la cámara.
##   ESPERA     el corro en marcha, de espaldas al caballero, hasta que cruza el umbral (z = 25, de x = 18 a 22).
##   CINEMATICA la primera vez (`CinematicaMago.reproducir`); ENTRADA la corta de 1,0 s tras morir.
##   FASE1      el mago a ras de suelo en B1/B2/B3, una bola cada 8 s; los lacayos pelean y se levantan a los 7 s.
##   TOPE       a 30 de vida: invulnerable en el centro, los lacayos se desmoronan y ahí acaba (la fase 2, en
##              `t3-fases-vuelo`).
## Al morir el caballero la sala vuelve a empezar de cero con la pantalla en negro (§5.9).

enum Estado { ESPERA, CINEMATICA, ENTRADA, FASE1, TOPE }

const ESCENA_MAGO := "res://escenas/mago_negro.tscn"
const MARCAS: Array[float] = [0.25, 0.5, 0.75]
const ZONA := &"t3_camara"
const BANDA_UMBRAL := 1.5  ## m al norte de la línea z = 25 que cuentan como cruzarla

@export_group("Fase 1")
@export var cadencia_bola := 8.0  ## s entre bola y bola
@export var primera_bola := 4.0  ## s desde que empieza la fase hasta la primera
@export var espera_fuego_max := 3.0  ## s que espera a que nadie más esté tirando antes de lanzar igualmente
@export var pausa_director := 2.0  ## s que se retrasa el director cuando lanza el jefe
@export var t_vuelo_a_retaguardia := 1.6  ## s que tarda en volar a B1 al empezar
@export var espera_primeros_tiros := 7.0  ## s hasta el primer tiro de los de L6–L9
@export_group("Aviso «ve a por él»")
@export var resurrecciones_aviso := 3
@export var segundos_sin_herirle := 25.0
@export var duracion_aviso := 5.0

var estado := Estado.ESPERA
var apagado := false
var mago: MagoNegro
var lacayos: LacayosMago
var cinematica: CinematicaMago
var sello_entrada: SelloBrasas  ## los pone TramoCamara
var sello_salida: SelloBrasas
var jugador: Jugador
var interfaz: Interfaz
var camara: CamaraIso
var puesto_actual := 0  ## índice en MapaCamara.PUESTOS_MAGO
var bolas_lanzadas := 0
var avisos := 0  ## veces que ha salido «ve a por él» (lo cuenta el piloto)

var _llama_pila: Node3D
var _farolillo: Node3D
var _t_bola := 0.0
var _siguiente_bola := 0.0
var _espera_fuego := 0.0
var _t_sin_herir := 0.0
var _resus := 0
var _t_aviso := 0.0
var _activo_al_morir := false
var _bolas_jefe: Array = []  ## las suyas que siguen en el aire


func _ready() -> void:
	cinematica = CinematicaMago.new(self)
	cinematica.name = "Cinematica"
	add_child(cinematica)
	mago = (load(ESCENA_MAGO) as PackedScene).instantiate() as MagoNegro
	mago.name = "MagoNegro"
	mago.position = Vector3(MapaCamara.MAGO_CORRO.x, MapaCamara.ALTURA_CAMARA, MapaCamara.MAGO_CORRO.y)
	add_child(mago)
	lacayos = LacayosMago.new()
	lacayos.name = "Lacayos"
	add_child(lacayos)
	_buscar.call_deferred()


func _buscar() -> void:
	if apagado:
		return
	jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	_llama_pila = get_parent().find_child("LlamaPila", true, false) as Node3D
	mago.herido.connect(_al_herir_mago)
	mago.recuperado.connect(_al_recuperarse)
	mago.fase_cambiada.connect(_al_cambiar_fase)
	mago.bola_lanzada.connect(_al_lanzar_el_jefe)
	lacayos.construir(get_parent() as Node3D, mago, jugador)
	lacayos.levantado.connect(func(_e: Enemigo) -> void: _resus += 1)
	_crear_farolillo()
	if jugador:
		jugador.murio.connect(_al_morir_caballero)
		jugador.reaparecio.connect(_al_reaparecer)
	_al_corro()


## Para los guiones que cruzan el tramo probando otra cosa: sin jefe, sin esqueletos, sin sellos y sin trigger.
func apagar() -> void:
	apagado = true
	if is_instance_valid(mago):
		mago.queue_free()
	if is_instance_valid(lacayos):
		for e in lacayos.lacayos:
			if is_instance_valid(e):
				e.queue_free()
		lacayos.queue_free()
	for s: SelloBrasas in [sello_entrada, sello_salida]:
		if is_instance_valid(s):
			s.apagar(0.0)
	set_physics_process(false)


func punto(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaCamara.ALTURA_CAMARA, p.y)


# --- El corro y el umbral ----------------------------------------------------------------------------

func _al_corro() -> void:
	estado = Estado.ESPERA
	_bolas_jefe.clear()
	mago.reiniciar_jefe(to_global(punto(MapaCamara.MAGO_CORRO)))
	mago.objetivo = null  # de espaldas: no mira al caballero hasta que se gire
	mago.invulnerable = true
	mago.aturdible = false
	mago.mirada = PI  # al norte, de espaldas a quien llega por el sur
	mago.modelo.rotation.y = PI
	mago.reposar()
	lacayos.al_corro()
	if _llama_pila:
		_llama_pila.visible = true
		_llama_pila.scale = Vector3.ONE
		_llama_pila.position = _posicion_llama
	if _farolillo:
		_farolillo.visible = false
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if apagado or not jugador:
		return
	match estado:
		Estado.ESPERA:
			_vigilar_umbral()
		Estado.FASE1:
			_bucle_fase1(delta)


func _vigilar_umbral() -> void:
	if not jugador.esta_vivo() or not jugador.con_control():
		return
	var local := to_local(jugador.global_position)
	var z := MapaCamara.UMBRAL_A.y
	if local.x >= MapaCamara.UMBRAL_A.x and local.x <= MapaCamara.UMBRAL_B.x and local.z <= z and local.z >= z - BANDA_UMBRAL \
			and absf(local.y - MapaCamara.ALTURA_CAMARA) < 1.5:
		_cruzado()


func _cruzado() -> void:
	if EstadoJuego.cinematica_mago_vista:
		estado = Estado.ENTRADA
		cinematica.terminada.connect(_empezar_fase1, CONNECT_ONE_SHOT)
		cinematica.entrada_corta()
	else:
		estado = Estado.CINEMATICA
		cinematica.terminada.connect(_empezar_fase1, CONNECT_ONE_SHOT)
		cinematica.reproducir()


# --- Fase 1 ------------------------------------------------------------------------------------------

func _empezar_fase1() -> void:
	if apagado:
		return
	estado = Estado.FASE1
	mago.objetivo = jugador
	mago.invulnerable = false
	mago.aturdible = true
	camara.forzar_lejos(ZONA, true)
	lacayos.empezar(espera_primeros_tiros)
	puesto_actual = 0
	mago.volar_a(to_global(punto(MapaCamara.PUESTOS_MAGO[0])), 0.0, t_vuelo_a_retaguardia)
	_t_bola = 0.0
	_siguiente_bola = primera_bola
	_espera_fuego = 0.0
	_t_sin_herir = 0.0
	_resus = 0
	_t_aviso = 0.0


func _bucle_fase1(delta: float) -> void:
	for i in range(_bolas_jefe.size() - 1, -1, -1):
		if not is_instance_valid(_bolas_jefe[i]):
			_bolas_jefe.remove_at(i)
	lacayos.director.bloqueado = not _bolas_jefe.is_empty()
	_vigilar_aviso(delta)
	if mago.invulnerable or mago.en_vuelo or mago.aturdido():
		return  # el reloj de la bola corre solo con el mago en su puesto, sin aturdir
	_t_bola += delta
	if _t_bola < _siguiente_bola:
		return
	if not _fuego_libre():
		_espera_fuego += delta
		if _espera_fuego < espera_fuego_max:
			return
	_t_bola = 0.0
	_siguiente_bola = cadencia_bola
	_espera_fuego = 0.0
	bolas_lanzadas += 1
	lacayos.director.retrasar(pausa_director)
	mago.lanzar_bola()


## «Un solo fuego a la vez»: ni hay un tirador preparando el tiro ni queda un proyectil en el aire.
func _fuego_libre() -> bool:
	for a: Enemigo in lacayos.director.tiradores:
		if is_instance_valid(a) and a.tirando():
			return false
	return proyectiles_en_vuelo() == 0


## Cuántos proyectiles hay en el aire (las flechas clavadas, que cuelgan 10 s, no cuentan).
static func proyectiles_en_vuelo_de(arbol: SceneTree) -> int:
	var n := 0
	for p: Node in arbol.get_nodes_in_group(&"proyectiles"):
		if p is Flecha and not (p as Flecha).en_vuelo():
			continue
		n += 1
	return n


func proyectiles_en_vuelo() -> int:
	return proyectiles_en_vuelo_de(get_tree())


## Su bola: el director espera a que se resuelva (un solo fuego a la vez).
func _al_lanzar_el_jefe(bola: BolaFuego) -> void:
	_bolas_jefe.append(bola)
	lacayos.director.retrasar(pausa_director)


func _al_herir_mago(_dano: int) -> void:
	if estado != Estado.FASE1:
		return
	lacayos.herir_jefe()
	_t_sin_herir = 0.0
	_resus = 0
	if _t_aviso > 0.0:
		_t_aviso = 0.0
		interfaz.ocultar_aviso()


func _al_recuperarse() -> void:
	if estado != Estado.FASE1:
		return
	# Al puesto más alejado del caballero; los escoltas le siguen solos.
	var mejor := 0
	var mejor_d := -1.0
	var c := Vector2(to_local(jugador.global_position).x, to_local(jugador.global_position).z)
	for i in MapaCamara.PUESTOS_MAGO.size():
		var d := MapaCamara.PUESTOS_MAGO[i].distance_to(c)
		if d > mejor_d:
			mejor_d = d
			mejor = i
	puesto_actual = mejor
	mago.retirarse_a(to_global(punto(MapaCamara.PUESTOS_MAGO[mejor])))


func _vigilar_aviso(delta: float) -> void:
	if _t_aviso > 0.0:
		_t_aviso -= delta
		return
	_t_sin_herir += delta
	if _resus >= resurrecciones_aviso or _t_sin_herir >= segundos_sin_herirle:
		_t_sin_herir = 0.0
		_resus = 0
		_t_aviso = duracion_aviso
		avisos += 1
		interfaz.mostrar_aviso(tr(&"t3_ve_a_por_el"), duracion_aviso)


# --- A 30 de vida: el tope de esta tarea ---------------------------------------------------------------

func _al_cambiar_fase(_fase: int) -> void:
	if estado != Estado.FASE1:
		return
	estado = Estado.TOPE
	mago.cancelar()
	mago.invulnerable = true  # y `fases.en_cambio()` sigue puesto: no entra nada más hasta la fase 2
	lacayos.desmoronar_todos()
	if _t_aviso > 0.0:
		interfaz.ocultar_aviso()
		_t_aviso = 0.0
	mago.volar_a(to_global(punto(MapaCamara.CENTRO_SALA)), 0.0, 1.0)
	await mago.ha_llegado
	if estado == Estado.TOPE and mago.esta_vivo():
		mago.conjurar_grande()


# --- Muerte del caballero (§5.9) ----------------------------------------------------------------------

func _al_morir_caballero() -> void:
	_activo_al_morir = estado != Estado.ESPERA
	if not _activo_al_morir:
		return
	lacayos.director.pausar()
	sello_entrada.apagar(0.3)  # la entrada queda abierta hasta volver a cruzar el umbral
	mago.cancelar()


func _al_reaparecer(revivido: bool) -> void:
	if not revivido or not _activo_al_morir:
		return
	_activo_al_morir = false
	_reiniciar_todo()


## Con la pantalla en negro: todo desde el principio, los nueve en pie en el corro, el jefe de espaldas con la vida llena.
func _reiniciar_todo() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
		n.queue_free()
	_bolas_jefe.clear()
	interfaz.ocultar_aviso()
	interfaz.barra_jefe().ocultar()
	camara.forzar_lejos(ZONA, false)
	_t_aviso = 0.0
	_t_bola = 0.0
	bolas_lanzadas = 0
	sello_entrada.apagar(0.0)
	_al_corro()


# --- Piezas de la cinemática ---------------------------------------------------------------------------

## El jefe se gira hacia el caballero en «segundos» s (despacio) y desde entonces le mira.
func girar_mago_hacia_caballero(segundos: float) -> void:
	var d := jugador.global_position - mago.global_position
	var meta := atan2(d.x, d.z)
	var t := create_tween()
	t.tween_property(mago, "mirada", meta, segundos).from(mago.mirada).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	t.finished.connect(func() -> void:
		if is_instance_valid(mago):
			mago.objetivo = jugador)


## La barra del jefe aparece y se llena (0,8 s).
func mostrar_barra() -> void:
	interfaz.barra_jefe().vincular(mago, tr(&"t3_jefe"), MARCAS)


## La llama de la pila tiembla, se estira en un hilo blanco y entra en el farolillo del mago: la pila queda a oscuras.
func llama_al_farolillo(segundos: float) -> void:
	if not _llama_pila:
		return
	var destino := _farolillo.global_position
	var t := create_tween().set_parallel()
	t.tween_property(_llama_pila, "global_position", destino, segundos).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	t.tween_property(_llama_pila, "scale", Vector3(0.35, 2.2, 0.35), segundos * 0.7)
	await t.finished
	_llama_pila.visible = false
	_farolillo.visible = true


var _posicion_llama := Vector3.ZERO


func _crear_farolillo() -> void:
	if _llama_pila:
		_posicion_llama = _llama_pila.position
	_farolillo = Node3D.new()
	_farolillo.name = "Farolillo"
	var mano := mago.modelo.find_child("mano_L", true, false) as Node3D
	(mano if mano else mago).add_child(_farolillo)
	if not mano:
		_farolillo.position = Vector3(0.3, 1.0, 0.0)
	var esfera := MeshInstance3D.new()
	esfera.mesh = Recursos.obtener(&"farolillo_malla", func() -> SphereMesh:
		var m := SphereMesh.new()
		m.radius = 0.06
		m.height = 0.12
		return m) as Mesh
	esfera.material_override = Recursos.obtener(&"farolillo_mat", func() -> StandardMaterial3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.WHITE
		mat.emission_enabled = true
		mat.emission = Color.WHITE
		mat.emission_energy_multiplier = 3.0
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return mat) as StandardMaterial3D
	_farolillo.add_child(esfera)
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.74, 0.84, 1.0)  # blanco azulado, como la pila: el blanco puro es solo de las llamitas
	luz.light_energy = 1.2
	luz.omni_range = 3.0
	_farolillo.add_child(luz)
	_farolillo.visible = false
