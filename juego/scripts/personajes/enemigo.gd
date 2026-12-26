class_name Enemigo
extends Personaje
## Base de los esqueletos (cuerpo a cuerpo y arquero): vida, marcador de vida, ojos que brillan, empujes,
## aturdimiento, muerte y rearme. Las subclases deciden qué hacen en cada estado (≈ clase abstracta en Java:
## sobrescriben _clips_accion(), _vel_animacion(), _usa_guardia() y _comportamiento()).

## DORMIDO: enterrado, invisible y sin colisión, hasta que alzarse() lo saca del suelo (tutorial ⑧).
## GUION: lo mueve un guion del nivel (velocity puesta desde fuera): sin IA, sin física ni colisiones (tutorial ⑥).
enum Estado { REPOSO, PERSEGUIR, ACECHO, ATAQUE, BLOQUEO, HERIDO, ATURDIDO, MUERTO, DORMIDO, GUION }
## Qué hace mientras está desprevenido (tarea sigilo; ver Vigilancia). DEAMBULAR se añadirá cuando una zona lo use.
enum Conducta { ESTATICO, VISTAZOS }

signal murio  ## acaba de caer (el nivel decide qué pasa: soltar una llamita...)
signal alzado  ## terminó de alzarse y ya pelea
signal alertado(motivo: StringName)  ## deja de estar desprevenido: Vigilancia.VISTA, RUIDO, GOLPE o GRUPO
signal golpe_furtivo  ## le acaba de entrar un golpe del caballero estando desprevenido (doble de daño)
signal tiro_hecho  ## un tirador acaba de soltar su proyectil (lo escucha el DirectorDisparos)

## Tiradores (arquero, mago): lo pone el DirectorDisparos que lo gobierna; no dispara por su cuenta.
var bajo_director := false

@export var objetivo: Jugador
@export var vida_maxima := 3
@export var t_rearmarse := 3.5
## true: al morir se vuelve a levantar en su puesto a los t_rearmarse s. Desde la tarea mecanica-memorial, por defecto
## no: se desmorona, se queda bajo tierra y solo vuelve al descansar en un memorial o al morir el caballero (revivir()).
@export var rearmarse := false
@export var jefe := false  ## los jefes nunca se reinician (ni al descansar ni al morir el caballero)
@export var reinicio_memorial := true  ## false: el memorial no lo reinicia (los del tutorial)
@export var alcance_fijado := 0.0  ## m a los que se le puede fijar; 0 = el del caballero (9 m). El jefe: 20
@export var t_alzarse := 1.5  ## s que tarda en salir del suelo
@export var hondo_dormido := 0.9  ## m bajo el suelo a los que espera dormido
@export var delatable := false  ## dormido, la túnica enseña su silueta bajo tierra (MarcaDelatora)

@export_group("Sigilo")
@export var sigilo := true  ## false: nunca está desprevenido (siempre alerta, como antes de la tarea sigilo)
@export var conducta := Conducta.ESTATICO
@export var distraido := false  ## desprevenido ve a 1,5 m y oye a la mitad (Percepcion.DISTRAIDO_*)
@export var semiangulo_vista := Percepcion.SEMIANGULO  ## grados a cada lado del frente que abarca su vista
@export var alcance_vista := -1.0  ## m que alcanza su vista; < 0: el de su clase (_alcance_vista_defecto())
## VISTAZOS: alterna entre la orientación de la escena (base) y esta (rotación Y absoluta, en grados).
@export var mirada_alterna_grados := 0.0
@export var t_vistazo_base := 4.0  ## s mirando a la base
@export var t_vistazo_aviso := 0.6  ## s de aviso (giro corto y crujido) antes de girar hacia la alterna
@export var t_vistazo_alterno := 2.5  ## s mirando a la alterna
@export var giro_vistazo := 6.0  ## rad/s al girar desprevenido (vistazos y vuelta a su orientación)

