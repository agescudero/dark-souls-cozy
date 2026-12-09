extends Node
## Autoload «EstadoJuego»: lo que la partida recuerda aunque cambie o se recargue la escena (≈ un bean singleton de
## Spring con estado de sesión). Un autoload es un nodo que Godot crea al arrancar y no borra al cambiar de escena:
## por eso puede guardar estado sin usar «static var» (ver docs/arquitectura.md).
##
##   - esperanza: las llamitas recogidas; curarse gasta una. Se conserva al morir (decisión provisional) y al pasar a
##     la demo.
##   - checkpoint: dónde reaparecer (la usa la fase 5 del tutorial).
##   - indicadores de lo que ya se ha visto: el mensaje de la primera llamita y la cinemática de las ruinas, para no
##     repetirlos.
## reiniciar_partida() lo pone todo a cero (lo llama «Reiniciar», desde la pausa o con R).

signal esperanza_cambiada(total: int)

var esperanza := 0
var hay_checkpoint := false
var checkpoint := Transform3D.IDENTITY  ## posición y giro donde reaparecer
var esperanza_vista := false  ## ya salió el mensaje de la primera llamita
var cinematica_ruinas_vista := false


func sumar_esperanza(n: int) -> void:
	if n <= 0:
		return
	esperanza += n
	esperanza_cambiada.emit(esperanza)


## Gasta «n» de esperanza (curarse). Devuelve false y no cambia nada si no hay bastante: nunca baja de 0.
func gastar_esperanza(n: int) -> bool:
	if n <= 0 or esperanza < n:
		return false
	esperanza -= n
	esperanza_cambiada.emit(esperanza)
	return true


func guardar_checkpoint(t: Transform3D) -> void:
	checkpoint = t
	hay_checkpoint = true


func reiniciar_partida() -> void:
	var habia := esperanza
	esperanza = 0
	hay_checkpoint = false
	checkpoint = Transform3D.IDENTITY
	esperanza_vista = false
	cinematica_ruinas_vista = false
	if habia != 0:
		esperanza_cambiada.emit(esperanza)
