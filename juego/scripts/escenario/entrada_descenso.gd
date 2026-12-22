class_name EntradaDescenso
extends Node3D
## La entrada del tramo 5 (tarea t5-titulo-caido; tutorial_05_prompt.md, beats ①–③), en las coordenadas del tramo: el
## nombre de la zona al empezar a bajar, el caballero de la capa verde con su memorial («descenso») y la vasija del
## bancal C. Los datos, en MapaDescenso.

const VERDE := Color("4F5D33")  ## capa, penacho y cinta, sin apagar: que se lea que es otro caballero
const ID_MEMORIAL := &"descenso"

var cuerpo: CuerpoCaido
var memorial: Memorial
var vasija: Destructible


func _ready() -> void:
	_caido()
	_vasija()


## El nombre del tramo, una vez por partida y solo yendo hacia el oeste (al volver a las ruinas no sale).
func _physics_process(_delta: float) -> void:
	if EstadoJuego.titulo_descenso_visto:
		return
	var jugador := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not jugador or not jugador.con_control() or jugador.velocity.x >= 0.0:
		return
	var p := to_local(jugador.global_position)
	if not MapaDescenso.TITULO.has_point(Vector2(p.x, p.z)):
		return
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if interfaz:
		EstadoJuego.titulo_descenso_visto = true
		interfaz.mostrar_rotulo_zona(&"t5_titulo")


func _caido() -> void:
	cuerpo = CuerpoCaido.new()
	cuerpo.name = "Caido"
	cuerpo.armas_rotas = false
	cuerpo.tinte_capa = VERDE
	cuerpo.position = _en(MapaDescenso.CAIDO, MapaDescenso.ALTURA_CLARO)
	cuerpo.rotation.y = deg_to_rad(MapaDescenso.CAIDO_GIRO)
	add_child(cuerpo)
	cuerpo.add_child(CuerpoCaido.armas_enteras(
			Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.48, 0.03, 0.15)),
			Transform3D(Basis(Vector3.UP, -0.9), Vector3(-0.45, 0.02, -0.25))))
	memorial = Memorial.new()
	memorial.name = "MemorialDescenso"
	memorial.id = ID_MEMORIAL
	memorial.color_cinta = VERDE
	memorial.cuerpos = [cuerpo]
	var forma := cuerpo.colision.get_child(0) as CollisionShape3D
	var tam := (forma.shape as BoxShape3D).size
	# Colocado antes de entrar en el árbol: si ya estaba formado, su _ready pone el túmulo, que nace ya en su sitio.
	# El frente, hacia el sureste, que es por donde se llega.
	var t := Memorial.transform_sobre(cuerpo, AABB(cuerpo.colision.position - tam * 0.5, tam),
			cuerpo.global_position + Vector3(3, 0, 3))
	memorial.transform = global_transform.affine_inverse() * t
	add_child(memorial)


func _vasija() -> void:
	vasija = Destructible.new()
	vasija.name = "Vasija"
	vasija.tipo = Destructible.Tipo.VASIJA
	vasija.oro = MapaDescenso.VASIJA_ORO
	vasija.position = _en(MapaDescenso.VASIJA, MapaDescenso.ALTURA_BANCAL_C)
	add_child(vasija)


func _en(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)
