class_name ReglasTronco
extends RefCounted
## Reglas puras de los troncos rodantes (tarea troncos-rodantes): a quién toca, por qué calle tira el leñero y cuánto
## avanza la cuña. Sin nodos ni física: el tronco va por guion y así no se sale de su calle.

const RADIO := 0.25  ## m: medio diámetro del tronco
const RADIO_PERSONAJE := 0.25  ## m: el de la cápsula del caballero y de los esqueletos
const ALTO_PERSONAJE := 0.95
const UMBRAL_SALTO := 0.35  ## m: con los pies a esto de la base del tronco (mide 0,5) se da por saltado


## ¿Toca el tronco a un personaje en este fotograma? Todo en el plano de la calle: «s» a lo largo (el tronco ha ido de
## «s_antes» a «s_ahora»), «lado» a lo ancho desde el eje de la calle; «pies» es su altura sobre la base del tronco.
## «alcance_vertical»: hasta dónde por encima de la base le pilla (el caballero, UMBRAL_SALTO; un esqueleto, todo).
static func toca(s: float, lado: float, pies: float, s_antes: float, s_ahora: float, largo: float,
		alcance_vertical := UMBRAL_SALTO) -> bool:
	if absf(lado) > largo * 0.5 + RADIO_PERSONAJE:
		return false
	if s < -RADIO:
		return false  # detrás del arranque no hay golpe: ahí está quien lo empuja
	var holgura := RADIO + RADIO_PERSONAJE
	if s < s_antes - holgura or s > s_ahora + holgura:
		return false
	return pies < alcance_vertical and pies + ALTO_PERSONAJE > 0.0


## «Los troncos te buscan»: el índice de la calle por la que hay que tirar (la z de cada una en «calles»), o -1 si el
## caballero no está en ninguna ni va hacia ninguna (entonces alternan). «p» = (x, z) del caballero y «vz» su velocidad
## en z; se estima dónde estará cuando el tronco, que sale de «x_ini» tras «gesto» s a «vel» m/s, llegue a su x.
static func elegir_calle(p: Vector2, vz: float, calles: PackedFloat32Array, x_ini: float, vel: float, gesto: float,
		radio_calle: float, anticipacion_max: float) -> int:
	var t := clampf(gesto + maxf(p.x - x_ini, 0.0) / vel, 0.0, anticipacion_max)
	for z: float in [p.y + vz * t, p.y]:  # primero a dónde va; si no, dónde está
		var mejor := -1
		var cerca := radio_calle
		for i in calles.size():
			var d := absf(z - calles[i])
			if d <= cerca:
				mejor = i
				cerca = d
		if mejor >= 0:
			return mejor
	return -1


## ¿Conviene que el primer tronco aguarde? Sí mientras el caballero vaya hacia una calle a la que, a su velocidad, aún no
## habrá llegado cuando el tronco le pase por delante («t_llegada» s desde que se empieza a empujar). Quieto, o si ya
## coinciden en alguna, no. Sin esto el primero solo alcanzaba a quien andaba a la velocidad para la que se ajustó.
static func conviene_esperar(z: float, vz: float, calles: PackedFloat32Array, t_llegada: float) -> bool:
	if absf(vz) < 1.0:
		return false
	var espera := false
	for calle: float in calles:
		var falta := (z + vz * t_llegada - calle) * -signf(vz)  # m que le faltarán para la calle; < 0, ya pasada
		if falta < -0.8:
			continue
		if falta <= 0.3:
			return false
		espera = true
	return espera


## Cuántos golpes de la cuña vale un golpe de esta fuerza.
static func golpes_de_cuna(fuerza: float) -> int:
	return 2 if fuerza >= Golpe.ROMPE_DE_UNA else 1


## ¿Choca un tronco (segmento de «largo» perpendicular a «dir», centrado en «centro») con una roca?
static func choca_roca(centro: Vector2, dir: Vector2, largo: float, roca: Vector2, radio_roca: float) -> bool:
	var medio := dir.orthogonal().normalized() * largo * 0.5
	return Geometry2D.get_closest_point_to_segment(roca, centro - medio, centro + medio).distance_to(roca) < radio_roca + RADIO
