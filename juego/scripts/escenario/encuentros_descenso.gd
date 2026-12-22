class_name EncuentrosDescenso
extends Node3D
## Los encuentros del tramo 5 (tarea t5-tabas-vigia), desde MapaDescenso: los dos de las tabas en el corrillo y el vigía
## con su cuerno, la antorcha y tres dormidos en la barranquera. Los de las tabas los devuelve ReinicioMundo como a
## cualquiera; el vigía, el cuerno y los dormidos los reinicia este nodo (grupo «reiniciables»): con el reinicio general,
## los ya alzados volverían de pie y despiertos. Los siguientes encuentros del tramo se añaden aquí.

const ESQUELETO := "res://escenas/esqueleto_sin_escudo.tscn"
const VISTA_ALZADOS := 12.0  ## m: desde el extremo sur de la barranquera hasta el cuerno (con 7 no acudirían)

var tabas: Array[Esqueleto] = []
var partida: PartidaTabas
var vigia: Esqueleto
var carrera: Vigia
var cuerno: Cuerno
var dormidos: Array[Esqueleto] = []
var reposo: ReposoLejanos

var _tramo: Tramo
var _anterior := Vector2.INF  ## dónde estaba el caballero el paso anterior (local), para el trigger


func _init(tramo: Tramo) -> void:
	_tramo = tramo
	name = "Encuentros"


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	_crear_tabas()
	_crear_vigia()
	_crear_antorcha()
	reposo = ReposoLejanos.new()
	reposo.name = "ReposoLejanos"
	reposo.enemigos.assign(tabas + [vigia] + dormidos)
	add_child(reposo)
	_buscar.call_deferred()  # el tramo se construye antes que el caballero


func _buscar() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	for e: Esqueleto in reposo.enemigos:
		e.objetivo = j


func reiniciar_mundo() -> void:
	cuerno.reponer()
	carrera.reiniciar()
	vigia.cambiar_puesto(vigia.get_meta(&"puesto"))
	vigia.ancla_correa = vigia.get_meta(&"puesto")
	vigia.revivir()
	for e in dormidos:
		e.volver_a_dormir()
	_anterior = Vector2.INF


func _physics_process(_delta: float) -> void:
	var j := vigia.objetivo
	if j == null:
		return
	var w := j.global_position - _tramo.global_position
	var p := Vector2(w.x, w.z)
	# Un salto de más de 2 m es un reaparecer o un avance del menú, no alguien que cruza.
	if _anterior.is_finite() and p.distance_to(_anterior) < 2.0 and Geometry2D.segment_intersects_segment(
			_anterior, p, MapaDescenso.TRIGGER_VIGIA_A, MapaDescenso.TRIGGER_VIGIA_B) != null:
		if vigia.esta_vivo() and carrera.fase == Vigia.Fase.GUARDIA and not cuerno.sonado:
			vigia.alertar(Vigilancia.VISTA)
			carrera.disparar()
	_anterior = p


# --- Construcción -------------------------------------------------------------------------------------

func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, _tramo.altura(p), p.y)


func _crear(nombre: String, puesto: Vector2, mira: Vector2) -> Esqueleto:
	var e := (load(ESQUELETO) as PackedScene).instantiate() as Esqueleto
	e.name = nombre
	e.position = _en(puesto)
	e.rotation.y = atan2(mira.x - puesto.x, mira.y - puesto.y)
	e.rearmarse = false
	e.suelta_esperanza = true
	return e


func _crear_tabas() -> void:
	var puestos := [MapaDescenso.TABA_1, MapaDescenso.TABA_2]
	for i in 2:
		var e := _crear("Taba%d" % (i + 1), puestos[i], puestos[1 - i])
		e.distraido = true
		add_child(e)
		tabas.append(e)
	partida = PartidaTabas.new()
	partida.name = "PartidaTabas"
	partida.position = _en((MapaDescenso.TABA_1 + MapaDescenso.TABA_2) * 0.5)
	partida.jugadores.assign(tabas)
	add_child(partida)


func _crear_vigia() -> void:
	cuerno = Cuerno.new()
	cuerno.name = "Cuerno"
	cuerno.position = _en(MapaDescenso.CUERNO)
	add_child(cuerno)

	vigia = _crear("Vigia", MapaDescenso.VIGIA, MapaDescenso.VIGIA_MIRA)
	vigia.reinicio_memorial = false
	carrera = Vigia.new()
	carrera.name = "Carrera"
	carrera.cuerno = cuerno
	for p: Vector2 in MapaDescenso.RUTA_VIGIA:
		carrera.ruta.append(_tramo.to_global(_en(p)))
	carrera.mira = _tramo.to_global(_en(MapaDescenso.VIGIA_MIRA))
	vigia.add_child(carrera)
	add_child(vigia)
	vigia.set_meta(&"puesto", vigia.global_position)

	for i in MapaDescenso.DORMIDOS.size():
		var e := _crear("Dormido%d" % (i + 1), MapaDescenso.DORMIDOS[i], MapaDescenso.VIGIA_MIRA)
		e.sigilo = false
		e.reinicio_memorial = false
		e.delatable = true
		e.vista = VISTA_ALZADOS
		e.correa = VISTA_ALZADOS
		add_child(e)
		e.dormir()
		dormidos.append(e)
	cuerno.alza.assign(dormidos)


## Un hachón clavado en el suelo, con su llama y su luz cálida (sin sombra).
func _crear_antorcha() -> void:
	var antorcha := Node3D.new()
	antorcha.name = "Antorcha"
	antorcha.position = _en(MapaDescenso.ANTORCHA)
	add_child(antorcha)
	var palo := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(0.09, 1.2, 0.09)
	var madera := StandardMaterial3D.new()
	madera.albedo_color = Cuerno.MADERA
	caja.material = madera
	palo.mesh = caja
	palo.position.y = 0.6
	antorcha.add_child(palo)
	var luz := LuzParpadeo.new()
	luz.name = "Luz"
	luz.grupo = &"luces_descenso"
	luz.position.y = 1.3
	antorcha.add_child(luz)
