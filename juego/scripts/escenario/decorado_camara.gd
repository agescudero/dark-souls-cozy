class_name DecoradoCamara
extends RefCounted
## El decorado con colisión del tramo 3, en greybox (datos de MapaCamara): muros como cajas (5 m al norte y al oeste de la
## cámara, 1 m al sur y al este), pila, columnas rotas, media columna, braseros, arco, antorcha, vasija y el panel de
## relieve, con las piezas del kit drazgo que ya existen. Los muros monumentales y los grabados llegan con `kit-drazgo-camara`.

const PIEDRA_KIT := "drazgo_verde"
const FONDO_MURO := 6.0  ## m que se entierra la caja bajo el suelo: fuera de los muros, el terreno de al lado queda más bajo

var _padre: Node3D
## Lo que tiene colisión, para que no se esparza nada encima: [nombre, centro, tamaño, giro Y en grados, colisión].
var solidos: Array = []
var _muros: StaticBody3D


func _init(padre: Node3D) -> void:
	_padre = padre


func construir() -> void:
	_muros = StaticBody3D.new()
	_muros.name = "Muros"
	_muros.collision_layer = Capas.ESCENARIO
	_muros.collision_mask = 0
	_padre.add_child(_muros)
	for n in MapaCamara.MUROS.size():
		_muro(n, MapaCamara.MUROS[n])
	_objetos()
	_fuegos()


# Cada tramo recto de la línea del muro se parte en piezas cortas, para que sigan la escalinata. Las piezas de en medio
# miden justo su largo; las de los extremos se alargan medio grosor para cerrar las esquinas.
func _muro(n: int, m: Array) -> void:
	var puntos: Array = m[0]
	var grosor: float = m[1]
	var alto: float = m[2]
	for i in puntos.size() - 1:
		var a: Vector2 = puntos[i]
		var b: Vector2 = puntos[i + 1]
		var largo := a.distance_to(b)
		var cuantas := maxi(ceili(largo / MapaCamara.LARGO_PIEZA), 1)
		var dir := (b - a) / largo
		for k in cuantas:
			var desde := largo * k / cuantas
			var hasta := largo * (k + 1) / cuantas
			if k == 0:
				desde -= grosor * 0.5
			if k == cuantas - 1:
				hasta += grosor * 0.5
			_pieza_muro("Muro%d_%d_%d" % [n, i, k], a + dir * desde, a + dir * hasta, grosor, alto)


