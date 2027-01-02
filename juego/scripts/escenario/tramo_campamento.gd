class_name TramoCampamento
extends Tramo
## Tramo 1 del tutorial, «El campamento caído», construido desde MapaTutorial: el suelo (con el cauce del arroyo, la
## meseta de las ruinas y su rampa), el puente, el bosque, las rocas, los objetos, un Marker3D por cada beat y sus
## secuencias. Va sin desplazamiento: sus coordenadas locales son las del mundo.

const SEMILLA := 11

## «hueso»: el montón del que se alza el esqueleto, en el tono del boj de sus huesos (tarea juguetes).
const COLORES := {
	"brasa": Color("5a2a1a"), "tela": Color("6e6656"), "madera": Color("4a3a2c"), "estandarte": Color("7a2424"),
	"cuerpo": Color("3a3c40"), "cuerpo_armas": Color("8a8d94"), "luz": Color("b07a3a"), "piedra": Color("5a5a60"),
	"hueso": Color("d9c28f"), "arbusto": Color("2c4433"),
}

var _sombreador_liso: Shader = load("res://arte/shaders/liso.gdshader")
var _sombreador_piedra: Shader = load("res://arte/shaders/escenario.gdshader")
var _sombreador_agua: Shader = load("res://arte/shaders/agua.gdshader")
var _ruido: Texture2D = load("res://arte/texturas/ruido.png")

## Los beats del despertar a la salida del campamento (① ② ③).
var inicio: TutorialInicio
## Del presagio al desvío (⑥ ⑧ ⑨ ⑩).
var combate: TutorialCombate
## De las ruinas al final (⑪ ⑫ ⑬ ⑭ ⑮).
var ruinas: SecuenciaRuinas
var atmosfera: AtmosferaTutorial
var _vistas: Array = MapaTutorial.vistas()  ## vistas libres resueltas (MapaTutorial.vistas), calculadas una vez
## El reparto del bosque se sigue haciendo con el derrumbe antiguo, que ya no está: así no cambia ni un árbol.
var _rocas_bosque: Array = MapaTutorial.ROCAS.slice(0, MapaTutorial.PRIMERA_DERRUMBE) + MapaTutorial.DERRUMBE_ANTIGUO


func _init() -> void:
	rng.seed = SEMILLA


func recursos() -> PackedStringArray:
	return PackedStringArray(["res://escenas/aliado.tscn", "res://escenas/esqueleto.tscn", "res://escenas/esqueleto_sin_escudo.tscn", "res://escenas/llama_esperanza.tscn", "res://arte/caballero/caballero_v3_animado.glb"])


func pasos() -> Array[Callable]:
	return [pasos_suelo, _puente, _agua, construir_bosque, _rocas, _objetos, pasos_esparcido, _marcadores,
		func() -> void:
			inicio = TutorialInicio.new()
			inicio.name = "TutorialInicio"
			add_child(inicio),
		func() -> void:
			combate = TutorialCombate.new()
			combate.name = "TutorialCombate"
			add_child(combate),
		func() -> void:
			ruinas = SecuenciaRuinas.new()
			ruinas.name = "SecuenciaRuinas"
			ruinas.combate = combate
			add_child(ruinas),
		func() -> void:
			atmosfera = AtmosferaTutorial.new()
			atmosfera.name = "Atmosfera"
			atmosfera.ruinas = ruinas
			add_child(atmosfera)]


# --- Contrato de Tramo ---------------------------------------------------------------------------------

func mapa() -> Rect2:
	return MapaTutorial.MAPA


func margen() -> float:
	return MapaTutorial.MARGEN


func transitable(p: Vector2) -> float:
	return MapaTutorial.transitable(p)


func altura(p: Vector2) -> float:
	return MapaTutorial.altura(p)


func altura_pisable(p: Vector2) -> float:
	return MapaTutorial.altura_pisable(p)


func zona_en(p: Vector2) -> StringName:
	return MapaTutorial.zona_en(p)


## Madera en el puente, piedra en las ruinas, tierra en el resto.
func suelo_en(p: Vector2) -> StringName:
	return MapaTutorial.suelo_en(p)


