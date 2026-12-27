class_name Esqueleto
extends Enemigo
## Esqueleto de espada con algo de estrategia:
##   PERSEGUIR  lejos: corre hacia el caballero con el escudo bajado.
##   ACECHO     cerca: escudo alzado, le rodea a ~1,6 m y espera una brecha. Para de frente los golpes
##              (el combo del caballero rebota) y gira despacio, así que rodar a su espalda funciona.
##   ATAQUE     cuando hay brecha: acaba de parar un golpe (contraataque), el caballero se recupera de un
##              ataque o de una voltereta, le da la espalda, o se le acaba la paciencia (y entonces toca parry).
## Solo ataca un esqueleto a la vez (salvo los grupos con «plazas_ataque»: el ejército). No salta: se para en los bordes en vez de caerse. No sale de su zona
## (ver Nivel): si el caballero se mete en un pasillo, vuelve a su puesto.
## Recibe golpes con el contrato «golpeable» (ver Golpe); su escudo para lo que le llega de frente.
## Sin escudo (con_escudo = false, escena esqueleto_sin_escudo.tscn) no se cubre nunca: rodea igual, pero
## cualquier golpe le entra; a cambio es más impaciente (paciencia corta) y gira más rápido.
## PARRY AL ATACAR (tarea mejora-esqueletos; con escudo y parry_al_atacar): mientras prepara el tajo (hasta su
## fotograma de impacto) un espadazo del caballero que le llegue de frente no le hiere: lo desvía, el caballero queda
## aturdido T_ATURDIDO_PARRY s (Jugador.aturdir) y el esqueleto, tras un gesto breve (T_GESTO_PARRY), repite el tajo a
## ritmo normal. Al abrirse esa ventana brilla el canto del escudo (sin sonido: el «tin» se quitó en la tarea
## parry-esqueleto, porque marcaba el momento exacto de su ataque). Por la espalda le entra todo; la
## estocada en carrera le rompe la guardia y el ataque en caída (imbloqueable) le hiere.

## Ataque: clip, preparación, impacto, duración (fotogramas). Mismo tajo que el golpe 2 del caballero.
const ATAQUE := [&"atacar_2_tajo_izq_der", 5, 9, 18]
## Segundos que queda aturdido cuando una estocada en carrera le rompe la guardia.
const T_GUARDIA_ROTA := 1.0
## Segundos que queda aturdido el caballero cuando le hace parry al empezar a atacar (tarea mejora-esqueletos).
const T_ATURDIDO_PARRY := 1.0
## Segundos del gesto de parry (clip «bloquear» a RITMO_GESTO_PARRY) antes de repetir el tajo a ritmo normal.
const T_GESTO_PARRY := 0.25
const RITMO_GESTO_PARRY := 2.0
## Color del brillo del canto del escudo al abrirse la ventana de parry (frío: se distingue de los ojos y del fuego).
const COLOR_AVISO_PARRY := Color(0.8, 0.92, 1.0, 0.85)

## El esqueleto que está atacando ahora. Es estático (compartido por todos), así que sobrevive a reiniciar la
## escena: al salir del árbol cada esqueleto lo suelta si era suyo (_exit_tree), para no apuntar a uno borrado.
static var _turno: Esqueleto = null

enum Tactica { NINGUNA, FLANQUEAR, ACORRALAR }
const T_FLANCO_MAX := 5.0  ## s buscando su flanco sin llegar: lo da por imposible y acecha como cualquiera
const SALIDA_FLANCO := 1.0  ## m del punto de flanco a los que deja de darse por llegado

signal ataque_empezado ## empieza a preparar un tajo (la lección de bloqueo del tutorial lo espera)
signal golpe_resuelto(resultado: StringName)  ## su tajo alcanzó al caballero: herido, bloqueado o parry (ver Golpe)
signal parry_hecho  ## ha desviado un espadazo al empezar a atacar y el caballero queda aturdido
signal quemado  ## una bola del bastón le ha quitado vida (a través del escudo o no)

