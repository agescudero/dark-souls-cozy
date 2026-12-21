class_name PistaSello
extends RefCounted
## Regla pura de la pista de la sala del sello (tutorial 04, ⑧; tarea t4-sala-sello): una cuenta de 60 s que arranca la primera vez que se
## lee la puerta (`empezar()`). Al llegar, si la puerta sigue cerrada y no se ha fijado ningún cristal, toca `t4_fijar`. Una sola vez.
## Sin nodos: la prueba la mueve a mano.

const SEGUNDOS := 60.0

var segundos := SEGUNDOS  ## lo que tarda en tocar (ajustable)
var transcurrido := 0.0
var empezada := false  ## ya se leyó la puerta una vez
var dada := false  ## ya ha tocado (una sola vez)


## La primera lectura de la puerta arranca la cuenta; las siguientes no la reinician.
func empezar() -> void:
	empezada = true


## Avanza `delta` s (el juego sin pausar). Devuelve `true` en el momento en que toca la pista.
func avanzar(delta: float, alguno_fijado: bool, puerta_abierta: bool) -> bool:
	if not empezada or dada or puerta_abierta:
		return false
	transcurrido += delta
	if transcurrido < segundos:
		return false
	dada = true  # sea cual sea el motivo, la cuenta ha terminado: no vuelve a tocar
	return not alguno_fijado
