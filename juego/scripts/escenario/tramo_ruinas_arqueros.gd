class_name TramoRuinasArqueros
extends Node3D
## Los arqueros del santuario de Elanda (tarea t2-arqueros; ver juego/tasks/t2-arqueros/SPEC.md). Lo crea TramoRuinas;
## sus coordenadas son las locales del tramo.
##   ⑧ Presagio: al cruzar la línea x = 46, desde la repisa (sin nadie a la vista) sale una flecha de guion que se clava en el poste.
##   ⑨ Dos esqueletos con espada (E1 y E2) esperan en la repisa, arriba de la rampa; E2 suelta una llamita de esperanza al caer.
##      S1, sin escudo, en el patio.
##   ⑪ Al cruzar z = 47,5: A1–A3 tensan a la vez y sueltan la primera salva (sin adelanto, en tiempo normal); el aviso
##      «rodar» se queda hasta la primera voltereta o 8 s.
##   ⑫ Salvas cada 3 s con el caballero en la escalinata y la galería, con la cámara obligada a abrirse mientras viva algún arquero;
##      al cruzar z = 34 baja G1 (con escudo) pegado al suelo.
##   ⑬ En la galería (y el balcón D3), A1–A3 se reagrupan en una línea; tiran por turnos (uno cada 2 s) y, si el
##      caballero se acerca, en salvas. Al acercarse a la línea se alza G3 (con escudo) detrás de él. G2 espera sin escudo.
## Muerte y descanso (muerte-souls): reiniciar_mundo() lo devuelve todo a su estado inicial (ver su comentario).

const ARQUERO := "res://escenas/arquero.tscn"
const ESQUELETO := "res://escenas/esqueleto.tscn"
const ESQUELETO_SIN_ESCUDO := "res://escenas/esqueleto_sin_escudo.tscn"
const FLECHA := preload("res://escenas/flecha.tscn")
const VEL_PRESAGIO := 13.0  ## m/s y gravedad de la flecha del presagio: las de un arquero
const GRAVEDAD_PRESAGIO := 4.0
const AVISO_SIN_FIN := 3600.0  ## s: el aviso de rodar se queda hasta que se quita
const ALTURA_BLANCO_POSTE := 1.0  ## m sobre el suelo a los que apunta la flecha del presagio
const MOTIVO_ZOOM := &"t2_arqueros"  ## motivo del bloqueo de zoom (CamaraIso.forzar_lejos)

@export var alcance_galeria := 26.0  ## m a los que A1–A3 empiezan a tirar
@export var vista := 10.0  ## m: S1, G1 y G2
@export var correa := 14.0  ## m desde el centro de su zona
@export var retardo_entrada := 1.0  ## s hasta el primer tiro al volver a entrar en la escalinata o al agruparse
@export var t_aviso_rodar := 8.0  ## s que se queda el aviso de rodar si no se rueda
@export var distancia_traspaso := 2.5  ## m del caballero a los que G1 deja su recorrido y pelea
@export var v_marcha := 2.4  ## m/s a los que los arqueros se reagrupan
@export var radio_acoso := 9.0  ## m de la línea de arqueros a los que pasan de turnos a salvas
@export var histeresis_acoso := 1.5  ## m más allá del radio para volver a turnos
@export var distancia_g3 := 9.0  ## m de la línea a los que se alza G3
@export var detras_g3 := 6.0  ## m detrás del caballero (hacia el norte) a los que se alza G3

var e1: Esqueleto
var e2: Esqueleto
var s1: Esqueleto
var a1: Arquero
var a2: Arquero
var a3: Arquero
var g1: Esqueleto
var g2: Esqueleto
var g3: Esqueleto
var director: DirectorDisparos
var presagio_disparado := false
var salva_disparada := false
var g1_activado := false
var zoom_activo := false
var aviso_visible := false
var agrupados := false  ## A1–A3 ya están en su línea
var g3_alzado := false  ## G3 ya salió (o murió): no vuelve a salir
var apagado := false

