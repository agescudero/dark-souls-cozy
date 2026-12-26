extends "res://pruebas/piloto/piloto.gd"
## F6b — Decorado del tutorial: ninguna caja de greybox a la vista (cada objeto con su malla), los 8 cuerpos tendidos de la
## compañía (7 sin armas y con armas rotas al lado, el de ② sin ellas porque las suyas están en el suelo, el de ④
## sentado), apagados y sin brillo; lo único que brilla del decorado son brasas, y en naranja; todo material del
## decorado deja ver al caballero (sombreador con no_tapar); el árbol hueco tiene su boca.


func guion() -> void:
	await _esperar(0.3)
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	var objetos := nivel.campamento.get_node(^"Objetos")
	_cajas_ocultas(objetos)
	_cuerpos()
	_materiales(objetos)
	_vista_libre(nivel)
	_madera(objetos)
	_telas(objetos)
	_fragmentos()
	_esparcido(nivel)
	_arboles(nivel)
	_puente(nivel)
	_ruinas(objetos)
	_sin_blanco(nivel)
	var hueco := objetos.get_node_or_null(^"ArbolHueco/ArbolHueco")
	_comprobar(hueco != null and hueco.get_node_or_null(^"Boca") != null, "el árbol hueco tiene su boca oscura")
	if _capturas != "":
		await _fotos_mas_mejoras(nivel)
		await _fotos_telas(nivel)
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
	# El caído ocre del ejército (tramo 5) solo existe con su encuentro y lleva sus armas enteras: lo prueba
	# t5_ejercito_memorial.
	var cuerpos := get_tree().get_nodes_in_group(&"cuerpos").filter(
			func(c: Node) -> bool: return not c.get_parent() is Ejercito)
	_comprobar(cuerpos.size() == 13, "8 cuerpos tendidos y 4 sentados (④ y tres más) y el caído del tramo 5 (hay %d)" % cuerpos.size())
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
			if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				continue
			# Fundido: la pieza de equipo va apuntada en la malla, y el apagado, por instancia.
			if (mi.get_meta(Piezas.CATEGORIA, &"coraza") as StringName) != &"coraza" and not nombre in con_armas \
					and not String(mi.name).begins_with("mago_"):
				con_armas.append(nombre)
			for i in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i)
				if Piezas.es_comun(m):
					var caido: Variant = mi.get_instance_shader_parameter(&"caido")
					if not (caido is float and is_equal_approx(caido as float, 1.0)) and not nombre in no_apagados:
						no_apagados.append(nombre)
					continue
				var original := mi.mesh.surface_get_material(i)
				if m is BaseMaterial3D and (m as BaseMaterial3D).emission_enabled and not nombre in brillan:
					brillan.append(nombre)
				if m == original and not nombre in no_apagados:
					no_apagados.append(nombre)
				elif m is BaseMaterial3D and original is BaseMaterial3D \
						and not (cc.tinte_capa.a > 0.0 and mi.name in [&"capa_tela", &"penacho"]):  # el verde del tramo 5, a propósito
					var l := (m as BaseMaterial3D).albedo_color.get_luminance()
					if l > (original as BaseMaterial3D).albedo_color.get_luminance() * 0.75 + 0.001 and not nombre in no_apagados:
						no_apagados.append(nombre)
	_comprobar(con_rotas == 9, "9 cuerpos con armas rotas al lado: 7 tendidos y 2 sentados (hay %d)" % con_rotas)
	_comprobar(sentados == 4, "4 sentados contra un árbol (④ y los de mas-mejoras-tutorial)", "%d" % sentados)
	var de_armas := get_parent().get_node(^"Nivel/Tramo1/Objetos/CuerpoArmas/Cuerpo")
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


