class_name DecoradoSello
extends RefCounted
## El decorado con colisión del tramo 4 (datos de MapaSello), con piezas del kit drazgo (tarea t4-atmosfera): muros del pasillo
## (`muro_alto_2`, 2,56 m), muros de 5 m de la sala (`muro_monumental` lisos y contrafuertes, como la cámara), pretiles de 1 m
## (`muro_bajo_2`; en el mirador, `balaustrada_entera_2`), el relieve del bastón, los dos pedestales, la puerta grande cerrada, las
## rocas del mirador y el mástil de la antorcha. La colisión sigue siendo la de las cajas de siempre (una por pieza de 2 m).
## La luz y todo lo demás es de AtmosferaSello.

const PIEDRA_KIT := "drazgo_verde"
const FONDO_MURO := 6.0  ## m que se entierra la caja bajo el suelo: fuera de los muros, el terreno de al lado queda más bajo
## Pieza del kit de cada tipo de muro: [id, ancho de su planta en X, fondo en Z, alto].
const PIEZA_PASILLO := [&"muro_alto_2", 2.0, 1.0, 2.56]
const PIEZA_PRETIL := [&"muro_bajo_2", 2.0, 1.0, 1.0]
const PIEZA_BALAUSTRADA := [&"balaustrada_entera_2", 2.0, 0.5, 1.0]
const GROSOR_BALAUSTRADA := 0.7  ## los muros más finos que esto son la balaustrada del mirador
## Los muros de 5 m de la sala: [pieza, centro, giro Y en grados]. La cara lisa mira a la sala; las diagonales y las esquinas se
## solapan y las cubren los contrafuertes. Sin grabados (los cinco son de la cámara).
const MONUMENTALES := [
	[&"muro_monumental_4", Vector2(22.5, 22.5), 90.0], [&"muro_monumental_4", Vector2(22.5, 18.5), 90.0],
	[&"muro_monumental_2", Vector2(22.5, 15.5), 90.0],
	[&"muro_monumental_4", Vector2(23.645, 12.645), 45.0], [&"muro_monumental_4", Vector2(26.9, 11.5), 0.0],
	[&"muro_monumental_4", Vector2(37.1, 11.5), 0.0], [&"muro_monumental_4", Vector2(40.355, 12.645), -45.0],
	[&"contrafuerte_monumental", Vector2(23.2, 13.8), 45.0], [&"contrafuerte_monumental", Vector2(24.9, 12.1), 45.0],
	[&"contrafuerte_monumental", Vector2(39.1, 12.1), -45.0], [&"contrafuerte_monumental", Vector2(40.8, 13.8), -45.0],
	[&"contrafuerte_monumental", Vector2(23.2, 24.1), 0.0],
]
## Escombros de la balaustrada (pieza `balaustrada_caida_2`), por el lado del acantilado, sin choque: [sitio, giro en grados].
const ESCOMBROS := [[Vector2(24.0, 1.6), 20.0], [Vector2(34.6, 1.5), -15.0]]

var _padre: Node3D
## Lo que tiene colisión, para que no se esparza nada encima: [nombre, centro, tamaño, giro Y en grados, colisión].
var solidos: Array = []
var puerta: PuertaDrazga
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
	for n in MapaSello.MUROS.size():
		r.append(_muro.bind(n, MapaSello.MUROS[n]))
	r.append_array([_monumental, _escombros, _pedestales, _rocas, _relieve, _antorcha, _puerta])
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
		var cuantas := maxi(ceili(largo / MapaSello.LARGO_PIEZA), 1)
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
	var suelo := minf(MapaSello.altura(a), minf(MapaSello.altura(b), MapaSello.altura(centro)))
	var techo := maxf(MapaSello.altura(a), maxf(MapaSello.altura(b), MapaSello.altura(centro))) + alto
	var tam := Vector3(a.distance_to(b), techo - suelo + FONDO_MURO, grosor)
	var giro := -(b - a).angle()
	var t := Transform3D(Basis(Vector3.UP, giro), Vector3(centro.x, techo - tam.y * 0.5, centro.y))
	var col := CollisionShape3D.new()
	col.name = nombre
	col.shape = _forma_caja(tam)
	col.transform = t
	_muros.add_child(col)
	solidos.append([nombre, centro, tam, rad_to_deg(giro), true])
	if alto >= MapaSello.ALTO_MURO_SALA:
		return  # lo viste el kit: _monumental()
	var datos: Array = PIEZA_PASILLO if alto == MapaSello.ALTO_MURO_PASILLO else (
			PIEZA_BALAUSTRADA if grosor < GROSOR_BALAUSTRADA else PIEZA_PRETIL)
	_pieza_kit(nombre + "Kit", datos, a, b, grosor, suelo, techo - suelo)


