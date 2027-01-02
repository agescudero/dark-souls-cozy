class_name DecoradoCamara
extends RefCounted
## El decorado con colisión del tramo 3, en greybox (datos de MapaCamara): muros como cajas (5 m al norte y al oeste de la
## cámara, 1 m al sur y al este), pila, columnas rotas, media columna, braseros, arco, antorcha, vasija y el panel de
## relieve, con las piezas del kit drazgo. Tarea t3-atmosfera: los muros de 5 m se ven como muros monumentales del kit con
## sus cinco grabados, contrafuertes, media columna, pila y círculo ritual; la colisión sigue siendo la de las cajas (sin
## malla en los muros de 5 m). La luz de los fuegos, la llama de la pila y el resto de la atmósfera son de AtmosferaCamara.

const PIEDRA_KIT := "drazgo_verde"
## Muros monumentales: [pieza, sitio local, giro Y en grados]. El frente (+Z) de la pieza mira a la sala.
const MONUMENTALES := [
	[&"muro_monumental_4", Vector2(13.146, 11.146), 45.0],  # G3, el principal: la diagonal noroeste
	[&"muro_monumental_4", Vector2(11.5, 21.0), 90.0], [&"muro_monumental_4", Vector2(11.5, 15.0), 90.0],  # G1 y G2
	[&"muro_monumental_2", Vector2(11.5, 18.0), 90.0],  # entre los dos, con la media columna
	[&"muro_monumental_2", Vector2(16.0, 9.5), 0.0], [&"muro_monumental_2", Vector2(24.0, 9.5), 0.0],  # G4 y G5
	[&"muro_monumental_4", Vector2(26.854, 11.146), -45.0],  # la diagonal noreste, sin grabado
	[&"contrafuerte_monumental", Vector2(12.0, 12.6), 45.0], [&"contrafuerte_monumental", Vector2(14.5, 10.1), 45.0],
	[&"contrafuerte_monumental", Vector2(28.0, 12.6), -45.0], [&"contrafuerte_monumental", Vector2(25.5, 10.1), -45.0],
	[&"contrafuerte_monumental", Vector2(17.25, 9.5), 0.0], [&"contrafuerte_monumental", Vector2(22.75, 9.5), 0.0],
]
## Grabados: [grabado, índice del muro en MONUMENTALES]. Se cuelgan del nodo «Hueco» de su muro.
const GRABADOS := [[&"grabado_g3_diosa_luna", 0], [&"grabado_g1_ofrenda", 1], [&"grabado_g2_vigilia", 2],
		[&"grabado_g4_sombra", 4], [&"grabado_g5_ultima_llama", 5]]
const ALTO_MURO_MONUMENTAL := 5.0  ## desde este alto, la caja del muro no lleva malla: la pone el kit
const NICHOS: Array[String] = ["Muro4_1_1"]  ## las piezas del muro del pasillo que son hornacina (la cara oeste de la escalinata, en llano)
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

func pasos() -> Array[Callable]:
	var r: Array[Callable] = [construir]
	for n in MapaCamara.MUROS.size():
		r.append(_muro.bind(n, MapaCamara.MUROS[n]))
	r.append_array([_objetos, _monumental, _fuegos])
	return r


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
	solidos.append([nombre, centro, tam, rad_to_deg(giro), true])
	if alto >= ALTO_MURO_MONUMENTAL:
		return  # lo viste el kit: _monumental()
	if alto == MapaCamara.ALTO_MURO_PASILLO and absf(MapaCamara.altura(a) - MapaCamara.altura(b)) < 0.01:
		_muro_pasillo(nombre, a, b, MapaCamara.altura(centro), giro)  # tramo llano: pieza del kit
		return
	_pretil(nombre, tam, col.transform)


