class_name DecoradoDescenso
extends RefCounted
## El greybox del tramo 5: la roca de cada corte (cara vertical en la línea del desnivel y tapa a ras del suelo alto), las
## rocas que se pisan y las de cobertura, el tronco de la zanja, el árbol hueco, el arroyo y la orla de
## matas y piedras que marca el límite de lo pisable.

const HUNDIDO := 0.3  ## m que las cajas de los cortes bajan por debajo del suelo bajo
const SOBRE_SUELO := 0.012  ## m que sube lo que se ve (no la colisión): a ras, el terreno asoma a manchas por la tapa
const CIMA_CORTE := Color("4a4538")  ## tierra con algo de verdín: el borde del suelo de arriba
const CIMA_PIEDRA := Color("6b665b")  ## las que se pisan, algo más claras: se buscan para saltar
const PASO_ORLA := 0.9  ## m entre matas
const FILAS_ORLA_POR_PASO := 12  ## filas de la orla por paso del montaje
const ORLA_DESDE := 0.3  ## m fuera de lo pisable
const ORLA_HASTA := 0.9

var solidos: Array = []  ## [nombre, centro, tamaño, giro Y en grados, colisión]: junto a ellas no se esparce
var orla := PackedVector2Array()  ## dónde quedó cada mata o piedra (las pruebas)

var _padre: Tramo
var _rocas: StaticBody3D


func _init(padre: Tramo) -> void:
	_padre = padre


func construir() -> void:
	_rocas = StaticBody3D.new()
	_rocas.name = "Rocas"
	_rocas.collision_layer = Capas.ESCENARIO
	_rocas.collision_mask = 0
	_padre.add_child(_rocas)


## Los pasos del montaje (Tramo.pasos()).
func pasos() -> Array[Callable]:
	var r: Array[Callable] = [construir]
	for c: Array in MapaDescenso.CORTES:
		r.append(_corte.bind(c))
	r.append_array([_bloques, _canto_de_la_orilla, _coberturas, _tronco, _arbol_hueco, _arroyo, _espuma, _orilla, _braseros,
			construir_orla])
	return r


func _bloques() -> void:
	for b: Array in MapaDescenso.BLOQUES:
		var alto: float = (b[3] as float) - (b[4] as float)
		_caja(String(b[0]), b[1], b[3] - alto * 0.5, Vector3(b[2].x, alto, b[2].y), 0.0, CIMA_PIEDRA)


func _corte(c: Array) -> void:
	var a: Vector2 = c[1]
	var b: Vector2 = c[2]
	var grosor := 0.5 if String(c[0]).contains("curva") else MapaDescenso.grosor_corte(c)  # en las curvas, el muro fino: el grueso asomaba
	var centro := (a + b) * 0.5 + MapaDescenso.normal_corte(c) * grosor * 0.5
	var alto: float = (c[3] as float) - (c[4] as float) + HUNDIDO
	_caja(String(c[0]), centro, c[3] - alto * 0.5, Vector3(a.distance_to(b), alto, grosor), -(b - a).angle(), CIMA_CORTE)
	_canto(c, centro)


## El canto de un corte: peñascos redondeados a lo largo del borde, unos metidos y otros salidos, y uno gordo en cada
## punta, para que no se vea la línea recta ni la esquina en pico. Apenas asoman del suelo y no chocan.
func _canto(c: Array, centro: Vector2) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = hash(c[0])
	var a: Vector2 = c[1] + (centro - (c[1] + c[2]) * 0.5)
	var b: Vector2 = c[2] + (centro - (c[1] + c[2]) * 0.5)
	var lado := MapaDescenso.normal_corte(c)
	var piedras: Array[Transform3D] = []
	var t := 0.0
	while t <= a.distance_to(b):
		var punta := a.distance_to(b) > 3.0 and (t < 0.3 or t > a.distance_to(b) - 0.6)
		var g := azar.randf_range(1.6, 2.1) if punta else azar.randf_range(0.6, 1.25)
		var p := a.move_toward(b, t) + lado * azar.randf_range(-0.35, 0.25)
		var alto := g * azar.randf_range(0.5, 0.8)
		var arriba: float = c[3] + azar.randf_range(0.02, 0.12)
		piedras.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled_local(Vector3(g, alto, g * azar.randf_range(0.7, 1.0))),
				Vector3(p.x, arriba - alto * 0.28, p.y)))
		t += g * 0.45
	_repartir("Canto_" + String(c[0]), Geometria.roca(91), _material(&"canto"), piedras)


