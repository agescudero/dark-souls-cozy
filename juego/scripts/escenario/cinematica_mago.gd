class_name CinematicaMago
extends Node
## ④ El ritual interrumpido (tarea t3-ritual-fase1): el guion de la primera vez que el caballero cruza el umbral de la
## cámara de la llama, y la entrada corta de después de morir. Es un guion con esperas sobre tweens: se congela con la
## pausa y sigue la escala de tiempo. Todos los instantes son segundos desde que el caballero echa a andar; se ajustan desde
## el inspector. Lo lanza `CombateMagoNegro`, que le presta el jefe, los lacayos, los sellos y la interfaz.

signal terminada

@export_group("④ Tiempos (s)")
@export var t_encuadre := 1.2  ## lo que tarda la cámara en abrirse
@export var t_hilo_llama := 1.4  ## la llama de la pila se estira y entra en el farolillo
@export var d_hilo_llama := 1.0
@export var t_levanta_cabeza := 2.6  ## (sin clip: es la pausa)
@export var t_gira := 3.4  ## se da la vuelta hacia el caballero
@export var d_gira := 0.8
@export var t_eleva := 4.4  ## `elevarse` (1,25 s); los nueve giran la cabeza a la vez
@export var t_manotazo := 5.7  ## `lanzar` sin bola; se llena la barra y arde el sello
@export var t_control := 6.6  ## fuera barras, vuelve el control
@export var t_vuelta_camara := 1.0
@export_group("④ Encuadre")
@export var zoom := 1.3
@export var ojos_molesto := 3.0  ## × el brillo normal al encarar al caballero
@export_group("Entrada corta")
@export var t_entrada_corta := 1.0  ## s: se gira, la barra se llena, arde el sello y empieza la fase 1

var _c: CombateMagoNegro


func _init(combate: CombateMagoNegro = null) -> void:
	_c = combate


func _esperar(s: float) -> Signal:
	var t := create_tween()
	t.tween_interval(maxf(s, 0.001))
	return t.finished


func _hasta(t: float, meta: float) -> float:
	await _esperar(meta - t)
	return maxf(meta, t)


## La primera vez: la cinemática entera de ④. Termina devolviendo el control, con el combate listo para empezar.
func reproducir() -> void:
	EstadoJuego.cinematica_mago_vista = true
	var j := _c.jugador
	var cam := _c.camara
	_c.interfaz.menu_bloqueado = true
	j.fijado = null
	j.tomar_control()
	j.invulnerable_guion = true
	j.guion.caminar_a(_c.to_global(_c.punto(MapaCamara.PARADA_CINEMATICA)))
	_c.interfaz.cine().barras(true)
	cam.enfocar(_c.to_global(_c.punto(MapaCamara.ENCUADRE_CINEMATICA)), t_encuadre)
	cam.ajustar_zoom(zoom, t_encuadre)
	var t := 0.0
	t = await _hasta(t, t_hilo_llama)
	_c.llama_al_farolillo(d_hilo_llama)
	t = await _hasta(t, t_levanta_cabeza)
	# El mago levanta la cabeza: no hay clip, es la pausa. Un segundo de silencio.
	t = await _hasta(t, t_gira)
	_c.girar_mago_hacia_caballero(d_gira)
	t = await _hasta(t, t_gira + d_gira)
	_c.mago.brillar(ojos_molesto, 0.3)  # molesto
	t = await _hasta(t, t_eleva)
	_c.mago.despegar()
	_c.lacayos.girar_cabezas()
	t = await _hasta(t, t_manotazo)
	_c.mago.manotazo()
	_c.mostrar_barra()
	_c.sello_entrada.encender(0.8)
	t = await _hasta(t, t_control)
	_c.interfaz.cine().barras(false)
	cam.volver_al_jugador(t_vuelta_camara)
	cam.ajustar_zoom(1.0, t_vuelta_camara)
	j.invulnerable_guion = false
	_c.interfaz.menu_bloqueado = false
	j.devolver_control()
	terminada.emit()


## Tras morir: sin barras ni quitar el control. El mago se gira, la barra se llena, arde el sello y empieza la fase 1. El
## caballero es invulnerable ese segundo.
func entrada_corta() -> void:
	var j := _c.jugador
	j.invulnerable_guion = true
	_c.girar_mago_hacia_caballero(minf(d_gira, t_entrada_corta * 0.6))
	_c.mostrar_barra()
	_c.sello_entrada.encender(0.5)
	await _esperar(t_entrada_corta)
	j.invulnerable_guion = false
	terminada.emit()
