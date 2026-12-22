class_name FormacionMarcha
extends RefCounted
## Las reglas sin motor del ejército que marcha en bloque (tarea t5-ejercito): dónde va cada puesto, cómo gira el bloque,
## cuándo cambia de estado (romper filas, huida, volver a formar) y quién ocupa el anillo de dentro al rodear. Las aplica
## el nodo Ejercito; se prueban en prueba_formacion_marcha.gd.
## Puestos en coordenadas del bloque: x = lateral, y = fondo (positivo hacia delante). El rumbo es un giro como el de
## los personajes: 0 mira a +Z, y el frente es (sin, cos).

enum Estado { ESPERA, AVISO, MARCHA, SUELTOS, REGRESO }


## Puestos de «n» espadachines: dos filas (delante la mitad y uno si son impares), la de atrás desplazada «desfase»
## y el conjunto centrado (con impares, la de atrás cabe entre los extremos de la de delante).
static func puestos(n: int, separacion := 1.2, fondo := 1.2, desfase := 0.6) -> Array[Vector2]:
	var res: Array[Vector2] = []
	var delante := ceili(n / 2.0)
	var detras := n - delante
	var centro := ((delante - 1) * separacion + (desfase if detras == delante else 0.0)) * 0.5
	for i in delante:
		res.append(Vector2(i * separacion - centro, fondo * 0.5))
	for i in detras:
		res.append(Vector2(i * separacion - centro + desfase, -fondo * 0.5))
	return res


static func frente(rumbo: float) -> Vector2:
	return Vector2(sin(rumbo), cos(rumbo))


## Un puesto local en el suelo (x, z), con el bloque en «centro» mirando a «rumbo».
static func en_mundo(centro: Vector2, rumbo: float, local: Vector2) -> Vector2:
	return centro + Vector2(cos(rumbo), -sin(rumbo)) * local.x + frente(rumbo) * local.y


## El rumbo, girando hacia «dir» como mucho «vel_giro» rad/s.
static func girar(rumbo: float, dir: Vector2, vel_giro: float, delta: float) -> float:
	if dir.length() < 0.001:
		return rumbo
	return rotate_toward(rumbo, atan2(dir.x, dir.y), vel_giro * delta)


## El estado siguiente. «en_zona» y «z» son del caballero (z local del tramo); «t_fuera», lo que lleva vivo fuera de la
## zona; «dist_min», la del esqueleto más cercano; «herido», que alguno ha perdido vida; «aviso_acabado», que ya han
## dado el golpe; «formados», que todos están en su puesto. «reglas»: linea_z, dist_rompe y t_huida.
static func siguiente(estado: Estado, en_zona: bool, z: float, t_fuera: float, dist_min: float, herido: bool,
		aviso_acabado: bool, formados: bool, reglas: Dictionary) -> Estado:
	if herido:
		return Estado.SUELTOS
	if estado == Estado.ESPERA:
		return Estado.AVISO if en_zona and z <= float(reglas["linea_z"]) else Estado.ESPERA
	if estado != Estado.SUELTOS and en_zona and dist_min <= float(reglas["dist_rompe"]):
		return Estado.SUELTOS
	if estado != Estado.REGRESO and t_fuera >= float(reglas["t_huida"]):
		return Estado.REGRESO
	if estado == Estado.AVISO and aviso_acabado:
		return Estado.MARCHA
	if estado == Estado.REGRESO and formados:
		return Estado.ESPERA
	return estado


## Quién va en el anillo de dentro: los que ya estaban y siguen vivos se quedan; los huecos, hasta «plazas», para los
## vivos más cercanos al caballero.
static func interiores(distancias: Array[float], vivos: Array[bool], dentro: Array[bool], plazas: int) -> Array[bool]:
	var res: Array[bool] = []
	var ocupadas := 0
	for i in distancias.size():
		res.append(dentro[i] and vivos[i])
		if res[i]:
			ocupadas += 1
	while ocupadas < plazas:
		var mejor := -1
		for i in distancias.size():
			if vivos[i] and not res[i] and (mejor < 0 or distancias[i] < distancias[mejor]):
				mejor = i
		if mejor < 0:
			break
		res[mejor] = true
		ocupadas += 1
	return res
