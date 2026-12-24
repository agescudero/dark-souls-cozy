@tool
extends EditorScenePostImport
## Se ejecuta al importar cada .glb de personaje (ver «import_script/path» en su .import): da acabado a los
## materiales lisos que salen de Blender, para que no se vean de plástico.
##   - grano: manchas suaves que multiplican el color y la rugosidad (arte/texturas/grano.png), unos 10 cm;
##   - poro: segunda capa («detalle») de grano muy fino, unos 2 cm (poro.png): textura de cerca sin manchar de lejos;
##   - relieve: bultos en el mapa de normales, a las dos escalas; más marcados en el metal (piel martillada) que en
##     la tela;
##   - borde: un poco de luz en el contorno (rim), que separa al personaje del fondo.
## Los vecinos (CARPETA_UNIDA) salen además con las piezas unidas: arte/unir_personaje.gd.
## Las texturas se proyectan desde los tres ejes del propio objeto («triplanar»): no hacen falta coordenadas UV,
## que las piezas hechas por código no tienen. Los materiales que brillan (ojos, cristales) se quedan lisos.
## Los materiales «*_vacio» (el hueco negro de una capucha) se importan sin luz y negros: se leen negros desde cualquier
## ángulo.
## El filtrado anisótropo mantiene nítida la textura en las caras que se ven muy de lado (la cámara mira desde arriba).
##
## Muñecos de madera (tarea juguetes):
##   - la piel que se ve, las sombras pintadas de la cara y los huesos de los esqueletos pasan a ser madera
##     barnizada (arte/shaders/madera.gdshader), con la especie de la tabla Maderas (archivo + material);
##   - las telas (Maderas.TELAS) llevan de capa de detalle una trama de tafetán (tejido.png) en vez del poro.
## OJO: cambiar este script (o la tabla Maderas) NO reimporta los .glb por sí solo. Hay que forzarlo: borrar sus
## entradas de .godot/imported/ (o tocar sus .import) y lanzar  godot --headless --path juego --import

const GRANO := preload("res://arte/texturas/grano.png")
const PORO := preload("res://arte/texturas/poro.png")
const RELIEVE := preload("res://arte/texturas/relieve_n.png")
const TEJIDO := preload("res://arte/texturas/tejido.png")
const TEJIDO_N := preload("res://arte/texturas/tejido_n.png")
const HEBRAS := preload("res://arte/texturas/hebras.png")
const HEBRAS_N := preload("res://arte/texturas/hebras_n.png")
const MADERA := preload("res://arte/shaders/madera.gdshader")
const UNIR := preload("res://arte/unir_personaje.gd")
const CARPETA_UNIDA := "res://arte/aldeano/"  ## personajes cuyas piezas sueltas se unen (tarea aligerar-vecinos)
const ESCALA := 3.0  ## repeticiones por metro de la capa base
const ESCALA_DETALLE := 14.0  ## repeticiones por metro de la capa de detalle
const PASO_HILO := 0.006  ## m entre hilos de la trama de las telas
const HILOS := 32  ## tejido.png lleva 32 hilos por lado (generar_texturas.gd)
const PASO_HEBRA := 0.006  ## m por hebra del pelo (hebras.png lleva 24 por lado)
const HEBRAS_LADO := 24


func _post_import(escena: Node) -> Object:
	var archivo := get_source_file()
	var hechos := {}  # material original → el que lo sustituye (el mismo, acabado, o uno de madera)
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.mesh:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if not mat:
				continue
			if not hechos.has(mat):
				var madera := Maderas.madera(archivo, mat.resource_name)
				if madera.is_empty():
					acabar(mat)
					hechos[mat] = mat
				else:
					hechos[mat] = de_madera(mat.resource_name, madera)
			if hechos[mat] != mat:
				mi.mesh.surface_set_material(i, hechos[mat])
	# Armas a la espalda (tarea guardar-armas): las copias llegan ocultas. Solo las enseña AparienciaJugador al
	# guardarlas; el aliado y cualquier otro uso del modelo no las ven nunca.
	var fundas := escena.find_child("fundas", true, false) as Node3D
	if fundas:
		fundas.visible = false
	if archivo.begins_with(CARPETA_UNIDA):
		UNIR.unir(escena)
	return escena


## Material de madera para un material de piel o de hueso (conserva el nombre: el juego busca materiales por nombre).
static func de_madera(nombre: String, madera: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.resource_name = nombre
	m.shader = MADERA
	m.set_shader_parameter(&"color_claro", madera["claro"])
	m.set_shader_parameter(&"color_veta", madera["veta"])
	m.set_shader_parameter(&"espaciado", madera["espaciado"])
	m.set_shader_parameter(&"contraste", madera["contraste"])
	m.set_shader_parameter(&"oscurecer", madera["oscurecer"])
	return m


static func acabar(mat: StandardMaterial3D) -> void:
	if mat.resource_name.ends_with("_vacio"):  # hueco negro (dentro de una capucha): sin luz, sin grano ni contorno
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color.BLACK
		return
	if mat.emission_enabled:
		return
	var metal := mat.metallic > 0.3
	var tela := Maderas.es_tela(mat.resource_name)
	var pelo := Maderas.es_pelo(mat.resource_name)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * ESCALA
	mat.uv1_triplanar_sharpness = 2.0
	mat.albedo_texture = GRANO
	mat.roughness_texture = GRANO
	mat.roughness = minf(mat.roughness * 1.15, 1.0)
	mat.normal_enabled = true
	mat.normal_texture = RELIEVE
	mat.normal_scale = 0.45 if metal else (1.2 if Maderas.TELAS_BASTAS.has(mat.resource_name) else 0.25)
	mat.detail_enabled = true
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.detail_albedo = HEBRAS if pelo else (TEJIDO if tela else PORO)
	mat.detail_normal = HEBRAS_N if pelo else (TEJIDO_N if tela else RELIEVE)
	mat.uv2_triplanar = true
	if pelo:
		mat.uv2_scale = Vector3.ONE * (1.0 / (PASO_HEBRA * HEBRAS_LADO))
		mat.normal_scale = 0.9
	else:
		mat.uv2_scale = Vector3.ONE * (1.0 / (Maderas.paso_hilo(mat.resource_name, PASO_HILO) * HILOS) if tela else ESCALA_DETALLE)
	mat.uv2_triplanar_sharpness = 2.0
	mat.rim_enabled = true
	mat.rim = 0.3 if metal else 0.2
	mat.rim_tint = 0.5
