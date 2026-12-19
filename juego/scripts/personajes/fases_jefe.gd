class_name FasesJefe
extends RefCounted
## La vida de un jefe repartida en fases (clase pura, sin motor; tarea mago-negro-jefe).
##
## 40 de vida en cuatro fases de 10: cada fase empieza justo en 30, 20 y 10. El daño que sobra en el golpe que cambia
## de fase se pierde, y hasta que termina el cambio (`terminar_cambio()`) no entra más. Decide cuánto quita cada tipo de
## golpe y aplica el tope de daño de un aturdimiento.

enum Tipo { TAJO, CAIDA, BOLA_DEVUELTA, OTRO }

const DANO_TAJO := 1
const DANO_CAIDA := 2
const DANO_BOLA_PRIMERA := 2  ## la primera bola devuelta de una ráfaga
const DANO_BOLA_SIGUIENTE := 1  ## las demás de la misma ráfaga
const DANO_OTRO_MAX := 2  ## un golpe de otra clase (p. ej. un parry) quita lo suyo, con este tope

var vida_maxima := 40
var por_fase := 10
var tope_aturdimiento := 5

var _vida := 40
var _en_cambio := false
var _aturdido := false
var _dano_aturdimiento := 0
var _devueltas: Dictionary = {}  ## id de ráfaga → bolas devueltas que han hecho daño


func _init(p_vida_maxima := 40, p_por_fase := 10, p_tope_aturdimiento := 5) -> void:
	vida_maxima = p_vida_maxima
	por_fase = p_por_fase
	tope_aturdimiento = p_tope_aturdimiento
	_vida = vida_maxima


func vida() -> int:
	return _vida


func derrotado() -> bool:
	return _vida <= 0


## 1 a 4 (con 31–40 de vida, la 1; con 30, la 2...). Derrotado se queda en la última.
func fase() -> int:
	return clampi(1 + (vida_maxima - _vida) / por_fase, 1, vida_maxima / por_fase)


func en_cambio() -> bool:
	return _en_cambio


func terminar_cambio() -> void:
	_en_cambio = false


func aturdido() -> bool:
	return _aturdido


func empezar_aturdimiento() -> void:
	_aturdido = true
	_dano_aturdimiento = 0


## La cuenta de daño se queda hasta el siguiente aturdimiento (para consultarla).
func terminar_aturdimiento() -> void:
	_aturdido = false


func dano_del_aturdimiento() -> int:
	return _dano_aturdimiento


## Vuelve a empezar (reaparición): vida llena, sin cambio ni aturdimiento.
func reiniciar() -> void:
	restaurar(vida_maxima)


## Pone la vida a mano (pruebas y reinicios) y limpia el estado.
func restaurar(p_vida: int) -> void:
	_vida = clampi(p_vida, 0, vida_maxima)
	_en_cambio = false
	_aturdido = false
	_dano_aturdimiento = 0
	_devueltas.clear()


## Entrega un golpe. id_rafaga: de qué ráfaga viene una bola devuelta (−1: suelta). dano_otro: lo que quita un golpe
## de tipo OTRO. Devuelve {dano, vida, fase, cambio_de_fase, derrotado, fin_aturdimiento}; «dano» es lo aplicado de
## verdad (0 si estaba en cambio, derrotado, o no entra).
func golpear(tipo: Tipo, id_rafaga := -1, dano_otro := 1) -> Dictionary:
	var res := {&"dano": 0, &"vida": _vida, &"fase": fase(), &"cambio_de_fase": false, &"derrotado": false,
			&"fin_aturdimiento": false}
	if _en_cambio or derrotado():
		return res
	var dano := _dano_de(tipo, id_rafaga, dano_otro)
	if tipo == Tipo.BOLA_DEVUELTA:
		_devueltas[id_rafaga] = int(_devueltas.get(id_rafaga, 0)) + 1
	if _aturdido:
		dano = mini(dano, tope_aturdimiento - _dano_aturdimiento)
	# Hasta el umbral de la fase siguiente (o 0 en la última): lo que sobra se pierde.
	var suelo := maxi(vida_maxima - fase() * por_fase, 0)
	var nueva := maxi(_vida - dano, suelo)
	dano = _vida - nueva
	_vida = nueva
	if _aturdido:
		_dano_aturdimiento += dano
		if _dano_aturdimiento >= tope_aturdimiento:
			res[&"fin_aturdimiento"] = true
	if _vida <= 0:
		res[&"derrotado"] = true
		res[&"fin_aturdimiento"] = _aturdido
	elif _vida == suelo and dano > 0:
		_en_cambio = true
		res[&"cambio_de_fase"] = true
		res[&"fin_aturdimiento"] = _aturdido  # prima el cambio de fase
	if res[&"fin_aturdimiento"]:
		terminar_aturdimiento()
	res[&"dano"] = dano
	res[&"vida"] = _vida
	res[&"fase"] = fase()
	return res


func _dano_de(tipo: Tipo, id_rafaga: int, dano_otro: int) -> int:
	match tipo:
		Tipo.TAJO:
			return DANO_TAJO
		Tipo.CAIDA:
			return DANO_CAIDA
		Tipo.BOLA_DEVUELTA:
			return DANO_BOLA_PRIMERA if id_rafaga < 0 or int(_devueltas.get(id_rafaga, 0)) == 0 else DANO_BOLA_SIGUIENTE
	return clampi(dano_otro, 0, DANO_OTRO_MAX)