@export_group("Esperanza")
## Sorteo de esperanza al morir (tarea esperanza-enemigos; ver SorteoEsperanza). Apagado por defecto: la demo lo enciende por
## instancia y el tutorial no (sus llamitas van a mano). Las muertes de guion (morir_ya) nunca sortean.
@export var suelta_esperanza := false
@export_range(0.0, 1.0, 0.01) var prob_esperanza := 0.25  ## probabilidad de soltar una llamita (un jefe: siempre)
@export var cantidad_esperanza := 1  ## lo que vale la llamita
@export var cantidad_esperanza_jefe := 3  ## lo que vale la llamita grande de un jefe

const PARADA_FURTIVA := 0.14  ## s de parada de impacto del golpe furtivo
const SACUDIDA_FURTIVA := 0.2
## Retroceso del golpe furtivo: una posición (un personaje, ver Medidas) en la dirección del golpe, en T_EMPUJE_FURTIVO s.
const EMPUJE_FURTIVO := Medidas.ANCHO_PERSONAJE
const T_EMPUJE_FURTIVO := 0.22

var estado := Estado.REPOSO
var zona: StringName  ## zona del escenario donde vive (ver Nivel): solo persigue dentro de ella
var vigilancia: Vigilancia  ## sigilo: desprevenido, detección, alerta de grupo y calma

var _casa: Vector3
var ultimo_suelo := Vector3.INF  ## último punto con suelo bajo su centro (solo si suelta_esperanza)
var _vida_n := 0  ## «generación» de su vida: revivir() la sube y la corrutina de _morir() que quede a medias se calla
var _alzar_n := 0  ## «generación» del alzarse: cancelar_alzarse() la sube y el alzarse a medias se calla
var _alzando := false  ## está saliendo del suelo (DORMIDO, con el modelo subiendo)
var _tween_alzar: Tween
var _t_herido := 0.45
var _ojos: Array[StandardMaterial3D] = []
var _brillo_base := 1.0
var _marcador: Label3D
var _estrellas: Node3D


func _ready() -> void:
	add_to_group(&"enemigos")
	add_to_group(&"fijables")
	collision_layer = Capas.ENEMIGOS
	vida = vida_maxima
	_casa = global_position
	zona = zona_en(_casa)
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	var vel := _vel_animacion()
	anim = Animador.new(modelo, _clips_accion(), vel.x, vel.y, _usa_guardia(), _usa_guardia())
	if not objetivo:
		objetivo = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_preparar_ojos()
	_marcador = Efectos.etiqueta("", 40, Color(0.95, 0.4, 0.32))
	_marcador.position = Vector3(0, 1.15, 0)
	add_child(_marcador)
	_actualizar_marcador()
	vigilancia = Vigilancia.new(self)
	_estrellas = Efectos.estrellas(self)
	if delatable:
		add_child(MarcaDelatora.new())


# --- Para sobrescribir ------------------------------------------------------------

func _clips_accion() -> Array[StringName]:
	return [&"recibir_dano", &"caer_bocabajo"]


## Velocidades (caminar, correr) a las que el Animador hace coincidir los ciclos de marcha.
func _vel_animacion() -> Vector2:
	return Vector2(1.0, 2.5)


## true: el AnimationTree lleva capa de guardia y marcha en todas direcciones (clips guardia, paso_*, caminar_atras).
func _usa_guardia() -> bool:
	return false


func _comportamiento(_delta: float) -> void:
	pass


func _al_ser_herido() -> void:
	pass


## Contrato de los tiradores (lo que les pide un DirectorDisparos); quien no dispara lo deja como está.
func a_tiro() -> bool:
	return false


## Pide un tiro, que empieza tras «retardo» s. «adelanto»: fracción de la velocidad del caballero que se anticipa.
func tirar(_adelanto: float, _retardo := 0.0) -> void:
	pass


## ¿Está a media acción de tiro (pedido, preparándolo o soltando)?
func tirando() -> bool:
	return false


## Anula un tiro pedido que aún no ha salido.
func cancelar_tiro() -> void:
	pass


## Metros que alcanza su vista si no se fija en la escena (alcance_vista < 0).
func _alcance_vista_defecto() -> float:
	return 12.0


# --- Sigilo (ver Vigilancia) ---------------------------------------------------------

