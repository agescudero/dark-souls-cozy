class_name SecuenciaRuinas
extends Node3D
## Tutorial, de las ruinas al final (beats ⑪ ⑫ ⑬ ⑭ ⑮; ver juego/tasks/tutorial-v1/SPEC.md). Lo crea NivelTutorial.
##   ⑪ Llamada: el aliado pelea contra el esqueleto A en las ruinas; sus choques se oyen desde el puente (EmisorChoques)
##      y, al llegar, se ve a A golpear su escudo una y otra vez.
##   ⑫ Al cruzar la entrada de las ruinas (una sola vez): el caballero anda solo hasta pararse, entran las barras de cine
##      y la cámara se desplaza a la pelea.
##   ⑬ Secuencia: el aliado para un golpe, hace la defensa perfecta (cámara lenta), mata a A con una estocada y, aún
##      vendido tras atacar, B le mata por la espalda. B se gira hacia el caballero, la cámara vuelve y B va a por él.
##      Lección sin texto: después de atacar quedas vendido, y con varios enemigos no se baja la guardia.
##   ⑭ Lección de bloqueo en el momento del golpe: en el primer ataque de B, cámara lenta (0,1×), mundo desaturado y
##      «{bloquear} Protegerte» hasta alzar la guardia (o 4 s reales). Tras el primer bloqueo, 0,5× y «{atacar}
##      Contraatacar» mientras B se recupera de su tajo. Si le dan sin bloquear, se repite (hasta 2 veces más).
##   ⑮ Fin: al cruzar el arco del norte, «Continuará…», fundido y se carga la demo (la esperanza se conserva).
##
## La secuencia es un guion con esperas («await») sobre temporizadores de este nodo: se congelan con la pausa y
## siguen la escala de tiempo. Los tiempos están en la tabla de abajo, ajustables desde el inspector.

signal cinematica_terminada
signal b_murio
signal leccion_superada

const ALIADO := "res://escenas/aliado.tscn"
const ESQUELETO := "res://escenas/esqueleto.tscn"

## Entrada de las ruinas (trigger ⑫): la línea x = 77,5, de z = 22,8 a z = 29,6.
const TRIGGER_X := 77.5
const TRIGGER_Z := Vector2(22.8, 29.6)
## Composición de la escena: el aliado en el centro de la plaza y un esqueleto a cada lado, los tres en línea DE TRAVÉS
## en la pantalla (con la cámara a 45°, la dirección (1, −1) del mundo): se ven de perfil, sin taparse. A, a la derecha,
## le ataca de frente; B, a la izquierda (del lado del jugador), acecha a su espalda. El jugador se para en la misma
## fila, a la izquierda: al volver la cámara a él, la escena queda dentro del encuadre.
const PARADA := Vector2(79.3, 25.0)  ## donde el caballero se para a mirar
const POS_ALIADO := Vector2(83, 21.5)
const EJE_PELEA := Vector2(0.7071, -0.7071)  ## de B hacia A (de izquierda a derecha en pantalla)
const POS_A := POS_ALIADO + EJE_PELEA * 1.5
const POS_B := POS_ALIADO - EJE_PELEA * 1.6
const RONDA_B := POS_ALIADO - EJE_PELEA * 1.25  ## a donde se acerca B por la espalda (y donde espera si ya se vio)
const CENTRO_PELEA := POS_ALIADO  ## a donde se desplaza la cámara
const CENTRO_RUINAS := Vector2(84, 22)
## Salida norte (trigger ⑮): la línea z = 13 (el prompt dice 12,4, pero ahí empiezan las rocas del derrumbe y el cuerpo
## del caballero apenas la alcanza), de x = 83,8 a x = 88,2.
const FIN_Z := 13.0
const FIN_X := Vector2(83.8, 88.2)
const EMISOR := POS_ALIADO + EJE_PELEA * 0.75  ## entre el aliado y A, donde chocan las armas
const VISTA_B := 14.0  ## m: en la plaza, B ve al caballero desde cualquier punto (salvo cuando espera: dist_activar_b)

enum Fase { ESPERA, PROTEGER, RESULTADO, CONTRAATACAR, SUPERADA }

@export_group("⑫ Encuadre")
@export var t_encuadre := 1.2  ## s que tarda la cámara en llegar a la pelea
@export var zoom_cinematica := 0.9  ## ligero acercamiento (× el encuadre normal)
@export var t_vuelta_camara := 1.0