## La curva noroeste del terraplén no tiene corte (debajo está el arroyo): sus piedras tapan el escalonado del terreno.
func _canto_de_la_orilla() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 63
	var curva := PackedVector2Array([Vector2(30, 115.5), Vector2(30.33, 113.25), Vector2(31.25, 112.33), Vector2(32.5, 112)])
	var piedras: Array[Transform3D] = []
	for i in curva.size() - 1:
		for k in 4:
			var p := curva[i].lerp(curva[i + 1], k / 4.0) + Vector2(azar.randf_range(-0.2, 0.1), azar.randf_range(-0.2, 0.1))
			var g := azar.randf_range(0.5, 0.95)
			var alto := g * azar.randf_range(0.5, 0.8)
			piedras.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled_local(Vector3(g, alto, g * 0.85)),
					Vector3(p.x, MapaDescenso.ALTURA_TERRAPLEN - alto * 0.22, p.y)))
	_repartir("Canto_orilla", Geometria.roca(92), _material(&"canto"), piedras)


func _coberturas() -> void:
	for i in MapaDescenso.ROCAS.size():
		var p: Vector2 = MapaDescenso.ROCAS[i][0]
		var radio: float = MapaDescenso.ROCAS[i][1]
		var suelo := MapaDescenso.altura(p)
		var alto: float = MapaDescenso.ROCAS[i][2]
		var tam := Vector3(radio * 1.5, alto, radio * 1.5)
		_choque("cobertura%d" % i, tam, Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(p.x, suelo + tam.y * 0.5, p.y)))
		var mi := MeshInstance3D.new()
		mi.name = "Cobertura%d" % i
		mi.mesh = Geometria.roca(31 + i)
		mi.material_override = _material(&"roca")
		mi.transform = Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3(radio * 2.0, alto * 1.6, radio * 2.0)),
				Vector3(p.x, suelo + 0.3, p.y))
		_padre.add_child(mi)
		solidos.append(["cobertura%d" % i, p, tam, rad_to_deg(i * 0.7), true])


# La tapa es plana (una caja): sobre un cilindro la cápsula resbala. Lo que se ve es el tronco, debajo de esa tapa.
func _tronco() -> void:
	var a := MapaDescenso.TRONCO_A
	var b := MapaDescenso.TRONCO_B
	var ya := MapaDescenso.ALTURA_BANCAL_B + 0.02
	var yb := MapaDescenso.ALTURA_BANCAL_C + 0.02
	var largo := Vector2(a.distance_to(b), yb - ya).length()
	var centro := Vector3((a.x + b.x) * 0.5, (ya + yb) * 0.5, (a.y + b.y) * 0.5)
	var base := Basis(Vector3.BACK, atan2(yb - ya, b.x - a.x))  # el tronco va a lo largo de X
	var tam := Vector3(largo, 0.3, MapaDescenso.ANCHO_TRONCO)
	_choque("tronco", tam, Transform3D(base, centro - base.y * tam.y * 0.5))
	var radio := MapaDescenso.ANCHO_TRONCO * 0.5
	_padre.add_child(DecoradoTutorial._tronco("Tronco", radio, largo,
			Transform3D(base * Basis(Vector3.BACK, PI * 0.5), centro - base.y * radio)))


func _arbol_hueco() -> void:
	var p := MapaDescenso.ARBOL_HUECO
	var arbol := ArbolRefugio.new()
	arbol.name = "ArbolHueco"
	arbol.radio = MapaDescenso.ARBOL_RADIO
	arbol.boca = MapaDescenso.BOCA_ARBOL.angle()
	arbol.position = Vector3(p.x, MapaDescenso.ALTURA_ZARZAL, p.y)
	_padre.add_child(arbol)
	solidos.append(["arbol_hueco", p, Vector3(2.6, 2.6, 2.6), 0.0, true])


