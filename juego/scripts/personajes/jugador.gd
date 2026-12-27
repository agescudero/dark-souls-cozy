class_name Jugador
extends Personaje
## El protagonista: movimiento, salto, voltereta, combo de 5 ataques, guardia, parry, defensa perfecta,
## daño y muerte; equipo (coraza o túnica, espada o bastón, escudo), maná y bola de fuego.
## Componentes (objetos ayudantes que crea en _ready): Fijador (fijar enemigo), AparienciaJugador (aspecto), Carrera
## (correr y estocada en carrera), Curarse (curarse con esperanza), Aturdimiento (aturdido por un parry enemigo),
## Interaccion, Funda (guardar las armas a la espalda), DevolverProyectil (adónde sale una bola de fuego devuelta con
## el escudo) y PasosJugador (pasos y aterrizajes).
##
## Principio: la LÓGICA manda y la animación obedece. Cada estado lleva su propio reloj (t_estado) medido
## en fotogramas de animación (24 fps), así que las ventanas del combo de docs/caballero.md se comprueban
## aquí y no dependen de lo que esté pintando el AnimationTree (ver animador.gd).

signal vida_cambiada(vida: int, maxima: int)
signal murio
signal mana_cambiado(mana: int, maxima: int)  ## maxima = 0: sin túnica (la barra se oculta)
signal equipo_cambiado
signal atuendo_cambiado(id: StringName)  ## cambió de atuendo (a mitad del gesto de 0,35 s; id de Equipo.ATUENDOS; la usará la vista arcana)
signal sin_mana  ## atacó con el bastón sin maná (la interfaz hace temblar la barra)
signal levantado  ## terminó de levantarse del suelo (despertar del tutorial)
signal reaparecio(revivido: bool)  ## ya está en su sitio, con la pantalla aún en negro (revivido: tras morir)
signal curar_sin_esperanza  ## quiso curarse sin esperanza (la interfaz hace parpadear el contador)
signal parry_fallido  ## la ventana de parry se agotó sin golpe, con la guardia aún alzada (suena el «tac»)
signal proyectil_devuelto  ## el escudo devolvió una bola de fuego con tiempo perfecto (tarea bloqueo-fuego)
signal golpe_recibido(resultado: StringName)  ## cada golpe que le llega, con su resultado (lo cuenta el piloto)

## GUION: lo mueve una escena del nivel (despertar, recoger las armas...); no atiende a los mandos.
## ATURDIDO: un esqueleto con escudo le ha hecho parry (ver Aturdimiento); sin control un segundo.
enum Estado { LIBRE, RODAR, ATAQUE, BLOQUEO, HERIDO, MUERTO, BLOQUEADO, LANZAR, CAIDA, GUION, ESTOCADA, CURAR, ATURDIDO, ATUENDO }

## Combo: clip, preparación, impacto, fin de ventana, duración (fotogramas), avance (m), fuerza del golpe.
const COMBO := [
	[&"atacar_1_estocada", 4, 7, 10, 16, 0.30, 1.0],
	[&"atacar_2_tajo_izq_der", 5, 9, 12, 18, 0.22, 1.0],
	[&"atacar_3_tajo_der_izq", 4, 8, 11, 18, 0.22, 1.0],
	[&"atacar_4_tajo_izq_der", 5, 9, 13, 20, 0.30, 1.4],
	[&"atacar_5_golpe_final", 7, 11, 16, 28, 0.40, 2.0],
]
const CLIPS_ACCION: Array[StringName] = [
	&"saltar", &"rodar", &"atacar_1_estocada", &"atacar_2_tajo_izq_der", &"atacar_3_tajo_der_izq",
	&"atacar_4_tajo_izq_der", &"atacar_5_golpe_final", &"bloquear", &"recibir_dano", &"caer_bocabajo",
	&"lanzar", &"ataque_caida", &"ataque_carrera", &"curar",
	&"respetos", &"arrodillarse", &"hurgar", &"incorporarse",  # memorial (tarea mecanica-memorial)
	&"mirar_baston",  # primer fuego (tarea t3-cristal-pila; solo con la túnica)
	&"despertar", &"levantarse_dificil", &"cojear", &"lamentar",  # cinemática del despertar (tarea animacion-despertar)
]
## Bastón: el clip «lanzar» suelta la bola en el fotograma 9 y dura 24.
const ENFRIA_NIEGA := 0.4  ## s entre dos chisporroteos de la vista arcana (cambio de atuendo negado)
const LANZAR_SUELTA := 9.0
const LANZAR_FIN := 24.0
## Ataque en caída (clip «ataque_caida», ver animaciones_v3.py): la espada queda alzada en el fotograma 8 (el clip
## se congela ahí mientras cae), al tocar suelo salta al 9 y el impacto es en el 12; dura 28.
const CAIDA_ALZADA := 8.0
const CAIDA_BAJA := 9.0
const CAIDA_IMPACTO := 12.0
const CAIDA_FIN := 28.0
const CAIDA_DANO := 2
const CAIDA_RADIO := 1.0  ## en personajes (ver Medidas): la onda alcanza a quien esté pegado al caballero
const ALTURA_PERSONAJE := 0.95  ## m (sin penacho): altura mínima sobre el suelo para el ataque en caída
const RADIO_ESPADA := 0.6  ## m de la esfera de golpe de la espada, centrada ALCANCE_ESPADA por delante
const ALCANCE_ESPADA := 0.65
## Sigilo: al tocar suelo tras T_AIRE_RUIDOSO s en el aire, se le oye durante T_RUIDO_ATERRIZAJE s (ver ruido_radio()).
const T_AIRE_RUIDOSO := 0.2
const T_RUIDO_ATERRIZAJE := 0.2

@export_group("Movimiento")
## Velocidades de andar y correr: salen de Equipo.VELOCIDAD_BASE y del equipo puesto (_aplicar_velocidad()).
var vel_caminar := Equipo.VELOCIDAD_BASE * Equipo.PROPORCION_CAMINAR
var vel_correr := Equipo.VELOCIDAD_BASE
@export var factor_guardia := 0.5  ## con el escudo en alto se avanza a la mitad
@export var acel_suelo := 28.0
@export var frenada_suelo := 36.0
@export var acel_aire := 14.0
@export var giro := 16.0  ## rapidez con que el cuerpo se orienta (suavizado exponencial)

@export_group("Salto")
@export var altura_salto := 1.0  ## m; las plataformas suben de 0,45 a 0,55 m
@export var grav_subida := 24.0
@export var grav_bajada := 40.0  ## caer más rápido que subir quita sensación de globo
@export var corte_salto := 0.45  ## al soltar el botón pronto, la subida se recorta (salto variable)
@export var coyote := 0.12  ## s de gracia para saltar justo después de salir de un borde
@export var buffer_entrada := 0.15  ## s que se recuerda una pulsación hecha un poco antes de tiempo
@export var vel_caida_max := 22.0

@export_group("Voltereta")
@export var dist_rodar := 2.5
@export var t_rodar_mov := 0.6  ## s de desplazamiento; el clip dura 0,92 s pero se puede cancelar antes
@export var t_rodar_cancelar := 0.66

@export_group("Combate")
@export var vida_maxima := 3  ## sin coraza; la coraza suma un rombo (ver vida_max())
@export var t_mana := 3.0  ## s para recuperar un punto de maná (solo con la túnica puesta)
@export var t_aturdido := 0.45  ## s sin control tras recibir un golpe
@export var t_invulnerable_herido := 0.9  ## s de gracia tras un golpe (no encadenar daños)
@export var angulo_bloqueo := 80.0  ## grados a cada lado del frente que cubre el escudo
@export var ventana_parry := 0.3  ## s que dura el intento de parry (atacar con la guardia alzada)
## s sin parry tras fallarlo; cada pulsación durante ese tiempo lo reinicia (que no se pueda machacar el botón).
## Más corto que la cadencia de los esqueletos (1 s): adelantarse pierde ese tajo, no el siguiente.
@export var enfriamiento_parry := 0.75
## s tras alzar el escudo en que un bloqueo es defensa perfecta. Solo se abre al alzarlo desde abajo del todo:
## volver a pulsar mientras baja (bajada_guardia) o en alto no la renueva (tarea parry-esqueleto).
@export var ventana_perfecta := 0.2
## s que tarda el escudo en bajar al soltar defender (sigue cubriendo mientras baja). Machacando defender no llega a
## bajar: todo se bloquea normal, sin defensas perfectas. Atacar, rodar o correr cortan la bajada al instante.
@export var bajada_guardia := 0.25
## Tras devolver una bola de fuego el escudo se recobra y baja más deprisa (levantar-bajar-levantar ágil, para devolver
## una ráfaga entera): s que dura el bloqueo de la devolución y s que tarda luego el escudo en bajar al soltar defender.
@export var recobro_devolucion := 0.12
@export var bajada_devolucion := 0.07
@export var alcance_fijar := 9.0  ## m a los que se puede fijar un enemigo

