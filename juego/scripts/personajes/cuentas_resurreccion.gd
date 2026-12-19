class_name CuentasResurreccion
extends RefCounted
## Las cuentas de resurrección de los lacayos del mago negro (tarea t3-ritual-fase1; sin motor, con pruebas). Cada caído
## empieza una cuenta al morir: a `t_hilo` s sale el hilo violeta del bastón hasta sus huesos y empieza a alzarse; a
## `t_en_pie` s está en pie. Herir al jefe devuelve todas las cuentas a cero y rompe los hilos. Se pueden pausar
## (cambios de fase, tope) y vaciar (muere el caballero). El id es lo que quiera quien la use (el esqueleto, su nombre).

var t_en_pie := 10.0  ## s desde la caída hasta estar en pie
var t_hilo := 8.5  ## s desde la caída hasta que sale el hilo

var _t := {}  ## id → s transcurridos
var _con_hilo := {}  ## id → true si el hilo ya salió
var _pausado := false


## Empieza la cuenta de «id» (si ya tenía una, la reinicia).
func alta(id: Variant) -> void:
	_t[id] = 0.0
	_con_hilo.erase(id)


## Quita la cuenta de «id» (se ha ido de otra manera).
func baja(id: Variant) -> void:
	_t.erase(id)
	_con_hilo.erase(id)


## Avanza `delta` s. Devuelve {&"hilo": ids a los que acaba de salirles el hilo, &"en_pie": ids que se levantan ya}.
## Con la cuenta en pausa no avanza nada.
func avanzar(delta: float) -> Dictionary:
	var hilo: Array = []
	var en_pie: Array = []
	if _pausado:
		return {&"hilo": hilo, &"en_pie": en_pie}
	for id: Variant in _t.keys():
		_t[id] += delta
		if not _con_hilo.has(id) and _t[id] >= t_hilo:
			_con_hilo[id] = true
			hilo.append(id)
		if _t[id] >= t_en_pie:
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
	return clampf(_t[id] / t_en_pie, 0.0, 1.0)