## Los tres braseros del kit (su luz y su sonido son de AtmosferaDescenso), con su choque propio.
func _braseros() -> void:
	for i in MapaDescensoAtmosfera.BRASEROS.size():
		var p := MapaDescensoAtmosfera.BRASEROS[i]
		var brasero := KitDrazgo.crear(&"brasero")
		brasero.name = "Brasero%d" % (i + 1)
		brasero.position = Vector3(p.x, MapaDescenso.altura(p), p.y)
		_padre.add_child(brasero)
		solidos.append([String(brasero.name), p, Vector3(0.9, 1.0, 0.9), 0.0, true])


## La superficie del arroyo: una cinta que sigue su recorrido y baja con él.
func _arroyo() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := MapaDescenso.AGUA.size()
	var izq: Array[Vector3] = []
	var der: Array[Vector3] = []
	for i in n:
		var a: Array = MapaDescenso.AGUA[i]
		var antes: Array = MapaDescenso.AGUA[maxi(i - 1, 0)]
		var despues: Array = MapaDescenso.AGUA[mini(i + 1, n - 1)]
		var lado := Vector2(despues[0] - antes[0], despues[1] - antes[1]).orthogonal().normalized() * (float(a[3]) * 0.5 + 0.3)
		izq.append(Vector3(a[0] + lado.x, a[2], a[1] + lado.y))
		der.append(Vector3(a[0] - lado.x, a[2], a[1] - lado.y))
	for i in n - 1:
		# Sentido horario visto desde arriba, sea cual sea el rumbo del tramo.
		for t: Array in [[izq[i], izq[i + 1], der[i]], [der[i], izq[i + 1], der[i + 1]]]:
			var p0: Vector3 = t[0]
			var arriba := ((t[2] as Vector3) - p0).cross((t[1] as Vector3) - p0).y > 0.0
			for v: Vector3 in [p0, t[1] if arriba else t[2], t[2] if arriba else t[1]]:
				st.add_vertex(v)
	# El vado es más ancho que la cinta: una lámina llana que llega a las dos orillas.
	var r := MapaDescenso.AGUA_VADO
	var y := MapaDescenso.ALTURA_AGUA_VADO + 0.005
	var e := [Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y), Vector3(r.end.x, y, r.end.y),
			Vector3(r.position.x, y, r.end.y)]
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.add_vertex(e[k])
	var material := ShaderMaterial.new()
	material.shader = load("res://arte/shaders/agua.gdshader")
	material.set_shader_parameter(&"rugosidad", 0.7)
	material.set_shader_parameter(&"especular", 0.15)
	material.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
	var mi := MeshInstance3D.new()
	mi.name = "Arroyo"
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_padre.add_child(mi)


## La orilla: piedras medio hundidas y manchas de barro a los dos lados del cauce, fuera de lo pisable o a ras.
func _orilla() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 41
	var piedras: Array[Transform3D] = []
	var barro: Array[Transform3D] = []
	for i in MapaDescenso.AGUA.size() - 1:
		var a := Vector2(MapaDescenso.AGUA[i][0], MapaDescenso.AGUA[i][1])
		var b := Vector2(MapaDescenso.AGUA[i + 1][0], MapaDescenso.AGUA[i + 1][1])
		var lado := (b - a).orthogonal().normalized()
		for k in int(a.distance_to(b) / 0.5):
			var t := k * 0.5 / a.distance_to(b)
			var medio := lerpf(MapaDescenso.AGUA[i][3], MapaDescenso.AGUA[i + 1][3], t) * 0.5
			for s: float in [-1.0, 1.0]:
				var p := a.lerp(b, t) + lado * s * (medio + azar.randf_range(0.15, 0.7))
				if MapaDescenso.AGUA_VADO.grow(0.6).has_point(p) or MapaDescenso.distancia_arcana(p) < 0.5 \
						or _padre.transitable(p) > -0.2:
					continue
				var g := azar.randf_range(0.2, 0.55)
				var base := Basis(Vector3.UP, azar.randf() * TAU)
				var h := _padre.altura(p)
				if azar.randf() < 0.55:
					piedras.append(Transform3D(base.scaled_local(Vector3(g, g * 0.6, g)), Vector3(p.x, h, p.y)))
				else:
					barro.append(Transform3D(base.scaled_local(Vector3(g * 2.2, 0.08, g * 1.6)), Vector3(p.x, h, p.y)))
	_repartir("OrillaPiedras", Geometria.roca(53), _material(&"roca"), piedras)
	_repartir("OrillaBarro", Geometria.roca(54), _material(&"barro"), barro)


