extends "res://pruebas/piloto/piloto.gd"
## Base de los guiones de la cámara de la llama (tarea t3-ritual-fase1: `t3_ritual`, `t3_fase1`, `t3_resurreccion`,
## `t3_muerte_jefe`): el caballero empieza arriba de la escalinata, sin el resto del tutorial, y se dan utilidades en
## coordenadas locales del tramo 3 (mundo = local + (188, 0, −71)).

var nivel: NivelTutorial
var combate: CombateMagoNegro
var interfaz: Interfaz
var _reloj := 0.0


func limite_s() -> float:
	return 150.0


func inicio() -> Vector3:
	return _mundo(Vector2(20, 29.5))


func _physics_process(delta: float) -> void:
	_reloj += delta


## Todo lo que no es la cámara, apagado; el caballero en lo alto de la escalinata, con espada y escudo y sin gracia.
func _preparar() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.camara.fin.process_mode = Node.PROCESS_MODE_DISABLED
	combate = nivel.camara.combate
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	jugador._t_gracia = 0.0
	await _esperar(0.6)  # que el combate cree a los nueve (deferred)
	_colocar(_mundo(Vector2(20, 29.5)))
	_sacar_armas()
	await _esperar(0.3)


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) if nivel else 10.0, w.y)


func _local(n: Node3D) -> Vector2:
	return Vector2(n.global_position.x, n.global_position.z) - Vector2(MapaCamara.DESPLAZAMIENTO.x, MapaCamara.DESPLAZAMIENTO.z)


## Anda hacia «meta» (local) hasta llegar, perder el control o agotar «limite» s.
func _andar_local(meta: Vector2, limite := 8.0) -> void:
	var t := 0.0
	while t < limite and jugador.con_control():
		var d := meta - _local(jugador)
		if d.length() < 0.3:
			break
		_mover(Vector3(d.x, 0, d.y).normalized())
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_mover(Vector3.ZERO)


## Espera (en segundos de juego) a que se cumpla la condición.
func _hasta(cond: Callable, limite: float) -> bool:
	var t := 0.0
	while t < limite and not cond.call():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return cond.call()


## Cruza el umbral y espera a que empiece la fase 1 (la cinemática o la entrada corta).
func _empezar_combate() -> void:
	await _andar_local(Vector2(20, 24.2), 10.0)
	await _hasta(func() -> bool: return combate.estado == CombateMagoNegro.Estado.FASE1, 12.0)


## Un tajo del caballero al mago (1 de daño), sin pasar por la espada.
func _golpear_al_mago(tajos := 1) -> void:
	for i in tajos:
		var g := Golpe.new(combate.mago.global_position + Vector3(0, 0, 1), 1.0, 1)
		g.tipo = Golpe.TIPO_TAJO
		combate.mago.recibir_golpe(g)
		await get_tree().physics_frame


## Mata de un golpe a un esqueleto del corro.
func _matar(e: Enemigo) -> void:
	var g := Golpe.new(e.global_position + Vector3(0, 0, 1), 1.0, 99)
	g.imbloqueable = true
	e.recibir_golpe(g)
	await get_tree().physics_frame


## Espera a que el mago se pueda herir (a ras de suelo, sin aturdir ni retirarse).
func _mago_herible() -> bool:
	return await _hasta(func() -> bool: return not combate.mago.invulnerable and not combate.mago.aturdido() and not combate.mago.en_vuelo, 10.0)


## Lleva la vida del jefe a justo encima de la marca de «fase» (2: 31, 3: 21, 4: 11) y le da el golpe que la cruza: empieza
## el cambio a esa fase. (El tajo se da directo, sin pasar por la espada: a 2,2 m no llegaría.)
func _cruzar_a(fase: int) -> void:
	var v := 41 - 10 * (fase - 1)
	var mago := combate.mago
	await _hasta(func() -> bool: return not mago.invulnerable and not mago.aturdido() and not mago.en_vuelo, 8.0)
	mago.fases.restaurar(v)
	mago.vida = v
	await _golpear_al_mago(1)


## Hasta que el combate esté en ese estado.
func _hasta_estado(estado: CombateMagoNegro.Estado, limite: float) -> bool:
	return await _hasta(func() -> bool: return combate.estado == estado, limite)


func _viva(b: Variant) -> bool:
	return is_instance_valid(b) and not (b as Node).is_queued_for_deletion()


## Espera a que la bola, aún hostil, esté a «d» m del caballero en horizontal.
func _esperar_cerca(b: Variant, d: float, limite := 6.0) -> void:
	var t := 0.0
	while t < limite and _viva(b) and not b.devuelta:
		var v: Vector3 = b.global_position - jugador.global_position
		v.y = 0.0
		if v.length() <= d:
			return
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


## La bola devuelta ya no persigue al jefe: para que le llegue hay que estar cerca de él. El piloto se coloca a «d» m de la
## esquina a la que va el jefe (hacia el centro) y se recoloca cada vez que elige otra; d = 0 lo deja de hacer.
var _pegado := 0.0
var _pegado_conectado := false


func _pegarse_al_jefe(d: float) -> void:
	_pegado = d
	var vuelo := combate.vuelo
	if not _pegado_conectado:
		_pegado_conectado = true
		vuelo.esquina_elegida.connect(func(i: int) -> void: _ir_junto_a(i))
	if d > 0.0 and vuelo.esquina >= 0:
		_ir_junto_a(vuelo.esquina)


func _ir_junto_a(i: int) -> void:
	if _pegado > 0.0:
		_colocar(_mundo(MapaCamara.BRASEROS[i].move_toward(MapaCamara.CENTRO_SALA, _pegado)))


## El caballero mira al jefe y levanta el escudo (para parar sus bolas); se le deja la vida llena.
func _guardia_contra_el_jefe() -> void:
	Input.action_press(&"defender")
	jugador.fijador.objetivo = combate.mago
	jugador.vida = jugador.vida_max()


## Entra en la sala, lleva al jefe a 1 de vida y le da el último golpe; espera a que caiga el sombrero (fotograma 84) y a que
## la cámara vuelva al caballero (tarea t3-derrota-sombrero). El caballero queda en (20, 22) y sin poder ser herido hasta el 84.
func _vencer_al_mago() -> void:
	await _empezar_combate()
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	await _mago_herible()
	combate.mago.fases.restaurar(1)
	combate.mago.vida = 1
	await _esperar(0.2)
	await _golpear_al_mago(1)
	await _hasta(func() -> bool: return combate.derrota.sombrero_listo, 8.0)
	await _esperar(2.5)
