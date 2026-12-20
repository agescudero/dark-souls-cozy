extends "res://pruebas/prueba.gd"
## Regla de vida al cambiar de equipo (scripts/equipo/vida_por_equipo.gd): se conserva el daño, mínimo 1, sin trampa.


func _cambio(vida: int, antes: int, ahora: int, oculto := 0) -> Dictionary:
	return VidaPorEquipo.tras_cambio(vida, antes, ahora, oculto)


func prueba_vida_llena_sigue_llena() -> void:
	iguales(_cambio(4, 4, 3)["vida"], 3, "4/4 → 3/3")
	iguales(_cambio(3, 3, 4)["vida"], 4, "3/3 → 4/4")


func prueba_se_conserva_el_dano() -> void:
	iguales(_cambio(3, 4, 3)["vida"], 2, "3/4 (daño 1) → 2/3")
	iguales(_cambio(2, 3, 4)["vida"], 3, "2/3 (daño 1) → 3/4 (hoy daría 2/4)")


func prueba_nunca_baja_de_uno() -> void:
	iguales(_cambio(1, 4, 3)["vida"], 1, "1/4 (daño 3) → 1/3")
	iguales(_cambio(2, 4, 3)["vida"], 1, "2/4 (daño 2) → 1/3")


func prueba_alternar_no_cura() -> void:
	var a := _cambio(1, 4, 3)
	iguales(a["oculto"], 1, "el tope de 1 se traga un rombo de daño")
	var b := _cambio(a["vida"], 3, 4, a["oculto"])
	iguales(b["vida"], 1, "1/4 → 1/3 → 1/4: no se cura")
	iguales(b["oculto"], 0, "al volver a 4, la deuda ya está en la vida")
	var c := _cambio(2, 4, 3)
	var d := _cambio(c["vida"], 3, 4, c["oculto"])
	iguales(d["vida"], 2, "2/4 → 1/3 → 2/4")


func prueba_vida_llena_borra_la_deuda() -> void:
	iguales(_cambio(3, 3, 3, 2)["oculto"], 0, "con la vida llena no queda deuda")


func prueba_curarse_del_todo_borra_la_deuda() -> void:
	var a := _cambio(1, 4, 3)  # 1/3 con deuda 1
	iguales(_cambio(3, 3, 4, a["oculto"])["vida"], 4, "curado del todo (3/3), la deuda ya no cuenta: 4/4")