var _jugador: Jugador
var _camara: CamaraIso
var _interfaz: Interfaz
var _modo_dir := -1  ## modo del director ahora: -1 pausado, o un DirectorDisparos.Modo
var _aviso_ini_ms := 0
var _aviso_pendiente := false  ## murió sin haber rodado: el aviso vuelve a salir al entrar de nuevo en la escalinata
var _ruta := -1  ## punto de la ruta de G1 al que va (-1: no recorre nada)
var _marchando: Array[Arquero] = []  ## arqueros de camino a su sitio de la línea
var _agrupando := false  ## la marcha de A1–A3 a la línea está en curso
var _alzando := false  ## la emboscada (A1–A3 y G2) está saliendo del suelo
var _huesos_g3: Node3D

func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	e1 = TramoRuinasCombates.crear(self, ESQUELETO_SIN_ESCUDO, "E1", MapaRuinas.REPISA_E1, MapaRuinas.REPISA_MIRA,
			MapaRuinas.REPISA_E1, vista, correa) as Esqueleto
	e2 = TramoRuinasCombates.crear(self, ESQUELETO_SIN_ESCUDO, "E2", MapaRuinas.REPISA_E2, MapaRuinas.REPISA_MIRA,
			MapaRuinas.REPISA_E2, vista, correa) as Esqueleto
	e2.murio.connect(_al_morir.bind(e2, "LlamitaE2"))
	s1 = TramoRuinasCombates.crear(self, ESQUELETO_SIN_ESCUDO, "S1", MapaRuinas.PATIO_S1, MapaRuinas.PATIO_S1_MIRA,
			MapaRuinas.PATIO_S1, vista, correa) as Esqueleto
	director = DirectorDisparos.new()
	director.name = "Director"
	add_child(director)
	var nombres := ["A1", "A2", "A3"]
	var arqueros: Array[Arquero] = []
	for i in 3:
		var p := MapaRuinas.PUESTOS_ARQUEROS[i]
		var a := TramoRuinasCombates.crear(self, ARQUERO, nombres[i], p, p + Vector2(1, 0), p, vista, correa) as Arquero
		a.usar_mitad = false
		a.alcance = alcance_galeria
		director.registrar(a)
		arqueros.append(a)
	a1 = arqueros[0]
	a2 = arqueros[1]
	a3 = arqueros[2]
	a2.murio.connect(_al_morir.bind(a2, "LlamitaA2"))  # uno de los tres emboscados suelta esperanza
	g1 = TramoRuinasCombates.crear(self, ESQUELETO, "G1", MapaRuinas.ESCALINATA_G1,
			MapaRuinas.ESCALINATA_G1 + Vector2(0, 1), MapaRuinas.ESCALINATA_CENTRO, vista, correa) as Esqueleto
	g2 = TramoRuinasCombates.crear(self, ESQUELETO_SIN_ESCUDO, "G2", MapaRuinas.GALERIA_G2, MapaRuinas.GALERIA_G2_MIRA,
			MapaRuinas.GALERIA_G2, vista, correa) as Esqueleto
	var centro_g3 := Vector2(MapaRuinas.GALERIA_G3_X, 30.0)
	g3 = TramoRuinasCombates.crear(self, ESQUELETO, "G3", Vector2(MapaRuinas.GALERIA_G3_X, MapaRuinas.GALERIA_G3_Z_MIN),
			centro_g3 + Vector2(0, 1), centro_g3, 2.0 * vista, 2.0 * correa) as Esqueleto
	g3.dormir()  # bajo tierra hasta que el caballero se acerque a la línea
	for e: Enemigo in [a1, a2, a3, g2]:  # la emboscada: no se ve desde el patio; se alza al cruzar el umbral
		e.dormir()
	_buscar.call_deferred()  # el jugador, la cámara y la interfaz aún no están listos

func _buscar() -> void:
	if _jugador or apagado:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	for e: Enemigo in _todos():
		e.objetivo = _jugador

func _todos() -> Array[Enemigo]:
	return [e1, e2, s1, a1, a2, a3, g1, g2, g3]

