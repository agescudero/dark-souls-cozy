class_name Aliado
extends Personaje
## El caballero aliado de las ruinas del tutorial (⑬): el mismo modelo que el protagonista, con la capa y el penacho
## en azul noche (un *override* de material: el .glb no se toca). Es un actor: no tiene IA ni recibe golpes de verdad;
## lo mueve SecuenciaRuinas con estos métodos (guardia, bloquear, contraatacar, morir).

const AZUL_NOCHE := Color("2e4a7a")
## El tajo del parry: el golpe 4 del combo, desde el final de su preparación hasta el impacto (Jugador.COMBO[3]).
const TAJO_PARRY := &"atacar_4_tajo_izq_der"
const TAJO_DESDE := 5
const TAJO_IMPACTO := 9
const CLIPS: Array[StringName] = [&"bloquear", TAJO_PARRY, &"recibir_dano", &"caer_bocabajo"]
const FOTOGRAMA_TENDIDO := 39.0

@export var color_capa := AZUL_NOCHE  ## capa y penacho

signal tendido  ## acaba de quedar tendido y sólido (SecuenciaRuinas le pone encima el memorial)

var apariencia: AparienciaJugador
var muerto := false
var cuerpo_solido: StaticBody3D  ## su colisión una vez tendido (la caja la saca de su silueta)
var enterrado := false  ## ya hay un túmulo encima (memorial formado): oculto, quieto y sin colisión

var _t_tendido := 0.0


func _ready() -> void:
	collision_layer = 0  # nadie choca con él: es decorado animado
	collision_mask = Capas.ANDAR
	mirada = rotation.y
	rotation.y = 0.0
	modelo.rotation.y = mirada
	anim = Animador.new(modelo, CLIPS, 1.0, 2.5, true, false)
	apariencia = AparienciaJugador.new(self, modelo)
	apariencia.aplicar(Equipo.new())  # coraza, espada y escudo
	_pintar()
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
		if not is_instance_valid(cuerpo_solido) and _t_tendido >= 0.1:
			_hacer_solido()
		_t_tendido += delta


## Tendido, ya no se le atraviesa (tarea mecanica-memorial): una caja con la silueta del cuerpo (CuerpoCaido), en el
## marco del modelo (que va girado), como hermano suyo; él no choca con ella.
func _hacer_solido() -> void:
	var marco := Node3D.new()
	marco.name = "AliadoTendido"
	get_parent().add_child(marco)
	marco.global_transform = Transform3D(modelo.global_basis.orthonormalized(), modelo.global_position)
	var caja := CuerpoCaido.caja_silueta(marco, modelo, CuerpoCaido.ALTO_TENDIDO)
	cuerpo_solido = CuerpoCaido.crear_colision(marco, caja)
	add_collision_exception_with(cuerpo_solido)
	tendido.emit()


## Queda enterrado bajo el túmulo del memorial: deja de verse y de procesarse, y se quita su caja. No se borra (la
## escena de las ruinas sigue mirándolo).
func enterrar() -> void:
	enterrado = true
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(cuerpo_solido):
		cuerpo_solido.get_parent().queue_free()
	cuerpo_solido = null


## Centro del cuerpo tendido tal como se ve (donde va el túmulo del memorial), en el suelo.
func centro_tendido() -> Vector3:
	if is_instance_valid(cuerpo_solido):
		return cuerpo_solido.global_position * Vector3(1, 0, 1) + Vector3.UP * global_position.y
	return global_position


## Capa y penacho del color de color_capa (AparienciaJugador ya le dio materiales propios: no toca los del .glb).
func _pintar() -> void:
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name != &"capa_tela" and mi.name != &"penacho":
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i) as BaseMaterial3D
			if mat:
				mat.albedo_color = color_capa


## Escudo en alto, quieto.
func guardia() -> void:
	anim.guardia_obj = 1.0
	anim.soltar(0.15)


