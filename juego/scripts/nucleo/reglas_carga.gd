class_name ReglasCarga
## Cuánto lleva la barra de la pantalla de carga (tarea menu-inicio). Pasos iguales: el primero es leer los recursos
## (avanza de forma continua con lo que diga Godot) y cada tramo del nivel, otro. Sin motor: se prueba suelta.


## Progreso 0..1 con la lectura a «lectura» (0..1) y «tramos_hechos» de «tramos» ya construidos. Un tramo solo cuenta
## cuando la lectura ha terminado.
static func progreso(lectura: float, tramos_hechos: int, tramos: int) -> float:
	var total := 1 + maxi(tramos, 0)
	var hechos := clampi(tramos_hechos, 0, maxi(tramos, 0))
	return (clampf(lectura, 0.0, 1.0) + hechos) / total
