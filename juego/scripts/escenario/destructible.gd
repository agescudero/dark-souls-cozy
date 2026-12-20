class_name Destructible
extends StaticBody3D
## Objeto rompible (vasija o caja). Se modela por código en _ready: basta con colocarlo en la escena y elegir
## el tipo. (No es @tool: no se ve en el editor, pero así puede usar los autoloads; ver docs/arquitectura.md.)
## Al recibir golpes suficientes se sustituye por trozos con física que salen despedidos y se encogen.

enum Tipo { VASIJA, CAJA }

@export var tipo := Tipo.VASIJA:
	set(v):
		tipo = v
		if is_inside_tree():
			_construir()

## Monedas de oro que suelta al romperse (MonedaOro; tarea mas-mejoras-tutorial). En la demo, 0.
@export var oro := 0

const COLOR_BARRO := Color("9A5A3C")
const COLOR_BARRO_OSCURO := Color("6B3A26")
const COLOR_MADERA := Color("7A5532")
const COLOR_MADERA_OSCURA := Color("4A3220")

var _vida := 1
var _roto := false


## ¿Está rota (oculta hasta el próximo reinicio del mundo)?
func esta_roto() -> bool:
	return _roto
var _colores: Array[Color] = []
var _alto := 0.5


func _ready() -> void:
	add_to_group(&"destructibles")
	add_to_group(ReinicioMundo.GRUPO)
	collision_layer = Capas.DESTRUCTIBLES  # el jugador choca con ellos y su espada los busca
	collision_mask = 0
	_construir()


func _construir() -> void:
	for h in get_children():
		h.queue_free()
	var forma: Shape3D
	if tipo == Tipo.VASIJA:
		_vida = 1
		_alto = 0.55
		_colores = [COLOR_BARRO, COLOR_BARRO_OSCURO]
		add_child(_malla_vasija())
		var c := CylinderShape3D.new()
		c.radius = 0.22
		c.height = _alto
		forma = c
	else:
		_vida = 2
		_alto = 0.6
		_colores = [COLOR_MADERA, COLOR_MADERA_OSCURA]
		_malla_caja()
		var b := BoxShape3D.new()
		b.size = Vector3.ONE * _alto
		forma = b
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position.y = _alto * 0.5
	add_child(col)


## Vasija por revolución de un perfil (radio, altura) con 16 lados y sombreado suave (se ve redonda).
func _malla_vasija() -> MeshInstance3D:
	var perfil: Array[Vector2] = [
		Vector2(0.0, 0.0), Vector2(0.14, 0.0), Vector2(0.21, 0.1), Vector2(0.235, 0.24),
		Vector2(0.19, 0.4), Vector2(0.1, 0.47), Vector2(0.125, 0.55), Vector2(0.0, 0.55),
	]
	var lados := 16
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in perfil.size() - 1:
		# Grupos suaves: las normales se promedian entre caras vecinas del mismo grupo. El costado, en uno; el fondo
		# y la boca, cada uno en el suyo, para que su canto siga nítido.
		st.set_smooth_group(2 if i == 0 else (1 if i == perfil.size() - 2 else 0))
		var col := COLOR_BARRO_OSCURO if i == 3 or i == 5 else COLOR_BARRO  # franjas decorativas
		st.set_color(col)
		for s in lados:
			var a0 := TAU * s / lados
			var a1 := TAU * (s + 1) / lados
			var p := perfil[i]
			var q := perfil[i + 1]
			var v00 := Vector3(cos(a0) * p.x, p.y, sin(a0) * p.x)
			var v01 := Vector3(cos(a1) * p.x, p.y, sin(a1) * p.x)
			var v10 := Vector3(cos(a0) * q.x, q.y, sin(a0) * q.x)
			var v11 := Vector3(cos(a1) * q.x, q.y, sin(a1) * q.x)
			# Godot toma como cara delantera la que se recorre en sentido horario vista desde fuera. Al revés,
			# solo se pintaban las caras interiores y la mitad baja de la vasija parecía transparente.
			st.add_vertex(v00); st.add_vertex(v11); st.add_vertex(v10)
			st.add_vertex(v00); st.add_vertex(v01); st.add_vertex(v11)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true  # los colores de la paleta están en sRGB, como los de la biblia de arte
	mat.roughness = 0.9
	_con_grano(mat, 0.4)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.name = "Malla"
	return mi


func _malla_caja() -> void:
	var raiz := Node3D.new()
	raiz.name = "Malla"
	add_child(raiz)
	var l := _alto
	var madera := StandardMaterial3D.new()
	madera.albedo_color = COLOR_MADERA
	madera.roughness = 1.0
	var marco := StandardMaterial3D.new()
	marco.albedo_color = COLOR_MADERA_OSCURA
	marco.roughness = 1.0
	_con_grano(madera, 0.6)
	_con_grano(marco, 0.6)
	_pieza(raiz, Vector3.ONE * (l - 0.02), Vector3(0, l * 0.5, 0), madera)
	var g := 0.07  # grosor del listón del marco
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			_pieza(raiz, Vector3(g, l, g), Vector3(x * (l - g) * 0.5, l * 0.5, z * (l - g) * 0.5), marco)
	for y: float in [g * 0.5, l - g * 0.5]:
		for x: int in [-1, 1]:
			_pieza(raiz, Vector3(g, g, l), Vector3(x * (l - g) * 0.5, y, 0), marco)
		for z: int in [-1, 1]:
			_pieza(raiz, Vector3(l, g, g), Vector3(0, y, z * (l - g) * 0.5), marco)