func alcance_de_vista() -> float:
	return alcance_vista if alcance_vista >= 0.0 else _alcance_vista_defecto()


func esta_desprevenido() -> bool:
	return vigilancia != null and vigilancia.desprevenido


func alertar(motivo: StringName) -> void:
	vigilancia.alertar(motivo)


## Se alerta (por su grupo) dentro de «segundos», si para entonces sigue desprevenido y en pie.
func alertar_en(segundos: float) -> void:
	await esperar(segundos)
	if esta_desprevenido() and esta_vivo():
		vigilancia.alertar(Vigilancia.GRUPO)


## Ruido en un punto (la explosión de la bola de fuego del caballero): alerta a los desprevenidos de la zona de ese punto
## que lo oigan (radio en personajes, ver Percepcion).
static func ruido_en(arbol: SceneTree, punto: Vector3, radio: int) -> void:
	for n: Node in arbol.get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if not e.esta_desprevenido() or not e.esta_vivo() or not e.en_mi_zona(punto):
			continue
		if Percepcion.oye(((punto - e.global_position) * Vector3(1, 0, 1)).length(), radio, e.distraido):
			e.alertar(Vigilancia.RUIDO)


# --- Bucle común --------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	t_estado += delta
	match estado:
		Estado.HERIDO:
			_aplicar_empuje(delta)
			if t_estado >= _t_herido:
				volver_a_reposo(0.2)
		Estado.ATURDIDO:
			_aplicar_empuje(delta)
			_estrellas.rotate_y(delta * 4.0)
		Estado.MUERTO:
			_aplicar_empuje(delta)
		Estado.DORMIDO:
			velocity = Vector3.ZERO
		Estado.GUION:
			# Actor de un guion: va exactamente a donde le mandan, atravesando lo que haga falta.
			global_position += velocity * delta
			anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), true, _direccion_local())
			_girar_modelo(delta, 8.0)
			return
		_:
			if estado == Estado.REPOSO and esta_desprevenido():
				vigilancia.vigilar(delta)
			_comportamiento(delta)
	if not is_on_floor():
		velocity.y -= 30.0 * delta
	move_and_slide()
	var cota := _cota_caida()
	if global_position.y < cota:  # empujado al vacío o al agua: cae, se desmorona y queda bajo tierra
		if estado != Estado.MUERTO:
			vida = 0
			_morir()
		velocity = Vector3.ZERO
	if suelta_esperanza and estado != Estado.MUERTO and global_position.y > cota:
		var s := AparicionEsperanza.suelo_bajo(get_world_3d(), global_position,
				ultimo_suelo.y if ultimo_suelo.is_finite() else global_position.y)
		if s.is_finite() and _suelo_seguro(s):
			ultimo_suelo = s
	anim.actualizar(delta, Vector2(velocity.x, velocity.z).length(), is_on_floor(), _direccion_local())
	_girar_modelo(delta, 10.0)


## El cuerpo ha parado: en el suelo y sin empuje (lo mira AparicionEsperanza antes de soltar la llamita).
func ha_parado() -> bool:
	return is_on_floor() and _empuje.length() < 0.05 and velocity.length() < 0.1


## En pie y en la pelea: se le puede fijar y los demás lo tienen en cuenta. Dormido bajo tierra o actor de un guion,
## todavía no (no se fija a un esqueleto enterrado ni al que cruza a lo lejos entre los árboles).
func esta_vivo() -> bool:
	return estado != Estado.MUERTO and estado != Estado.DORMIDO and estado != Estado.GUION


## Contrato «fijable» (ver Fijador): se le puede fijar mientras está en pie y en la pelea.
func se_puede_fijar() -> bool:
	return esta_vivo()


func puede_abaratarse() -> bool:
	return not en_combate()


