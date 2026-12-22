extends "res://pruebas/piloto/piloto.gd"
## Base de los guiones del ejército de la explanada (t5_ejercito_*): prepara el tutorial con el tramo 5 y da las
## utilidades para moverse por sus coordenadas, mirar el estado de los ocho y morir.

const E := FormacionMarcha.Estado
const PASO := Vector2(54, 108)  ## en el paso, fuera de la zona del ejército
const ANTES_DE_LA_LINEA := Vector2(52, 102)
const PASADA_LA_LINEA := Vector2(52, 100.5)

var nivel: NivelTutorial
var ejercito: Ejercito
var _reapariciones := 0


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(PASO)


func _preparar() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.descenso.troncos.apagar()
	nivel.descenso.vado.apagar()
	ejercito = nivel.descenso.ejercito
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	_colocar(_mundo(PASO))
	await _esperar(0.8)


func _mundo(p: Vector2) -> Vector3:
	var w := p + Vector2(MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.DESPLAZAMIENTO.z)
	return Vector3(w.x, nivel.altura_pisable(w) + 0.05, w.y)


func _local(n: Node3D) -> Vector2:
	return Vector2(n.global_position.x - MapaDescenso.DESPLAZAMIENTO.x, n.global_position.z - MapaDescenso.DESPLAZAMIENTO.z)


func _vivos() -> Array[Esqueleto]:
	var res: Array[Esqueleto] = []
	for e in ejercito.soldados:
		if e.esta_vivo():
			res.append(e)
	return res


## La menor distancia en el suelo entre dos esqueletos en pie.
func _separacion_minima() -> float:
	var v := _vivos()
	var minima := INF
	for i in v.size():
		for j in range(i + 1, v.size()):
			minima = minf(minima, _local(v[i]).distance_to(_local(v[j])))
	return minima


## Espera hasta que se cumpla «cond» (como mucho «limite» s). Devuelve lo que ha tardado, o −1 si no.
func _hasta(cond: Callable, limite: float) -> float:
	var t := 0.0
	while t < limite:
		if cond.call():
			return t
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return -1.0


func _hasta_estado(estado: FormacionMarcha.Estado, limite: float) -> float:
	return await _hasta(func() -> bool: return ejercito.estado == estado, limite)


func _morir_y_reaparecer() -> void:
	var antes := _reapariciones
	jugador._morir()
	await _hasta(func() -> bool: return _reapariciones > antes, 8.0)
	await _esperar(0.8)


func _curar() -> void:
	jugador.vida = jugador.vida_max()
	jugador.vida_cambiada.emit(jugador.vida, jugador.vida_max())
