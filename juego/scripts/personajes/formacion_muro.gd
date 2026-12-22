class_name FormacionMuro
extends RefCounted
## Las reglas del muro de escudos (tarea t5-muro-escudos, tutorial 05 ⑬), sin motor: en qué estado está, por dónde va la
## línea de los escudos, qué puesto toca a cada uno, cuándo se rompe, cuándo se da por huido el caballero y dónde se le
## frena. Coordenadas del tramo 5 (x = este, z = sur). Quien la aplica es MuroEscudos.

enum Estado { ESPERA, AVANCE, FIRME, ROTO }

const X_TRES: Array[float] = [58.7, 60.0, 61.3]  ## puestos de los tres escudos
const X_DOS: Array[float] = [59.3, 60.7]  ## cuando caen uno, los otros dos cierran filas aquí
const X_GARGANTA := Vector2(56.75, 66.0)  ## a ras de suelo; al oeste queda la senda alta

var z_ini := 16.0
var z_fin := 21.5
var z_activar := 32.0
var vel_avance := 0.6  ## m/s
var t_golpes := 1.5  ## s golpeando los escudos, quietos, antes de echar a andar
var t_huida := 1.5  ## s fuera de la zona para darle por huido
var distancia_arqueros := 2.5  ## m por detrás de la línea
var margen_detras := 0.4  ## m por detrás de la línea para contar como «detrás»
var margen_tope := 0.45  ## m por delante de la línea en los que se frena al caballero

var estado := Estado.ESPERA
var linea := 16.0  ## z de los escudos
var t := 0.0  ## s en AVANCE
var _t_fuera := 0.0


## ESPERA → AVANCE cuando el caballero, en la zona, pasa de la línea de activación. Devuelve si acaba de activarse.
func activar(en_zona: bool, z_caballero: float) -> bool:
	if estado != Estado.ESPERA or not en_zona or z_caballero > z_activar:
		return false
	estado = Estado.AVANCE
	t = 0.0
	return true


func avanzar(delta: float) -> void:
	if estado != Estado.AVANCE:
		return
	t += delta
	if t < t_golpes:
		return
	linea = minf(linea + vel_avance * delta, z_fin)
	if linea >= z_fin:
		estado = Estado.FIRME


## Golpes de escudo que ya deberían haber sonado (tres, repartidos en «t_golpes»).
func golpes_dados() -> int:
	return 0 if estado == Estado.ESPERA else mini(int(t / (t_golpes / 3.0)) + 1, 3)


## Se rompe con un solo escudo, sin arqueros o con el caballero detrás. Devuelve si acaba de romperse.
func revisar(escudos: int, arqueros: int, detras: bool) -> bool:
	if estado == Estado.ROTO or not (escudos <= 1 or arqueros <= 0 or detras):
		return false
	estado = Estado.ROTO
	return true


## ¿Está el caballero detrás de la línea? Por la garganta y a ras de suelo: en la senda alta no cuenta.
func detras(p: Vector2) -> bool:
	return p.x > X_GARGANTA.x and p.x < X_GARGANTA.y and p.y > 7.0 and p.y < linea - margen_detras


## Con los tres en pie y en guardia no se cruza la línea desde el sur: la z en la que se queda el caballero (la suya si no le toca).
func tope(p: Vector2, escudos: int) -> float:
	if estado == Estado.ROTO or escudos < 3 or p.x <= X_GARGANTA.x or p.x >= X_GARGANTA.y:
		return p.y
	if p.y < linea - margen_detras or p.y >= linea + margen_tope:
		return p.y
	return linea + margen_tope


## La x de cada uno de los tres (según quién siga en pie). NAN: caído, o queda solo y ya no hay formación.
static func puestos_x(vivos: Array[bool]) -> Array[float]:
	var n := vivos.count(true)
	var xs: Array[float] = []
	var k := 0
	for i in vivos.size():
		if not vivos[i] or n < 2:
			xs.append(NAN)
		else:
			xs.append(X_TRES[i] if n == 3 else X_DOS[k])
			k += 1
	return xs


func z_arqueros() -> float:
	return linea - distancia_arqueros


## Cuenta el tiempo fuera de la zona. Devuelve true en el instante en que se le da por huido (solo si ya se habían activado).
func huida(delta: float, fuera: bool) -> bool:
	if not fuera or estado == Estado.ESPERA:
		_t_fuera = 0.0
		return false
	_t_fuera += delta
	if _t_fuera < t_huida:
		return false
	_t_fuera = 0.0
	return true


## Vuelven a su sitio: a ESPERA si quedan al menos dos escudos y un arquero; si no, cada uno por su cuenta.
func recomponer(escudos: int, arqueros: int) -> void:
	linea = z_ini
	t = 0.0
	_t_fuera = 0.0
	estado = Estado.ESPERA if escudos >= 2 and arqueros >= 1 else Estado.ROTO
