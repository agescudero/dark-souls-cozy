extends "res://pruebas/prueba.gd"
## Kit de arquitectura drazga (KitDrazgo, tarea kit-drazgo): que cada pieza carga, cabe en su planta y su altura, choca
## como dice el catálogo y desvanece lo que tapa al caballero.

const TODAS: Array[StringName] = [&"muro_alto_4", &"muro_alto_2", &"muro_bajo_4", &"muro_bajo_2", &"muro_roto",
		&"contrafuerte", &"columna", &"columna_rota", &"columna_caida", &"arco", &"peldano_4", &"peldano_2", &"losa_a",
		&"losa_b", &"losa_c", &"pretil_2", &"hornacina", &"panel_relieve", &"brasero", &"puerta_marco", &"puerta_losa",
		&"muro_monumental_4", &"muro_monumental_2", &"grabado_g1_ofrenda", &"grabado_g2_vigilia",
		&"grabado_g3_diosa_luna", &"grabado_g4_sombra", &"grabado_g5_ultima_llama", &"circulo_ritual",
		&"contrafuerte_monumental", &"media_columna", &"pila_ritual", &"cristal_drazgo", &"pedestal_alto",
		&"puerta_losa_grande", &"relieve_baston", &"balaustrada_entera_2", &"balaustrada_huecos_2", &"balaustrada_caida_2"]
## Las que se pisan o van pintadas sobre una rampa.
const SIN_CHOQUE: Array[StringName] = [&"peldano_4", &"peldano_2", &"losa_a", &"losa_b", &"losa_c",
		&"grabado_g1_ofrenda", &"grabado_g2_vigilia", &"grabado_g3_diosa_luna", &"grabado_g4_sombra",
		&"grabado_g5_ultima_llama", &"circulo_ritual", &"cristal_drazgo", &"relieve_baston", &"balaustrada_caida_2"]
