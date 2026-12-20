class_name SecuenciaRuinas
extends Node3D
## Tutorial, de las ruinas al final (beats ⑪ ⑫ ⑬ ⑭ ⑮; ver juego/tasks/tutorial-v1/SPEC.md). Lo crea TramoCampamento.
##   ⑪ Llamada: el aliado pelea contra el esqueleto A en las ruinas; sus choques se oyen desde el puente (EmisorChoques)
##      y, al llegar, se ve a A golpear su escudo una y otra vez.
##   ⑫ Al cruzar la entrada de las ruinas (una sola vez): el caballero anda solo hasta pararse, entran las barras de cine
##      y la cámara se desplaza a la pelea.
##   ⑬ Secuencia: el aliado para un golpe y responde al siguiente con un parry de ataque (fogonazo de cámara lenta,
##      0,3× durante 0,5 s reales) que manda a A atrás; A se desmorona y, aún con el brazo extendido, B le mata por la
##      espalda (A cae antes que el aliado, no a la vez: tarea mas-mejoras-tutorial). B se gira hacia el caballero, la cámara vuelve y B va a por él. Lección sin texto: el parry se aprende mirando, y después
##      de atacar quedas vendido.
##   ⑭ Combate con B: un esqueleto de espada normal, sin cámara lenta. Arranca despacio unos segundos, para dar margen,
##      y en cuanto lanza su primer tajo sale la lección del parry («tut_parry», sin parar el juego), que se queda hasta
##      que el caballero hace uno o B cae.
##   ⑮ Salida: sin el memorial del aliado formado no se cruza el arco del norte; formado, se sigue andando hacia el
##      tramo 2 (el «Continuará…» provisional está al final de su camino: FinProvisional), con el rótulo «Ruinas
##      Drazgas» la primera vez que se cruza.
##
## La secuencia es un guion con esperas («await») sobre temporizadores de este nodo: se congelan con la pausa y
## siguen la escala de tiempo. Los tiempos están en la tabla de abajo, ajustables desde el inspector.

signal cinematica_terminada
signal b_murio
signal memorial_listo  ## el memorial ya está sobre el aliado tendido (tarea mecanica-memorial)
signal salida_cerrada  ## acabó la escena de «Presenta tus respetos a los caídos»

const ID_MEMORIAL := &"ruinas"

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
## Bloqueo suave de la salida norte (⑮): la línea z = 13 (el prompt dice 12,4, pero ahí empiezan las rocas del derrumbe y el cuerpo
## del caballero apenas la alcanza), de x = 83,8 a x = 88,2.
const FIN_Z := 13.0
const FIN_X := Vector2(83.8, 88.2)
const ROTULO_Z := 14.0  ## al norte de esta línea ya se ha cruzado el arco (sus jambas están en z = 14,6)
const AVISO_SIN_FIN := 3600.0  ## s: la lección del parry se queda hasta que se quita
const EMISOR := POS_ALIADO + EJE_PELEA * 0.75  ## entre el aliado y A, donde chocan las armas
const VISTA_B := 14.0  ## m: en la plaza, B ve al caballero desde cualquier punto (salvo cuando espera: dist_activar_b)

@export_group("⑫ Encuadre")
@export var t_encuadre := 1.2  ## s que tarda la cámara en llegar a la pelea
@export var zoom_cinematica := 0.9  ## ligero acercamiento (× el encuadre normal)
@export var t_vuelta_camara := 1.0

