@tool
extends EditorScenePostImport
## Se ejecuta al importar cada .glb de personaje (ver «import_script/path» en su .import): da acabado a los
## materiales lisos que salen de Blender, para que no se vean de plástico.
##   - grano: manchas suaves que multiplican el color y la rugosidad (arte/texturas/grano.png), unos 10 cm;
##   - poro: segunda capa («detalle») de grano muy fino, unos 2 cm (poro.png): textura de cerca sin manchar de lejos;
##   - relieve: bultos en el mapa de normales, a las dos escalas; más marcados en el metal (piel martillada) que en
##     la tela;
##   - borde: un poco de luz en el contorno (rim), que separa al personaje del fondo.
## Las texturas se proyectan desde los tres ejes del propio objeto («triplanar»): no hacen falta coordenadas UV,
## que las piezas hechas por código no tienen. Los materiales que brillan (ojos, cristales) se quedan lisos.
## Los materiales «*_vacio» (el hueco negro de una capucha) se importan sin luz y negros: se leen negros desde cualquier
## ángulo.
## El filtrado anisótropo mantiene nítida la textura en las caras que se ven muy de lado (la cámara mira desde arriba).

const GRANO := preload("res://arte/texturas/grano.png")
const PORO := preload("res://arte/texturas/poro.png")
const RELIEVE := preload("res://arte/texturas/relieve_n.png")
const ESCALA := 3.0  ## repeticiones por metro de la capa base
const ESCALA_DETALLE := 14.0  ## repeticiones por metro de la capa de detalle


func _post_import(escena: Node) -> Object:
	var hechos := {}
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.mesh:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and not hechos.has(mat):
				hechos[mat] = true
				acabar(mat)
	return escena


static func acabar(mat: StandardMaterial3D) -> void:
	if mat.resource_name.ends_with("_vacio"):  # hueco negro (dentro de una capucha): sin luz, sin grano ni contorno
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color.BLACK
		return
	if mat.emission_enabled:
		return
	var metal := mat.metallic > 0.3
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * ESCALA
	mat.uv1_triplanar_sharpness = 2.0
	mat.albedo_texture = GRANO
	mat.roughness_texture = GRANO
	mat.roughness = minf(mat.roughness * 1.15, 1.0)
	mat.normal_enabled = true
	mat.normal_texture = RELIEVE
	mat.normal_scale = 0.45 if metal else 0.25
	mat.detail_enabled = true
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.detail_albedo = PORO
	mat.detail_normal = RELIEVE
	mat.uv2_triplanar = true
	mat.uv2_scale = Vector3.ONE * ESCALA_DETALLE
	mat.uv2_triplanar_sharpness = 2.0
	mat.rim_enabled = true
	mat.rim = 0.3 if metal else 0.2
	mat.rim_tint = 0.5
