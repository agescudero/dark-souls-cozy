class_name BolaFuego
extends Node3D
## Bola de fuego del bastón. Vuela recta (o persiguiendo con suavidad al enemigo fijado) comprobando con un
## rayo el tramo de cada paso de física, como la flecha. Al chocar, o al llegar a su alcance, explota:
##   - DANO (2) a cada enemigo dentro de RADIO (en personajes, ver Medidas);
##   - un esqueleto en guardia la para con el escudo si le llega de frente, pero el fuego le alcanza igual:
##     pierde DANO_BLOQUEADA (1) sin tambalearse;
##   - rompe vasijas y cajas de una vez;
##   - nunca hiere al caballero (su capa de colisión no está en la máscara).
##
## Bola HOSTIL (la lanza el esqueleto mago, ver lanzar_hostil): va más despacio, en línea recta, solo choca con
## el escenario y con el caballero, y al explotar le quita DANO_HOSTIL (2) si está dentro de RADIO_HOSTIL. Es un
## golpe a distancia: el escudo la para de frente (sin daño) y rodar la esquiva.
##
## Es REBOTABLE (tarea bloqueo-fuego): al tocar al caballero le entrega el golpe antes de estallar. Si el escudo la
## para con tiempo perfecto (parry o defensa perfecta) responde PARRY y la bola no estalla: sale DEVUELTA (devolver)
## hacia donde diga el caballero (Devolucion) y desde ese momento es una bola del caballero, como la del bastón
## (velocidad, máscara, daño), pero blanco dorada. Con cualquier otro resultado estalla como siempre, sin volver a
## golpear al caballero (ya recibió el golpe por contacto).

const VEL := 9.0  ## m/s
const ALCANCE := 14.0  ## m antes de explotar sola
const RADIO := 2.5  ## en personajes (ver Medidas): 2,5 = 1,5 m
const ALCANCE_ECO := 6.0  ## m: los fijables con `eco_explosion()` (el cristal) que no han recibido el golpe reaccionan si estalla más cerca
const GIRO_PERSECUCION := 3.0  ## rapidez con que corrige hacia el fijado (no es un misil: se puede esquivar)
const MASCARA := Capas.ESCENARIO | Capas.GOLPEABLES  ## con qué choca en vuelo
const DANO := 2  ## vida que quita a cada enemigo alcanzado
const DANO_BLOQUEADA := 1  ## vida que quita aunque la pare un escudo
const VEL_HOSTIL := 9.0  ## m/s: se ve venir y da tiempo a cubrirse o rodar
const FACTOR_DEVUELTA := 2.25  ## la devuelta sale a 20,25 m/s (un 50 % más que los 13,5 de antes): agresiva, le da tiempo a llegar al jefe
const RADIO_HOSTIL := 1.0  ## en personajes: 0,75 m (también hiere si estalla a los pies)
const DANO_HOSTIL := 2
const DANO_DE_PASO := 2  ## lo que quita a cada enemigo que atraviesa la devuelta de un jefe
const DANO_AMIGO := 2  ## fuego amigo: lo que quita a un esqueleto la bola hostil (de un mago o del jefe) que le alcanza
const MASCARA_HOSTIL := Capas.ESCENARIO | Capas.JUGADOR | Capas.ENEMIGOS  ## los esqueletos también la paran (fuego amigo)

var _dir := Vector3.FORWARD
var _objetivo: Node3D  ## blanco fijable (contrato de Fijador: punto_fijado y se_puede_fijar)
var _recorrido := 0.0
var _vivo := true
var _desde_rayo := Vector3.ZERO  ## el primer rayo sale del cuerpo del lanzador (la bola nace ya a medio metro)
var _altura := NAN  ## sin fijado: altura de crucero (sobre el suelo del lanzador) a la que baja suavemente
var _hostil := false
var _lanzador: Node3D
## Proyectil mágico que el escudo puede devolver (lo pone lanzar_hostil; una bola devuelta ya no lo es).
var rebotable := false
## Ha salido devuelta por el escudo del caballero (lo lee el piloto automático).
var devuelta := false
var _nucleo: MeshInstance3D
var _halo: MeshInstance3D
var _estela_p: CPUParticles3D

## Resultados de las últimas explosiones («Esqueleto:bloqueado»...); lo lee el piloto automático. Es estático:
## se limita a REGISTRO_MAX entradas para que no crezca sin fin en una partida larga.
static var registro: Array[String] = []
const REGISTRO_MAX := 32
var _luz: OmniLight3D

