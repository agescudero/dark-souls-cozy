class_name NivelTutorial
extends NivelPorTramos
## El nivel tutorial, un único escenario hecho de tramos (NivelPorTramos): «El campamento caído» (TramoCampamento) y,
## unido por el derrumbe de la salida norte, «El santuario de Elanda» (TramoRuinas) y, tras su puerta drazga, «La cámara de la llama» (TramoCamara). Aquí solo se componen los tramos; la
## muerte y el reinicio del mundo los llevan Jugador, ReinicioMundo y cada encuentro.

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
	if EstadoJuego.avance != &"":
		aplicar_avance.call_deferred()  # tras TutorialInicio._empezar, que también va aplazado
	print_verbose("NivelTutorial: construido en %d ms" % (Time.get_ticks_msec() - _t0))


# --- «Avanzar» del menú ----------------------------------------------------------------------------------

## Puntos a los que se salta desde el menú: {id: [posición local en el tramo, tramo, dirección de mirada]}.
const AVANCES := {
	&"camara": [Vector2(20, 29.5), MapaCamara.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # arriba de la escalinata, ante la cámara
}
const AVANCE_ESPERANZA := 5  ## esperanza con la que se llega a un avance


## Salta a un punto del tutorial sin jugarlo entero: sin el despertar, con el equipo que se recoge al inicio (espada y
## escudo), 5 de esperanza y el punto como sitio de reaparición. Lo pide el menú con «EstadoJuego.avance»; se consume.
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
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"avance", Transform3D(Basis.looking_at(datos[2]), p))