## Tarea pulido-tutorial: toda tela suelta del decorado (la lona de las 7 tiendas y el paño del estandarte) lleva la trama de
## tafetán (sombreador lona + tejido.png), no un color liso; el paño no oscurece el pie (rozadura 0) y la lona sí.
func _telas(objetos: Node) -> void:
	var lisas: Array[String] = []
	var telas := 0
	for o: Array in MapaTutorial.OBJETOS:
		var nombre := String(o[0])
		var mi: MeshInstance3D = null
		if nombre.begins_with("Tienda"):
			mi = objetos.get_node_or_null(NodePath("%s/Tienda/Lona" % nombre)) as MeshInstance3D
		elif nombre == "Estandarte":
			mi = objetos.get_node_or_null(NodePath("Estandarte/Estandarte/Pano")) as MeshInstance3D
		else:
			continue
		telas += 1
		var m := mi.material_override as ShaderMaterial if mi else null
		if not m or not m.shader or not "lona" in m.shader.resource_path or m.get_shader_parameter(&"tejido") == null:
			lisas.append(nombre)
	_comprobar(telas == 8 and lisas.is_empty(), "las 7 tiendas y el paño del estandarte llevan la trama de tela (%d; lisas: %s)" % [telas, lisas])
	var pano := objetos.get_node_or_null(^"Estandarte/Estandarte/Pano") as MeshInstance3D
	var lona := objetos.get_node_or_null(^"Tienda1/Tienda/Lona") as MeshInstance3D
	if pano and lona:
		_comprobar(is_equal_approx(float((pano.material_override as ShaderMaterial).get_shader_parameter(&"rozadura")), 0.0)
				and float((lona.material_override as ShaderMaterial).get_shader_parameter(&"rozadura")) > 0.1,
				"el paño tendido no se oscurece en el pie; la lona sí")


## Tarea mejora-tutorial: toda la madera del decorado con el sombreador de madera (nada de madera lisa) y los asientos
## y troncos de la hoguera como troncos cortados (modo 1: corteza y anillos), los de la hoguera quemados.
func _madera(objetos: Node) -> void:
	var lisa: Array[String] = []
	var maderas := 0
	for n: Node in objetos.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var m := mi.material_override as ShaderMaterial
		if not mi.is_visible_in_tree() or not m or _dentro_de_cuerpo(mi):
			continue
		if m.shader.resource_path.ends_with("madera_decorado.gdshader"):
			maderas += 1
		elif m.get_shader_parameter(&"color") in [DecoradoTutorial.MADERA, DecoradoTutorial.MADERA_OSCURA,
				DecoradoTutorial.CORTEZA]:
			lisa.append(String(objetos.get_path_to(mi)))
	_comprobar(maderas >= 20 and lisa.is_empty(),
			"toda la madera con el sombreador de madera (%d piezas; lisas: %s)" % [maderas, lisa.slice(0, 5)])
	var asientos_ok := true
	for i in range(1, 4):
		var t := objetos.get_node_or_null(NodePath("Asiento%d/Tronco/Tronco" % i)) as MeshInstance3D
		asientos_ok = asientos_ok and t != null and _modo(t) == 1 and _quemado(t) == 0.0
	_comprobar(asientos_ok, "los tres asientos son troncos cortados (corteza y anillos), sin quemar")
	var hoguera := objetos.get_node_or_null(^"Hoguera/Hoguera/Troncos")
	var quemados := hoguera != null and hoguera.get_child_count() == 4
	if quemados:
		for t: Node in hoguera.get_children():
			quemados = quemados and _modo(t as MeshInstance3D) == 1 and _quemado(t as MeshInstance3D) > 0.5
	_comprobar(quemados, "los troncos de la hoguera son troncos cortados y quemados")
	var tiendas := 0
	var en_pie := 0
	for o: Array in MapaTutorial.OBJETOS:
		if String(o[0]).begins_with("Tienda"):
			tiendas += 1
			if objetos.get_node_or_null(NodePath("%s/Tienda/Hueco" % o[0])):
				en_pie += 1
	_comprobar(tiendas == 7 and en_pie == 2, "7 tiendas, 2 de ellas en pie (%d, %d)" % [tiendas, en_pie])


