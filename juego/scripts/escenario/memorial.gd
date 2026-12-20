class_name Memorial
extends Node3D
## El memorial (tarea mecanica-memorial): la «hoguera» del juego. Nace sobre el cadáver de un caballero: el protagonista
## le presenta sus respetos, se arrodilla, hurga y, tras un fundido a negro, queda un túmulo de piedras con la espada y
## el escudo del caído, una cinta del color de su capa y un candil. Formarlo o descansar en él (Y / E) llena la vida,
## lo convierte en el punto de reaparición y, fuera del tutorial, reinicia a los enemigos (salvo jefes). No toca la
## esperanza. Las reglas sin motor están en ReglasMemorial.
##
## Quien lo crea (el nivel) lo coloca sobre el cuerpo (transform_sobre) y le da los nodos del cadáver, que se borran en
## el negro al formarlo. Al formarlo gira para que el túmulo (su +Z: el escudo) mire hacia donde se presentaron los
## respetos, siempre hacia la mitad de abajo de la pantalla; el giro se guarda en EstadoJuego. Solo se puede usar con su zona en calma: sin enemigos vivos en ella.

signal formado  ## acaba de formarse (en el negro)
signal descansado  ## se acaba de descansar en él (en el negro)
signal ritual_terminado  ## se cerró el panel y el caballero recupera el control

const TUMULO: PackedScene = preload("res://arte/memorial/memorial_v1.glb")
const CINTA := preload("res://arte/shaders/cinta.gdshader")  ## la cinta ondea (sombreador de vértices)
const COLOR_CANDIL := Color(1.0, 0.62, 0.3)  ## ≈ 2700 K: cálido, nunca blanco (el blanco es de la esperanza)
const FPS := 24.0
const CICLO_HURGAR := 1.0  ## s: «hurgar» dura 24 fotogramas y su último es igual al primero
## Caja de colisión del montón de piedras (en coordenadas del memorial): no se atraviesa, como el cuerpo que había.
const CAJA_TUMULO := AABB(Vector3(-0.5, 0.0, -0.36), Vector3(1.0, 0.4, 0.72))

@export var id: StringName = &"memorial"  ## único en su escena (EstadoJuego guarda «<escena>#<id>»)
@export var color_cinta := Color(0.12, 0.16, 0.32)
## Su sitio en el avance, como Checkpoint.orden: un checkpoint posterior lo sustituye. Formarlo o descansar en él a
## propósito lo convierte siempre en el punto de reaparición.
@export var orden := 1
## Fuera del tutorial reinicia a los enemigos al formar y al descansar (ReglasMemorial.reinicia_al_descansar).
@export var reinicia_enemigos := true
@export var dist_puesto := 0.9  ## m del centro al puesto de rodillas
@export var t_respetos := 1.5  ## clip «respetos», 36 fotogramas
@export var t_arrodillarse := 1.0  ## clip «arrodillarse», 24 fotogramas
@export var t_hurgar := 1.5
@export var t_incorporarse := 0.75  ## clip «incorporarse», 18 fotogramas
@export var t_negro_formar := Vector3(0.6, 2.0, 0.6)  ## bajada, negro y subida (s)
@export var t_negro_descansar := Vector3(0.4, 1.0, 0.4)
@export var t_max_llegar := 4.0  ## s como mucho para guardar las armas y llegar al puesto (luego se coloca)

## Los nodos del cadáver: se borran (queda enterrado bajo el túmulo) en el negro al formarlo; los que tienen
## «enterrar()» (el aliado) se ocultan con ella.
var cuerpos: Array[Node] = []
var interactuable: Interactuable
var tumulo: Node3D
var colision: StaticBody3D
var en_ritual := false
var fase: StringName = &""  ## lo que está haciendo el ritual (lo miran las pruebas): guardar, andar, respetos...

var _jugador: Jugador
var _interfaz: Interfaz


## Transformación de un memorial sobre un cadáver: en el centro de la caja de su silueta («caja», en coordenadas de
## «raiz»), en el suelo, con el ancho del túmulo a lo largo del cuerpo y su frente (+Z) hacia el lado de «hacia».
static func transform_sobre(raiz: Node3D, caja: AABB, hacia: Vector3) -> Transform3D:
	var t := raiz.global_transform.orthonormalized()
	var centro := t * caja.get_center()
	centro.y = raiz.global_position.y
	var largo := t.basis.z if caja.size.z >= caja.size.x else t.basis.x
	var lado := Vector3.UP.cross(largo * Vector3(1, 0, 1)).normalized()
	if lado.dot(hacia - centro) < 0.0:
		lado = -lado
	return Transform3D(Basis(Vector3.UP.cross(lado).normalized(), Vector3.UP, lado), centro)


func _ready() -> void:
	add_to_group(&"memoriales")
	interactuable = Interactuable.new()
	interactuable.name = "Interactuable"
	interactuable.texto_clave = &"memorial_respetos"
	interactuable.altura_aviso = 1.1
	interactuable.activo = false
	interactuable.interactuado.connect(func(_quien: Node3D) -> void: usar())
	add_child(interactuable)
	if EstadoJuego.memorial_formado(_escena(), id):
		_enterrar()
		global_rotation = Vector3(0.0, EstadoJuego.giro_memorial(_escena(), id), 0.0)  # como se formó
		_poner_tumulo()


