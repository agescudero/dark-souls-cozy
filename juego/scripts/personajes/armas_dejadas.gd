class_name ArmasDejadas
extends Node3D
## Las manos libres de un esqueleto para los gestos sin armas (`jugar_tabas*`, `tocar_cuerno`): `dejar()` esconde lo que
## lleva en las manos y lo pone en el suelo a su lado (atrezo_esqueleto_v1); `tomar()` se lo devuelve. El escudo solo sale
## si lo lleva. Se añade como hijo del esqueleto.

const ATREZO := "res://arte/esqueleto/atrezo_esqueleto_v1.glb"

var dejadas := false
var _e: Esqueleto
var _suelo: Node3D
var _escondidas: Array[MeshInstance3D] = []


func _ready() -> void:
	_e = get_parent() as Esqueleto
	_suelo = (load(ATREZO) as PackedScene).instantiate() as Node3D
	_suelo.top_level = true  # se queda donde se dejó aunque el esqueleto se mueva
	_suelo.visible = false
	add_child(_suelo)
	(_suelo.find_child("cuerno", true, false) as Node3D).visible = false
	(_suelo.find_child("escudo_apoyado", true, false) as Node3D).visible = _e.con_escudo


## Las deja donde está ahora, mirando hacia donde mira.
func dejar() -> void:
	if dejadas:
		return
	dejadas = true
	for mano: String in ["mano_R", "mano_L"]:
		for n: Node in _e.modelo.find_child(mano, true, false).find_children("*", "MeshInstance3D", true, false):
			var m := n as MeshInstance3D
			if m.is_visible_in_tree():  # el cuerno, aún oculto en la mano, no es un arma suya
				m.visible = false
				_escondidas.append(m)
	_suelo.global_transform = _e.modelo.global_transform
	_suelo.reset_physics_interpolation()
	_suelo.visible = true


func tomar() -> void:
	if not dejadas:
		return
	dejadas = false
	for m in _escondidas:
		m.visible = true
	_escondidas.clear()
	_suelo.visible = false


## Una copia suelta de la pieza «cuerno» (origen en el punto de agarre): la del poste y la de la mano son la misma.
static func cuerno() -> Node3D:
	var atrezo := (load(ATREZO) as PackedScene).instantiate() as Node3D
	var pieza := atrezo.find_child("cuerno", true, false) as Node3D
	pieza.get_parent().remove_child(pieza)
	pieza.owner = null
	pieza.transform = Transform3D.IDENTITY
	atrezo.free()
	return pieza
