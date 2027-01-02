class_name NivelPorTramos
extends Node3D
## Un nivel continuo hecho de tramos (tarea t2-mundo-continuo; docs/arquitectura.md, «Mundo continuo»). Compone lo que
## un tramo no puede saber solo: qué es pisable (el máximo de todos), a qué altura está el suelo, de quién es cada celda
## del terreno y qué tramo contesta por un punto. Cumple el contrato de los niveles: grupos «mapa» (zona_en, suelo_en)
## y «nivel» (zona_poblada_en).
##
## Todos los «p» Vector2 de aquí son coordenadas del MUNDO (x, z). Las subclases crean sus tramos en _init, para que
## las consultas funcionen sin árbol de escena (pruebas unitarias).

const FUERA := -10.0  ## distancia con signo donde ningún tramo mide
const HOLGURA_MAPA := 2.0  ## m más allá de su dibujo en los que un tramo todavía mide
const INFLUENCIA := -1.0  ## un tramo decide la altura hasta 1 m fuera de lo que se pisa de él

var tramos: Array[Tramo] = []
var activacion: ActivacionTramos  ## duerme los lejanos (solo con el nivel en el árbol)
var ritmo: RitmoPersonajes  ## abarata a los personajes que no se ven
# Rectángulos de cada tramo en el mundo, calculados una vez: su dibujo, hasta dónde mide y su bosque de fondo.
var _mapas: Array[Rect2] = []
var _medibles: Array[Rect2] = []
var _fondos: Array[Rect2] = []

## Terreno horneado (tarea arranque-suelo): la utilidad y las pruebas lo apagan para calcularlo.
var usar_horneado := true
var carpeta_horneado := Horneado.CARPETA
var _horneados := {}
var _rutas_horneado := {}
var _horneados_leidos := false

## Montaje por proximidad (tarea carga-por-proximidad): de entrada solo se montan los tramos de «iniciales()» y el resto
## los monta MontajeTramos mientras se juega. El piloto lo monta todo de golpe salvo que el guion pida lo contrario.
var gradual := EstadoJuego.carga_gradual
var montaje: MontajeTramos
var listo := false  ## ya se puede jugar: los tramos iniciales están montados


## El archivo horneado de un tramo («» si hay que calcularlo). La primera vez comprueba que valen todos.
func ruta_horneado(t: Tramo) -> String:
	if not usar_horneado:
		return ""
	if not _horneados_leidos:
		_horneados_leidos = true
		_rutas_horneado = Horneado.comprobar(carpeta_horneado, ficha_tramos())
	return _rutas_horneado.get(String(t.name), "")


## Lo horneado de un tramo, o null si hay que calcularlo. Se lee al pedirlo, cada tramo el suyo.
func horneado_de(t: Tramo) -> TerrenoHorneado:
	var ruta := ruta_horneado(t)
	if ruta == "":
		return null
	if not _horneados.has(ruta):
		var h := ResourceLoader.load(ruta) as TerrenoHorneado
		_horneados[ruta] = h if h and h.completo else null
	return _horneados[ruta]


## [nombre, script, desplazamiento] de cada tramo: lo que entra en la firma de lo horneado.
func ficha_tramos() -> Array:
	return tramos.map(func(t: Tramo) -> Array: return [String(t.name), (t.get_script() as Script).resource_path, t.desplazamiento()])


func agregar_tramo(t: Tramo, nombre: String, desplazamiento := Vector3.ZERO) -> void:
	t.name = nombre
	t.position = desplazamiento
	t.nivel = self
	tramos.append(t)
	var mapa := Rect2(t.mapa().position + t.desplazamiento(), t.mapa().size)
	_mapas.append(mapa)
	_medibles.append(mapa.grow(HOLGURA_MAPA))
	_fondos.append(mapa.grow(t.margen()))
	add_child(t)


## Carga por partes (tarea menu-inicio): antes de entrar en el árbol, Transicion aplaza los tramos y luego los monta uno
## por fotograma; el nivel no se da por montado hasta completar(). Cargado de golpe (F6, pruebas), todo pasa en _ready.
var por_partes := false
signal completado  ## el nivel cargado por partes ya está listo para jugar (sus tramos iniciales)


