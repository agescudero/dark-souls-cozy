extends "res://pruebas/prueba.gd"
## Muñecos de madera (tarea juguetes): la tabla Maderas y lo que hace con ella arte/importar_personaje.gd en cada
## .glb importado. La piel, las sombras de la cara y los huesos que dice la tabla son madera (madera.gdshader, con los
## colores de su especie); nada más lo es; las telas llevan la trama de tejido y el resto, el poro de siempre.

const SHADER := "res://arte/shaders/madera.gdshader"
const SIN_PIEL: Array[String] = ["caballero_v3_animado", "capitan_v2_animado", "hechicero_oscuro_v1_animado"]
const TEJIDO := "res://arte/texturas/tejido.png"
const HEBRAS := "res://arte/texturas/hebras.png"
const PORO := "res://arte/texturas/poro.png"


func prueba_tabla_de_maderas() -> void:
	var reina := Maderas.madera("res://arte/realeza/reina_v2_animado.glb", "piel_reina")
	iguales(reina.get("especie"), &"arce", "la piel de la reina es de arce")
	casi(reina.get("oscurecer", 0.0) as float, 1.0, "la piel no se oscurece")
	var sombra := Maderas.madera("rey_oscuro_v2_animado.glb", "rostro_sombra")
	iguales(sombra.get("especie"), &"gris_envejecida", "la sombra del rey oscuro es su misma madera")
	casi(sombra.get("oscurecer", 0.0) as float, 0.45, "la sombra de un corrompido se oscurece ×0,45")
	iguales(Maderas.madera("esqueleto_mago_v1_animado", "hueso").get("especie"), &"boj", "los huesos son de boj")
	comprobar(Maderas.madera("mago_enemigo_v1_animado", "rostro_sombra").is_empty(),
			"la cara negra del mago enemigo no es madera (la clave lleva el archivo)")
	comprobar(Maderas.madera("rey_v2_animado", "capa_rey").is_empty(), "la capa del rey no es madera")
	for archivo: String in Maderas.PERSONAJES:
		for mat: String in Maderas.PERSONAJES[archivo]:
			var especie: StringName = Maderas.PERSONAJES[archivo][mat][0]
			comprobar(Maderas.ESPECIES.has(especie), "%s/%s: la especie %s existe" % [archivo, mat, especie])
	comprobar(Maderas.es_tela("ropa") and not Maderas.es_tela("sacerdote_terciopelo") and not Maderas.es_tela("cuero"),
			"la ropa es tela; el terciopelo y el cuero no llevan trama")


func prueba_modelos_de_madera() -> void:
	var vistos := 0
	for ruta in _glbs("res://arte/"):
		var base := ruta.get_file().get_basename()
		var escena := (load(ruta) as PackedScene).instantiate()
		var con_madera := 0
		var mal: Array[String] = []
		for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i)
				if mat == null:
					continue
				var madera := Maderas.madera(ruta, mat.resource_name)
				var sm := mat as ShaderMaterial
				var es_madera := sm != null and sm.shader != null and sm.shader.resource_path == SHADER
				if es_madera:
					con_madera += 1
				if madera.is_empty():
					if es_madera:
						mal.append("%s no debería ser madera" % mat.resource_name)
					else:
						_revisar_tela(mat as StandardMaterial3D, mal)
				elif not es_madera:
					mal.append("%s debería ser madera" % mat.resource_name)
				elif sm.get_shader_parameter(&"color_claro") != madera["claro"] \
						or not is_equal_approx(sm.get_shader_parameter(&"oscurecer") as float, madera["oscurecer"] as float):
					mal.append("%s no lleva su especie (%s)" % [mat.resource_name, madera["especie"]])
		escena.free()
		comprobar(mal.is_empty(), "%s: madera y tejido donde dice la tabla" % ruta.get_file(), "; ".join(mal))
		if Maderas.PERSONAJES.has(base):
			vistos += 1
			comprobar(con_madera > 0, "%s enseña madera" % ruta.get_file())
		if base in SIN_PIEL:
			iguales(con_madera, 0, "%s no lleva madera (no enseña piel)" % ruta.get_file())
	iguales(vistos, Maderas.PERSONAJES.size(), "todos los .glb de la tabla están en el juego")


## Las telas llevan la trama de tejido de capa de detalle; el pelo, las hebras; lo demás que no brilla, el poro.
func _revisar_tela(mat: StandardMaterial3D, mal: Array[String]) -> void:
	if mat == null or mat.emission_enabled or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return
	var detalle := mat.detail_albedo.resource_path if mat.detail_albedo else ""
	var quiere := HEBRAS if Maderas.es_pelo(mat.resource_name) else (TEJIDO if Maderas.es_tela(mat.resource_name) else PORO)
	if detalle != quiere:
		mal.append("%s lleva de detalle %s" % [mat.resource_name, detalle.get_file()])


## tejido.png se repite sin costuras: el salto del último píxel al primero (de columna y de fila) se parece a los
## saltos entre píxeles vecinos de dentro.
func prueba_tejido_sin_costuras() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(TEJIDO))
	comprobar(img != null, "tejido.png existe")
	if img == null:
		return
	var n := img.get_width()
	var borde := 0.0
	var dentro := 0.0
	for k in n:
		borde += absf(img.get_pixel(n - 1, k).r - img.get_pixel(0, k).r)
		borde += absf(img.get_pixel(k, n - 1).r - img.get_pixel(k, 0).r)
		dentro += absf(img.get_pixel(n / 2 - 1, k).r - img.get_pixel(n / 2, k).r)
		dentro += absf(img.get_pixel(k, n / 2 - 1).r - img.get_pixel(k, n / 2).r)
	comprobar(borde <= dentro * 1.5 + 1.0, "tejido.png se repite sin costuras",
			"salto en el borde %.1f, dentro %.1f" % [borde, dentro])


func _glbs(carpeta: String) -> Array[String]:
	var r: Array[String] = []
	for f in DirAccess.get_files_at(carpeta):
		if f.ends_with(".glb"):
			r.append(carpeta + f)
	for d in DirAccess.get_directories_at(carpeta):
		r.append_array(_glbs(carpeta + d + "/"))
	return r


## hebras.png (el pelo, tarea mejora-modelos-realeza) también se repite sin costuras.
func prueba_hebras_sin_costuras() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(HEBRAS))
	comprobar(img != null, "hebras.png existe")
	if img == null:
		return
	var n := img.get_width()
	var borde := 0.0
	var dentro := 0.0
	for k in n:
		borde += absf(img.get_pixel(n - 1, k).r - img.get_pixel(0, k).r)
		borde += absf(img.get_pixel(k, n - 1).r - img.get_pixel(k, 0).r)
		dentro += absf(img.get_pixel(n / 2 - 1, k).r - img.get_pixel(n / 2, k).r)
		dentro += absf(img.get_pixel(k, n / 2 - 1).r - img.get_pixel(k, n / 2).r)
	comprobar(borde <= dentro * 1.5 + 1.0, "hebras.png se repite sin costuras",
			"salto en el borde %.1f, dentro %.1f" % [borde, dentro])
	comprobar(Maderas.es_pelo("pelo_rey") and Maderas.es_pelo("pelo_reina") and not Maderas.es_pelo("manto"),
			"el pelo de rey y reina lleva hebras; la tela, no")
