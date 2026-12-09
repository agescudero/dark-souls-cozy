class_name EstadoFunda
extends RefCounted
## Guardar las armas a la espalda (tarea guardar-armas): las reglas, sin nada del motor (se prueban con pruebas
## unitarias). El componente Funda las conecta con el jugador, el animador y la apariencia.
##
## Estados: FUERA (en la mano) · GUARDANDO · GUARDADAS (a la espalda) · SACANDO.
##   - Abajo (cruceta) / ↓ guarda o saca, solo si el jugador puede actuar (estado libre, en el suelo, con control).
##   - Con las armas guardadas, atacar, defender o fijar las sacan; atacar y defender no hacen lo suyo (la pulsación
##     es de la funda); fijar sí fija. En el aire no sacan nada. Durante una transición se ignoran (sin búfer).
##   - Voltereta, salto o golpe recibido cancelan una transición: antes del fotograma de cambio vuelve al estado de
##     origen; después, al de destino. Un golpe con las armas guardadas no las saca.
##   - Entrar en una zona poblada deja pendiente guardarlas (en cuanto pueda actuar). Al salir no pasa nada.

enum Estado { FUERA, GUARDANDO, GUARDADAS, SACANDO }
enum Entrada { GUARDAR, ATACAR, DEFENDER, FIJAR, RODAR, SALTAR, GOLPE }
## PASA: la entrada sigue haciendo lo suyo (atacar ataca, fijar fija...). CONSUMIDA: la pulsación era de la funda.
enum Respuesta { PASA, CONSUMIDA }

const FPS := 24.0
## Clips del caballero (animaciones_v3.py): duración y fotograma en que las armas cambian de la mano a la espalda.
const DURACION_SACAR := 8
const CAMBIO_SACAR := 4
const DURACION_GUARDAR := 10
const CAMBIO_GUARDAR := 6

var estado := Estado.FUERA
var t := 0.0  ## s desde que empezó la transición en curso
var tiene_armas := true  ## lleva arma o escudo equipados (si no, no hay nada que guardar)
var guardar_pendiente := false  ## acaba de entrar en una zona poblada: guardar en cuanto pueda


static func segundos(fotogramas: int) -> float:
	return fotogramas / FPS


## Qué hace una entrada. «puede»: el jugador está en estado libre, en el suelo y con control.
func pedir(entrada: Entrada, puede: bool) -> Respuesta:
	match entrada:
		Entrada.GUARDAR:
			if tiene_armas and puede:
				if estado == Estado.FUERA:
					_empezar(Estado.GUARDANDO)
				elif estado == Estado.GUARDADAS:
					_empezar(Estado.SACANDO)
			return Respuesta.CONSUMIDA
		Entrada.ATACAR, Entrada.DEFENDER:
			if estado == Estado.FUERA:
				return Respuesta.PASA
			if estado == Estado.GUARDADAS and puede:
				_empezar(Estado.SACANDO)
			return Respuesta.CONSUMIDA
		Entrada.FIJAR:
			if estado == Estado.GUARDADAS and puede:
				_empezar(Estado.SACANDO)
			return Respuesta.PASA
	_cancelar()  # voltereta, salto, golpe
	return Respuesta.PASA


## Avanza la transición. Devuelve true si en este paso las armas cambiaron de sitio (mano ↔ espalda).
func avanzar(delta: float, puede: bool) -> bool:
	if not tiene_armas:
		guardar_pendiente = false  # entró sin nada que guardar: lo que se ponga dentro va a la mano
	if guardar_pendiente and estado == Estado.FUERA and puede and tiene_armas:
		guardar_pendiente = false
		_empezar(Estado.GUARDANDO)
	if estado != Estado.GUARDANDO and estado != Estado.SACANDO:
		return false
	var antes := armas_en_espalda()
	t += delta
	var dura := segundos(DURACION_GUARDAR if estado == Estado.GUARDANDO else DURACION_SACAR)
	if t >= dura:
		estado = Estado.GUARDADAS if estado == Estado.GUARDANDO else Estado.FUERA
	return armas_en_espalda() != antes


## Dónde se ven las armas: en la espalda (true) o en la mano.
func armas_en_espalda() -> bool:
	match estado:
		Estado.GUARDADAS:
			return true
		Estado.GUARDANDO:
			return t >= segundos(CAMBIO_GUARDAR)
		Estado.SACANDO:
			return t < segundos(CAMBIO_SACAR)
	return false


func en_transicion() -> bool:
	return estado == Estado.GUARDANDO or estado == Estado.SACANDO


## La guardia (escudo en alto) solo con las armas fuera.
func permite_guardia() -> bool:
	return estado == Estado.FUERA


## La marcha con los brazos sueltos: con las armas guardadas o guardándose.
func marcha_libre() -> bool:
	return estado == Estado.GUARDADAS or estado == Estado.GUARDANDO


func al_cambiar_zona(poblada_antes: bool, poblada_ahora: bool) -> void:
	if poblada_ahora and not poblada_antes:
		guardar_pendiente = true
	elif not poblada_ahora:
		guardar_pendiente = false


func guardar_al_instante() -> void:
	guardar_pendiente = false
	if tiene_armas:
		estado = Estado.GUARDADAS


func sacar_al_instante() -> void:
	guardar_pendiente = false
	estado = Estado.FUERA


## Cambió el equipo. Lo que se pone va adonde estén las armas; sin nada, la funda queda fuera.
func cambiar_equipo(con_armas: bool) -> void:
	tiene_armas = con_armas
	if not con_armas:
		estado = Estado.FUERA


func _empezar(nuevo: Estado) -> void:
	estado = nuevo
	t = 0.0


func _cancelar() -> void:
	if estado == Estado.GUARDANDO:
		estado = Estado.GUARDADAS if t >= segundos(CAMBIO_GUARDAR) else Estado.FUERA
	elif estado == Estado.SACANDO:
		estado = Estado.FUERA if t >= segundos(CAMBIO_SACAR) else Estado.GUARDADAS


## Corta la transición en curso (voltereta, salto, golpe, cualquier acción): la resuelve el fotograma de cambio.
func cancelar() -> void:
	_cancelar()


func guardadas() -> bool:
	return estado == Estado.GUARDADAS
