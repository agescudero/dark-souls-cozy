class_name NivelTutorial
extends NivelPorTramos
## El nivel tutorial, un único escenario hecho de tramos (NivelPorTramos): «El campamento caído» (TramoCampamento) y,
## unido por el derrumbe de la salida norte, «El santuario de Elanda» (TramoRuinas) y, tras su puerta drazga, «La cámara de la llama» (TramoCamara). Aquí solo se componen y se lleva la
## muerte y la reaparición.

var campamento: TramoCampamento
var santuario: TramoRuinas
var camara: TramoCamara

## Atajos a las secuencias y datos del tramo 1.
var inicio: TutorialInicio:
	get: return campamento.inicio
var combate: TutorialCombate:
	get: return campamento.combate
var ruinas: SecuenciaRuinas:
	get: return campamento.ruinas
var atmosfera: AtmosferaTutorial:
	get: return campamento.atmosfera
var copas: PackedVector2Array:
	get: return campamento.copas
var esparcido: Dictionary:
	get: return campamento.esparcido

var _zona_muerte: StringName  ## zona de enemigos donde cayó el caballero (sus enemigos se reinician al reaparecer)
var _t0 := 0


func _init() -> void:
	campamento = TramoCampamento.new()
	agregar_tramo(campamento, "Tramo1")
	santuario = TramoRuinas.new()
	agregar_tramo(santuario, "Tramo2", MapaRuinas.DESPLAZAMIENTO)
	camara = TramoCamara.new()  # el último: sus celdas ganan en la costura (ver MapaRuinas.MAPA)
	agregar_tramo(camara, "Tramo3", MapaCamara.DESPLAZAMIENTO)


func _enter_tree() -> void:
	super()
	_t0 = Time.get_ticks_msec()


func _ready() -> void:
	_conectar_jugador.call_deferred()  # el jugador aún no está listo
	if EstadoJuego.avance != &"":
		aplicar_avance.call_deferred()  # tras TutorialInicio._empezar, que también va aplazado
	print_verbose("NivelTutorial: construido en %d ms" % (Time.get_ticks_msec() - _t0))


# --- «Avanzar» del menú ----------------------------------------------------------------------------------

## Puntos a los que se salta desde el menú: {id: [posición local en el tramo, tramo, dirección de mirada]}.
const AVANCES := {
	&"camara": [Vector2(20, 29.5), MapaCamara.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # arriba de la escalinata, ante la cámara
}
const AVANCE_ESPERANZA := 5  ## esperanza con la que se llega a un avance
const AVANCE_ORDEN_CHECKPOINT := 7  ## por encima de CP5 (el del foso): morir devuelve aquí


## Salta a un punto del tutorial sin jugarlo entero: sin el despertar, con el equipo que se recoge al inicio (espada y
## escudo), 5 de esperanza y el punto como checkpoint. Lo pide el menú con «EstadoJuego.avance»; se consume.
func aplicar_avance() -> void:
	var id := EstadoJuego.avance
	EstadoJuego.avance = &""
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not AVANCES.has(id) or not j:
		return
	inicio.omitir()
	var datos: Array = AVANCES[id]
	var local: Vector2 = datos[0]
	var desp: Vector3 = datos[1]
	var p := Vector3(local.x + desp.x, MapaCamara.altura(local) + desp.y + 0.1, local.y + desp.z)
	j.global_position = p
	j.punto_seguro = p
	j.orientar(datos[2])
	j.modelo.rotation.y = j.mirada
	j.reset_physics_interpolation()
	if j.camara:
		j.camara.saltar_a_objetivo()
	EstadoJuego.sumar_esperanza(AVANCE_ESPERANZA)
	EstadoJuego.guardar_checkpoint(Transform3D(Basis.looking_at(datos[2]), p), AVANCE_ORDEN_CHECKPOINT,
			get_tree().current_scene.scene_file_path, true)


# --- Muerte y reaparición (F5) -----------------------------------------------------------------------
# Al morir, el caballero reaparece en el último checkpoint (Jugador._reaparecer). Mientras la pantalla sigue en negro,
# los enemigos que siguen en pie en la zona donde cayó vuelven a su puesto con la vida llena; los muertos siguen
# muertos y las llamitas sin recoger, donde cayeron.

func _conectar_jugador() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not j:
		return
	j.murio.connect(func() -> void: _zona_muerte = zona_en(j.global_position))
	j.reaparecio.connect(_al_reaparecer)


func _al_reaparecer(revivido: bool) -> void:
	if not revivido or _zona_muerte == &"":
		return
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		var enemigo := e as Enemigo
		if enemigo and enemigo.zona == _zona_muerte:
			enemigo.reiniciar()