func _arqueros() -> Array[Arquero]:
	return [a1, a2, a3]

## Apaga los arqueros (los guiones del recorrido y de los límites juegan el santuario sin enemigos).
func apagar() -> void:
	apagado = true
	director.pausar()
	for e: Enemigo in _todos():
		if is_instance_valid(e):
			e.queue_free()
	if is_instance_valid(_huesos_g3):
		_huesos_g3.queue_free()
	if zoom_activo and _camara:
		_camara.forzar_lejos(MOTIVO_ZOOM, false)
	zoom_activo = false
	_ocultar_aviso()

# --- Bucle --------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if apagado or not _jugador:
		return
	var vivo := _jugador.esta_vivo()
	var q := to_local(_jugador.global_position)
	var p := Vector2(q.x, q.z)
	var zona := MapaRuinas.zona_en(p)
	var forma: StringName = MapaRuinas.forma_en(p)[0] if zona == &"t2_escalinata" else &""
	if vivo and not EstadoJuego.presagio_t2_visto and _en_presagio(p):
		_disparar_presagio()
	if vivo and not salva_disparada and forma == &"escalinata" and _en_umbral(p):
		_disparar_umbral()
	if vivo and not g1_activado and forma == &"escalinata" and _en_banda(p, MapaRuinas.ESCALINATA_TRIGGER_Z):
		_disparar_g1()
	_mover_ruta()
	_mover_marcha(delta)
	_vigilar_g1(forma)
	_vigilar_g3(vivo, p, forma)
	_gobernar_director(vivo, p, forma)
	_vigilar_aviso(vivo, zona == &"t2_escalinata")
	_vigilar_zoom(vivo, forma)

## La banda de 1,5 m al este de la línea x = 46, de z = 12,5 a z = 16,5 (se cruza yendo al este).
func _en_presagio(p: Vector2) -> bool:
	return p.x >= MapaRuinas.PRESAGIO_TRIGGER_X and p.x <= MapaRuinas.PRESAGIO_TRIGGER_X + 1.5 \
			and p.y >= MapaRuinas.PRESAGIO_TRIGGER_Z.x and p.y <= MapaRuinas.PRESAGIO_TRIGGER_Z.y

## La banda de 1,5 m al norte de la línea z = «z», a lo ancho de la escalinata (se cruza yendo al norte).
func _en_banda(p: Vector2, z: float) -> bool:
	return p.x >= MapaRuinas.SALVA_TRIGGER_X.x and p.x <= MapaRuinas.SALVA_TRIGGER_X.y and p.y <= z and p.y >= z - 1.5

func _en_umbral(p: Vector2) -> bool:
	return _en_banda(p, MapaRuinas.SALVA_TRIGGER_Z)

# --- ⑧ Presagio ---------------------------------------------------------------------------------

func _disparar_presagio() -> void:
	EstadoJuego.presagio_t2_visto = true
	presagio_disparado = true
	var poste := MapaRuinas.POSTE
	_soltar_flecha_presagio(to_global(TramoRuinasCombates.en(poste) + Vector3.UP * ALTURA_BLANCO_POSTE))

## Una flecha inofensiva y permanente desde la repisa al blanco: nadie la dispara a la vista (el presagio es un aviso, no un arquero).
func _soltar_flecha_presagio(blanco: Vector3) -> void:
	var f := FLECHA.instantiate() as Flecha
	add_child(f)
	var inicio := to_global(TramoRuinasCombates.en(MapaRuinas.PRESAGIO_ORIGEN) + Vector3.UP * 1.0)
	var t := Vector2(blanco.x - inicio.x, blanco.z - inicio.z).length() / VEL_PRESAGIO
	var mira := blanco + Vector3.UP * (0.5 * GRAVEDAD_PRESAGIO * t * t)  # compensa la caída, como los arqueros
	f.lanzar(inicio, (mira - inicio).normalized() * VEL_PRESAGIO, GRAVEDAD_PRESAGIO, self, true, true)