## Aplaza los tramos (con el nivel aún fuera del árbol) y devuelve, en orden, los que hay que montar antes de jugar.
func separar_tramos() -> Array[Tramo]:
	por_partes = true
	for t in tramos:
		t.aplazado = true
	return iniciales()


func anadir_tramo(t: Tramo) -> void:
	asegurar(t)


## Con los tramos iniciales montados.
func completar() -> void:
	por_partes = false
	listo = true
	completado.emit()
	_al_completar()


## Dónde va a aparecer el caballero (x, z): lo que hay cerca se monta antes de jugar.
func punto_de_aparicion() -> Vector2:
	return Vector2.ZERO


## Los tramos que hay que montar antes de jugar: todos si la carga no es gradual; si lo es, el primero (pone al caballero
## como empieza la partida) y los que ya están cerca de donde aparece.
func iniciales() -> Array[Tramo]:
	var r: Array[Tramo] = []
	var p := punto_de_aparicion()
	for i in tramos.size():
		if not gradual or i == 0 or ReglasActivacion.urgente(distancia(tramos[i], p)):
			r.append(tramos[i])
	return r


## De un punto del mundo al dibujo de un tramo con su margen de bosque (0 dentro).
func distancia(t: Tramo, p: Vector2) -> float:
	return ReglasActivacion.distancia_a_rect(p, _fondos[tramos.find(t)])


## El tramo, entero ya: si está a medias se termina de golpe. Lo que hable con un tramo lejano lo pide antes.
func asegurar(t: Tramo) -> void:
	if t.montado or not t.is_inside_tree():
		return
	t.montar()
	t.visible = true
	t.process_mode = Node.PROCESS_MODE_INHERIT


## Un tramo montado mientras se juega, lejos: queda dormido.
func dejar_montado(t: Tramo) -> void:
	activacion.dejar_dormido(t)


func _ready() -> void:
	if por_partes:
		return
	if gradual:
		for t in iniciales():
			asegurar(t)
	listo = true
	_al_completar()


## Lo que la subclase hace con el nivel listo (nunca en su _ready: en la carga por partes aún no hay tramos montados).
func _al_completar() -> void:
	pass


## En _enter_tree, antes que cualquier _ready (también el de los tramos, que son hijos).
func _enter_tree() -> void:
	add_to_group(&"mapa")
	add_to_group(&"nivel")
	if gradual:  # antes que el _ready de los tramos
		for t in tramos:
			t.aplazado = true
	for t in tramos:
		if t.aplazado and not t.montado:
			t.visible = false
			t.process_mode = Node.PROCESS_MODE_DISABLED
	if activacion == null:
		activacion = ActivacionTramos.new(self)
		add_child(activacion, false, Node.INTERNAL_MODE_BACK)
		ritmo = RitmoPersonajes.new()
		add_child(ritmo, false, Node.INTERNAL_MODE_BACK)
		montaje = MontajeTramos.new(self)
		add_child(montaje, false, Node.INTERNAL_MODE_BACK)


## Contrato de los niveles (ver Nivel.zona_poblada_en): los niveles por tramos no tienen aún zonas pobladas.
func zona_poblada_en(_p: Vector3) -> bool:
	return false


## La zona de enemigos de un punto del mundo.
func zona_en(p: Vector3) -> StringName:
	var t := tramo_en(Vector2(p.x, p.z))
	return t.zona_en(Vector2(p.x, p.z) - t.desplazamiento()) if t else &""


## ¿Puede guardarse este punto del mundo como «último suelo seguro»? (Jugador)
func suelo_seguro(p: Vector3) -> bool:
	var t := tramo_en(Vector2(p.x, p.z))
	return t.suelo_seguro(Vector2(p.x, p.z) - t.desplazamiento()) if t else true


## Por debajo de qué altura del mundo se rescata a quien está en este punto (Jugador).
func cota_rescate_en(p: Vector3) -> float:
	var t := tramo_en(Vector2(p.x, p.z))
	return t.cota_rescate(Vector2(p.x, p.z) - t.desplazamiento()) + t.position.y if t else -6.0


