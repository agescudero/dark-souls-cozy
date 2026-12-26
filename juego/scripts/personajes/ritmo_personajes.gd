class_name RitmoPersonajes
extends Node
## Abarata a los personajes que no se ven (tarea solo-lo-que-se-ve; reglas en ReglasActivacion): fuera de pantalla se
## animan a saltos y lejos se quedan quietos, sin física ni animación, donde estaban. Solo a quien se deja
## (Personaje.puede_abaratarse(): nunca en combate). Lo crean los niveles; recorre el grupo «personajes» antes que ellos.
## Solo devuelve lo que él quitó: un personaje parado por un guion sigue parado.

const HZ_FUERA := 8.0  ## Hz a los que se anima fuera de pantalla


func _init() -> void:
	name = "RitmoPersonajes"
	process_physics_priority = -99  # después de ActivacionTramos y antes que cualquiera


func _physics_process(_delta: float) -> void:
	var puntos := ActivacionTramos.puntos_de_vista(get_viewport())
	if puntos.is_empty():
		return
	for n: Node in get_tree().get_nodes_in_group(&"personajes"):
		var p := n as Personaje
		if p is Jugador or p.anim == null or not p.can_process():
			continue
		var q := Vector2(p.global_position.x, p.global_position.z)
		var d := INF
		for v in puntos:
			d = minf(d, v.distance_to(q))
		var combate := not p.puede_abaratarse()
		_aplicar(p, ReglasActivacion.ritmo(p.ritmo, d, not combate and p.en_pantalla(), combate))


func _aplicar(p: Personaje, nuevo: ReglasActivacion.Ritmo) -> void:
	if nuevo == ReglasActivacion.Ritmo.QUIETO:
		if p.is_physics_processing():  # también si un reinicio lo ha vuelto a encender estando lejos
			p.set_physics_process(false)
			p.anim.activar(false)
			p.ritmo = nuevo
		return
	if p.ritmo == ReglasActivacion.Ritmo.QUIETO:
		p.set_physics_process(true)
		p.anim.activar(true)
	p.ritmo = nuevo
	p.anim.intervalo = 1.0 / HZ_FUERA if nuevo == ReglasActivacion.Ritmo.REDUCIDO else 0.0
