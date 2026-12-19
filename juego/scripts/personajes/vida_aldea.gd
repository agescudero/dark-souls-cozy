class_name VidaAldea
extends Node
## Reparte los puestos de un poblado entre sus aldeanos (reservas) y empareja a los que quieren charlar. Es un nodo de
## la escena, no un autoload: lo busca cada aldeano por el grupo «vida_aldea». Las reglas puras están en `PlanRutina`.

var _reservas := {}  ## Puesto (instancia) → Array de aldeanos que lo ocupan
var _en_charla: Array[Aldeano] = []


func _ready() -> void:
	add_to_group(&"vida_aldea")


## Cuántos puestos libres hay de cada tipo (para `PlanRutina.elegir`).
func libres_por_tipo() -> Dictionary:
	var libres := {}
	for n: Node in get_tree().get_nodes_in_group(&"puestos"):
		var p := n as Puesto
		libres[p.tipo] = int(libres.get(p.tipo, 0)) + PlanRutina.libres_de(_reservas, p, p.aforo)
	return libres


## Reserva el puesto libre más cercano del tipo a `aldeano`; null si no hay. Quien ya tenía uno lo suelta antes.
func reservar(tipo: StringName, aldeano: Aldeano) -> Puesto:
	liberar(aldeano)
	var mejor: Puesto = null
	var mejor_dist := INF
	for n: Node in get_tree().get_nodes_in_group(&"puestos"):
		var p := n as Puesto
		if p.tipo != tipo or PlanRutina.libres_de(_reservas, p, p.aforo) <= 0:
			continue
		var d := p.global_position.distance_to(aldeano.global_position)
		if d < mejor_dist:
			mejor_dist = d
			mejor = p
	if mejor and PlanRutina.reservar(_reservas, mejor, mejor.aforo, aldeano):
		return mejor
	return null


## Suelta el puesto y la charla de `aldeano` (al acabar, huir o morir).
func liberar(aldeano: Aldeano) -> void:
	PlanRutina.liberar(_reservas, aldeano)
	_en_charla.erase(aldeano)


## Busca a alguien libre cerca con quien charlar y, si lo hay, los marca a los dos. Devuelve la pareja o null.
func buscar_pareja(aldeano: Aldeano) -> Aldeano:
	var candidatos: Array[Aldeano] = []
	var posiciones: Array[Vector2] = []
	var libres: Array[bool] = []
	for n: Node in get_tree().get_nodes_in_group(&"aldeanos"):
		var a := n as Aldeano
		if a == aldeano or not a.esta_vivo() or a.hostil:
			continue
		candidatos.append(a)
		posiciones.append(Vector2(a.global_position.x, a.global_position.z))
		libres.append(a.puede_charlar() and not (a in _en_charla))
	var i := PlanRutina.buscar_pareja(Vector2(aldeano.global_position.x, aldeano.global_position.z), posiciones, libres)
	if i < 0:
		return null
	_en_charla.append(aldeano)
	_en_charla.append(candidatos[i])
	return candidatos[i]