## Acabado como el de los personajes (arte/importar_personaje.gd): grano en el color y bultos en la luz,
## proyectados desde los ejes del objeto.
func _con_grano(mat: StandardMaterial3D, relieve: float) -> void:
	Geometria.con_grano(mat, 4.0, relieve)


func _pieza(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material) -> void:
	var m := BoxMesh.new()
	m.size = tam
	m.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = pos
	padre.add_child(mi)


## Contrato «golpeable» (ver Golpe). Un golpe fuerte (≥ Golpe.ROMPE_DE_UNA) cuenta doble: rompe la caja de una vez.
func recibir_golpe(golpe: Golpe) -> StringName:
	_vida -= 1 if golpe.fuerza < Golpe.ROMPE_DE_UNA else 2
	var empuje := (global_position - golpe.origen) * Vector3(1, 0, 1)
	empuje = empuje.normalized() if empuje.length() > 0.01 else Vector3.FORWARD
	if _vida > 0:
		_tambalear(empuje)
	else:
		_romper(empuje, golpe.fuerza)
	return Golpe.HERIDO


## Material de los trozos de un color: uno por color, compartido por todos los trozos (antes, uno por trozo).
static func _material_trozo(color: Color) -> StandardMaterial3D:
	return Recursos.obtener("trozo_" + color.to_html(), func() -> StandardMaterial3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		return mat)


func _tambalear(empuje: Vector3) -> void:
	var malla: Node3D = get_node(^"Malla")
	var eje := Vector3.UP.cross(empuje).normalized()
	var t := create_tween()
	t.tween_property(malla, "basis", Basis(eje, 0.18), 0.05)
	t.tween_property(malla, "basis", Basis(eje, -0.08), 0.1)
	t.tween_property(malla, "basis", Basis.IDENTITY, 0.12)


func _romper(empuje: Vector3, fuerza: float) -> void:
	var mundo := get_parent()
	var base := global_position
	for i in 10 if tipo == Tipo.VASIJA else 12:
		var trozo := RigidBody3D.new()
		trozo.collision_layer = Capas.ESCOMBROS
		trozo.collision_mask = Capas.ANDAR  # solo chocan con el escenario
		trozo.mass = 0.2
		var tam := Vector3(randf_range(0.07, 0.16), randf_range(0.05, 0.12), randf_range(0.07, 0.16))
		if tipo == Tipo.CAJA:
			tam = Vector3(randf_range(0.06, 0.1), randf_range(0.06, 0.1), randf_range(0.2, 0.4))
		var malla := BoxMesh.new()
		malla.size = tam
		malla.material = _material_trozo(_colores[i % _colores.size()])
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		trozo.add_child(mi)
		var forma := BoxShape3D.new()
		forma.size = tam
		var col := CollisionShape3D.new()
		col.shape = forma
		trozo.add_child(col)
		mundo.add_child(trozo)
		var alrededor := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		trozo.global_position = base + Vector3(0, randf_range(0.1, _alto), 0) + alrededor * 0.12
		trozo.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
		trozo.linear_velocity = empuje * (1.5 + fuerza) + alrededor * 1.6 + Vector3.UP * randf_range(2.0, 3.6)
		trozo.angular_velocity = Vector3(randf_range(-12, 12), randf_range(-12, 12), randf_range(-12, 12))
		var t := trozo.create_tween()
		t.tween_interval(randf_range(1.2, 2.0))
		t.tween_property(mi, "scale", Vector3.ONE * 0.01, 0.35)
		t.tween_callback(trozo.queue_free)
	Efectos.polvo(mundo, base + Vector3.UP * _alto * 0.4)
	if oro > 0:
		MonedaOro.soltar(mundo, base, empuje, oro)
	# No se borra: se oculta y deja de estorbar, y reiniciar_mundo() la devuelve entera (muerte-souls).
	_roto = true
	visible = false
	collision_layer = 0
	remove_from_group(&"destructibles")


## Contrato «reiniciables» (ReinicioMundo): la vasija o caja rota vuelve entera, con su oro.
func reiniciar_mundo() -> void:
	if not _roto:
		_vida = 1 if tipo == Tipo.VASIJA else 2
		return
	_roto = false
	_vida = 1 if tipo == Tipo.VASIJA else 2  # la malla (también la vestida) sigue ahí, oculta
	visible = true
	collision_layer = Capas.DESTRUCTIBLES
	add_to_group(&"destructibles")


## Cambia su malla por otra (un decorado con el mismo tamaño: en el tutorial, la caja de madera con veta de
## DecoradoTutorial). La colisión, la vida y los trozos no cambian.
func vestir(malla: Node3D) -> void:
	var vieja := get_node_or_null(^"Malla")
	if vieja:
		remove_child(vieja)
		vieja.queue_free()
	malla.name = "Malla"
	add_child(malla)
