class_name PatrullaCarril
extends Node
## Componente de un Esqueleto que patrulla una franja (tarea zona-troncos): los caballeros del carril de tu tronco.
## Lejos del caballero va en su hueco de una fila que va y viene a lo largo de la franja; a menos de «radio_entrar» deja
## la fila y pelea, sin salirse de la franja; si uno le ve, pelean todos los de su fila. La franja va a lo largo de X
## (coordenadas globales). Quien lo crea pone «fila» (compartida, la lleva él: reloj y alerta), «hueco» y la franja.

## Lo que comparte una fila: el reloj, para que vayan y vengan a la vez, y si alguno ha visto al caballero.
class Fila:
	extends RefCounted
	var t := 0.0
	var alerta := false

@export var centro := 0.0  ## x del centro de la fila al empezar
@export var recorrido := 1.5  ## m que el centro va a cada lado
@export var vel_patrulla := 1.0
@export var pausa := 1.0  ## s parada en cada extremo
@export var vel_reunion := 1.4  ## m/s para volver a su hueco
@export var vel_pelea := 1.4  ## m/s para acercarse al caballero dentro de la franja
@export var radio_entrar := 4.0  ## m a los que deja la fila
@export var radio_salir := 5.0  ## m a los que vuelve a ella
@export var z := 0.0  ## eje de la franja
@export var semiancho := 0.75  ## m a cada lado del eje de los que no sale peleando
@export var x_min := 0.0
@export var x_max := 0.0

var fila: Fila
var hueco := 0.0  ## su sitio en la fila respecto al centro (m)
var peleando := false


## Dónde está el centro de la fila a los «t» s y hacia dónde anda (x = posición, y = -1, 0 o 1). Sale hacia el oeste.
static func centro_en(t: float, c0: float, amplitud: float, vel: float, parada: float) -> Vector2:
	var tramo := amplitud / vel  # s de ir del centro a un extremo
	var s := fposmod(t, tramo * 4.0 + parada * 2.0)
	if s < tramo:
		return Vector2(c0 - vel * s, -1.0)
	if s < tramo + parada:
		return Vector2(c0 - amplitud, 0.0)
	if s < tramo * 3.0 + parada:
		return Vector2(c0 - amplitud + vel * (s - tramo - parada), 1.0)
	if s < tramo * 3.0 + parada * 2.0:
		return Vector2(c0 + amplitud, 0.0)
	return Vector2(c0 + amplitud - vel * (s - tramo * 3.0 - parada * 2.0), -1.0)


## La velocidad «v» (x, z) sin lo que le sacaría de la franja desde «p» (x, z); si ya está fuera, vuelve a 1 m/s.
static func recortar(p: Vector2, v: Vector2, eje_z: float, medio: float, desde_x: float, hasta_x: float) -> Vector2:
	return Vector2(_recortar_eje(p.x, v.x, desde_x, hasta_x), _recortar_eje(p.y, v.y, eje_z - medio, eje_z + medio))


static func _recortar_eje(p: float, v: float, desde: float, hasta: float) -> float:
	if p > hasta + 0.05:
		return minf(v, -1.0)
	if p < desde - 0.05:
		return maxf(v, 1.0)
	if p >= hasta - 0.02:
		return minf(v, 0.0)
	if p <= desde + 0.02:
		return maxf(v, 0.0)
	return v


## ¿Pelea? Con histéresis: entra a «entrar» m y sale a «salir».
static func pelea(antes: bool, distancia: float, entrar: float, salir: float) -> bool:
	return distancia <= (salir if antes else entrar)


func recortar_velocidad(de: Node3D, v: Vector3) -> Vector3:
	var r := recortar(Vector2(de.global_position.x, de.global_position.z), Vector2(v.x, v.z), z, semiancho, x_min, x_max)
	return Vector3(r.x, v.y, r.y)


## Dónde le toca estar ahora en la fila (x) y hacia dónde anda la fila.
func sitio() -> Vector2:
	var c := centro_en(fila.t if fila else 0.0, centro, recorrido, vel_patrulla, pausa)
	return Vector2(c.x + hueco, c.y)
