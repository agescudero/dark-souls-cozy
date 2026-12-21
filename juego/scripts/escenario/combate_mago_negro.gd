class_name CombateMagoNegro
extends Node3D
## El combate de la cámara de la llama (tutorial 03, ③–⑧; tareas t3-ritual-fase1 y t3-fases-vuelo; SPEC en juego/tasks/).
## Hijo de `TramoCamara`, en su origen: todo en coordenadas locales del tramo. Gobierna al mago negro, a los nueve
## esqueletos (`LacayosMago`), los dos sellos, la barra del jefe, el aviso y la cámara.
##   ESPERA     el corro en marcha, de espaldas al caballero, hasta que cruza el umbral (z = 25, de x = 18 a 22).
##   CINEMATICA la primera vez (`CinematicaMago.reproducir`); ENTRADA la corta de 1,0 s tras morir.
##   FASE1      el mago a ras de suelo en B1/B2/B3, una bola cada 8 s; los lacayos pelean y se levantan a los 7 s.
##   CAMBIO     2,5 s entre fases con el jefe invulnerable (`FasesVueloMago.cambiar`); FASE2…FASE4 el vuelo (`FasesVueloMago`);
##   DERROTA    vida 0: clip de derrota y los esqueletos desmoronados (lo demás, en `t3-derrota-sombrero`).
## Al morir el caballero la sala vuelve a empezar de cero con la pantalla en negro (§5.9).

enum Estado { ESPERA, CINEMATICA, ENTRADA, FASE1, CAMBIO, FASE2, FASE3, FASE4, DERROTA }

signal llama_llego  ## la tercera llamita ha llegado a la pila (⑩): de ella resurge el cristal drazgo (`CristalPila`)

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
@export_group("Recordatorio de devolver (fases 2–4)")
@export var t_recordatorio := 4.0  ## s que se queda «t2_devolver_recordatorio»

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
var vuelo: FasesVueloMago  ## cambios de fase y vuelos (fases 2–4)
var derrota: DerrotaMago  ## el final (⑨, ⑩): llamitas, sombrero, sellos y salida (t3-derrota-sombrero)
var recordatorio := RecordatorioDevolucion.new()
var recordatorios := 0  ## veces que ha salido el recordatorio (lo cuenta el piloto)

var _llama_pila: Node3D
var _farolillo: Node3D
var _t_bola := 0.0
var _siguiente_bola := 0.0
var _espera_fuego := 0.0
var _t_sin_herir := 0.0
var _resus := 0
var _t_aviso := 0.0
var _t_recordatorio := 0.0
var _activo_al_morir := false
var _bolas_jefe: Array = []  ## las suyas que siguen en el aire


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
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
	vuelo = FasesVueloMago.new()
	vuelo.name = "FasesVuelo"
	add_child(vuelo)
	derrota = DerrotaMago.new()
	derrota.name = "Derrota"
	derrota.combate = self
	add_child(derrota)
	_buscar.call_deferred()


func _buscar() -> void:
	if apagado:
		return
	jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	_llama_pila = get_parent().find_child("LlamaPila", true, false) as Node3D
	if jugador:
		jugador.murio.connect(_al_morir_caballero)
	if EstadoJuego.mago_negro_vencido:  # recarga con el jefe ya vencido (§5.9): no hay combate que repetir
		recargar_vencido()
		return
	mago.herido.connect(_al_herir_mago)
	mago.recuperado.connect(_al_recuperarse)
	mago.fase_cambiada.connect(_al_cambiar_fase)
	mago.bola_lanzada.connect(_al_lanzar_el_jefe)
	lacayos.construir(get_parent() as Node3D, mago, jugador)
	lacayos.levantado.connect(func(_e: Enemigo) -> void: _resus += 1)
	vuelo.construir(self)
	vuelo.cambio_terminado.connect(_al_terminar_cambio)
	mago.derrotado.connect(_al_derrotar)
	_crear_farolillo()
	_al_corro()