@export_group("⑬ Tiempos (s desde que la cámara llega)")
@export var t_segundo_golpe := 1.6  ## A prepara un golpe largo y muy visible
@export var t_parry := 2.2  ## impacto: el tajo del aliado desvía el de A (parry de ataque) y lo manda atrás
@export var t_golpe_b := 2.35  ## acto seguido, B, ya a su espalda, levanta la espada
@export var t_aliado_cae := 2.85  ## el tajo de B le alcanza (≈ 0,5 s de preparación: el ritmo de la demo)
@export var t_a_cae := 3.2  ## A, malherido por el contraataque, se desmorona al acabar el traspié
@export var t_b_mira := 4.4  ## B se gira hacia el caballero y la cámara vuelve
@export var t_b_anda := 5.6  ## B va a por el caballero (⑭)
@export var t_b_acecha := 2.3  ## s que tarda B en acercarse, paso a paso, a la espalda del aliado
@export var traspie_a := Vector2(1.1, 0.7)  ## m y s del traspié de A (los del parry del protagonista)
@export var t_mirada_b := 0.6
@export var camara_lenta_parry := Vector2(0.3, 0.25)  ## escala de tiempo y s reales del fogonazo del parry

@export_group("⑭ Lección y B")
@export var vida_b := 3
@export var paciencia_b := Vector2(2.0, 3.0)  ## s que espera una brecha (≈ cadencia de 2–3 s)
@export var giro_guardia_b := 3.14  ## rad/s con el escudo alzado (180°/s)
@export var lento_b := 0.6  ## fracción de su velocidad durante la aproximación inicial
@export var t_lento_b := 3.0
@export var escala_proteger := 0.1
@export var t_max_proteger := 4.0  ## s reales como mucho de cámara lenta esperando la guardia
@export var escala_contraatacar := 0.5
@export var desaturado := 0.5
@export var repeticiones := 2  ## veces que se repite la lección si le dan sin bloquear
@export var dist_activar_b := 6.0  ## m: si la escena ya se vio, B espera hasta tener al caballero así de cerca

@export_group("⑮ Fin")
@export var t_continuara := 3.0
@export var t_fundido_fin := 1.0
@export var escena_siguiente := "res://escenas/demo.tscn"

var combate: TutorialCombate  ## para soltar llamitas (lo pone NivelTutorial)
var aliado: Aliado
var a: Esqueleto
var b: Esqueleto
var emisor: EmisorChoques
var en_cinematica := false
var fase := Fase.ESPERA
var intentos := 0  ## lecciones que quedan
var fin_cruzado := false
var b_esperando := false  ## B espera en su puesto a tener al caballero cerca (escena ya vista, o tras morir)

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso
var _t_real := 0.0  ## s de reloj en la fase actual de la lección
var _vida_b := 0
var _b_se_recupera := false  ## en CONTRAATACAR: ya se ha visto a B en su recuperación (la ventana se abrió)


func _ready() -> void:
	emisor = EmisorChoques.new()
	emisor.name = "EmisorChoques"
	emisor.position = TutorialCombate.en(EMISOR) + Vector3.UP * 1.0
	emisor.adelanto = float(Esqueleto.ATAQUE[2]) / Esqueleto.FPS
	add_child(emisor)
	aliado = (load(ALIADO) as PackedScene).instantiate() as Aliado
	aliado.name = "Aliado"
	aliado.position = TutorialCombate.en(POS_ALIADO)
	aliado.rotation.y = _giro(POS_ALIADO, POS_A)  # de cara a A, de espaldas a B
	add_child(aliado)
	a = _crear_esqueleto("EsqueletoA", POS_A, _giro(POS_A, POS_ALIADO))
	b = _crear_esqueleto("EsqueletoB", POS_B, _giro(POS_B, POS_ALIADO))
	b.vida_maxima = vida_b
	b.vida = vida_b
	b.paciencia = paciencia_b
	b.giro_guardia = giro_guardia_b
	b.vista = VISTA_B
	b.correa = 13.0
	b.ancla_correa = TutorialCombate.en(CENTRO_RUINAS)
	b.murio.connect(_al_morir_b)
	b.ataque_empezado.connect(_al_atacar_b)
	b.golpe_resuelto.connect(_al_resolver_golpe_b)
	intentos = 1 + repeticiones
	emisor.va_a_chocar.connect(_a_golpea_en_bucle)
	emisor.choque.connect(_aliado_para_en_bucle)
	_buscar.call_deferred()


