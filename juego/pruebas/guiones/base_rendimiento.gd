extends "res://pruebas/piloto/medidor.gd"
## Medición base de rendimiento, puntos de la demo (manual): «aldea» y «poblado_rume». Ver piloto/medidor.gd.
## La tanda entera se lanza con rendimiento.bat (raíz del repo).

const ALDEA := Vector3(0.0, 0, -21.0)
const PLAZA_RUME := Vector3(-11.0, 0, 15.4)


func inicio() -> Vector3:
	return ALDEA


func puntos() -> Dictionary:
	return {"aldea": _aldea, "poblado_rume": _poblado_rume}


func _aldea() -> void:
	_colocar(ALDEA)
	jugador.camara.forzar_nivel(CamaraIso.Zoom.NORMAL)
	var vecinos := get_parent().get_node(^"Aldeanos")
	await medir("aldea", 30.0, func() -> bool: return vecinos.get_child_count() == 21)


func _poblado_rume() -> void:
	_colocar(PLAZA_RUME)
	jugador.camara.forzar_nivel(CamaraIso.Zoom.NORMAL)
	await medir("poblado_rume", 10.0, func() -> bool: return jugador.zona_en(jugador.global_position) == &"poblado_rume")
