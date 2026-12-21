class_name DerrotaMago
extends Node
## El final del combate de la cámara de la llama (tutorial 03, ⑨ y ⑩; tareas t3-derrota-sombrero y t3-cristal-pila; SPEC en juego/tasks/).
## Hijo de `CombateMagoNegro`, que le pasa el control con el último golpe (`empezar`). El clip de derrota, los rayos y la caída
## del sombrero los anima `MagoNegro.derrotar()`; esto añade lo que el jugador nota alrededor:
##   golpe final   cámara lenta, la cámara se centra en el mago con el zoom más cercano (decisión de Álvaro) y se anota
##                 `mago_negro_vencido`;
##   fotograma 54  el farolillo se rompe: dos llamitas al caballero y la tercera vuelve a la pila, de donde resurge el cristal drazgo
##                 (`CristalPila`, tutorial 04 ①);
##   fotograma 84  el sombrero queda con aviso y brillo; la cámara vuelve al caballero en zoom normal y los braseros a naranja;
##   inspeccionar  `InspeccionSombrero`; al cerrar su panel sale `t4_atuendo` (los sellos ya no se apagan aquí);
##   el cristal    al romperlo con la bola del bastón, su onda apaga los sellos (salida primero): `CristalPila`.
## Los bloqueos suaves de z = 10,9 y z = 25,7 los lleva `BloqueosCamara`.
## `al_recargar()` monta la sala según los indicadores de `EstadoJuego` cuando se carga la escena con el jefe ya vencido (§5.7).

signal sellos_apagados  ## el sello de salida ya está apagado (rompió el cristal): la salida está abierta

const ESCENA_SOMBRERO := "res://arte/mago_negro/sombrero_caido_v1.glb"
const ALTURA_INICIAL := 0.28  ## m: la llamita nace a 0,35 × su altura sobre su nodo (`LlamaEsperanza._ready`)

@export_group("Cámara")
@export var escala_lenta := 0.3  ## escala de tiempo del último golpe
@export var t_lenta := 0.6  ## s reales que dura
@export var t_enfoque := 0.5  ## s que tarda la cámara en centrarse en el mago
@export var t_vuelta := 1.5  ## s que tarda en volver al caballero
@export var altura_foco := 0.7  ## m sobre los pies del mago a los que apunta la cámara (su cuerpo, no el suelo)
@export var escala_encoge := 0.3  ## escala de tiempo mientras el sombrero se lo traga (fotogramas 40–54)
@export var t_pausa_sombrero := 1.0  ## s que la cámara mira el sombrero antes de volver al caballero
@export_group("Farolillo")
@export var t_llamitas := 1.8  ## s que tardan las llamitas en llegar al caballero
@export var arcos_llamitas: Array[float] = [1.2, 2.0]  ## m de arco de cada una
@export var desfase_llamitas := 0.15  ## s entre una y otra
@export var t_pila := 1.8  ## s que tarda la tercera en volver a la pila
@export var t_braseros := 1.0  ## s que tardan los braseros en volver a naranja

var combate: CombateMagoNegro
var inspeccion := InspeccionSombrero.new()
var cristal_pila := CristalPila.new()  ## el cristal de la pila: surge, se examina, estalla y apaga los sellos
var bloqueos_camara := BloqueosCamara.new()  ## los dos bloqueos suaves de la salida y la entrada
var llamitas: Array[LlamaEsperanza] = []  ## las dos que vuelan al caballero (las cuenta el piloto)
var sombrero_listo := false  ## ya se puede inspeccionar


func _ready() -> void:
	inspeccion.name = "Inspeccion"
	add_child(inspeccion)
	inspeccion.panel_cerrado.connect(_al_cerrar_panel)
	cristal_pila.name = "CristalPila"
	cristal_pila.combate = combate
	add_child(cristal_pila)
	cristal_pila.sellos_apagados.connect(func() -> void: sellos_apagados.emit())
	bloqueos_camara.name = "Bloqueos"
	bloqueos_camara.derrota = self
	add_child(bloqueos_camara)
	combate.llama_llego.connect(func() -> void: cristal_pila.surgir(true))


# --- La caída ----------------------------------------------------------------------------------------------

## El último golpe: cámara lenta, cámara sobre el mago y todo enganchado a los fotogramas de su clip.
func empezar(_punto_caida: Vector3) -> void:  # la cámara ya no va al punto de caída: sigue al mago
	EstadoJuego.mago_negro_vencido = true
	sombrero_listo = false
	var mago := combate.mago
	Efectos.camara_lenta(get_tree(), escala_lenta, t_lenta)
	var cam := combate.camara
	if cam:
		cam.forzar_lejos(CombateMagoNegro.ZONA, false)
		cam.terminar_duelo()
		cam.forzar_nivel(CamaraIso.Zoom.CERCA)
		cam.enfocar_nodo(mago, t_enfoque, Vector3.UP * altura_foco)  # lo sigue mientras vuela, se desliza y se encoge
	mago.encogimiento_empieza.connect(_al_encogerse, CONNECT_ONE_SHOT)
	mago.explosion_final.connect(_romper_farolillo, CONNECT_ONE_SHOT)
	mago.sombrero_caido.connect(_al_caer_el_sombrero, CONNECT_ONE_SHOT)


