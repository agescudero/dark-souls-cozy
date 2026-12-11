class_name ConductaVistazos
extends RefCounted
## Ciclo del vigía desprevenido (tarea sigilo, conducta VISTAZOS de Enemigo). Clase pura: solo lleva el reloj y dice
## hacia dónde quiere mirar; el enemigo gira el modelo y decide qué ve. Se prueba en prueba_percepcion.gd.
##
##   BASE (t_base) → AVISO (t_aviso: gira un poco hacia la alterna y suena el crujido) → IDA (t_giro) →
##   ALTERNA (t_alterna) → VUELTA (t_giro) → BASE...
## El aviso solo va antes de girar hacia la alterna (en la cripta, la entrada: el giro peligroso).

enum Fase { BASE, AVISO, IDA, ALTERNA, VUELTA }

const GIRO_AVISO := deg_to_rad(20.0)  ## cuánto se gira en el aviso, hacia el lado de la alterna

var fase := Fase.BASE
var t := 0.0  ## s en la fase actual

var _duraciones: Dictionary[Fase, float] = {}


func _init(t_base: float, t_aviso: float, t_alterna: float, t_giro: float) -> void:
	# (mínimo de 0,01 s por fase: con duración 0, avanzar() no acabaría nunca)
	_duraciones = {Fase.BASE: maxf(t_base, 0.01), Fase.AVISO: maxf(t_aviso, 0.01), Fase.IDA: maxf(t_giro, 0.01),
			Fase.ALTERNA: maxf(t_alterna, 0.01),
			Fase.VUELTA: maxf(t_giro, 0.01)}


## Vuelve al principio del ciclo (al calmarse el enemigo).
func reiniciar() -> void:
	fase = Fase.BASE
	t = 0.0


## Avanza el reloj. Devuelve true en el paso en que empieza un aviso (para que suene el crujido).
func avanzar(delta: float) -> bool:
	t += delta
	var aviso := false
	while t >= _duraciones[fase]:
		t -= _duraciones[fase]
		fase = ((fase + 1) % Fase.size()) as Fase
		aviso = aviso or fase == Fase.AVISO
	return aviso


## Orientación (rad, eje Y) a la que quiere mirar ahora, dadas la base y la alterna.
func mirada(base: float, alterna: float) -> float:
	match fase:
		Fase.AVISO:
			return base + signf(angle_difference(base, alterna)) * GIRO_AVISO
		Fase.IDA, Fase.ALTERNA:
			return alterna
	return base