## Tarea mejora-tutorial: piedrecitas, hojas y matas esparcidas (NivelTutorial.esparcido guarda dónde: sin ventana el
## MultiMesh no se lee), nunca sobre losas, agua o puente ni a < 0,3 m de un objeto con colisión; sin matas en el
## centro del camino. Y los surcos del carro, dibujados en el suelo.
func _esparcido(nivel: NivelTutorial) -> void:
	var malos: Array[String] = []
	for tipo: StringName in [&"piedras", &"hojas", &"matas"]:
		var pts: PackedVector2Array = nivel.esparcido.get(tipo, PackedVector2Array())
		var total := 0  # repartido en celdas (Trozos)
		var sin_sombra := true
		for n: Node in nivel.campamento.get_node(^"Esparcido").find_children(String(tipo) + "*", "MultiMeshInstance3D", false, false):
			var nodo := n as MultiMeshInstance3D
			total += nodo.multimesh.instance_count
			sin_sombra = sin_sombra and nodo.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if pts.size() < 500 or total != pts.size() or not sin_sombra:
			malos.append("%s: %d" % [tipo, pts.size()])
			continue
		for i in range(0, pts.size(), 5):
			var p := pts[i]
			var losa := maxf(MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS),
					MapaTutorial.caja_con_signo(p, MapaTutorial.SALIDA_NORTE))
			var por := ""
			if losa > -0.6 and not (tipo == &"matas" and MapaTutorial.en_hueco_de_losa(p, 0.1)):
				por = "losas"
			elif MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO) < MapaTutorial.ANCHO_ARROYO * 0.5:
				por = "agua"
			elif MapaTutorial.en_puente(p) > -0.2:
				por = "puente"
			elif tipo == &"matas" and MapaTutorial.transitable(p) > 1.05 and not MapaTutorial.en_hueco_de_losa(p, 0.1):
				por = "centro del camino"
			else:
				for o: Array in MapaTutorial.OBJETOS:
					if o[4] and _dist_caja(p, o) < 0.3:
						por = o[0]
						break
			if por != "":
				malos.append("%s en %s (%s)" % [tipo, p, por])
				break
	_comprobar(malos.is_empty(), "piedrecitas, hojas y matas esparcidas, sin sombras, fuera de losas (salvo matas en los huecos), agua, puente y objetos (%s)" % [malos])
	var en_huecos := 0
	for p: Vector2 in nivel.esparcido.get(&"matas", PackedVector2Array()):
		if MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS) > 0.0 and MapaTutorial.en_hueco_de_losa(p, 0.1):
			en_huecos += 1
	_comprobar(en_huecos >= 5, "hierba en los huecos de las losas que faltan (%d matas)" % en_huecos)
	var mat := (nivel.campamento.get_node(^"Terreno") as MeshInstance3D).material_override as ShaderMaterial
	var segs: Variant = mat.get_shader_parameter(&"surcos")
	var n: Variant = mat.get_shader_parameter(&"n_surcos")
	var ok := segs is PackedVector4Array and n is int and (n as int) == 10
	if ok:
		var s := MapaTutorial.surcos()
		ok = (segs as PackedVector4Array)[4].z == s[0][5].x and (segs as PackedVector4Array)[9].w == s[1][5].y
	_comprobar(ok, "los surcos del carro están dibujados en el suelo (%s segmentos)" % [n])


## Tarea mejora-tutorial: copas y troncos con ruido para el relieve; los troncos, en modo corteza (parte 0).
func _arboles(nivel: NivelTutorial) -> void:
	var malos: Array[String] = []
	for mmi: Node in nivel.campamento.find_children("Arboles*", "MultiMeshInstance3D", false, false):
		var m := (mmi as MultiMeshInstance3D).material_override as ShaderMaterial
		var tronco := String(mmi.name).contains("Tronco")  # repartidos en celdas (Trozos)
		if not m or m.get_shader_parameter(&"ruido") == null or m.get_shader_parameter(&"parte") != (0 if tronco else 1):
			malos.append(mmi.name)
	_comprobar(malos.is_empty() and nivel.campamento.find_children("Arboles*", "MultiMeshInstance3D", false, false).size() >= 7,
			"copas con relieve y troncos con corteza (mal: %s)" % [malos])