## Para los guiones que cruzan el tramo probando otra cosa: sin jefe, sin esqueletos, sin sellos y sin trigger.
func apagar() -> void:
	if apagado:
		return  # F9 o un avance repetidos: ya está
	apagado = true
	if is_instance_valid(vuelo):
		vuelo.parar()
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
		Estado.CAMBIO, Estado.FASE2, Estado.FASE3, Estado.FASE4:
			_bucle_vuelo(delta)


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
	camara.duelo(mago, to_global(punto(MapaCamara.CENTRO_SALA)))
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
	_limpiar_bolas()
	lacayos.director.bloqueado = not _bolas_jefe.is_empty()
	_vigilar_aviso(delta)
	if mago.invulnerable or mago.en_vuelo or mago.aturdido():
		return  # el reloj de la bola corre solo con el mago en su puesto, sin aturdir
	_t_bola += delta
	if _t_bola < _siguiente_bola:
		return
	if not fuego_libre():
		_espera_fuego += delta
		if _espera_fuego < espera_fuego_max:
			return
	_t_bola = 0.0
	_siguiente_bola = cadencia_bola
	_espera_fuego = 0.0
	bolas_lanzadas += 1
	lacayos.director.retrasar(pausa_director)
	mago.lanzar_bola()


## Cambio de fase y vuelo (fases 2–4): el jefe manda en el fuego. En el cambio, nadie tira; en la fase 4, L6–L9 solo en el hueco
## que abre `FasesVueloMago` (cuando ya no queda ninguna bola suya en el aire); en la 2 y la 3 no queda ninguno en pie.
func _bucle_vuelo(delta: float) -> void:
	_limpiar_bolas()
	lacayos.director.bloqueado = estado == Estado.CAMBIO or not _bolas_jefe.is_empty() \
			or (estado == Estado.FASE4 and not vuelo.hueco_de_tiro)
	if _t_recordatorio > 0.0:
		_t_recordatorio -= delta
		return
	if estado != Estado.CAMBIO and recordatorio.toca():
		recordatorio.reiniciar()
		recordatorios += 1
		_t_recordatorio = t_recordatorio
		interfaz.mostrar_aviso(tr(&"t2_devolver_recordatorio"), t_recordatorio)


func _limpiar_bolas() -> void:
	for i in range(_bolas_jefe.size() - 1, -1, -1):
		if not is_instance_valid(_bolas_jefe[i]):
			_bolas_jefe.remove_at(i)


## Ya no queda en el aire ninguna bola del jefe (se paró, se devolvió, esquivó o explotó).
func bolas_del_jefe_resueltas() -> bool:
	_limpiar_bolas()
	return _bolas_jefe.is_empty()


## «Un solo fuego a la vez»: ni hay un tirador preparando el tiro ni queda un proyectil en el aire.
func fuego_libre() -> bool:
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
	if estado == Estado.FASE2 or estado == Estado.FASE3 or estado == Estado.FASE4:
		bola.resuelta.connect(recordatorio.anotar)
	if estado == Estado.FASE1:  # en la fase 4 manda el hueco (`bloqueado`), no este retraso
		lacayos.director.retrasar(pausa_director)


func _al_herir_mago(_dano: int) -> void:
	if estado == Estado.FASE2 or estado == Estado.FASE3 or estado == Estado.FASE4:
		lacayos.herir_jefe()  # le devuelven una bola: las cuentas de resurrección vuelven a cero
		return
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


# --- Cambios de fase, vuelo y derrota (t3-fases-vuelo) --------------------------------------------------

## Cruza 30, 20 o 10 de vida: 2,5 s de cambio (el jefe invulnerable y sin fuego) y empieza la fase siguiente.
func _al_cambiar_fase(fase: int) -> void:
	if estado != Estado.FASE1 and estado != Estado.FASE2 and estado != Estado.FASE3:
		return
	estado = Estado.CAMBIO
	if _t_aviso > 0.0:
		interfaz.ocultar_aviso()
		_t_aviso = 0.0
	vuelo.cambiar(fase)


func _al_terminar_cambio(fase: int) -> void:
	if estado == Estado.CAMBIO:
		estado = (Estado.FASE2 + fase - 2) as Estado


## Vida 0: los esqueletos se desmoronan sin soltar esperanza, se borran los proyectiles, el caballero no puede ser herido y
## `DerrotaMago` lleva el resto (cámara lenta y zoom, farolillo y llamitas, sombrero, sellos, salida). El clip de derrota
## (84 fotogramas) lo anima `MagoNegro.derrotar()`.
func _al_derrotar() -> void:
	if estado == Estado.DERROTA or estado == Estado.ESPERA:
		return
	estado = Estado.DERROTA
	vuelo.detener()
	lacayos.desmoronar_todos()
	for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
		n.queue_free()
	_bolas_jefe.clear()
	interfaz.ocultar_aviso()
	jugador.invulnerable_guion = true
	var caida := punto_de_caida()
	derrota.empezar(caida)
	mago.derrotar(caida)