func _crear_esqueleto(nombre: String, p: Vector2, giro: float) -> Esqueleto:
	var e := (load(ESQUELETO) as PackedScene).instantiate() as Esqueleto
	e.name = nombre
	e.position = TutorialCombate.en(p)
	e.rotation.y = giro
	e.rearmarse = false
	add_child(e)
	e.guionizar(false)  # conserva el suelo: luego cae muerto o vuelve a pelear
	e.anim.guardia_obj = 1.0
	return e


func _buscar() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	a.objetivo = _jugador
	b.objetivo = _jugador
	_jugador.murio.connect(_al_morir_jugador)
	_jugador.reaparecio.connect(_al_reaparecer_jugador)
	if EstadoJuego.cinematica_ruinas_vista:
		_ya_vista()


## La escena ya se vio (se volvió a cargar el nivel sin reiniciar la partida): el aliado yace, A no está y B espera.
func _ya_vista() -> void:
	emisor.apagar()
	aliado.muerto = true
	aliado.anim.poner(&"caer_bocabajo", Aliado.FOTOGRAMA_TENDIDO, 0.0)
	a.queue_free()
	a = null
	b.global_position = TutorialCombate.en(RONDA_B)
	b.cambiar_puesto(TutorialCombate.en(RONDA_B))
	b.desguionizar()
	_b_espera()


## B espera en su puesto, tras la espalda del aliado, hasta tener al caballero a «dist_activar_b» m (ver _physics_process).
func _b_espera() -> void:
	b.vista = dist_activar_b
	b_esperando = true


## Tras morir en las ruinas (F5): el caballero reaparece en CP2 sin cinemática (ya está vista) y NivelTutorial ha
## devuelto a B a su puesto con la vida llena. B vuelve a esperar a tenerle cerca, y la lección de bloqueo se rearma
## si no estaba superada.
func _al_reaparecer_jugador(revivido: bool) -> void:
	if not revivido or not EstadoJuego.cinematica_ruinas_vista or not is_instance_valid(b) \
			or b.estado == Enemigo.Estado.MUERTO:
		return
	_b_espera()
	if not EstadoJuego.leccion_bloqueo:
		fase = Fase.ESPERA
		intentos = 1 + repeticiones


func _exit_tree() -> void:
	if Recursos.escala_tiempo != 1.0:
		Efectos.poner_escala(1.0)  # que la cámara lenta no pase a la escena siguiente (reiniciar, la demo)


func _physics_process(_delta: float) -> void:
	if not _jugador:
		return
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
	if b_esperando and is_instance_valid(b) and _jugador.esta_vivo() \
			and b.global_position.distance_to(_jugador.global_position) <= dist_activar_b:
		b_esperando = false
		b.vista = VISTA_B  # ya le ha visto: no lo pierde en cuanto el caballero se aparte un paso
	if not EstadoJuego.cinematica_ruinas_vista and _jugador.con_control() and p.x >= TRIGGER_X \
			and p.y >= TRIGGER_Z.x and p.y <= TRIGGER_Z.y:
		_cinematica()
	if not fin_cruzado and _jugador.con_control() and p.y <= FIN_Z and p.x >= FIN_X.x and p.x <= FIN_X.y:
		_fin()


func _process(delta: float) -> void:
	if fase == Fase.ESPERA or fase == Fase.SUPERADA or Engine.time_scale <= 0.0:
		return
	_t_real += delta / Engine.time_scale  # delta llega escalado: así se mide en segundos de reloj
	match fase:
		Fase.PROTEGER:
			if _jugador.guardia_alta or _t_real >= t_max_proteger:
				_fin_camara_lenta()
				fase = Fase.RESULTADO
		Fase.RESULTADO:
			# El tajo acabó sin tocarle (o B fue interrumpido): se espera al siguiente.
			if b.estado != Enemigo.Estado.ATAQUE and _t_real > 0.3:
				fase = Fase.ESPERA
				_interfaz.ocultar_aviso()
		Fase.CONTRAATACAR:
			# Justo al pararle el tajo aún no ha pasado su impacto (y la parada del bloqueo congela un instante): la
			# ventana no se da por cerrada hasta haberla visto abierta. El tope, por si B no llegara a recuperarse.
			_b_se_recupera = _b_se_recupera or b.en_recuperacion()
			if b.vida < _vida_b or b.estado == Enemigo.Estado.MUERTO or (_b_se_recupera and not b.en_recuperacion()) \
					or _t_real > 3.0:
				_superar()