## Tarea mejora-tutorial: el puente se ve de tablones con rendijas sobre dos vigas, con postes, nudos y barandilla de
## cuerda y ataduras; la tabla lisa y las barandas de madera ya no se ven; la colisión sigue igual (a ras desde la tarea
## error-puente: antes iba 1 cm más baja por el cilindro de los personajes) y la cara de arriba
## de los tablones queda a ±1 cm de lo que se pisaba.
func _puente(nivel: NivelTutorial) -> void:
	var p := nivel.campamento.get_node(^"Puente")
	var tabla := p.get_node_or_null(^"Tablero") as MeshInstance3D
	var col := p.get_node_or_null(^"TableroColision") as StaticBody3D
	var forma := (col.get_child(0) as CollisionShape3D).shape as BoxShape3D if col else null
	_comprobar(tabla != null and not tabla.visible and forma != null and is_equal_approx(forma.size.y, 0.3)
			and is_equal_approx(col.position.y, -0.15) and p.find_children("Baranda*", "", false, false).is_empty(),
			"del puente se queda la colisión de antes; la tabla lisa y las barandas de madera ya no se ven")
	var d := p.get_node_or_null(^"Decorado")
	var faltan: Array[String] = []
	for n: String in ["Tablones", "Vigas", "Postes", "Nudos", "Barandilla", "Ataduras"]:
		if not d or not d.get_node_or_null(NodePath(n)) is MeshInstance3D:
			faltan.append(n)
	_comprobar(faltan.is_empty() and int(d.get_meta(&"tablones", 0)) >= 15,
			"el puente es de tablones (≥ 15) sobre vigas, con postes, nudos, barandilla de cuerda y ataduras (faltan: %s)" % [faltan])
	if d and d.get_node_or_null(^"Tablones"):
		var caja := ((d.get_node(^"Tablones") as MeshInstance3D).mesh as Mesh).get_aabb()
		var arriba := caja.end.y + (d as Node3D).position.y
		_comprobar(absf(arriba) <= 0.01, "la cara de arriba de los tablones, a ±1 cm de la de antes (%.3f m)" % arriba)


## Tarea mejora-tutorial: pilares y arco de piedra vieja (escenario.gdshader, tipo 0, cubierta 0: musgo arriba), cada
## tambor con su borde de arriba y su base (Geometria.marcar) en alturas del mundo.
func _ruinas(objetos: Node) -> void:
	var malos: Array[String] = []
	var tambores := 0
	for o: Array in MapaTutorial.OBJETOS:
		if not (String(o[0]).begins_with("Pilar") or String(o[0]).begins_with("Arco")):
			continue
		for n: Node in objetos.get_node(NodePath(o[0])).find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.name == &"Caja" or not mi.visible:
				continue
			var m := mi.material_override as ShaderMaterial
			var piedra: bool = m != null and m.shader.resource_path.ends_with("escenario.gdshader") \
					and m.get_shader_parameter(&"tipo") == 0
			var tope: Variant = mi.get_instance_shader_parameter(&"tope")
			var base: Variant = mi.get_instance_shader_parameter(&"base")
			if not piedra or mi.get_instance_shader_parameter(&"cubierta") != 0.0 or tope == null or base == null \
					or float(tope) <= float(base) or absf(float(tope) - (mi.global_transform * mi.mesh.get_aabb()).end.y) > 0.15:
				malos.append("%s/%s" % [o[0], mi.name])
			else:
				tambores += 1
	_comprobar(malos.is_empty() and tambores >= 20, "pilares y arco de piedra vieja con musgo arriba, tambor a tambor (%d; mal: %s)" % [tambores, malos])


## Tarea mejora-tutorial (CA12): nada nuevo llega al blanco — todo color de los materiales del decorado, el suelo, los
## árboles, el puente y el esparcido a ≤ 0,75 por canal (la madera lo recorta en su sombreador); las piezas del
## esparcido, con su tono más claro posible, también.
func _sin_blanco(nivel: NivelTutorial) -> void:
	var claros: Array[String] = []
	var vistos := {}
	for raiz: Node in [nivel.campamento.get_node(^"Objetos"), nivel.campamento.get_node(^"Puente"), nivel.campamento.get_node(^"Esparcido"),
			nivel.campamento.get_node(^"Terreno")] + nivel.campamento.find_children("Arboles*", "MultiMeshInstance3D", false, false):
		var nodos: Array[Node] = [raiz]
		nodos.append_array(raiz.find_children("*", "GeometryInstance3D", true, false))
		for n: Node in nodos:
			# Fuera: lo oculto (cajas de greybox), los cuerpos y la estrella del estandarte (de antes; Álvaro lo dio por bueno).
			if not n is GeometryInstance3D or not (n as GeometryInstance3D).is_visible_in_tree() or _dentro_de_cuerpo(n) \
					or n.name == &"Estrella":
				continue
			var m := (n as GeometryInstance3D).material_override as ShaderMaterial
			if not m or vistos.has(m):
				continue
			vistos[m] = true
			if m.shader.resource_path.ends_with("madera_decorado.gdshader"):
				if not "min(c, vec3(0.75))" in m.shader.code:
					claros.append("madera sin recorte")
				continue
			for u: Dictionary in m.shader.get_shader_uniform_list():
				var nombre: StringName = u["name"]
				if nombre == &"emision" or u["hint"] != PROPERTY_HINT_COLOR_NO_ALPHA:
					continue
				var v: Variant = m.get_shader_parameter(nombre)
				if v == null:
					v = _por_defecto(m.shader.code, nombre)
				if not (v is Color or v is Vector3):
					claros.append("%s.%s sin valor (%s)" % [m.shader.resource_path.get_file(), nombre, type_string(typeof(v))])
					continue
				var c: Color = Color(v.x, v.y, v.z) if v is Vector3 else v
				if maxf(c.r, maxf(c.g, c.b)) > 0.75:
					claros.append("%s.%s en %s (%s)" % [m.shader.resource_path.get_file(), nombre, n.name, c.to_html(false)])
	for tipo: StringName in Esparcido.COLORES:
		for c: Color in Esparcido.COLORES[tipo]:
			if maxf(c.r, maxf(c.g, c.b)) * 1.15 > 0.75:
				claros.append("esparcido %s" % tipo)
	_comprobar(claros.is_empty() and vistos.size() > 10, "nada nuevo llega al blanco: colores ≤ 0,75 (%d materiales; claros: %s)" % [vistos.size(), claros])