## Al caer, suelta una llamita de esperanza donde murió (el memorial no reinicia a estos enemigos: no se repite).
func _al_morir(e: Enemigo, nombre: String) -> void:
	var q := to_local(e.global_position)
	if ReinicioMundo.toca_soltar_fija(get_tree(), StringName(nombre)):
		LlamaEsperanza.soltar(self, TramoRuinasCombates.en(Vector2(q.x, q.z)), 1).name = nombre

# --- ⑪ Umbral: aprender a rodar -----------------------------------------------------------------

func _disparar_umbral() -> void:
	EstadoJuego.salva_t2_vista = true
	salva_disparada = true
	if not EstadoJuego.rodar_visto:
		_mostrar_aviso()
	_alzar_emboscada()

## A1–A3 y G2 salen del suelo (si estaban enterrados) y, de pie, empieza la primera salva: sin adelanto, en tiempo normal.
func _alzar_emboscada() -> void:
	var dormidos: Array[Enemigo] = []
	for e: Enemigo in [a1, a2, a3, g2]:
		if e.esta_dormido():
			dormidos.append(e)
			e.alzarse()
	if not dormidos.is_empty():
		_alzando = true
		await dormidos.back().alzado  # todos tardan lo mismo y salen a la vez: el último en llamarse es el último en salir
		_alzando = false
	if apagado or not _jugador.esta_vivo() or _modo_dir >= 0:
		return
	director.activar(DirectorDisparos.Modo.SALVA, 0.0, true)
	_modo_dir = DirectorDisparos.Modo.SALVA

# --- Aviso de rodar -----------------------------------------------------------------------------

func _mostrar_aviso() -> void:
	if not _interfaz or aviso_visible:
		return
	aviso_visible = true
	_aviso_ini_ms = Time.get_ticks_msec()
	_interfaz.mostrar_aviso(tr(&"t2_rodar"), AVISO_SIN_FIN)

func _ocultar_aviso() -> void:
	if aviso_visible and _interfaz:
		_interfaz.ocultar_aviso()
	aviso_visible = false

## Se queda hasta la primera voltereta o t_aviso_rodar s; si el caballero muere sin haber rodado, vuelve a salir al
## entrar de nuevo en la escalinata.
func _vigilar_aviso(vivo: bool, en_zona: bool) -> void:
	if aviso_visible:
		if _jugador.estado == Jugador.Estado.RODAR:
			EstadoJuego.rodar_visto = true
		if EstadoJuego.rodar_visto or not vivo or Time.get_ticks_msec() - _aviso_ini_ms > t_aviso_rodar * 1000.0:
			if not vivo and not EstadoJuego.rodar_visto:
				_aviso_pendiente = true
			_ocultar_aviso()
	elif _aviso_pendiente and vivo and en_zona and not EstadoJuego.rodar_visto:
		_aviso_pendiente = false
		_mostrar_aviso()

# --- ⑫ ⑬ Salvas, turnos, línea de arqueros y zoom -----------------------------------------------

## Con el caballero en la escalinata, salvas. En la galería o el balcón D3, primero se reagrupan; luego, turnos, y salvas
## si se acerca a la línea. En cualquier otro sitio, nada.
func _gobernar_director(vivo: bool, p: Vector2, forma: StringName) -> void:
	var quiere := -1
	var en_galeria := forma == &"galeria" or forma == &"d3"
	if _alzando:
		return
	if vivo and en_galeria and not agrupados and not _agrupando:
		_agrupar()
	if vivo and director.vivos() > 0:
		if forma == &"escalinata" and salva_disparada:
			quiere = DirectorDisparos.Modo.SALVA
		elif en_galeria and agrupados:
			quiere = _modo_acoso(p)
	if quiere == _modo_dir:
		return
	_modo_dir = quiere
	if quiere < 0:
		director.pausar()
	else:
		director.activar(quiere as DirectorDisparos.Modo, retardo_entrada)

