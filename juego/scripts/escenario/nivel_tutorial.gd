class_name NivelTutorial
extends NivelPorTramos
## El nivel tutorial, un único escenario hecho de tramos (NivelPorTramos): «El campamento caído» (TramoCampamento) y,
## unido por el derrumbe de la salida norte, «El santuario de Elanda» (TramoRuinas) y, tras su puerta drazga, «La cámara de la llama» (TramoCamara) , «El sello drazgo» (TramoSello) y «El Descenso de los Caídos» (TramoDescenso). Aquí solo se componen los tramos; la
## muerte y el reinicio del mundo los llevan Jugador, ReinicioMundo y cada encuentro.

var campamento: TramoCampamento
var santuario: TramoRuinas
var camara: TramoCamara
var sello: TramoSello
var descenso: TramoDescenso

const TRAMOS := 5  ## cuántos compone (la barra de carga lo necesita antes de instanciar; lo vigila tutorial_carga)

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
	sello = TramoSello.new()  # el último; su dibujo acaba donde empieza el de la cámara (MapaSello.MAPA)
	agregar_tramo(sello, "Tramo4", MapaSello.DESPLAZAMIENTO)
	descenso = TramoDescenso.new()  # el último: se queda con lo que el tramo 4 le cede al oeste
	agregar_tramo(descenso, "Tramo5", MapaDescenso.DESPLAZAMIENTO)


func _enter_tree() -> void:
	super()
	_t0 = Time.get_ticks_msec()


## El destino de «Avanzar», el memorial activo o el despertar.
func punto_de_aparicion() -> Vector2:
	if AVANCES.has(EstadoJuego.avance):
		var datos: Array = AVANCES[EstadoJuego.avance]
		var desp: Vector3 = datos[1]
		return (datos[0] as Vector2) + Vector2(desp.x, desp.z)
	if owner and EstadoJuego.memorial_activo_en(owner.scene_file_path):
		var t: Transform3D = EstadoJuego.memorial_activo["transform"]
		return Vector2(t.origin.x, t.origin.z)
	return MapaTutorial.BEATS[&"Inicio"]


## Además, los que el avance usa nada más llegar (aunque queden a más de 45 m).
func iniciales() -> Array[Tramo]:
	var r := super()
	for t: Tramo in _tramos_del_avance(EstadoJuego.avance):
		if not t in r:
			r.append(t)
	return r


func _tramos_del_avance(id: StringName) -> Array[Tramo]:
	var r: Array[Tramo] = []
	if id == &"tras_mago" or id in AVANCES_TRAS_EL_JEFE:
		r.append(camara)
	if id == &"mirador" or id in AVANCES_DEL_DESCENSO:
		r.append(sello)
	return r


func _al_completar() -> void:
	if EstadoJuego.avance != &"":
		aplicar_avance.call_deferred()  # tras TutorialInicio._empezar, que también va aplazado
	print_verbose("NivelTutorial: construido en %d ms" % (Time.get_ticks_msec() - _t0))


# --- «Avanzar» del menú ----------------------------------------------------------------------------------

