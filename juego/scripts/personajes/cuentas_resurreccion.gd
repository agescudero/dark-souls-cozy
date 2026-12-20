class_name CuentasResurreccion
extends RefCounted
## Las cuentas de resurrección de los lacayos del mago negro (tarea t3-ritual-fase1; sin motor, con pruebas). Cada caído
## empieza una cuenta al morir: a `t_hilo` s sale el hilo violeta del bastón hasta sus huesos y empieza a alzarse; a
## `t_en_pie` s está en pie. Herir al jefe devuelve todas las cuentas a cero y rompe los hilos. Se pueden pausar
## (cambios de fase, tope) y vaciar (muere el caballero). El id es lo que quiera quien la use (el esqueleto, su nombre).

## Duración por defecto de las cuentas dadas de alta sin tiempos propios (tarea arreglar-mago-negro: cada caído puede
## traer los suyos, sorteados con `alta_sorteada`).
var t_en_pie := 10.0  ## s desde la caída hasta estar en pie
var t_hilo := 8.5  ## s desde la caída hasta que sale el hilo
const SEPARACION_MIN := 1.0  ## s mínimos entre los finales de dos cuentas sorteadas a la vez

var _t := {}  ## id → s transcurridos
var _total := {}  ## id → s totales de su cuenta
var _hilo_en := {}  ## id → s a los que sale su hilo
var _con_hilo := {}  ## id → true si el hilo ya salió
var _pausado := false


## Empieza la cuenta de «id» (si ya tenía una, la reinicia). Con «total» > 0, esa cuenta dura «total» s y su hilo sale
## «hilo_antes» s antes del final; sin él, usa `t_en_pie` y `t_hilo`.
func alta(id: Variant, total := -1.0, hilo_antes := 1.5) -> void:
	_t[id] = 0.0
	_con_hilo.erase(id)
	if total > 0.0:
		_total[id] = total
		_hilo_en[id] = maxf(total - hilo_antes, 0.0)
	else:
		_total[id] = t_en_pie
		_hilo_en[id] = t_hilo


## Alta de «id» con una duración sorteada entre «t_min» y «t_max» (por «factor»): evita acabar a menos de
## `SEPARACION_MIN` s de otra cuenta en marcha (si no cabe, se queda el valor sorteado). Devuelve la duración.
func alta_sorteada(id: Variant, rng: RandomNumberGenerator, t_min: float, t_max: float, factor := 1.0, hilo_antes := 1.5) -> float:
	var total := rng.randf_range(t_min, t_max) * factor
	var tope := t_max * factor
	var otros: Array[float] = []
	for o: Variant in _t.keys():
		if o != id:
			otros.append(_total[o] - _t[o])
	var candidato := total
	for _i in otros.size() + 1:
		var choca := false
		for fin: float in otros:
			if absf(candidato - fin) < SEPARACION_MIN:
				choca = true
				candidato = fin + SEPARACION_MIN
				break
		if not choca:
			break
	if candidato <= tope:
		total = candidato
	alta(id, total, hilo_antes)
	return total


## Quita la cuenta de «id» (se ha ido de otra manera).
func baja(id: Variant) -> void:
	_t.erase(id)
	_total.erase(id)
	_hilo_en.erase(id)
	_con_hilo.erase(id)


## s totales de la cuenta de «id» (0 si no tiene).
func total_de(id: Variant) -> float:
	return _total.get(id, 0.0)


## Avanza `delta` s. Devuelve {&"hilo": ids a los que acaba de salirles el hilo, &"en_pie": ids que se levantan ya}.
## Con la cuenta en pausa no avanza nada.
func avanzar(delta: float) -> Dictionary:
	var hilo: Array = []
	var en_pie: Array = []
	if _pausado:
		return {&"hilo": hilo, &"en_pie": en_pie}
	for id: Variant in _t.keys():
		_t[id] += delta
		if not _con_hilo.has(id) and _t[id] >= _hilo_en[id]:
			_con_hilo[id] = true
			hilo.append(id)
		if _t[id] >= _total[id]:
			en_pie.append(id)
	for id: Variant in en_pie:
		baja(id)
	return {&"hilo": hilo, &"en_pie": en_pie}


## Han herido al jefe: todas las cuentas vuelven a cero y los hilos se rompen. Devuelve los ids que tenían hilo.
func herir_jefe() -> Array:
	var rotos: Array = _con_hilo.keys()
	for id: Variant in _t.keys():
		_t[id] = 0.0
	_con_hilo.clear()
	return rotos


func pausar() -> void:
	_pausado = true


func reanudar() -> void:
	_pausado = false


func vaciar() -> void:
	_t.clear()
	_total.clear()
	_hilo_en.clear()
	_con_hilo.clear()


func cuantas() -> int:
	return _t.size()


func tiene(id: Variant) -> bool:
	return _t.has(id)


func tiene_hilo(id: Variant) -> bool:
	return _con_hilo.has(id)


## 0…1: cuánto de la cuenta se ha cumplido (el anillo bajo los huesos). 0 si no hay cuenta.
func progreso(id: Variant) -> float:
	if not _t.has(id):
		return 0.0
	return clampf(_t[id] / _total[id], 0.0, 1.0)