@export var ataca := true  ## false = muñeco pasivo que solo recibe golpes
@export var con_escudo := true  ## false: no se cubre ni para golpes (esqueleto sin escudo)
## Con escudo: hace parry a los golpes de frente mientras prepara su tajo (ver arriba). Sin escudo no tiene efecto.
@export var parry_al_atacar := true
@export var vista := 7.0  ## m a los que empieza a perseguir
var vigia: Vigia  ## componente que corre a un cuerno en vez de pelear (lo pone él mismo)
@export var correa := 10.0  ## m máximos que se aleja de su puesto
@export var vel_persecucion := 2.3  ## el caballero corre a 3,8: se le puede dejar atrás
@export var vel_regreso := 1.0  ## m/s al volver a su puesto cuando no persigue (los escoltas del mago, más deprisa)
@export var dist_acecho := 1.4  ## m a los que rodea al caballero con el escudo alzado
@export var vel_acecho := 0.8
@export var alcance_ataque := 1.9  ## m desde los que se lanza (se acerca mientras prepara el tajo)
@export var cadencia := 1.0  ## s mínimos entre el inicio de un ataque y el siguiente
@export var ritmo_aviso := 0.5  ## velocidad de la preparación del tajo (más bajo = aviso más largo)
@export var paciencia := Vector2(1.8, 3.2)  ## s (mín, máx) que espera una brecha antes de atacar igualmente
@export var giro_guardia := 1.2  ## rad/s con el escudo alzado (≈ 70°/s): rodeándole se le puede ganar la espalda
@export var giro_ataque := 3.0  ## rad/s mientras prepara el tajo; tras descargarlo ya no gira (se compromete)
@export var t_recuperacion := 0.5  ## s tras atacar sin escudo, quieto y sin girar: la ventana para castigarle
@export var angulo_escudo := 75.0  ## grados a cada lado del frente que cubre su escudo
@export var desnivel_max := 0.8  ## m de diferencia de altura a partir de los que no le persigue (en una ladera larga, más)
@export var recupera_vida := false  ## true: al volver a su puesto (el caballero se fue) recupera la vida entera
@export var avisa_con_sonido := false  ## true: al empezar a preparar el tajo suena «aviso_ataque»
@export var brillo_aviso := 4.0  ## cuánto se encienden los ojos al preparar el tajo (× el brillo normal)
@export_group("Flanqueo y grupo")
@export var tactica := Tactica.NINGUNA  ## FLANQUEAR: antes de acechar busca un punto a un lado del caballero (TacticaFlanqueo)
@export var frontal: Esqueleto  ## el compañero que entretiene de frente: el flanco se mide desde el eje caballero → frontal
@export var lado := 1.0  ## +1 / -1: a qué lado del eje flanquea (+1 = este si el frontal está al norte)
@export var dist_flanqueo := 2.2  ## m del caballero a los que espera en su flanco
@export var angulo_flanqueo := 90.0  ## grados que separan su flanco del eje caballero → frontal
@export var vel_acorralar := 0.8  ## m/s: ACORRALAR avanza hacia el caballero despacio, como un cerco que se cierra (la del acecho)
@export var radio_cerco := 3.0  ## m del centro de su zona (ancla de la correa) a los que ACORRALAR deja de avanzar por su cuenta
@export var radio_llegada := 0.4  ## m del punto de flanco a los que se da por llegado
@export var grupo_ataque: StringName = &""  ## los del mismo grupo respetan «cadencia_grupo» entre ataques (vacío: ninguno)
@export var cadencia_grupo := 0.9  ## s mínimos entre el inicio de dos ataques de miembros distintos del grupo
## Tajos a la vez dentro de su grupo (1: el turno único de siempre). El segundo, solo desde otro lado del caballero.
@export var plazas_ataque := 1
@export var separacion_ataque := 90.0  ## grados, vistos desde el caballero, entre dos que atacan a la vez

## Centro de la correa: a más de «correa» m de aquí no persigue. Si nadie lo pone antes de entrar en el árbol, es su
## puesto. (El esqueleto del claro del tutorial se alza a un lado del claro, pero su correa rodea el claro entero.)
var ancla_correa := Vector3.INF
## Finito: va en formación (MuroEscudos): escudo alzado mirando al sur, a ese punto, y solo ataca lo que tenga a su alcance.
var puesto_formacion := Vector3.INF

var _t_desde_ataque := 99.0
var _ha_golpeado := false
var _t_paciencia := 2.5
var _sentido := 1.0  ## hacia dónde rodea (+1 / -1)
var _t_sentido := 0.0
var _contraataque := 0.0  ## > 0: acaba de parar un golpe y lo devolverá en cuanto pueda
var _t_sin_guardia := 0.0  ## > 0: recuperándose de un ataque, con el escudo bajado
var _gesto_parry := false  ## en ATAQUE: haciendo el gesto de parry (después repite el tajo)
var _canto_escudo: Array[MeshInstance3D] = []  ## mallas que brillan al abrirse la ventana de parry
var _en_flanco := false  ## FLANQUEAR: ha llegado a su punto de flanco y acecha desde ahí
var _t_flanco := 0.0  ## s buscando su flanco
var _flanco_cedido := false  ## no llegó a tiempo: acecha como cualquiera hasta volver a su puesto
## En formación (tarea t5-ejercito): quien le manda (Ejercito) dice a qué velocidad va y hacia dónde mira; no decide ni
## ataca, pero sigue siendo sólido y se le puede golpear.
var en_formacion := false
var paso_formacion := Vector3.ZERO
var mirada_formacion := Vector3.ZERO
## Patrulla en una franja sin salir de ella (tarea zona-troncos); null en los demás.
var carril: PatrullaCarril
## Finito: rodea al caballero yendo a este punto (lo pone Ejercito cada fotograma, ver TacticaCerco).
var punto_cerco := Vector3.INF
var vel_cerco := 2.5


