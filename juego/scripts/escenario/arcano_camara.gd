class_name ArcanoCamara
extends VistaArcana
## La vista arcana de la cámara de la llama (tutorial 04 ④ y ⑤; tarea vista-arcana). Hijo de `Tramo3`, en sus coordenadas
## locales. Monta dos `ConjuntoArcano` con los datos de `MapaCamara.ARCANO_*`:
## - `pretil`  (`SIN_TUNICA`): el tramo del pretil este de (28,5, 16,75) a (28,5, 19,25). Con la túnica se esfuma y deja de chocar.
## - `puente`  (`CON_TUNICA`): el puente de (28, 18) a (33,5, 18) y el oratorio octogonal, flotando a +10, una ruina
##   espectral (`RuinaArcana`): losas, pretiles mellados y pilares rotos; límites invisibles de 3 m, el altar, la llamita
##   (37, 18), las nueve vasijas con oro, su luz, sus volutas y la niebla a ras de suelo.
## - el `tapon`: la pared invisible que cierra el paso del borde de la cámara (el terreno no levanta la suya ahí:
##   `TramoCamara.paso_limites`) mientras el puente no existe. Se apaga con la colisión del puente.
## `activar()` enciende la vista (el zumbido empieza): la derrota del mago en su fotograma 84, o desde el principio al recargar
## con el jefe vencido. La primera revelación es una cinemática corta (tarea zonas-magicas): el caballero se para, la cámara se
## centra en la entrada del puente con el mensaje de la visión de mago y vuelve.

const LLAMA := preload("res://escenas/llama_esperanza.tscn")
const PIEDRA_KIT := "drazgo_verde"
const BORDE_PRETIL := 0.4  ## m: medio grosor del pretil (su huella llega a 28,1–28,9)

@export var deriva_peso := 1.0  ## cuánto va la cámara hacia ARCANO_DERIVA (0 = nada, 1 = centrada en él)
@export var deriva_ida := 0.8  ## s hasta el encuadre
@export var deriva_total := 3.5  ## s con peso (desde que empieza)
@export var deriva_vuelta := 1.0  ## s de vuelta al caballero
@export var luz_oratorio := 6.0  ## m de alcance de la luz turquesa del oratorio

var pretil: ConjuntoArcano
var llamita: LlamaEsperanza
var altar: MeshInstance3D
var derivas := 0  ## cuántas veces se ha llevado la cámara (los guiones lo cuentan)

var _camara: CamaraIso
var _espera: Jugador  ## primera revelación pendiente: el caballero, hasta que esté libre y en el suelo


func _ready() -> void:
	name = "ArcanoCamara"
	prefijo = "arcano"
	altura = MapaCamara.ARCANO_ALTURA
	grueso = MapaCamara.ARCANO_GRUESO
	ancho_puente = MapaCamara.ARCANO_ANCHO_PUENTE
	boca = MapaCamara.ARCANO_PUENTE[1]
	_montar_pretil()
	_montar_puente()
	_montar_tapon()
	puente.revelado_por_primera_vez.connect(_derivar_camara)
	_enlazar_tapon()
	if EstadoJuego.mago_negro_vencido:
		activar()  # recarga con el jefe vencido: la vista ya está activa


## Enciende la vista arcana: suena el zumbido y lo `CON_TUNICA` empieza a existir cuando la túnica esté puesta.
func activar() -> void:
	pretil.activo = true
	puente.activo = true


func esta_activo() -> bool:
	return puente.activo


# --- Montaje -------------------------------------------------------------------------------------

func _montar_pretil() -> void:
	pretil = ConjuntoArcano.new()
	pretil.name = "PretilArcano"
	pretil.modo = ConjuntoArcano.Modo.SIN_TUNICA
	var a := MapaCamara.ARCANO_PRETIL[0]
	var b := MapaCamara.ARCANO_PRETIL[1]
	var y := MapaCamara.ARCANO_ALTURA
	pretil.y_suelo = y
	pretil.origen_barrido = Vector3(a.x, y, (a.y + b.y) * 0.5)
	pretil.alcance_barrido = 1.8
	pretil.huellas = [PackedVector2Array([Vector2(a.x - BORDE_PRETIL, a.y), Vector2(a.x + BORDE_PRETIL, a.y),
			Vector2(b.x + BORDE_PRETIL, b.y), Vector2(b.x - BORDE_PRETIL, b.y)])]
	var tam := Vector3(MapaCamara.ARCANO_PRETIL_GROSOR, MapaCamara.ALTO_PRETIL, a.distance_to(b))
	var centro := Vector3(a.x, y + tam.y * 0.5, (a.y + b.y) * 0.5)
	var malla := MeshInstance3D.new()
	malla.name = "Malla"
	malla.mesh = _caja(tam)
	malla.material_override = KitDrazgo.material(PIEDRA_KIT)
	malla.position = centro
	pretil.contenido.add_child(malla)
	pretil.contenido.add_child(_cuerpo("Choque", Capas.ESCENARIO, tam, centro))
	add_child(pretil)