# Los muros del pasillo, donde el suelo es llano, son piezas del kit (muro_alto_2, estirado al largo del tramo; una hornacina
# en NICHOS). En la rampa de la escalinata siguen siendo cajas, y los pretiles de 1 m también (tarea aparte).
func _muro_pasillo(nombre: String, a: Vector2, b: Vector2, suelo: float, giro: float) -> void:
	var nicho := nombre in NICHOS
	var pieza := KitDrazgo.crear(&"hornacina" if nicho else &"muro_alto_2")
	pieza.name = nombre + "Kit"
	_sin_choque(pieza)
	var largo := a.distance_to(b)
	var centro := (a + b) * 0.5
	pieza.transform = Transform3D(Basis(Vector3.UP, giro) * Basis.from_scale(Vector3(1.0 if nicho else largo / 2.0, 1, 1)),
			Vector3(centro.x, suelo, centro.y))
	_padre.add_child(pieza)


# Los muros bajos (pretiles de 1 m al sur y al este, y los del pasillo) siguen siendo cajas con la piedra del kit hasta que
# exista una pieza propia de pretil (tarea aparte): es lo único que habrá que sustituir.
func _pretil(nombre: String, tam: Vector3, t: Transform3D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nombre + "Malla"
	mi.mesh = Recursos.obtener(StringName("camara_malla_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxMesh:
				var m := BoxMesh.new()
				m.size = tam
				return m)
	mi.material_override = KitDrazgo.material(PIEDRA_KIT)
	mi.transform = t
	_padre.add_child(mi)


func _objetos() -> void:
	# La pila del ritual: baja, no tapa el fuego, pero estorba a pie. La llama (blanca) la pone _fuegos().
	_cuerpo_prisma("Pila", MapaCamara.PILA, MapaCamara.RADIO_PILA, MapaCamara.ALTO_PILA)
	_cuerpo_prisma("MediaColumna", MapaCamara.MEDIA_COLUMNA, MapaCamara.RADIO_MEDIA_COLUMNA, MapaCamara.ALTO_MEDIA_COLUMNA)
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


# El mástil de la antorcha del recodo. La luz de los fuegos, la llama de la pila y todo lo demás es de AtmosferaCamara.
func _fuegos() -> void:
	var t := MapaCamara.ANTORCHA
	var tam := Vector3(0.15, 1.4, 0.15)
	var antorcha := DecoradoTutorial.antorcha(tam)
	antorcha.name = "Antorcha"
	antorcha.position = Vector3(t.x, MapaCamara.altura(t), t.y)
	_padre.add_child(antorcha)
	solidos.append(["Antorcha", t, tam, 0.0, true])


# Lo que se ve de la sala principal (tarea t3-atmosfera): muros, contrafuertes y grabados del kit, la media columna, la pila y
# el círculo ritual. Todo sin choque propio salvo los contrafuertes: la colisión es la de las cajas de los muros y los prismas
# de la pila y la media columna.
func _monumental() -> void:
	var muros: Array[Node3D] = []
	for d: Array in MONUMENTALES:
		var p: Vector2 = d[1]
		var pieza := _kit(d[0], "%s%d" % [String(d[0]).capitalize().replace(" ", ""), muros.size()],
				Vector3(p.x, MapaCamara.altura(p), p.y))
		pieza.rotation_degrees.y = d[2]
		if d[0] != &"contrafuerte_monumental":
			_sin_choque(pieza)
		else:
			solidos.append([pieza.name, p, Vector3(1.0, 5.0, 1.0), d[2], true])
		muros.append(pieza)
	for g: Array in GRABADOS:
		var hueco := muros[g[1]].find_child("Hueco", true, false) as Node3D
		if hueco:
			hueco.add_child(KitDrazgo.crear(g[0]))
	var mc := MapaCamara.MEDIA_COLUMNA
	var media := _kit(&"media_columna", "MediaColumna", Vector3(mc.x - 0.075, MapaCamara.ALTURA_CAMARA, mc.y))
	media.rotation_degrees.y = 90.0
	_sin_choque(media)
	var c := MapaCamara.PILA
	_sin_choque(_kit(&"pila_ritual", "PilaRitual", Vector3(c.x, MapaCamara.ALTURA_CAMARA, c.y)))
	_kit(&"circulo_ritual", "CirculoRitual", Vector3(c.x, MapaCamara.ALTURA_CAMARA, c.y))



func _sin_choque(pieza: Node3D) -> void:
	var choque := pieza.get_node_or_null(^"Choque")
	if choque:
		pieza.remove_child(choque)
		choque.free()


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
