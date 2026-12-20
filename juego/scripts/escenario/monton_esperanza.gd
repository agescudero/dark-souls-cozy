class_name MontonEsperanza
extends RefCounted
## El montón de esperanza (tarea muerte-souls): lo que llevaba el caballero al caer, una llamita grande donde cayó.
## EstadoJuego guarda el registro (escena, posición, valor); aquí se pone o se quita el nodo para que coincida con él.
## Se llama al morir, al reaparecer y al arrancar el jugador. Con otra escena, el registro se descarta.

const GRUPO := &"montones"


## Pone el nodo del montón si el registro lo pide y falta, y quita los que sobren.
static func sincronizar(arbol: SceneTree) -> void:
	var escena := escena_actual(arbol)
	if not EstadoJuego.monton.is_empty() and not EstadoJuego.hay_monton_en(escena):
		EstadoJuego.descartar_monton()  # era de otra escena (menú → partida, «Continuará…» → demo)
	var existe := false
	for n: Node in arbol.get_nodes_in_group(GRUPO):
		var l := n as LlamaEsperanza
		if not l or l.is_queued_for_deletion():
			continue
		if EstadoJuego.hay_monton_en(escena) and l.valor == EstadoJuego.monton["valor"] and not existe \
				and l.global_position.distance_to(EstadoJuego.monton["posicion"]) < 0.05:
			existe = true
		else:
			l.queue_free()
	if existe or not EstadoJuego.hay_monton_en(escena):
		return
	var padre := arbol.get_first_node_in_group(&"nivel") as Node3D
	if not padre:
		padre = arbol.current_scene as Node3D
	if not padre:
		return
	var l := LlamaEsperanza.soltar_monton(padre, Vector3.ZERO, EstadoJuego.monton["valor"])
	l.global_position = EstadoJuego.monton["posicion"]


static func escena_actual(arbol: SceneTree) -> String:
	return arbol.current_scene.scene_file_path if arbol.current_scene else ""