func _pieza_muro(nombre: String, a: Vector2, b: Vector2, grosor: float, alto: float) -> void:
	var centro := (a + b) * 0.5
	var suelo := minf(MapaCamara.altura(a), minf(MapaCamara.altura(b), MapaCamara.altura(centro)))
	var techo := maxf(MapaCamara.altura(a), maxf(MapaCamara.altura(b), MapaCamara.altura(centro))) + alto
	var tam := Vector3(a.distance_to(b), techo - suelo + FONDO_MURO, grosor)
	var giro := -(b - a).angle()
	var pos := Vector3(centro.x, techo - tam.y * 0.5, centro.y)
	var col := CollisionShape3D.new()
	col.name = nombre
	col.shape = Recursos.obtener(StringName("camara_caja_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxShape3D:
				var f := BoxShape3D.new()
				f.size = tam
				return f)
	col.transform = Transform3D(Basis(Vector3.UP, giro), pos)
	_muros.add_child(col)
	var mi := MeshInstance3D.new()
	mi.name = nombre + "Malla"
	mi.mesh = Recursos.obtener(StringName("camara_malla_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxMesh:
				var m := BoxMesh.new()
				m.size = tam
				return m)
	mi.material_override = KitDrazgo.material(PIEDRA_KIT)
	mi.transform = col.transform
	_padre.add_child(mi)
	solidos.append([nombre, centro, tam, rad_to_deg(giro), true])


func _objetos() -> void:
	# La pila del ritual: baja, no tapa el fuego, pero estorba a pie. La llama (blanca) la pone _fuegos().
	var pila := Vector3(MapaCamara.PILA.x, MapaCamara.ALTURA_CAMARA, MapaCamara.PILA.y)
	_cuerpo_prisma("Pila", MapaCamara.PILA, MapaCamara.RADIO_PILA, MapaCamara.ALTO_PILA)
	_cilindro("PilaMalla", pila, MapaCamara.RADIO_PILA, MapaCamara.ALTO_PILA)
	_cuerpo_prisma("MediaColumna", MapaCamara.MEDIA_COLUMNA, MapaCamara.RADIO_MEDIA_COLUMNA, MapaCamara.ALTO_MEDIA_COLUMNA)
	_cilindro("MediaColumnaMalla", Vector3(MapaCamara.MEDIA_COLUMNA.x, MapaCamara.ALTURA_CAMARA, MapaCamara.MEDIA_COLUMNA.y),
			MapaCamara.RADIO_MEDIA_COLUMNA, MapaCamara.ALTO_MEDIA_COLUMNA)
	for n in MapaCamara.COLUMNAS.size():
		var p := MapaCamara.COLUMNAS[n]
		_kit(&"columna_rota", "Columna%d" % n, Vector3(p.x, MapaCamara.altura(p), p.y))
		solidos.append(["Columna%d" % n, p, Vector3(1.6, 1.6, 1.6), 0.0, true])
	var arco := MapaCamara.ARCO
	_kit(&"arco", "Arco", Vector3(arco.x, MapaCamara.altura(arco), arco.y))
	for n in MapaCamara.BRASEROS.size():
		var p := MapaCamara.BRASEROS[n]
		_kit(&"brasero", "Brasero%d" % (n + 1), Vector3(p.x, MapaCamara.altura(p), p.y))
		solidos.append(["Brasero%d" % (n + 1), p, Vector3(0.9, 1.0, 0.9), 0.0, true])
	# Relieve: el panel del kit en la cara sur del muro norte del pasillo. Sin choque: no estrecha el paso.
	var a: Vector2 = MapaCamara.RELIEVE[0]
	var b: Vector2 = MapaCamara.RELIEVE[1]
	var medio := (a + b) * 0.5
	var panel := KitDrazgo.crear(&"panel_relieve")
	panel.name = "Relieve"
	var choque := panel.get_node_or_null(^"Choque")
	if choque:
		panel.remove_child(choque)
		choque.free()
	panel.transform = Transform3D(Basis(Vector3.UP, -(b - a).angle()) * Basis.from_scale(Vector3(a.distance_to(b) / 6.0, 1, 0.6)),
			Vector3(medio.x, MapaCamara.ALTURA_PASILLO + 0.4, medio.y))
	_padre.add_child(panel)
	var vasija := Destructible.new()
	vasija.name = "Vasija"
	vasija.tipo = Destructible.Tipo.VASIJA
	vasija.oro = 0  # vacía
	vasija.position = Vector3(MapaCamara.VASIJA.x, MapaCamara.altura(MapaCamara.VASIJA), MapaCamara.VASIJA.y)
	_padre.add_child(vasija)
	solidos.append(["Vasija", MapaCamara.VASIJA, Vector3(0.6, 0.8, 0.6), 0.0, true])


# La luz de los fuegos, sencilla: la atmósfera de verdad (haces, brasas, niebla) es de `t3-atmosfera`.
func _fuegos() -> void:
	for n in MapaCamara.BRASEROS.size():
		var p := MapaCamara.BRASEROS[n]
		_luz("LuzBrasero%d" % (n + 1), Vector3(p.x, MapaCamara.altura(p) + 1.3, p.y), 1.8, 7.0, LuzParpadeo.COLOR)
	var t := MapaCamara.ANTORCHA
	var tam := Vector3(0.15, 1.4, 0.15)
	var antorcha := DecoradoTutorial.antorcha(tam)
	antorcha.name = "Antorcha"
	antorcha.position = Vector3(t.x, MapaCamara.altura(t), t.y)
	_padre.add_child(antorcha)
	solidos.append(["Antorcha", t, tam, 0.0, true])
	_luz("LuzAntorcha", Vector3(t.x, MapaCamara.altura(t) + 1.45, t.y), 1.2, 5.0, LuzParpadeo.COLOR)
	# La llama blanca de la pila (el blanco puro es de la esperanza).
	var llama := MeshInstance3D.new()
	llama.name = "LlamaPila"
	llama.mesh = Recursos.obtener(&"camara_llama_pila", func() -> SphereMesh:
		var s := SphereMesh.new()
		s.radius = 0.22
		s.height = 0.5
		return s)
	llama.material_override = Recursos.obtener(&"camara_llama_pila_mat", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color.WHITE
		return m)
	var pos := Vector3(MapaCamara.PILA.x, MapaCamara.ALTURA_CAMARA + MapaCamara.ALTO_PILA + 0.3, MapaCamara.PILA.y)
	llama.position = pos
	_padre.add_child(llama)
	var luz := OmniLight3D.new()
	luz.name = "LuzPila"
	luz.light_color = Color(0.74, 0.84, 1.0)  # blanco azulado: el blanco puro de las pruebas es solo de las llamitas
	luz.light_energy = 1.2
	luz.omni_range = 6.0
	luz.position = pos + Vector3(0, 0.3, 0)
	_padre.add_child(luz)


func _luz(nombre: String, pos: Vector3, energia: float, alcance: float, color: Color) -> void:
	var l := LuzParpadeo.new()
	l.name = nombre
	l.grupo = &"luces_calidas_camara"
	l.energia_base = energia
	l.alcance = alcance
	l.color = color
	l.position = pos
	_padre.add_child(l)


func _kit(id: StringName, nombre: String, pos: Vector3) -> Node3D:
	var pieza := KitDrazgo.crear(id)
	pieza.name = nombre
	pieza.position = pos
	_padre.add_child(pieza)
	return pieza


## Un prisma octogonal (como el de las columnas del kit) con colisión, apoyado en el suelo de «p».
func _cuerpo_prisma(nombre: String, p: Vector2, radio: float, alto: float) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre + "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = Vector3(p.x, MapaCamara.altura(p), p.y)
	var col := CollisionShape3D.new()
	col.shape = Recursos.obtener(StringName("camara_prisma_%d_%d" % [roundi(radio * 100), roundi(alto * 100)]),
			KitDrazgo._prisma.bind(radio, alto))
	cuerpo.add_child(col)
	_padre.add_child(cuerpo)
	solidos.append([nombre, p, Vector3(radio * 2.0, alto, radio * 2.0), 0.0, true])


func _cilindro(nombre: String, base: Vector3, radio: float, alto: float) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = Recursos.obtener(StringName("camara_cilindro_%d_%d" % [roundi(radio * 100), roundi(alto * 100)]),
			func() -> CylinderMesh:
				var c := CylinderMesh.new()
				c.top_radius = radio
				c.bottom_radius = radio
				c.height = alto
				c.radial_segments = 8
				return c)
	mi.material_override = KitDrazgo.material(PIEDRA_KIT)
	mi.position = base + Vector3(0, alto * 0.5, 0)
	_padre.add_child(mi)