## Qué hizo el caballero con esta bola hostil (constantes de Golpe): PARRY si la devolvió.
signal resuelta(resultado: StringName)
## Una bola de guion ha llegado a su punto: quien la lanzó decide si estalla o sale devuelta.
signal llego

## Bola hostil: rombos que quita y m/s a los que vuela (cada mago pone los suyos antes de lanzarla).
var dano_hostil := DANO_HOSTIL
var vel_hostil := VEL_HOSTIL
## Por bola (tarea mago-negro-jefe): m antes de explotar sola y rapidez de giro al perseguir. Por defecto, las de siempre.
var alcance := ALCANCE
var giro_persecucion := GIRO_PERSECUCION
## Bola de un jefe: devuelta, sale recta hacia quien la lanzó (sin perseguirle), atraviesa y hiere a los demás enemigos, y lleva el
## id de su ráfaga (el jefe cuenta las devueltas de cada una).
var persigue_a_origen := false
var id_rafaga := -1
var _origen: Enemigo  ## quien la lanzó de verdad (el lanzador pasa a ser el caballero al devolverla)
var _atraviesa := false
var _atravesados: Array[RID] = []
var _guion_desde := Vector3.ZERO
var _guion_hasta := Vector3.ZERO
var _guion_dura := 0.0  ## > 0: bola de guion en vuelo (ver lanzar_guion)
var _guion_t := 0.0
var _paso := Vector3.INF  ## punto por el que pasa antes de ir a «_tras_paso» (ver doblar_en)
var _tras_paso := Vector3.ZERO



## origen_rayo: punto dentro del lanzador desde el que se comprueba el primer tramo (si un enemigo está
## pegado, la bola nacería dentro de él y el rayo no lo vería). altura: ver _altura.
## lanzador: quien la lanza (el caballero, para que el golpe lo lleve de atacante: golpe furtivo de la tarea sigilo).
func lanzar(desde: Vector3, dir: Vector3, objetivo: Node3D, origen_rayo := desde, altura := NAN,
		lanzador: Node3D = null) -> void:
	if lanzador:
		_lanzador = lanzador
	global_position = desde
	_desde_rayo = origen_rayo
	_altura = altura
	_dir = dir.normalized()
	_objetivo = objetivo
	reset_physics_interpolation()
	Sonidos.reproducir(&"fuego_lanzar", desde)


## Bola de un enemigo contra el caballero (ver arriba). lanzador: quien la lanza (el golpe lo lleva de atacante).
func lanzar_hostil(desde: Vector3, dir: Vector3, lanzador: Node3D) -> void:
	_hostil = true
	rebotable = true
	_lanzador = lanzador
	_origen = lanzador as Enemigo
	lanzar(desde, dir, null)


## Vuela recta hasta «paso» y allí dobla hacia «blanco»: quien tira desde una cornisa salva así su borde.
func doblar_en(paso: Vector3, blanco: Vector3) -> void:
	_paso = paso
	_tras_paso = blanco
	_dir = (paso - global_position).normalized()


## Bola de guion (cinemática del foso): va de «desde» a «hasta» en «segundos» justos, sin chocar con nada ni herir a
## nadie, y al llegar emite «llego» y se queda quieta. «de_vuelta»: blanco dorada, como una devuelta.
func lanzar_guion(desde: Vector3, hasta: Vector3, segundos: float, de_vuelta := false) -> void:
	_vivo = true
	global_position = desde
	_guion_desde = desde
	_guion_hasta = hasta
	_guion_dura = maxf(segundos, 0.01)
	_guion_t = 0.0
	reset_physics_interpolation()
	if de_vuelta:
		devuelta = true
		_aspecto_devuelta()
	else:
		Sonidos.reproducir(&"fuego_lanzar", desde)


## La bola de guion estalla donde está: solo lo que se ve y se oye.
func estallar_guion() -> void:
	_vivo = false
	Sonidos.reproducir(&"fuego_explota", global_position)
	Efectos.sacudir(get_tree(), 0.08)
	_destello(global_position)
	queue_free()


func _volar_guion(delta: float) -> void:
	_guion_t += delta
	global_position = _guion_desde.lerp(_guion_hasta, minf(_guion_t / _guion_dura, 1.0))
	if _guion_t >= _guion_dura:
		_guion_dura = 0.0
		_vivo = false
		llego.emit()


