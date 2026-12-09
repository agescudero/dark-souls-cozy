extends "res://pruebas/prueba.gd"
## Guardar las armas (tarea guardar-armas): la máquina de estados pura EstadoFunda. Cada fila de la tabla de estados
## del SPEC: qué hace cada entrada en cada estado, las cancelaciones por el fotograma de cambio y el guardado
## automático al entrar en una zona poblada.

const E := EstadoFunda.Estado
const IN := EstadoFunda.Entrada
const R := EstadoFunda.Respuesta


func _funda(estado: EstadoFunda.Estado = E.FUERA) -> EstadoFunda:
	var f := EstadoFunda.new()
	f.estado = estado
	return f


## Avanza «s» segundos en pasos de un fotograma de física.
func _pasar(f: EstadoFunda, s: float, puede := true) -> void:
	var t := 0.0
	while t < s - 0.0001:
		f.avanzar(1.0 / 60.0, puede)
		t += 1.0 / 60.0


func prueba_guardar_y_sacar_con_abajo() -> void:
	var f := _funda()
	iguales(f.pedir(IN.GUARDAR, true), R.CONSUMIDA, "abajo es siempre de la funda")
	iguales(f.estado, E.GUARDANDO, "abajo con las armas fuera empieza a guardar")
	comprobar(not f.armas_en_espalda(), "antes del fotograma de cambio siguen en la mano")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.CAMBIO_GUARDAR) + 0.02)
	comprobar(f.armas_en_espalda(), "pasado el fotograma de cambio ya están en la espalda")
	iguales(f.estado, E.GUARDANDO, "y la transición sigue")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_GUARDAR))
	iguales(f.estado, E.GUARDADAS, "al acabar el clip quedan guardadas")
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.SACANDO, "abajo otra vez empieza a sacar")
	comprobar(f.armas_en_espalda(), "al empezar a sacar siguen en la espalda")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	iguales(f.estado, E.FUERA, "al acabar de sacar quedan fuera")
	comprobar(not f.armas_en_espalda(), "y en la mano")


func prueba_abajo_durante_la_transicion_se_ignora() -> void:
	var f := _funda()
	f.pedir(IN.GUARDAR, true)
	f.avanzar(0.05, true)
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.GUARDANDO, "la segunda pulsación durante el guardado se ignora (sin búfer)")


func prueba_sin_armas_no_hace_nada() -> void:
	var f := _funda()
	f.tiene_armas = false
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.FUERA, "sin nada equipado abajo no hace nada")
	f.al_cambiar_zona(false, true)
	_pasar(f, 0.1)
	iguales(f.estado, E.FUERA, "ni se guarda solo al entrar en una zona poblada")
	f.tiene_armas = true
	_pasar(f, 0.1)
	iguales(f.estado, E.FUERA, "lo que se ponga dentro de la zona va a la mano (no queda un guardado pendiente)")


func prueba_solo_si_puede_actuar() -> void:
	var f := _funda()
	f.pedir(IN.GUARDAR, false)
	iguales(f.estado, E.FUERA, "en el aire, atacando o rodando, abajo se ignora")
	var g := _funda(E.GUARDADAS)
	iguales(g.pedir(IN.ATACAR, false), R.CONSUMIDA, "atacar en el aire con las armas guardadas no ataca")
	iguales(g.estado, E.GUARDADAS, "ni las saca")


func prueba_atacar_saca_sin_atacar() -> void:
	iguales(_funda().pedir(IN.ATACAR, true), R.PASA, "con las armas fuera, atacar ataca")
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.ATACAR, true), R.CONSUMIDA, "con las armas guardadas, atacar no ataca…")
	iguales(f.estado, E.SACANDO, "…las saca")
	iguales(f.pedir(IN.ATACAR, true), R.CONSUMIDA, "machacar atacar mientras saca no ataca (sin búfer)")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	iguales(f.pedir(IN.ATACAR, true), R.PASA, "ya fuera, la siguiente pulsación ataca")


func prueba_defender_saca() -> void:
	iguales(_funda().pedir(IN.DEFENDER, true), R.PASA, "con las armas fuera, defender defiende")
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.DEFENDER, true), R.CONSUMIDA, "con las armas guardadas, defender no alza la guardia…")
	iguales(f.estado, E.SACANDO, "…las saca")
	comprobar(not f.permite_guardia(), "mientras saca no hay guardia")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	comprobar(f.permite_guardia(), "al terminar de sacar, si sigue pulsado, ya puede alzarla")
	var g := _funda(E.GUARDANDO)
	iguales(g.pedir(IN.DEFENDER, true), R.CONSUMIDA, "defender mientras guarda se ignora")


