extends "res://pruebas/prueba.gd"
## Kit de arquitectura drazga (KitDrazgo, tarea kit-drazgo): que cada pieza carga, cabe en su planta y su altura, choca
## como dice el catálogo y desvanece lo que tapa al caballero.

const TODAS: Array[StringName] = [&"muro_alto_4", &"muro_alto_2", &"muro_bajo_4", &"muro_bajo_2", &"muro_roto",
		&"contrafuerte", &"columna", &"columna_rota", &"columna_caida", &"arco", &"peldano_4", &"peldano_2", &"losa_a",
		&"losa_b", &"losa_c", &"pretil_2", &"hornacina", &"panel_relieve", &"brasero", &"puerta_marco", &"puerta_losa",
		&"muro_monumental_4", &"muro_monumental_2", &"grabado_g1_ofrenda", &"grabado_g2_vigilia",
		&"grabado_g3_diosa_luna", &"grabado_g4_sombra", &"grabado_g5_ultima_llama", &"circulo_ritual",
		&"contrafuerte_monumental", &"media_columna", &"pila_ritual"]
## Las que se pisan o van pintadas sobre una rampa.
const SIN_CHOQUE: Array[StringName] = [&"peldano_4", &"peldano_2", &"losa_a", &"losa_b", &"losa_c",
		&"grabado_g1_ofrenda", &"grabado_g2_vigilia", &"grabado_g3_diosa_luna", &"grabado_g4_sombra",
		&"grabado_g5_ultima_llama", &"circulo_ritual"]
## Cada grabado: en qué muro encaja y el campo liso que lo recibe (ancho, alto, base), en metros.
const GRABADO_EN := {
	&"grabado_g1_ofrenda": [&"muro_monumental_4", Vector3(3.2, 2.0, 0.95)],
	&"grabado_g2_vigilia": [&"muro_monumental_4", Vector3(3.2, 2.0, 0.95)],
	&"grabado_g3_diosa_luna": [&"muro_monumental_4", Vector3(3.2, 2.0, 0.95)],
	&"grabado_g4_sombra": [&"muro_monumental_2", Vector3(1.4, 2.4, 0.95)],
	&"grabado_g5_ultima_llama": [&"muro_monumental_2", Vector3(1.4, 2.4, 0.95)],
}
const CARA_MURO := 0.43  ## m: hasta dónde llega por delante la piedra que rodea al campo
## Los colmillos, el hierro y los adornos claros pueden sobresalir de la planta; la piedra, no.
const ADORNOS: Array[String] = ["drazgo_claro", "drazgo_hierro"]
const HOLGURA := 0.1  ## m: lo que la piedra tosca puede salirse de su planta


func prueba_catalogo() -> void:
	iguales(KitDrazgo.PIEZAS.size(), TODAS.size(), "el catálogo tiene las piezas del SPEC")
	for id in TODAS:
		comprobar(KitDrazgo.PIEZAS.has(id), "falta «%s» en el catálogo" % id)
		comprobar(ResourceLoader.exists(KitDrazgo.RUTA % id), "falta el modelo de «%s»" % id)


