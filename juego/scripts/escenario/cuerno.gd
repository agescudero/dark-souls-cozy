class_name Cuerno
extends Node3D
## El cuerno de alarma (tarea t5-tabas-vigia): un poste con un cuerno de hueso colgado. Al sonar alza a la vez a los
## dormidos de «alza». Suena una sola vez hasta que se repone. Reutilizable en cualquier zona: quien lo coloca le da su
## lista; quien lo toca (Vigia) llama a sonar(). Frente: +Z.

signal cuerno_tocado

const ALTO_POSTE := 1.5
const MADERA := Color(0.29, 0.2, 0.13)

var alza: Array[Enemigo] = []
var sonado := false
var pieza: Node3D  ## el cuerno colgado del poste


func _ready() -> void:
	add_child(DecoradoTutorial._tronco("Poste", 0.08, ALTO_POSTE, Transform3D(Basis(Vector3.BACK, 0.03), Vector3(0, ALTO_POSTE * 0.5, 0))))
	add_child(DecoradoTutorial._tronco("Brazo", 0.05, 0.62,
			Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.22, ALTO_POSTE - 0.08, 0))))
	_colgar_cuerno()
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(0.14, ALTO_POSTE, 0.14)
	forma.shape = caja
	forma.position.y = ALTO_POSTE * 0.5
	cuerpo.add_child(forma)
	add_child(cuerpo)


func sonar() -> void:
	if sonado:
		return
	sonado = true
	Sonidos.reproducir(&"cuerno_vigia", global_position, 3.0)
	cuerno_tocado.emit()
	for e in alza:
		if is_instance_valid(e):
			e.alzarse()


func reponer() -> void:
	sonado = false


## El cuerno del atrezo (el mismo que se lleva a la boca quien lo toca), colgando del brazo por una cuerda.
func _colgar_cuerno() -> void:
	pieza = ArmasDejadas.cuerno()
	pieza.position = Vector3(0.42, ALTO_POSTE - 0.34, 0)
	pieza.rotation.y = PI * 0.5  # la curva, a la vista
	add_child(pieza)
	_pieza(&"cuerno_cuerda", _caja.bind(Vector3(0.025, 0.16, 0.025)), MADERA.darkened(0.4),
			Vector3(0.42, ALTO_POSTE - 0.15, 0))


func descolgar() -> void:
	pieza.visible = false


func colgar() -> void:
	pieza.visible = true


func _pieza(clave: StringName, crear: Callable, color: Color, donde: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Recursos.obtener(clave, crear)
	m.material_override = Recursos.obtener(StringName("cuerno_mat_%s" % color.to_html()), _material.bind(color))
	m.position = donde
	add_child(m)
	return m


static func _caja(medidas: Vector3) -> BoxMesh:
	var c := BoxMesh.new()
	c.size = medidas
	return c


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	return m