## Turnos mientras el caballero está lejos de la línea; salvas cuando se acerca (con histéresis: no parpadea en el borde).
func _modo_acoso(p: Vector2) -> int:
	var radio := radio_acoso + (histeresis_acoso if _modo_dir == DirectorDisparos.Modo.SALVA else 0.0)
	var d := p.distance_to(Vector2(MapaRuinas.GALERIA_LINEA[1]))
	return DirectorDisparos.Modo.SALVA if d < radio else DirectorDisparos.Modo.TURNOS

## Mientras quede algún arquero, la cámara se abre del todo en la escalinata (tras el umbral) y en la galería: así se ven
## los tiradores y lo que viene por detrás.
func _vigilar_zoom(vivo: bool, forma: StringName) -> void:
	var en_sitio := (forma == &"escalinata" and salva_disparada) or forma == &"galeria" or forma == &"d3"
	var quiere := vivo and en_sitio and _quedan_arqueros()
	if quiere != zoom_activo:
		zoom_activo = quiere
		if _camara:
			_camara.forzar_lejos(MOTIVO_ZOOM, quiere)


## ¿Queda algún arquero sin abatir? (en marcha, guionizado, también cuenta)
func _quedan_arqueros() -> bool:
	for a: Arquero in _arqueros():
		if is_instance_valid(a) and a.estado != Enemigo.Estado.MUERTO:
			return true
	return false


## G1 baja de su puesto por el centro de la escalinata, guionizado, hasta pelear de frente.
func _disparar_g1() -> void:
	if not g1.esta_vivo():
		return
	g1_activado = true
	g1.guionizar(false)
	_ruta = 1

## Va pegado al suelo (un guionizado no tiene gravedad: sin esto bajaría volando por la escalinata).
func _mover_ruta() -> void:
	if _ruta < 0:
		return
	if g1.estado != Enemigo.Estado.GUION:
		_ruta = -1
		return
	var meta := to_global(TramoRuinasCombates.en(MapaRuinas.ESCALINATA_RUTA_G1[_ruta]))
	var d := meta - g1.global_position
	d.y = 0.0
	var delta := get_physics_process_delta_time()
	if d.length() > 0.01:
		g1.mirada = atan2(d.x, d.z)
	if d.length() <= g1.vel_persecucion * delta:
		g1.global_position = Vector3(meta.x, meta.y, meta.z)
		g1.velocity = Vector3.ZERO
		_ruta += 1
		if _ruta >= MapaRuinas.ESCALINATA_RUTA_G1.size():
			_terminar_ruta()
		return
	g1.velocity = d.normalized() * g1.vel_persecucion
	g1.global_position.y = _altura_suelo(g1.global_position)
	if ((_jugador.global_position - g1.global_position) * Vector3(1, 0, 1)).length() < distancia_traspaso:
		_terminar_ruta()

## Y global del suelo bajo un punto global (según el mapa).
func _altura_suelo(global: Vector3) -> float:
	var q := to_local(global)
	return to_global(Vector3(0.0, MapaRuinas.altura(Vector2(q.x, q.z)), 0.0)).y

func _terminar_ruta() -> void:
	_ruta = -1
	g1.desguionizar()

## Con el caballero en la galería o el balcón, G1 no puede alcanzarle (el muro les separa): deja de perseguir y vuelve a
## su puesto en lugar de quedarse empujando el muro. Su correa vuelve en cuanto el caballero sale de ahí.
func _vigilar_g1(forma: StringName) -> void:
	var tapado := forma == &"galeria" or forma == &"d3"
	var correa_g1 := 0.0 if tapado else correa
	if not is_equal_approx(g1.correa, correa_g1):
		g1.correa = correa_g1

# --- ⑬ La línea de arqueros ---------------------------------------------------------------------

## A1–A3 echan a andar hacia su sitio de la línea (guionizados, de espaldas al caballero: sin tirar hasta llegar).
func _agrupar() -> void:
	_agrupando = true  # (sin nadie a quien mover, _mover_marcha lo da por agrupado en el acto)
	director.pausar()
	for i in 3:
		var a := _arqueros()[i]
		if a.estado == Enemigo.Estado.MUERTO:
			continue
		a.guionizar(false)  # conserva la máscara: al acabar, vuelve a pisar el suelo
		_marchando.append(a)