## La espuma: donde el arroyo cambia de pendiente (sus saltos) y alrededor de las piedras del vado.
func _espuma() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in range(1, MapaDescenso.AGUA.size() - 1):
		var a: Array = MapaDescenso.AGUA[i - 1]
		var b: Array = MapaDescenso.AGUA[i]
		if a[2] - b[2] < 0.3:
			continue
		var p := Vector2(b[0], b[1])
		var q := Vector2(MapaDescenso.AGUA[i + 1][0], MapaDescenso.AGUA[i + 1][1])
		var abajo := (q - p).normalized()
		var lado := abajo.orthogonal() * float(b[3]) * 0.55
		var fin := p + abajo * 2.4
		var y_fin := lerpf(b[2], MapaDescenso.AGUA[i + 1][2], 2.4 / p.distance_to(q))
		var ini := p - abajo * 0.5
		_quad_espuma(st, [Vector3(ini.x + lado.x, b[2] + 0.04, ini.y + lado.y), Vector3(ini.x - lado.x, b[2] + 0.04, ini.y - lado.y),
				Vector3(fin.x - lado.x, y_fin + 0.04, fin.y - lado.y), Vector3(fin.x + lado.x, y_fin + 0.04, fin.y + lado.y)], [1.0, 1.0, 0.0, 0.0])
	# Un marco alrededor de cada piedra del vado: lo de fuera se desvanece.
	var y := MapaDescenso.ALTURA_AGUA_VADO + 0.03
	for bloque: Array in MapaDescenso.BLOQUES:
		if not String(bloque[0]).begins_with("piedra_vado"):
			continue
		var c: Vector2 = bloque[1]
		var dentro: float = (bloque[2] as Vector2).x * 0.5 - 0.1
		for k in 4:
			var u := Vector2.from_angle(PI * 0.5 * k)
			var v := u.orthogonal()
			var esquinas: Array = []
			for par: Array in [[dentro, -1.0], [dentro + 0.6, -1.0], [dentro + 0.6, 1.0], [dentro, 1.0]]:
				var w: Vector2 = c + u * float(par[0]) + v * float(par[0]) * float(par[1])
				esquinas.append(Vector3(w.x, y, w.y))
			_quad_espuma(st, [esquinas[0], esquinas[1], esquinas[2], esquinas[3]], [1.0, 0.0, 0.0, 1.0])
	var material := ShaderMaterial.new()
	material.shader = load("res://arte/shaders/espuma.gdshader")
	material.render_priority = 1  # encima del agua, que también se dibuja en la pasada de transparencias
	var mi := MeshInstance3D.new()
	mi.name = "Espuma"
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_padre.add_child(mi)


## «v»: las cuatro esquinas en corro; «alfa»: cuánta espuma en cada una.
func _quad_espuma(st: SurfaceTool, v: Array, alfa: Array) -> void:
	var uv := [Vector2(0.15, 0), Vector2(0.85, 0), Vector2(0.85, 2), Vector2(0.15, 2)]
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.set_color(Color(1, 1, 1, alfa[k]))
		st.set_uv(uv[k])
		st.add_vertex(v[k])