## Para un golpe con el escudo: el impacto en el escudo, chispas, un paso atrás de 0,2 m (si se pide «retroceso») y (si
## se pide) el «clang». En la pelea en bucle va sin retroceso: nada le devuelve a su sitio y acabaría encima de B.
func bloquear(hacia: Vector3, sonido := true, retroceso := true) -> void:
	anim.poner(&"bloquear", 0.0, 0.04)
	var d := (hacia - global_position) * Vector3(1, 0, 1)
	if retroceso:
		empujar(-d.normalized(), 0.2, 0.25)
	Efectos.chispas(get_parent(), global_position + d.normalized() * 0.35 + Vector3.UP * 0.4)
	if sonido:
		Sonidos.reproducir(&"bloqueo_espada", global_position)
	_volver_a_guardia(13.0 / FPS)


## Parry de ataque, como el del protagonista (Jugador._parry): con la guardia alzada, cuando el golpe va a llegar,
## responde con el tajo 4 del combo desde el final de su preparación. Con await, vuelve en el impacto (fotograma 9,
## 4 fotogramas después), que es cuando quien llama manda al esqueleto hacia atrás. En el impacto: «clang» fuerte,
## chispas dobles, destello, congelado de impacto y sacudida. Se queda con el brazo extendido: vendido, de espaldas.
func contraatacar(hacia: Vector3) -> void:
	var d := ((hacia - global_position) * Vector3(1, 0, 1)).normalized()
	orientar(d)
	anim.guardia_obj = 0.0
	anim.poner(TAJO_PARRY, float(TAJO_DESDE), 0.04)
	Sonidos.reproducir(&"espadazo", global_position)
	await esperar(float(TAJO_IMPACTO - TAJO_DESDE) / FPS)
	Sonidos.reproducir(&"bloqueo_espada", global_position, 5.0)
	for k in 2:
		Efectos.chispas(get_parent(), global_position + d * 0.45 + Vector3.UP * (0.35 + 0.15 * k))
	Efectos.destello(modelo, Color(0.85, 0.95, 1.0, 0.85))
	Efectos.parada(get_tree(), 0.16)
	Efectos.sacudir(get_tree(), 0.14)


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


# --- La sala del foso (SecuenciaFoso) -----------------------------------------------------------------

## Baja el escudo del todo.
func bajar_escudo() -> void:
	anim.guardia_obj = 0.0
	anim.soltar(0.15)


## Alza el escudo en el último instante, con un destello en su canto: es lo que hay que ver para aprender la defensa
## perfecta.
func alzar_escudo(color: Color, duracion: float) -> void:
	guardia()
	var mallas: Array[MeshInstance3D] = []
	var canto := apariencia.escudo
	if canto is MeshInstance3D:
		mallas.append(canto as MeshInstance3D)
	elif canto:
		for n: Node in canto.find_children("*", "MeshInstance3D", true, false):
			mallas.append(n as MeshInstance3D)
	Efectos.brillo(mallas, color, duracion)


## Defensa perfecta: el golpe en el escudo, sin retroceder, y el fuego que sale de vuelta.
func devolver(hacia: Vector3) -> void:
	bloquear(hacia, false, false)
	Sonidos.reproducir(&"fuego_devuelto", global_position)


## Le alcanza algo por el flanco: acusa el golpe y sigue en pie.
func herir() -> void:
	anim.guardia_obj = 0.0
	Efectos.destello(modelo, Color(1.0, 0.35, 0.3, 0.7))
	Sonidos.reproducir(&"impacto", global_position)
	anim.poner(&"recibir_dano", 0.0, 0.05)


## Cae de un golpe, sin más preámbulo, y se queda en el suelo.
func derribar() -> void:
	if muerto:
		return
	muerto = true
	anim.guardia_obj = 0.0
	Efectos.destello(modelo, Color(1.0, 0.35, 0.3, 0.7))
	Sonidos.reproducir(&"impacto", global_position)
	anim.poner(&"caer_bocabajo", 0.0, 0.1)


## Ya estaba caído (el nivel se vuelve a cargar con la escena vista).
func yacer() -> void:
	muerto = true
	anim.guardia_obj = 0.0
	anim.poner(&"caer_bocabajo", FOTOGRAMA_TENDIDO, 0.0)
