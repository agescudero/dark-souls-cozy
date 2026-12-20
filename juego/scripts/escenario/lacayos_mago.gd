class_name LacayosMago
extends Node
## Los nueve esqueletos del mago negro (tarea t3-ritual-fase1): el corro del ritual, sus papeles en la fase 1 (L1–L3
## acosan, L4 y L5 escoltan, L6–L9 tiran por turnos, un solo fuego a la vez) y sus resurrecciones: cada caído empieza una
## cuenta de 10 s (`CuentasResurreccion`); a los 8,5 s sale el hilo violeta del bastón del mago y se alza de sus huesos;
## herir al mago pone las cuentas a cero y rompe los hilos. Lo crea y lo manda `CombateMagoNegro`.

signal levantado(e: Enemigo)  ## ha terminado de alzarse y vuelve a pelear
signal cayo(e: Enemigo)  ## ha muerto en el combate (empieza su cuenta)
signal alzados_en_corro  ## los nueve están en pie tras el cambio a la fase 4

const ESCENAS := {
	&"espada": "res://escenas/esqueleto_sin_escudo.tscn", &"escudo": "res://escenas/esqueleto.tscn",
	&"arquero": "res://escenas/arquero.tscn", &"mago": "res://escenas/esqueleto_mago.tscn",
}
const PROB_ESPERANZA := {&"espada": 0.25, &"escudo": 0.30, &"arquero": 0.30, &"mago": 0.50}
const GRUPO_TAJO := &"t3_tajo"
const L_ESCOLTAS := [3, 4]  ## L4 y L5 (índices)
const L_TIRADORES := [5, 6, 7, 8]  ## L6–L9
const L_ACOSO := [0, 1, 2]  ## L1–L3

## Cada caído sortea su propia duración de resurrección (arreglar-mago-negro): entre estos dos valores.
@export var t_en_pie_min := 6.0  ## s mínimos desde que cae hasta que está en pie
@export var t_en_pie_max := 14.0  ## s máximos
@export var t_hilo_antes := 1.5  ## s antes de alzarse en que sale el hilo (lo que tarda en salir del suelo)
@export var fraccion_huesos := 0.6  ## parte de su cuenta tras la que aparece el montón de huesos (el cuerpo ya se ha hundido)
## En la fase 4 (los nueve alzados en el corro) tardan más en volver: da tiempo a limpiar la sala antes de encarar al jefe.
@export var factor_f4 := 1.6
var _factor_act := 1.0  ## 1 en la fase 1; `factor_f4` en la 4
var _rng := RandomNumberGenerator.new()
@export var vel_puestos := 2.4  ## m/s de la marcha de arqueros y magos a su puesto
@export var vista_acoso := 20.0  ## m: vista y correa de L1–L3 (toda la sala)
@export var intervalo_tiro := 3.0  ## s entre tiros con 3–4 tiradores vivos
@export var intervalo_tiro_pocos := 3.5  ## s con 1–2
@export var cadencia_tajo := 0.9  ## s entre dos tajos de los cinco de espada
@export var espera_tiros_f4 := 3.0  ## s hasta el primer tiro de L6–L9 tras alzarse en la fase 4
@export var intervalo_tiro_f4 := 1.5  ## s de hueco acumulado entre un tiro y el siguiente en la fase 4 (el reloj solo corre en el hueco)

var lacayos: Array[Enemigo] = []  ## L1…L9, en ese orden
var director: DirectorDisparos
var cuentas := CuentasResurreccion.new()
var escoltas: Array[EscoltaMago] = []
var activo := false  ## en combate: las muertes cuentan, hay hilos y turnos
var levantados := 0  ## resurrecciones terminadas desde que empezó el combate

var _tramo: Node3D
var _mago: MagoNegro
var _jugador: Jugador
var _hilos := {}  ## Enemigo → HiloResurreccion
var _huesos_en := {}  ## Enemigo → punto donde alzarse
var _marchando := {}  ## Enemigo → puesto al que anda (arqueros y magos)
var _t_pulso := 0.0
var _pendientes_corro := 0  ## los que aún se alzan en el corro (fase 4)
var _en_corro := false


