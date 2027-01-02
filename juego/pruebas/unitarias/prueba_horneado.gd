extends "res://pruebas/prueba.gd"
## El terreno horneado (tarea arranque-suelo): lo del repo está al día, es idéntico a lo calculado y, si no vale, se
## calcula. Los tramos se montan fuera del árbol y solo su suelo y su bosque, que es lo que se hornea.

const COPIA := "user://prueba_horneado"


func prueba_lo_horneado_es_identico_a_lo_calculado() -> void:
	var calculado := _montar(false)
	var leido := _montar(true)
	for i in calculado.tramos.size():
		var a := calculado.tramos[i]
		var b := leido.tramos[i]
		var quien := String(a.name)
		comprobar(b.cocido().completo, "%s usa lo horneado (si no: hornear.bat)" % quien)
		var suelo_a := _huella_suelo(a)
		var suelo_b := _huella_suelo(b)
		for que: String in suelo_a:
			comprobar(suelo_a[que] == suelo_b.get(que), "%s: %s idéntico (si no: hornear.bat)" % [quien, que])
	calculado.free()
	leido.free()


func prueba_si_no_vale_se_calcula() -> void:
	var nivel := NivelTutorial.new()
	var ficha := nivel.ficha_tramos()
	nivel.free()
	comprobar(not Horneado.leer(_copiar(), ficha).is_empty(), "una copia entera se lee")

	DirAccess.remove_absolute(_copiar().path_join("Tramo3.res"))
	comprobar(Horneado.leer(COPIA, ficha).is_empty(), "sin un archivo no se lee nada")

	var bytes := FileAccess.get_file_as_bytes(_copiar().path_join("Tramo2.res"))
	_escribir("Tramo2.res", bytes.slice(0, bytes.size() / 2))
	comprobar(Horneado.leer(COPIA, ficha).is_empty(), "con un archivo a medias no se lee nada")

	_copiar()
	_escribir(Horneado.INDICE, "{ roto".to_utf8_buffer())
	comprobar(Horneado.leer(COPIA, ficha).is_empty(), "con el índice roto no se lee nada")

	var indice := FileAccess.get_file_as_string(_copiar().path_join(Horneado.INDICE))
	_escribir(Horneado.INDICE, indice.replace(Horneado.firma(ficha), "vieja").to_utf8_buffer())
	comprobar(Horneado.leer(COPIA, ficha).is_empty(), "con una firma vieja no se lee nada")

	comprobar(Horneado.leer(_copiar(), ficha.slice(0, 4)).is_empty(), "con otra lista de tramos no se lee nada")

	# Un nivel sin nada que leer monta su suelo igual.
	var sin := NivelTutorial.new()
	sin.carpeta_horneado = COPIA.path_join("no_existe")
	var tramo := sin.tramos[2]
	tramo.construir_suelo()
	comprobar(not tramo.cocido().completo and tramo.get_node_or_null(^"Terreno") != null, "sin horneado, el suelo se calcula")
	sin.free()
	for archivo in DirAccess.get_files_at(COPIA):
		DirAccess.remove_absolute(COPIA.path_join(archivo))
	DirAccess.remove_absolute(COPIA)


func _montar(usar_horneado: bool) -> NivelTutorial:
	var nivel := NivelTutorial.new()
	nivel.usar_horneado = usar_horneado
	for t in nivel.tramos:
		t.construir_suelo()
		t.construir_bosque()
	return nivel


## Todo lo que sale de montar el suelo y el bosque de un tramo.
func _huella_suelo(t: Tramo) -> Dictionary:
	var g := t.terreno
	var h := {"rejilla del suelo": [g._origen, g._nx, g._nz, g._s, g._s_limite, g._s_propio, g._h, g._propia]}
	if t.has_method(&"campo"):
		var campo: CampoRelieve = t.call(&"campo")
		h["relieve"] = [campo._origen, campo._nx, campo._nz, campo._s, campo._h, campo._losas]
	h["malla"] = (t.get_node(^"Terreno") as MeshInstance3D).mesh.surface_get_arrays(0)
	for cuerpo: String in ["SueloColision", "Limites", "Troncos"]:
		var nodo := t.get_node_or_null(NodePath(cuerpo)) as StaticBody3D
		var datos := []
		if nodo:
			datos.append(nodo.collision_layer)
			for col: CollisionShape3D in nodo.find_children("*", "CollisionShape3D", false, false):
				var forma := col.shape as ConcavePolygonShape3D
				datos.append([col.transform, forma.get_faces(), forma.backface_collision] if forma else col.transform)
		h[cuerpo] = datos
	# Los árboles, por sus datos: sin ventana un MultiMesh no se deja leer.
	h["árboles"] = [t.cocido().arboles, t.copas]
	h["azar"] = t.rng.state
	return h


## Copia recién hecha de lo horneado, para estropearla.
func _copiar() -> String:
	DirAccess.make_dir_recursive_absolute(COPIA)
	for archivo in DirAccess.get_files_at(Horneado.CARPETA):
		DirAccess.copy_absolute(Horneado.CARPETA.path_join(archivo), COPIA.path_join(archivo))
	return COPIA


func _escribir(archivo: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(COPIA.path_join(archivo), FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()
