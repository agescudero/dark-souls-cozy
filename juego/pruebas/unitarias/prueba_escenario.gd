extends "res://pruebas/prueba.gd"
## Mallas del escenario hechas por código (Geometria) y decorado que no debe estorbar (Decorado).


## La caja biselada mide lo pedido, está cerrada y todas sus caras miran hacia fuera.
func prueba_caja_biselada() -> void:
	var tam := Vector3(2.0, 0.5, 0.8)
	var m := Geometria.caja_biselada(tam, 0.06)
	var caja := m.get_aabb()
	comprobar(caja.size.is_equal_approx(tam) and caja.get_center().is_zero_approx(), "la caja biselada mide lo pedido",
			str(caja))
	_cerrada_y_hacia_fuera(m, "la caja biselada")


## La roca también: si una cara quedara del revés, se vería hueca (como pasó con la vasija).
func prueba_roca() -> void:
	for semilla: int in [1, 2, 3]:
		_cerrada_y_hacia_fuera(Geometria.roca(semilla), "la roca %d" % semilla)


## Los árboles con tronco (lo único del decorado que choca) están en rincones: a menos de 0,8 m de una esquina de su
## zona por dentro de los muros, lejos de por donde se pasa.
func prueba_arboles_en_rincones() -> void:
	for a: Array in Decorado.ARBOLES:
		var p: Vector2 = a[0]
		var cerca := INF
		for z: StringName in Nivel.ZONAS:
			var r := (Nivel.ZONAS[z] as Rect2).grow(-Decorado.GROSOR_MURO)
			for esquina: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
				cerca = minf(cerca, p.distance_to(esquina))
		comprobar(cerca < 0.8, "el árbol de %s está en un rincón" % p, "a %.2f m de la esquina más cercana" % cerca)


## Cada arista la comparten dos triángulos (malla cerrada) y cada triángulo, recorrido como lo dibuja Godot
## (sentido horario visto desde delante), tiene la cara delantera hacia fuera del centro.
func _cerrada_y_hacia_fuera(m: ArrayMesh, que: String) -> void:
	var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var aristas := {}
	var del_reves := 0
	var centro := m.get_aabb().get_center()
	for i in range(0, v.size(), 3):
		var t := [v[i], v[i + 1], v[i + 2]]
		var c := (v[i] + v[i + 1] + v[i + 2]) / 3.0
		# en sentido horario visto desde delante, este producto apunta hacia atrás: hacia dentro
		if (v[i + 1] - v[i]).cross(v[i + 2] - v[i]).dot(c - centro) > 0.0:
			del_reves += 1
		for k in 3:
			var a: Vector3 = t[k]
			var b: Vector3 = t[(k + 1) % 3]
			var clave := [_redondo(a), _redondo(b)]
			clave.sort()
			aristas[clave] = aristas.get(clave, 0) + 1
	var abiertas := 0
	for k: Array in aristas:
		if aristas[k] != 2:
			abiertas += 1
	iguales(del_reves, 0, "%s: ninguna cara del revés" % que)
	iguales(abiertas, 0, "%s: cerrada (cada arista entre dos caras)" % que)


func _redondo(p: Vector3) -> String:
	return str((p * 1000.0).round())


## Todos los modelos importados llevan el acabado (arte/importar_personaje.gd): grano, poro y relieve en cada
## material que no brilla, y los «*_vacio» sin luz. Si un .glb nuevo se importa sin «import_script/path», saldría
## liso y de plástico.
func prueba_modelos_con_acabado() -> void:
	var modelos := _glbs("res://arte/")
	comprobar(modelos.size() >= 8, "hay modelos que revisar", "%d" % modelos.size())
	for ruta in modelos:
		var escena := (load(ruta) as PackedScene).instantiate()
		var lisos: Array[String] = []
		for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
				if not mat or mat.emission_enabled:
					continue
				if mat.resource_name.ends_with("_vacio"):  # hueco negro: sin luz en vez de grano
					if mat.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
						lisos.append(mat.resource_name)
				elif not (mat.albedo_texture and mat.detail_enabled and mat.normal_enabled):
					lisos.append(mat.resource_name)
		escena.free()
		comprobar(lisos.is_empty(), "%s lleva el acabado en todos sus materiales" % ruta.get_file(), ", ".join(lisos))


func _glbs(carpeta: String) -> Array[String]:
	var r: Array[String] = []
	for f in DirAccess.get_files_at(carpeta):
		if f.ends_with(".glb"):
			r.append(carpeta + f)
	for d in DirAccess.get_directories_at(carpeta):
		r.append_array(_glbs(carpeta + d + "/"))
	return r


## Interactuable (tutorial-v1): se elige el más cercano dentro de su radio que esté delante del caballero.
func prueba_elegir_interactuable() -> void:
	var r := Medidas.radio(3)
	casi(r, 1.75, "el radio de interacción es radio 3 = 1,75 m")
	var radios := PackedFloat32Array([r, r, r])
	var frente := Vector3(0, 0, 1)
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, 1.0), Vector3(0, 0, 1.5),
			Vector3(0.3, 0, 0.6)]), radios), 2, "gana el más cercano que está delante")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, -0.5), Vector3(0, 0, 1.6),
			Vector3(1.0, 0, 0)]), radios), 1, "lo de detrás y lo de al lado no cuentan, aunque estén más cerca")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, 1.8)]),
			PackedFloat32Array([r])), -1, "fuera del radio, nada")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 1.2, 1.0)]),
			PackedFloat32Array([r])), 0, "la altura no cuenta: se mide en el suelo")


## Zonas pobladas (tarea guardar-armas): donde hay NPC no hostiles. En la demo, la aldea, la sala del trono y el poblado Rume; el
## resto de zonas y los pasillos, no. El tutorial no tiene ninguna (lo declara cada nivel, no los rectángulos de la demo).
func prueba_zonas_pobladas() -> void:
	comprobar(Nivel.es_poblada(&"aldea") and Nivel.es_poblada(&"trono") and Nivel.es_poblada(&"poblado_rume"),
			"la aldea, la sala del trono y el poblado Rume son pobladas")
	for z: StringName in [&"inicio", &"ruinas", &"arena", &""]:
		comprobar(not Nivel.es_poblada(z), "«%s» no es poblada" % z)
	var demo := Nivel.new()
	var centro_aldea := (Nivel.ZONAS[&"aldea"] as Rect2).get_center()
	var centro_ruinas := (Nivel.ZONAS[&"ruinas"] as Rect2).get_center()
	comprobar(demo.zona_poblada_en(Vector3(centro_aldea.x, 0, centro_aldea.y)), "el centro de la aldea es poblado")
	comprobar(not demo.zona_poblada_en(Vector3(centro_ruinas.x, 0, centro_ruinas.y)), "las ruinas no son pobladas")
	demo.free()
	var tutorial := NivelTutorial.new()
	comprobar(not tutorial.zona_poblada_en(Vector3(centro_aldea.x, 0, centro_aldea.y)),
			"en el tutorial nada es poblado, aunque caiga en el rectángulo de la aldea de la demo")
	tutorial.free()