@export_group("⑬ Tiempos (s desde que la cámara llega)")
@export var t_segundo_golpe := 1.6  ## A prepara un golpe largo y muy visible
@export var t_parry := 2.2  ## impacto: el tajo del aliado desvía el de A (parry de ataque) y lo manda atrás
@export var t_golpe_b := 2.35  ## acto seguido, B, ya a su espalda, levanta la espada
@export var t_aliado_cae := 2.85  ## el tajo de B le alcanza (≈ 0,5 s de preparación: el ritmo de la demo)
@export var t_a_cae := 2.5  ## A, malherido por el contraataque, cae tras un traspié corto (antes que el aliado)
@export var t_b_mira := 4.4  ## B se gira hacia el caballero y la cámara vuelve
@export var t_b_anda := 5.6  ## B va a por el caballero (⑭)
@export var t_b_acecha := 2.3  ## s que tarda B en acercarse, paso a paso, a la espalda del aliado
@export var traspie_a := Vector2(0.8, 0.35)  ## m y s del traspié de A: corto, para que caiga antes que el aliado
@export var t_mirada_b := 0.6
@export var camara_lenta_parry := Vector2(0.3, 0.5)  ## escala de tiempo y s reales del fogonazo del parry

@export_group("⑭ B")
@export var vida_b := 3
@export var paciencia_b := Vector2(2.0, 3.0)  ## s que espera una brecha (≈ cadencia de 2–3 s)
@export var giro_guardia_b := 3.14  ## rad/s con el escudo alzado (180°/s)
@export var lento_b := 0.6  ## fracción de su velocidad durante la aproximación inicial (margen, no ayuda)
@export var t_lento_b := 3.0
@export var dist_activar_b := 6.0  ## m: si la escena ya se vio, B espera hasta tener al caballero así de cerca

@export_group("⑮ Salida sin memorial (tarea mecanica-memorial)")
@export var t_giro_salida := 0.4  ## se da la vuelta hacia el caído
@export var t_camara_al_caido := 1.0
@export var t_mirar_caido := 1.2
@export var t_camara_vuelve := 0.8
@export var t_aviso_respetos := 3.0
@export var retroceso_salida := 1.5  ## m que anda hacia atrás, fuera del paso, antes de recuperar el control

var combate: TutorialCombate  ## para soltar llamitas (lo pone NivelTutorial)
var aliado: Aliado
var a: Esqueleto
var b: Esqueleto
var emisor: EmisorChoques
var en_cinematica := false
var b_esperando := false  ## B espera en su puesto a tener al caballero cerca (escena ya vista, o tras morir)
var memorial: Memorial  ## sobre el aliado, en cuanto queda tendido (tarea mecanica-memorial)
var en_salida_cerrada := false  ## pasando la escena de «Presenta tus respetos a los caídos»
var aviso_parry_visible := false
var _t_parry_oculto := 0.0  ## s seguidos sin ningún aviso en pantalla con la lección activa

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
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
	emisor.va_a_chocar.connect(_a_golpea_en_bucle)
	emisor.choque.connect(_aliado_para_en_bucle)
	aliado.tendido.connect(_montar_memorial)
	_buscar.call_deferred()


func _crear_esqueleto(nombre: String, p: Vector2, giro: float) -> Esqueleto:
	var e := (load(ESQUELETO) as PackedScene).instantiate() as Esqueleto
	e.name = nombre
	e.position = TutorialCombate.en(p)
	e.rotation.y = giro
	e.rearmarse = false
	e.reinicio_memorial = false  # el memorial no reinicia a los del tutorial
	e.sigilo = false  # tarea sigilo: el tutorial no lo usa (entran en escena ya peleando)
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
	_jugador.golpe_recibido.connect(_al_recibir_golpe)
	if EstadoJuego.cinematica_ruinas_vista:
		_ya_vista()
		if EstadoJuego.memorial_formado(_escena(), ID_MEMORIAL):
			aliado.visible = false  # ya hay túmulo: el cuerpo no llega a verse mientras se tiende (lo entierra el memorial)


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


## Contrato «reiniciables» (ReinicioMundo): con la escena ya vista, B vuelve a su puesto con la vida llena (vivo o
## muerto) y a esperar a tener al caballero cerca, sin repetir la cinemática. Con el memorial del aliado formado, B ya
## cayó para siempre y no vuelve.
func reiniciar_mundo() -> void:
	if not EstadoJuego.cinematica_ruinas_vista or not is_instance_valid(b) \
			or ReinicioMundo.zona_protegida(get_tree(), b.zona):
		return
	var puesto := TutorialCombate.en(RONDA_B)
	b.desguionizar()
	b.restablecer(puesto)
	b.cambiar_puesto(puesto)
	_b_espera()