## Recarga con `mago_negro_vencido` (§5.9; también el avance «tras el mago» del menú): sin jefe ni esqueletos; la sala queda como la dejó la derrota. El sombrero está en
## (20, 19,7), con aviso y los sellos ardiendo si aún no se ha inspeccionado; si ya, sin brillo, sellos apagados y la túnica y
## el bastón otra vez obtenidos (el `Equipo` vive en el caballero, no sobrevive a la escena). La entrada queda abierta: es
## por donde se llega, desde el memorial de K.
func recargar_vencido() -> void:
	estado = Estado.DERROTA
	apagado = true
	if _llama_pila:
		_llama_pila.visible = false  # en su lugar flota el cristal (t3-cristal-pila)
	set_physics_process(false)
	if is_instance_valid(vuelo):
		vuelo.queue_free()
	mago.queue_free()
	lacayos.queue_free()
	sello_entrada.apagar(0.0)
	derrota.al_recargar()


## Las posiciones del farolillo que rompe `DerrotaMago` (el fotograma 54) y su luz se apagan.
func farolillo_global() -> Vector3:
	return _farolillo.global_position if _farolillo else mago.global_position + Vector3.UP * 1.2


func ocultar_farolillo() -> void:
	if _farolillo:
		_farolillo.visible = false


## La llama que el mago se llevó vuelve volando desde «desde» (mundo) hasta la pila y la enciende (⑨, fotograma 54).
func llama_a_la_pila(segundos: float, desde: Vector3) -> void:
	if not _llama_pila:
		return
	var padre := _llama_pila.get_parent() as Node3D
	var destino := padre.to_global(_posicion_llama) if padre else _llama_pila.global_position
	_llama_pila.visible = true
	_llama_pila.scale = Vector3(0.35, 2.2, 0.35)
	_llama_pila.global_position = desde
	var t := create_tween().set_parallel()
	t.tween_property(_llama_pila, "global_position", destino, segundos).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property(_llama_pila, "scale", Vector3.ONE, segundos * 0.8).set_delay(segundos * 0.2)
	await t.finished
	if is_instance_valid(_llama_pila):
		Efectos.onda(get_parent(), destino + Vector3.UP * 0.4, 1.0)
		Efectos.chispas(get_parent(), destino + Vector3.UP * 0.4)
		Sonidos.reproducir(&"esperanza", destino)
		_llama_pila.visible = false  # ya no se enciende la llama blanca: resurge el cristal (tutorial 04, ①)
		llama_llego.emit()




## «2 m hacia el centro desde la esquina más cercana» al jefe, en mundo (§⑨): (15,4, 13,4), (24,6, 13,4), (24,6, 22,6) o (15,4, 22,6).
func punto_de_caida() -> Vector3:
	var yo := to_local(mago.global_position)
	var mejor := Vector2.ZERO
	var mejor_d := INF
	for esquina: Vector2 in MapaCamara.BRASEROS:
		var d := esquina.distance_to(Vector2(yo.x, yo.z))
		if d < mejor_d:
			mejor_d = d
			mejor = esquina
	var centro := MapaCamara.CENTRO_SALA
	var p := mejor.move_toward(centro, 2.0)
	return to_global(punto(p))


# --- Muerte del caballero (§5.9) ----------------------------------------------------------------------

func _al_morir_caballero() -> void:
	derrota.al_morir_caballero()
	_activo_al_morir = estado != Estado.ESPERA and estado != Estado.DERROTA
	if not _activo_al_morir:
		return
	vuelo.parar()
	lacayos.director.pausar()
	sello_entrada.apagar(0.3)  # la entrada queda abierta hasta volver a cruzar el umbral
	mago.cancelar()


## Contrato «reiniciables» (ReinicioMundo): si el caballero murió con el combate en curso y el jefe no está vencido, todo
## empieza de nuevo desde la fase 1 (con el jefe vencido no hay combate que repetir).
func reiniciar_mundo() -> void:
	if not _activo_al_morir or EstadoJuego.mago_negro_vencido:
		return
	_activo_al_morir = false
	_reiniciar_todo()


## Con la pantalla en negro: todo desde el principio, los nueve en pie en el corro, el jefe de espaldas con la vida llena.
func _reiniciar_todo() -> void:
	vuelo.parar()
	recordatorio.reiniciar()
	_t_recordatorio = 0.0
	for n: Node in get_tree().get_nodes_in_group(&"proyectiles"):
		n.queue_free()
	_bolas_jefe.clear()
	interfaz.ocultar_aviso()
	interfaz.barra_jefe().ocultar()
	camara.forzar_lejos(ZONA, false)
	camara.terminar_duelo()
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