## Losas de las ruinas y de la salida norte; barro en las orillas del arroyo.
func color_suelo(p: Vector2) -> Vector2:
	var m := maxf(MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS),
			MapaTutorial.caja_con_signo(p, MapaTutorial.SALIDA_NORTE))
	var da := MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO) - MapaTutorial.ANCHO_ARROYO * 0.5
	return Vector2(smoothstep(-0.6, 0.4, m), 1.0 - smoothstep(0.0, MapaTutorial.TALUD + 0.8, da))


## Surcos de derrape ante el carro y rodadas del sendero (tarea mejora-tutorial): tramos para el sombreador.
func material_suelo() -> ShaderMaterial:
	var mat := super()
	var segs := PackedVector4Array()
	for s: PackedVector2Array in MapaTutorial.surcos():
		for i in s.size() - 1:
			segs.append(Vector4(s[i].x, s[i].y, s[i + 1].x, s[i + 1].y))
	mat.set_shader_parameter(&"surcos", segs)
	mat.set_shader_parameter(&"n_surcos", segs.size())
	mat.set_shader_parameter(&"sendero", MapaTutorial.SENDERO)
	mat.set_shader_parameter(&"n_sendero", MapaTutorial.SENDERO.size())
	return mat


func arboles_fijos() -> PackedVector2Array:
	return MapaTutorial.arboles_sentados()


## Lejos del agua, de las rocas, del árbol hueco y de los objetos con colisión, y sin tapar lo que tiene que verse.
func admite_arbol(p: Vector2) -> bool:
	if not MapaTutorial.MAPA.grow(1.0).has_point(p):
		return true
	var da := MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO)
	if da < MapaTutorial.ANCHO_ARROYO * 0.5 + MapaTutorial.TALUD + 0.4:
		return false
	for r: Array in _rocas_bosque:
		if p.distance_to(r[0]) < float(r[1]) + 0.4:
			return false
	if p.distance_to(MapaTutorial.ARBOL_HUECO[0]) < float(MapaTutorial.ARBOL_HUECO[1]) + 0.8:
		return false
	for o: Array in MapaTutorial.OBJETOS:
		var tam: Vector3 = o[2]
		if p.distance_to(o[1]) < maxf(tam.x, tam.z) * 0.5 + 0.4:
			return false
	# Vista libre: ninguna copa entre la cámara (al sureste) y lo que tiene que verse de lejos (MapaTutorial.VISTAS).
	return not MapaTutorial.copa_tapa_vista(p, _vistas)


func estorba_arbol(p: Vector2) -> bool:
	for r: Array in MapaTutorial.ROCAS.slice(MapaTutorial.PRIMERA_DERRUMBE):
		if p.distance_to(r[0]) < float(r[1]) + 0.4:
			return true
	return false


func arbol_muerto(p: Vector2) -> bool:
	return MapaTutorial.en_arboleda_muerta(p)


func objetos_solidos() -> Array:
	return MapaTutorial.OBJETOS


## Ni sobre las losas (salvo en el hueco de una que falta), ni en el agua, ni en el puente.
func admite_esparcido(p: Vector2, en_hueco: bool) -> bool:
	if p.x > 70.0:  # solo allí hay losas (meseta de las ruinas y salida norte)
		var losa := maxf(MapaTutorial.distancia_poligono(p, MapaTutorial.RUINAS),
				MapaTutorial.caja_con_signo(p, MapaTutorial.SALIDA_NORTE))
		if losa > -0.6 and not en_hueco:
			return false
	if p.x > 48.0 and p.x < 70.0:  # el arroyo y el puente
		if MapaTutorial.distancia_polilinea(p, MapaTutorial.ARROYO) < MapaTutorial.ANCHO_ARROYO * 0.5 + 0.05:
			return false
		if MapaTutorial.en_puente(p) > -0.25:
			return false
	return true


func hueco_con_hierba(p: Vector2) -> bool:
	return p.x > 70.0 and MapaTutorial.en_hueco_de_losa(p, 0.15)


## Piedra del escenario ya colocada (tarea mejora-tutorial): el sombreador quiere el borde de arriba y la base de cada
## pieza en alturas del mundo, que solo se saben aquí. Cada pieza de piedra trae la meta «piedra» (su semilla).
func _marcar_piedra(raiz: Node, nombre: String) -> void:
	for n: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.has_meta(&"piedra"):
			var caja := mi.global_transform * mi.mesh.get_aabb()
			Geometria.marcar(mi, caja.end.y, caja.position.y, 0.0, nombre + String(mi.name))