func _clips_accion() -> Array[StringName]:
	return [&"atacar_2_tajo_izq_der", &"atacar_5_golpe_final", &"bloquear", &"recibir_dano", &"caer_bocabajo",
			&"jugar_tabas", &"jugar_tabas_lanzar", &"jugar_tabas_protestar", &"tocar_cuerno",
			&"empujar", &"golpear_escudo", &"golpear_suelo"]


func _usa_guardia() -> bool:
	return true


## Sin alcance_vista en la escena, ve hasta donde empieza a perseguir.
func _alcance_vista_defecto() -> float:
	return vista


func _ready() -> void:
	super()
	if ancla_correa == Vector3.INF:
		ancla_correa = _casa
	_t_paciencia = randf_range(paciencia.x, paciencia.y)
	_sentido = 1.0 if randf() < 0.5 else -1.0
	if con_escudo:
		for n: Node in modelo.find_children("escudo_borde*", "MeshInstance3D", true, false):
			_canto_escudo.append(n as MeshInstance3D)


func _exit_tree() -> void:
	if _turno == self:
		_turno = null


## Además de volver a su puesto, olvida el ataque a medias: sin turno, sin contraataque pendiente y con la guardia lista.
func reiniciar() -> void:
	if not esta_vivo():
		return
	super()
	_olvidar_ataque()


func _al_revivir() -> void:
	_olvidar_ataque()


func _olvidar_ataque() -> void:
	_contraataque = 0.0
	_t_sin_guardia = 0.0
	_ha_golpeado = false
	_gesto_parry = false
	_olvidar_flanco()
	if carril:
		carril.peleando = false
	if _turno == self:
		_turno = null


func _olvidar_flanco() -> void:
	_en_flanco = false
	_t_flanco = 0.0
	_flanco_cedido = false


func _physics_process(delta: float) -> void:
	_t_desde_ataque += delta
	_contraataque -= delta
	_t_sin_guardia -= delta
	super(delta)
	if estado != Estado.ATAQUE:
		_gesto_parry = false  # un golpe por la espalda, una muerte... cortan el parry a medias
	if estado == Estado.HERIDO or estado == Estado.ATURDIDO or estado == Estado.MUERTO:
		anim.guardia_obj = 0.0
		if _turno == self:
			_turno = null


func _comportamiento(delta: float) -> void:
	if vigia and vigia.manda() and estado in [Estado.REPOSO, Estado.PERSEGUIR, Estado.ACECHO]:
		vigia.avanzar(delta)
		return
	if en_formacion and estado != Estado.ATAQUE:
		_en_formacion(delta)
		return
	match estado:
		Estado.REPOSO, Estado.PERSEGUIR, Estado.ACECHO:
			if carril:
				_en_carril(delta)
			else:
				_moverse(delta)
		Estado.ATAQUE: _atacando(delta)
		Estado.BLOQUEO: _bloqueando(delta)


func _en_formacion(delta: float) -> void:
	estado = Estado.REPOSO
	anim.guardia_obj = 0.0
	girar_hacia(mirada_formacion, 8.0, delta)
	velocity.x = paso_formacion.x + _empuje.x
	velocity.z = paso_formacion.z + _empuje.z
	_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)


