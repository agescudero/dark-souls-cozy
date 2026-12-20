class_name VidaPorEquipo
extends RefCounted
## Regla única de vida al cambiar de equipo (menú de equipo y atuendos): se conserva el daño recibido y la vida
## nunca baja de 1. «oculto» es el daño que ese mínimo de 1 se tragó: se devuelve al volver a un máximo mayor, para
## que alternar de atuendo no cure. Puro, sin motor.
##   caballero 1/4 → hechicero 1/3 (oculto 1) → caballero 1/4 (no 2/4).


## Devuelve {vida, oculto}. Vida llena: sin deuda. (Un muerto, vida <= 0, no pasa por aquí.)
static func tras_cambio(vida: int, max_antes: int, max_ahora: int, oculto: int) -> Dictionary:
	if vida >= max_antes:
		oculto = 0  # vida llena (curarse, memorial, reaparecer): sin deuda, sea cual sea la vía
	var dano := (max_antes - vida) + oculto
	var nueva := clampi(max_ahora - dano, 1, max_ahora)
	var deuda := maxi(0, dano - (max_ahora - 1))
	if nueva >= max_ahora:
		deuda = 0
	return {"vida": nueva, "oculto": deuda}