func esta_formado() -> bool:
	return tumulo != null


func _physics_process(_delta: float) -> void:
	interactuable.activo = not en_ritual and ReglasMemorial.puede_usarse(vivos_en_zona())


## Enemigos vivos (ni muertos ni dormidos) de la zona del memorial.
func vivos_en_zona() -> int:
	return vivos(get_tree(), _zona())


## Enemigos vivos (ni muertos ni dormidos) de una zona. También lo usan las estatuas de Elanda (DesviosRuinas).
static func vivos(arbol: SceneTree, zona: StringName) -> int:
	var n := 0
	for e: Node in arbol.get_nodes_in_group(&"enemigos"):
		var en := e as Enemigo
		if en and en.zona == zona and en.estado != Enemigo.Estado.MUERTO and en.estado != Enemigo.Estado.DORMIDO:
			n += 1
	return n


func _zona() -> StringName:
	var mapa := get_tree().get_first_node_in_group(&"mapa")
	return mapa.call(&"zona_en", global_position) as StringName if mapa else &""


## Dónde se reaparece tras morir: el puesto delantero, de espaldas al túmulo.
func punto_reaparicion() -> Transform3D:
	return ReglasMemorial.punto_reaparicion(global_position, global_basis.z, dist_puesto)


# --- Ritual ----------------------------------------------------------------------------------

## Formar (la primera vez) o descansar. Lo lanza el Interactuable (Y / E).
func usar() -> void:
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if en_ritual or not _jugador:
		return
	en_ritual = true
	interactuable.activo = false
	var formar := not esta_formado()
	var armas_fuera := _jugador.funda.estado.tiene_armas \
			and _jugador.funda.estado.estado in [EstadoFunda.Estado.FUERA, EstadoFunda.Estado.SACANDO]
	_jugador.tomar_control()
	_jugador.invulnerable_guion = true
	_jugador.fijado = null
	if _interfaz:
		_interfaz.menu_bloqueado = true
		_interfaz.ocultar_aviso()

	# Armas a la espalda mientras anda al puesto (con cualquier equipo; sin armas no hay nada que guardar).
	fase = &"andar"
	# Al formar, se arrodilla del lado desde el que pulsó Y y el túmulo mirará hacia ese lado, pero siempre hacia la mitad
	# de abajo de la pantalla (ReglasMemorial.frente_tumulo). Al descansar, ante el túmulo o detrás.
	var frente := ReglasMemorial.frente_tumulo(global_position, _jugador.global_position, _arriba_pantalla())
	var puesto := ReglasMemorial.puesto_formar(global_position, _jugador.global_position, dist_puesto) if formar \
			else ReglasMemorial.puesto(global_position, global_basis.z, _jugador.global_position, dist_puesto)
	_jugador.guion.caminar_a(puesto.origin)
	var t := 0.0
	while t < t_max_llegar and not (_jugador.guion.en_destino() and _armas_guardadas()):
		if _jugador.funda.estado.estado == EstadoFunda.Estado.FUERA and _jugador.funda.estado.tiene_armas:
			_jugador.funda.pedir(EstadoFunda.Entrada.GUARDAR, true)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	if not _jugador.guion.en_destino():  # algo lo atascó: se coloca (no debería pasar en una zona en calma)
		_jugador.guion.soltar()
		_jugador.global_position = Vector3(puesto.origin.x, _jugador.global_position.y, puesto.origin.z)
		await get_tree().physics_frame  # la Funda toma el salto por una aparición y saca las armas: se vuelven a guardar
		if _jugador.funda.estado.tiene_armas:
			_jugador.funda.aparecer(true)
	_jugador.orientar(global_position - _jugador.global_position)

	if formar:
		fase = &"respetos"
		_jugador.anim.poner(&"respetos", 0.0, 0.25)
		await esperar(t_respetos)
	fase = &"arrodillarse"
	_jugador.anim.poner(&"arrodillarse", 0.0, 0.15 if formar else 0.25)
	await esperar(t_arrodillarse)
	if formar:
		fase = &"hurgar"
		var h := 0.0
		while h < t_hurgar:
			_jugador.anim.poner(&"hurgar", 0.0, 0.1 if h == 0.0 else 0.0)
			await esperar(minf(CICLO_HURGAR, t_hurgar - h))
			h += CICLO_HURGAR

	var tiempos := t_negro_formar if formar else t_negro_descansar
	fase = &"fundido"
	await _fundido(1.0, tiempos.x)
	fase = &"negro"
	if formar:
		Sonidos.reproducir(&"memorial_piedras", global_position)
		_enterrar()
		global_rotation = Vector3(0.0, atan2(frente.x, frente.z), 0.0)  # su +Z (el escudo) hacia «frente»
		_poner_tumulo()
		EstadoJuego.formar_memorial(_escena(), id, global_rotation.y)
	else:
		Sonidos.reproducir(&"memorial_descanso", global_position)
	_descansar()
	if formar:
		formado.emit()
	else:
		descansado.emit()
	await esperar(tiempos.y)
	fase = &"subida"
	if formar:
		Sonidos.reproducir(&"memorial_acorde", global_position)
	await _fundido(0.0, tiempos.z)

	fase = &"incorporarse"
	_jugador.anim.poner(&"incorporarse", 0.0, 0.1)
	await esperar(t_incorporarse)
	fase = &"panel"
	if _interfaz:
		await _interfaz.mostrar_panel(tr(&"memorial_recuerdo"), &"memorial")
	# Las armas vuelven a como estaban: si las llevaba en la mano, las saca (en una zona poblada, no).
	if armas_fuera and _jugador.funda.estado.guardadas() and not _jugador.funda.zona_poblada():
		_jugador.funda.pedir(EstadoFunda.Entrada.GUARDAR, true)
	fase = &""
	_jugador.invulnerable_guion = false
	if _interfaz:
		_interfaz.menu_bloqueado = false
	_jugador.devolver_control()
	en_ritual = false
	ritual_terminado.emit()


