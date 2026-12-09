class_name Interactuable
extends Node3D
## Algo con lo que el caballero puede interactuar (recoger, leer...). Cuando lo tiene cerca y delante, sale su aviso
## flotando encima («{interactuar} Recoger»); con Y o E se activa y emite «interactuado». Qué pasa después lo decide
## quien escucha la señal (el nivel).
##
## Quién está elegido lo decide el componente Interaccion del jugador con elegir(): el más cercano que esté dentro de su
## radio y delante del caballero. Solo hay un aviso a la vez. Se elige por distancia (no con un Area3D) para que el
## radio sea exacto, sin sumarle el grosor de la cápsula del caballero.

signal interactuado(quien: Node3D)

## Lo que tiene delante el caballero: producto escalar mínimo entre su frente y la dirección al objeto.
const UMBRAL_FRENTE := 0.3

@export var texto_clave: StringName  ## clave de datos/textos.csv del aviso (p. ej. «tut_recoger»)
@export var altura_aviso := 1.0  ## m sobre el nodo a los que flota el aviso
@export var activo := true

var radio := Medidas.radio(3)  ## 1,75 m: cabe un caballero entre los dos y otro más


func _ready() -> void:
	add_to_group(&"interactuables")


func activar(quien: Node3D) -> void:
	interactuado.emit(quien)


## El que hay que elegir de una lista de nodos (null si ninguno vale).
static func elegir(pos: Vector3, frente: Vector3, candidatos: Array[Node]) -> Interactuable:
	var validos: Array[Interactuable] = []
	var puntos := PackedVector3Array()
	var radios := PackedFloat32Array()
	for n: Node in candidatos:
		var i := n as Interactuable
		if i and i.activo and i.is_visible_in_tree():
			validos.append(i)
			puntos.append(i.global_position)
			radios.append(i.radio)
	var k := indice_elegido(pos, frente, puntos, radios)
	return validos[k] if k >= 0 else null


## Lógica pura de elegir(): índice del punto más cercano dentro de su radio y delante (o -1). Se mide en el suelo.
static func indice_elegido(pos: Vector3, frente: Vector3, puntos: PackedVector3Array, radios: PackedFloat32Array) -> int:
	var mejor := -1
	var mejor_d := INF
	var f := Vector3(frente.x, 0.0, frente.z).normalized()
	for k in puntos.size():
		var d := puntos[k] - pos
		d.y = 0.0
		var dist := d.length()
		if dist > radios[k] or dist >= mejor_d:
			continue
		if dist > 0.05 and f.dot(d / dist) <= UMBRAL_FRENTE:
			continue
		mejor = k
		mejor_d = dist
	return mejor