## Valor por defecto de un uniform «vec3 … = vec3(r, g, b)» leído del código (sin tarjeta gráfica no hay otro modo).
func _por_defecto(codigo: String, nombre: StringName) -> Variant:
	var re := RegEx.create_from_string("uniform\\s+vec3\\s+%s\\b[^=;]*=\\s*vec3\\(([^)]*)\\)" % nombre)
	var r := re.search(codigo)
	if not r:
		return null
	var v := r.get_string(1).split(",")
	return Vector3(float(v[0]), float(v[1]), float(v[2])) if v.size() == 3 else null


func _dist_caja(p: Vector2, o: Array) -> float:
	var tam: Vector3 = o[2]
	var l := (p - (o[1] as Vector2)).rotated(deg_to_rad(o[3] as float))
	return Vector2(maxf(absf(l.x) - tam.x * 0.5, 0.0), maxf(absf(l.y) - tam.z * 0.5, 0.0)).length()


## Tarea mejora-tutorial: las armas rotas son fragmentos del .glb de armas rotas (cortes de la espada y el escudo del
## caballero), 2–3 de espada y 1–2 de escudo por cuerpo, apagados. (El juego de ②, entero y con brillo: tutorial_inicio.)
func _fragmentos() -> void:
	var malos: Array[String] = []
	var grupos := 0
	for c: Node in get_tree().get_nodes_in_group(&"cuerpos"):
		var a := c.get_node_or_null(^"ArmasRotas")
		if not a:
			continue
		grupos += 1
		var espada := 0
		var escudo := 0
		var apagados := true
		for mi: Node in a.find_children("*", "MeshInstance3D", true, false):
			var nombre := String(mi.name)
			if nombre.begins_with("espada_"):
				espada += 1
			elif nombre.begins_with("escudo_"):
				escudo += 1
			var m := mi as MeshInstance3D
			for i in m.mesh.get_surface_count():
				apagados = apagados and m.get_active_material(i) != m.mesh.surface_get_material(i)
		if espada < 2 or espada > 3 or escudo < 1 or escudo > 2 or not apagados:
			malos.append("%s: %d espada, %d escudo, apagados %s" % [c.get_parent().name, espada, escudo, apagados])
	_comprobar(grupos == 9 and malos.is_empty(),
			"9 grupos de fragmentos del .glb, 2–3 de espada y 1–2 de escudo, apagados (%d; mal: %s)" % [grupos, malos])


func _modo(mi: MeshInstance3D) -> int:
	var m := mi.material_override as ShaderMaterial
	return int(m.get_shader_parameter(&"modo")) if m and m.shader.resource_path.ends_with("madera_decorado.gdshader") else -1


func _quemado(mi: MeshInstance3D) -> float:
	return float((mi.material_override as ShaderMaterial).get_shader_parameter(&"quemado"))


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


