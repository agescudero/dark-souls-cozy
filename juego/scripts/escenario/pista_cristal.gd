class_name PistaCristal
extends RefCounted
## Regla pura de la pista de la cámara de la llama (tutorial 04, ③; tarea t3-cristal-pila): una cuenta de 30 s que solo avanza con el
## caballero dentro de la cámara y sin pisar un `ConjuntoArcano`. Al llegar, si el cristal sigue entero y no se ha dado ya, toca la pista:
## `t4_atuendo` si nunca ha cambiado de atuendo y `t4_fijar` si ya lo ha hecho. Una sola vez. Sin nodos: la prueba la mueve a mano.

const SEGUNDOS := 30.0
const PISTA_ATUENDO := &"t4_atuendo"
const PISTA_FIJAR := &"t4_fijar"

var segundos := SEGUNDOS  ## lo que tarda en tocar (ajustable)
var transcurrido := 0.0
var dada := false  ## ya ha tocado (una sola vez)


## Avanza `delta` s. Devuelve la pista que toca ahora (`PISTA_ATUENDO` o `PISTA_FIJAR`) o `&""` si ninguna.
func avanzar(delta: float, en_camara: bool, sobre_arcano: bool, cristal_roto: bool, ya_cambio_atuendo: bool) -> StringName:
	if dada or cristal_roto:
		return &""
	if not en_camara or sobre_arcano:
		return &""
	transcurrido += delta
	if transcurrido < segundos:
		return &""
	dada = true
	return PISTA_FIJAR if ya_cambio_atuendo else PISTA_ATUENDO


## Empieza de nuevo (las cuentas no se guardan: al recargar, si sigue haciendo falta, se cuenta otra vez).
func reiniciar() -> void:
	transcurrido = 0.0
	dada = false


## ¿Algún `ConjuntoArcano` (grupo `&"arcanos"`) dice que `quien` lo pisa? Hoy no existe ninguno (tarea `vista-arcana`): nunca para la cuenta.
static func pisa_arcano(arbol: SceneTree, quien: Node3D) -> bool:
	for n in arbol.get_nodes_in_group(&"arcanos"):
		if n.has_method(&"pisa") and n.call(&"pisa", quien):
			return true
	return false
