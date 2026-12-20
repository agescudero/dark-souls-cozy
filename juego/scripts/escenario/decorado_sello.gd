class_name DecoradoSello
extends RefCounted
## El decorado con colisión del tramo 4, en greybox (datos de MapaSello): muros como cajas (3,5 m al oeste y al norte del
## pasillo, 5 m al norte, noroeste, noreste y oeste de la sala, pretil de 1 m en el resto y en la balaustrada del mirador),
## la puerta grande cerrada, los dos pedestales, el panel de relieve del chaflán y las rocas del mirador. Todo con la
## piedra del kit drazgo (se vuelve transparente si tapa al caballero). Sin luces: es de la tarea t4-atmosfera.

const PIEDRA_KIT := "drazgo_verde"
const FONDO_MURO := 6.0  ## m que se entierra la caja bajo el suelo: fuera de los muros, el terreno de al lado queda más bajo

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
	for n in MapaSello.MUROS.size():
		_muro(n, MapaSello.MUROS[n])
	_pedestales()
	_rocas()
	_relieve()
	_puerta()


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
	_malla(nombre + "Malla", tam, t)


func _forma_caja(tam: Vector3) -> BoxShape3D:
	return Recursos.obtener(StringName("sello_caja_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxShape3D:
				var f := BoxShape3D.new()
				f.size = tam
				return f)


## Una caja con la piedra del kit (la compartida: se desvanece si tapa al caballero).
func _malla(nombre: String, tam: Vector3, t: Transform3D) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = Recursos.obtener(StringName("sello_malla_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxMesh:
				var m := BoxMesh.new()
				m.size = tam
				return m)
	mi.material_override = KitDrazgo.material(PIEDRA_KIT)
	mi.transform = t
	_padre.add_child(mi)


## Los dos plintos de la sala: cajas macizas (no se suben: el salto es de 1 m). El cristal y la columna son de t4-sala-sello.
func _pedestales() -> void:
	for n in MapaSello.PEDESTALES.size():
		var d: Array = MapaSello.PEDESTALES[n]
		var c: Vector2 = d[0]
		var lado: float = d[1]
		var alto: float = d[2]
		var tam := Vector3(lado, alto, lado)
		var t := Transform3D(Basis.IDENTITY, Vector3(c.x, MapaSello.altura(c) + alto * 0.5, c.y))
		var col := CollisionShape3D.new()
		col.name = "Pedestal%d" % n
		col.shape = _forma_caja(tam)
		col.transform = t
		_muros.add_child(col)
		_malla("Pedestal%dMalla" % n, tam, t)
		solidos.append(["Pedestal%d" % n, c, tam, 0.0, true])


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


## El relieve: un panel liso del kit (el motivo es de `kit-drazgo-sello`) en el chaflán, mirando al sureste. Sin choque.
func _relieve() -> void:
	var a: Vector2 = MapaSello.RELIEVE[0]
	var b: Vector2 = MapaSello.RELIEVE[1]
	var medio := (a + b) * 0.5
	var panel := KitDrazgo.crear(&"panel_relieve")
	panel.name = "Relieve"
	var choque := panel.get_node_or_null(^"Choque")
	if choque:
		panel.remove_child(choque)
		choque.free()
	panel.transform = Transform3D(Basis(Vector3.UP, -(b - a).angle()) * Basis.from_scale(Vector3(a.distance_to(b) / 6.0, 1, 0.6)),
			Vector3(medio.x, MapaSello.altura(medio) + MapaSello.ALTO_RELIEVE, medio.y))
	_padre.add_child(panel)


## La puerta grande, cerrada: la losa del kit estirada a 6 × 4,5 m, a lo largo de X, en el vano del muro norte de la sala.
func _puerta() -> void:
	puerta = PuertaDrazga.new()
	puerta.name = "PuertaSello"
	puerta.tam = MapaSello.PUERTA_TAM
	puerta.alto_colision = MapaSello.PUERTA_TAM.y
	puerta.rotation.y = PI / 2.0  # la losa es fina en X y ancha en Z: se gira para cerrar el vano en X
	puerta.position = Vector3(MapaSello.PUERTA.x, MapaSello.altura(MapaSello.PUERTA), MapaSello.PUERTA.y)
	_padre.add_child(puerta)
