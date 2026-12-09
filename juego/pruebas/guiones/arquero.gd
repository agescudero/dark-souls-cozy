extends "res://pruebas/piloto/piloto.gd"
## Arquero: cruza a la mitad del fondo, se deja clavar una flecha y luego para otras con el escudo.


func guion() -> void:
	Controles.forzado = true
	for n: NodePath in [^"Esqueleto", ^"Esqueleto2", ^"Esqueleto3"]:
		_apartar(get_parent().get_node(n) as Enemigo)
	var arq := get_parent().get_node(^"Arquero") as Arquero
	await _esperar(0.5)
	await _ir_a(Vector3(0.0, 0, 0.6))
	await _saltar_a(Vector3(0.0, 0, -5.0), 3.5)
	await _pulsar(&"fijar")
	await _esperar(0.2)
	# 1. Sin escudo: una flecha se clava en el caballero
	var vida := jugador.vida
	var t := 0.0
	while jugador.vida == vida and t < 5.0:
		await _esperar(0.1)
		t += 0.1
	await _foto("flecha_clavada")
	_comprobar(jugador.vida == vida - 1, "arquero: sin escudo, la flecha hiere", "vida %d → %d" % [vida, jugador.vida])
	await _esperar(0.6)
	await _foto("flecha_clavada_2")
	var vida_escudo := jugador.vida
	# 2. Con el escudo hacia el arquero: las flechas se paran (clavadas en el escudo o rotas al suelo)
	Input.action_press(&"defender")
	for i in 3:
		await _esperar(1.0)
		await _foto("bloqueo_%d" % i)
		await _esperar(1.0)
	await _foto("bloqueos")
	_comprobar(jugador.vida == vida_escudo, "arquero: el escudo para las flechas", "vida %d → %d" % [vida_escudo, jugador.vida])
	Input.action_release(&"defender")
	# 3. Fuera de rango (vuelve a la mitad de la entrada): deja de disparar
	await _esperar(0.5)
	Controles.forzado = false
	print("arquero: vida %d -> %d" % [vida, jugador.vida], ", fijado: ", jugador.fijado == arq)
	_comprobar(jugador.fijado == arq, "arquero: se le puede fijar")
	_terminar()