## Sale de vuelta desde donde está (ver arriba). dir: hacia dónde; altura: de crucero (NAN = recta en 3D).
func devolver(dir: Vector3, altura: float) -> void:
	_paso = Vector3.INF
	_hostil = false
	rebotable = false
	devuelta = true
	_objetivo = null
	if persigue_a_origen and _origen_valido():
		# Sale recta hacia donde está el jefe AHORA y no le persigue: si se mueve, la bola falla y hay que estar cerca
		# (y a tiempo) para devolverla. Atraviesa a los esqueletos.
		_atraviesa = true
	_dir = dir.normalized()
	_altura = altura
	_recorrido = 0.0
	global_position += _dir * 0.05
	_desde_rayo = global_position
	_vivo = true
	_aspecto_devuelta()


func _velocidad() -> float:
	if _hostil:
		return vel_hostil
	return VEL * (FACTOR_DEVUELTA if devuelta else 1.0)


func _radio_m() -> float:
	return Medidas.radio(RADIO_HOSTIL if _hostil else RADIO)


func _ready() -> void:
	add_to_group(&"proyectiles")  # el memorial las borra al reiniciar a los enemigos
	_nucleo = MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.08
	esfera.height = 0.16
	esfera.radial_segments = 8
	esfera.rings = 4
	_nucleo.mesh = esfera
	_nucleo.material_override = Recursos.obtener(&"bola_nucleo", _material.bind(Color(1.0, 0.85, 0.45), 1.0))
	add_child(_nucleo)
	_halo = MeshInstance3D.new()
	var e2 := SphereMesh.new()
	e2.radius = 0.15
	e2.height = 0.3
	e2.radial_segments = 8
	e2.rings = 4
	_halo.mesh = e2
	_halo.material_override = Recursos.obtener(&"bola_halo", _material.bind(Color(1.0, 0.38, 0.1, 0.55), 0.55))
	add_child(_halo)
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.55, 0.2)
	_luz.light_energy = 1.6
	_luz.omni_range = 2.5
	add_child(_luz)
	_estela_p = _estela(Color(1.0, 0.45, 0.12, 0.8))
	add_child(_estela_p)


## Bola devuelta: blanco dorada, para que se lea que ya es del caballero.
func _aspecto_devuelta() -> void:
	if not is_node_ready():
		return
	_nucleo.material_override = Recursos.obtener(&"bola_devuelta_nucleo", _material.bind(Color(1.0, 0.97, 0.85), 1.0))
	_halo.material_override = Recursos.obtener(&"bola_devuelta_halo", _material.bind(Color(1.0, 0.85, 0.5, 0.6), 0.6))
	_luz.light_color = Color(1.0, 0.9, 0.65)
	_luz.light_energy = 2.0
	# La estela vieja se queda donde está y se apaga sola; la nueva sale ya del color nuevo.
	_estela_p.emitting = false
	_estela_p = _estela(Color(1.0, 0.9, 0.6, 0.8))
	add_child(_estela_p)


func _physics_process(delta: float) -> void:
	if not _vivo:
		return
	if _guion_dura > 0.0:
		_volar_guion(delta)
		return
	if _objetivo and is_instance_valid(_objetivo) and _objetivo.se_puede_fijar():
		var hacia := ((_objetivo.punto_fijado() as Vector3) - global_position).normalized()
		_dir = _dir.slerp(hacia, clampf(giro_persecucion * delta, 0.0, 1.0)).normalized()
	var desde := _desde_rayo
	var hasta := global_position + _dir * _velocidad() * delta
	var dobla := _paso.is_finite() and global_position.distance_to(_paso) <= _velocidad() * delta
	if dobla:
		hasta = _paso
	if not is_nan(_altura):  # baja hasta la altura de vasijas y esqueletos sin perder la dirección
		hasta.y = lerpf(hasta.y, _altura, clampf(8.0 * delta, 0.0, 1.0))
	var r := _rayo(desde, hasta)
	# Fuego amigo: la bola hostil la paran los esqueletos (menos quien la lanza y el jefe, que no se hiere con ella).
	while _hostil and not r.is_empty() and r["collider"] is Enemigo and (r["collider"] == _origen or r["collider"] is MagoNegro):
		_atravesados.append(r["rid"] as RID)
		r = _rayo(desde, hasta)
	# La devuelta de un jefe atraviesa a los demás enemigos: hiere a cada uno una vez y sigue.
	while _atraviesa and not r.is_empty() and r["collider"] is Enemigo and r["collider"] != _origen:
		_herir_de_paso(r["collider"] as Enemigo)
		_atravesados.append(r["rid"] as RID)
		r = _rayo(desde, hasta)
	if not r.is_empty():
		global_position = (r["position"] as Vector3) - _dir * 0.05
		var j := r["collider"] as Jugador
		if _hostil and j:
			_tocar_jugador(j)
		else:
			_explotar()
		return
	if _hostil and _roza_a_un_esqueleto(hasta):  # los esqueletos son bajos y la bola vuela alta: estalla al rozarlos
		global_position = hasta
		_explotar()
		return
	global_position = hasta
	_desde_rayo = hasta
	if dobla:
		_dir = (_tras_paso - hasta).normalized()
		_paso = Vector3.INF
	_recorrido += _velocidad() * delta
	if _recorrido >= alcance:
		_explotar()