func construir(tramo: Node3D, mago: MagoNegro, jugador: Jugador) -> void:
	_tramo = tramo
	_mago = mago
	_jugador = jugador
	_rng.randomize()
	director = DirectorDisparos.new()
	director.name = "Director"
	director.intervalo = intervalo_tiro
	director.intervalos_por_vivos = PackedFloat32Array([intervalo_tiro_pocos, intervalo_tiro_pocos, intervalo_tiro, intervalo_tiro])
	add_child(director)
	var pila := MapaCamara.PILA
	for fila: Array in MapaCamara.LACAYOS:
		var tipo: StringName = fila[1]
		var corro: Vector2 = fila[2]
		var e := (load(ESCENAS[tipo]) as PackedScene).instantiate() as Enemigo
		e.name = String(fila[0])
		e.position = Vector3(corro.x, MapaCamara.ALTURA_CAMARA, corro.y)
		e.rotation.y = atan2(pila.x - corro.x, pila.y - corro.y)  # mirando a la llama
		e.sigilo = false
		e.rearmarse = false
		e.reinicio_memorial = false
		e.objetivo = _jugador
		e.suelta_esperanza = true
		e.prob_esperanza = PROB_ESPERANZA[tipo]
		e.t_alzarse = t_hilo_antes
		if e is Esqueleto:
			var s := e as Esqueleto
			s.vista = vista_acoso
			s.correa = vista_acoso
			s.recupera_vida = false
			s.grupo_ataque = GRUPO_TAJO
			s.cadencia_grupo = cadencia_tajo
		if e is Arquero:
			(e as Arquero).usar_mitad = false
		_tramo.add_child(e)
		lacayos.append(e)
		e.murio.connect(_al_morir.bind(e))
	for i: int in L_TIRADORES:
		director.registrar(lacayos[i])
	for i: int in L_ACOSO:
		(lacayos[i] as Esqueleto).ancla_correa = _tramo.to_global(_a3(MapaCamara.CENTRO_SALA))
	for i: int in L_ESCOLTAS.size():
		var esc := EscoltaMago.new()
		esc.name = "Escolta%d" % (i + 1)
		add_child(esc)
		esc.configurar(lacayos[L_ESCOLTAS[i]] as Esqueleto, _mago, _jugador, 1.0 if i == 0 else -1.0)
		esc.activo = false
		escoltas.append(esc)
	set_physics_process(false)


func _a3(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaCamara.ALTURA_CAMARA, p.y)


# --- El corro ----------------------------------------------------------------------------------------

## Todos en el corro, vivos, de guion, mirando a la llama y con los ojos al 40 % latiendo a la vez. Es el estado de partida y
## el de la vuelta a empezar (también al morir el caballero: todo desde el principio).
func al_corro() -> void:
	activo = false
	levantados = 0
	set_physics_process(false)
	director.pausar()
	director.bloqueado = false
	for e: Enemigo in _hilos.keys():
		_hilos[e].quitar()
	_hilos.clear()
	_huesos_en.clear()
	_marchando.clear()
	cuentas.vaciar()
	cuentas.reanudar()
	for esc in escoltas:
		esc.activo = false
	var pila := MapaCamara.PILA
	for i in lacayos.size():
		var e := lacayos[i]
		var corro: Vector2 = MapaCamara.LACAYOS[i][2]
		e.restablecer(_tramo.to_global(_a3(corro)))
		e.cambiar_puesto(e.global_position)
		e.mirada = atan2(pila.x - corro.x, pila.y - corro.y)
		e.modelo.rotation.y = e.mirada
		e.guionizar(false)
		e.brillar(0.4, 0.01)
	_en_corro = true
	_t_pulso = 0.0


func _process(delta: float) -> void:
	if not _en_corro:
		return
	# Los ojos al 40 %, latiendo a la vez.
	_t_pulso += delta
	var f := 0.4 + 0.12 * sin(_t_pulso * 3.0)
	for e in lacayos:
		if e.estado == Enemigo.Estado.GUION:
			e.brillar(f, 0.05)


## Los nueve se giran a la vez hacia el caballero (el chasquido de la cinemática).
func girar_cabezas() -> void:
	for e in lacayos:
		e.mirada = atan2(_jugador.global_position.x - e.global_position.x, _jugador.global_position.z - e.global_position.z)
		e.brillar(1.0, 0.2)
	Sonidos.reproducir(&"huesos", _mago.global_position)


# --- La fase 1 ---------------------------------------------------------------------------------------

