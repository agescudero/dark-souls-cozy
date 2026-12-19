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