@export_group("Cámara y efectos")
@export var camara: CamaraIso

var estado := Estado.LIBRE
var guardia_alta := false  ## escudo en alto ahora mismo (lo consulta quien golpea)

var _t_coyote := 0.0
var _t_buffer_salto := 0.0
var _t_buffer_ataque := 0.0
var _t_buffer_rodar := 0.0
## Botón de esquivar: pulsación corta = voltereta (al soltar); mantenido = correr (tarea correr).
var esquivar := PulsacionEsquivar.new()
var _saltando := false  ## subiendo por un salto con el botón aún pulsado
var _t_aire := 0.0
var _t_ruido_aterrizaje := 0.0  ## > 0: acaba de aterrizar y se le oye (tarea sigilo)
var _salto_propio := false  ## está en el aire por un salto suyo (no por caer de un borde): habilita el ataque en caída
var _caida_en_suelo := false  ## el ataque en caída ya ha tocado suelo (mandoble en curso)
var _onda_hecha := false
var _caida_sonada := false  ## la ventana del mandoble ya pasó: desde aquí se le vuelve a ver y oír
var _aterrizado_en := -1.0  ## t del clip saltar en que se aterrizó (-1 = no)
var _t_suelo := 0.0
var _dir_rodar := Vector3.FORWARD
var _golpe := 0
var _encadenar := false
var _golpeados: Array[Node] = []
var _espadazo_sonado := false
var _rebotado := false  ## el golpe en curso dio contra un escudo: no se encadena y se retrocede
var _invulnerable_rodar := false
var _t_gracia := 0.0  ## invulnerabilidad tras un golpe o al reaparecer
## Una escena del nivel lo hace invulnerable mientras dure (el ritual del memorial, la salida cerrada del tutorial).
var invulnerable_guion := false
var _t_parry := 0.0  ## > 0: intento de parry en curso
var _t_sin_parry := 0.0  ## > 0: parry desactivado por haber atacado fuera de tiempo
var _contraataque := false  ## el ataque en curso es la respuesta a un parry: un solo tajo, no encadena
var _t_sin_entrada := 0.0  ## > 0: se ignoran los botones (p. ej. el que cerró el menú de pausa)
var _t_desde_guardia := 99.0  ## s desde que se alzó el escudo (desde abajo del todo)
## s que le quedan al escudo alzado si se suelta defender: lleno (bajada_guardia) mientras se mantiene o se para un
## golpe; al soltar, cuenta atrás (la bajada). 0: el escudo baja ya.
var _t_bajada := 0.0
var _bajada_total := 0.0  ## s que dura esta bajada del escudo (bajada_guardia; menos tras devolver una bola de fuego)
var _devolviendo := false  ## el bloqueo en curso es el de una bola devuelta (recobro corto)
var _defendia := false  ## defender estaba pulsado en el fotograma anterior (flanco de la defensa perfecta)
## Enemigo fijado (lo leen la cámara, la bola de fuego y el piloto). Lo gestiona el componente Fijador.
var fijado: Node3D:  ## cualquier «fijable» (Fijador): un enemigo o un cristal
	get: return fijador.objetivo if fijador else null
	set(v): fijador.objetivo = v
var fijador: Fijador
var carrera: Carrera
var curarse: Curarse
var cambio_atuendo: CambioAtuendo  ## cambio rápido de atuendo con la cruceta (tarea atuendo-rapido)
var _niega_hasta_ms := 0  ## hasta cuándo (reloj de juego) no se repite el chisporroteo de la vista arcana
var aturdimiento: Aturdimiento  ## aturdido por el parry de un esqueleto (tarea mejora-esqueletos)
var interaccion: Interaccion
var funda: Funda
var pasos: PasosJugador  ## sonido de los pasos (con los pies de la animación) y de los aterrizajes
var guion: GuionJugador  ## tenderse, levantarse y andar solo mientras un guion del nivel tiene el control
var _devolvedor: DevolverProyectil
var apariencia: AparienciaJugador
var equipo: Equipo = Equipo.new()
## Reserva de maná. Empieza llena; solo se ve, se gasta y se recupera con una pieza que dé maná (la túnica).
## Quitarse la túnica no la vacía ni la rellena: así cambiar de ropa no sirve para recargar.
var mana := Equipo.MANA_INICIAL
## Daño que el mínimo de 1 rombo se tragó al cambiar de equipo (ver VidaPorEquipo): alternar no cura.
var dano_oculto := 0
var _t_recarga := 0.0
var _lanzado := false
var _gesto_fuego := false  ## el gesto del primer fuego (`mirar_baston`) está en curso antes de soltar la bola (`PrimerFuego`)
var _cristal_encendido := false

@onready var punto_seguro: Vector3 = global_position


func _ready() -> void:
	add_to_group(&"jugador")
	collision_layer = Capas.JUGADOR
	mirada = PI
	vida = vida_max()
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, CLIPS_ACCION, vel_caminar, vel_correr, true, true)
	_aplicar_velocidad()
	apariencia = AparienciaJugador.new(self, modelo)
	apariencia.aplicar(equipo)
	fijador = Fijador.new(self, alcance_fijar)
	carrera = Carrera.new(self)
	curarse = Curarse.new(self)
	cambio_atuendo = CambioAtuendo.new(self)
	aturdimiento = Aturdimiento.new(self)
	interaccion = Interaccion.new(self)
	funda = Funda.new(self)
	_devolvedor = DevolverProyectil.new(self)
	guion = GuionJugador.new(self)
	pasos = PasosJugador.new(self)
	vida_cambiada.emit.call_deferred(vida, vida_max())
	mana_cambiado.emit.call_deferred(mana, _mana_max())
	MontonEsperanza.sincronizar.call_deferred(get_tree())  # si venía un montón de antes (recarga de la escena), vuelve a su sitio


## La rueda del ratón cambia de enemigo fijado (solo si hay uno; si no, hace zoom: CamaraIso).
func _unhandled_input(evento: InputEvent) -> void:
	var rueda := evento as InputEventMouseButton
	if not rueda or not rueda.pressed or not fijado or not esta_vivo():
		return
	if evento.is_action_pressed(&"rueda_abajo"):
		fijador.rueda(1)
	elif evento.is_action_pressed(&"rueda_arriba"):
		fijador.rueda(-1)


func _physics_process(delta: float) -> void:
	var dir := _direccion_entrada()
	_leer_botones(delta)
	if Input.is_action_just_pressed(&"atuendo_sig"):
		cambio_atuendo.intentar(1)
	elif Input.is_action_just_pressed(&"atuendo_ant"):
		cambio_atuendo.intentar(-1)
	t_estado += delta
	_t_gracia -= delta
	if _t_parry > 0.0 and _t_parry - delta <= 0.0:
		_fallar_parry()  # la ventana se cerró sin golpe que parar
	_t_parry -= delta
	_t_sin_parry -= delta
	_t_desde_guardia += delta
	_t_ruido_aterrizaje -= delta
	_recargar_mana(delta)
	pasos.actualizar(delta)
	if estado != Estado.LIBRE:
		carrera.parar()
	var fijado_antes := fijado
	fijador.actualizar(esta_vivo())
	if fijado and not fijado_antes:
		funda.pedir(EstadoFunda.Entrada.FIJAR, _puede_funda())  # fijar es intención de combate: saca las armas
	funda.actualizar(delta, _puede_funda(), _t_sin_entrada <= 0.0)
	interaccion.actualizar(estado == Estado.LIBRE and is_on_floor())

	match estado:
		Estado.LIBRE: _estado_libre(delta, dir)
		Estado.RODAR: _estado_rodar(delta, dir)
		Estado.ATAQUE: _estado_ataque(delta, dir)
		Estado.BLOQUEO: _estado_bloqueo(delta, dir)
		Estado.HERIDO: _estado_herido(delta)
		Estado.LANZAR: _estado_lanzar(delta, dir)
		Estado.CAIDA: _estado_caida(delta, dir)
		Estado.ESTOCADA:
			if carrera.estado_estocada(dir):
				_cambiar(Estado.LIBRE)
		Estado.CURAR:
			if curarse.estado_curar(delta, dir):
				_cambiar(Estado.LIBRE)
		Estado.ATURDIDO:
			if aturdimiento.estado_aturdido(delta):
				_cambiar(Estado.LIBRE)
		Estado.ATUENDO:
			if cambio_atuendo.estado_atuendo(delta, dir):
				_cambiar(Estado.LIBRE)
		Estado.GUION: _estado_guion(delta)
		Estado.MUERTO, Estado.BLOQUEADO: _frenar(delta, frenada_suelo)
	aturdimiento.actualizar(delta)

	_aplicar_gravedad(delta)
	var estaba_en_suelo := is_on_floor()
	mover_sin_atascarse()
	_tras_mover(estaba_en_suelo, delta)
	# El escudo bajando (defender suelto en LIBRE) se ve bajar en bajada_guardia; cortado o en alto, como siempre.
	var bajando := guardia_alta and estado == Estado.LIBRE and _t_bajada < _bajada_total
	anim.guardia_obj = 1.0 if guardia_alta and not bajando else 0.0
	anim.t_bajar_guardia = _bajada_total if bajando else Animador.T_SUBIR_GUARDIA
	anim.libre_obj = 1.0 if funda.estado.marcha_libre() else 0.0  # brazos sueltos con las armas guardadas
	anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), is_on_floor(), _direccion_local())
	_girar_modelo(delta, giro)