## La orla del límite: matas y piedras bajas (menos de 1 m), sin colisión, justo por fuera de lo pisable. Ni en los cortes
## (ahí la pared ya se ve) ni en el agua. Se llama después de construir el suelo.
func construir_orla() -> Array[Callable]:
	var azar := RandomNumberGenerator.new()
	azar.seed = 57
	var matas: Array[Transform3D] = []
	var piedras: Array[Transform3D] = []
	var filas := PackedFloat32Array()
	var z := MapaDescenso.MAPA.position.y
	while z < MapaDescenso.MAPA.end.y:
		filas.append(z)
		z += PASO_ORLA
	var r: Array[Callable] = []
	for desde in range(0, filas.size(), FILAS_ORLA_POR_PASO):
		r.append(_sortear_orla.bind(filas.slice(desde, desde + FILAS_ORLA_POR_PASO), azar, matas, piedras))
	r.append(func() -> void:
		_repartir("OrlaMatas", MallasDescenso.mata(5), Recursos.obtener(&"descenso_mata", MallasDescenso.material_mata), matas)
		_repartir("OrlaPiedras", Geometria.roca(77), _material(&"roca"), piedras))
	return r


func _sortear_orla(filas: PackedFloat32Array, azar: RandomNumberGenerator, matas: Array[Transform3D],
		piedras: Array[Transform3D]) -> void:
	var zona := MapaDescenso.MAPA
	for z: float in filas:
		var x := zona.position.x
		while x < zona.end.x:
			var p := Vector2(x, z) + Vector2(azar.randf_range(-0.35, 0.35), azar.randf_range(-0.35, 0.35))
			x += PASO_ORLA
			if MapaDescenso.distancia_arcana(p) < 0.5:
				continue  # ni en la boca del puente ni debajo de lo arcano
			var s := _padre.transitable(p)
			if s > -ORLA_DESDE or s < -ORLA_HASTA or _padre.nivel.transitable(p + _padre.desplazamiento()) > -ORLA_DESDE:
				continue
			var w := MapaDescenso.agua_en(p)
			var h := _padre.altura(p)
			if w.x < w.z + 0.3 or absf(_padre.altura(p + Vector2(0.5, 0)) - h) > 0.4 or absf(_padre.altura(p + Vector2(0, 0.5)) - h) > 0.4:
				continue
			var base := Basis(Vector3.UP, azar.randf() * TAU)
			var tam := azar.randf_range(0.7, 1.2)
			if azar.randf() < 0.35:
				piedras.append(Transform3D(base.scaled(Vector3(0.55, 0.45, 0.55) * tam), Vector3(p.x, h + 0.05, p.y)))
			else:
				matas.append(Transform3D(base.scaled(Vector3(0.7, 0.55, 0.7) * tam), Vector3(p.x, h + 0.1, p.y)))
			orla.append(p)


func _repartir(nombre: String, malla: Mesh, material: Material, puestos: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = puestos.size()
	for i in puestos.size():
		mm.set_instance_transform(i, puestos[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nombre
	mmi.multimesh = mm
	mmi.material_override = material
	_padre.add_child(mmi)


func _caja(nombre: String, centro: Vector2, y: float, tam: Vector3, giro: float, cima: Color) -> void:
	var t := Transform3D(Basis(Vector3.UP, giro), Vector3(centro.x, y, centro.y))
	_choque(nombre, tam, t)
	var mi := MeshInstance3D.new()
	mi.name = nombre.to_pascal_case()
	mi.mesh = MallasDescenso.roca(tam, hash(nombre) % 1000, cima)
	mi.material_override = Recursos.obtener(&"descenso_roca_facetada", MallasDescenso.material_roca)
	mi.transform = t.translated(Vector3.UP * SOBRE_SUELO)
	_padre.add_child(mi)
	solidos.append([nombre, centro, tam, rad_to_deg(giro), true])


func _choque(nombre: String, tam: Vector3, t: Transform3D) -> void:
	var col := CollisionShape3D.new()
	col.name = nombre
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	col.transform = t
	_rocas.add_child(col)


func _material(clase: StringName) -> StandardMaterial3D:
	const COLORES := {&"roca": Color("56524c"), &"canto": Color("47433b"), &"barro": Color("2e2a24")}
	return Recursos.obtener(StringName("descenso_" + clase), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = COLORES[clase]
		m.roughness = 1.0
		return m)