## Fotograma 40: el sombrero se lo traga (hasta el 54). Cámara lenta para que se vea: 14 fotogramas = 0,58 s de juego.
func _al_encogerse() -> void:
	var segundos_reales := (54.0 - MagoNegro.F_ENCOGE) / MagoNegro.FPS / escala_encoge
	Efectos.camara_lenta(get_tree(), escala_encoge, segundos_reales)


## Fotograma 54: el farolillo se rompe. Dos llamitas vuelan al caballero y la tercera vuelve a la pila (y de ella resurge el cristal).
func _romper_farolillo() -> void:
	var pos := combate.farolillo_global()
	combate.ocultar_farolillo()
	var padre := combate.get_parent()
	Efectos.onda(padre, pos, 1.2)
	Efectos.chispas(padre, pos)
	Sonidos.reproducir(&"fuego_explota", pos, -4.0)
	combate.llama_a_la_pila(t_pila, pos)
	for i in arcos_llamitas.size():
		var l := LlamaEsperanza.soltar(combate, combate.to_local(pos) - Vector3.UP * ALTURA_INICIAL, 1)
		llamitas.append(l)
		l.volar_a(combate.jugador, t_llamitas, arcos_llamitas[i])
		await esperar(desfase_llamitas)


## La vista arcana de la cámara (`ArcanoCamara`, hija del tramo): se pregunta al padre sin tiparlo (el ciclo entre scripts deja fugas).
func _encender_vista_arcana() -> void:
	var arcano: Variant = combate.get_parent().get(&"arcano")
	if arcano:
		(arcano as ArcanoCamara).activar()


## Fotograma 84: el sombrero se puede inspeccionar; la cámara vuelve al caballero y los braseros, a naranja.
func _al_caer_el_sombrero() -> void:
	_encender_vista_arcana()  # empieza el zumbido de la vista arcana (tarea vista-arcana)
	var sombrero := combate.mago.sombrero()
	if sombrero:
		inspeccion.preparar(sombrero)
	sombrero_listo = true
	combate.vuelo.braseros.bajar(t_braseros, MapaCamaraAtmosfera.ENERGIA_BAJA)  # t3-atmosfera: naranja débil, no del todo vivo
	if combate.jugador:
		combate.jugador.invulnerable_guion = false
	await esperar(t_pausa_sombrero)  # la cámara se queda mirando el sombrero un momento
	if combate.estado == CombateMagoNegro.Estado.DERROTA:  # si el caballero ha muerto, la sala ya se ha reiniciado
		_camara_al_caballero()


func _camara_al_caballero() -> void:
	var cam := combate.camara
	if not cam:
		return
	cam.soltar_nivel()
	cam.nivel = CamaraIso.Zoom.NORMAL
	cam.volver_al_jugador(t_vuelta)


# --- Salida ------------------------------------------------------------------------------------------------

## Cerrado el panel de la túnica: sale `t4_atuendo` y empieza la cuenta de la pista. Los sellos siguen ardiendo: se apagan con el cristal.
func _al_cerrar_panel() -> void:
	cristal_pila.al_cerrar_panel()


## Si el caballero muere después de vencer (sin inspeccionar), vuelve desde el memorial de K y la entrada tiene que estar abierta
## (el sello de entrada ardía mientras duraba el duelo): si no, no podría volver al sombrero.
func al_morir_caballero() -> void:
	if EstadoJuego.mago_negro_vencido and combate.estado == CombateMagoNegro.Estado.DERROTA:
		combate.sello_entrada.apagar(0.3)


# --- Recarga (§5.7) ------------------------------------------------------------------------------------------

## Monta la sala con el jefe vencido: sombrero en (20, 19,7) y lo que toque según `sombrero_inspeccionado` y `cristal_pila_roto`.
## La entrada queda abierta (es por donde se llega desde el memorial de K); el bloqueo suave de z = 25,7 impide volver a salir por ella.
func al_recargar() -> void:
	cristal_pila.al_recargar()
	var ps := load(ESCENA_SOMBRERO) as PackedScene
	var sombrero: Node3D = null
	if ps:
		sombrero = ps.instantiate() as Node3D
		sombrero.name = "SombreroCaido"
		combate.add_child(sombrero)
		sombrero.position = combate.punto(MapaCamara.SOMBRERO_RECARGA)
	sombrero_listo = sombrero != null
	if EstadoJuego.cristal_pila_roto:
		combate.sello_salida.apagar(0.0)
	if EstadoJuego.sombrero_inspeccionado:
		if combate.jugador:
			combate.jugador.equipo.obtener(Equipo.TUNICA)
			combate.jugador.equipo.obtener(Equipo.BASTON)
		return
	if sombrero:
		inspeccion.preparar(sombrero)


## Espera ligada a este nodo (se congela con la pausa y desaparece con él al reiniciar).
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(segundos, 0.0))
	return t.finished