func _rayo(desde: Vector3, hasta: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, MASCARA_HOSTIL if _hostil else MASCARA)
	q.exclude = _atravesados
	return get_world_3d().direct_space_state.intersect_ray(q)


func _origen_valido() -> bool:
	return is_instance_valid(_origen) and _origen.esta_vivo()


## La devuelta de un jefe pasa por un enemigo: le quita DANO_DE_PASO (imbloqueable: el escudo no la para) y sigue.
func _herir_de_paso(e: Enemigo) -> void:
	var golpe := Golpe.new(e.global_position - _dir * 0.6, Golpe.ROMPE_DE_UNA, DANO_DE_PASO)
	golpe.imbloqueable = true
	golpe.tipo = Golpe.TIPO_OTRO
	golpe.atacante = _lanzador if is_instance_valid(_lanzador) else null
	var res := e.recibir_golpe(golpe)
	_anotar("%s:%s" % [e.name, res])
	Efectos.parada(get_tree(), 0.04)


func _explotar() -> void:
	_vivo = false
	var centro := global_position
	if _hostil:
		_explotar_hostil(centro)
		return
	# El golpe «viene» del lado por el que llegó la bola: así el escudo de un esqueleto en guardia la para
	# si le llega de frente, y no si le llega por la espalda.
	var golpe := Golpe.new(centro - _dir * 0.6, Golpe.ROMPE_DE_UNA, DANO)  # rompe vasijas y cajas de una vez
	golpe.dano_bloqueado = DANO_BLOQUEADA
	golpe.atacante = _lanzador if is_instance_valid(_lanzador) else null
	golpe.tipo = Golpe.TIPO_BOLA
	if devuelta:  # un jefe reparte el daño por tipo de golpe (FasesJefe) y cuenta las de cada ráfaga
		golpe.tipo = Golpe.TIPO_BOLA_DEVUELTA
		golpe.id_rafaga = id_rafaga
	var acierto := false
	var alcanzados: Array[Node] = []
	for c in Golpe.golpeables_en(get_world_3d(), centro, Medidas.radio(RADIO)):
		alcanzados.append(c)
		var r: StringName = c.recibir_golpe(golpe)
		if c is Enemigo:
			_anotar("%s:%s" % [c.name, r])
			acierto = acierto or r == Golpe.HERIDO or r == Golpe.BLOQUEADO
	# Un fijable que la explosión no ha alcanzado, pero está cerca, lo nota (el cristal parpadea).
	for n: Node in get_tree().get_nodes_in_group(&"fijables"):
		if n not in alcanzados and n.has_method(&"eco_explosion") and (n as Node3D).punto_fijado().distance_to(centro) <= ALCANCE_ECO:
			n.call(&"eco_explosion")
	# Sigilo: la explosión se oye (después de los golpes, para que el de un desprevenido aún sea furtivo).
	Enemigo.ruido_en(get_tree(), centro, Percepcion.RUIDO_EXPLOSION)
	Sonidos.reproducir(&"fuego_explota", centro)
	if acierto:
		Efectos.parada(get_tree(), 0.06)
	Efectos.sacudir(get_tree(), 0.08)
	_destello(centro)
	queue_free()


## La bola hostil ha tocado al caballero: le entrega el golpe por contacto. Si lo devuelve (PARRY), sale de vuelta;
## si no, estalla sin volver a golpearle.
func _tocar_jugador(j: Jugador) -> void:
	var golpe := _golpe_hostil(global_position)
	golpe.rebotable = rebotable
	var res := j.recibir_golpe(golpe)
	resuelta.emit(res)
	if res == Golpe.PARRY and rebotable:
		_lanzador = j  # desde ahora es una bola del caballero
		var salida: Dictionary
		if persigue_a_origen and _origen_valido():  # la de un jefe vuelve a él, sin cono ni rebote
			salida = {&"dir": _origen.punto_fijado() - global_position, &"altura": NAN}
		else:
			salida = j.devolver_proyectil(global_position, _dir)
		devolver(salida[&"dir"] as Vector3, salida[&"altura"] as float)
		return
	_vivo = false
	_explotar_hostil(global_position, j, res == Golpe.HERIDO)