func _mover_marcha(delta: float) -> void:
	for a: Arquero in _marchando.duplicate():
		if not is_instance_valid(a) or a.estado == Enemigo.Estado.MUERTO:
			_marchando.erase(a)
			continue
		var meta := to_global(TramoRuinasCombates.en(MapaRuinas.GALERIA_LINEA[_arqueros().find(a)]))
		var d := meta - a.global_position
		d.y = 0.0
		if d.length() <= v_marcha * delta:
			a.global_position = Vector3(meta.x, a.global_position.y, meta.z)
			a.velocity = Vector3.ZERO
			a.mirada = atan2(0.0, -1.0)  # de cara al norte, por donde llega el caballero
			a.desguionizar()
			_marchando.erase(a)
			continue
		a.mirada = atan2(d.x, d.z)
		a.velocity = d.normalized() * v_marcha
	if _agrupando and _marchando.is_empty():
		_agrupando = false
		agrupados = true


## Cuando el caballero llega cerca de la línea, un esqueleto con escudo se alza a unos metros detrás de él: o le planta
## cara y se expone a las flechas, o va a por los arqueros mientras el otro se acerca.
func _vigilar_g3(vivo: bool, p: Vector2, forma: StringName) -> void:
	if g3_alzado or not vivo or not agrupados or (forma != &"galeria" and forma != &"d3"):
		return
	if p.distance_to(Vector2(MapaRuinas.GALERIA_LINEA[1])) > distancia_g3:
		return
	_alzar_g3(p)

func _alzar_g3(p: Vector2) -> void:
	g3_alzado = true
	var z := maxf(p.y - detras_g3, MapaRuinas.GALERIA_G3_Z_MIN)
	var sitio := Vector2(MapaRuinas.GALERIA_G3_X, z)
	g3.global_position = to_global(TramoRuinasCombates.en(sitio))
	g3.cambiar_puesto(g3.global_position)
	g3.mirada = atan2(p.x - sitio.x, p.y - sitio.y)
	g3.reset_physics_interpolation()
	_huesos_g3 = DecoradoTutorial.huesos(TramoRuinasCombates.TAM_HUESOS)
	_huesos_g3.name = "HuesosG3"
	_huesos_g3.position = TramoRuinasCombates.en(sitio)
	add_child(_huesos_g3)
	g3.alzarse()

## Contrato «reiniciables» (ReinicioMundo): el repecho, la escalinata y la galería vuelven a su estado inicial. Los de pie
## (E1, E2, S1, G1) vuelven a su puesto con la vida llena; la emboscada (A1–A3, G2) y G3 vuelven a dormir bajo tierra; los
## recorridos, la marcha a la línea, el director y los triggers, a cero (el umbral y la línea se repiten). Solo el presagio
## de la flecha (ya clavada en el poste) no se repite. Lo que esté en la zona de un memorial formado se queda como estaba.
func reiniciar_mundo() -> void:
	if apagado:
		return
	director.pausar()
	_modo_dir = -1
	_ruta = -1
	_marchando.clear()
	_agrupando = false
	agrupados = false
	g1_activado = false
	salva_disparada = false
	_alzando = false
	_aviso_pendiente = false
	_ocultar_aviso()
	for e: Enemigo in [e1, e2, s1, g1]:
		if e.estado == Enemigo.Estado.GUION:
			e.desguionizar()
		if not ReinicioMundo.zona_protegida(get_tree(), e.zona):
			e.revivir()
	for e: Enemigo in [a1, a2, a3, g2, g3]:
		if e.estado == Enemigo.Estado.GUION:
			e.desguionizar()
		if not ReinicioMundo.zona_protegida(get_tree(), e.zona):
			e.volver_a_dormir()
	g3_alzado = false
	if is_instance_valid(_huesos_g3):
		_huesos_g3.queue_free()
