class_name PulsacionEsquivar
extends RefCounted
## El botón de esquivar tiene dos usos (tarea correr): una pulsación corta es una voltereta, que sale al SOLTAR;
## mantenerlo «umbral» segundos o más es correr (mientras siga pulsado), y entonces soltarlo no hace nada.
## Lógica pura (sin motor): el Jugador le pasa cada fotograma si el botón está pulsado.

var umbral := 0.25  ## s: por debajo, voltereta; desde aquí, carrera
## Se está manteniendo el botón desde hace «umbral» segundos o más.
var mantenido: bool:
	get: return _t >= umbral and not _ignorar

var _t := -1.0  ## s que lleva pulsado (< 0: suelto)
var _ignorar := false  ## pulsación descartada: no cuenta hasta que se suelte


## Avanza un fotograma. Devuelve true si toca voltereta (se acaba de soltar una pulsación corta).
func actualizar(pulsado: bool, delta: float) -> bool:
	if pulsado:
		_t = 0.0 if _t < 0.0 else _t + delta
		return false
	var voltereta := _t >= 0.0 and _t < umbral and not _ignorar
	_t = -1.0
	_ignorar = false
	return voltereta


## Olvida la pulsación en curso (al volver de un menú o de la pausa, al morir): ni carrera ni voltereta al soltar.
func descartar() -> void:
	_ignorar = _t >= 0.0