func _exit_tree() -> void:
	if Recursos.escala_tiempo != 1.0:
		Efectos.poner_escala(1.0)  # que la cámara lenta no pase a la escena siguiente (reiniciar, la demo)


func _physics_process(_delta: float) -> void:
	if not _jugador:
		return
	var p := Vector2(_jugador.global_position.x, _jugador.global_position.z)
	_vigilar_aviso_parry()
	if not EstadoJuego.rotulo_drazgas_visto and memorial and memorial.esta_formado() and _jugador.con_control() \
			and p.y <= ROTULO_Z and p.x >= FIN_X.x and p.x <= FIN_X.y:
		EstadoJuego.rotulo_drazgas_visto = true
		_interfaz.mostrar_rotulo_zona(tr(&"zona_ruinas_drazgas"))
	if b_esperando and is_instance_valid(b) and _jugador.esta_vivo() \
			and b.global_position.distance_to(_jugador.global_position) <= dist_activar_b:
		b_esperando = false
		b.vista = VISTA_B  # ya le ha visto: no lo pierde en cuanto el caballero se aparte un paso
	if not EstadoJuego.cinematica_ruinas_vista and _jugador.con_control() and p.x >= TRIGGER_X \
			and p.y >= TRIGGER_Z.x and p.y <= TRIGGER_Z.y:
		_cinematica()
	if not en_salida_cerrada and _jugador.con_control() and p.y <= FIN_Z and p.x >= FIN_X.x \
			and p.x <= FIN_X.y and not (memorial and memorial.esta_formado()):
		_salida_cerrada()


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
	# 2,5: A, malherido por el contraataque, se desmorona tras el traspié: el aliado ha ganado su duelo...
	await _esperar(t_a_cae - t)
	t = t_a_cae
	a.morir_ya()
	# 2,85: ...y en ese instante cae a manos de B y ya no se levanta. Se acaban los choques.
	await _esperar(t_aliado_cae - t)
	t = t_aliado_cae
	aliado.morir()
	emisor.apagar()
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


# --- ⑭ B ----------------------------------------------------------------------------------------------

func _al_morir_b() -> void:
	emisor.apagar()
	if ReinicioMundo.toca_soltar_fija(get_tree(), &"LlamitaRuinas"):
		combate.soltar_llamita(Vector2(b.global_position.x, b.global_position.z)).name = "LlamitaRuinas"
	b_murio.emit()  # (F6: aquí, 2,5 s de silencio del ambiente antes de que vuelva)


## La lección del parry: sale en cuanto termina la secuencia (el control devuelto y B suelto) y se queda mientras B siga en
## pie: golpes, rodar o atacar no la quitan. Se va cuando B cae, el caballero muere o hace un parry (no vuelve). Tras morir
## vuelve en cuanto el caballero recupera el control y B ha vuelto a activarse.
func _vigilar_aviso_parry() -> void:
	var posible := not EstadoJuego.parry_visto and EstadoJuego.cinematica_ruinas_vista and not en_cinematica \
			and is_instance_valid(b) and b.estado != Enemigo.Estado.MUERTO and _jugador.esta_vivo()
	if aviso_parry_visible:
		if not posible:
			aviso_parry_visible = false
			_interfaz.ocultar_aviso()
		elif _interfaz.aviso_visible() == "":
			# Otro aviso (p. ej. «Cúrate») lo ha pisado y ya se ha ido: la lección vuelve (tras 0,6 s, para no pelear con su fundido).
			_t_parry_oculto += get_physics_process_delta_time()
			if _t_parry_oculto >= 0.6:
				_t_parry_oculto = 0.0
				_interfaz.mostrar_aviso(tr(&"tut_parry"), AVISO_SIN_FIN)
		else:
			_t_parry_oculto = 0.0
	elif posible and not b_esperando and _jugador.con_control():
		aviso_parry_visible = true
		_interfaz.mostrar_aviso(tr(&"tut_parry"), AVISO_SIN_FIN)


