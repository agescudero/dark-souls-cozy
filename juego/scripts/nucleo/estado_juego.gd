extends Node
## Autoload «EstadoJuego»: lo que la partida recuerda aunque cambie o se recargue la escena (≈ un bean singleton de
## Spring con estado de sesión). Un autoload es un nodo que Godot crea al arrancar y no borra al cambiar de escena:
## por eso puede guardar estado sin usar «static var» (ver docs/arquitectura.md).
##
##   - esperanza: las llamitas recogidas. Se conserva al morir (decisión provisional) y al pasar a la demo.
##   - checkpoint: dónde reaparecer al morir (Checkpoint lo guarda; Jugador._reaparecer lo usa), solo en su escena.
##   - indicadores de lo que ya se ha visto: el mensaje de la primera llamita, la cinemática de las ruinas y la
##     lección de bloqueo, para no repetirlos.
## reiniciar_partida() lo pone todo a cero (lo llama «Reiniciar», desde la pausa o con R).

signal esperanza_cambiada(total: int)

var esperanza := 0
var hay_checkpoint := false
var checkpoint := Transform3D.IDENTITY  ## posición y giro donde reaparecer
var checkpoint_orden := 0  ## orden del último checkpoint (0 = ninguno): uno anterior no lo sustituye
var checkpoint_escena := ""  ## escena del checkpoint: en otra (al pasar a la demo) no vale
var esperanza_vista := false  ## ya salió el mensaje de la primera llamita
var cinematica_ruinas_vista := false
var leccion_bloqueo := false  ## lección de bloqueo de las ruinas superada


func sumar_esperanza(n: int) -> void:
	if n <= 0:
		return
	esperanza += n
	esperanza_cambiada.emit(esperanza)


## Guarda dónde reaparecer, si «orden» no es anterior al último guardado. «escena», la ruta de la escena activa.
func guardar_checkpoint(t: Transform3D, orden := 1, escena := "") -> void:
	if checkpoint_en(escena) and orden < checkpoint_orden:
		return
	checkpoint = t
	checkpoint_orden = orden
	checkpoint_escena = escena
	hay_checkpoint = true


## ¿Hay checkpoint para esta escena?
func checkpoint_en(escena: String) -> bool:
	return hay_checkpoint and checkpoint_escena == escena


func reiniciar_partida() -> void:
	var habia := esperanza
	esperanza = 0
	hay_checkpoint = false
	checkpoint = Transform3D.IDENTITY
	checkpoint_orden = 0
	checkpoint_escena = ""
	esperanza_vista = false
	cinematica_ruinas_vista = false
	leccion_bloqueo = false
	if habia != 0:
		esperanza_cambiada.emit(esperanza)
