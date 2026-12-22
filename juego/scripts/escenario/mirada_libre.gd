class_name MiradaLibre
extends RefCounted
## La vista libre del mirador (tarea `contemplar-libre`): la mirada de la cámara de vista, sobre raíles. Lógica pura (sin
## motor, con prueba unitaria): rumbo y cabeceo en grados (0° = norte, + = este / arriba), con inercia y topes blandos.
##
## La entrada (−1…1 por eje, x = derecha, y = arriba) fija una velocidad objetivo; la real se le acerca con
## `1 − exp(−respuesta·dt)`. Cerca de un tope la velocidad objetivo baja en proporción a la distancia que queda, con la
## ganancia de un sistema críticamente amortiguado (`respuesta / 4`): llega al tope sin rebotar ni golpearlo. El recorte
## duro de `actualizar()` solo protege de fotogramas enormes.
## Los límites de rumbo salen del arte (−120°…+75°) y del campo de visión: el borde del encuadre nunca sale del arte.

const MARGEN_ARTE := 2.0  ## grados de holgura entre el borde del encuadre y el del arte

var rumbo: float
var cabeceo: float
var vel_rumbo := 0.0  ## °/s
var vel_cabeceo := 0.0

var vel_max_rumbo := 35.0
var vel_max_cabeceo := 20.0
var respuesta := 8.0  ## 1/s: cuánto tarda la velocidad real en alcanzar la objetivo (≈ 1/respuesta)
var cabeceo_min := -14.0
var cabeceo_max := 8.0
var paralaje := 2.0  ## m de desplazamiento lateral entre un extremo y otro

var rumbo_min := MapaPanoramica.ARCO_DESDE
var rumbo_max := MapaPanoramica.ARCO_HASTA


func _init(rumbo_: float, cabeceo_: float) -> void:
	rumbo = rumbo_
	cabeceo = cabeceo_


## Semicampo horizontal (°) de una cámara de campo vertical `fov` y relación de aspecto `aspecto` (ancho / alto).
static func semicampo(fov: float, aspecto: float) -> float:
	return rad_to_deg(atan(tan(deg_to_rad(fov) * 0.5) * aspecto))


## Pone los límites de rumbo para que el encuadre (±`semi_campo`) no salga del arte. Si el campo no cabe, un solo punto: el centro.
func fijar_limites(semi_campo: float) -> void:
	var desde := MapaPanoramica.ARCO_DESDE + semi_campo + MARGEN_ARTE
	var hasta := MapaPanoramica.ARCO_HASTA - semi_campo - MARGEN_ARTE
	if desde > hasta:
		desde = (MapaPanoramica.ARCO_DESDE + MapaPanoramica.ARCO_HASTA) * 0.5
		hasta = desde
	rumbo_min = desde
	rumbo_max = hasta
	rumbo = clampf(rumbo, rumbo_min, rumbo_max)


## Avanza `dt` segundos con la entrada dada (x: derecha +, y: arriba +).
func actualizar(dt: float, entrada: Vector2) -> void:
	var e := entrada.limit_length(1.0)
	var r := _eje(rumbo, vel_rumbo, e.x, vel_max_rumbo, rumbo_min, rumbo_max, dt)
	rumbo = r.x
	vel_rumbo = r.y
	var c := _eje(cabeceo, vel_cabeceo, e.y, vel_max_cabeceo, cabeceo_min, cabeceo_max, dt)
	cabeceo = c.x
	vel_cabeceo = c.y


## Un eje: devuelve Vector2(posición, velocidad).
func _eje(pos: float, vel: float, entrada: float, vmax: float, minimo: float, maximo: float, dt: float) -> Vector2:
	var objetivo := entrada * vmax
	var ganancia := respuesta * 0.25  # °/s de velocidad máxima permitida por grado que queda al tope (amortiguación crítica)
	if objetivo > 0.0:
		objetivo = minf(objetivo, maxf(maximo - pos, 0.0) * ganancia)
	elif objetivo < 0.0:
		objetivo = maxf(objetivo, -maxf(pos - minimo, 0.0) * ganancia)
	vel += (objetivo - vel) * (1.0 - exp(-respuesta * dt))
	pos += vel * dt
	if pos > maximo:
		pos = maximo
		vel = minf(vel, 0.0)
	elif pos < minimo:
		pos = minimo
		vel = maxf(vel, 0.0)
	return Vector2(pos, vel)


## Desplazamiento lateral de la cámara (m en X): de −paralaje/2 en el extremo izquierdo a +paralaje/2 en el derecho.
func lateral() -> float:
	if rumbo_max <= rumbo_min:
		return 0.0
	return (GuionPanoramica.suave((rumbo - rumbo_min) / (rumbo_max - rumbo_min)) - 0.5) * paralaje
