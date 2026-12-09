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
const PARADA := Vector2(78.5, 25.8)  ## donde el caballero se para a mirar
const CENTRO_PELEA := Vector2(85.2, 19.4)  ## a donde se desplaza la cámara
const POS_ALIADO := Vector2(85, 21)
const POS_A := Vector2(87.2, 21)
const POS_B := Vector2(82, 17.4)
const RONDA_B := Vector2(83.5, 20.4)  ## a donde llega B rodeando al aliado (y donde espera si ya se vio la escena)
const CENTRO_RUINAS := Vector2(84, 22)
## Salida norte (trigger ⑮): la línea z = 13 (el prompt dice 12,4, pero ahí empiezan las rocas del derrumbe y el cuerpo
## del caballero apenas la alcanza), de x = 83,8 a x = 88,2.
const FIN_Z := 13.0
const FIN_X := Vector2(83.8, 88.2)
const EMISOR := Vector2(88, 21)

enum Fase { ESPERA, PROTEGER, RESULTADO, CONTRAATACAR, SUPERADA }

@export_group("⑫ Encuadre")
@export var t_encuadre := 1.2  ## s que tarda la cámara en llegar a la pelea
@export var zoom_cinematica := 0.9  ## ligero acercamiento (× el encuadre normal)
@export var t_vuelta_camara := 1.0

@export_group("⑬ Tiempos (s desde que la cámara llega)")
@export var t_segundo_golpe := 1.6  ## A prepara el golpe largo y muy visible
@export var t_parry := 2.2  ## defensa perfecta del aliado
@export var t_contraataque := 2.8  ## estocada del aliado: A se desmorona
@export var t_golpe_b := 3.4  ## B, ya a su espalda, golpea
@export var t_aliado_cae := 3.7
@export var t_b_mira := 4.8  ## B se gira hacia el caballero y la cámara vuelve
@export var t_b_anda := 6.0  ## B va a por el caballero (⑭)
@export var t_b_rodea := 3.2  ## s que tarda B en llegar a la espalda del aliado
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

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso
var _t_real := 0.0  ## s de reloj en la fase actual de la lección
var _vida_b := 0


func _ready() -> void:
	emisor = EmisorChoques.new()
	emisor.name = "EmisorChoques"
	emisor.position = TutorialCombate.en(EMISOR) + Vector3.UP * 1.0
	emisor.adelanto = float(Esqueleto.ATAQUE[2]) / Esqueleto.FPS
	add_child(emisor)
	aliado = (load(ALIADO) as PackedScene).instantiate() as Aliado
	aliado.name = "Aliado"
	aliado.position = TutorialCombate.en(POS_ALIADO)
	aliado.rotation.y = PI / 2.0  # mira al este, hacia A
	add_child(aliado)
	a = _crear_esqueleto("EsqueletoA", POS_A, -PI / 2.0)
	b = _crear_esqueleto("EsqueletoB", POS_B, atan2(POS_ALIADO.x - POS_B.x, POS_ALIADO.y - POS_B.y))
	b.vida_maxima = vida_b
	b.vida = vida_b
	b.paciencia = paciencia_b
	b.giro_guardia = giro_guardia_b
	b.vista = 14.0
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
	b.desguionizar()
	b.vista = dist_activar_b


func _exit_tree() -> void:
	if Recursos.escala_tiempo != 1.0:
		Efectos.poner_escala(1.0)  # que la cámara lenta no pase a la escena siguiente (reiniciar, la demo)


func _physics_process(_delta: float) -> void:
	if not _jugador:
		return
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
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
			# (justo al pararle el tajo aún no ha pasado su impacto: se le da un instante antes de mirar)
			if b.vida < _vida_b or b.estado == Enemigo.Estado.MUERTO or (_t_real > 0.25 and not b.en_recuperacion()):
				_superar()


# --- ⑪ La pelea en bucle (antes de la escena) --------------------------------------------------------

func _a_golpea_en_bucle() -> void:
	if not en_cinematica and a and a.estado == Enemigo.Estado.GUION and not aliado.muerto:
		a.guion_atacar(emisor.adelanto)


func _aliado_para_en_bucle() -> void:
	if not en_cinematica and a and not aliado.muerto:
		aliado.bloquear(a.global_position, false)  # el «clang» ya lo pone el emisor


# --- ⑫ ⑬ La escena -------------------------------------------------------------------------------

func _cinematica() -> void:
	EstadoJuego.cinematica_ruinas_vista = true
	en_cinematica = true
	emisor.pausar(true)
	_interfaz.menu_bloqueado = true
	_jugador.fijado = null
	_jugador.caminar_a(TutorialCombate.en(PARADA))
	_interfaz.cine().barras(true)
	_camara.enfocar(TutorialCombate.en(CENTRO_PELEA), t_encuadre)
	_camara.ajustar_zoom(zoom_cinematica, t_encuadre)
	await _esperar(t_encuadre)
	var t := 0.0
	# 0,0: A golpea el escudo (bloqueo normal); B empieza a rodear al aliado.
	a.guion_atacar(emisor.adelanto)
	_mover_actor(b, RONDA_B, t_b_rodea)
	await _esperar(emisor.adelanto)
	aliado.bloquear(a.global_position)
	t += emisor.adelanto
	# 1,6: A prepara un golpe largo y muy visible...
	await _esperar(t_segundo_golpe - t)
	t = t_segundo_golpe
	Sonidos.reproducir(&"aviso_ataque", a.global_position)
	a.guion_atacar(t_parry - t_segundo_golpe)
	# 2,2: ...y el aliado hace la defensa perfecta: A queda aturdido.
	await _esperar(t_parry - t)
	t = t_parry
	aliado.parry(a.global_position)
	Efectos.camara_lenta(get_tree(), camara_lenta_parry.x, camara_lenta_parry.y)
	a.guion_aturdir(0.5)
	# 2,8: estocada; A se desmorona.
	await _esperar(t_contraataque - t)
	await aliado.estocada()
	t = t_contraataque + 7.0 / Esqueleto.FPS
	Sonidos.reproducir(&"impacto", a.global_position, -3.0)
	Efectos.destello(a.modelo)
	a.morir_ya()
	# 3,4: el aliado sigue vendido tras atacar, de espaldas a B, que golpea.
	await _esperar(maxf(t_golpe_b - t, 0.0))
	t = maxf(t, t_golpe_b)
	b.orientar(aliado.global_position - b.global_position)
	b.guion_atacar(t_aliado_cae - t_golpe_b)
	# 3,7: el aliado cae y ya no se levanta. Se acaban los choques.
	await _esperar(t_aliado_cae - t)
	t = t_aliado_cae
	aliado.morir()
	emisor.apagar()
	# 4,8: B se gira despacio hacia el caballero; la cámara vuelve y salen las barras.
	await _esperar(t_b_mira - t)
	t = t_b_mira
	_girar_actor(b, _jugador.global_position, t_mirada_b)
	_camara.volver_al_jugador(t_vuelta_camara)
	_camara.ajustar_zoom(1.0, t_vuelta_camara)
	_interfaz.cine().barras(false)
	# 6,0: B va a por el caballero, despacio al principio (⑭).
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
