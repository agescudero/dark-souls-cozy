extends "res://pruebas/piloto/piloto.gd"
## F6b — Decorado del tutorial: ninguna caja de greybox a la vista (cada objeto con su malla), los 8 cuerpos tendidos de la
## compañía (7 sin armas y con armas rotas al lado, el de ② sin ellas porque las suyas están en el suelo, el de ④
## sentado), apagados y sin brillo; lo único que brilla del decorado son brasas, y en naranja; todo material del
## decorado deja ver al caballero (sombreador con no_tapar); el árbol hueco tiene su boca.


func guion() -> void:
	await _esperar(0.3)
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var objetos := nivel.get_node(^"Objetos")
	_cajas_ocultas(objetos)
	_cuerpos()
	_materiales(objetos)
	_vista_libre(nivel)
	var hueco := objetos.get_node_or_null(^"ArbolHueco/ArbolHueco")
	_comprobar(hueco != null and hueco.get_node_or_null(^"Boca") != null, "el árbol hueco tiene su boca oscura")
	_terminar()


func _cajas_ocultas(objetos: Node) -> void:
	var visibles: Array[String] = []
	var sin_malla: Array[String] = []
	for o: Array in MapaTutorial.OBJETOS:
		var pie := objetos.get_node(NodePath(o[0])) as Node3D
		if (pie.get_node(^"Caja") as Node3D).visible:
			visibles.append(o[0])
		var otra := false
		for h: Node in pie.get_children():
			if h.name != &"Caja" and h.name != &"CajaColision" and h is Node3D and (h as Node3D).visible:
				otra = true
		if not otra:
			sin_malla.append(o[0])
	_comprobar(visibles.is_empty(), "ninguna caja de greybox a la vista (visibles: %s)" % [visibles])
	_comprobar(sin_malla.is_empty(), "cada objeto tiene su malla definitiva (sin ella: %s)" % [sin_malla])


func _cuerpos() -> void:
	var cuerpos := get_tree().get_nodes_in_group(&"cuerpos")
	_comprobar(cuerpos.size() == 9, "8 cuerpos tendidos y el sentado de ④ (hay %d)" % cuerpos.size())
	var con_rotas := 0
	var sentados := 0
	var con_armas: Array[String] = []
	var brillan: Array[String] = []
	var no_apagados: Array[String] = []
	for c: Node in cuerpos:
		var cc := c as CuerpoCaido
		var nombre := String(cc.get_parent().name)
		if cc.get_node_or_null(^"ArmasRotas"):
			con_rotas += 1
		if cc.sentado:
			sentados += 1
		for n: Node in cc.modelo.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.is_visible_in_tree():
				continue
			if _cuelga_de(mi, cc.modelo, ["mano_R", "mano_L", "baston"]) and not nombre in con_armas:
				con_armas.append(nombre)
			for i in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i)
				var original := mi.mesh.surface_get_material(i)
				if m is BaseMaterial3D and (m as BaseMaterial3D).emission_enabled and not nombre in brillan:
					brillan.append(nombre)
				if m == original and not nombre in no_apagados:
					no_apagados.append(nombre)
				elif m is BaseMaterial3D and original is BaseMaterial3D:
					var l := (m as BaseMaterial3D).albedo_color.get_luminance()
					if l > (original as BaseMaterial3D).albedo_color.get_luminance() * 0.75 + 0.001 and not nombre in no_apagados:
						no_apagados.append(nombre)
	_comprobar(con_rotas == 7, "7 cuerpos con armas rotas al lado (hay %d)" % con_rotas)
	_comprobar(sentados == 1, "uno sentado contra el árbol (④)")
	var de_armas := get_parent().get_node(^"Nivel/Objetos/CuerpoArmas/Cuerpo")
	_comprobar(de_armas != null and de_armas.get_node_or_null(^"ArmasRotas") == null,
			"el cuerpo de ② no tiene armas rotas (las suyas están en el suelo)")
	_comprobar(con_armas.is_empty(), "ningún cuerpo enseña espada, escudo ni bastón (los enseñan: %s)" % [con_armas])
	_comprobar(brillan.is_empty(), "ningún cuerpo brilla (brillan: %s)" % [brillan])
	_comprobar(no_apagados.is_empty(), "todos los cuerpos con los materiales oscurecidos (sin oscurecer: %s)" % [no_apagados])


func _materiales(objetos: Node) -> void:
	var sin_no_tapar: Array[String] = []
	var brillos_malos: Array[String] = []
	var brasas := 0
	for n: Node in objetos.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or _dentro_de_cuerpo(mi):
			continue
		var m := mi.material_override as ShaderMaterial
		var ruta := String(objetos.get_path_to(mi))
		if not m or not m.shader or not "no_tapar" in m.shader.code:
			sin_no_tapar.append(ruta)
			continue
		var e: Variant = m.get_shader_parameter(&"emision")
		if e is Color and (e as Color).get_luminance() > 0.0:
			var c := e as Color
			brasas += 1
			if not (c.r > c.g * 1.8 and c.r > c.b * 3.0):  # naranja o rojo; nunca blanco (el blanco es la esperanza)
				brillos_malos.append(ruta)
	_comprobar(sin_no_tapar.is_empty(), "todo el decorado deja ver al caballero (sin no_tapar: %s)" % [sin_no_tapar.slice(0, 5)])
	_comprobar(brasas >= 3 and brillos_malos.is_empty(),
			"solo brillan las brasas (%d), y en naranja (otros: %s)" % [brasas, brillos_malos])


func _dentro_de_cuerpo(n: Node) -> bool:
	var p := n.get_parent()
	while p:
		if p is CuerpoCaido:
			return true
		p = p.get_parent()
	return false


func _cuelga_de(n: Node, raiz: Node, padres: Array) -> bool:
	var p := n.get_parent()
	while p and p != raiz:
		if String(p.name) in padres:
			return true
		p = p.get_parent()
	return false


## Ninguna copa entre la cámara (al sureste) y el caballero sentado o el estandarte: si no, no se ven.
func _vista_libre(nivel: NivelTutorial) -> void:
	_comprobar(nivel.copas.size() > 500, "el bosque tiene árboles con copa (%d)" % nivel.copas.size())
	var tapan: Array[String] = []
	for c: Vector2 in nivel.copas:
		for v: Vector2 in MapaTutorial.VISTAS:
			var d := c - v
			if d.length() < 5.5 and d.normalized().dot(Vector2.ONE.normalized()) > 0.45:
				tapan.append("%s junto a %s" % [c.snappedf(0.1), v])
	_comprobar(tapan.is_empty(), "ninguna copa tapa al caballero sentado ni al estandarte (tapan: %s)" % [tapan.slice(0, 4)])