func _moverse(delta: float) -> void:
	if puesto_formacion.is_finite():
		_en_puesto_del_muro(delta)
		return
	var obj := vector_al_objetivo()
	var dist := obj.length()
	var a_casa := _casa - global_position
	a_casa.y = 0.0
	var mismo_nivel := objetivo != null and absf(objetivo.global_position.y - global_position.y) < desnivel_max
	var lejos_de_casa := ((objetivo.global_position - ancla_correa) * Vector3(1, 0, 1)).length() > correa \
			if objetivo else true
	var en_zona := objetivo_vivo() and en_mi_zona(objetivo.global_position)
	# Desprevenido (tarea sigilo) no persigue: primero tiene que verle u oírle (ver Vigilancia).
	var persigue := en_zona and mismo_nivel and dist < vista and not lejos_de_casa and not esta_desprevenido()

	var deseada := Vector3.ZERO
	if _t_sin_guardia > 0.0:
		# Recuperándose de su ataque: comprometido, ni se mueve ni gira ni alza el escudo.
		estado = Estado.ACECHO
		anim.guardia_obj = 0.0
	elif not persigue:
		estado = Estado.REPOSO
		anim.guardia_obj = 0.0
		_olvidar_flanco()
		if a_casa.length() > 0.3:
			deseada = a_casa.normalized() * vel_regreso  # vuelve andando a su puesto
			girar_hacia(deseada, 8.0, delta)
		else:
			if recupera_vida and vida < vida_maxima:
				vida = vida_maxima  # de vuelta en su puesto: la pelea empieza de cero
				_actualizar_marcador()
			if not en_zona:
				vigilancia.calmar()  # en su puesto y sin el caballero en su zona: vuelve a vigilar
	elif punto_cerco.is_finite():
		deseada = _ir_al_cerco(obj, delta)
	elif _flanqueando():
		deseada = _moverse_a_flanco(obj, delta)
	elif dist > dist_acecho + 0.9:
		estado = Estado.PERSEGUIR
		anim.guardia_obj = 0.0
		girar_hacia(obj, 8.0, delta)
		deseada = obj.normalized() * vel_persecucion
		if tactica == Tactica.ACORRALAR:
			deseada = _avance_cerco(obj)
	else:
		if estado != Estado.ACECHO:
			_t_paciencia = randf_range(paciencia.x, paciencia.y)
		estado = Estado.ACECHO
		anim.guardia_obj = 1.0 if con_escudo else 0.0
		_girar_despacio(obj, delta)
		# Rodea al caballero (tangente) corrigiendo la distancia (radial); cambia de sentido de vez en cuando.
		_t_sentido -= delta
		if _t_sentido <= 0.0:
			_t_sentido = randf_range(1.2, 2.8)
			_sentido = -_sentido if randf() < 0.6 else _sentido
		var tangente := Vector3(-obj.z, 0.0, obj.x).normalized() * _sentido
		var radial := obj.normalized() * clampf((dist - dist_acecho) * 2.0, -1.0, 1.0)
		deseada = (tangente * 0.8 + radial).limit_length(1.0) * vel_acecho
		_t_paciencia -= delta

	deseada += _separacion()
	if deseada.length() > 0.05 and not _hay_suelo_delante(deseada.normalized()):
		deseada = Vector3.ZERO  # borde: mejor quedarse quieto que caer
		_sentido = -_sentido
	desplazar(deseada, delta)

	if estado == Estado.ACECHO and _puede_atacar(obj) and _hay_brecha():
		_empezar_ataque()


## En su franja (PatrullaCarril): en la fila, andando con ella; con el caballero cerca, en ACECHO le encara, se le
## acerca cuanto la franja le deja y ataca si le alcanza y hay brecha.
func _en_carril(delta: float) -> void:
	var obj := vector_al_objetivo()
	carril.peleando = carril.fila.alerta
	var deseada := Vector3.ZERO
	if _t_sin_guardia > 0.0:
		estado = Estado.ACECHO
		anim.guardia_obj = 0.0
	elif carril.peleando:
		estado = Estado.ACECHO
		anim.guardia_obj = 1.0 if con_escudo else 0.0
		_girar_despacio(obj, delta)
		# A «dist_acecho» del caballero; si eso cae fuera de la franja, lo más cerca que se pueda.
		var meta := objetivo.global_position - obj.normalized() * dist_acecho
		meta.x = clampf(meta.x, carril.x_min, carril.x_max)
		meta.z = clampf(meta.z, carril.z - carril.semiancho, carril.z + carril.semiancho)
		deseada = ((meta - global_position) * Vector3(2, 0, 2)).limit_length(carril.vel_pelea)
		deseada = carril.recortar_velocidad(self, deseada + _separacion())
		_t_paciencia -= delta
	else:
		estado = Estado.REPOSO
		anim.guardia_obj = 0.0
		var sitio := carril.sitio()
		var falta := Vector3(sitio.x - global_position.x, 0.0, carril.z - global_position.z)
		deseada = (falta * 4.0).limit_length(carril.vel_reunion)
		if falta.length() > 0.5:
			girar_hacia(falta, 8.0, delta)
		elif sitio.y != 0.0:
			girar_hacia(Vector3(sitio.y, 0.0, 0.0), 8.0, delta)
	desplazar(deseada, delta)
	if carril.peleando and _puede_atacar(obj) and _hay_brecha():
		_empezar_ataque()


## A cuánto tiene al caballero, si puede verle (en su zona y a su altura); INF si no. Lo mira quien lleva su fila.
func distancia_vista() -> float:
	if not esta_vivo() or not objetivo_vivo() or not en_mi_zona(objetivo.global_position) or esta_desprevenido() \
			or absf(objetivo.global_position.y - global_position.y) >= desnivel_max:
		return INF
	return vector_al_objetivo().length()