# --- Entrada --------------------------------------------------------------------

## Convierte el stick (espacio de pantalla) en una dirección sobre el suelo relativa a la cámara.
func _direccion_entrada() -> Vector3:
	if Controles.forzado:
		return Controles.movimiento_forzado
	var v := Controles.movimiento()
	if v == Vector2.ZERO:
		return Vector3.ZERO
	var base := camara.global_basis if camara else Basis.IDENTITY
	var derecha := Vector3(base.x.x, 0.0, base.x.z).normalized()
	var adelante := Vector3(-base.z.x, 0.0, -base.z.z).normalized()
	return derecha * v.x - adelante * v.y  # conserva la magnitud analógica


func _leer_botones(delta: float) -> void:
	if _t_sin_entrada > 0.0:
		_t_sin_entrada -= delta
		_t_buffer_salto = 0.0
		_t_buffer_ataque = 0.0
		_t_buffer_rodar = 0.0
		esquivar.descartar()
		_defendia = Input.is_action_pressed(&"defender")  # lo pulsado ahora no abrirá la defensa perfecta después
		return
	_t_buffer_salto = buffer_entrada if Input.is_action_just_pressed(&"saltar") else _t_buffer_salto - delta
	_t_buffer_ataque = buffer_entrada * 2.0 if Input.is_action_just_pressed(&"atacar") else _t_buffer_ataque - delta
	# La voltereta sale al SOLTAR una pulsación corta (mantener es correr: ver PulsacionEsquivar).
	# (también «recién pulsado»: una pulsación más corta que un fotograma de física también cuenta)
	var pulsado := Input.is_action_pressed(&"rodar") or Input.is_action_just_pressed(&"rodar")
	var voltereta := esquivar.actualizar(pulsado, delta)
	_t_buffer_rodar = buffer_entrada if voltereta else _t_buffer_rodar - delta
	# Defensa perfecta: su reloj arranca al pulsar defender, pero solo con el escudo abajo del todo (guardia_alta es aún
	# la del fotograma anterior): con el escudo bajando o en alto no se renueva, así que machacar no sirve (tarea
	# parry-esqueleto). El flanco se mira contra el fotograma anterior y no con «recién pulsado», que con pulsaciones
	# simuladas puede llegar un fotograma después de «pulsado», con el escudo ya alzado.
	var defiende := Input.is_action_pressed(&"defender")
	if defiende and not _defendia and not guardia_alta:
		_t_desde_guardia = 0.0
	_defendia = defiende
	if Input.is_action_just_pressed(&"defender"):
		if funda:
			funda.pedir(EstadoFunda.Entrada.DEFENDER, _puede_funda())  # con las armas guardadas, las saca


## Puede cambiar de atuendo ahora: libre, en el suelo, con control, vivo, sin acabar de cerrar un menú y sin pisar suelo
## arcano (vista arcana: allí se va de mago a la fuerza, para no caerse ni quedar empotrado).
func puede_cambiar_atuendo() -> bool:
	return puede_cambiar_atuendo_libre() and not sobre_suelo_arcano()


## Lo mismo sin mirar el suelo arcano: `CambioAtuendo` lo usa para distinguir «se ignora» de «se niega con chisporroteo».
func puede_cambiar_atuendo_libre() -> bool:
	return estado == Estado.LIBRE and is_on_floor() and con_control() and esta_vivo() and _t_sin_entrada <= 0.0


## ¿Pisa suelo de algún `ConjuntoArcano` (grupo `&"arcanos"`)? Se pregunta al grupo con `pisa()`: sin tipar el conjunto.
func sobre_suelo_arcano() -> bool:
	return PistaCristal.pisa_arcano(get_tree(), self)


## El cambio de vestimenta del menú de equipo (coraza <-> túnica) tampoco vale sobre suelo arcano.
func puede_cambiar_vestimenta() -> bool:
	return not sobre_suelo_arcano()


## La vista arcana niega el cambio: chisporroteo turquesa y `arcano_niega`, como mucho una vez cada `ENFRIA_NIEGA` s
## (reloj de juego: también suena con el menú de equipo abierto y el juego en pausa).
func negar_arcano() -> void:
	var ahora := Recursos.ahora_ms()
	if ahora < _niega_hasta_ms:
		return
	_niega_hasta_ms = ahora + int(ENFRIA_NIEGA * 1000.0)
	Efectos.chispas_arcano(get_parent(), global_position + Vector3.UP * 1.1)
	Sonidos.reproducir(&"arcano_niega", global_position)


## Puede guardar o sacar las armas: libre, en el suelo, con control y sin la guardia alzada.
func _puede_funda() -> bool:
	return estado == Estado.LIBRE and is_on_floor() and con_control() and not guardia_alta


# --- Estados --------------------------------------------------------------------

