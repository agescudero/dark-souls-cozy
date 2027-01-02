class_name MontajeTramos
extends Node
## Monta mientras se juega los tramos que faltan (tarea carga-por-proximidad). Lo crea NivelPorTramos. Cuando uno queda a
## menos de ReglasActivacion.MONTAR_TRAMO, pide sus recursos en segundo plano y, cuando están, da sus pasos gastando como
## mucho PRESUPUESTO_MS por fotograma. Al acabar queda dormido: ActivacionTramos lo despierta al acercarse. Si llega a
## menos de DORMIR_TRAMO sin estar entero, se termina de golpe y se avisa (no debe pasar en un recorrido normal).
## En pausa no hace nada (hereda el modo de proceso del nivel).

var forzados := 0  ## tramos terminados de golpe por llegar tarde (las pruebas: 0)
var _nivel: NivelPorTramos
var _actual: Tramo
var _cola: Array[String] = []  ## por pedir: de uno en uno, que varias lecturas a la vez se estorban
var _pedido := ""  ## el que se está leyendo en segundo plano («» = ninguno)
var _retenidos: Array[Resource] = []  ## lo ya leído, para que la caché no lo suelte antes de usarlo


func _init(nivel: NivelPorTramos) -> void:
	_nivel = nivel
	name = "MontajeTramos"


## ¿Está montando ahora un tramo?
func trabajando() -> bool:
	return _actual != null


## ¿Hay una lectura en segundo plano a medias?
func leyendo() -> bool:
	return _pedido != ""


func _exit_tree() -> void:
	_recoger(true)  # cerrar con una lectura a medias deja errores de carga
	_retenidos.clear()


func _process(_delta: float) -> void:
	if not _nivel.listo:
		return
	var puntos := ActivacionTramos.puntos_de_vista(get_viewport())
	if puntos.is_empty():
		return
	var pendientes: Array[Tramo] = []
	var distancias := PackedFloat32Array()
	for t in _nivel.tramos:
		if t.montado:
			continue
		var d := INF
		for p in puntos:
			d = minf(d, _nivel.distancia(t, p))
		if ReglasActivacion.urgente(d):
			forzados += 1
			push_warning("MontajeTramos: %s se termina de golpe, a %.0f m" % [t.name, d])
			_nivel.asegurar(t)
			continue
		pendientes.append(t)
		distancias.append(d)
	if _actual and _actual.montado:
		_soltar()
	if not _actual:
		var i := ReglasActivacion.siguiente(distancias)
		if i < 0:
			return
		_actual = pendientes[i]
		_pedir(_actual)
	if not _leido():
		return
	var t0 := Recursos.reloj_pc_us()
	while not _actual.avanzar_montaje():
		if Recursos.reloj_pc_us() - t0 >= ReglasActivacion.PRESUPUESTO_MS * 1000:
			return
	_nivel.dejar_montado(_actual)
	_soltar()


func _soltar() -> void:
	_cola.clear()
	_recoger(true)
	_retenidos.clear()
	_actual = null


func _pedir(t: Tramo) -> void:
	_cola.assign(Array(t.recursos()))
	var horneado := _nivel.ruta_horneado(t)
	if horneado != "":
		_cola.append(horneado)


## ¿Está ya todo leído? Si no, recoge lo que haya llegado y pide el siguiente.
func _leido() -> bool:
	_recoger(false)
	while _pedido == "" and not _cola.is_empty():
		var ruta: String = _cola.pop_front()
		if ResourceLoader.load_threaded_request(ruta) == OK:
			_pedido = ruta
	return _pedido == ""


## Recoge lo que se estaba leyendo, si ya está (o esperando, si «esperar»).
func _recoger(esperar: bool) -> void:
	if _pedido == "" or (not esperar and ResourceLoader.load_threaded_get_status(_pedido) == ResourceLoader.THREAD_LOAD_IN_PROGRESS):
		return
	var r := ResourceLoader.load_threaded_get(_pedido)
	if r:
		_retenidos.append(r)
	_pedido = ""
