class_name MontonHuesos
extends Node3D
## Un montón de huesos (tarea t5-ejercito): los de un esqueleto al que venció el caído de la explanada. Son piezas del
## propio modelo del esqueleto (cráneo, brazos y piernas) tiradas por el suelo, más viejas y sin luz en los ojos. Decorado: sin colisión, sin IA
## y sin nada que golpear.

const MODELO := "res://arte/esqueleto_sin_escudo/esqueleto_sin_escudo_v1_animado.glb"
## [pivote del modelo, x, z, giro en Y, tumbado en X, tumbado en Z] de cada pieza.
const PIEZAS := [
	[&"cabeza", 0.02, 0.0, 0.6, -0.25, 1.1],
	[&"hombro_R", -0.5, 0.22, 2.1, 1.5, 0.9],
	[&"hombro_L", 0.55, -0.18, -0.9, 1.6, -1.2],
	[&"pierna_R", -0.3, -0.42, 1.2, 1.57, 0.4],
	[&"pierna_L", 0.22, 0.46, -2.4, 1.57, -0.5],
	[&"pierna_R", 0.18, -0.34, -0.5, 1.4, -1.0],
	[&"hombro_L", -0.2, 0.36, 0.2, 1.7, 0.6],
	[&"hombro_R", 0.3, 0.14, 3.0, 1.5, 1.8],
	[&"pierna_L", -0.4, -0.05, 2.6, 1.6, 1.3],
]
const BRILLO := 0.6  ## del hueso respecto al de un esqueleto en pie: viejo, pero todavía hueso


func _ready() -> void:
	var modelo := (load(MODELO) as PackedScene).instantiate() as Node3D
	for p: Array in PIEZAS:
		var pivote := modelo.find_child(p[0], true, false) as Node3D
		if pivote:
			add_child(_pieza(pivote, p))
	modelo.free()


## Las mallas rígidas del pivote (sin lo que cuelga de la mano), tumbadas y apoyadas en el suelo.
func _pieza(pivote: Node3D, p: Array) -> Node3D:
	var pieza := Node3D.new()
	pieza.name = p[0]
	_copiar(pivote, Transform3D.IDENTITY, pieza)
	var giro := Basis(Vector3.UP, p[3]) * Basis(Vector3.RIGHT, p[4]) * Basis(Vector3.BACK, p[5])
	# Por vértices y no por cajas: girada, la caja de un cráneo queda holgada y lo dejaría flotando.
	var minimo := Vector3.INF
	var maximo := -Vector3.INF
	for n: Node in pieza.get_children():
		var mi := n as MeshInstance3D
		for v: Vector3 in mi.mesh.get_faces():
			var q := giro * (mi.transform * v)
			minimo = minimo.min(q)
			maximo = maximo.max(q)
	var centro := (minimo + maximo) * 0.5
	pieza.transform = Transform3D(giro, Vector3((p[1] as float) - centro.x, -minimo.y, (p[2] as float) - centro.z))
	return pieza


func _copiar(nodo: Node3D, desde: Transform3D, destino: Node3D) -> void:
	for n: Node in nodo.get_children():
		var hijo := n as Node3D
		if not hijo or String(hijo.name).begins_with("mano"):
			continue
		var t := desde * hijo.transform
		var mi := hijo as MeshInstance3D
		if mi and mi.mesh and mi.skin == null:
			var copia := MeshInstance3D.new()
			copia.mesh = mi.mesh
			copia.transform = t
			for i in mi.mesh.get_surface_count():
				var original := mi.get_active_material(i)
				if original:
					copia.set_surface_override_material(i, Recursos.obtener(
							StringName("hueso_%d" % original.get_instance_id()), _viejo.bind(original)) as Material)
			destino.add_child(copia)
		_copiar(hijo, t, destino)


static func _viejo(original: Material) -> Material:
	var m := original.duplicate() as Material
	if m is BaseMaterial3D:
		var bm := m as BaseMaterial3D
		bm.albedo_color = Color(bm.albedo_color * BRILLO, bm.albedo_color.a)
		bm.emission_enabled = false  # las cuencas, apagadas
	return m
