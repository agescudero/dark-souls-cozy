class_name RecordatorioDevolucion
extends RefCounted
## Cuenta cómo le van al caballero las bolas de fuego de los magos, para saber cuándo recordarle que se devuelven (tarea
## t2-sala-foso). Clase pura: recibe el resultado del golpe de cada bola (constantes de Golpe) y dice si ya toca. Parar
## y recibir se cuentan por separado; devolver una pone las dos cuentas a cero; esquivar no cuenta.

var max_paradas := 4  ## bolas paradas sin devolver ninguna
var max_impactos := 3
var paradas := 0
var impactos := 0


func anotar(resultado: StringName) -> void:
	match resultado:
		Golpe.PARRY:
			reiniciar()
		Golpe.BLOQUEADO:
			paradas += 1
		Golpe.HERIDO:
			impactos += 1


func toca() -> bool:
	return paradas >= max_paradas or impactos >= max_impactos


func reiniciar() -> void:
	paradas = 0
	impactos = 0
