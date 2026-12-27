class_name TroncoRodante
extends Node3D
## Un tronco que rueda por una calle recta (tarea troncos-rodantes), sin cuerpo físico: se mueve por guion, sigue el suelo
## (y cae si se acaba) y golpea una vez a cada uno (ver ReglasTronco). Quien lo crea le pone la calle en coordenadas de
## su padre y el suelo, y llama a rodar(); hasta entonces está quieto en el arranque, a la vista.

signal roto  ## llegó al final o dio contra una roca
signal golpeo(quien: Personaje, resultado: StringName)

const GRAVEDAD := 24.0
const FILA := 0.8  ## m por delante que entran en el mismo golpe al reventar contra un muro (uno puede estar adelantado)

@export var velocidad := 5.0
@export var largo := 2.0
@export var dano_caballero := 1
@export var dano_esqueleto := 2
@export var t_guardia_rota := 2.0
@export var retroceso_esqueleto := 0.8  ## m
@export var revienta_en_escudos := false  ## true: al dar en un escudo golpea a los que estén en su línea y se hace astillas

var desde := Vector2.ZERO  ## (x, z) del arranque, en coordenadas del padre
var hasta := Vector2.ZERO
var suelo := Callable()  ## (Vector2) -> float: la altura del suelo, en coordenadas del padre
var rocas: Array = []  ## [centro (x, z), radio, ...]: contra ellas se rompe
var rodando := false
var recorrido := 0.0  ## m desde el arranque

var _giro: Node3D
var _caida := 0.0  ## m/s hacia abajo
var _golpeados: Array[Personaje] = []
var _t_polvo := 0.0
var _t_aviso := 0.0  ## s que faltan para echar a rodar (0: sin aviso en marcha)


func _ready() -> void:
	_giro = Node3D.new()
	add_child(_giro)
	_giro.add_child(DecoradoTutorial._tronco("Madera", ReglasTronco.RADIO, largo, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)))
	var dir := direccion()
	rotation.y = atan2(-dir.y, dir.x)  # su X local, hacia donde rueda
	position = Vector3(desde.x, _suelo_en(desde) + ReglasTronco.RADIO, desde.y)


func direccion() -> Vector2:
	return (hasta - desde).normalized()


## Cruje y se balancea «segundos» antes de echar a rodar.
func avisar(segundos: float) -> void:
	_t_aviso = segundos
	Sonidos.reproducir(&"tronco_astillas", global_position, -8.0)


func rodar() -> void:
	rodando = true
	Sonidos.reproducir_bucle(&"tronco_rueda", self, 0.0, 45.0)


func _suelo_en(p: Vector2) -> float:
	return suelo.call(p)


func _physics_process(delta: float) -> void:
	if _t_aviso > 0.0:
		_t_aviso -= delta
		_giro.rotation.z = 0.12 * sin(_t_aviso * 30.0)
		if _t_aviso <= 0.0:
			_giro.rotation.z = 0.0
			rodar()
		return
	if not rodando:
		return
	var antes := recorrido
	recorrido += velocidad * delta
	var p := desde + direccion() * recorrido
	var piso := _suelo_en(p) + ReglasTronco.RADIO
	var y := position.y
	if y > piso + 0.01:  # se acabó el suelo: cae
		_caida += GRAVEDAD * delta
		y = maxf(y - _caida * delta, piso)
	else:
		y = piso
		_caida = 0.0
	position = Vector3(p.x, y, p.y)
	_giro.rotate_z(-velocidad * delta / ReglasTronco.RADIO)
	_t_polvo += delta
	if _t_polvo > 0.12 and y <= piso:
		_t_polvo = 0.0
		Efectos.polvo(get_parent(), global_position + Vector3.DOWN * ReglasTronco.RADIO)
	_golpear(antes)
	if not rodando:
		return
	if recorrido >= desde.distance_to(hasta) or _contra_roca(p):
		romper()


func _contra_roca(p: Vector2) -> bool:
	return rocas.any(func(r: Array) -> bool: return ReglasTronco.choca_roca(p, direccion(), largo, r[0], r[1]))


## Se deshace en astillas.
func romper() -> void:
	rodando = false
	Sonidos.reproducir(&"tronco_astillas", global_position)
	Efectos.polvo(get_parent(), global_position)
	Efectos.chispas(get_parent(), global_position)
	roto.emit()
	queue_free()


func _golpear(antes: float) -> void:
	var dir := direccion()
	var dir3 := global_basis.x
	var candidatos := get_tree().get_nodes_in_group(&"enemigos")
	candidatos.append_array(get_tree().get_nodes_in_group(&"jugador"))
	var alcanzado := recorrido
	if revienta_en_escudos and candidatos.any(func(n: Node) -> bool: return _es_escudo(n) and _toca(n as Personaje, antes, recorrido)):
		alcanzado += FILA
	for n: Node in candidatos:
		var quien := n as Personaje
		if not quien or quien in _golpeados:
			continue
		var enemigo := quien as Enemigo
		if enemigo and not enemigo.esta_vivo():
			continue
		if not _toca(quien, antes, alcanzado):
			continue
		_golpeados.append(quien)
		var golpe := Golpe.new(quien.global_position - dir3, 2.0, dano_esqueleto if enemigo else dano_caballero)
		golpe.imbloqueable = true
		var res: StringName = quien.call(&"recibir_golpe", golpe)
		if enemigo and enemigo.esta_vivo():
			enemigo.aturdir(golpe.origen, t_guardia_rota, retroceso_esqueleto, 0.3)
		golpeo.emit(quien, res)
	if alcanzado > recorrido:
		romper()


func _es_escudo(n: Node) -> bool:
	var e := n as Esqueleto
	return e != null and e.con_escudo and e.esta_vivo()


func _toca(quien: Personaje, antes: float, hasta_aqui: float) -> bool:
	var dir := direccion()
	var local: Vector3 = (get_parent() as Node3D).to_local(quien.global_position)
	var rel := Vector2(local.x, local.z) - desde
	var alcance := ReglasTronco.RADIO * 2.0 if quien is Enemigo else ReglasTronco.UMBRAL_SALTO
	return ReglasTronco.toca(rel.dot(dir), rel.dot(dir.orthogonal()), local.y - (position.y - ReglasTronco.RADIO), antes,
			hasta_aqui, largo, alcance)