## ¿Está peleando o haciendo algo que se tiene que ver igual esté donde esté? (solo-lo-que-se-ve: no se duerme ni se
## abarata). Desprevenido en su puesto, dormido bajo tierra o muerto, no.
func en_combate() -> bool:
	match estado:
		Estado.MUERTO:
			return false
		Estado.DORMIDO:
			return _alzando
		Estado.GUION:  # un actor parado y lejos, no: cuando eche a andar volverá a contar
			return Vector2(velocity.x, velocity.z).length() > 0.1 or vector_al_objetivo().length() <= ReglasActivacion.DORMIR_PERSONAJE
		Estado.REPOSO:
			if Vector2(velocity.x, velocity.z).length() > 0.1:
				return true
			return not esta_desprevenido() and objetivo_vivo() and en_mi_zona(objetivo.global_position) \
					and (sigilo or vector_al_objetivo().length() <= ReglasActivacion.DORMIR_PERSONAJE)  # sin sigilo, alerta siempre
	return true


## Punto al que apunta la cámara y el marcador de fijado.
func punto_fijado() -> Vector3:
	return global_position + Vector3.UP * 0.6


# --- Contrato «golpeable» (ver Golpe) -------------------------------------------------

## Retroceso por defecto (golpe.empuje_m = −1): de 0,3 a 0,6 m según la fuerza del golpe del combo.
func recibir_golpe(golpe: Golpe) -> StringName:
	if estado == Estado.MUERTO:
		return Golpe.ESQUIVADO
	# Golpe furtivo (tarea sigilo): del caballero a un desprevenido, doble de daño. El golpe no se toca (la onda del
	# ataque en caída usa el mismo para varios): el daño se calcula aquí.
	var furtivo := esta_desprevenido() and golpe.atacante is Jugador
	vida -= golpe.dano * (Percepcion.MULT_FURTIVO if furtivo else 1)
	_actualizar_marcador()
	var desde := -direccion_hacia(golpe.origen)
	var metros := golpe.empuje_m if golpe.empuje_m >= 0.0 else 0.3 * (0.8 + 0.2 * golpe.fuerza)
	var duracion := golpe.duracion_empuje
	if furtivo and metros < EMPUJE_FURTIVO:  # el golpe furtivo le hace retroceder una posición
		metros = EMPUJE_FURTIVO
		duracion = T_EMPUJE_FURTIVO
	empujar(desde, metros, duracion)
	_t_herido = maxf(0.45, duracion)
	Efectos.destello(modelo)
	Sonidos.reproducir(&"impacto", global_position, -3.0)
	if esta_desprevenido():
		vigilancia.alertar(Vigilancia.GOLPE)  # siempre alerta a su grupo, muera o no (decisión de Álvaro)
	if furtivo:
		_sentir_golpe_furtivo(-desde)
	if vida > 0:
		Sonidos.reproducir(&"esqueleto_herido", global_position)
	if vida <= 0:
		_morir()
	elif estado != Estado.ATURDIDO:  # aturdido sigue aturdido: es el momento de castigarle
		orientar(-desde)  # se gira hacia quien le golpea
		_brillar(1.0, 0.1)
		_cambiar(Estado.HERIDO)
		anim.poner(&"recibir_dano", 0.0, 0.05)
		_al_ser_herido()
	return Golpe.HERIDO


## El golpe furtivo se nota: parada de impacto más larga, sacudida fuerte, destello cálido, halo de crítico y su sonido.
## hacia: dirección hacia quien golpea (el halo sale por ese lado del cuerpo).
func _sentir_golpe_furtivo(hacia: Vector3) -> void:
	Efectos.parada(get_tree(), PARADA_FURTIVA)
	Efectos.sacudir(get_tree(), SACUDIDA_FURTIVA)
	Efectos.destello(modelo, Color(1.0, 0.85, 0.55, 0.95))
	Efectos.halo_critico(get_parent(), global_position + Vector3.UP * 0.65 + hacia * 0.1)
	Sonidos.reproducir(&"golpe_furtivo", global_position)
	golpe_furtivo.emit()


## Daño que atraviesa el escudo (el fuego de una bola parada con el escudo): quita vida sin tambalearle.
func danar_a_traves(dano: int) -> void:
	if estado == Estado.MUERTO:
		return
	vida -= dano
	_actualizar_marcador()
	Efectos.destello(modelo)
	if vida <= 0:
		_morir()
	else:
		Sonidos.reproducir(&"esqueleto_herido", global_position)