## Puntos a los que se salta desde el menú: {id: [posición local en el tramo, tramo, dirección de mirada]}.
const AVANCES := {
	&"camara": [Vector2(20, 29.5), MapaCamara.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # arriba de la escalinata, ante la cámara
	&"tras_mago": [Vector2(20, 24.0), MapaCamara.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # dentro de la cámara con el jefe vencido, el sombrero sin inspeccionar y el cristal ya surgido
	&"sala_sello": [MapaSello.AVANCE_SALA, MapaSello.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # en la sala del sello, ante la puerta cerrada
	&"mirador": [MapaSello.AVANCE_MIRADOR, MapaSello.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # en el mirador, con la puerta abierta
	&"descenso": [Vector2(11, 176), MapaDescenso.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # en el claro del caído
	&"ejercito": [Vector2(57.3, 110.5), MapaDescenso.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # antes del ejército
	&"vado": [Vector2(42, 82), MapaDescenso.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # bajando al vado
	&"muro": [Vector2(61, 40), MapaDescenso.DESPLAZAMIENTO, Vector3(0, 0, -1)],  # ante el umbral del muro
}
const AVANCE_ESPERANZA := 5  ## esperanza con la que se llega a un avance
## Los avances que se alcanzan tras vencer al mago negro: llegan con los sellos de la cámara apagados y sin jefe.
const AVANCES_DEL_DESCENSO: Array[StringName] = [&"descenso", &"ejercito", &"vado", &"muro"]
const AVANCES_TRAS_EL_JEFE: Array[StringName] = [&"sala_sello", &"mirador", &"descenso", &"ejercito", &"vado", &"muro"]


## Salta a un punto del tutorial sin jugarlo entero: sin el despertar, con el equipo que se recoge al inicio (espada y
## escudo), 5 de esperanza y el punto como sitio de reaparición. Lo pide el menú con «EstadoJuego.avance»; se consume.
func aplicar_avance() -> void:
	var id := EstadoJuego.avance
	EstadoJuego.avance = &""
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if not AVANCES.has(id) or not j:
		return
	for t in _tramos_del_avance(id):
		asegurar(t)
	inicio.omitir()
	var datos: Array = AVANCES[id]
	var local: Vector2 = datos[0]
	var desp: Vector3 = datos[1]
	var mundo := local + Vector2(desp.x, desp.z)
	var p := Vector3(mundo.x, altura_pisable(mundo) + 0.1, mundo.y)
	j.global_position = p
	j.punto_seguro = p
	j.orientar(datos[2])
	j.modelo.rotation.y = j.mirada
	j.reset_physics_interpolation()
	if j.camara:
		j.camara.saltar_a_objetivo()
	if id == &"tras_mago":
		EstadoJuego.mago_negro_vencido = true
		camara.combate.recargar_vencido()
	if id == &"tras_mago" or id in AVANCES_TRAS_EL_JEFE:
		camara.arcano.activar()  # vista arcana: el jefe está vencido (ya hubo derrota): el zumbido suena y lo arcano espera a la túnica
	if id in AVANCES_TRAS_EL_JEFE:
		camara.apagar_combate()
		EstadoJuego.mago_negro_vencido = true  # recarga coherente (§5.7): vencido, sombrero hecho y cristal roto
		EstadoJuego.sombrero_inspeccionado = true
		EstadoJuego.cristal_pila_roto = true
		# La sala del sello se prueba como hechicero: con la túnica puesta y el bastón en la mano (el sombrero los da, pero no los equipa).
		j.equipo.obtener(Equipo.TUNICA)
		j.equipo.obtener(Equipo.BASTON)
		j.equipar_atuendo(&"hechicero")
		if id in AVANCES_DEL_DESCENSO:
			EstadoJuego.panoramica_vista = true  # se llega después del mirador
		if id == &"mirador" or id in AVANCES_DEL_DESCENSO:
			sello.sala.abrir_ya()
	EstadoJuego.sumar_esperanza(AVANCE_ESPERANZA)
	EstadoJuego.fijar_memorial_activo(get_tree().current_scene.scene_file_path, &"avance", Transform3D(Basis.looking_at(datos[2]), p))


# --- Tecla de depuración -----------------------------------------------------------------------------------

## F9, solo en builds de depuración (no existe en el juego exportado): abre el paso para recorrer el tutorial a mano de la
## cámara de la llama a la bajada: apaga el combate y los sellos de la cámara y abre la puerta de la sala del sello. Es
## de depuración (sigue tras t4-sala-sello: la puerta ya la abre el juego de verdad, rompiendo los dos cristales; aquí se abre de golpe).
func _unhandled_input(evento: InputEvent) -> void:
	if OS.is_debug_build() and evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F9:
		abrir_paso_de_depuracion()
		get_viewport().set_input_as_handled()


func abrir_paso_de_depuracion() -> void:
	asegurar(camara)
	asegurar(sello)
	camara.apagar_combate()
	sello.sala.abrir_ya()