## Acelera hacia la velocidad horizontal «deseada», sumando el empuje de los golpes.
func desplazar(deseada: Vector3, delta: float) -> void:
	var v := Vector3(velocity.x, 0, velocity.z).move_toward(deseada, 12.0 * delta)
	v += _empuje
	_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)
	velocity.x = v.x
	velocity.z = v.z


## En formación: en ACECHO (así cubre el escudo) va a su puesto sin dejar de mirar al sur; con el caballero a su alcance
## le encara y, si le toca el turno y hay brecha, ataca.
func _en_puesto_del_muro(delta: float) -> void:
	var obj := vector_al_objetivo()
	var cerca := objetivo_vivo() and obj.length() < alcance_ataque
	estado = Estado.ACECHO
	var deseada := Vector3.ZERO
	if _t_sin_guardia > 0.0:
		anim.guardia_obj = 0.0
	else:
		anim.guardia_obj = 1.0
		_girar_despacio(obj if cerca else Vector3.BACK, delta)  # BACK = +Z, el sur
		if cerca:
			_t_paciencia -= delta
		deseada = ((puesto_formacion - global_position) * Vector3(4, 0, 4)).limit_length(1.2)
	var v := Vector3(velocity.x, 0, velocity.z).move_toward(deseada, 12.0 * delta) + _empuje
	_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)
	velocity.x = v.x
	velocity.z = v.z
	if cerca and _puede_atacar(obj) and _hay_brecha():
		_empezar_ataque()


## ACORRALAR: avanza hacia el caballero a vel_acorralar, pero no se mete a menos de radio_cerco del centro de su zona:
## el cerco se estrecha hasta ahí y se queda (con el caballero en el centro, el hueco entre ellos sigue siendo suyo).
func _avance_cerco(obj: Vector3) -> Vector3:
	var al_centro := (ancla_correa - global_position) * Vector3(1, 0, 1)
	if al_centro.length() <= radio_cerco and obj.dot(al_centro) > 0.0:
		return Vector3.ZERO
	return obj.normalized() * vel_acorralar


## Hacia su sitio en el cerco: lejos, corre sin escudo; llegado, acecha encarando al caballero.
func _ir_al_cerco(obj: Vector3, delta: float) -> Vector3:
	var al := (punto_cerco - global_position) * Vector3(1, 0, 1)
	if al.length() > 0.5:
		estado = Estado.PERSEGUIR
		anim.guardia_obj = 0.0
		girar_hacia(al, 8.0, delta)
		return al.normalized() * vel_cerco
	if estado != Estado.ACECHO:
		_t_paciencia = randf_range(paciencia.x, paciencia.y)
	estado = Estado.ACECHO
	anim.guardia_obj = 1.0 if con_escudo else 0.0
	_girar_despacio(obj, delta)
	_t_paciencia -= delta
	return (al * 3.0).limit_length(vel_acecho)


## FLANQUEAR activo: hay un compañero frontal con vida (en pie o bajo guion) y no se ha rendido de buscar su flanco.
func _flanqueando() -> bool:
	return tactica == Tactica.FLANQUEAR and not _flanco_cedido and is_instance_valid(frontal) \
			and frontal.estado != Estado.MUERTO and frontal.estado != Estado.DORMIDO


## Su movimiento mientras flanquea: va a su punto de flanco (que se recalcula cada fotograma con el caballero y el
## frontal) a velocidad de persecución y, llegado, acecha desde allí con el escudo alzado. Devuelve la velocidad deseada.
func _moverse_a_flanco(obj: Vector3, delta: float) -> Vector3:
	var j := objetivo.global_position
	var f := frontal.global_position
	var p := TacticaFlanqueo.punto_de_flanco(Vector2(j.x, j.z), Vector2(f.x, f.z), lado, dist_flanqueo, angulo_flanqueo)
	var al_punto := Vector3(p.x - global_position.x, 0.0, p.y - global_position.z)
	if al_punto.length() <= radio_llegada:
		_en_flanco = true
	elif al_punto.length() > SALIDA_FLANCO:
		_en_flanco = false
	if not _en_flanco:
		_t_flanco += delta
		if _t_flanco > T_FLANCO_MAX:
			_flanco_cedido = true  # un pilar, la estatua... en el camino: acecha como cualquiera
		estado = Estado.PERSEGUIR
		anim.guardia_obj = 0.0
		girar_hacia(al_punto, 8.0, delta)
		return al_punto.normalized() * vel_persecucion
	if estado != Estado.ACECHO:
		_t_paciencia = randf_range(paciencia.x, paciencia.y)
	estado = Estado.ACECHO
	anim.guardia_obj = 1.0 if con_escudo else 0.0
	_girar_despacio(obj, delta)
	_t_paciencia -= delta
	return al_punto.limit_length(1.0) * vel_acecho


