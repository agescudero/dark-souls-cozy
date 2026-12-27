class_name CunaTronco
extends StaticBody3D
## La cuña que sujeta un tronco (tarea troncos-rodantes), con su tronco quieto. El cuerpo es la cuña: golpeable sin
## estorbar el paso (capa CRISTALES, que se golpea y no bloquea; no está en «fijables»). Tres golpes de espada sueltan el
## tronco (uno fuerte vale por dos); el fuego lo quema y se pierde. «reponer()» lo deja como al principio.

signal soltado
signal quemado

@export var golpes := 3
@export var largo := 2.0  ## m del tronco
@export var lado := 1.0  ## dónde va la cuña: 1, cuesta abajo (delante del tronco); -1, arriba (detrás)
@export var solo_de_frente := false  ## true: la espada solo la alcanza desde su lado del tronco; el fuego, desde cualquiera

const AVANCE := 0.06  ## m que cede la cuña con cada golpe

var desde := Vector2.ZERO  ## (x, z) del tronco, en coordenadas del padre
var hasta := Vector2.ZERO
var suelo := Callable()
var dados := 0  ## golpes que lleva
var gastado := false  ## el tronco ya salió o se quemó

var _taco: MeshInstance3D
var _quieto: Node3D  ## el tronco que se ve mientras espera, con su choque
var _choque_cuna: CollisionShape3D


func _ready() -> void:
	collision_layer = Capas.CRISTALES
	collision_mask = 0
	var dir := (hasta - desde).normalized()
	var alto: float = suelo.call(desde)
	position = Vector3(desde.x, alto, desde.y)
	rotation.y = atan2(-dir.y, dir.x)
	_taco = MeshInstance3D.new()
	_taco.name = "Cuna"
	var prisma := PrismMesh.new()
	# Con «solo_de_frente» queda al otro lado del tronco (mide 0,5) según la cámara: tiene que asomar por encima.
	prisma.size = Vector3(0.4, 0.65, 1.0) if solo_de_frente else Vector3(0.34, 0.3, 0.7)
	prisma.left_to_right = 0.0
	_taco.mesh = prisma
	var claro := StandardMaterial3D.new()
	claro.albedo_color = Color("c09a62")
	claro.roughness = 1.0
	if solo_de_frente:  # de noche su cara queda en sombra y no se ve qué golpear
		claro.emission_enabled = true
		claro.emission = claro.albedo_color * 0.6
	_taco.material_override = claro
	_taco.position = Vector3(0.4 * lado, prisma.size.y * 0.5, 0)
	_taco.rotation.y = 0.0 if lado > 0.0 else PI
	add_child(_taco)
	var forma := BoxShape3D.new()
	forma.size = Vector3(0.45, 1.0, 0.9)  # alto: la bola de fuego vuela por encima del tronco
	if solo_de_frente:
		forma.size.x = 0.98  # asoma por el otro lado del tronco: si no, este le tapa la bola de fuego
	_choque_cuna = CollisionShape3D.new()
	_choque_cuna.shape = forma
	_choque_cuna.position = Vector3((0.13 if solo_de_frente else 0.4) * lado, 0.5, 0)
	add_child(_choque_cuna)
	reponer()


func reponer() -> void:
	dados = 0
	gastado = false
	_taco.visible = true
	_taco.position.x = 0.4 * lado
	_choque_cuna.set_deferred(&"disabled", false)
	if _quieto:
		_quieto.queue_free()
	_quieto = Node3D.new()
	_quieto.name = "Quieto"
	add_child(_quieto)
	_quieto.add_child(DecoradoTutorial._tronco("Madera", ReglasTronco.RADIO, largo,
			Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, ReglasTronco.RADIO, 0))))
	# La tapa es plana (una caja): sobre un cilindro la cápsula resbala.
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var caja := BoxShape3D.new()
	caja.size = Vector3(ReglasTronco.RADIO * 2.0, ReglasTronco.RADIO * 2.0, largo)
	var col := CollisionShape3D.new()
	col.shape = caja
	col.position.y = ReglasTronco.RADIO
	cuerpo.add_child(col)
	_quieto.add_child(cuerpo)


## Contrato «golpeable» (ver Golpe).
func recibir_golpe(golpe: Golpe) -> StringName:
	if gastado:
		return Golpe.ESQUIVADO
	if golpe.tipo == Golpe.TIPO_BOLA or golpe.tipo == Golpe.TIPO_BOLA_DEVUELTA:
		_quemar()
		return Golpe.HERIDO
	if solo_de_frente and to_local(golpe.origen).x * lado < 0.0:
		return Golpe.ESQUIVADO  # desde detrás del tronco no se llega a la cuña
	dados += ReglasTronco.golpes_de_cuna(golpe.fuerza)
	Sonidos.reproducir(&"cuna_golpe", global_position)
	Efectos.chispas(get_parent(), _taco.global_position)
	Efectos.sacudir(get_tree(), 0.05)
	if dados >= golpes:
		_gastar()
		soltado.emit()
	else:
		_taco.position.x = 0.4 * lado + AVANCE * dados
	return Golpe.HERIDO


func _gastar() -> void:
	gastado = true
	_taco.visible = false
	_choque_cuna.set_deferred(&"disabled", true)
	_quieto.queue_free()
	_quieto = null


func _quemar() -> void:
	Sonidos.reproducir(&"fuego_explota", global_position)
	for i in 3:
		Efectos.humo(get_parent(), global_position + Vector3(0, 0.3, (i - 1) * 0.7))
	_gastar()
	quemado.emit()