# --- Puente y agua -----------------------------------------------------------------------------------

func _puente() -> void:
	var u := MapaTutorial.PUENTE_DIR.normalized()
	var giro := atan2(-u.y, u.x)  # giro Y de Godot que lleva el eje x local a la dirección del puente
	var base := Transform3D(Basis(Vector3.UP, giro), Vector3(MapaTutorial.PUENTE.x, MapaTutorial.PUENTE_Y,
			MapaTutorial.PUENTE.y))
	var tam := MapaTutorial.PUENTE_TAM
	var nodo := Node3D.new()
	nodo.name = "Puente"
	nodo.transform = base
	add_child(nodo)
	var madera := _mat_liso(COLORES["madera"])
	_caja_con_colision(nodo, "Tablero", Vector3(tam.x, 0.3, tam.y), Vector3(0, -0.15, 0), madera, true)
	# Su colisión va a ras de lo que se ve. En los extremos, la cresta del talud del arroyo asoma justo a la altura del
	# tablero: el cilindro con que chocaban antes los personajes se enganchaba ahí (o en la arista del tablero) y se
	# quedaba sin avanzar. Desde la tarea error-puente chocan con cápsula, que pasa por encima (guion tutorial_puente).
	# Lo que se ve (tarea mejora-tutorial): tablones sobre vigas, postes y barandilla de cuerda. La tabla lisa queda
	# oculta (solo su colisión cuenta); la barandilla nunca tuvo colisión (los límites son muros invisibles).
	(nodo.get_node(^"Tablero") as Node3D).visible = false
	nodo.add_child(DecoradoTutorial.puente(Vector3(tam.x, 0.3, tam.y)))


func _agua() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2(40, 70)
	var m := ShaderMaterial.new()
	m.shader = _sombreador_agua
	m.set_shader_parameter(&"ruido", _ruido)
	var mi := MeshInstance3D.new()
	mi.name = "Arroyo"
	mi.mesh = plano
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(56, -0.8, 25)
	add_child(mi)


# --- Rocas, objetos y marcadores ----------------------------------------------------------------------

func _rocas() -> void:
	var piedra := ShaderMaterial.new()
	piedra.shader = _sombreador_piedra
	piedra.set_shader_parameter(&"ruido", _ruido)
	piedra.set_shader_parameter(&"tipo", 0)
	var nodo := Node3D.new()
	nodo.name = "Rocas"
	add_child(nodo)
	for n in MapaTutorial.ROCAS.size():
		var datos: Array = MapaTutorial.ROCAS[n]
		var c: Vector2 = datos[0]
		var r: float = datos[1]
		var pos := Vector3(c.x, float(datos[2]) if datos.size() > 2 else MapaTutorial.altura(c), c.y)
		var mi := MeshInstance3D.new()
		mi.name = "Roca%d" % (n + 1)
		mi.mesh = Geometria.roca(SEMILLA + n)
		mi.material_override = piedra
		mi.position = pos
		mi.scale = Vector3(r, r * 1.3, r)
		mi.rotation.y = rng.randf() * TAU
		Geometria.marcar(mi, pos.y + r * 0.8, pos.y - 1.0, 4.0, str(pos))
		nodo.add_child(mi)
		var forma := CylinderShape3D.new()
		forma.radius = r * 0.95
		forma.height = 3.0
		cuerpo_estatico("Roca%dColision" % (n + 1), forma, Transform3D(Basis(), pos + Vector3.UP * 1.5))