func _puede_atacar(obj: Vector3) -> bool:
	if _turno and (not is_instance_valid(_turno) or _turno.estado != Estado.ATAQUE):
		_turno = null
	var alcance := alcance_ataque
	if _flanqueando() and _en_flanco:
		alcance = dist_flanqueo + 0.2  # desde su flanco: el tajo se acerca mientras se prepara
	var libre := _turno == null or (plazas_ataque > 1 and _turno.grupo_ataque == grupo_ataque)
	return ataca and libre and _t_desde_ataque >= cadencia and obj.length() < alcance \
			and obj.normalized().dot(frente_visual()) > 0.7 and _grupo_permite() and _hay_plaza()


## Con varias plazas: cuántos del grupo están ya atacando y desde dónde.
func _hay_plaza() -> bool:
	if plazas_ataque <= 1:
		return true
	var j := Vector2(objetivo.global_position.x, objetivo.global_position.z)
	var atacando: Array[float] = []
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Esqueleto
		if e and e != self and e.grupo_ataque == grupo_ataque and e.estado == Estado.ATAQUE:
			atacando.append(TacticaCerco.angulo(j, Vector2(e.global_position.x, e.global_position.z), 0.0))
	return TacticaCerco.puede_sumarse(atacando, TacticaCerco.angulo(j, Vector2(global_position.x, global_position.z), 0.0),
			plazas_ataque, deg_to_rad(separacion_ataque))


## Cadencia de grupo: ningún compañero vivo del mismo grupo ha empezado un ataque hace menos de «cadencia_grupo» s.
func _grupo_permite() -> bool:
	if grupo_ataque == &"":
		return true
	var desde: Array[float] = []
	for n: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var e := n as Esqueleto
		if e and e != self and e.grupo_ataque == grupo_ataque and e.esta_vivo():
			desde.append(e._t_desde_ataque)
	return TacticaFlanqueo.grupo_permite(desde, cadencia_grupo)


## ¿Está el caballero expuesto?
func _hay_brecha() -> bool:
	if _contraataque > 0.0 or _t_paciencia <= 0.0 or objetivo.en_recuperacion():
		return true
	var hacia_mi := (global_position - objetivo.global_position) * Vector3(1, 0, 1)
	return hacia_mi.normalized().dot(objetivo.frente_visual()) < -0.2  # nos da la espalda


## Con el escudo alzado gira a velocidad constante y lenta: si el caballero rueda a su espalda, tarda en encararle.
func _girar_despacio(dir: Vector3, delta: float) -> void:
	if dir.length() > 0.01:
		mirada = rotate_toward(mirada, atan2(dir.x, dir.z), giro_guardia * delta)


## Los esqueletos se apartan un poco entre sí para no amontonarse.
func _separacion() -> Vector3:
	var s := Vector3.ZERO
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		if e == self or not (e as Enemigo).esta_vivo():
			continue
		var d := global_position - (e as Node3D).global_position
		d.y = 0.0
		if d.length() < 0.9 and d.length() > 0.001:
			s += d.normalized() * (0.9 - d.length()) * 3.0
	return s


func _hay_suelo_delante(dir: Vector3) -> bool:
	if not en_mi_zona(global_position + dir * 0.45):
		return false  # la boca de un pasillo cuenta como borde: no sale de su zona
	var desde := global_position + dir * 0.45 + Vector3.UP * 0.3
	var q := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 0.9, Capas.ESCENARIO)
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _empezar_ataque() -> void:
	_cambiar(Estado.ATAQUE)
	_turno = self
	_t_desde_ataque = 0.0
	_t_paciencia = randf_range(paciencia.x, paciencia.y)
	_contraataque = 0.0
	_ha_golpeado = false
	_gesto_parry = false
	anim.guardia_obj = 0.0
	anim.poner(ATAQUE[0], 0.0, 0.08)
	anim.ritmo_accion = ritmo_aviso
	_brillar(brillo_aviso, 0.2)
	if avisa_con_sonido:
		Sonidos.reproducir(&"aviso_ataque", global_position)
	_avisar_parry()
	ataque_empezado.emit()


## Fotograma del clip de ataque en curso (lo usa el piloto automático para probar el parry). Durante el gesto de
## parry, 0: el tajo va a empezar de nuevo.
func fotograma_ataque() -> float:
	if estado != Estado.ATAQUE:
		return -1.0
	return 0.0 if _gesto_parry else anim.fotograma()


## ¿Hace parry ahora a un espadazo de frente? Con escudo, mientras prepara el tajo (antes de su impacto) o hace el
## gesto de parry.
func en_ventana_parry() -> bool:
	return con_escudo and parry_al_atacar and estado == Estado.ATAQUE \
			and (_gesto_parry or anim.fotograma() < float(ATAQUE[2]))