# --- ⑪ La pelea en bucle (antes de la escena) --------------------------------------------------------

func _a_golpea_en_bucle() -> void:
	if not en_cinematica and a and a.estado == Enemigo.Estado.GUION and not aliado.muerto:
		a.guion_atacar(emisor.adelanto)


func _aliado_para_en_bucle() -> void:
	if not en_cinematica and a and not aliado.muerto:
		aliado.bloquear(a.global_position, false, false)  # el «clang» ya lo pone el emisor; sin retroceso


# --- ⑫ ⑬ La escena -------------------------------------------------------------------------------

func _cinematica() -> void:
	EstadoJuego.cinematica_ruinas_vista = true
	en_cinematica = true
	emisor.pausar(true)
	_interfaz.menu_bloqueado = true
	_jugador.fijado = null
	_jugador.guion.caminar_a(TutorialCombate.en(PARADA))
	_interfaz.cine().barras(true)
	_camara.enfocar(TutorialCombate.en(CENTRO_PELEA), t_encuadre)
	_camara.ajustar_zoom(zoom_cinematica, t_encuadre)
	await _esperar(t_encuadre)
	var t := 0.0
	# 0,0: A golpea el escudo (bloqueo normal); B se acerca despacio a su espalda.
	a.guion_atacar(emisor.adelanto)
	_mover_actor(b, RONDA_B, t_b_acecha)
	await _esperar(emisor.adelanto)
	aliado.bloquear(a.global_position)
	t += emisor.adelanto
	# 1,6: A prepara un golpe largo y muy visible...
	await _esperar(t_segundo_golpe - t)
	t = t_segundo_golpe
	Sonidos.reproducir(&"aviso_ataque", a.global_position)
	a.guion_atacar(t_parry - t_segundo_golpe)
	# ...y el aliado, en guardia, responde con un tajo justo antes (parry de ataque, como el del protagonista):
	# su impacto cae a la vez que el de A. A sale despedido hacia atrás.
	var adelanto_tajo := float(Aliado.TAJO_IMPACTO - Aliado.TAJO_DESDE) / Esqueleto.FPS
	await _esperar(t_parry - adelanto_tajo - t)
	await aliado.contraatacar(a.global_position)
	t = t_parry
	Efectos.camara_lenta(get_tree(), camara_lenta_parry.x, camara_lenta_parry.y)
	a.guion_traspie(traspie_a.x, traspie_a.y)
	# 2,35: acto seguido, con el brazo aún extendido y de espaldas, B le ataca.
	await _esperar(t_golpe_b - t)
	t = t_golpe_b
	b.orientar(aliado.global_position - b.global_position)
	b.guion_atacar(t_aliado_cae - t_golpe_b)
	# 2,85: el aliado cae y ya no se levanta. Se acaban los choques.
	await _esperar(t_aliado_cae - t)
	t = t_aliado_cae
	aliado.morir()
	emisor.apagar()
	# 3,2: A, malherido por el contraataque, se desmorona.
	await _esperar(t_a_cae - t)
	t = t_a_cae
	a.morir_ya()
	# 4,4: B se gira despacio hacia el caballero; la cámara vuelve y salen las barras.
	await _esperar(t_b_mira - t)
	t = t_b_mira
	_girar_actor(b, _jugador.global_position, t_mirada_b)
	_camara.volver_al_jugador(t_vuelta_camara)
	_camara.ajustar_zoom(1.0, t_vuelta_camara)
	_interfaz.cine().barras(false)
	# 5,6: B va a por el caballero, despacio al principio (⑭).
	await _esperar(maxf(t_b_anda - t, t_vuelta_camara))
	en_cinematica = false
	_interfaz.menu_bloqueado = false
	_jugador.devolver_control()
	_soltar_b()
	cinematica_terminada.emit()


## B pasa a la IA, al «lento_b» de su velocidad durante «t_lento_b» s para dar margen.
func _soltar_b() -> void:
	var vel := b.vel_persecucion
	b.vel_persecucion = vel * lento_b
	b.cambiar_puesto(TutorialCombate.en(RONDA_B))  # si el caballero muere, B le esperará aquí (F5)
	b.desguionizar()
	await _esperar(t_lento_b)
	if is_instance_valid(b):
		b.vel_persecucion = vel


