class_name SecuenciaFoso
extends Node3D
## La sala del foso (⑯–⑲ del tutorial 02; tarea t2-sala-foso, juego/tasks/t2-sala-foso/SPEC.md). Lo crea TramoRuinas, en
## su origen: aquí todo va en coordenadas locales del tramo.
##   ⑯ Al cruzar la línea x = 105,5 por primera vez: el caballero anda solo hasta pararse, barras de cine y la cámara
##      enmarca el foso.
##   ⑰ K para una bola, devuelve la de M3 con una defensa perfecta (destello en el canto de su escudo al alzarlo) y cae
##      ante el conjuro a la vez de los otros tres. Lección sin texto: de una en una se devuelven.
##   ⑱ El combate con M1, M2 y M4 es de TramoRuinasMagos (hijo «combate»).
##   ⑲ Cae el último: silencio, una llamita cruza el foso hasta el caballero y se abre la puerta. Sobre K, su memorial.
##
## La escena es un guion con esperas sobre tweens de este nodo: se congelan con la pausa y siguen la escala de tiempo.
## Todos los instantes son segundos desde que la cámara llega, y se ajustan desde el inspector.

signal cinematica_terminada
signal magos_derrotados  ## acaba de caer el último (gancho de t2-atmosfera: apagar las explosiones lejanas)
signal cierre_terminado  ## la llamita ya ha salido y la puerta se está abriendo
signal memorial_listo  ## el memorial ya está sobre K

const ID_MEMORIAL := &"foso"
const BURDEOS := Color("7a2e2e")
const ALIADO := "res://escenas/aliado.tscn"
const MAGO := "res://escenas/esqueleto_mago.tscn"
const M1 := 0
const M2 := 1
const M3 := 2
const M4 := 3

@export_group("Magos")
@export var dano_bola := 1
@export var vel_bola := 9.0  ## m/s

@export_group("⑯ Encuadre")
@export var t_encuadre := 1.2
@export var zoom_cinematica := 1.38  ## × el encuadre de lejos, que en esta sala es obligado
@export var t_vuelta_camara := 1.0

@export_group("⑰ Tiempos (s desde que la cámara llega)")
@export var t_m2_conjura := 0.0
@export var t_m2_suelta := 0.8
@export var t_bloqueo := 1.8
@export var t_m3_conjura := 2.8  ## y K baja el escudo del todo
@export var t_m3_suelta := 3.2
@export var t_alza := 4.0  ## K empieza a alzar el escudo, con el destello en el canto
@export var t_devuelve := 4.2
@export var t_m3_cae := 5.4
@export var t_triple_conjura := 6.6
@export var t_triple_suelta := 7.0
@export var retardo_m4 := 0.1
@export var t_para := 8.0
@export var t_herido := 8.2
@export var t_derribo := 8.3
@export var t_se_giran := 10.2
@export var t_control := 11.2
@export var camara_lenta_devolucion := Vector2(0.3, 0.5)  ## escala de tiempo y s reales
@export var color_destello := Color(1.0, 0.95, 0.75)
@export var t_destello := 0.35

@export_group("⑲ Cierre")
@export var t_silencio := 2.5
@export var t_llamita := 2.5
@export var arco_llamita := 1.5

var puerta: PuertaDrazga  ## la pone TramoRuinas
var encuadre: EncuadreZona  ## el de la sala (lo pone TramoRuinas)
var k: Aliado
var magos: Array[EsqueletoMago] = []  ## M1…M4; null el que ya no está
var combate: TramoRuinasMagos
var memorial: Memorial
var en_cinematica := false
var apagado := false
var llamita: LlamaEsperanza
var sombra: SombraFoso  ## la oscuridad sobre la sala hasta que empieza la escena

var _jugador: Jugador
var _interfaz: Interfaz
var _camara: CamaraIso
var _sitio_ultimo := Vector3.ZERO


func _ready() -> void:
	add_to_group(ReinicioMundo.GRUPO)
	if not EstadoJuego.cinematica_foso_vista:
		sombra = SombraFoso.new()
		add_child(sombra)
	k = (load(ALIADO) as PackedScene).instantiate() as Aliado
	k.name = "K"
	k.color_capa = BURDEOS
	k.position = _en(MapaRuinas.FOSO_K)
	k.rotation.y = PI  # mirando al norte, al otro lado del foso
	add_child(k)
	k.tendido.connect(_montar_memorial)
	for i in MapaRuinas.FOSO_MAGOS.size():
		var p := MapaRuinas.FOSO_MAGOS[i]
		var m := TramoRuinasCombates.crear(self, MAGO, "M%d" % (i + 1), p, MapaRuinas.FOSO_K, p, 0.0, 0.0) as EsqueletoMago
		m.dano_bola = dano_bola
		m.vel_bola = vel_bola
		m.guionizar(false)  # actores hasta que acabe la cinemática
		m.add_child(LuzConjuro.new())
		magos.append(m)
	combate = TramoRuinasMagos.new()
	combate.name = "Combate"
	add_child(combate)
	combate.director.grupo_derrotado.connect(_cierre)
	_buscar.call_deferred()


