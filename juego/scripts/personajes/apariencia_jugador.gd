class_name AparienciaJugador
extends RefCounted
## Componente del caballero: su aspecto. Enseña u oculta las piezas del equipo y pone la sombra de mancha bajo
## los pies. (Ya no hay silueta «rayos X»: lo que le tapa se vuelve transparente,
## ver arte/shaders/no_tapar.gdshaderinc.)
## Solo toca lo visual: las reglas del equipo están en Equipo y sus efectos en Jugador.equipar().

var torso: Node3D
var escudo: Node3D
var cristal: Node3D  ## remate del bastón: de ahí sale la bola de fuego

var _modelo: Node3D
var _piezas := {}  ## categoría (id de pieza: coraza, tunica, espada, baston, escudo) → Array de mallas


func _init(personaje: Node3D, modelo: Node3D) -> void:
	_modelo = modelo
	torso = modelo.find_child("torso", true, false)
	escudo = modelo.find_child("escudo_borde", true, false)
	cristal = modelo.find_child("baston_cristal", true, false)
	_preparar_mallas()
	_clasificar_piezas()
	personaje.add_child(_sombra())


## Enseña solo lo que se lleva puesto.
func aplicar(equipo: Equipo) -> void:
	var puestas: Array[StringName] = [equipo.vestimenta, equipo.arma, equipo.defensa]
	for k: StringName in _piezas:
		for mi: MeshInstance3D in _piezas[k]:
			mi.visible = k in puestas


## Dónde se clava una flecha: en el escudo si se ha parado, en el torso si ha herido.
func punto_anclaje(en_escudo: bool) -> Node3D:
	if en_escudo and escudo:
		return escudo
	return torso if torso else _modelo


func _preparar_mallas() -> void:
	for n: Node in _modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		# Capa visual 2: la sombra de mancha no se proyecta sobre el propio caballero.
		mi.layers = 2
		# Material propio de este caballero (copia): así lo que se le cambie en juego no toca el material
		# compartido del .glb importado, que usan también otros personajes.
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat is BaseMaterial3D:
				mi.set_surface_override_material(i, mat.duplicate())


## Reparte las mallas del modelo por la pieza de equipo a la que pertenecen, según su nombre y de quién
## cuelgan (ver arte/personajes/caballero/hechicero_v2.py). Cada vestimenta trae su capa: la del caballero
## (capa_tela) es de la coraza; la del mago (mago_capa_*), de la túnica.
func _clasificar_piezas() -> void:
	for k: StringName in [Equipo.CORAZA, Equipo.TUNICA, Equipo.ESPADA, Equipo.BASTON, Equipo.ESCUDO]:
		_piezas[k] = []
	for n: Node in _modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var nombre := String(mi.name)
		var cat: StringName = Equipo.CORAZA
		if nombre.begins_with("mago_"):
			cat = Equipo.TUNICA
		elif _cuelga_de(mi, "baston"):
			cat = Equipo.BASTON
		elif _cuelga_de(mi, "mano_R"):
			cat = Equipo.ESPADA
		elif _cuelga_de(mi, "mano_L"):
			cat = Equipo.ESCUDO
		(_piezas[cat] as Array).append(mi)


func _cuelga_de(n: Node, padre: String) -> bool:
	var p := n.get_parent()
	while p and p != _modelo:
		if p.name == padre:
			return true
		p = p.get_parent()
	return false


## Sombra de mancha justo debajo: en vista isométrica es la referencia que dice dónde vas a caer.
func _sombra() -> Decal:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.45))
	g.set_color(1, Color(0, 0, 0, 0.0))
	g.add_point(0.55, Color(0, 0, 0, 0.4))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var d := Decal.new()
	d.name = "Sombra"
	d.texture_albedo = tex
	d.size = Vector3(0.8, 4.0, 0.8)
	d.position = Vector3(0, 0.3, 0)
	d.cull_mask = 1
	return d