## Brillo del canto del escudo: se abre la ventana de parry (no le pegues de frente ahora). Sin sonido.
func _avisar_parry() -> void:
	if not (con_escudo and parry_al_atacar):
		return
	Efectos.brillo(_canto_escudo, COLOR_AVISO_PARRY)


func _atacando(delta: float) -> void:
	if _gesto_parry:
		_gesto(delta)
		return
	var f := anim.fotograma()
	var prep: float = ATAQUE[1]
	var impacto: float = ATAQUE[2]
	var hv := Vector3(velocity.x, 0, velocity.z)
	if f < prep:
		# Mientras prepara el tajo se acerca hasta ~0,95 m y sigue al caballero con la mirada.
		var obj := vector_al_objetivo()
		if obj.length() > 0.01:
			mirada = rotate_toward(mirada, atan2(obj.x, obj.z), giro_ataque * delta)
		var rapidez := clampf((obj.length() - 0.95) * 2.5, 0.0, 2.2)
		hv = hv.move_toward(obj.normalized() * rapidez, 20.0 * delta)
	elif f < impacto:
		anim.ritmo_accion = 1.0
		hv = hv.move_toward(frente_visual() * 1.0, 30.0 * delta)
	else:
		hv = _empuje  # si el golpe fue parado, el empuje lo hace retroceder
		_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)
	if puesto_formacion.is_finite() and global_position.z > puesto_formacion.z + 0.6:
		hv.z = minf(hv.z, 0.0)  # el muro no sale de su sitio persiguiendo un tajo
	if carril:
		hv = carril.recortar_velocidad(self, hv)
	velocity.x = hv.x
	velocity.z = hv.z
	if not _ha_golpeado and f >= impacto - 1.0 and f <= impacto + 1.0:
		_golpear()
	if f >= impacto + 1.0 and estado == Estado.ATAQUE:
		_brillar(1.0, 0.3)
	if f >= float(ATAQUE[3]) and estado == Estado.ATAQUE:
		if _turno == self:
			_turno = null
		_t_sin_guardia = t_recuperacion
		volver_a_reposo(0.15)


func _golpear() -> void:
	var centro := global_position + frente_visual() * 0.6 + Vector3.UP * 0.4
	for c in Golpe.golpeables_en(get_world_3d(), centro, 0.55, Capas.JUGADOR):
		_ha_golpeado = true
		var g := Golpe.new(global_position)
		g.cuerpo_a_cuerpo = true
		g.atacante = self
		# El caballero decide: herido, bloqueado, parry (nos contraataca) o defensa perfecta (nos aturde).
		var res: StringName = c.recibir_golpe(g)
		if res == Golpe.BLOQUEADO:
			empujar(-frente_visual(), 0.3)
		golpe_resuelto.emit(res)


## Se está recuperando de su tajo (tras el impacto o en los t_recuperacion s siguientes): no se cubre y es el momento
## de contraatacar.
func en_recuperacion() -> bool:
	if estado == Estado.ATAQUE:
		return not _gesto_parry and anim.fotograma() > float(ATAQUE[2]) + 1.0
	return _t_sin_guardia > 0.0 and estado != Estado.MUERTO


## Tajo de guion (sin IA): el clip del ataque con el impacto a «t_impacto» s (más tiempo = aviso más largo) y los ojos
## encendidos mientras lo prepara. No golpea a nadie: el guion decide qué pasa en el impacto.
func guion_atacar(t_impacto: float) -> void:
	anim.poner(ATAQUE[0], 0.0, 0.08)
	anim.ritmo_accion = float(ATAQUE[2]) / FPS / maxf(t_impacto, 0.05)
	_brillar(brillo_aviso, 0.2)
	await esperar(t_impacto)
	if estado != Estado.GUION or anim.accion != ATAQUE[0]:
		return
	anim.ritmo_accion = 1.0
	_brillar(1.0, 0.3)
	await esperar(float(ATAQUE[3] - ATAQUE[2]) / FPS)
	if estado == Estado.GUION and anim.accion == ATAQUE[0]:
		anim.soltar(0.2)


## El vigía a la carrera (aunque no se mueva ese tic) también es combate.
func en_combate() -> bool:
	return (vigia != null and vigia.manda() and estado != Estado.MUERTO) or super()


# --- Defensa ---------------------------------------------------------------------

## Con la guardia alzada para lo que le llega de frente (salvo lo imbloqueable). Si el golpe quema a través
## del escudo (golpe.dano_bloqueado), pierde esa vida igualmente, sin tambalearse.
func recibir_golpe(golpe: Golpe) -> StringName:
	var antes := vida
	var resultado := _resolver_golpe(golpe)
	if vida < antes and golpe.tipo in [Golpe.TIPO_BOLA, Golpe.TIPO_BOLA_DEVUELTA]:
		quemado.emit()
	return resultado