## Defensa perfecta del caballero: retrocede y queda aturdido sin recibir daño.
func aturdir(origen: Vector3, segundos: float, empuje_m: float, duracion := 0.0) -> void:
	if estado == Estado.MUERTO:
		return
	empujar(-direccion_hacia(origen), empuje_m, duracion)
	_cambiar(Estado.ATURDIDO)
	anim.poner(&"recibir_dano", 0.0, 0.05)
	_brillar(0.15, 0.2)  # los ojos casi se apagan
	_estrellas.visible = true
	_al_ser_herido()
	await esperar(0.25)
	if estado == Estado.ATURDIDO:
		anim.ritmo_accion = 0.0  # congelado en la pose de tambaleo
	await esperar(segundos - 0.25)
	if estado == Estado.ATURDIDO:
		_estrellas.visible = false
		_brillar(1.0, 0.3)
		anim.ritmo_accion = 1.0
		_cambiar(Estado.HERIDO)  # termina el clip de daño y vuelve a la carga
		t_estado = 0.2


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	t_estado = 0.0


func volver_a_reposo(fundido: float) -> void:
	_cambiar(Estado.REPOSO)
	anim.soltar(fundido)


# --- Dormido, alzarse y guion (tutorial) -------------------------------------------------------

## Enterrado bajo su puesto: no se ve, no choca y no hace nada hasta alzarse().
func dormir() -> void:
	_cambiar(Estado.DORMIDO)
	collision_layer = 0
	modelo.visible = false
	modelo.position.y = -hondo_dormido
	_marcador.visible = false
	for m in _ojos:
		m.emission_energy_multiplier = 0.0


func esta_dormido() -> bool:
	return estado == Estado.DORMIDO


## Sale del suelo en t_alzarse s, entre polvo y ruido de huesos; al final se le encienden los ojos y empieza a pelear
## (mientras sube sigue DORMIDO: ni ataca ni se le puede golpear). Con await, espera a que esté de pie.
func alzarse() -> void:
	if estado != Estado.DORMIDO or _alzando:
		return
	var n := _alzar_n
	modelo.visible = true
	Efectos.polvo(get_parent(), global_position + Vector3.UP * 0.1)
	Sonidos.reproducir(&"huesos", global_position)
	_alzando = true
	_tween_alzar = create_tween()
	_tween_alzar.tween_property(modelo, "position:y", 0.0, t_alzarse).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await esperar(t_alzarse)
	if n != _alzar_n:
		return  # cancelar_alzarse() lo ha vuelto a hundir
	_alzando = false
	Efectos.polvo(get_parent(), global_position + Vector3.UP * 0.1)
	_brillar(1.0, 0.25)
	collision_layer = Capas.ENEMIGOS
	_marcador.visible = true
	_cambiar(Estado.REPOSO)
	alzado.emit()




## Muere sin llegar a levantarse (la zarza que le tapa arde, t5-zarzal): asoma medio cuerpo en t s y cae como
## cualquiera (sortea esperanza). Vale dormido o a medio alzarse. Con await: false si no ha muerto así (ya estaba de pie
## o un reinicio lo ha devuelto a dormir entretanto).
func morir_asomando(t := 0.6) -> bool:
	if estado != Estado.DORMIDO:
		return false
	_alzar_n += 1  # el alzarse a medias se calla
	if _tween_alzar:
		_tween_alzar.kill()
	_alzando = true  # ya no puede alzarse ni se le ve la silueta
	var n := _vida_n
	modelo.visible = true
	Efectos.polvo(get_parent(), global_position + Vector3.UP * 0.1)
	Sonidos.reproducir(&"huesos", global_position)
	_tween_alzar = create_tween()
	_tween_alzar.tween_property(modelo, "position:y", -hondo_dormido * 0.1, t).set_ease(Tween.EASE_OUT)
	await esperar(t)
	if n != _vida_n:
		return false
	_alzando = false
	vida = 0
	_actualizar_marcador()
	_marcador.visible = false
	_morir()
	return true