func _buscar() -> void:
	if _jugador or apagado:
		return
	_jugador = get_tree().get_first_node_in_group(&"jugador") as Jugador
	_interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	_camara = get_tree().get_first_node_in_group(&"camara") as CamaraIso
	for m in magos:
		if m:
			m.objetivo = _jugador
			m.murio.connect(func() -> void: _sitio_ultimo = m.position)
	if EstadoJuego.cinematica_foso_vista:
		_ya_vista()


## Sin sala: ni actores, ni cinemática, ni combate, y la puerta abierta. Para los guiones que la cruzan probando otra cosa.
func apagar() -> void:
	apagado = true
	_quitar_sombra(0.01)
	combate.apagar()
	for m in magos:
		if is_instance_valid(m):
			m.queue_free()
	magos.clear()
	if is_instance_valid(k):
		k.queue_free()
	k = null
	if puerta:
		puerta.abrir_ya()


func _physics_process(_delta: float) -> void:
	if apagado or not _jugador or en_cinematica or EstadoJuego.cinematica_foso_vista:
		return
	if not _jugador.esta_vivo() or not _jugador.con_control():
		return
	var local := to_local(_jugador.global_position)
	if local.x >= MapaRuinas.FOSO_TRIGGER_X and local.z >= MapaRuinas.FOSO_TRIGGER_Z.x \
			and local.z <= MapaRuinas.FOSO_TRIGGER_Z.y and absf(local.y - _en(MapaRuinas.FOSO_PARADA).y) < 1.5:
		_cinematica()


## La escena ya se vio (se volvió a cargar el nivel sin reiniciar la partida): K yace, M3 no está y los demás esperan.
func _ya_vista() -> void:
	_quitar_sombra(0.01)
	k.yacer()
	magos[M3].queue_free()
	magos[M3] = null
	_empezar_combate(false)


func _empezar_combate(recien: bool) -> void:
	var vivos: Array[EsqueletoMago] = []
	for i: int in [M1, M2, M4]:
		magos[i].desguionizar()
		vivos.append(magos[i])
	combate.preparar(vivos, _jugador, _interfaz, encuadre, recien)


# --- ⑯ ⑰ La cinemática -----------------------------------------------------------------------------

func _cinematica() -> void:
	EstadoJuego.cinematica_foso_vista = true
	en_cinematica = true
	_interfaz.menu_bloqueado = true
	_jugador.fijado = null
	_jugador.tomar_control()
	_jugador.invulnerable_guion = true
	_jugador.guion.caminar_a(to_global(_en(MapaRuinas.FOSO_PARADA)))
	_interfaz.cine().barras(true)
	_camara.enfocar(to_global(_en(MapaRuinas.FOSO_ENCUADRE.get_center())), t_encuadre)
	_camara.ajustar_zoom(zoom_cinematica, t_encuadre)
	_quitar_sombra(t_encuadre)
	await _esperar(t_encuadre)
	await _guion()
	_jugador.invulnerable_guion = false
	_interfaz.menu_bloqueado = false
	en_cinematica = false
	_jugador.devolver_control()
	_empezar_combate(true)
	cinematica_terminada.emit()


func _guion() -> void:
	var t := 0.0
	# Una sola bola: K la para.
	t = await _hasta(t, t_m2_conjura)
	magos[M2].guion_conjurar(t_m2_suelta - t_m2_conjura)
	t = await _hasta(t, t_m2_suelta)
	var bola := _bola(magos[M2], _punto_escudo(), t_bloqueo - t_m2_suelta)
	t = await _hasta(t, t_bloqueo)
	bola.estallar_guion()
	k.bloquear(magos[M2].global_position)
	# Baja el escudo del todo y lo alza en el último instante: defensa perfecta.
	t = await _hasta(t, t_m3_conjura)
	magos[M3].guion_conjurar(t_m3_suelta - t_m3_conjura)
	k.bajar_escudo()
	t = await _hasta(t, t_m3_suelta)
	bola = _bola(magos[M3], _punto_escudo(), t_devuelve - t_m3_suelta)
	t = await _hasta(t, t_alza)
	k.alzar_escudo(color_destello, t_destello)
	t = await _hasta(t, t_devuelve)
	k.devolver(magos[M3].global_position)
	Efectos.camara_lenta(get_tree(), camara_lenta_devolucion.x, camara_lenta_devolucion.y)
	bola.lanzar_guion(bola.global_position, magos[M3].punto_fijado(), t_m3_cae - t_devuelve, true)
	t = await _hasta(t, t_m3_cae)
	bola.estallar_guion()
	_derribar_m3()
	# Tres a la vez: la primera la para, la segunda le estalla a los pies y la tercera le derriba.
	t = await _hasta(t, t_triple_conjura)
	for i: int in [M1, M2]:
		magos[i].guion_conjurar(t_triple_suelta - t_triple_conjura)
	magos[M4].guion_conjurar(t_triple_suelta + retardo_m4 - t_triple_conjura)
	Sonidos.reproducir(&"aviso_ataque", magos[M2].global_position)
	t = await _hasta(t, t_triple_suelta)
	var primera := _bola(magos[M2], _punto_escudo(), t_para - t_triple_suelta)
	var segunda := _bola(magos[M1], k.global_position + Vector3(-0.55, 0.1, 0.1), t_herido - t_triple_suelta)
	t = await _hasta(t, t_triple_suelta + retardo_m4)
	var tercera := _bola(magos[M4], k.global_position + Vector3.UP * 0.5, t_derribo - t)
	t = await _hasta(t, t_para)
	primera.estallar_guion()
	k.bloquear(magos[M2].global_position)
	t = await _hasta(t, t_herido)
	segunda.estallar_guion()
	k.herir()
	t = await _hasta(t, t_derribo)
	tercera.estallar_guion()
	k.derribar()
	# Los tres se vuelven hacia el jugador, y la cámara con ellos.
	t = await _hasta(t, t_se_giran)
	for i: int in [M1, M2, M4]:
		magos[i].orientar(_jugador.global_position - magos[i].global_position)
	_camara.volver_al_jugador(t_vuelta_camara)
	_camara.ajustar_zoom(1.0, t_vuelta_camara)
	_interfaz.cine().barras(false)
	await _hasta(t, t_control)