func prueba_fijar_fija_y_saca() -> void:
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.FIJAR, true), R.PASA, "fijar con las armas guardadas sigue fijando")
	iguales(f.estado, E.SACANDO, "y además las saca")
	iguales(_funda().pedir(IN.FIJAR, true), R.PASA, "con las armas fuera, fijar solo fija")


func prueba_cancelar_por_el_fotograma_de_cambio() -> void:
	for entrada: EstadoFunda.Entrada in [IN.RODAR, IN.SALTAR, IN.GOLPE]:
		var f := _funda()
		f.pedir(IN.GUARDAR, true)
		f.avanzar(0.05, true)
		iguales(f.pedir(entrada, true), R.PASA, "%s sigue haciendo lo suyo" % IN.keys()[entrada])
		iguales(f.estado, E.FUERA, "%s antes del cambio, al guardar: vuelven a la mano" % IN.keys()[entrada])
		var g := _funda()
		g.pedir(IN.GUARDAR, true)
		_pasar(g, EstadoFunda.segundos(EstadoFunda.CAMBIO_GUARDAR) + 0.03)
		g.pedir(entrada, true)
		iguales(g.estado, E.GUARDADAS, "%s después del cambio, al guardar: quedan guardadas" % IN.keys()[entrada])
		var s := _funda(E.GUARDADAS)
		s.pedir(IN.GUARDAR, true)
		s.avanzar(0.05, true)
		s.pedir(entrada, true)
		iguales(s.estado, E.GUARDADAS, "%s antes del cambio, al sacar: siguen guardadas" % IN.keys()[entrada])


func prueba_golpe_con_las_armas_guardadas() -> void:
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.GOLPE, true), R.PASA, "el golpe se recibe normal")
	iguales(f.estado, E.GUARDADAS, "y las armas siguen guardadas")
	f.pedir(IN.RODAR, true)
	iguales(f.estado, E.GUARDADAS, "la voltereta con las armas guardadas no las saca")


func prueba_guardado_automatico() -> void:
	var f := _funda()
	f.al_cambiar_zona(false, true)
	f.avanzar(1.0 / 60.0, false)
	iguales(f.estado, E.FUERA, "al entrar en una zona poblada en el aire, espera")
	f.avanzar(1.0 / 60.0, true)
	iguales(f.estado, E.GUARDANDO, "en cuanto puede, guarda con el clip")
	_pasar(f, 1.0)
	f.pedir(IN.GUARDAR, true)
	_pasar(f, 1.0)
	iguales(f.estado, E.FUERA, "dentro de la zona puede sacarlas")
	_pasar(f, 1.0)
	iguales(f.estado, E.FUERA, "y no se le vuelven a guardar solas mientras no salga")
	f.al_cambiar_zona(true, false)
	_pasar(f, 0.5)
	iguales(f.estado, E.FUERA, "al salir no pasa nada")
	var g := _funda(E.GUARDADAS)
	g.al_cambiar_zona(true, false)
	_pasar(g, 0.5)
	iguales(g.estado, E.GUARDADAS, "al salir no se sacan solas")


func prueba_al_instante() -> void:
	var f := _funda(E.SACANDO)
	f.guardar_al_instante()
	iguales(f.estado, E.GUARDADAS, "guardar al instante (aparecer dentro de una zona poblada)")
	f.sacar_al_instante()
	iguales(f.estado, E.FUERA, "sacar al instante (reaparecer)")
	f.tiene_armas = false
	f.guardar_al_instante()
	iguales(f.estado, E.FUERA, "sin armas no se guarda nada ni al instante")


func prueba_quitarse_las_armas() -> void:
	var f := _funda(E.GUARDADAS)
	f.cambiar_equipo(false)
	iguales(f.estado, E.FUERA, "quitárselo todo deja la funda fuera")
	var g := _funda(E.GUARDADAS)
	g.cambiar_equipo(true)
	iguales(g.estado, E.GUARDADAS, "cambiar de arma con las armas guardadas: lo nuevo va a la espalda")