## Lleva a un actor de guion hasta «p» en «segundos», andando (su animación sigue a su velocidad).
func _mover_actor(e: Enemigo, p: Vector2, segundos: float) -> void:
	var meta := TutorialCombate.en(p)
	var d := (meta - e.global_position) * Vector3(1, 0, 1)
	e.velocity = d / segundos
	e.mirada = atan2(d.x, d.z)
	await _esperar(segundos)
	if is_instance_valid(e) and e.estado == Enemigo.Estado.GUION:
		e.velocity = Vector3.ZERO


## Gira a un actor de guion hacia «hacia» en «segundos» (despacio, a velocidad constante).
func _girar_actor(e: Enemigo, hacia: Vector3, segundos: float) -> void:
	var d := hacia - e.global_position
	var desde := e.mirada
	var meta := atan2(d.x, d.z)
	var t := create_tween()
	t.tween_method(func(k: float) -> void: e.mirada = lerp_angle(desde, meta, k), 0.0, 1.0, segundos)


func _esperar(s: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(s, 0.0))
	return t.finished


# --- ⑭ Lección de bloqueo --------------------------------------------------------------------------

func _al_atacar_b() -> void:
	if EstadoJuego.leccion_bloqueo or fase != Fase.ESPERA or intentos <= 0 or not _jugador.esta_vivo():
		return
	intentos -= 1
	fase = Fase.PROTEGER
	_t_real = 0.0
	_interfaz.menu_bloqueado = true
	Efectos.poner_escala(escala_proteger)
	_interfaz.cine().desaturar(desaturado, 0.15)
	_interfaz.mostrar_aviso(tr(&"tut_proteger"), 30.0)


func _fin_camara_lenta() -> void:
	Efectos.poner_escala(1.0, 0.15)
	_interfaz.cine().desaturar(0.0, 0.15)


func _al_resolver_golpe_b(resultado: StringName) -> void:
	if EstadoJuego.leccion_bloqueo or (fase != Fase.RESULTADO and fase != Fase.PROTEGER):
		return
	if fase == Fase.PROTEGER:
		_fin_camara_lenta()
	match resultado:
		Golpe.BLOQUEADO:
			fase = Fase.CONTRAATACAR
			_t_real = 0.0
			_vida_b = b.vida
			_b_se_recupera = false
			Efectos.poner_escala(escala_contraatacar)
			_interfaz.mostrar_aviso(tr(&"tut_contraatacar"), 30.0)
		Golpe.PARRY:
			_superar()  # el premio de quien lo clava: ya sabe protegerse
		_:
			# Le han dado sin bloquear: la lección vuelve en el siguiente ataque (si quedan intentos).
			fase = Fase.ESPERA
			_interfaz.menu_bloqueado = false
			_interfaz.ocultar_aviso()


func _superar() -> void:
	fase = Fase.SUPERADA
	EstadoJuego.leccion_bloqueo = true
	_interfaz.menu_bloqueado = false
	Efectos.poner_escala(1.0, 0.15)
	_interfaz.ocultar_aviso()
	leccion_superada.emit()


## Morir con la cámara lenta puesta: el tiempo vuelve a 1 antes del fundido.
func _al_morir_jugador() -> void:
	if fase == Fase.PROTEGER or fase == Fase.RESULTADO or fase == Fase.CONTRAATACAR:
		fase = Fase.ESPERA
		_interfaz.menu_bloqueado = false
		_interfaz.ocultar_aviso()
	Efectos.poner_escala(1.0)
	_interfaz.cine().desaturar(0.0, 0.1)


func _al_morir_b() -> void:
	emisor.apagar()
	if fase != Fase.SUPERADA and fase != Fase.ESPERA:
		_superar()
	combate.soltar_llamita(Vector2(b.global_position.x, b.global_position.z)).name = "LlamitaRuinas"
	b_murio.emit()  # (F6: aquí, 2,5 s de silencio del ambiente antes de que vuelva)


# --- ⑮ Fin -------------------------------------------------------------------------------------------

func _fin() -> void:
	fin_cruzado = true
	_jugador.tomar_control()
	_interfaz.menu_bloqueado = true
	Efectos.poner_escala(1.0)
	_interfaz.mostrar_aviso(tr(&"fin_seccion"), t_continuara)
	await _esperar(t_continuara)
	await _interfaz.fundido(1.0, t_fundido_fin)
	get_tree().change_scene_to_file(escena_siguiente)


## Giro Y de Godot para que un actor en «desde» mire hacia «hacia» (su frente es +Z local).
static func _giro(desde: Vector2, hacia: Vector2) -> float:
	return atan2(hacia.x - desde.x, hacia.y - desde.y)
