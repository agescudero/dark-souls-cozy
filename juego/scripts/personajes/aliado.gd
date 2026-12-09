class_name Aliado
extends Personaje
## El caballero aliado de las ruinas del tutorial (⑬): el mismo modelo que el protagonista, con la capa y el penacho
## en azul noche (un *override* de material: el .glb no se toca). Es un actor: no tiene IA ni recibe golpes de verdad;
## lo mueve SecuenciaRuinas con estos métodos (guardia, bloquear, parry, estocada, morir).

const AZUL_NOCHE := Color("2e4a7a")
const CLIPS: Array[StringName] = [&"bloquear", &"atacar_1_estocada", &"recibir_dano", &"caer_bocabajo"]
const FOTOGRAMA_TENDIDO := 39.0

var apariencia: AparienciaJugador
var muerto := false


func _ready() -> void:
	collision_layer = 0  # nadie choca con él: es decorado animado
	collision_mask = Capas.ESCENARIO
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, CLIPS, 1.0, 2.5, true, false)
	apariencia = AparienciaJugador.new(self, modelo)
	apariencia.aplicar(Equipo.new())  # coraza, espada y escudo
	_pintar_de_azul()
	anim.guardia_obj = 1.0


func _physics_process(delta: float) -> void:
	_aplicar_empuje(delta)
	if not is_on_floor():
		velocity.y -= 30.0 * delta
	move_and_slide()
	anim.actualizar(delta, 0.0, true)
	_girar_modelo(delta, 10.0)
	if muerto and anim.accion == &"caer_bocabajo" and anim.fotograma() >= FOTOGRAMA_TENDIDO:
		anim.ritmo_accion = 0.0  # se queda tendido


## Capa y penacho en azul noche (AparienciaJugador ya le dio materiales propios: no toca los del .glb).
func _pintar_de_azul() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name != &"capa_tela" and mi.name != &"penacho":
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i) as BaseMaterial3D
			if mat:
				mat.albedo_color = AZUL_NOCHE


## Escudo en alto, quieto.
func guardia() -> void:
	anim.guardia_obj = 1.0
	anim.soltar(0.15)


## Para un golpe con el escudo: el impacto en el escudo, chispas, un paso atrás de 0,2 m y (si se pide) el «clang».
func bloquear(hacia: Vector3, sonido := true) -> void:
	anim.poner(&"bloquear", 0.0, 0.04)
	var d := (hacia - global_position) * Vector3(1, 0, 1)
	empujar(-d.normalized(), 0.2, 0.25)
	Efectos.chispas(get_parent(), global_position + d.normalized() * 0.35 + Vector3.UP * 0.4)
	if sonido:
		Sonidos.reproducir(&"bloqueo_espada", global_position)
	_volver_a_guardia(13.0 / FPS)


## Defensa perfecta: destello grande, chispas dobles, «clang» fuerte y sacudida de cámara.
func parry(hacia: Vector3) -> void:
	anim.poner(&"bloquear", 0.0, 0.04)
	var d := ((hacia - global_position) * Vector3(1, 0, 1)).normalized()
	for k in 2:
		Efectos.chispas(get_parent(), global_position + d * 0.35 + Vector3.UP * (0.35 + 0.15 * k))
	Efectos.destello(modelo, Color(0.85, 0.95, 1.0, 0.85))
	Sonidos.reproducir(&"bloqueo_espada", global_position, 5.0)
	Efectos.sacudir(get_tree(), 0.14)
	_volver_a_guardia(13.0 / FPS)


## Contraataca con la estocada (golpe 1 del combo). Con await, espera al impacto (fotograma 7).
func estocada() -> void:
	anim.guardia_obj = 0.0
	anim.poner(&"atacar_1_estocada", 0.0, 0.06)
	Sonidos.reproducir(&"espadazo", global_position)
	await esperar(7.0 / FPS)


## Recibe un golpe por la espalda y cae; se queda en el suelo.
func morir() -> void:
	if muerto:
		return
	muerto = true
	anim.guardia_obj = 0.0
	Efectos.destello(modelo, Color(1.0, 0.35, 0.3, 0.7))
	Sonidos.reproducir(&"impacto", global_position)
	anim.poner(&"recibir_dano", 0.0, 0.05)
	await esperar(0.3)
	anim.poner(&"caer_bocabajo", 0.0, 0.1)


func _volver_a_guardia(tras: float) -> void:
	await esperar(tras)
	if not muerto and anim.accion == &"bloquear":
		anim.soltar(0.12)
