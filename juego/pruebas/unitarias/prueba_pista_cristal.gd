extends "res://pruebas/prueba.gd"
## PistaCristal (tarea t3-cristal-pila, CA8): la cuenta de 30 s de la cámara de la llama solo avanza con el caballero dentro de la cámara y
## sin pisar un ConjuntoArcano; toca una sola vez (`t4_atuendo` sin cambio de atuendo previo, `t4_fijar` con él) y se cancela al romper el cristal.


func _correr(p: PistaCristal, segundos: float, en_camara := true, arcano := false, roto := false, cambio := false) -> StringName:
	var que: StringName = &""
	var t := 0.0
	while t < segundos and que == &"":
		que = p.avanzar(0.1, en_camara, arcano, roto, cambio)
		t += 0.1
	return que


func prueba_toca_a_los_30_s() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 29.0) == &"", "a los 29 s aún no toca")
	comprobar(_correr(p, 2.0) == PistaCristal.PISTA_ATUENDO, "a los 30 s toca `t4_atuendo` (sin cambio de atuendo)")


func prueba_con_cambio_toca_fijar() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 31.0, true, false, false, true) == PistaCristal.PISTA_FIJAR, "con un cambio de atuendo ya hecho toca `t4_fijar`")


func prueba_una_sola_vez() -> void:
	var p := PistaCristal.new()
	_correr(p, 31.0)
	comprobar(p.dada, "queda anotada")
	comprobar(_correr(p, 120.0) == &"", "no vuelve a tocar")


func prueba_solo_cuenta_dentro_de_la_camara() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 100.0, false) == &"", "fuera de la cámara no avanza")
	casi(p.transcurrido, 0.0, "la cuenta sigue en 0")
	comprobar(_correr(p, 29.0) == &"", "dentro, a los 29 s no toca")
	comprobar(_correr(p, 2.0) == PistaCristal.PISTA_ATUENDO, "y a los 30 s dentro, sí")


func prueba_sobre_un_conjunto_arcano_se_para() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 25.0) == &"", "25 s dentro")
	comprobar(_correr(p, 100.0, true, true) == &"", "sobre suelo arcano la cuenta se para (puente, oratorio)")
	comprobar(p.transcurrido < 26.0, "y no avanza", str(p.transcurrido))
	comprobar(_correr(p, 6.0) == PistaCristal.PISTA_ATUENDO, "al volver, quedan 5 s")


func prueba_con_el_cristal_roto_no_toca() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 100.0, true, false, true) == &"", "con el cristal roto no toca")
	comprobar(not p.dada, "y no queda dada")


func prueba_reiniciar() -> void:
	var p := PistaCristal.new()
	_correr(p, 31.0)
	p.reiniciar()
	comprobar(not p.dada and p.transcurrido == 0.0, "reiniciar la deja a cero")
	comprobar(_correr(p, 31.0) == PistaCristal.PISTA_ATUENDO, "y toca otra vez")


func prueba_gancho_de_los_arcanos() -> void:
	var arbol := Engine.get_main_loop() as SceneTree
	var raiz := Node3D.new()
	arbol.root.add_child(raiz)
	comprobar(not PistaCristal.pisa_arcano(arbol, raiz), "sin ConjuntoArcano en el grupo, nunca para la cuenta")
	var falso := FalsoArcano.new()
	falso.add_to_group(&"arcanos")
	arbol.root.add_child(falso)
	comprobar(not PistaCristal.pisa_arcano(arbol, raiz), "un conjunto que dice «no lo pisa» no la para")
	falso.pisado = true
	comprobar(PistaCristal.pisa_arcano(arbol, raiz), "uno que dice «lo pisa» sí")
	falso.free()
	raiz.free()


## Un conjunto arcano de mentira: solo lo que la pista le pregunta.
class FalsoArcano extends Node:
	var pisado := false

	func pisa(_quien: Node3D) -> bool:
		return pisado