func _resolver_golpe(golpe: Golpe) -> StringName:
	if en_ventana_parry() and cubre(golpe.origen, angulo_escudo) and not golpe.imbloqueable:
		return _parar_atacando(golpe)
	var cubierto :=con_escudo and ((estado == Estado.ACECHO and _t_sin_guardia <= 0.0) or estado == Estado.BLOQUEO)
	if cubierto and cubre(golpe.origen, angulo_escudo) and not golpe.imbloqueable:
		if golpe.rompe_guardia:
			_romper_guardia(golpe)
			return Golpe.GUARDIA_ROTA
		_parar(golpe.origen)
		if golpe.dano_bloqueado > 0:
			danar_a_traves(golpe.dano_bloqueado)
		return Golpe.BLOQUEADO
	return super.recibir_golpe(golpe)


## Golpe de frente mientras prepara el tajo (en_ventana_parry): la estocada en carrera le rompe la guardia; un espadazo
## del caballero se lo desvía (parry: el caballero queda aturdido); lo demás (una bola de fuego) lo para con el escudo
## sin dejar de atacar.
func _parar_atacando(golpe: Golpe) -> StringName:
	if golpe.rompe_guardia:
		_romper_guardia(golpe)
		return Golpe.GUARDIA_ROTA
	var j := golpe.atacante as Jugador
	if golpe.cuerpo_a_cuerpo and j:
		_hacer_parry(j)
		return Golpe.PARRY
	var hacia := direccion_hacia(golpe.origen)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Sonidos.reproducir(&"bloqueo_espada", global_position)
	if golpe.dano_bloqueado > 0:
		danar_a_traves(golpe.dano_bloqueado)
	return Golpe.BLOQUEADO


## Parry: desvía el espadazo, aturde al caballero y, tras un gesto breve con el escudo, repite el tajo (_gesto).
func _hacer_parry(j: Jugador) -> void:
	var hacia := direccion_hacia(j.global_position)
	orientar(hacia)
	j.aturdir(global_position, T_ATURDIDO_PARRY)
	_gesto_parry = true
	_ha_golpeado = false
	t_estado = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	anim.poner(&"bloquear", 0.0, 0.04)
	anim.ritmo_accion = RITMO_GESTO_PARRY
	Efectos.chispas(get_parent(), global_position + hacia * 0.4 + Vector3.UP * 0.45)
	Sonidos.reproducir(&"parry_esqueleto", global_position)
	Efectos.parada(get_tree(), 0.12)
	Efectos.sacudir(get_tree(), 0.08)
	parry_hecho.emit()


## Gesto de parry: quieto, encarando al caballero; al acabar, el tajo desde el principio a ritmo normal (ya no avisa
## despacio: está comprometido). El brillo del escudo se repite: la ventana sigue abierta.
func _gesto(delta: float) -> void:
	_aplicar_empuje(delta)
	var obj := vector_al_objetivo()
	if obj.length() > 0.01:
		mirada = rotate_toward(mirada, atan2(obj.x, obj.z), giro_ataque * delta)
	if t_estado < T_GESTO_PARRY:
		return
	_gesto_parry = false
	anim.poner(ATAQUE[0], 0.0, 0.06)
	anim.ritmo_accion = 1.0
	_brillar(brillo_aviso, 0.1)
	_avisar_parry()


## La estocada en carrera le rompe la guardia: chispas y choque de metal, sin daño; retrocede aturdido 1 s.
func _romper_guardia(golpe: Golpe) -> void:
	var hacia := direccion_hacia(golpe.origen)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Sonidos.reproducir(&"bloqueo_espada", global_position)
	_contraataque = 0.0
	aturdir(golpe.origen, T_GUARDIA_ROTA, golpe.empuje_m, golpe.duracion_empuje)


## Para el golpe con el escudo y se prepara para devolverlo.
func _parar(origen: Vector3) -> void:
	_cambiar(Estado.BLOQUEO)
	anim.poner(&"bloquear", 0.0, 0.04)
	var hacia := direccion_hacia(origen)
	empujar(-hacia, 0.2, 0.25)
	Efectos.chispas(get_parent(), global_position + hacia * 0.35 + Vector3.UP * 0.4)
	Sonidos.reproducir(&"bloqueo_espada", global_position)
	_contraataque = 0.9


func _bloqueando(delta: float) -> void:
	_aplicar_empuje(delta)
	_girar_despacio(vector_al_objetivo(), delta)
	if t_estado >= 13.0 / FPS:
		estado = Estado.ACECHO
		anim.soltar(0.12)  # debajo sigue la capa de guardia


func _al_ser_herido() -> void:
	_t_desde_ataque = minf(_t_desde_ataque, cadencia - 0.6)  # tras un golpe tarda algo en devolverlo
	_contraataque = 0.0