## M3 se desmorona y sus huesos se van al foso (muerto, le siguen afectando el empuje y la gravedad).
func _derribar_m3() -> void:
	var m := magos[M3]
	m.morir_ya()
	var caida := m.create_tween()
	caida.tween_interval(0.5)
	caida.tween_callback(func() -> void: m.empujar(Vector3.BACK, 1.7, 0.8))


func _bola(mago: EsqueletoMago, hasta: Vector3, segundos: float) -> BolaFuego:
	var b := BolaFuego.new()
	add_child(b)
	b.lanzar_guion(mago.punto_conjuro(), hasta, segundos)
	return b


## Dónde recibe K las bolas: delante de su escudo.
func _punto_escudo() -> Vector3:
	return k.global_position + Vector3(0, 0.45, -0.38)


## Espera desde el instante «t» del guion hasta «meta» y devuelve «meta».
func _hasta(t: float, meta: float) -> float:
	await _esperar(meta - t)
	return maxf(meta, t)


func _esperar(s: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(s, 0.001))
	return t.finished


func _exit_tree() -> void:
	if en_cinematica and Recursos.escala_tiempo != 1.0:
		Efectos.poner_escala(1.0)  # que la cámara lenta no pase a la escena siguiente


# --- ⑲ El cierre ------------------------------------------------------------------------------------

func _cierre() -> void:
	if apagado:
		return
	magos_derrotados.emit()
	# Si ha caído el último a la vez que el caballero moría o se caía, se espera a que vuelva.
	while not (_jugador.esta_vivo() and _jugador.con_control()):
		await get_tree().physics_frame
	await _esperar(t_silencio)
	# La llamita y la puerta son de la primera vez: si los magos revivieron (el caballero murió sin formar el memorial de
	# K) y vuelven a caer, ya no se repiten.
	if ReinicioMundo.toca_soltar_fija(get_tree(), &"LlamitaFoso"):
		llamita = LlamaEsperanza.soltar(self, _sitio_ultimo)
		llamita.volar_a(_jugador, t_llamita, arco_llamita)
		if puerta:
			puerta.abrir()
	cierre_terminado.emit()


## Contrato «reiniciables» (ReinicioMundo): con la escena ya vista y sin el memorial de K formado, los magos que quedan
## vuelven a su puesto con la vida llena (vivos o muertos); el combate sigue con ellos.
func reiniciar_mundo() -> void:
	if apagado or not EstadoJuego.cinematica_foso_vista or ReinicioMundo.zona_protegida(get_tree(), &"t2_foso"):
		return
	for m in magos:
		if is_instance_valid(m):
			m.revivir()


## K acaba de quedar tendido y sólido: encima, su memorial (cinta burdeos). Su aviso no sale hasta que no quedan magos en
## pie (ReglasMemorial). Si ya estaba formado, le entierra al instante.
func _montar_memorial() -> void:
	if memorial or not is_instance_valid(k.cuerpo_solido):
		return
	var marco := k.cuerpo_solido.get_parent() as Node3D
	var forma := k.cuerpo_solido.get_child(0) as CollisionShape3D
	var tam := (forma.shape as BoxShape3D).size
	memorial = Memorial.new()
	memorial.name = "MemorialK"
	memorial.id = ID_MEMORIAL
	memorial.color_cinta = BURDEOS
	memorial.cuerpos = [k, marco]
	var t := Memorial.transform_sobre(marco, AABB(k.cuerpo_solido.position - tam * 0.5, tam),
			to_global(_en(MapaRuinas.FOSO_PARADA)))
	memorial.transform = global_transform.affine_inverse() * t
	add_child(memorial)
	memorial_listo.emit()


func _en(p: Vector2) -> Vector3:
	return TramoRuinasCombates.en(p)


func _quitar_sombra(duracion: float) -> void:
	if is_instance_valid(sombra):
		sombra.levantar(duracion)