func _al_recibir_golpe(resultado: StringName) -> void:
	if aviso_parry_visible and resultado == Golpe.PARRY:
		EstadoJuego.parry_visto = true


# --- ⑭b Memorial sobre el aliado (tarea mecanica-memorial) ----------------------------------------------------

## El aliado acaba de quedar tendido y sólido: encima, su memorial (cinta azul noche; en el tutorial no reinicia a
## nadie). Su aviso no sale hasta que B muere (zona en calma). Si ya estaba formado, entierra al aliado al instante.
func _montar_memorial() -> void:
	if memorial or not is_instance_valid(aliado.cuerpo_solido):
		return
	var marco := aliado.cuerpo_solido.get_parent() as Node3D
	var forma := aliado.cuerpo_solido.get_child(0) as CollisionShape3D
	var tam := (forma.shape as BoxShape3D).size
	memorial = Memorial.new()
	memorial.name = "MemorialAliado"
	memorial.id = ID_MEMORIAL
	memorial.color_cinta = Aliado.AZUL_NOCHE
	memorial.cuerpos = [aliado, marco]
	# Colocado antes de entrar en el árbol: si ya estaba formado, su _ready entierra al aliado (y quita su caja) y pone
	# el túmulo, que tiene que nacer ya en su sitio.
	var t := Memorial.transform_sobre(marco, AABB(aliado.cuerpo_solido.position - tam * 0.5, tam),
			TutorialCombate.en(PARADA))
	memorial.transform = global_transform.affine_inverse() * t
	add_child(memorial)
	memorial_listo.emit()


## Cruza la salida sin haber formado el memorial: se para, se vuelve hacia el caído, la cámara va a él y vuelve,
## «Presenta tus respetos a los caídos» y retrocede fuera del paso. Si B vive, los de la zona se congelan mientras.
func _salida_cerrada() -> void:
	en_salida_cerrada = true
	_jugador.tomar_control()
	_jugador.invulnerable_guion = true
	_jugador.fijado = null
	_jugador.anim.soltar(0.1)
	_interfaz.menu_bloqueado = true
	var congelados: Array[Node] = []
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var en := e as Enemigo
		if en and en.esta_vivo() and en.process_mode != Node.PROCESS_MODE_DISABLED:
			en.process_mode = Node.PROCESS_MODE_DISABLED
			congelados.append(en)
	var caido := memorial.global_position if memorial else aliado.global_position
	_jugador.orientar(caido - _jugador.global_position)
	await _esperar(t_giro_salida)
	_camara.enfocar(caido, t_camara_al_caido)
	await _esperar(t_camara_al_caido + t_mirar_caido)
	_camara.volver_al_jugador(t_camara_vuelve)
	await _esperar(t_camara_vuelve)
	_interfaz.mostrar_aviso(tr(&"memorial_aviso"), t_aviso_respetos)
	_jugador.guion.caminar_a(_jugador.global_position + Vector3(0, 0, retroceso_salida))  # al sur: lejos del paso
	var t := 0.0
	while not _jugador.guion.en_destino() and t < 2.5:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	for e: Node in congelados:
		if is_instance_valid(e):
			e.process_mode = Node.PROCESS_MODE_INHERIT
	_jugador.invulnerable_guion = false
	_interfaz.menu_bloqueado = false
	_jugador.devolver_control()
	en_salida_cerrada = false
	salida_cerrada.emit()


func _escena() -> String:
	var actual := get_tree().current_scene
	return actual.scene_file_path if actual else ""


## Giro Y de Godot para que un actor en «desde» mire hacia «hacia» (su frente es +Z local).
static func _giro(desde: Vector2, hacia: Vector2) -> float:
	return atan2(hacia.x - desde.x, hacia.y - desde.y)