## ¿Está saliendo del suelo ahora mismo (entre `alzarse()` y `alzado`)?
func esta_alzandose() -> bool:
	return _alzando


## Resurrección (tarea t3-ritual-fase1): el caído, ya bajo tierra o aún cayendo, se alza de sus huesos en «donde», con
## la vida llena. Pasa por DORMIDO (no ataca ni se le puede golpear mientras sube) y termina como `alzarse()`. Se puede
## cortar a medias con `cancelar_alzarse()`. Con await, espera a que esté de pie (o a que lo corten).
func alzarse_de_huesos(donde: Vector3) -> void:
	_vida_n += 1  # la corrutina de _morir() que siga esperando ya no hace nada
	_alzar_n += 1
	set_physics_process(true)
	global_position = donde
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	vida = vida_maxima
	_actualizar_marcador()
	_estrellas.visible = false
	anim.ritmo_accion = 1.0
	anim.soltar(0.01)
	dormir()
	await alzarse()


## Corta el alzarse a medias: el esqueleto vuelve a hundirse (0,3 s) y queda DORMIDO bajo tierra, listo para
## `alzarse_de_huesos()` otra vez. Sin efecto si no se estaba alzando.
func cancelar_alzarse() -> void:
	if not _alzando:
		return
	_alzando = false
	_alzar_n += 1
	if _tween_alzar:
		_tween_alzar.kill()
	var n := _alzar_n
	var t := create_tween()
	t.tween_property(modelo, "position:y", -hondo_dormido, 0.3).set_ease(Tween.EASE_IN)
	await t.finished
	if n == _alzar_n and estado == Estado.DORMIDO:
		modelo.visible = false


## Actor de un guion: sin IA y sin que nadie choque con él; se mueve con la velocity que le pongan (ver Estado.GUION).
## atravesar: tampoco choca él con nada (el del presagio cruza entre los árboles). Si no, conserva su máscara para
## volver a la pelea (desguionizar) o caer muerto sobre el suelo (los esqueletos de la cinemática de las ruinas).
func guionizar(atravesar := true) -> void:
	_cambiar(Estado.GUION)
	collision_layer = 0
	if atravesar:
		collision_mask = 0
	_marcador.visible = false
	velocity = Vector3.ZERO


## Fin del guion: vuelve a pelear desde donde esté.
func desguionizar() -> void:
	if estado != Estado.GUION:
		return
	collision_layer = Capas.ENEMIGOS
	_marcador.visible = true
	velocity = Vector3.ZERO
	anim.ritmo_accion = 1.0
	volver_a_reposo(0.2)


## Traspié de guion (lo que hace el parry del protagonista: Jugador._parry): el clip de recibir daño entero y
## «empuje_m» hacia atrás en «segundos», sin estrellas (las estrellas son de la defensa perfecta).
func guion_traspie(empuje_m: float, segundos: float) -> void:
	anim.ritmo_accion = 1.0
	anim.poner(&"recibir_dano", 0.0, 0.04)
	_brillar(0.15, 0.2)
	var t := create_tween()
	t.tween_property(self, "global_position", global_position - frente_visual() * empuje_m, segundos) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## El caballero ha muerto y reaparece (tutorial F5): si sigue en pie, vuelve a su puesto con la vida llena y en reposo,
## como al empezar. Muerto, dormido bajo tierra o actor de un guion, no hace nada.
func reiniciar() -> void:
	if not esta_vivo():
		return
	global_position = _casa
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	vida = vida_maxima
	_actualizar_marcador()
	_estrellas.visible = false
	anim.ritmo_accion = 1.0
	volver_a_reposo(0.01)
	if sigilo:  # como al empezar: desprevenido y mirando hacia donde miraba
		_volver_a_mirada_inicial()
		vigilancia.calmar(true)


## La vida entera sin moverse de donde está (los del muro de escudos, cuando el caballero se va).
func curar_del_todo() -> void:
	if estado == Estado.MUERTO:
		return
	vida = vida_maxima
	_actualizar_marcador()