## Una pieza del kit estirada al largo y al grosor del muro; en la escalinata, también en alto para llegar a la misma coronación.
func _pieza_kit(nombre: String, datos: Array, a: Vector2, b: Vector2, grosor: float, suelo: float, alto: float) -> void:
	var pieza := KitDrazgo.crear(datos[0])
	pieza.name = nombre
	_sin_choque(pieza)
	var centro := (a + b) * 0.5
	var escala := Vector3(a.distance_to(b) / float(datos[1]), alto / float(datos[3]), grosor / float(datos[2]))
	pieza.transform = Transform3D(Basis(Vector3.UP, -(b - a).angle()) * Basis.from_scale(escala), Vector3(centro.x, suelo, centro.y))
	_padre.add_child(pieza)


func _sin_choque(pieza: Node3D) -> void:
	var choque := pieza.get_node_or_null(^"Choque")
	if choque:
		pieza.remove_child(choque)
		choque.free()


func _forma_caja(tam: Vector3) -> BoxShape3D:
	return Recursos.obtener(StringName("sello_caja_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxShape3D:
				var f := BoxShape3D.new()
				f.size = tam
				return f)


## Los muros de 5 m de la sala: sin choque propio (lo da la caja), salvo los contrafuertes.
func _monumental() -> void:
	for n in MONUMENTALES.size():
		var d: Array = MONUMENTALES[n]
		var p: Vector2 = d[1]
		var pieza := KitDrazgo.crear(d[0])
		pieza.name = "%s%d" % [String(d[0]).capitalize().replace(" ", ""), n]
		pieza.position = Vector3(p.x, MapaSello.altura(p), p.y)
		pieza.rotation_degrees.y = d[2]
		if d[0] != &"contrafuerte_monumental":
			_sin_choque(pieza)
		else:
			solidos.append([pieza.name, p, Vector3(1.0, 5.0, 1.0), d[2], true])
		_padre.add_child(pieza)


## Los trozos caídos de la balaustrada, por fuera, sin choque: el mirador se ve gastado sin abrir ningún paso.
func _escombros() -> void:
	for n in ESCOMBROS.size():
		var d: Array = ESCOMBROS[n]
		var p: Vector2 = d[0]
		var pieza := KitDrazgo.crear(&"balaustrada_caida_2")
		pieza.name = "Escombro%d" % n
		pieza.position = Vector3(p.x, MapaSello.altura(p) - 0.1, p.y)
		pieza.rotation_degrees.y = d[1]
		_sin_choque(pieza)
		_padre.add_child(pieza)


## El mástil de la antorcha del pasillo (exento, delante del muro norte). La luz y las chispas son de AtmosferaSello.
func _antorcha() -> void:
	var t := MapaSelloAtmosfera.ANTORCHA
	var tam := Vector3(0.15, 1.4, 0.15)
	var antorcha := DecoradoTutorial.antorcha(tam)
	antorcha.name = "Antorcha"
	antorcha.position = Vector3(t.x, MapaSello.altura(t), t.y)
	_padre.add_child(antorcha)
	solidos.append(["Antorcha", t, tam, 0.0, true])


## Los dos pedestales de la sala (pieza `pedestal_alto` del kit: plinto de 2,4 × 1,3 m, que no se sube —el salto es de 1 m—, y columna de radio
## 0,35 hasta 3,0 m). Su choque es el del kit. El cristal que flota sobre cada uno lo pone `SalaSello`.
func _pedestales() -> void:
	for n in MapaSello.PEDESTALES.size():
		var d: Array = MapaSello.PEDESTALES[n]
		var c: Vector2 = d[0]
		var lado: float = d[1]
		var alto: float = d[2]
		var p := KitDrazgo.crear(&"pedestal_alto")
		p.name = "Pedestal%d" % n
		p.position = Vector3(c.x, MapaSello.altura(c), c.y)
		_padre.add_child(p)
		solidos.append(["Pedestal%d" % n, c, Vector3(lado, alto, lado), 0.0, true])


func _rocas() -> void:
	for n in MapaSello.ROCAS.size():
		var d: Array = MapaSello.ROCAS[n]
		var c: Vector2 = d[0]
		var radio: float = d[1]
		var mi := MeshInstance3D.new()
		mi.name = "Roca%d" % n
		mi.mesh = Recursos.obtener(&"sello_roca", Geometria.roca.bind(61))
		mi.material_override = KitDrazgo.material("drazgo_verde_osc")
		mi.scale = Vector3(radio, radio, radio) * 1.1
		mi.position = Vector3(c.x, MapaSello.altura(c) + radio * 0.3, c.y)
		_padre.add_child(mi)
		var cuerpo := StaticBody3D.new()
		cuerpo.name = "Roca%dColision" % n
		cuerpo.collision_layer = Capas.ESCENARIO
		cuerpo.collision_mask = 0
		cuerpo.position = Vector3(c.x, MapaSello.altura(c), c.y)
		var col := CollisionShape3D.new()
		col.shape = Recursos.obtener(StringName("sello_prisma_%d_%d" % [roundi(radio * 100), roundi(radio * 100)]),
				KitDrazgo._prisma.bind(radio, radio * 0.9))
		cuerpo.add_child(col)
		_padre.add_child(cuerpo)
		solidos.append(["Roca%d" % n, c, Vector3(radio * 2.0, radio, radio * 2.0), 0.0, true])


## El relieve: la pieza `relieve_baston` del kit (la figura con túnica que apunta su bastón a un cristal alto) colgada del chaflán,
## mirando al sureste. Sin choque ni luz propia: solo se lee si se mira.
func _relieve() -> void:
	var a: Vector2 = MapaSello.RELIEVE[0]
	var b: Vector2 = MapaSello.RELIEVE[1]
	var medio := (a + b) * 0.5
	var panel := KitDrazgo.crear(&"relieve_baston")
	panel.name = "Relieve"
	_sin_choque(panel)
	panel.transform = Transform3D(Basis(Vector3.UP, -(b - a).angle()) * Basis.from_scale(Vector3(a.distance_to(b) / 2.7, 1, 1)),
			Vector3(medio.x, MapaSello.altura(medio) + MapaSello.ALTO_RELIEVE, medio.y))
	_padre.add_child(panel)


## La puerta grande, cerrada: la pieza `puerta_losa_grande` del kit (marco, losa y sello partido), a lo largo de X, con el frente a +Z (la sala).
func _puerta() -> void:
	puerta = PuertaDrazga.new()
	puerta.name = "PuertaSello"
	puerta.pieza = PuertaDrazga.PIEZA_GRANDE
	puerta.tam = MapaSello.PUERTA_TAM
	puerta.alto_colision = MapaSello.PUERTA_TAM.y
	puerta.position = Vector3(MapaSello.PUERTA.x, MapaSello.altura(MapaSello.PUERTA), MapaSello.PUERTA.y)
	_padre.add_child(puerta)