func _estado_libre(delta: float, dir: Vector3) -> void:
	# La guardia no es un estado aparte: es un modificador del movimiento libre. Con el botón
	# pulsado se levanta el escudo (capa de animación) y se avanza a la mitad de velocidad. Es lo único que
	# frena: con enemigo fijado, de lado o hacia atrás se va igual de rápido que de frente.
	# Sin escudo no hay guardia (ni bloqueo, ni parry, ni defensa perfecta).
	# Con las armas guardadas (o guardándose o sacándose) no hay guardia: defender las saca (ver Funda) y, si el
	# botón sigue pulsado al terminar, el escudo se alza aquí.
	# Al soltar, el escudo tarda bajada_guardia en bajar y cubre mientras tanto (tarea parry-esqueleto); pedir
	# correr con defender ya suelto corta la bajada (atacar y rodar la cortan al cambiar de estado).
	var puede_guardia := is_on_floor() and equipo.defensa == Equipo.ESCUDO and funda.estado.permite_guardia()
	var defiende := Input.is_action_pressed(&"defender") and puede_guardia
	if defiende:
		_t_bajada = bajada_guardia
		_bajada_total = bajada_guardia
	elif not puede_guardia or carrera.pedida(dir):
		_t_bajada = 0.0
	else:
		_t_bajada -= delta
	guardia_alta = defiende or _t_bajada > 0.0
	# En el aire, el equipo no frena (decisión de diseño): los saltos miden lo mismo con cualquier equipo.
	# Corriendo (botón de esquivar mantenido), 1,4 × la velocidad del equipo: ver Carrera.
	carrera.actualizar(delta, dir)
	var vel_max := (carrera.vel_carrera() if carrera.corriendo else vel_correr) if is_on_floor() \
			else Equipo.VELOCIDAD_BASE
	# Corriendo, a toda la carrera aunque el stick vaya poco inclinado o con Ctrl (caminar): gana correr.
	var vel_obj := (dir.normalized() if carrera.corriendo else dir) * vel_max * (factor_guardia if guardia_alta else 1.0)
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	var acel := acel_aire
	if is_on_floor():
		acel = acel_suelo if vel_obj.length() >= hv.length() else frenada_suelo
	hv = hv.move_toward(vel_obj, acel * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	if fijado and not carrera.corriendo:
		_mirar_fijado()  # de cara al fijado: el paso lateral y la marcha atrás ponen las piernas (corriendo, no)
	elif dir.length() > 0.1:
		orientar(dir)

	var en_suelo := is_on_floor() or _t_coyote > 0.0
	if _t_buffer_salto > 0.0 and en_suelo:
		_saltar()
	elif not is_on_floor() and _t_buffer_ataque > 0.0 and funda.guardadas():
		_t_buffer_ataque = 0.0  # con las armas guardadas, atacar en el aire no hace nada (ni las saca)
	elif not is_on_floor() and _t_buffer_ataque > 0.0 and puede_atacar_en_caida():
		_empezar_caida()
	elif is_on_floor() and _t_buffer_rodar > 0.0:
		_empezar_rodar(dir)
	elif is_on_floor() and _t_buffer_ataque > 0.0 and funda.guardadas():
		# Con las armas guardadas, la pulsación de atacar solo las saca (sin atacar ni gastar maná); durante la
		# transición se ignora, sin búfer.
		_t_buffer_ataque = 0.0
		funda.pedir(EstadoFunda.Entrada.ATACAR, _puede_funda())
	elif is_on_floor() and _t_buffer_ataque > 0.0 and guardia_alta and Input.is_action_pressed(&"defender"):
		_intentar_parry()
	elif is_on_floor() and _t_buffer_ataque > 0.0:
		match equipo.arma:
			Equipo.ESPADA:
				if carrera.puede_estocada():
					carrera.empezar_estocada()
					_cambiar(Estado.ESTOCADA)
				else:
					_empezar_ataque(0, dir)
			Equipo.BASTON: _empezar_lanzar(dir)
			_: _t_buffer_ataque = 0.0  # sin arma, atacar no hace nada
	elif anim.accion == &"saltar" and _aterrizado_en >= 0.0:
		# Aterrizaje: si el jugador ya se mueve (o sube el escudo), vuelve enseguida a la locomoción.
		var tras := anim.t_anim - _aterrizado_en
		if ((dir.length() > 0.1 or guardia_alta) and tras > 0.08) or anim.t_anim >= 35.0 / FPS:
			anim.soltar(0.18)


## Con el escudo alzado y defender pulsado, atacar NUNCA ataca: abre la ventana de parry (ver recibir_golpe). Con
## el escudo bajando (defender suelto), atacar ataca. Si se vuelve a pulsar con la ventana abierta o con el parry
## desactivado (machacar el botón), o si la ventana se cierra sin golpe que parar, el parry queda desactivado
## «enfriamiento_parry» segundos: el siguiente golpe solo se bloquea.
## Machacar no avisa (nada de una ráfaga de «tacs»): el aviso es solo para la ventana que se agota en vacío.
func _intentar_parry() -> void:
	_t_buffer_ataque = 0.0
	if _t_parry > 0.0 or _t_sin_parry > 0.0:
		_t_parry = 0.0
		_t_sin_parry = enfriamiento_parry
	else:
		_t_parry = ventana_parry


## La ventana de parry se agotó sin golpe: parry desactivado un rato y, si la guardia sigue alzada, un «tac» seco
## del escudo para que se note que el toque fue pronto (rodando o herido no suena: ahí no hay escudo que oír).
func _fallar_parry() -> void:
	_t_sin_parry = enfriamiento_parry
	if guardia_alta and esta_vivo():
		Sonidos.reproducir(&"parry_fallido", global_position)
		parry_fallido.emit()


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	t_estado = 0.0
	if nuevo != Estado.LANZAR and _gesto_fuego:  # algo cortó el gesto del primer fuego: el cristal se apaga
		_gesto_fuego = false
		_apagar_cristal_del_baston()
	if nuevo != Estado.LIBRE and funda:
		funda.cancelar()  # otra acción corta el guardar o sacar las armas (lo resuelve el fotograma de cambio)
	if nuevo == Estado.BLOQUEO:
		_t_bajada = bajada_guardia  # el escudo está en alto: al volver a LIBRE sin defender, bajará despacio
		_bajada_total = bajada_guardia
		_devolviendo = false
	elif nuevo != Estado.LIBRE:
		guardia_alta = false
		_t_bajada = 0.0  # atacar, rodar, herido...: la bajada se corta


func _saltar() -> void:
	_cambiar(Estado.LIBRE)
	guardia_alta = false
	_t_bajada = 0.0
	funda.cancelar()  # el salto corta el guardar o sacar las armas
	velocity.y = sqrt(2.0 * grav_subida * altura_salto)
	_salto_propio = true
	# Al despegar, la velocidad horizontal pasa de la del equipo a la base (en la misma proporción: si iba
	# a media carrera, salta a media carrera). Así el salto mide lo mismo con coraza que con túnica.
	# Corriendo, la proporción se toma sobre la velocidad de carrera: el salto en carrera mide lo mismo que trotando.
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if carrera.corriendo:
		hv *= Equipo.VELOCIDAD_BASE / carrera.vel_carrera()
	else:
		hv *= maxf(1.0, Equipo.VELOCIDAD_BASE / vel_correr)
	velocity.x = hv.x
	velocity.z = hv.z
	_saltando = true
	_t_coyote = 0.0
	_t_buffer_salto = 0.0
	_aterrizado_en = -1.0
	anim.poner(&"saltar", 7.0, 0.06)  # el clip despega en el fotograma 9: se entra justo antes


func _empezar_rodar(dir: Vector3) -> void:
	_cambiar(Estado.RODAR)
	_t_buffer_rodar = 0.0
	_dir_rodar = dir.normalized() if dir.length() > 0.2 else _frente()
	orientar(_dir_rodar)
	anim.poner(&"rodar", 0.0, 0.06)


func _estado_rodar(delta: float, dir: Vector3) -> void:
	# Perfil de velocidad: arranque fuerte que decae (v = v0·(1 − k²)); el área bajo la curva es dist_rodar.
	var k := t_estado / t_rodar_mov
	if dir.length() > 0.2:  # un poco de guiado durante la voltereta
		_dir_rodar = _dir_rodar.slerp(dir.normalized(), clampf(2.5 * delta, 0.0, 1.0)).normalized()
		orientar(_dir_rodar)
	if k < 1.0:
		var v0 := dist_rodar / (t_rodar_mov * 2.0 / 3.0)
		var v := _dir_rodar * v0 * (1.0 - k * k)
		velocity.x = v.x
		velocity.z = v.z
	else:
		var hv := Vector3(velocity.x, 0.0, velocity.z).move_toward(dir * vel_correr, acel_suelo * delta)
		velocity.x = hv.x
		velocity.z = hv.z
	_invulnerable_rodar = t_estado > 0.03 and t_estado < 0.5

	var puede_cancelar := t_estado >= t_rodar_cancelar
	if puede_cancelar and is_on_floor() and _t_buffer_salto > 0.0:
		_fin_rodar(); _saltar()
	elif puede_cancelar and is_on_floor() and _t_buffer_ataque > 0.0:
		_fin_rodar(); _empezar_ataque(0, dir)
	elif puede_cancelar and is_on_floor() and _t_buffer_rodar > 0.0:
		_fin_rodar(); _empezar_rodar(dir)
	elif (puede_cancelar and (dir.length() > 0.2 or Input.is_action_pressed(&"defender"))) \
			or t_estado >= 22.0 / FPS:
		_fin_rodar()
		anim.soltar(0.2)


func _fin_rodar() -> void:
	_invulnerable_rodar = false
	_cambiar(Estado.LIBRE)


func _empezar_ataque(i: int, dir: Vector3) -> void:
	_cambiar(Estado.ATAQUE)
	_golpe = i
	_rebotado = false
	_encadenar = false
	_contraataque = false
	_t_buffer_ataque = 0.0
	_golpeados.clear()
	var desde := 0.0 if i == 0 else float(COMBO[i][1])
	t_estado = desde / FPS
	if fijado:
		_mirar_fijado()
	elif dir.length() > 0.1:  # apuntar el golpe hacia donde se empuja el stick
		orientar(dir)
	anim.poner(COMBO[i][0], desde, 0.08 if i == 0 else 0.1)
	_espadazo_sonado = false


func _estado_ataque(delta: float, dir: Vector3) -> void:
	var g: Array = COMBO[_golpe]
	var prep: float = g[1]
	var impacto: float = g[2]
	var ventana: float = g[3]
	var duracion: float = g[4]
	var f := t_estado * FPS

	# Pequeño paso adelante entre la preparación y el impacto: da peso al golpe.
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if _rebotado:
		hv = _empuje  # rebote contra un escudo
		_empuje = _empuje.move_toward(Vector3.ZERO, 9.0 * delta)
	elif f >= prep and f < impacto:
		var v: float = g[5] / ((impacto - prep) / FPS)
		hv = hv.move_toward(_frente() * v, 60.0 * delta)
	else:
		hv = hv.move_toward(Vector3.ZERO, frenada_suelo * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	if f < prep and fijado:
		_mirar_fijado()
	elif f < prep and dir.length() > 0.1:  # corregir la puntería durante la preparación
		girar_hacia(dir, 10.0, delta)

	if not _espadazo_sonado and f >= impacto - 2.0:
		_espadazo_sonado = true
		Sonidos.reproducir(&"espadazo", global_position)
	if f >= impacto - 1.0 and f <= impacto + 2.0:
		_golpear(_golpe_espada(g[6]))
		if estado != Estado.ATAQUE:
			return  # un esqueleto nos ha hecho parry: aturdidos, el combo se acaba aquí

	if _t_buffer_ataque > 0.0 and f >= prep and _golpe < COMBO.size() - 1 and not _contraataque:
		_encadenar = true
	if _encadenar and not _rebotado and f >= impacto + 1.0 and f <= ventana + 2.0:
		_empezar_ataque(_golpe + 1, dir)
	elif f > impacto and is_on_floor() and _t_buffer_rodar > 0.0:
		_empezar_rodar(dir)
	elif f > ventana and is_on_floor() and _t_buffer_salto > 0.0:
		_saltar()
	elif (f > ventana + 2.0 and (dir.length() > 0.2 or Input.is_action_pressed(&"defender"))) \
			or f >= duracion:
		_cambiar(Estado.LIBRE)
		anim.soltar(0.2)


## Golpe de espada: una esfera delante del caballero. Cada objetivo recibe un solo golpe por ataque
## (_golpeados). alto: altura del centro de la esfera (el mandoble del ataque en caída acaba más abajo).
func _golpear(golpe: Golpe, alto := 0.4) -> void:
	var centro := global_position + frente_visual() * ALCANCE_ESPADA + Vector3.UP * alto
	_aplicar_golpe(golpe, Golpe.golpeables_en(get_world_3d(), centro, RADIO_ESPADA))


## Entrega el golpe a cada objetivo aún no golpeado y reacciona: rebote si un escudo lo para, parada de
## impacto y sacudida si acierta. Devuelve si ha acertado a algo.
func _aplicar_golpe(golpe: Golpe, objetivos: Array[Node]) -> bool:
	var acierto := false
	for c in objetivos:
		if c in _golpeados:
			continue
		_golpeados.append(c)
		var res: StringName = c.recibir_golpe(golpe)
		if res == Golpe.HERIDO and not c is Enemigo:
			Sonidos.reproducir(&"impacto", (c as Node3D).global_position, -6.0)  # vasijas y cajas
		if res == Golpe.BLOQUEADO:
			_rebotar(c as Node3D)
		elif res == Golpe.PARRY:
			pass  # un esqueleto nos ha hecho parry: ya estamos aturdidos (ver aturdir), sin parada de acierto
		elif res != Golpe.ESQUIVADO:
			acierto = true
	if acierto:
		Efectos.parada(get_tree(), 0.05 + 0.02 * golpe.fuerza)
		Efectos.sacudir(get_tree(), 0.06 * golpe.fuerza)
	return acierto


## Golpe de espada del caballero (del combo o del ataque en caída), con su origen en él.
func _golpe_espada(fuerza: float, dano := 1) -> Golpe:
	var g := Golpe.new(global_position, fuerza, dano)
	g.cuerpo_a_cuerpo = true
	g.atacante = self
	g.tipo = Golpe.TIPO_TAJO
	return g



# --- Ataque en caída --------------------------------------------------------------

## Solo tras un salto propio (caer por un borde no vale), con un arma cuerpo a cuerpo y desde al menos la altura
## del personaje sobre el suelo que tiene debajo.
func puede_atacar_en_caida() -> bool:
	return _salto_propio and equipo.arma_es_mele() and altura_sobre_suelo() >= ALTURA_PERSONAJE \
			and not funda.guardadas()


## Metros entre los pies y el suelo (escenario o destructibles) que hay justo debajo; INF sobre el vacío.
func altura_sobre_suelo() -> float:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.05,
			global_position + Vector3.DOWN * 30.0, Capas.SUELO)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return INF if r.is_empty() else global_position.y - (r["position"] as Vector3).y


func _empezar_caida() -> void:
	_cambiar(Estado.CAIDA)
	_t_buffer_ataque = 0.0
	_salto_propio = false
	_caida_en_suelo = false
	_onda_hecha = false
	_caida_sonada = false
	_rebotado = false
	_espadazo_sonado = false
	_golpeados.clear()
	velocity.y = minf(velocity.y, 1.0)  # corta la subida: se lanza hacia abajo
	if fijado:
		_mirar_fijado()
	anim.poner(&"ataque_caida", 0.0, 0.08)


## En el aire: alza la espada y la mantiene (clip congelado en CAIDA_ALZADA) sin control horizontal; al tocar
## suelo, mandoble: CAIDA_DANO a lo que haya delante. Después queda agachado: es su momento vulnerable.
func _estado_caida(delta: float, dir: Vector3) -> void:
	var f := anim.fotograma()
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if not _caida_en_suelo:
		if fijado:
			_mirar_fijado()
		elif dir.length() > 0.1:  # se puede corregir hacia dónde mira, no hacia dónde va
			girar_hacia(dir, 6.0, delta)
		hv = hv.move_toward(Vector3.ZERO, 2.0 * delta)
		velocity.x = hv.x
		velocity.z = hv.z
		if f >= CAIDA_ALZADA:
			anim.ritmo_accion = 0.0  # espada alzada hasta tocar suelo
		if is_on_floor():
			_caida_en_suelo = true
			anim.buscar(maxf(f, CAIDA_BAJA))
		return
	hv = hv.move_toward(Vector3.ZERO, frenada_suelo * 2.0 * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	if not _espadazo_sonado and f >= CAIDA_IMPACTO - 2.0:
		_espadazo_sonado = true
		Sonidos.reproducir(&"espadazo", global_position)
	if f >= CAIDA_IMPACTO - 0.5 and f <= CAIDA_IMPACTO + 2.0:
		if not _onda_hecha:
			_onda_hecha = true
			_onda_caida()
		_golpear(_golpe_caida(), 0.3)  # el mandoble, delante (llega más lejos que la onda)
	if not _caida_sonada and f > CAIDA_IMPACTO + 2.0:  # el aterrizaje se oye con el golpe, no antes
		_caida_sonada = true
		_t_ruido_aterrizaje = T_RUIDO_ATERRIZAJE
	if f > CAIDA_IMPACTO + 4.0 and _t_buffer_rodar > 0.0:
		_empezar_rodar(dir)
	elif f >= CAIDA_FIN or (f > 20.0 and dir.length() > 0.2):
		_cambiar(Estado.LIBRE)
		anim.soltar(0.2)


## Onda del ataque en caída: CAIDA_DANO, imbloqueable, a todo lo que esté en radio CAIDA_RADIO alrededor del
## caballero (también detrás). Cada enemigo recibe un solo golpe aunque también le alcance el mandoble.
func _onda_caida() -> void:
	var objetivos := Golpe.golpeables_en(get_world_3d(), global_position + Vector3.UP * 0.4, Medidas.radio(CAIDA_RADIO))
	_aplicar_golpe(_golpe_caida(), objetivos)
	Efectos.onda(get_parent(), global_position, Medidas.radio(CAIDA_RADIO))
	Efectos.sacudir(get_tree(), 0.14)


func _golpe_caida() -> Golpe:
	var g := _golpe_espada(Golpe.ROMPE_DE_UNA + 0.5, CAIDA_DANO)
	g.imbloqueable = true
	g.tipo = Golpe.TIPO_CAIDA
	return g


## El golpe ha dado contra un escudo: chispas, retroceso de 0,4 m, el brazo se frena y el combo se corta.
## Es la brecha que espera el esqueleto para contraatacar (ver en_recuperacion()).
func _rebotar(contra: Node3D) -> void:
	if _rebotado:
		return
	_rebotado = true
	_encadenar = false
	var atras := (global_position - contra.global_position) * Vector3(1, 0, 1)
	_empuje = atras.normalized() * sqrt(2.0 * 9.0 * 0.4)
	anim.ritmo_accion = 0.6
	Efectos.parada(get_tree(), 0.07)
	Efectos.sacudir(get_tree(), 0.05)


## La brecha que buscan los enemigos: acaba de atacar (tras el impacto), rebotar, rodar, recibir un golpe o se está
## curando (curarse expone: hay que buscar el momento).
func en_recuperacion() -> bool:
	match estado:
		Estado.CURAR:
			return true
		Estado.ATAQUE:
			return _rebotado or t_estado * FPS > float(COMBO[_golpe][2]) + 1.0
		Estado.RODAR:
			return t_estado > 0.5
		Estado.HERIDO, Estado.ATURDIDO, Estado.ATUENDO:  # cambiarse de ropa expone, como curarse
			return true
		Estado.LANZAR:
			return t_estado * FPS > LANZAR_SUELTA
		Estado.ESTOCADA:
			return t_estado * FPS > Carrera.ESTOCADA_IMPACTO + 1.0
		Estado.CAIDA:
			return _caida_en_suelo and anim.fotograma() > CAIDA_IMPACTO + 1.0
	return false


func esta_vivo() -> bool:
	return estado != Estado.MUERTO and estado != Estado.BLOQUEADO


## En pleno ataque en caída, hasta que el tajo cae: los desprevenidos no le ven ni le oyen (t5-tabas-vigia).
func indetectable() -> bool:
	return estado == Estado.CAIDA and not _caida_sonada


## Ruido que hace ahora, en personajes (0 = silencio): lo oyen los enemigos desprevenidos (tarea sigilo; reglas en
## Percepcion). Andar despacio, con la guardia alzada o con el gesto de curarse no suena; trotar, rodar, aterrizar y
## correr, sí. Los tajos no hacen ruido por sí mismos (el impacto ya alerta a la víctima).
func ruido_radio() -> int:
	if not esta_vivo() or estado == Estado.GUION or indetectable():
		return Percepcion.RUIDO_NADA
	var por_su_cuenta := estado == Estado.LIBRE or estado == Estado.CURAR or estado == Estado.ATUENDO
	var vel_h := Vector2(velocity.x, velocity.z).length() if por_su_cuenta else 0.0
	var corriendo := (carrera.corriendo and estado == Estado.LIBRE) or estado == Estado.ESTOCADA
	return Percepcion.ruido_jugador(vel_h, vel_caminar, is_on_floor(), estado == Estado.RODAR, corriendo,
			_t_ruido_aterrizaje > 0.0)


## Aturdido «segundos» s por quien está en «origen» (el parry de un esqueleto con escudo): ver Aturdimiento.
func aturdir(origen: Vector3, segundos: float) -> void:
	aturdimiento.empezar(origen, segundos)

# --- Recibir golpes ---------------------------------------------------------------

## Contrato «golpeable» (ver Golpe). Devuelve ESQUIVADO, BLOQUEADO, PARRY o HERIDO.
## Solo los golpes cuerpo a cuerpo con atacante se pueden devolver con parry o defensa perfecta (las flechas
## solo se bloquean). Excepción: un proyectil rebotable (bola de fuego de un mago) parado con cualquiera de los
## dos tiempos sale de vuelta (PARRY; quien lo lanzó pide luego la dirección a devolver_proyectil).
func recibir_golpe(golpe: Golpe) -> StringName:
	var res := _resolver_golpe(golpe)
	golpe_recibido.emit(res)
	return res


func _resolver_golpe(golpe: Golpe) -> StringName:
	if not esta_vivo() or _invulnerable_rodar or _t_gracia > 0.0 or invulnerable_guion:
		return Golpe.ESQUIVADO
	var hacia := direccion_hacia(golpe.origen)
	var cubierto := guardia_alta and cubre(golpe.origen, angulo_bloqueo) and not golpe.imbloqueable
	if cubierto and golpe.rebotable and (_t_parry > 0.0 or _t_desde_guardia <= ventana_perfecta):
		_devolver_proyectil(hacia)
		return Golpe.PARRY
	var enemigo := golpe.atacante as Enemigo
	if cubierto and golpe.cuerpo_a_cuerpo and enemigo:
		if _t_parry > 0.0:
			# Sin espada no hay contraataque: el parry se queda en desviar y aturdir.
			if equipo.arma == Equipo.ESPADA:
				_parry(enemigo, hacia)
			else:
				_defensa_perfecta(enemigo, hacia)
			return Golpe.PARRY
		if _t_desde_guardia <= ventana_perfecta:
			_defensa_perfecta(enemigo, hacia)
			return Golpe.PARRY
	if cubierto:
		_bloquear(hacia, golpe.fuerza)
		Sonidos.reproducir(&"bloqueo_espada" if golpe.cuerpo_a_cuerpo else &"bloqueo_flecha", global_position)
		return Golpe.BLOQUEADO
	vida = maxi(vida - golpe.dano, 0)
	vida_cambiada.emit(vida, vida_max())
	Sonidos.reproducir(&"impacto" if golpe.cuerpo_a_cuerpo else &"flecha_impacta", global_position)
	empujar_a(-hacia * (2.6 + golpe.fuerza))
	_t_gracia = t_invulnerable_herido
	_invulnerable_rodar = false
	Efectos.destello(modelo, Color(1.0, 0.35, 0.3, 0.7))
	Efectos.parada(get_tree(), 0.08)
	Efectos.sacudir(get_tree(), 0.12)
	if vida <= 0:
		_morir()
	else:
		_cambiar(Estado.HERIDO)
		orientar(hacia)  # se encara con quien le ha dado
		anim.poner(&"recibir_dano", 0.0, 0.05)
	return Golpe.HERIDO


## El escudo para el golpe: SOLO aquí se reproduce la animación de impacto en el escudo.
func _bloquear(hacia: Vector3, fuerza: float) -> void:
	_cambiar(Estado.BLOQUEO)
	guardia_alta = true
	empujar_a(-hacia * (1.4 + 0.4 * fuerza))
	anim.poner(&"bloquear", 0.0, 0.04)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Efectos.parada(get_tree(), 0.06)
	Efectos.sacudir(get_tree(), 0.05)


## Parry: el escudo desvía la espada y el caballero contraataca al instante con un tajo
## (doble daño, el enemigo retrocede 2 m). Se reproduce el golpe 4 del combo desde su preparación.
func _parry(enemigo: Enemigo, hacia: Vector3) -> void:
	_t_parry = 0.0
	orientar(hacia)
	_empezar_ataque(3, Vector3.ZERO)
	_contraataque = true  # un solo tajo: machacar atacar no sigue el combo
	_golpeados.append(enemigo)  # el daño ya va aquí: el tajo no le vuelve a contar
	Sonidos.reproducir(&"bloqueo_espada", global_position, 2.0)
	var g := _golpe_espada(2.0, 2)
	g.imbloqueable = true  # su escudo está abierto: acaba de atacar
	g.tipo = Golpe.TIPO_OTRO  # el contraataque del parry no es un tajo del combo
	g.empuje_m = 1.1  # traspié de 1,1 m en 0,7 s, no salir despedido
	g.duracion_empuje = 0.7
	enemigo.recibir_golpe(g)
	_t_gracia = 0.3
	Efectos.chispas(get_parent(), global_position + hacia * 0.4 + Vector3.UP * 0.45)
	Efectos.parada(get_tree(), 0.16)
	Efectos.sacudir(get_tree(), 0.14)


## Defensa perfecta: escudo alzado justo antes del golpe. El enemigo rebota 1 m y queda aturdido 2 s,
## sin daño; el caballero ni se mueve.
func _defensa_perfecta(enemigo: Enemigo, hacia: Vector3) -> void:
	_cambiar(Estado.BLOQUEO)
	guardia_alta = true
	_empuje = Vector3.ZERO
	anim.poner(&"bloquear", 0.0, 0.04)
	Sonidos.reproducir(&"bloqueo_espada", global_position, 2.0)
	enemigo.aturdir(global_position, 2.0, 0.7, 0.5)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Efectos.destello(modelo, Color(0.7, 0.9, 1.0, 0.5))
	Efectos.parada(get_tree(), 0.12)
	Efectos.sacudir(get_tree(), 0.08)


## Bola de fuego devuelta con el escudo (tarea bloqueo-fuego): la reacción de la defensa perfecta (ni se mueve,
## destello, chispas, parada), sin aturdir a nadie ni contraatacar: el que la lanzó está lejos.
func _devolver_proyectil(hacia: Vector3) -> void:
	_t_parry = 0.0  # éxito: la ventana se cierra sin enfriamiento ni «tac»
	_cambiar(Estado.BLOQUEO)
	guardia_alta = true
	_devolviendo = true  # recobro corto y bajada rápida: la siguiente bola de la ráfaga se puede devolver
	_t_bajada = bajada_devolucion
	_bajada_total = bajada_devolucion
	_empuje = Vector3.ZERO
	anim.poner(&"bloquear", 0.0, 0.04)
	Sonidos.reproducir(&"bloqueo_espada", global_position, 2.0)
	Sonidos.reproducir(&"fuego_devuelto", global_position)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Efectos.destello(modelo, Color(0.7, 0.9, 1.0, 0.5))
	Efectos.parada(get_tree(), 0.12)
	Efectos.sacudir(get_tree(), 0.08)
	proyectil_devuelto.emit()


## Adónde sale un proyectil que acaba de devolver (ver DevolverProyectil): {dir, altura}.
func devolver_proyectil(desde: Vector3, llegada: Vector3) -> Dictionary:
	return _devolvedor.direccion(desde, llegada)


## Dónde se clava una flecha: en el escudo si se ha parado, en el torso si ha herido.
func punto_anclaje(en_escudo: bool) -> Node3D:
	return apariencia.punto_anclaje(en_escudo)


# --- Fijar enemigo (el resto está en Fijador) ---------------------------------------

## Pausa: ignora los botones un instante para que el que cerró el menú no ataque ni salte.
func ignorar_entrada(segundos: float) -> void:
	_t_sin_entrada = segundos


func _mirar_fijado() -> void:
	orientar(fijado.global_position - global_position)


func _estado_bloqueo(delta: float, dir: Vector3) -> void:
	_aplicar_empuje(delta)
	if t_estado > 0.3 and is_on_floor() and _t_buffer_rodar > 0.0:
		_empezar_rodar(dir)
	elif is_on_floor() and _t_buffer_ataque > 0.0 and Input.is_action_pressed(&"defender"):
		_intentar_parry()  # sigue con la guardia alzada: atacar no ataca
	elif t_estado > 0.3 and is_on_floor() and _t_buffer_ataque > 0.0:
		_empezar_ataque(0, dir)
	elif t_estado >= (recobro_devolucion if _devolviendo else 13.0 / FPS) or (t_estado > 0.3 and dir.length() > 0.2):
		_cambiar(Estado.LIBRE)
		anim.soltar(0.12)  # debajo sigue la capa de guardia si el botón continúa pulsado


func _estado_herido(delta: float) -> void:
	_aplicar_empuje(delta)
	if t_estado >= t_aturdido:
		_cambiar(Estado.LIBRE)
		anim.soltar(0.2)


func _morir() -> void:
	_cambiar(Estado.MUERTO)
	anim.poner(&"caer_bocabajo", 0.0, 0.05)
	_dejar_monton()
	murio.emit()  # la interfaz enseña «Has caído»
	await esperar(2.8)
	_reaparecer(true)


## Al empezar a morir (tarea muerte-souls): el montón viejo sin recoger se pierde y lo que se llevaba queda en un montón
## donde se cayó (en el punto pisable más cercano), con la esperanza a 0. Al reaparecer se vuelve a tener 1.
func _dejar_monton() -> void:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	var donde := AparicionEsperanza.punto_de_aparicion(get_world_3d(), global_position, punto_seguro, nivel)
	EstadoJuego.perder_esperanza(MontonEsperanza.escena_actual(get_tree()), donde)
	MontonEsperanza.sincronizar(get_tree())


func _frenar(delta: float, frenada: float) -> void:
	_aplicar_empuje(delta)
	var hv := Vector3(velocity.x, 0.0, velocity.z).move_toward(Vector3.ZERO, frenada * delta)
	velocity.x = hv.x
	velocity.z = hv.z


# --- Física común ---------------------------------------------------------------

func _aplicar_gravedad(delta: float) -> void:
	if is_on_floor() and velocity.y <= 0.0:
		return
	if _saltando and velocity.y > 0.0 and not Input.is_action_pressed(&"saltar") and not Controles.forzado:
		velocity.y *= corte_salto
		_saltando = false
	var g := grav_subida if velocity.y > 0.0 else grav_bajada
	if estado == Estado.CAIDA:
		g *= 1.4  # se lanza contra el suelo: cae más rápido que en un salto normal
	velocity.y = maxf(velocity.y - g * delta, -vel_caida_max)


func _tras_mover(estaba_en_suelo: bool, delta: float) -> void:
	if estado == Estado.MUERTO and anim.fotograma() >= 39.0:
		anim.ritmo_accion = 0.0  # quedarse tendido
	if is_on_floor():
		if not estaba_en_suelo and _t_aire > 0.1:
			_aterrizar()
		if not estaba_en_suelo and _t_aire >= T_AIRE_RUIDOSO:
			_t_ruido_aterrizaje = T_RUIDO_ATERRIZAJE
		_t_aire = 0.0
		_t_coyote = coyote
		_saltando = false
		_salto_propio = false
		_t_suelo += delta
		if estado == Estado.LIBRE and _t_suelo > 0.25 and _suelo_seguro():
			punto_seguro = global_position
	else:
		_t_aire += delta
		_t_coyote -= delta
		_t_suelo = 0.0
		if estado == Estado.LIBRE:
			if anim.accion != &"saltar" and _t_aire > 0.12 and velocity.y < 0.0:
				anim.poner(&"saltar", 17.0, 0.15)  # caída sin saltar (salir por un borde)
				_aterrizado_en = -1.0
			if anim.accion == &"saltar" and _aterrizado_en < 0.0 and anim.fotograma() >= 19.0:
				anim.ritmo_accion = 0.0  # congelar la pose de vuelo hasta tocar suelo
	# Un cadáver no se rescata: ya le espera la reaparición de _morir().
	if global_position.y < _cota_rescate() and estado != Estado.BLOQUEADO and estado != Estado.MUERTO:
		_reaparecer(false)


# Por debajo de esta altura se ha caído (agua, vacío): el nivel puede subirla en un sitio concreto.
func _cota_rescate() -> float:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	return nivel.call(&"cota_rescate_en", global_position) if nivel and nivel.has_method(&"cota_rescate_en") else -6.0


# El nivel puede vetar un sitio (el filo de un foso): volver ahí sería volver a caer.
func _suelo_seguro() -> bool:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	return not nivel or not nivel.has_method(&"suelo_seguro") or nivel.call(&"suelo_seguro", global_position)


func _aterrizar() -> void:
	if estado == Estado.LIBRE and anim.accion == &"saltar":
		anim.buscar(maxf(anim.fotograma(), 24.0))  # el clip aplasta y se recupera de 24 a 36
		_aterrizado_en = anim.t_anim
	if camara:
		camara.aterrizaje(minf(_t_aire, 1.0))
	pasos.aterrizar(_t_aire)


func _reaparecer(revivir: bool) -> void:
	_cambiar(Estado.BLOQUEADO)
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if interfaz:
		await interfaz.fundido(1.0, 0.35)
	if not revivir and estado == Estado.MUERTO:
		# Le han matado durante el fundido del rescate: manda la muerte, que reaparecerá por su cuenta.
		if interfaz:
			interfaz.fundido(0.0, 0.35)
		return
	var destino := punto_seguro
	var escena := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	if revivir and EstadoJuego.memorial_activo_en(escena):
		# Tras morir, en el último memorial formado o descansado, mirando hacia donde mira su punto de reaparición.
		var t: Transform3D = EstadoJuego.memorial_activo["transform"]
		destino = t.origin
		orientar(t.basis.z)
		modelo.rotation.y = mirada
		punto_seguro = destino
	elif revivir:
		# Sin memorial al que volver: el marcador de reaparición más cercano (el inicio, en el tutorial). Al caer al vacío
		# (sin revivir) se vuelve a punto_seguro.
		var mejor := INF
		var elegido: Node3D
		for m: Node3D in get_tree().get_nodes_in_group(&"reaparicion"):
			var d := m.global_position.distance_to(punto_seguro)
			if d < mejor:
				mejor = d
				elegido = m
		if elegido:
			destino = elegido.global_position
			if elegido.has_meta(&"mirar"):
				orientar(elegido.global_basis.z)
				modelo.rotation.y = mirada
				punto_seguro = destino
	global_position = destino
	_t_aire = 0.0  # aparecer no es caer: ni aterrizaje (sonido, sacudida) al tocar suelo
	funda.aparecer(funda.zona_poblada())  # armas en la mano, salvo en una zona poblada (guardadas al instante)
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	if camara:
		camara.soltar_enfoque()  # ningún encuadre sobrevive a reaparecer; quien quiera otro lo pide tras `reaparecio`
		camara.saltar_a_objetivo()
	anim.soltar(0.01)
	if revivir:
		vida = vida_max()
		vida_cambiada.emit(vida, vida_max())
		EstadoJuego.dar_esperanza_inicial()
		ReinicioMundo.ejecutar(get_tree())
		MontonEsperanza.sincronizar(get_tree())
	_t_gracia = 1.5
	_cambiar(Estado.LIBRE)
	reaparecio.emit(revivir)  # aún en negro: el nivel recoloca a los enemigos sin que se vea
	if not revivir:
		_cobrar_caida()
	if interfaz:
		await interfaz.fundido(0.0, 0.35)
		if revivir and EstadoJuego.memorial_activo_en(escena):
			interfaz.mostrar_mensaje_narrativo(tr(&"esperanza_rayo"))  # revivir en un memorial, cada vez


## Lo que cuesta haberse caído al vacío (lo dice el nivel; la demo, nada). No es un golpe: ni empujón ni escudo, y la
## gracia de reaparecer no lo evita.
func _cobrar_caida() -> void:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	if not nivel or not nivel.has_method(&"dano_caida_en"):
		return
	var dano: int = nivel.call(&"dano_caida_en", global_position)
	if dano <= 0:
		return
	vida = maxi(vida - dano, 0)
	vida_cambiada.emit(vida, vida_max())
	Sonidos.reproducir(&"impacto", global_position)
	Efectos.destello(modelo, Color(1.0, 0.35, 0.3, 0.7))
	if vida <= 0:
		_morir()


## Dirección de la marcha respecto al frente visual (x = su derecha, y = adelante). Sin fijar: siempre adelante.
func _direccion_local() -> Vector2:
	if not fijado or estado != Estado.LIBRE:
		return Vector2(0, 1)
	return super()


func _frente() -> Vector3:
	return Vector3(sin(mirada), 0.0, cos(mirada))


# --- Guion (escenas del nivel: despertar, recoger las armas...) ----------------------
# El nivel toma el control, mueve o posa al caballero (componente GuionJugador: tenderse, levantarse, andar solo) y se
# lo devuelve. Mientras tanto no atiende a los mandos ni se abre el menú de equipo (ver Interfaz).

func tomar_control() -> void:
	_cambiar(Estado.GUION)
	_invulnerable_rodar = false
	guion.soltar()
	_t_buffer_salto = 0.0
	_t_buffer_ataque = 0.0
	_t_buffer_rodar = 0.0


func devolver_control() -> void:
	if estado != Estado.GUION:
		return
	guion.soltar()
	guardia_alta = false
	_t_bajada = 0.0
	_cambiar(Estado.LIBRE)
	if anim.accion != &"":
		anim.soltar(0.25)
	ignorar_entrada(0.1)  # que el botón con que se interactuó no ataque ni salte al recuperar el control


func con_control() -> bool:
	return estado != Estado.GUION


## La dirección que piden los mandos, aunque el caballero no tenga el control (para despertar con el primer movimiento).
func entrada_movimiento() -> Vector3:
	return _direccion_entrada()


func _estado_guion(delta: float) -> void:
	if guion.actualizar(delta):
		return  # anda solo
	_frenar(delta, frenada_suelo)
	if guion.avanzar_levantarse():
		devolver_control()
		levantado.emit()


## Recoge piezas (las obtiene) y se las pone.
func obtener_y_equipar(piezas: Array[StringName]) -> void:
	for p in piezas:
		equipo.obtener(p)
		equipar(Equipo.datos(p).ranura, p)


# --- Equipo ----------------------------------------------------------------------

func vida_max() -> int:
	return vida_maxima + equipo.vida_extra()


func _mana_max() -> int:
	return equipo.mana_max()


## Cambia una pieza del equipo y aplica sus efectos. Devuelve las piezas que se han guardado por incompatibles.
## Vida: una sola regla (VidaPorEquipo): se conserva el daño recibido y nunca baja de 1.
func equipar(ranura: Equipo.Ranura, pieza: StringName) -> Array[StringName]:
	var max_antes := vida_max()
	var quitadas: Array[StringName] = equipo.cambiar(ranura, pieza)
	_aplicar_equipo(max_antes)
	return quitadas


## Pone un atuendo entero (ver RuletaAtuendos) con una sola aplicación de efectos. Lo llama CambioAtuendo.
func equipar_atuendo(id: StringName) -> void:
	var max_antes := vida_max()
	RuletaAtuendos.aplicar_a(equipo, id)
	_aplicar_equipo(max_antes)


## Los efectos de haber cambiado el equipo: vida (regla única), maná, guardia, aspecto, funda, velocidad y señales.
func _aplicar_equipo(max_antes: int) -> void:
	var max_ahora := vida_max()
	if vida > 0:
		var r := VidaPorEquipo.tras_cambio(vida, max_antes, max_ahora, dano_oculto)
		vida = int(r["vida"])
		dano_oculto = int(r["oculto"])
	if _mana_max() > 0:
		mana = mini(mana, _mana_max())
	if equipo.defensa != Equipo.ESCUDO:
		guardia_alta = false
		_t_bajada = 0.0
		_t_parry = 0.0
	apariencia.aplicar(equipo)
	if funda:
		funda.equipo_cambiado()  # lo nuevo va adonde estén las armas (en la mano o a la espalda)
	_aplicar_velocidad()
	vida_cambiada.emit(vida, max_ahora)
	mana_cambiado.emit(mana, _mana_max())
	equipo_cambiado.emit()


## La armadura pesa: velocidad base × factor del equipo. El animador recibe las nuevas velocidades para que
## «correr» siga siendo la animación de carrera a la velocidad máxima de ahora.
func _aplicar_velocidad() -> void:
	vel_correr = Equipo.VELOCIDAD_BASE * equipo.factor_velocidad()
	vel_caminar = vel_correr * Equipo.PROPORCION_CAMINAR
	if anim:
		anim.cambiar_velocidades(vel_caminar, vel_correr, vel_correr * Carrera.FACTOR_CARRERA)


func _recargar_mana(delta: float) -> void:
	if mana >= _mana_max():
		_t_recarga = 0.0
		return
	_t_recarga += delta
	if _t_recarga >= t_mana:
		_t_recarga = 0.0
		mana += 1
		mana_cambiado.emit(mana, _mana_max())


# --- Bastón: bola de fuego ---------------------------------------------------------

func _empezar_lanzar(dir: Vector3) -> void:
	_t_buffer_ataque = 0.0
	if mana <= 0:
		_chisporroteo()
		return
	_cambiar(Estado.LANZAR)
	_lanzado = false
	if fijado:
		_mirar_fijado()
	elif dir.length() > 0.1:
		orientar(dir)
	if PrimerFuego.debe_hacerse(EstadoJuego.primer_fuego_visto, mana):
		EstadoJuego.primer_fuego_visto = true  # al empezar el gesto: si algo lo corta, no se repite
		_gesto_fuego = true
		anim.poner(PrimerFuego.CLIP, 0.0, 0.1)
		return
	anim.poner(&"lanzar", 0.0, 0.08)


func _estado_lanzar(delta: float, dir: Vector3) -> void:
	_frenar(delta, frenada_suelo)
	if _gesto_fuego:
		_estado_gesto_fuego()
		return
	var f := t_estado * FPS
	if f < LANZAR_SUELTA:
		if fijado:
			_mirar_fijado()
		elif dir.length() > 0.1:  # corregir la puntería mientras recoge el bastón
			girar_hacia(dir, 10.0, delta)
	elif not _lanzado:
		_lanzado = true
		_soltar_bola()
	if f > LANZAR_SUELTA + 3.0 and is_on_floor() and _t_buffer_rodar > 0.0:
		_empezar_rodar(dir)
	elif (f > 15.0 and dir.length() > 0.2) or f >= LANZAR_FIN:
		_cambiar(Estado.LIBRE)
		anim.soltar(0.2)


## El gesto del primer fuego: el caballero no se mueve, mira su bastón y el cristal se enciende en el fotograma 8; al acabar el clip
## continúa con `lanzar` desde su pose «recoge» y la bola sale como siempre.
func _estado_gesto_fuego() -> void:
	if fijado:
		_mirar_fijado()
	var f := t_estado * FPS
	if PrimerFuego.toca_encender(f) and not _cristal_encendido:
		_cristal_encendido = true
		apariencia.encender_cristal(true)
	if PrimerFuego.terminado(f):
		_gesto_fuego = false
		t_estado = PrimerFuego.FOTOGRAMA_RECOGE / FPS
		anim.poner(&"lanzar", PrimerFuego.FOTOGRAMA_RECOGE, 0.0)


func _apagar_cristal_del_baston() -> void:
	_cristal_encendido = false
	apariencia.encender_cristal(false)


func _soltar_bola() -> void:
	if _cristal_encendido:
		create_tween().tween_callback(_apagar_cristal_del_baston).set_delay(PrimerFuego.APAGADO)
	if mana <= 0:
		return
	mana -= 1
	mana_cambiado.emit(mana, _mana_max())
	var desde := global_position + Vector3.UP * 0.6 + _frente() * 0.5
	if apariencia.cristal:
		desde = apariencia.cristal.global_position + _frente() * 0.12
	var dir := _frente()
	var altura := NAN
	if fijado and fijado.se_puede_fijar():
		dir = fijado.punto_fijado() - desde
	else:
		dir.y = 0.0
		altura = global_position.y + 0.35  # sin fijado, baja a ras de vasijas y cajas y sigue recta
	var bola := BolaFuego.new()
	get_parent().add_child(bola)
	bola.lanzar(desde, dir, fijado, global_position + Vector3.UP * 0.4, altura, self)


## Sin maná: el cristal escupe un poco de humo y nada más.
func _chisporroteo() -> void:
	Sonidos.reproducir(&"fuego_fallo", global_position)
	var cristal := apariencia.cristal
	Efectos.humo(get_parent(), cristal.global_position if cristal else global_position + Vector3.UP)
	sin_mana.emit()