func _montar_puente() -> void:
	puente = ConjuntoArcano.new()
	puente.name = "PuenteArcano"
	puente.modo = ConjuntoArcano.Modo.CON_TUNICA
	var y := MapaCamara.ARCANO_ALTURA
	puente.y_suelo = y
	puente.huellas = MapaCamara.huellas_arcanas()
	puente.origen_barrido = Vector3(MapaCamara.ARCANO_PRETIL[0].x, y, 18.0)
	puente.alcance_barrido = 13.0
	puente.punto_zumbido = Vector3(MapaCamara.ARCANO_ZUMBIDO.x, y + 1.0, MapaCamara.ARCANO_ZUMBIDO.y)
	var c := puente.contenido
	_suelo_puente(c)
	_plataforma(c, "SueloOratorio", MapaCamara.ARCANO_ORATORIO, 2)
	_pretiles(c, MapaCamara.ARCANO_ORATORIO, MapaCamara.ARCANO_PRETIL_ORATORIO)
	_pilares(c, MapaCamara.ARCANO_PILARES)
	_limites(c)
	_altar_y_llamita(c)
	_vasijas(c, MapaCamara.ARCANO_VASIJAS, MapaCamara.ARCANO_ORO)
	_luz_y_motas(c)
	add_child(puente)


func _suelo_puente(c: Node3D) -> void:
	var a := MapaCamara.ARCANO_PUENTE[0]
	var b := MapaCamara.ARCANO_PUENTE[1]
	var m := MapaCamara.ARCANO_ANCHO_PUENTE * 0.5
	var tam := Vector3(a.distance_to(b), MapaCamara.ARCANO_GRUESO, MapaCamara.ARCANO_ANCHO_PUENTE)
	var centro := Vector3((a.x + b.x) * 0.5, MapaCamara.ARCANO_ALTURA - tam.y * 0.5, a.y)
	var poli := PackedVector2Array([Vector2(a.x, a.y - m), Vector2(b.x, b.y - m), Vector2(b.x, b.y + m), Vector2(a.x, a.y + m)])
	_losa(c, "SueloPuente", poli, PackedInt32Array([1, 3]), 1)  # los dos extremos enlazan con la cámara y el oratorio
	c.add_child(_cuerpo("SueloPuenteChoque", Capas.ESCENARIO, tam, centro))


## Las paredes invisibles: el borde del oratorio salvo la boca del puente, y los dos lados del puente.
func _limites(c: Node3D) -> void:
	_limite_plataforma(c, MapaCamara.ARCANO_ORATORIO, MapaCamara.ARCANO_ALTO_LIMITE)
	var a := MapaCamara.ARCANO_PUENTE[0]
	_limite_puente(c, a.x - 0.2, MapaCamara.ARCANO_PUENTE[1].x, a.y, MapaCamara.ARCANO_ALTO_LIMITE)


func _altar_y_llamita(c: Node3D) -> void:
	var p := MapaCamara.ARCANO_ALTAR
	var y := MapaCamara.ARCANO_ALTURA
	var tam := Vector3(0.9, MapaCamara.ARCANO_ALTO_ALTAR, 0.9)
	var malla := Recursos.obtener(&"arcano_altar",
			func() -> ArrayMesh: return RuinaArcana.altar(tam.x, tam.y)) as ArrayMesh
	altar = _pieza(c, "Altar", malla, tam, Vector3(p.x, y + tam.y * 0.5, p.y))
	llamita = LLAMA.instantiate() as LlamaEsperanza
	llamita.name = "LlamitaOratorio"
	llamita.valor = 1
	llamita.position = Vector3(MapaCamara.ARCANO_LLAMITA.x, y + tam.y, MapaCamara.ARCANO_LLAMITA.y)
	c.add_child(llamita)