func _armas_guardadas() -> bool:
	return not _jugador.funda.estado.tiene_armas or _jugador.funda.estado.estado == EstadoFunda.Estado.GUARDADAS


func _fundido(opacidad: float, duracion: float) -> void:
	if _interfaz:
		await _interfaz.fundido(opacidad, duracion)
	else:
		await esperar(duracion)


## En el negro: punto de reaparición, vida llena y, fuera del tutorial, enemigos a su puesto. La esperanza, intacta.
func _descansar() -> void:
	EstadoJuego.guardar_checkpoint(punto_reaparicion(), orden, _escena(), true, true)
	_jugador.vida = _jugador.vida_max()
	_jugador.vida_cambiada.emit(_jugador.vida, _jugador.vida_max())
	if reinicia_enemigos:
		reiniciar_enemigos(get_tree())


## Devuelve a su puesto, con la vida llena, a todos los enemigos que se reinician (vivos y muertos; no los jefes ni
## los del tutorial) y borra los proyectiles en vuelo. Al descansar y al morir en la demo.
static func reiniciar_enemigos(arbol: SceneTree) -> void:
	for n: Node in arbol.get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if e and ReglasMemorial.se_reinicia(e.jefe, e.reinicio_memorial):
			e.revivir()
	for p: Node in arbol.get_nodes_in_group(&"proyectiles"):
		p.queue_free()


func _enterrar() -> void:
	for c: Node in cuerpos:
		if is_instance_valid(c) and c.has_method(&"enterrar"):
			c.call(&"enterrar")  # el aliado del tutorial: se oculta, no se borra
		elif is_instance_valid(c):
			c.queue_free()
	cuerpos.clear()


## El túmulo: piedras con el material de piedra vieja, cinta teñida, candil con luz cálida que parpadea y su
## chisporroteo, y una caja de colisión.
func _poner_tumulo() -> void:
	tumulo = TUMULO.instantiate() as Node3D
	tumulo.name = "Tumulo"
	add_child(tumulo)
	for n: Node in tumulo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if String(mi.name).begins_with("memorial_piedras"):
			mi.material_override = DecoradoTutorial.material_piedra_vieja()
			var caja := mi.global_transform * mi.mesh.get_aabb()
			Geometria.marcar(mi, caja.end.y, caja.position.y, 0.0, "memorial_" + String(id))
		elif String(mi.name).begins_with("memorial_cinta"):
			var aabb := mi.mesh.get_aabb()  # el nudo arriba, la punta de la tira larga abajo
			mi.material_override = Recursos.obtener(StringName("memorial_cinta_%s" % color_cinta.to_html()),
					func() -> ShaderMaterial:
						var m := ShaderMaterial.new()
						m.shader = CINTA
						m.set_shader_parameter(&"color", color_cinta)
						m.set_shader_parameter(&"nudo_y", aabb.end.y)
						m.set_shader_parameter(&"largo", aabb.size.y)
						return m) as ShaderMaterial
	var luz := LuzParpadeo.new()
	luz.name = "LuzCandil"
	luz.color = COLOR_CANDIL
	luz.energia_base = 0.9
	luz.alcance = 4.0
	luz.variacion = 0.15
	luz.con_llama = false  # el cristal del candil ya brilla
	var marca := tumulo.find_child("luz_candil", true, false) as Node3D
	(marca if marca else tumulo).add_child(luz)
	Sonidos.reproducir_bucle(&"memorial_candil", tumulo, 0.0, 5.0)
	colision = CuerpoCaido.crear_colision(self, CAJA_TUMULO)


## La dirección del suelo que sube en la pantalla (la de la cámara activa; si no hay, el norte).
func _arriba_pantalla() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return Vector3(0, 0, -1)
	var u := -cam.global_basis.z
	if Vector2(u.x, u.z).length() < 0.05:  # cámara cenital: arriba de la pantalla es su +Y
		u = cam.global_basis.y
	return Vector3(u.x, 0.0, u.z).normalized()


func _escena() -> String:
	var actual := get_tree().current_scene
	return actual.scene_file_path if actual else ""


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