## Cuerpos de choque de las que tienen más de uno (el marco de la puerta grande y, aparte, su losa).
const CUERPOS := {&"puerta_losa_grande": 2}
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
			var caja := _caja_en(pieza, mi)
			todo = caja if todo.size == Vector3.ZERO else todo.merge(caja)
			if not mi.mesh.surface_get_material(0).resource_name in ADORNOS:
				piedra = caja if piedra.size == Vector3.ZERO else piedra.merge(caja)
			tris += (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		comprobar(piedra.position.x >= -planta.x * 0.5 - HOLGURA and piedra.end.x <= planta.x * 0.5 + HOLGURA
				and piedra.position.z >= -planta.y * 0.5 - HOLGURA and piedra.end.z <= planta.y * 0.5 + HOLGURA,
				"%s cabe en su planta" % id, str(piedra))
		comprobar(todo.end.y <= float(d["alto"]) + 0.001, "%s no pasa de %.2f m" % [id, d["alto"]], str(todo.end.y))
		if d.get("centrado", false):
			comprobar(absf(todo.get_center().y) < 0.02, "%s tiene el origen en su centro" % id, str(todo))
		else:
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
		iguales(cuerpos.size(), 0 if id in SIN_CHOQUE else int(CUERPOS.get(id, 1)), "%s: cuerpos de choque" % id)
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


## Pedestal alto, cristal, puerta grande y relieve (kit-drazgo-sello).
func prueba_cristal() -> void:
	var pieza := KitDrazgo.crear(&"cristal_drazgo")
	var materiales := {}
	for mi in _mallas(pieza):
		materiales[mi.mesh.surface_get_material(0).resource_name] = mi
	comprobar(materiales.has("drazgo_cristal_nucleo") and materiales.has("drazgo_cristal_aristas"),
			"el cristal tiene el núcleo y las aristas en materiales separados", str(materiales.keys()))
	iguales(_mallas(pieza).size(), 2, "el cristal es dos mallas")
	var cobalto := {"drazgo_cristal_nucleo": Color("2a55ff"), "drazgo_cristal_aristas": Color("8fb0ff")}
	for nombre: String in cobalto:
		var m := KitDrazgo.material(nombre)
		comprobar((m.get_shader_parameter(&"color") as Color).is_equal_approx(cobalto[nombre]), "%s: su color" % nombre)
		comprobar((m.get_shader_parameter(&"emision") as Color).v > 0.5, "%s brilla" % nombre)
	pieza.free()
	for nombre: String in KitDrazgo.CRISTALES:  # nada blanco
		for c: Color in KitDrazgo.CRISTALES[nombre]:
			comprobar(minf(c.r, minf(c.g, c.b)) < 0.9, "%s no es blanco" % nombre, str(c))


func prueba_pedestal() -> void:
	var pieza := KitDrazgo.crear(&"pedestal_alto")
	var cristal := pieza.find_child("Cristal", true, false) as Node3D
	comprobar(cristal != null, "el pedestal trae el nodo «Cristal»")
	if cristal:
		casi(cristal.position.y, 3.6, "el cristal flota con el centro a 3,6 m")
		casi(cristal.position.y - 0.375, 3.225, "y su punta de abajo, a 3,225 m")
	var choque := pieza.find_child("Choque", true, false) as StaticBody3D
	var caja := false
	var prisma := false
	for col: CollisionShape3D in choque.get_children():
		if col.shape is BoxShape3D:
			caja = true
			casi((col.shape as BoxShape3D).size.y, 1.3, "el plinto mide 1,3 m (no se sube: el salto es de 1 m)")
		if col.shape is ConvexPolygonShape3D:
			prisma = true
			var pts := (col.shape as ConvexPolygonShape3D).points
			var alto := 0.0
			var radio := 0.0
			for p in pts:
				alto = maxf(alto, p.y)
				radio = maxf(radio, Vector2(p.x, p.z).length())
			casi(alto, 3.0, "la columna llega a 3,0 m")
			casi(radio, 0.35, "la columna tiene radio 0,35")
		comprobar(not col.shape is CylinderShape3D, "el pedestal no choca con cilindros")
	comprobar(caja and prisma, "el pedestal choca con el plinto y con la columna")
	pieza.free()


func prueba_puerta_grande() -> void:
	var pieza := KitDrazgo.crear(&"puerta_losa_grande")
	for nodo: String in ["Marco", "Losa", "SelloIzq", "SelloDer", "CentroSello"]:
		comprobar(pieza.find_child(nodo, true, false) is Node3D, "la puerta grande trae el nodo «%s»" % nodo)
	var izq := pieza.find_child("SelloIzq", true, false) as Node3D
	var der := pieza.find_child("SelloDer", true, false) as Node3D
	comprobar(izq != null and der != null and izq.get_parent() == der.get_parent() and izq.get_parent().name == &"Losa",
			"las dos mitades del sello cuelgan de la losa")
	if izq and der:
		casi(izq.position.y, 3.0, "el sello está centrado a 3,0 m de alto")
		casi(izq.position.x, 0.0, "el sello está centrado en la losa")
		var mi := izq.get_child(0) as MeshInstance3D
		var md := der.get_child(0) as MeshInstance3D
		comprobar(mi != null and md != null and mi.material_override != md.material_override,
				"cada mitad del sello tiene su propio material")
		comprobar(izq.get_child_count() > 0 and der.get_child_count() > 0, "cada mitad tiene su malla")
		var caja_i := _caja_en(pieza, mi)
		var caja_d := _caja_en(pieza, md)
		comprobar(caja_i.end.x <= caja_d.position.x, "las mitades están separadas por una rendija", "%s %s" % [caja_i, caja_d])
		casi(caja_d.end.x - caja_i.position.x, 1.64, "el sello mide 1,6 m de diámetro (más la rendija de 4 cm)", 0.02)
	var losa := pieza.find_child("ChoqueLosa", true, false) as StaticBody3D
	var marco := pieza.find_child("Choque", true, false) as StaticBody3D
	comprobar(losa != null and marco != null and losa != marco, "la losa choca aparte del marco")
	if losa:
		var caja := ((losa.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
		comprobar(caja.is_equal_approx(Vector3(6, 4.5, 0.8)), "la losa mide 6 × 4,5 × 0,8 m", str(caja))
	pieza.free()


func prueba_relieve_con_su_json() -> void:
	var texto := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/niveles/tutorial_04_relieve.json"))
	var datos: Variant = JSON.parse_string(texto)
	comprobar(datos is Dictionary, "tutorial_04_relieve.json se lee")
	if datos is Dictionary:
		var motivo: Dictionary = (datos["motivos"] as Array)[0]
		iguales(motivo["id"], "relieve_baston", "el motivo se llama relieve_baston")
		casi(float(motivo["ancho"]), 2.4, "el campo mide 2,4 m de ancho")
		casi(float(motivo["alto"]), 1.6, "y 1,6 m de alto")
		comprobar((motivo["capas"] as Array).size() >= 3, "el relieve tiene al menos tres capas")


## La caja de una malla en el marco de la pieza (sus nodos, como el sello, cuelgan desplazados).
func _caja_en(pieza: Node3D, mi: MeshInstance3D) -> AABB:
	var t := mi.transform
	var padre := mi.get_parent() as Node3D
	while padre != null and padre != pieza:
		t = padre.transform * t
		padre = padre.get_parent() as Node3D
	return t * mi.get_aabb()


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
