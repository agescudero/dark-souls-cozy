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


# --- Las variantes de Elanda (tarea estatua-elanda-variantes) ----------------------------------------

const MUSGO := "res://escenas/estatua_elanda_musgo.tscn"
const ROTA := "res://escenas/estatua_elanda_rota.tscn"
const ROSTRO := Vector3(0.0, 2.60, -0.03)  ## centro de la cabeza en la estatua entera (ejes de Godot)


func _colocar(escena: String) -> Node3D:
	var e := (load(escena) as PackedScene).instantiate() as Node3D
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():
		e.request_ready()
		e._ready()
	return e


func _mallas(e: Node) -> Array[Node]:
	return e.find_children("*", "MeshInstance3D", true, false)


func _triangulos(e: Node) -> int:
	var tris := 0
	for n in _mallas(e):
		var malla := (n as MeshInstance3D).mesh
		for i in malla.get_surface_count():
			tris += (malla.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return tris


func _caja_de(e: Node3D, nombres: Array) -> AABB:
	var caja := AABB()
	for n in _mallas(e):
		if nombres.is_empty() or nombres.has(String(n.name)):
			var mi := n as MeshInstance3D
			var a := e.global_transform.affine_inverse() * mi.global_transform * mi.mesh.get_aabb()
			caja = a if caja.size == Vector3.ZERO else caja.merge(a)
	return caja


## El mayor valor de la máscara de musgo (verde) entre los vértices de una malla que cumplen «donde».
func _musgo_max(mi: MeshInstance3D, donde: Callable) -> float:
	var maximo := 0.0
	for i in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(i)
		var vertices := a[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var colores := a[Mesh.ARRAY_COLOR] as PackedColorArray
		for v in vertices.size():
			if donde.call(vertices[v]):
				maximo = maxf(maximo, colores[v].g)
	return maximo


func _param(mi: Node, nombre: StringName) -> Variant:
	return ((mi as MeshInstance3D).material_override as ShaderMaterial).get_shader_parameter(nombre)


func prueba_musgo() -> void:
	var e := _colocar(MUSGO)
	var original := _poner()
	comprobar(_triangulos(e) <= 22000, "musgo: 22.000 triángulos como mucho", str(_triangulos(e)))
	var a := _caja_de(e, ["pedestal", "figura"])
	var b := _caja_de(original, ["pedestal", "figura"])
	comprobar(a.position.distance_to(b.position) < 0.06 and a.end.distance_to(b.end) < 0.06,
			"musgo: la piedra mide lo que la original", "%s frente a %s" % [a, b])
	for nombre: StringName in EstatuaDiosa.PLANTAS:
		var planta := e.find_child(String(nombre), true, false) as MeshInstance3D
		comprobar(planta != null and (planta.material_override as ShaderMaterial).shader == EstatuaDiosa.LISO,
				"musgo: trae «%s», de color liso y sin piedra" % nombre)
		if planta == null:
			continue
		var caja := _caja_de(e, [String(nombre)])
		comprobar(maxf(-caja.position.x, caja.end.x) < 1.45 and maxf(-caja.position.z, caja.end.z) < 1.15,
				"musgo: «%s» no se desparrama" % nombre, str(caja))
		for i in planta.mesh.get_surface_count():
			var cerca := 9.0
			for v: Vector3 in planta.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
				cerca = minf(cerca, v.distance_to(ROSTRO))
			comprobar(cerca > 0.22, "musgo: «%s» no tapa el rostro" % nombre, "%.2f m" % cerca)
	# Invadida: las plantas trepan hasta arriba, no se quedan en el pedestal.
	comprobar(_caja_de(e, ["hiedra", "hiedra_clara"]).end.y > 2.8, "musgo: la hiedra llega a lo alto del ala")
	comprobar(float(_param(e.find_child("figura", true, false), &"musgo_pintado")) > 1.0, "musgo: cubre de más")
	var rostro := func(v: Vector3) -> bool: return v.distance_to(ROSTRO) < 0.22
	casi(_musgo_max(e.find_child("figura", true, false), rostro), 0.0, "musgo: nada de musgo en el rostro", 0.01)
	casi(_musgo_max(e.find_child("sombra", true, false), func(_v: Vector3) -> bool: return true), 0.0,
			"musgo: nada en las sombras de la cara", 0.01)
	comprobar(_musgo_max(e.find_child("figura", true, false), func(v: Vector3) -> bool: return v.y > 2.15 and v.y < 2.4) > 0.8,
			"musgo: en los hombros")
	for v in EstatuaDiosa.VACIOS:
		comprobar(e.find_child(String(v), true, false) is Node3D, "musgo: conserva «%s»" % v)
	comprobar(not (e as EstatuaDiosa).encendida, "musgo: antorchas apagadas")
	var piedra := e.find_child("figura", true, false)
	var vieja := original.find_child("figura", true, false)
	iguales(_param(vieja, &"musgo_pintado"), 0.0, "la original no pinta musgo")
	iguales(_param(vieja, &"grietas_extra"), 0.0, "la original no gana grietas")
	iguales(_param(vieja, &"color_claro"), EstatuaDiosa.COLOR_CLARO, "la original conserva su tono")
	comprobar((_param(piedra, &"color_claro") as Color).v < EstatuaDiosa.COLOR_CLARO.v, "musgo: piedra más oscura")
	e.free()
	original.free()


func prueba_rota() -> void:
	var e := _colocar(ROTA) as EstatuaRota
	comprobar(_triangulos(e) <= 10000, "rota: 10.000 triángulos como mucho", str(_triangulos(e)))
	var pie := _caja_de(e, ["pedestal", "figura"])
	comprobar(pie.end.y > 3.0 and pie.end.y < 3.2, "rota: la antorcha alta sigue alzada", "%.2f m" % pie.end.y)
	var alta := e.find_child("llama_alta", true, false) as Node3D
	comprobar(alta != null and alta.get_parent().name != &"trozo_brazo" and alta.global_position.y > 3.0,
			"rota: la llama alta sigue en su sitio")
	var baja := e.find_child("llama_baja", true, false)
	comprobar(baja != null and baja.get_parent().name == &"trozo_brazo", "rota: la llama baja va en el brazo caído")
	for nombre in EstatuaRota.TROZOS:
		var malla := e.find_child(String(nombre), true, false) as MeshInstance3D
		comprobar(malla != null, "rota: trae «%s»" % nombre)
		if malla == null:
			continue
		var caja := _caja_de(e, [String(nombre)])
		comprobar(caja.position.y > -0.05 and caja.position.y < 0.005, "%s apoya en el suelo" % nombre,
				"%.3f m" % caja.position.y)
		comprobar(Vector2(malla.position.x, malla.position.z).length() < 2.2, "%s, cerca del pedestal" % nombre)
		comprobar(float(_param(malla, &"musgo_hasta")) < 0.0, "%s: sin musgo por altura, que taparía la cara" % nombre)
		var suelto := e.trozo(nombre)
		comprobar(suelto.get_child(0) is MeshInstance3D and (suelto.get_child(0) as Node3D).position == Vector3.ZERO,
				"%s suelto se coloca desde su apoyo" % nombre)
		comprobar((suelto.get_child(0) as MeshInstance3D).material_override == malla.material_override,
				"%s suelto lleva su material" % nombre)
		iguales(_cuantos_de(suelto, "CollisionShape3D"), 1 if EstatuaRota.SOLIDOS.has(nombre) else 0,
				"%s suelto: choque solo si abulta" % nombre)
		if nombre == &"trozo_brazo":
			comprobar(suelto.find_child("llama_baja", true, false) != null, "el brazo suelto conserva su llama")
		suelto.free()
	casi(_musgo_max(e.find_child("trozo_cabeza_sombra", true, false), func(_v: Vector3) -> bool: return true), 0.0,
			"rota: sin musgo en la cara caída", 0.01)
	iguales(_cuantos_de(e, "CollisionShape3D"), 3, "rota: chocan el tronco, la cabeza y el torso")
	iguales(e.collision_layer, Capas.ESCENARIO, "rota: choca como el escenario")
	comprobar(not e.has_method(&"recibir_golpe"), "rota: no es golpeable")
	e.free()


func prueba_rota_sin_trozos() -> void:
	var e := (load(ROTA) as PackedScene).instantiate() as EstatuaRota
	e.con_trozos = false
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():
		e.request_ready()
		e._ready()
	for nombre in EstatuaRota.TROZOS:
		comprobar(e.find_child(String(nombre), true, false) == null, "sin trozos: no está «%s»" % nombre)
	iguales(_cuantos_de(e, "CollisionShape3D"), 1, "sin trozos: solo choca el tronco")
	var suelto := e.trozo(&"trozo_cabeza")
	comprobar(suelto != null, "sin trozos puestos, se pueden pedir igual")
	suelto.free()
	e.free()


func _cuantos_de(n: Node, tipo: String) -> int:
	return n.find_children("*", tipo, true, false).size()
