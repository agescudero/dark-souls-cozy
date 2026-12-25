class_name AparienciaJugador
extends RefCounted
## Componente del caballero: su aspecto. Enseña u oculta las piezas del equipo y pone la sombra de mancha bajo
## los pies. (Ya no hay silueta «rayos X»: lo que le tapa se vuelve transparente,
## ver arte/shaders/no_tapar.gdshaderinc.)
## Solo toca lo visual: las reglas del equipo están en Equipo y sus efectos en Jugador.equipar().

var torso: Node3D
var escudo: Node3D
var cristal: Node3D  ## remate del bastón: de ahí sale la bola de fuego

## Con la túnica, la capa granate es más ancha y las armas guardadas van más atrás (fundas.py, FUNDAS_TUNICA, pasado
## de Blender a Godot: su +Y, la espalda, es el -Z de Godot).
const FUNDAS_TUNICA := Vector3(0, 0, -0.115)

var _modelo: Node3D
var _piezas := {}  ## categoría (id de pieza: coraza, tunica, espada, baston, escudo) → Array de mallas
## Copias de las armas a la espalda (tarea guardar-armas; nodos «funda_*» bajo «fundas», arte/.../fundas.py):
## categoría (espada, baston, escudo) → Array de mallas. Vacío en modelos sin fundas.
var _espalda := {}
var _fundas: Node3D  ## grupo de las copias (se importa oculto: ver importar_personaje.gd)
var _equipo: Equipo
var _en_espalda := false


func _init(personaje: Node3D, modelo: Node3D) -> void:
	_modelo = modelo
	torso = modelo.find_child("torso", true, false)
	escudo = modelo.find_child("escudo_borde", true, false)
	cristal = modelo.find_child("baston_cristal", true, false)
	_fundas = modelo.find_child("fundas", true, false)
	_preparar_mallas()
	_clasificar_piezas()
	personaje.add_child(_sombra())


## Enseña solo lo que se lleva puesto (las armas, en la mano o a la espalda según poner_en_espalda()).
func aplicar(equipo: Equipo) -> void:
	_equipo = equipo
	var puestas: Array[StringName] = [equipo.vestimenta, equipo.arma, equipo.defensa]
	for k: StringName in _piezas:
		var en_mano := not (_en_espalda and _espalda.has(k))
		for mi: MeshInstance3D in _piezas[k]:
			mi.visible = k in puestas and en_mano
	for k: StringName in _espalda:
		for mi: MeshInstance3D in _espalda[k]:
			mi.visible = k in puestas and _en_espalda
	if _fundas:
		_fundas.visible = _en_espalda
		_fundas.position = FUNDAS_TUNICA if equipo.vestimenta == Equipo.TUNICA else Vector3.ZERO


## Armas a la espalda (true) o en la mano. Cambiar de sitio es mostrar unas mallas y ocultar otras.
func poner_en_espalda(si: bool) -> void:
	_en_espalda = si
	if _equipo:
		aplicar(_equipo)


func en_espalda() -> bool:
	return _en_espalda


## Mallas de un arma a la espalda (para las pruebas).
func mallas_espalda(pieza: StringName) -> Array:
	return _espalda.get(pieza, [])


func mallas(pieza: StringName) -> Array:
	return _piezas.get(pieza, [])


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
		if nombre.begins_with("funda_"):
			var arma: StringName = Equipo.ESPADA
			if _cuelga_de(mi, "funda_baston"):
				arma = Equipo.BASTON
			elif _cuelga_de(mi, "funda_escudo"):
				arma = Equipo.ESCUDO
			if not _espalda.has(arma):
				_espalda[arma] = []
			(_espalda[arma] as Array).append(mi)
			continue
		if mi.has_meta(Piezas.CATEGORIA):  # fundida: ya dice de qué pieza es
			(_piezas[mi.get_meta(Piezas.CATEGORIA)] as Array).append(mi)
			continue
		if nombre.begins_with("mago_"):  # su tela (las mallas rígidas ya traen la categoría)
			cat = Equipo.TUNICA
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


## Enciende o apaga el cristal del bastón (el gesto del primer fuego, `PrimerFuego`): una luz naranja como la de la bola y su malla emisiva.
func encender_cristal(encendido: bool) -> void:
	if not cristal:
		return
	var luz := cristal.get_node_or_null(^"LuzGesto") as OmniLight3D
	if encendido and not luz:
		luz = OmniLight3D.new()
		luz.name = "LuzGesto"
		luz.light_color = Color(1.0, 0.55, 0.2)
		luz.light_energy = 1.6
		luz.omni_range = 2.5
		luz.shadow_enabled = false
		cristal.add_child(luz)
	if luz:
		luz.visible = encendido
	var malla := cristal as MeshInstance3D
	if malla:
		malla.material_override = Recursos.obtener(&"cristal_baston_encendido", func() -> StandardMaterial3D:
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(1.0, 0.7, 0.3)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.5, 0.15)
			m.emission_energy_multiplier = 3.0
			return m) if encendido else null


## ¿Está encendido ahora? (lo lee el piloto)
func cristal_encendido() -> bool:
	if not cristal:
		return false
	var luz := cristal.get_node_or_null(^"LuzGesto") as OmniLight3D
	return luz != null and luz.visible
