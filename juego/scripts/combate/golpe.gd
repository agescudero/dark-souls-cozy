class_name Golpe
extends RefCounted
## Un golpe: quién lo da, desde dónde y con qué propiedades. Es un objeto de datos (como un DTO de Java).
##
## CONTRATO «golpeable». GDScript no tiene interfaces, así que es un contrato por convención: todo lo que
## pueda recibir golpes (Jugador, Enemigo y sus subclases, Destructible) implementa
##     func recibir_golpe(golpe: Golpe) -> StringName
## y devuelve uno de los resultados de abajo. Quien golpea no necesita saber QUÉ golpea: construye un Golpe,
## lo entrega y reacciona al resultado (rebotar si se lo paran, sonido si hiere...). Para añadir algo nuevo
## que se pueda golpear basta con implementar ese método y ponerlo en una capa de Capas.GOLPEABLES.
##
## Uso típico:
##     var g := Golpe.new(global_position, 2.0, 2)   # origen, fuerza, daño
##     g.imbloqueable = true
##     for c in Golpe.golpeables_en(get_world_3d(), centro, 0.75, Capas.GOLPEABLES):
##         c.recibir_golpe(g)

const ESQUIVADO := &"esquivado"  ## no le afecta (rodando, invulnerable, ya muerto)
const BLOQUEADO := &"bloqueado"  ## lo ha parado un escudo
const PARRY := &"parry"  ## el caballero lo ha devuelto (parry o defensa perfecta; un proyectil rebotable, de vuelta)
const HERIDO := &"herido"  ## ha recibido el daño (o, si es un objeto, se ha tambaleado o roto)
const GUARDIA_ROTA := &"guardia_rota"  ## lo ha parado un escudo, pero le ha roto la guardia (sin daño; ver rompe_guardia)

## Desde dónde viene. Decide si un escudo lo cubre (de frente sí, por la espalda no) y hacia dónde empuja.
var origen := Vector3.ZERO
## Contundencia: empuje y rotura de objetos (≥ ROMPE_DE_UNA rompe una caja de un golpe).
var fuerza := 1.0
## Vida que quita.
var dano := 1
## Vida que quita aunque lo pare un escudo (el fuego quema a través: la bola de fuego).
var dano_bloqueado := 0
## Un escudo lo para sin daño, pero rompe la guardia: aturde y empuja (estocada en carrera).
var rompe_guardia := false
## Ningún escudo lo para (ataque en caída).
var imbloqueable := false
## Golpe de arma, no proyectil: solo estos (y los rebotables) se pueden devolver con parry o defensa perfecta.
var cuerpo_a_cuerpo := false
## Proyectil mágico (la bola de fuego de un mago) que el escudo devuelve con parry o defensa perfecta (tarea
## bloqueo-fuego): Jugador responde PARRY y el proyectil sale de vuelta (ver BolaFuego.devolver y Devolucion).
var rebotable := false
## Metros de retroceso del que lo recibe; −1 = según la fuerza.
var empuje_m := -1.0
## Segundos en recorrer ese retroceso; 0 = frenada estándar (más largo = traspié en vez de salir despedido).
var duracion_empuje := 0.0
## Quién golpea (a quién castigar con un parry). Puede ser null (una trampa, una explosión).
var atacante: Node3D = null
## Clase de golpe, para quien reparte el daño según de dónde venga (un jefe: FasesJefe). Vacío = sin clasificar.
var tipo: StringName = &""
## De qué ráfaga de bolas viene (una bola devuelta); −1 = de ninguna.
var id_rafaga := -1

const TIPO_TAJO := &"tajo"  ## golpe de espada del combo, la estocada
const TIPO_CAIDA := &"caida"  ## onda del ataque en caída
const TIPO_BOLA := &"bola"  ## bola de fuego del bastón (rompe cristales)
const TIPO_BOLA_DEVUELTA := &"bola_devuelta"  ## bola de fuego devuelta con el escudo
const TIPO_OTRO := &"otro"  ## cualquier otro (el contraataque del parry)

const ROMPE_DE_UNA := 1.5


func _init(p_origen := Vector3.ZERO, p_fuerza := 1.0, p_dano := 1) -> void:
	origen = p_origen
	fuerza = p_fuerza
	dano = p_dano


## Todo lo golpeable (cada nodo una sola vez) que toca una esfera de radio «radio_m» metros en «centro».
## Rozar el borde no cuenta: la esfera es 1 cm más pequeña (ver Medidas).
static func golpeables_en(mundo: World3D, centro: Vector3, radio_m: float, mascara := Capas.GOLPEABLES) -> Array[Node]:
	# La esfera de cada radio se crea una vez (autoload Recursos): estas consultas se hacen en cada paso de
	# física durante la ventana de impacto.
	var r := snappedf(radio_m - 0.01, 0.001)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = Recursos.obtener("esfera_%.3f" % r, func() -> Shape3D:
		var e := SphereShape3D.new()
		e.radius = r
		return e)
	q.transform = Transform3D(Basis.IDENTITY, centro)
	q.collision_mask = mascara
	var lista: Array[Node] = []
	for res: Dictionary in mundo.direct_space_state.intersect_shape(q, 32):
		var c: Node = res["collider"]
		if c not in lista and c.has_method(&"recibir_golpe"):
			lista.append(c)
	return lista