## El brillo turquesa suave del oratorio (una luz de `luz_oratorio` m, baja), unas volutas que suben y la niebla a ras de
## suelo, casi quieta, sobre el oratorio y el puente.
func _luz_y_motas(c: Node3D) -> void:
	var y := MapaCamara.ARCANO_ALTURA
	var centro := Vector3(MapaCamara.ARCANO_ALTAR.x, y + 1.2, MapaCamara.ARCANO_ALTAR.y)
	_luz(c, "LuzOratorio", centro, luz_oratorio)
	_motas(c, Vector3(centro.x, y + 0.4, centro.z), Vector3(2.6, 0.2, 2.6), 26)
	var a := MapaCamara.ARCANO_PUENTE[0]
	var b := MapaCamara.ARCANO_PUENTE[1]
	_niebla(c, "NieblaOratorio", Vector3(centro.x, y + 0.08, centro.z), Vector3(2.8, 0.03, 2.8), 16)
	_niebla(c, "NieblaPuente", Vector3((a.x + b.x) * 0.5, y + 0.08, a.y), Vector3((b.x - a.x) * 0.45, 0.03, 0.8), 8)


## El tapón: pared invisible de 3 m en el borde de la cámara, en el paso que el terreno deja abierto. Existe mientras no
## exista el puente. Está fuera del grosor del pretil (x < 28,1) y del suelo del puente: nadie queda dentro.
func _montar_tapon() -> void:
	_tapon(_borde_x() + 0.05, MapaCamara.ARCANO_PUENTE[0].y, MapaCamara.ARCANO_ALTO_LIMITE)


## Dónde corta el borde de lo pisable a lo largo de z = 18 (donde el terreno tendría su pared invisible).
func _borde_x() -> float:
	var p := MapaCamara.ARCANO_PUENTE[0]
	var x := 26.0
	while x < 30.0 and MapaCamara.transitable(Vector2(x, p.y)) >= 0.0:
		x += 0.05
	return x


# --- Cámara ---------------------------------------------------------------------------------------

## La primera revelación (tarea zonas-magicas): queda pendiente hasta que el caballero esté libre y en el suelo (el cambio de
## atuendo dura 0,35 s y el menú de equipo puede abrirse en el aire). Solo con el caballero en la cámara del mago: fuera no
## puede ser la primera vez en una partida normal (el bastón pide la túnica y las salidas se abren con él), salvo con «Avanzar».
func _derivar_camara() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if j == null:
		return
	var p := to_local(j.global_position)
	if MapaCamara.zona_en(Vector2(p.x, p.z)) == &"":
		return
	_espera = j


## Con la pausa o el menú de equipo abiertos este nodo no avanza: la cinemática empieza al cerrarlos.
func _physics_process(_delta: float) -> void:
	if _espera == null or _espera.estado != Jugador.Estado.LIBRE or not _espera.is_on_floor():
		return
	_cinematica(_espera)
	_espera = null


## El caballero se para, la cámara se centra en la entrada del puente mientras sale el mensaje, y vuelve. La espera va en un
## tween de este nodo, no en el de la cámara: otro enfoque corta el suyo y el control no volvería.
func _cinematica(j: Jugador) -> void:
	if _camara == null:
		_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	if _camara == null:
		return
	derivas += 1
	j.tomar_control()
	var d := MapaCamara.ARCANO_DERIVA
	_camara.asomar(to_global(Vector3(d.x, MapaCamara.ARCANO_ALTURA, d.y)), deriva_ida, deriva_peso, deriva_total, deriva_vuelta)
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	if interfaz:
		interfaz.mostrar_mensaje_narrativo(tr(&"arcano_vision_mago"))
	var fin := create_tween()
	fin.tween_interval(deriva_total + deriva_vuelta)
	fin.tween_callback(j.devolver_control)


# --- Utilidades -----------------------------------------------------------------------------------

func _caja(tam: Vector3) -> BoxMesh:
	return Recursos.obtener(StringName("arcano_malla_%d_%d_%d" % [roundi(tam.x * 100), roundi(tam.y * 100), roundi(tam.z * 100)]),
			func() -> BoxMesh:
				var m := BoxMesh.new()
				m.size = tam
				return m) as BoxMesh
