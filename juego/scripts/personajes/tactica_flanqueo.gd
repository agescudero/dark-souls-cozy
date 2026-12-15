class_name TacticaFlanqueo
extends RefCounted
## Reglas puras de la tÃ¡ctica de flanqueo de los esqueletos (sin motor; las usa Esqueleto y las prueba
## prueba_tactica_flanqueo). Trabaja en el plano: Vector2(x, z), con -z hacia el norte.


## Punto desde el que un flanqueador acecha: a Â«distÂ» m del caballero y girado Â«lado Â· anguloÂ» grados desde el eje
## caballero â†’ frontal. lado = +1 cae al este cuando el frontal estÃ¡ al norte; lado = -1, al oeste.
static func punto_de_flanco(caballero: Vector2, frontal: Vector2, lado: float, dist: float, angulo := 90.0) -> Vector2:
	var eje := frontal - caballero
	eje = eje.normalized() if eje.length() > 0.01 else Vector2.UP
	return caballero + eje.rotated(deg_to_rad(angulo) * signf(lado)) * dist


## Â¿Puede un miembro del grupo empezar un ataque? Solo si todos los compaÃ±eros vivos empezaron el suyo hace al menos
## Â«cadenciaÂ» s (los segundos desde su Ãºltimo ataque, uno por compaÃ±ero). Sin compaÃ±eros, siempre.
static func grupo_permite(desde_ataque_de_companeros: Array[float], cadencia: float) -> bool:
	for t: float in desde_ataque_de_companeros:
		if t < cadencia:
			return false
	return true
