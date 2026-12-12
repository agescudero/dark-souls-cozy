extends "res://pruebas/prueba.gd"
## Estatua de la diosa (EstatuaDiosa, tarea estatua-diosa): qué trae el modelo y sus dos estados.

const ESCENA := "res://escenas/estatua_diosa.tscn"


func _poner() -> EstatuaDiosa:
	var e := (load(ESCENA) as PackedScene).instantiate() as EstatuaDiosa
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():  # la batería corre antes del primer fotograma
		e.request_ready()
		e._ready()
	return e


func _cuantos(e: EstatuaDiosa, tipo: String) -> int:
	return e.find_children("*", tipo, true, false).size()


func prueba_modelo() -> void:
	var e := _poner()
	for v in EstatuaDiosa.VACIOS:
		comprobar(e.find_child(String(v), true, false) is Node3D, "el modelo trae el vacío «%s»" % v)
	var alta := e.find_child("llama_alta", true, false) as Node3D
	var baja := e.find_child("llama_baja", true, false) as Node3D
	comprobar(alta.position.y > 3.0 and baja.position.y < 2.3, "una antorcha en alto y otra baja",
			"%.2f y %.2f m" % [alta.position.y, baja.position.y])
	var tris := 0
	for n: Node in e.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		comprobar(mi.material_override is ShaderMaterial, "%s es de piedra tallada" % mi.name)
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(i)
			tris += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			comprobar(a[Mesh.ARRAY_COLOR] != null, "%s trae la oclusión en el color de sus vértices" % mi.name)
	comprobar(tris > 1000 and tris < 8000, "menos de 8.000 triángulos", str(tris))
	iguales(e.collision_layer, Capas.ESCENARIO, "choca como el escenario")
	comprobar(not e.has_method(&"recibir_golpe"), "no es golpeable")
	e.free()


func prueba_estados() -> void:
	var e := _poner()
	comprobar(not e.encendida, "nace apagada")
	iguales(_cuantos(e, "Light3D") + _cuantos(e, "CPUParticles3D"), 0, "apagada: ni luces ni chispas")
	for i in 5:
		e.encendida = true
		e.encendida = true
		iguales(_cuantos(e, "OmniLight3D"), 2, "encendida (vez %d): dos luces" % (i + 1))
		iguales(_cuantos(e, "CPUParticles3D"), 2, "encendida (vez %d): dos llamas" % (i + 1))
		for v in EstatuaDiosa.VACIOS:
			iguales(e.find_child(String(v), true, false).get_child_count(), 1, "una llama en «%s»" % v)
		for n: Node in e.find_children("*", "OmniLight3D", true, false):
			var l := n as OmniLight3D
			comprobar(l.light_color == Color.WHITE and not l.shadow_enabled, "luz blanca y sin sombras")
		for n: Node in e.find_children("*", "", true, false):
			if n.is_in_group(&"llamas_esperanza"):
				comprobar(false, "sus llamas no son llamitas que se recogen", String(n.name))
		e.encendida = false
		iguales(_cuantos(e, "Light3D") + _cuantos(e, "CPUParticles3D"), 0, "apagada (vez %d): no queda nada" % (i + 1))
	e.free()
