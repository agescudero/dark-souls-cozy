class_name Refugiado
extends Personaje
## El niño escondido en el árbol hueco del tramo 5 (tarea t5-refugiado, tutorial 05 ⑫). Un caso de guion, no un
## Aldeano: no es golpeable (sin recibir_golpe) y los enemigos solo persiguen al caballero. Tiembla hasta que se le
## ofrece esperanza; entonces da las gracias y se va por `ruta`, sin colisión, hasta salir de la pantalla.
## Cuelga de RefugioDescenso: su posición y la ruta van en coordenadas del tramo.

signal se_fue(fuera_de_cuadro: bool)  ## ya no está: porque dejó de verse o, al final de la ruta, desvanecido

enum Estado { ESCONDIDO, RECIBIENDO, AGRADECIENDO, HUYENDO }

const CLIPS: Array[StringName] = [&"asustarse", &"reverencia"]
const PERFIL := preload("res://datos/aldeanos/nino.tres")
const COSTE := 1
const TIEMBLA := Vector2(9.0, 23.0)  ## fotogramas de «asustarse» que repite mientras tiembla
const T_VUELO := 0.9  ## s de la llamita del caballero al niño
const ALTO_LLAMA := 0.9  ## m que sube el arco
const VEL := 1.2  ## m/s al irse
const MINIMO_ANDADO := 4.0  ## m antes de poder desaparecer
const VEL_ALTURA := 1.6  ## m/s: la ladera del norte tiene un tramo brusco y lo baja sin saltos
const T_DESVANECER := 0.8
const ALCANCE_SOLLOZO := 44.0  ## m desde la cámara (el oyente), que está a 30 del caballero: se oye desde el claro
const APAGADO := 0.72  ## cuánto se oscurece su ropa (override: el .glb no se toca)

var estado := Estado.ESCONDIDO
var ruta: PackedVector2Array  ## en coordenadas del tramo; el primer punto es su puesto
var altura: Callable  ## (Vector2 del tramo) -> float
var interactuable: Interactuable
var andado := 0.0
var sollozo: AudioStreamPlayer3D
var _siguiente := 1
var _desvaneciendo := 0.0


func _ready() -> void:
	collision_layer = Capas.NEUTRALES
	collision_mask = 0
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, CLIPS, VEL, 2.4)
	anim.zancadas = PERFIL.zancadas
	anim.poner(&"asustarse", TIEMBLA.x, 0.0)
	_apagar_ropa()
	interactuable = Interactuable.new()
	interactuable.name = "Ofrecer"
	interactuable.texto_clave = &"t5_ofrecer"
	interactuable.altura_aviso = 1.3
	interactuable.interactuado.connect(_ofrecer)
	add_child(interactuable)
	sollozo = Sonidos.reproducir_bucle(&"sollozo", self, 0.0, ALCANCE_SOLLOZO)


func _physics_process(delta: float) -> void:
	t_estado += delta
	if estado == Estado.ESCONDIDO and anim.fotograma() >= TIEMBLA.y:
		anim.buscar(TIEMBLA.x)
	var vel := 0.0
	if estado == Estado.HUYENDO:
		vel = _andar_ruta(delta)
	anim.actualizar(delta, vel, true)
	_girar_modelo(delta, 8.0)


func _ofrecer(quien: Node3D) -> void:
	if estado != Estado.ESCONDIDO:
		return
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if not EstadoJuego.gastar_esperanza(COSTE):
		Sonidos.reproducir(&"curar_no", global_position)
		interfaz.parpadear_esperanza()
		interfaz.mostrar_mensaje_narrativo(tr(&"t5_refugiado_miedo"))
		return
	EstadoJuego.refugiado_descenso = true  # a salvo desde que paga, aunque el caballero muera mientras se va
	interactuable.activo = false
	_callar()
	_cambiar(Estado.RECIBIENDO)
	await _volar_llamita(quien)
	_cambiar(Estado.AGRADECIENDO)
	orientar(quien.global_position - global_position)
	anim.soltar(0.4)  # deja de temblar y se yergue
	await esperar(0.5)
	anim.poner(&"reverencia", 0.0, 0.2)
	interfaz.mostrar_mensaje_narrativo(tr(&"t5_refugiado_gracias"))
	await esperar(40.0 / FPS)
	anim.soltar(0.25)
	_cambiar(Estado.HUYENDO)
	collision_layer = 0