func _objetos() -> void:
	var nodo := Node3D.new()
	nodo.name = "Objetos"
	add_child(nodo)
	for o: Array in MapaTutorial.OBJETOS:
		var c: Vector2 = o[1]
		var tam: Vector3 = o[2]
		var pie := Node3D.new()
		pie.name = o[0]
		pie.position = Vector3(c.x, MapaTutorial.altura_pisable(c), c.y)
		pie.rotation.y = deg_to_rad(o[3] as float)
		nodo.add_child(pie)
		_caja_con_colision(pie, "Caja", tam, Vector3(0, tam.y * 0.5, 0), _mat_liso(COLORES[o[5]]), o[4])
		# Decorado definitivo (F6): la caja de greybox se oculta y solo deja su colisión.
		var visto: Node3D = null
		if o[5] == "cuerpo" or o[5] == "cuerpo_armas":
			var cuerpo := CuerpoCaido.new()
			cuerpo.name = "Cuerpo"
			var sentado := MapaTutorial.sentado(o[0])
			cuerpo.sentado = not sentado.is_empty()
			cuerpo.armas_rotas = o[5] == "cuerpo" and (not cuerpo.sentado or bool(sentado[3]))
			if cuerpo.sentado:
				cuerpo.pose = sentado[2]
			if not cuerpo.sentado:
				cuerpo.position.z = -0.45  # cae hacia delante: así queda centrado en su sitio
			visto = cuerpo
		else:
			visto = DecoradoTutorial.pieza(o[0], tam)
		if visto:
			(pie.get_node(^"Caja") as Node3D).visible = false
			pie.add_child(visto)
			_marcar_piedra(visto, String(o[0]))
	# Árbol hueco del desvío (⑩): un tronco enorme.
	var hueco := Node3D.new()
	hueco.name = "ArbolHueco"
	var ch: Vector2 = MapaTutorial.ARBOL_HUECO[0]
	var rh: float = MapaTutorial.ARBOL_HUECO[1]
	hueco.position = Vector3(ch.x, MapaTutorial.altura(ch), ch.y)
	nodo.add_child(hueco)
	hueco.add_child(DecoradoTutorial.arbol_hueco(rh, 5.0))
	var forma := CylinderShape3D.new()
	forma.radius = rh
	forma.height = 5.0
	cuerpo_estatico("ArbolHuecoColision", forma, Transform3D(Basis(), hueco.position + Vector3.UP * 2.5))
	_cajas_oro()


## Cajas rompibles del campamento con oro (tarea mas-mejoras-tutorial): Destructible de tipo caja, vestido con la
## madera con veta del decorado (como las cajas caídas del carro).
func _cajas_oro() -> void:
	var nodo := Node3D.new()
	nodo.name = "CajasOro"
	add_child(nodo)
	var todas: Array = MapaTutorial.CAJAS_ORO + MapaTutorial.CAJAS_ORO_SENDERO
	for i in todas.size():
		var datos: Array = todas[i]
		var c: Vector2 = datos[0]
		var caja := Destructible.new()
		caja.name = "CajaOro%d" % (i + 1)
		caja.tipo = Destructible.Tipo.CAJA
		caja.oro = MapaTutorial.ORO_POR_CAJA
		caja.position = Vector3(c.x, MapaTutorial.altura_pisable(c), c.y)
		caja.rotation.y = deg_to_rad(datos[1] as float)
		nodo.add_child(caja)
		caja.vestir(DecoradoTutorial.caja(Vector3.ONE * MapaTutorial.LADO_CAJA))


## Un Marker3D por beat (B01…B15) y el inicio, a la altura de lo que se pisa. «Inicio» es el punto de reaparición antes
## del primer memorial (grupo «reaparicion»): el caballero queda en pie donde despertó, mirando hacia B02.
func _marcadores() -> void:
	var nodo := Node3D.new()
	nodo.name = "Marcadores"
	add_child(nodo)
	for b: StringName in MapaTutorial.BEATS:
		var p: Vector2 = MapaTutorial.BEATS[b]
		var m := Marker3D.new()
		m.name = b
		m.position = Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)
		if b == &"Inicio":
			var hacia: Vector2 = MapaTutorial.BEATS[&"B02"] - p
			m.rotation.y = atan2(hacia.x, hacia.y)  # su frente (+Z local) mira hacia B02
			m.set_meta(&"mirar", true)  # Jugador._reaparecer lo orienta con él
			m.add_to_group(&"reaparicion")
		nodo.add_child(m)


# --- Utilidades -----------------------------------------------------------------------------------------

func _caja_con_colision(padre: Node3D, nombre: String, tam: Vector3, pos: Vector3, mat: Material,
		colision: bool) -> void:
	var malla := BoxMesh.new()
	malla.size = tam
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	padre.add_child(mi)
	if not colision:
		return
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre + "Colision"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = pos
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	cuerpo.add_child(col)
	padre.add_child(cuerpo)


## Un color liso que también se vuelve transparente si tapa al caballero (arte/shaders/liso.gdshader).
func _mat_liso(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sombreador_liso
	m.set_shader_parameter(&"color", color)
	return m
