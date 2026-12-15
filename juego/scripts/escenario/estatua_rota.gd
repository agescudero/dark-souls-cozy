class_name EstatuaRota
extends StaticBody3D
## La estatua de Elanda partida por la cintura (tarea estatua-elanda-variantes): en pie quedan el pedestal y la figura
## hasta el cinturón; en el suelo, la cabeza, el torso, el brazo con la antorcha alta y el ala en dos. Solo decorativa.
## Cada trozo se puede pedir suelto con trozo() para colocarlo donde se quiera. Frente del modelo: +Z.

const MODELO := preload("res://arte/estatua_diosa/estatua_diosa_rota.glb")
const TROZOS: Array[StringName] = [&"trozo_cabeza", &"trozo_torso", &"trozo_brazo", &"trozo_ala_raiz",
		&"trozo_ala_punta"]
const SOLIDOS: Array[StringName] = [&"trozo_cabeza", &"trozo_torso"]  ## los demás son planos: se pisan sin engancharse
const HOLGURA := 0.85  ## la caja de un trozo, algo menor que su malla (no se choca con el aire de las esquinas)

@export var con_trozos := true  ## sin ellos queda solo el tronco (para colocarlos aparte con trozo())
@export_group("Piedra")
@export var tono := 0.8
@export var musgo_pintado := 1.0
@export var grietas_extra := 1.0


func _ready() -> void:
	EstatuaDiosa.vestir(self, tono, musgo_pintado, grietas_extra)
	for nombre in TROZOS:
		var malla := find_child(String(nombre), true, false) as MeshInstance3D
		if not con_trozos:
			malla.get_parent().remove_child(malla)
			malla.queue_free()
		elif SOLIDOS.has(nombre):
			add_child(_caja(malla, malla.position))


## Una copia suelta de un trozo, con su material y su choque, apoyada en su origen. «null» si no existe.
func trozo(nombre: StringName) -> Node3D:
	if not TROZOS.has(nombre):
		push_error("EstatuaRota: no hay ningún trozo «%s»" % nombre)
		return null
	var modelo := MODELO.instantiate()
	var malla := modelo.find_child(String(nombre), true, false) as MeshInstance3D
	malla.get_parent().remove_child(malla)
	_sin_dueno(malla)
	modelo.free()
	var cuerpo := StaticBody3D.new()
	cuerpo.name = String(nombre)
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	malla.position = Vector3.ZERO
	cuerpo.add_child(malla)
	EstatuaDiosa.vestir(malla, tono, musgo_pintado, grietas_extra)
	if SOLIDOS.has(nombre):
		cuerpo.add_child(_caja(malla, Vector3.ZERO))
	return cuerpo


static func _sin_dueno(nodo: Node) -> void:
	nodo.owner = null
	for hijo in nodo.get_children():
		_sin_dueno(hijo)


static func _caja(malla: MeshInstance3D, en: Vector3) -> CollisionShape3D:
	var aabb := malla.mesh.get_aabb()
	var forma := BoxShape3D.new()
	forma.size = aabb.size * HOLGURA
	var c := CollisionShape3D.new()
	c.name = "Caja_" + malla.name
	c.shape = forma
	c.position = en + aabb.get_center()
	return c