func _golpe_hostil(centro: Vector3) -> Golpe:
	var golpe := Golpe.new(centro - _dir * 0.6, 1.0, dano_hostil)
	golpe.atacante = _lanzador if is_instance_valid(_lanzador) else null
	return golpe


## excluido: quien ya recibió el golpe por contacto (no se le golpea dos veces); acierto: si ese golpe hirió.
func _explotar_hostil(centro: Vector3, excluido: Node = null, acierto := false) -> void:
	var golpe := _golpe_hostil(centro)
	var amigo: Golpe = null
	for c in Golpe.golpeables_en(get_world_3d(), centro, _radio_m(), Capas.JUGADOR | Capas.ENEMIGOS):
		if c == excluido:
			continue
		if c is Enemigo:
			# Fuego amigo: 1 de vida a cada esqueleto que pille la explosión (no a quien la lanzó ni al jefe).
			if c == _origen or c is MagoNegro:
				continue
			if not amigo:
				amigo = Golpe.new(centro - _dir * 0.6, Golpe.ROMPE_DE_UNA, DANO_AMIGO)
				amigo.imbloqueable = true
				amigo.tipo = Golpe.TIPO_OTRO
			var ra: StringName = c.recibir_golpe(amigo)
			_anotar("amigo %s:%s" % [c.name, ra])
			continue
		var res: StringName = c.recibir_golpe(golpe)
		resuelta.emit(res)
		acierto = res == Golpe.HERIDO or acierto
	get_tree().call_group(Zarza.GRUPO, &"alcanzada_por_fuego", centro, _radio_m())  # el fuego de un mago también las prende
	Sonidos.reproducir(&"fuego_explota", centro)
	Efectos.sacudir(get_tree(), 0.1 if acierto else 0.05)
	_destello(centro)
	queue_free()


static func _anotar(texto: String) -> void:
	registro.append(texto)
	if registro.size() > REGISTRO_MAX:
		registro.pop_front()


## Destello de la explosión: esfera que crece y se apaga, luz breve y ascuas.
func _destello(centro: Vector3) -> void:
	var nivel := get_parent()
	var raiz := Node3D.new()
	nivel.add_child(raiz)
	raiz.global_position = centro
	var bola := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 12
	esfera.rings = 6
	bola.mesh = esfera
	var mat := _material(Color(1.0, 0.55, 0.15, 0.7), 0.7)
	bola.material_override = mat
	bola.scale = Vector3.ONE * 0.2
	raiz.add_child(bola)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.5, 0.2)
	luz.light_energy = 4.0
	luz.omni_range = 4.0
	raiz.add_child(luz)
	var ascuas := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.04
	m.material = _material(Color(1.0, 0.7, 0.3), 1.0)
	ascuas.mesh = m
	ascuas.one_shot = true
	ascuas.amount = 18
	ascuas.lifetime = 0.5
	ascuas.explosiveness = 1.0
	ascuas.direction = Vector3.UP
	ascuas.spread = 180.0
	ascuas.initial_velocity_min = 2.0
	ascuas.initial_velocity_max = 4.0
	ascuas.gravity = Vector3(0, -6.0, 0)
	raiz.add_child(ascuas)
	ascuas.emitting = true
	var t := raiz.create_tween().set_parallel()
	t.tween_property(bola, "scale", Vector3.ONE * _radio_m(), 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.3).set_delay(0.06)
	t.tween_property(luz, "light_energy", 0.0, 0.35)
	t.chain().tween_interval(0.3)
	t.chain().tween_callback(raiz.queue_free)


func _estela(color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.05
	m.height = 0.1
	m.radial_segments = 6
	m.rings = 3
	m.material = _material(color, color.a)
	p.mesh = m
	p.amount = 24
	p.lifetime = 0.3
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.4
	p.gravity = Vector3(0, 0.8, 0)
	var curva := Curve.new()
	curva.add_point(Vector2(0, 1))
	curva.add_point(Vector2(1, 0))
	p.scale_amount_curve = curva
	return p


static func _material(color: Color, _brillo: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## ¿La lanzó «e»? (Un jefe borra sus bolas al caer.)
func es_de(e: Enemigo) -> bool:
	return _origen == e


## Fuego amigo: ¿hay un esqueleto (que no sea quien la lanzó ni el jefe) al alcance de la bola hostil en «punto»?
func _roza_a_un_esqueleto(punto: Vector3) -> bool:
	for c in Golpe.golpeables_en(get_world_3d(), punto, Medidas.radio(RADIO_HOSTIL), Capas.ENEMIGOS):
		if c is Enemigo and c != _origen and not c is MagoNegro:
			return true
	return false
