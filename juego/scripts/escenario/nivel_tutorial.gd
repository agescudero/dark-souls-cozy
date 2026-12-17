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
	print_verbose("NivelTutorial: construido en %d ms" % (Time.get_ticks_msec() - _t0))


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



