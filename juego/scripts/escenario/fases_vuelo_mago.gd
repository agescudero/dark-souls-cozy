class_name FasesVueloMago
extends Node
## Los cambios de fase y las fases de vuelo del mago negro en la cámara de la llama (tarea t3-fases-vuelo, ⑥–⑧). Hijo de
## `CombateMagoNegro`, que le pasa la orden (`cambiar(fase)`) y lee de él el hueco de tiro. Todo el ciclo vive en una
## corrutina con «token»: cualquier cancelación (`parar()`, otro cambio de fase, morir el caballero) sube el token y lo viejo
## se calla solo, como en `MuestraMagoNegro`.
##   cambiar(2|3|4)  2,5 s con el jefe invulnerable y sin fuego: vuela al centro, `conjuro_grande` y, al soltarlo:
##                   → 2: los esqueletos en pie se desmoronan y él se eleva a 2,2 m; → 3: braseros violeta y temblor;
##                   → 4: los nueve se alzan en el corro (desde que empieza el conjuro).
##   fase 2          P1 → P2 → P3 → P4 en orden (la primera, la más alejada del caballero), una bola por esquina.
##   fases 3 y 4     esquina al azar sin repetir (con diagonales), ráfaga de tres. En la 4, arqueros y magos tiran solo en el
##                   hueco (`hueco_de_tiro`): desde que se resuelve la última bola hasta que el jefe echa a volar.
## La esquina que tenga al caballero a menos de `salto_esquina` m se salta; el brasero de destino llamea antes de llegar.

signal cambio_empezado(fase: int)
signal cambio_terminado(fase: int)
signal esquina_elegida(i: int)  ## el jefe echa a volar hacia la esquina «i»
signal bola_soltada  ## empieza el disparo de una esquina (una bola en la 2, una ráfaga en la 3 y la 4)

@export_group("Cambio de fase")
@export var t_cambio := 2.5  ## s en total, con el jefe invulnerable y sin fuego
@export var t_al_centro := 0.8  ## s que tarda en volar sobre la pila
@export var t_soltar := 1.5  ## s tras empezar el conjuro hasta que lo suelta (aquí pasa lo de cada cambio)
@export var t_temblor := 0.12  ## intensidad de la sacudida de cámara del cambio a la fase 3
@export var t_violeta := 0.8  ## s que tardan los braseros en pasar a violeta
@export_group("Fase 2")
@export var vuelo_f2 := 1.7
@export var apunta := 0.5  ## s desde que empieza el disparo hasta que sale la bola (lo marca el clip `lanzar`)
@export var quieto_f2 := 1.4
@export_group("Fase 3")
@export var vuelo_lado_f3 := 1.1
@export var vuelo_diagonal_f3 := 1.5
@export var quieto_f3 := 1.0
@export_group("Fase 4")
@export var vuelo_lado_f4 := 1.3
@export var vuelo_diagonal_f4 := 1.7
@export var quieto_f4 := 2.0  ## s de hueco de tiro tras resolverse la ráfaga
@export_group("Común")
@export var salto_esquina := 4.0  ## m: si el caballero está más cerca de la esquina que toca, se la salta
@export var anticipo_aviso := 0.5  ## s antes de llegar a los que llamea el brasero de destino
@export var espera_fuego_max := 3.0  ## s que espera la ráfaga de la fase 4 a que nadie más esté tirando
@export var espera_resolver_max := 6.0  ## s que se espera a que se resuelvan sus bolas antes de abrir el hueco
@export var vel_bola_f12 := 9.0
@export var vel_bola_f34 := 10.5

var fase := 0  ## fase de vuelo en curso (2–4); 0 = ninguna (fase 1, cambio de fase o parado)
var hueco_de_tiro := false  ## fase 4: arqueros y magos pueden tirar
var esquina := -1  ## la esquina a la que vuela o en la que está
var historial: Array[int] = []  ## las esquinas visitadas desde la fase 2 (lo lee el piloto)
var disparos := 0  ## bolas (fase 2) o ráfagas (3 y 4) lanzadas desde que empezó el combate
var cambios := 0  ## cambios de fase terminados

var combate: CombateMagoNegro
var mago: MagoNegro
var lacayos: LacayosMago
var jugador: Jugador
var braseros := BraserosCamara.new()
var plan: PlanEsquinas

var _token := 0
var azar := RandomNumberGenerator.new()  ## público: los guiones le ponen semilla


func construir(c: CombateMagoNegro) -> void:
	combate = c
	mago = c.mago
	lacayos = c.lacayos
	jugador = c.jugador
	braseros.construir(c.get_parent())
	var puntos: Array[Vector2] = []
	for p in MapaCamara.BRASEROS:
		puntos.append(p)
	plan = PlanEsquinas.new(puntos, salto_esquina)
	azar.randomize()


## Cancela cualquier cambio o ciclo en curso y deja todo como al empezar (caballero muerto, derrota, reinicio).
func parar() -> void:
	_token += 1
	fase = 0
	hueco_de_tiro = false
	esquina = -1
	plan.ultima = -1
	historial.clear()
	mago.vel_bola = vel_bola_f12
	braseros.reiniciar()


## Sigue el cambio sin tocar nada más (la derrota): el ciclo se calla pero lo demás se queda como está.
func detener() -> void:
	_token += 1
	fase = 0
	hueco_de_tiro = false


# --- Cambio de fase ----------------------------------------------------------------------------------