## Empieza a pelear: los de a pie, de golpe; los arqueros y magos, andando a su puesto (2,4 m/s) y luego a tirar. En la
## fase 1, L4 y L5 escoltan al mago; en la 4 (`escoltan` = false) acosan como L1–L3.
func empezar(espera_tiros := 2.0, escoltan := true) -> void:
	# Tiempos de resurrección: los de la fase 1; más largos en la 4 (escoltan = false).
	_factor_act = 1.0 if escoltan else factor_f4
	_en_corro = false
	activo = true
	set_physics_process(true)
	for i in lacayos.size():
		var e := lacayos[i]
		e.brillar(1.0, 0.2)
		if i in L_TIRADORES:
			var p: Vector2 = MapaCamara.LACAYOS[i][3]
			if e.estado != Enemigo.Estado.GUION:
				e.guionizar(false)  # (en la fase 4 vienen de alzarse, no del corro)
			_marchando[e] = _tramo.to_global(_a3(p))
		else:
			e.cambiar_puesto(e.global_position)
			e.desguionizar()
	for i in escoltas.size():
		escoltas[i].activo = escoltan
		var s := lacayos[L_ESCOLTAS[i]] as Esqueleto
		if escoltan:
			s.correa = PlanEscolta.RADIO_PELEA
		else:  # acosa como L1–L3: toda la sala
			s.correa = vista_acoso
			s.ancla_correa = _tramo.to_global(_a3(MapaCamara.CENTRO_SALA))
			s.cambiar_puesto(s.global_position)
	if escoltan:  # los intervalos de la fase 1; en la 4 el reloj del director solo corre en el hueco de tiro: más cortos
		director.intervalo = intervalo_tiro
		director.intervalos_por_vivos = PackedFloat32Array([intervalo_tiro_pocos, intervalo_tiro_pocos, intervalo_tiro, intervalo_tiro])
	else:
		director.intervalo = intervalo_tiro_f4
		director.intervalos_por_vivos = PackedFloat32Array([intervalo_tiro_f4, intervalo_tiro_f4, intervalo_tiro_f4, intervalo_tiro_f4])
	director.activar(DirectorDisparos.Modo.TURNOS, espera_tiros)  # el primero sale tras «espera_tiros» s


func _physics_process(delta: float) -> void:
	if not _mago:
		return  # aún sin construir (el combate construye en diferido)
	_marchar(delta)
	var r := cuentas.avanzar(delta)
	for e: Enemigo in r[&"hilo"]:
		_empezar_alzar(e)
	for e: Enemigo in r[&"en_pie"]:
		_terminar_cuenta(e)
	var baston := _mago.punto_baston()
	for e: Enemigo in _hilos.keys():
		var h: HiloResurreccion = _hilos[e]
		if not is_instance_valid(h):
			continue
		h.poner_progreso(cuentas.progreso(e))
		if cuentas.tiene_hilo(e):
			h.conectar_hilo(baston)
		elif cuentas.progreso(e) >= fraccion_huesos and e.estado == Enemigo.Estado.MUERTO:
			h.mostrar_huesos(true)


func _marchar(delta: float) -> void:
	for e: Enemigo in _marchando.keys():
		if not is_instance_valid(e) or e.estado == Enemigo.Estado.MUERTO:
			_marchando.erase(e)
			continue
		var meta: Vector3 = _marchando[e]
		var d := meta - e.global_position
		d.y = 0.0
		if d.length() <= vel_puestos * delta:
			e.global_position = Vector3(meta.x, e.global_position.y, meta.z)
			e.velocity = Vector3.ZERO
			e.cambiar_puesto(e.global_position)
			e.desguionizar()
			_marchando.erase(e)
			_asegurar_director()
			continue
		e.mirada = atan2(d.x, d.z)
		e.velocity = d.normalized() * vel_puestos


# --- Muertes y resurrecciones ------------------------------------------------------------------------

func _al_morir(e: Enemigo) -> void:
	if not activo:
		return
	_marchando.erase(e)
	cuentas.alta_sorteada(e, _rng, t_en_pie_min, t_en_pie_max, _factor_act, t_hilo_antes)
	cayo.emit(e)
	var h := _hilos.get(e) as HiloResurreccion
	if not is_instance_valid(h):
		h = HiloResurreccion.crear(_tramo, Vector3(e.global_position.x, e.global_position.y, e.global_position.z))
		_hilos[e] = h
	h.mostrar_huesos(false)
	h.poner_progreso(0.0)


