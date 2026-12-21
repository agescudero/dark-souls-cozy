class_name BloqueosCamara
extends Node
## Los dos bloqueos suaves de la cámara de la llama (tutorial 04, ③; tarea t3-cristal-pila): líneas de x = 18 a 22 en z = 10,9 (salida) y z = 25,7
## (entrada), con el paso atrás guionizado de `t3-derrota-sombrero` (un empuje físico se suma a la marcha y no devolvía a quien mantenía
## el stick; el caballero da él solo unos pasos). Solo saltan al **cruzar la línea hacia fuera** (así quien llega desde el memorial de K por la
## entrada abierta entra sin problema). Tres conductas, según `EstadoJuego`:
##   antes del sombrero            aviso `t3_bloqueo_salida` (3 s) y paso atrás;
##   sombrero hecho, cristal entero  paso atrás sin texto; el cristal late fuerte y su zumbido crece (como mucho cada 5 s);
##   cristal roto                  desactivados.
## Empiezan a valer cuando el sombrero cae (`DerrotaMago.sombrero_listo`).

@export var t_aviso := 3.0  ## s que dura el aviso (y mínimo entre dos)
@export var t_pendiente := 5.0  ## s mínimos entre dos reacciones del cristal
@export var paso := 1.2  ## m que el caballero retrocede solo
@export var latidos_fuertes := 2  ## latidos fuertes del cristal en la reacción

var derrota: DerrotaMago
var bloqueos := 0  ## veces que ha saltado el aviso del sombrero (lo cuenta el piloto)
var reacciones := 0  ## veces que ha reaccionado el cristal (lo cuenta el piloto)
var pasos := 0  ## pasos atrás dados, con o sin texto (lo cuenta el piloto)

var _t_aviso := 0.0
var _t_pendiente := 0.0
var _en_paso := false
var _antes: Array[float] = [NAN, NAN]  ## z local anterior del caballero, por línea


## ¿Valen los bloqueos ahora?
func activos() -> bool:
	return derrota != null and derrota.sombrero_listo and EstadoJuego.mago_negro_vencido and not EstadoJuego.cristal_pila_roto


func _physics_process(delta: float) -> void:
	_t_aviso = maxf(_t_aviso - delta, 0.0)
	_t_pendiente = maxf(_t_pendiente - delta, 0.0)
	var combate := derrota.combate
	var j := combate.jugador
	if not activos() or not j or not j.esta_vivo() or not j.con_control() or _en_paso or derrota.inspeccion.en_ritual:
		_antes = [NAN, NAN]
		return
	var local := combate.to_local(j.global_position)
	var lineas := [[MapaCamara.BLOQUEO_SALIDA_A, MapaCamara.BLOQUEO_SALIDA_B, -1.0], [MapaCamara.BLOQUEO_ENTRADA_A, MapaCamara.BLOQUEO_ENTRADA_B, 1.0]]
	for i in lineas.size():
		var a: Vector2 = lineas[i][0]
		var b: Vector2 = lineas[i][1]
		var hacia_fuera: float = lineas[i][2]  # -1: la salida está al norte (z menor); +1: la entrada está al sur
		var antes := _antes[i]
		_antes[i] = local.z
		if is_nan(antes) or local.x < a.x or local.x > b.x:
			continue
		var cruza := (antes - a.y) * hacia_fuera < 0.0 and (local.z - a.y) * hacia_fuera >= 0.0
		if cruza:
			_saltar(j, -hacia_fuera)
			return


func _saltar(j: Jugador, sentido: float) -> void:
	pasos += 1
	if not EstadoJuego.sombrero_inspeccionado:
		if _t_aviso <= 0.0:
			_t_aviso = t_aviso
			bloqueos += 1
			if derrota.combate.interfaz:
				derrota.combate.interfaz.mostrar_aviso(tr(&"t3_bloqueo_salida"), t_aviso)
	elif _t_pendiente <= 0.0:
		_t_pendiente = t_pendiente
		reacciones += 1
		var c := derrota.cristal_pila.cristal
		if is_instance_valid(c):
			c.latir_fuerte(latidos_fuertes)
	_paso_atras(j, sentido)


## El «empujón» hacia atrás: se quita el control un instante y el caballero da él solo unos pasos hacia dentro de la sala.
func _paso_atras(j: Jugador, sentido: float) -> void:
	_en_paso = true
	j.guion.caminar_a(j.global_position + Vector3(0, 0, paso * sentido))
	var t := 0.0
	while t < 1.5 and not j.guion.en_destino() and not derrota.inspeccion.en_ritual:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	if not derrota.inspeccion.en_ritual and is_instance_valid(j) and j.esta_vivo():
		j.guion.soltar()
		j.devolver_control()
	_en_paso = false