## La esperanza sale del caballero y llega a él en arco. Solo se ve (no es una llamita que se pueda recoger).
func _volar_llamita(quien: Node3D) -> void:
	var llama := LlamaEsperanza.crear_llama(1.4, 3.0)
	llama.name = "Ofrenda"
	llama.top_level = true
	add_child(llama)
	var desde := quien.global_position + Vector3.UP * 0.9
	var hasta := global_position + Vector3.UP * 0.6
	llama.global_position = desde
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		llama.global_position = desde.lerp(hasta, k) + Vector3.UP * sin(k * PI) * ALTO_LLAMA, 0.0, 1.0, T_VUELO)
	await t.finished
	Sonidos.reproducir(&"esperanza", global_position)
	var apaga := create_tween()  # lo ilumina un instante y se funde con él
	apaga.tween_property(llama, "scale", Vector3.ONE * 0.05, 0.6).set_delay(0.3)
	apaga.tween_callback(llama.queue_free)


func _cambiar(nuevo: Estado) -> void:
	estado = nuevo
	t_estado = 0.0


func _callar() -> void:
	if sollozo:
		sollozo.stop()
		sollozo.queue_free()
		sollozo = null


## Un paso por la ruta; devuelve la velocidad (para la marcha). Desaparece cuando ya no se le ve.
func _andar_ruta(delta: float) -> float:
	if _siguiente < ruta.size():
		var p := Vector2(position.x, position.z)
		var q := p.move_toward(ruta[_siguiente], VEL * delta)
		andado += p.distance_to(q)
		if q.distance_to(ruta[_siguiente]) < 0.01:
			_siguiente += 1
		orientar(Vector3(q.x - p.x, 0.0, q.y - p.y))
		position = Vector3(q.x, move_toward(position.y, altura.call(q) as float, VEL_ALTURA * delta), q.y)
		if andado >= MINIMO_ANDADO and not a_la_vista():
			_irse(true)
		return VEL
	_desvaneciendo += delta
	for n: Node in modelo.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).transparency = clampf(_desvaneciendo / T_DESVANECER, 0.0, 1.0)
	if _desvaneciendo >= T_DESVANECER:
		_irse(false)
	return 0.0


func _irse(fuera_de_cuadro: bool) -> void:
	se_fue.emit(fuera_de_cuadro)
	queue_free()


## ¿Sale algo de él en pantalla? (con medio metro de margen alrededor)
func a_la_vista() -> bool:
	var camara := get_viewport().get_camera_3d()
	if not camara:
		return false
	var base := global_position
	for d: Vector3 in [Vector3(0, 0.4, 0), Vector3(0, 1.2, 0), Vector3(0, -0.1, 0), Vector3(0.5, 0.4, -0.5),
			Vector3(-0.5, 0.4, 0.5)]:
		if camara.is_position_in_frustum(base + d):
			return true
	return false


## Ropa de fugitivo: copia apagada (compartida, en Recursos) de cada material del modelo, menos la piel.
func _apagar_ropa() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and ("ropa" in mat.resource_name or mat.resource_name.begins_with("aldea_")):
				var apagado: StandardMaterial3D = Recursos.obtener(StringName("refugiado_" + mat.resource_name),
						func() -> StandardMaterial3D:
							var copia := mat.duplicate() as StandardMaterial3D
							copia.albedo_color = mat.albedo_color * Color(APAGADO, APAGADO, APAGADO)
							return copia)
				mi.set_surface_override_material(i, apagado)