## Ninguna copa entre la cámara (al sureste) y los caballeros sentados o el estandarte: si no, no se ven. Y el carro,
## despejado (tarea mas-mejoras-tutorial, CA5): ninguna copa a < 4 m ni a < 9 m de su lado de la cámara (dot > 0,2).
func _vista_libre(nivel: NivelTutorial) -> void:
	_comprobar(nivel.copas.size() > 500, "el bosque tiene árboles con copa (%d)" % nivel.copas.size())
	var tapan: Array[String] = []
	var puntos: Array[Vector2] = [MapaTutorial.objeto("Estandarte")[1]]
	for s: Array in MapaTutorial.SENTADOS:
		puntos.append(MapaTutorial.objeto(s[0])[1])
	for c: Vector2 in nivel.copas:
		for v: Vector2 in puntos:
			var d := c - v
			if d.length() < 5.5 and d.normalized().dot(Vector2.ONE.normalized()) > 0.45:
				tapan.append("%s junto a %s" % [c.snappedf(0.1), v])
	_comprobar(tapan.is_empty(), "ninguna copa tapa a los caballeros sentados ni al estandarte (tapan: %s)" % [tapan.slice(0, 4)])
	var carro: Vector2 = MapaTutorial.objeto("Carro")[1]
	var junto_al_carro: Array[String] = []
	for c: Vector2 in nivel.copas:
		var d := c - carro
		if d.length() < 4.0 or (d.length() < 9.0 and d.normalized().dot(Vector2.ONE.normalized()) > 0.2):
			junto_al_carro.append(str(c.snappedf(0.1)))
	_comprobar(junto_al_carro.is_empty(), "ninguna copa tapa el carro (a < 4 m, o a < 9 m hacia la cámara)",
			", ".join(junto_al_carro.slice(0, 5)))


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


## Fotos de la tarea mas-mejoras-tutorial (CA4), solo con --capturas: cada caballero sentado desde el camino y el carro
## al acercarse por el sur, con zoom normal y lejos. Las del oro las saca tutorial_oro.
func _fotos_mas_mejoras(nivel: NivelTutorial) -> void:
	nivel.inicio.omitir()
	await _esperar(0.3)
	var camara: CamaraIso = jugador.camara
	for s: Array in MapaTutorial.SENTADOS:
		var c: Vector2 = MapaTutorial.objeto(s[0])[1]
		var hacia_camino := (c - (s[1] as Vector2)).normalized()
		_colocar(_en(c + hacia_camino * 2.2))
		jugador.orientar(Vector3(-hacia_camino.x, 0, -hacia_camino.y))
		await _esperar(0.8)
		await _foto("sentado_%s" % String(s[0]).to_lower())
	for n: CamaraIso.Zoom in [CamaraIso.Zoom.NORMAL, CamaraIso.Zoom.LEJOS]:
		camara.nivel = n
		for sitio: Vector2 in [Vector2(21.2, 22.5), Vector2(20.4, 18.2)]:
			_colocar(_en(sitio))
			jugador.orientar(Vector3(-0.2, 0, -1))
			await _esperar(0.9)
			await _foto("carro_%s_%s" % [CamaraIso.Zoom.keys()[n].to_lower(), "lejos" if sitio.y > 20.0 else "cerca"])
	camara.nivel = CamaraIso.Zoom.NORMAL


## Fotos de la tarea pulido-tutorial, solo con --capturas: una tienda caída y una en pie, y el estandarte, con zoom normal y
## cerca, desde el sur (por donde se acerca el caballero).
func _fotos_telas(nivel: NivelTutorial) -> void:
	nivel.inicio.omitir()
	await _esperar(0.3)
	var camara: CamaraIso = jugador.camara
	for n: CamaraIso.Zoom in [CamaraIso.Zoom.NORMAL, CamaraIso.Zoom.CERCA]:
		camara.nivel = n
		for nombre: String in ["Tienda1", "Tienda4", "Tienda7", "Estandarte"]:
			var c: Vector2 = MapaTutorial.objeto(nombre)[1]
			_colocar(_en(c + Vector2(0.4, 2.4)))
			jugador.orientar(Vector3(0, 0, -1))
			await _esperar(0.9)
			await _foto("tela_%s_%s" % [nombre.to_lower(), CamaraIso.Zoom.keys()[n].to_lower()])
	camara.nivel = CamaraIso.Zoom.NORMAL
