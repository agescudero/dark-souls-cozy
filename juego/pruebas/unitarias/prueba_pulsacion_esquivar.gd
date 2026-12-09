extends "res://pruebas/prueba.gd"
## Botón de esquivar (tarea correr, CA1): una pulsación de menos de 0,25 s es una voltereta, que sale al soltar;
## mantenerlo 0,25 s o más es correr, y soltarlo después no hace voltereta.

const DT := 1.0 / 60.0


## Mantiene el botón «segundos» y lo suelta. Devuelve [voltereta al soltar, mantenido justo antes de soltar].
func _pulsar(p: PulsacionEsquivar, segundos: float) -> Array[bool]:
	var voltereta := p.actualizar(true, DT)
	var t := 0.0
	while t + DT <= segundos + 0.0001:
		voltereta = p.actualizar(true, DT) or voltereta
		t += DT
	var mantenido := p.mantenido
	voltereta = p.actualizar(false, DT) or voltereta
	return [voltereta, mantenido]


func prueba_pulsacion_corta() -> void:
	var p := PulsacionEsquivar.new()
	var r := _pulsar(p, 0.1)
	comprobar(r[0], "0,1 s pulsado: voltereta al soltar")
	comprobar(not r[1], "0,1 s pulsado: no llega a ser carrera")
	r = _pulsar(p, 0.0)
	comprobar(r[0], "pulsar y soltar en el fotograma siguiente: voltereta")


func prueba_mantener() -> void:
	var p := PulsacionEsquivar.new()
	comprobar(not p.actualizar(true, DT), "al pulsar no sale nada todavía")
	var t := 0.0
	while t < 0.2:
		comprobar(not p.actualizar(true, DT), "mientras se mantiene no hay voltereta")
		t += DT
	comprobar(not p.mantenido, "a los 0,2 s aún no es carrera")
	while t < 0.3:
		p.actualizar(true, DT)
		t += DT
	comprobar(p.mantenido, "a los 0,3 s ya es carrera")
	comprobar(not p.actualizar(false, DT), "soltar tras mantener no hace voltereta")
	comprobar(not p.mantenido, "al soltar deja de ser carrera")


func prueba_umbral() -> void:
	var p := PulsacionEsquivar.new()
	iguales(p.umbral, 0.25, "el umbral es 0,25 s")
	comprobar(_pulsar(p, 0.2)[0], "0,2 s: voltereta")
	comprobar(not _pulsar(p, 0.27)[0], "0,27 s: carrera, sin voltereta")


func prueba_descartar() -> void:
	var p := PulsacionEsquivar.new()
	p.actualizar(true, DT)
	p.actualizar(true, DT)
	p.descartar()  # p. ej., se abrió un menú con el botón pulsado
	comprobar(not p.mantenido, "descartada, no es carrera")
	var t := 0.0
	while t < 0.5:
		p.actualizar(true, DT)
		t += DT
	comprobar(not p.mantenido, "si se sigue manteniendo tras descartar, tampoco")
	comprobar(not p.actualizar(false, DT), "y al soltar no hay voltereta fantasma")
	comprobar(_pulsar(p, 0.1)[0], "la siguiente pulsación vuelve a funcionar")