## Rombos que quita caer a un vacío junto a este punto del mundo (Jugador, tras el rescate).
func dano_caida_en(p: Vector3) -> int:
	var t := tramo_en(Vector2(p.x, p.z))
	return t.dano_caida() if t else 0


## Qué se pisa en un punto del mundo (sonido de los pasos, PasosJugador).
func suelo_en(p: Vector3) -> StringName:
	var t := tramo_en(Vector2(p.x, p.z))
	return t.suelo_en(Vector2(p.x, p.z) - t.desplazamiento()) if t else &"tierra"


## El tramo que contiene el punto: de los que lo tienen en su dibujo, el que más dentro lo tiene de lo que se pisa; si
## ninguno lo tiene, el dueño de la celda.
func tramo_en(p: Vector2) -> Tramo:
	var mejor: Tramo = null
	var varios: Array[Tramo] = []
	for t in tramos:
		if t.mapa().has_point(p - t.desplazamiento()):
			varios.append(t)
	if varios.size() <= 1:
		return varios[0] if not varios.is_empty() else dueno(p)
	var s_mejor := -INF
	for t in varios:
		var s := t.transitable(p - t.desplazamiento())
		if s > s_mejor:
			s_mejor = s
			mejor = t
	return mejor


## De quién es la celda de suelo en «p» (la construye uno solo): el primero que lo tiene en su dibujo; si ninguno, el
## primero cuyo margen de bosque lo tiene. Null fuera de todos. Un tramo puede ceder parte de su dibujo (Tramo.cede) a uno
## posterior de la lista.
func dueno(p: Vector2) -> Tramo:
	for i in tramos.size():
		if _mapas[i].has_point(p) and not tramos[i].cede(p - tramos[i].desplazamiento()):
			return tramos[i]
	for i in tramos.size():
		if _fondos[i].has_point(p):
			return tramos[i]
	return null


## Distancia con signo a lo transitable del mundo (x) y altura del suelo (y), compuestas; en z, la distancia del tramo
## «de» él solo (para no medirla dos veces). La altura es continua: la mayor de los tramos que pisan cerca y, lejos de
## todos, la del dueño de la celda.
func muestra(p: Vector2, de: Tramo = null) -> Vector3:
	var propia := FUERA
	var s := -INF
	var h := -INF
	for i in tramos.size():
		if not _medibles[i].has_point(p):
			continue
		var t := tramos[i]
		var q := p - t.desplazamiento()
		var st := t.transitable(q)
		if t == de:
			propia = st
		s = maxf(s, st)
		if st > INFLUENCIA:
			h = maxf(h, t.altura(q) + t.position.y)
	if h == -INF:
		var d := dueno(p)
		h = 0.0
		if d:
			h = d.altura_fondo(p - d.desplazamiento()) + d.position.y
	return Vector3(s if s > -INF else FUERA, h, propia)


func transitable(p: Vector2) -> float:
	return muestra(p).x


func altura(p: Vector2) -> float:
	return muestra(p).y


## Altura de lo que se pisa (la del tramo que contiene el punto si tiene algo encima del terreno, como un puente).
func altura_pisable(p: Vector2) -> float:
	var t := tramo_en(p)
	if t:
		var q := p - t.desplazamiento()
		var sobre := t.altura_pisable(q)
		if not is_equal_approx(sobre, t.altura(q)):
			return sobre + t.position.y
	return altura(p)


## Color del suelo (losas, barro) en «p»: el del dueño, igual para las dos mallas que comparten un vértice.
func color_suelo(p: Vector2) -> Vector2:
	var d := dueno(p)
	if d and d.mapa().has_point(p - d.desplazamiento()):
		return d.color_suelo(p - d.desplazamiento())
	return Vector2.ZERO


## El rectángulo que abarca los fondos de los vecinos de «t»: fuera de él, «t» está solo seguro. Los constructores lo
## piden una vez y lo consultan sin llamadas por cada vértice o pieza.
func vecindad(t: Tramo) -> Rect2:
	var r := Rect2()
	for i in tramos.size():
		if tramos[i] != t:
			r = _fondos[i] if not r.has_area() else r.merge(_fondos[i])
	return r