func prueba_medidas() -> void:
	for id in TODAS:
		var d: Dictionary = KitDrazgo.PIEZAS[id]
		var planta: Vector2 = d["planta"]
		var pieza := KitDrazgo.crear(id)
		var piedra := AABB()
		var todo := AABB()
		var tris := 0
		for mi in _mallas(pieza):
			var caja := mi.get_aabb()
			todo = caja if todo.size == Vector3.ZERO else todo.merge(caja)
			if not mi.mesh.surface_get_material(0).resource_name in ADORNOS:
				piedra = caja if piedra.size == Vector3.ZERO else piedra.merge(caja)
			tris += (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		comprobar(piedra.position.x >= -planta.x * 0.5 - HOLGURA and piedra.end.x <= planta.x * 0.5 + HOLGURA
				and piedra.position.z >= -planta.y * 0.5 - HOLGURA and piedra.end.z <= planta.y * 0.5 + HOLGURA,
				"%s cabe en su planta" % id, str(piedra))
		comprobar(todo.end.y <= float(d["alto"]) + 0.001, "%s no pasa de %.2f m" % [id, d["alto"]], str(todo.end.y))
		comprobar(todo.position.y > -0.15, "%s apoya en el suelo" % id, str(todo.position.y))
		comprobar(absf(piedra.get_center().x) < 0.15, "%s tiene el origen en el centro de su planta" % id,
				str(piedra.get_center()))
		comprobar(tris <= int(d["tris"]), "%s dentro de sus triángulos" % id, str(tris))
		pieza.free()


func prueba_choque() -> void:
	for id in TODAS:
		var d: Dictionary = KitDrazgo.PIEZAS[id]
		var planta: Vector2 = d["planta"]
		var pieza := KitDrazgo.crear(id)
		var cuerpos := pieza.find_children("*", "StaticBody3D", true, false)
		iguales(cuerpos.size(), 0 if id in SIN_CHOQUE else 1, "%s: cuerpos de choque" % id)
		for c: StaticBody3D in cuerpos:
			iguales(c.collision_layer, Capas.ESCENARIO, "%s choca como el escenario" % id)
			comprobar(c.get_child_count() > 0, "%s tiene formas" % id)
			for col: CollisionShape3D in c.get_children():
				comprobar(col.shape is BoxShape3D or col.shape is ConvexPolygonShape3D,
						"%s: caja o prisma, nunca cilindro" % id, col.shape.get_class())
				var caja := col.transform * col.shape.get_debug_mesh().get_aabb()
				comprobar(absf(caja.position.x) <= planta.x * 0.5 + 0.001 and absf(caja.end.x) <= planta.x * 0.5 + 0.001
						and absf(caja.position.z) <= planta.y * 0.5 + 0.001 and absf(caja.end.z) <= planta.y * 0.5 + 0.001,
						"%s: el choque cabe en la planta" % id, str(caja))
		pieza.free()


func prueba_acabado() -> void:
	for id in TODAS:
		var pieza := KitDrazgo.crear(id)
		for mi in _mallas(pieza):
			var mat := mi.material_override as ShaderMaterial
			comprobar(mat != null and mat.shader.code.contains("no_tapar_ocultar("),
					"%s/%s se desvanece si tapa al caballero" % [id, mi.name])
			comprobar(mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null, "%s/%s trae la oclusión" % [id, mi.name])
		pieza.free()


func prueba_grabados_encajan() -> void:
	for id: StringName in GRABADO_EN:
		var muro_id: StringName = GRABADO_EN[id][0]
		var campo: Vector3 = GRABADO_EN[id][1]
		var muro := KitDrazgo.crear(muro_id)
		var hueco := muro.find_child("Hueco", true, false) as Node3D
		comprobar(hueco != null, "%s trae el nodo «Hueco»" % muro_id)
		var grabado := KitDrazgo.crear(id)
		var caja := AABB()
		for mi in _mallas(grabado):
			caja = mi.get_aabb() if caja.size == Vector3.ZERO else caja.merge(mi.get_aabb())
		if hueco:
			caja.position += hueco.position
			casi(hueco.position.y, campo.z, "%s: el campo empieza a %.2f m del suelo" % [muro_id, campo.z])
			casi(hueco.position.x, 0.0, "%s: el Hueco está centrado" % muro_id)
		comprobar(caja.position.x >= -campo.x * 0.5 and caja.end.x <= campo.x * 0.5, "%s cabe a lo ancho del campo" % id,
				str(caja))
		comprobar(caja.position.y >= campo.z - 0.001 and caja.end.y <= campo.z + campo.y, "%s cabe a lo alto del campo" % id,
				str(caja))
		comprobar(hueco != null and caja.position.z >= hueco.position.z - 0.001 and caja.end.z <= CARA_MURO,
				"%s sale del fondo del campo sin pasar de la cara del muro" % id, str(caja))
		muro.free()
		grabado.free()


func prueba_nodos_para_el_nivel() -> void:
	for par: Array in [[&"panel_relieve", "Hueco"], [&"brasero", "Fuego"], [&"muro_monumental_4", "Hueco"],
			[&"muro_monumental_2", "Hueco"], [&"pila_ritual", "Fuego"]]:
		var pieza := KitDrazgo.crear(par[0])
		comprobar(pieza.find_child(par[1], true, false) is Node3D, "%s trae el nodo «%s»" % par)
		pieza.free()


func _mallas(pieza: Node3D) -> Array[MeshInstance3D]:
	var mallas: Array[MeshInstance3D] = []
	for n: Node in pieza.find_children("*", "MeshInstance3D", true, false):
		mallas.append(n as MeshInstance3D)
	return mallas


func prueba_muestra_con_f6() -> void:
	var arranque := preload("res://scripts/nucleo/arranque.gd")
	var menu := arranque.escena_inicial(PackedStringArray())
	comprobar(arranque.se_queda(arranque.ESCENA_MUESTRA, menu), "la muestra abierta suelta no salta al menú")
	comprobar(not arranque.se_queda(arranque.ESCENA_DEMO, menu), "las demás escenas, como antes")