## Su puesto (a donde vuelve al reiniciarse o al dejar de perseguir) pasa a ser «p».
func cambiar_puesto(p: Vector3) -> void:
	_casa = p


## Muere en el acto (un guion lo decide): se desmorona como siempre.
func morir_ya() -> void:
	if estado == Estado.MUERTO:
		return
	vida = 0
	_actualizar_marcador()
	anim.ritmo_accion = 1.0
	_morir(false)


## «sortea»: false en las muertes de guion (no participan en el sorteo de esperanza).
func _morir(sortea := true) -> void:
	_cambiar(Estado.MUERTO)
	collision_layer = 0  # ya no estorba ni recibe golpes
	Sonidos.reproducir(&"esqueleto_muere", global_position)
	_estrellas.visible = false
	anim.poner(&"caer_bocabajo", 0.0, 0.05)
	_marcador.visible = false
	_brillar(0.0, 0.6)
	murio.emit()
	# El sorteo es síncrono (con varias muertes a la vez, cada una ve el contador de la anterior); solo la aparición espera.
	if sortea and suelta_esperanza and EstadoJuego.sortear_esperanza(prob_esperanza, jefe):
		AparicionEsperanza.iniciar(self, cantidad_esperanza_jefe if jefe else cantidad_esperanza)
	var n := _vida_n
	await esperar(1.7)
	if n != _vida_n:
		return  # revivido entretanto (memorial)
	anim.ritmo_accion = 0.0
	await esperar(t_rearmarse - 1.7)
	if n != _vida_n:
		return
	# Se hunde en el suelo y vuelve a levantarse en su puesto (o, si no se rearma, se queda bajo tierra).
	var t := create_tween()
	t.tween_property(modelo, "position:y", -1.0, 0.6).set_ease(Tween.EASE_IN)
	await t.finished
	if n != _vida_n:
		return
	if not rearmarse:
		modelo.visible = false
		set_physics_process(false)
		return
	global_position = _casa
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	anim.soltar(0.01)
	vida = vida_maxima
	_actualizar_marcador()
	t = create_tween()
	t.tween_property(modelo, "position:y", 0.0, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await t.finished
	if n != _vida_n:
		return
	collision_layer = Capas.ENEMIGOS
	_marcador.visible = true
	_cambiar(Estado.REPOSO)
	# Sigilo: vuelve alerta si su zona sigue en pelea; si no, desprevenido y mirando hacia donde miraba.
	if sigilo and not vigilancia.zona_alerta():
		_volver_a_mirada_inicial()
		if esta_desprevenido():
			brillar(Vigilancia.BRILLO_DESPREVENIDO, 0.2)
		else:
			vigilancia.calmar()
	else:
		_brillar(1.0, 0.2)


func _volver_a_mirada_inicial() -> void:
	mirada = vigilancia.mirada_inicial()
	modelo.rotation.y = mirada


## Brillo actual de los ojos respecto al normal (1 = normal; −1 si el modelo no tiene ojos). Lo lee el piloto.
func brillo_ojos() -> float:
	return _ojos[0].emission_energy_multiplier / _brillo_base if not _ojos.is_empty() and _brillo_base > 0.0 else -1.0


## Los ojos al «factor» del brillo normal en «duracion» s (público para Vigilancia).
func brillar(factor: float, duracion: float) -> void:
	_brillar(factor, duracion)


## De golpe, en «donde» y con la vida llena, en pie y en reposo; la corrutina de `_morir()` que quedara a medias se calla.
func _poner_en_pie(donde: Vector3) -> void:
	_vida_n += 1
	set_physics_process(true)
	modelo.visible = true
	modelo.position.y = 0.0
	global_position = donde
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	vida = vida_maxima
	_actualizar_marcador()
	_marcador.visible = true
	_estrellas.visible = false
	collision_layer = Capas.ENEMIGOS
	anim.ritmo_accion = 1.0
	volver_a_reposo(0.01)


## Vuelve a la vida en «donde» desde cualquier estado (muerto, dormido, alzándose o actor de un guion): corta lo que
## hiciera y queda en reposo con la vida llena. Para quien lo reinicia todo por su cuenta (la cámara del jefe).
func restablecer(donde: Vector3) -> void:
	_alzar_n += 1
	_alzando = false
	if _tween_alzar:
		_tween_alzar.kill()
	_poner_en_pie(donde)
	_brillar(1.0, 0.01)
	_al_revivir()


## Reinicio del mundo (tarea muerte-souls), para los que empiezan dormidos bajo tierra: vuelve a su puesto, con la vida
## llena, y a dormir, esté como esté (vivo, muerto, alzándose o actor de un guion).
func volver_a_dormir() -> void:
	_vida_n += 1  # la corrutina de _morir() que siga esperando ya no hace nada
	_alzar_n += 1
	_alzando = false
	if _tween_alzar:
		_tween_alzar.kill()
	set_physics_process(true)
	global_position = _casa
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	reset_physics_interpolation()
	vida = vida_maxima
	_actualizar_marcador()
	_estrellas.visible = false
	anim.ritmo_accion = 1.0
	anim.soltar(0.01)
	dormir()
	_al_revivir()


## Memorial (descansar, o morir el caballero en la demo): vuelve a su puesto con la vida llena y en reposo, esté vivo o
## muerto (también a medio desmoronarse o ya bajo tierra). Dormido o actor de un guion, no se toca.
func revivir() -> void:
	if estado == Estado.DORMIDO or estado == Estado.GUION:
		return
	if estado != Estado.MUERTO:
		reiniciar()
		return
	_poner_en_pie(_casa)
	if sigilo:  # como al empezar: desprevenido y mirando hacia donde miraba
		_volver_a_mirada_inicial()
		if esta_desprevenido():
			brillar(Vigilancia.BRILLO_DESPREVENIDO, 0.01)
		else:
			vigilancia.calmar(true)
	else:
		_brillar(1.0, 0.01)
	_al_revivir()


## Para sobrescribir: lo que la subclase tenga que olvidar al volver de la muerte (ataques a medias...).
func _al_revivir() -> void:
	pass


func vector_al_objetivo() -> Vector3:
	if not objetivo:
		return Vector3(0, 0, 1e6)
	return (objetivo.global_position - global_position) * Vector3(1, 0, 1)


# Por debajo de esta altura se ha caído (vacío, agua): la del nivel, como el caballero (Jugador._cota_rescate).
func _cota_caida() -> float:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	return nivel.call(&"cota_rescate_en", global_position) if nivel and nivel.has_method(&"cota_rescate_en") else -6.0


# El nivel veta sitios (el borde del agua o de un foso): no valen como «último suelo» donde dejar la llamita.
func _suelo_seguro(p: Vector3) -> bool:
	var nivel := get_tree().get_first_node_in_group(&"nivel")
	return not nivel or not nivel.has_method(&"suelo_seguro") or nivel.call(&"suelo_seguro", p)


## ¿Está el punto en la zona de este enemigo? Los pasillos no son de nadie: ahí no se le puede seguir.
func en_mi_zona(p: Vector3) -> bool:
	return zona == &"" or zona_en(p) == zona


func objetivo_vivo() -> bool:
	return objetivo != null and objetivo.esta_vivo()


func _actualizar_marcador() -> void:
	_marcador.text = "◆".repeat(maxi(vida, 0)) + "◇".repeat(maxi(vida_maxima - vida, 0))


func _preparar_ojos() -> void:
	for n: Node in modelo.find_children("pupila*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var mat := mi.get_active_material(0)
		if mat is StandardMaterial3D:
			var copia: StandardMaterial3D = mat.duplicate()  # propia: cada esqueleto brilla por su cuenta
			mi.material_override = copia
			_ojos.append(copia)
			_brillo_base = copia.emission_energy_multiplier


## Los ojos se encienden para avisar de un ataque (con el glow del entorno parecen brasas frías).
func _brillar(factor: float, duracion: float) -> void:
	for m in _ojos:
		var t := create_tween()
		t.tween_property(m, "emission_energy_multiplier", _brillo_base * factor, duracion)