func cambiar(nueva: int) -> void:
	_token += 1
	var token := _token
	fase = 0
	hueco_de_tiro = false
	cambio_empezado.emit(nueva)
	mago.cancelar()
	mago.invulnerable = true
	mago.aturdible = false
	mago.quitar_bolas()
	lacayos.pausar_combate()  # sin tiros ni resurrecciones durante el cambio
	var suelo := _suelo_y()
	var alto := maxf(mago.global_position.y - suelo, 0.0)
	mago.volar_a(_a_mundo(MapaCamara.CENTRO_SALA), alto, t_al_centro)
	await _volar(token)
	if token != _token or not mago.esta_vivo():
		return
	mago.conjurar_grande()
	if nueva == 4:
		lacayos.alzar_en_corro()  # los nueve, en pie justo cuando suelta el conjuro
	await _esperar(t_soltar, token)
	if token != _token or not mago.esta_vivo():
		return
	match nueva:
		2:
			lacayos.desmoronar_todos()
			mago.volar_a(_a_mundo(MapaCamara.CENTRO_SALA), mago.altura_vuelo, 0.9)
		3:
			braseros.pintar(true, t_violeta)
			Efectos.sacudir(get_tree(), t_temblor)
	await _esperar(maxf(t_cambio - t_al_centro - t_soltar, 0.0), token)
	if token != _token or not mago.esta_vivo():
		return
	mago.invulnerable = false
	mago.fases.terminar_cambio()
	cambios += 1
	cambio_terminado.emit(nueva)
	_empezar_fase(nueva, token)


func _empezar_fase(nueva: int, token: int) -> void:
	fase = nueva
	mago.vel_bola = vel_bola_f12 if nueva <= 2 else vel_bola_f34
	if nueva == 2:
		plan.ultima = -1
		historial.clear()
	hueco_de_tiro = false
	while token == _token and mago.esta_vivo():
		if nueva == 2:
			await _ciclo_2(token)
		else:
			await _ciclo_34(token)


# --- Ciclos ------------------------------------------------------------------------------------------

## Fase 2: vuelo suave, apunta y se queda quieto; una bola por esquina.
func _ciclo_2(token: int) -> void:
	var destino := _elegir(true)
	await _volar_a_esquina(destino, vuelo_f2, token)
	if token != _token:
		return
	disparos += 1
	bola_soltada.emit()
	mago.lanzar_bola()
	await _esperar(apunta + quieto_f2, token)


## Fases 3 y 4: esquina al azar sin repetir, ráfaga de tres y quieto. En la 4, el quieto es el hueco de tiro de los lacayos.
func _ciclo_34(token: int) -> void:
	var anterior := esquina
	var destino := _elegir(false)
	var diagonal := anterior >= 0 and PlanEsquinas.es_diagonal(anterior, destino)
	var cuarta := fase == 4
	var vuelo := (vuelo_diagonal_f4 if diagonal else vuelo_lado_f4) if cuarta else \
			(vuelo_diagonal_f3 if diagonal else vuelo_lado_f3)
	await _volar_a_esquina(destino, vuelo, token)
	if token != _token:
		return
	if cuarta:  # un solo fuego a la vez: espera a que ningún tirador esté preparando el tiro
		var t := 0.0
		while t < espera_fuego_max and not combate.fuego_libre() and token == _token:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		if token != _token:
			return
	disparos += 1
	bola_soltada.emit()
	mago.lanzar_rafaga(3)
	await mago.rafaga_terminada
	if token != _token:
		return
	if cuarta:
		var t := 0.0  # el hueco se abre cuando ya no queda ninguna bola suya en el aire
		while t < espera_resolver_max and not combate.bolas_del_jefe_resueltas() and token == _token:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		if token != _token:
			return
		hueco_de_tiro = true
		await _esperar(quieto_f4, token)
		hueco_de_tiro = false
		lacayos.director.retrasar(0.0)  # un tiro a medio preparar se deshace: el jefe echa a volar
	else:
		await _esperar(quieto_f3, token)


## Qué esquina toca (índice de `MapaCamara.BRASEROS`); el plan se salta la que tenga al caballero cerca.
func _elegir(en_orden: bool) -> int:
	plan.salto = salto_esquina
	var c := combate.to_local(jugador.global_position)
	return plan.siguiente(en_orden, Vector2(c.x, c.z), azar)


## Vuela a la esquina «i» a la altura de vuelo; su brasero llamea `anticipo_aviso` s antes de llegar.
func _volar_a_esquina(i: int, segundos: float, token: int) -> void:
	esquina = i
	historial.append(i)
	esquina_elegida.emit(i)
	mago.volar_a(_a_mundo(MapaCamara.BRASEROS[i]), mago.altura_vuelo, segundos)
	braseros.llamear(i, maxf(segundos - anticipo_aviso, 0.0))
	await _volar(token)


# --- Piezas ------------------------------------------------------------------------------------------

func _volar(token: int) -> void:
	while mago.en_vuelo and token == _token:
		await get_tree().physics_frame


## Espera «s» s de juego (no cuenta con el juego en pausa); acaba en cuanto se cancela.
func _esperar(s: float, token: int) -> void:
	var t := 0.0
	while t < s and token == _token:
		await get_tree().physics_frame
		if not get_tree().paused:
			t += get_physics_process_delta_time()


func _a_mundo(p: Vector2) -> Vector3:
	return combate.to_global(Vector3(p.x, MapaCamara.ALTURA_CAMARA, p.y))


func _suelo_y() -> float:
	return combate.to_global(Vector3(0, MapaCamara.ALTURA_CAMARA, 0)).y