## A los 8,5 s: el hilo sale del bastón y el esqueleto empieza a alzarse de sus huesos.
func _empezar_alzar(e: Enemigo) -> void:
	var h := _hilos.get(e) as HiloResurreccion
	var donde := e.global_position
	var i := lacayos.find(e)
	if i in L_TIRADORES:
		donde = _tramo.to_global(_a3(MapaCamara.LACAYOS[i][3]))  # arqueros y magos, en su puesto
	_huesos_en[e] = donde
	if is_instance_valid(h):
		h.global_position = Vector3(donde.x, h.global_position.y, donde.z)
		h.mostrar_huesos(true)
		h.conectar_hilo(_mago.punto_baston())
	Sonidos.reproducir(&"huesos", donde)
	if not e.alzado.is_connected(_al_alzarse.bind(e)):
		e.alzado.connect(_al_alzarse.bind(e), CONNECT_ONE_SHOT)
	e.alzarse_de_huesos(donde)


func _al_alzarse(e: Enemigo) -> void:
	if not activo:
		return
	levantados += 1
	e.cambiar_puesto(e.global_position)
	e.brillar(1.0, 0.2)
	_asegurar_director()
	levantado.emit(e)


## A los 10 s la cuenta termina: fuera hilo y anillo. (El esqueleto ya está de pie o lo estará en un fotograma.)
func _terminar_cuenta(e: Enemigo) -> void:
	var h := _hilos.get(e) as HiloResurreccion
	if is_instance_valid(h):
		h.quitar()
	_hilos.erase(e)
	_huesos_en.erase(e)
	_asegurar_director()


## Han herido al mago: cuentas a cero, hilos rotos y los que se estuvieran alzando vuelven a caer.
func herir_jefe() -> void:
	var rotos := cuentas.herir_jefe()
	for e: Enemigo in rotos:
		e.cancelar_alzarse()
		if e.alzado.is_connected(_al_alzarse.bind(e)):
			e.alzado.disconnect(_al_alzarse.bind(e))
	for e: Enemigo in _hilos.keys():
		var h: HiloResurreccion = _hilos[e]
		if is_instance_valid(h):
			if e in rotos:
				h.romper()
			else:
				h.poner_progreso(0.0)


## El mago pasa de fase o el combate se detiene: las cuentas y los hilos paran.
func detener_cuentas() -> void:
	cuentas.pausar()
	cuentas.vaciar()
	for e: Enemigo in _hilos.keys():
		e.cancelar_alzarse()
		_hilos[e].quitar()
	_hilos.clear()


## A 30 de vida: los que sigan en pie (o alzándose) se desmoronan de golpe, sin sortear esperanza.
func desmoronar_todos() -> void:
	activo = false
	director.pausar()
	detener_cuentas()
	for esc in escoltas:
		esc.activo = false
	for e in lacayos:
		if e.estado != Enemigo.Estado.MUERTO:
			e.restablecer(e.global_position)
			e.morir_ya()
	set_physics_process(false)


## Cambio de fase: sin tiros ni resurrecciones mientras dura (los que sigan en pie siguen peleando hasta desmoronarse).
func pausar_combate() -> void:
	activo = false
	director.pausar()
	detener_cuentas()


## Cambio a la fase 4: los nueve se alzan a la vez en el corro del ritual (1,5 s, como los resucitados); al estar todos en
## pie, L1–L5 acosan, L6–L9 andan a su puesto y el director reparte turnos. Emite `alzados_en_corro`.
func alzar_en_corro() -> void:
	activo = false
	set_physics_process(true)
	director.pausar()
	cuentas.vaciar()
	cuentas.reanudar()
	_pendientes_corro = lacayos.size()
	var pila := MapaCamara.PILA
	for i in lacayos.size():
		var e := lacayos[i]
		var corro: Vector2 = MapaCamara.LACAYOS[i][2]
		var donde := _tramo.to_global(_a3(corro))
		e.mirada = atan2(pila.x - corro.x, pila.y - corro.y)
		if e.estado != Enemigo.Estado.MUERTO:
			e.restablecer(donde)
			e.morir_ya()
		e.alzado.connect(_al_alzarse_en_corro.bind(e), CONNECT_ONE_SHOT)
		e.alzarse_de_huesos(donde)


func _al_alzarse_en_corro(e: Enemigo) -> void:
	e.modelo.rotation.y = e.mirada
	_pendientes_corro -= 1
	if _pendientes_corro > 0:
		return
	empezar(espera_tiros_f4, false)
	alzados_en_corro.emit()


## Si el director se paró (no quedaba ningún tirador en pie) y ya hay alguno, vuelve a repartir turnos.
func _asegurar_director() -> void:
	if activo and not director.activo and director.vivos() > 0:
		director.activar(DirectorDisparos.Modo.TURNOS, 1.0)
