extends "res://pruebas/piloto/piloto.gd"
## Aldea: con la coraza, un aldeano hace la reverencia al acercarse (radio 3) y vuelve a lo suyo, una vez por
## encuentro; con la túnica, se asusta. Al primer golpe se vuelve hostil y huye (y los vecinos cercanos también);
## con 2 golpes muere y el cuerpo se queda en el suelo.
## (Sin oficios: a todos se les quita el perfil. Los oficios, las charlas y los puestos van en el guion «poblado».)


func inicio() -> Vector3:
	return Vector3(-1.5, 0, -15.0)  # en el pasillo, lejos de los aldeanos


func guion() -> void:
	Controles.forzado = true
	var aldeanos := get_parent().get_node(^"Aldeanos")
	for n: Node in aldeanos.get_children():  # esta prueba es de las reacciones: sin oficios que los muevan (ver guion «poblado»)
		(n as Aldeano).perfil = null
	var a := aldeanos.get_node(^"Granjero19") as Aldeano
	var vecina := aldeanos.get_node(^"Nino9") as Aldeano
	var lejano := aldeanos.get_node(^"Lenador21") as Aldeano
	_comprobar(aldeanos.get_child_count() == 21, "aldea: hay veintiún vecinos", "%d" % aldeanos.get_child_count())
	_comprobar(not a.is_in_group(&"enemigos"), "aldea: los aldeanos no son enemigos (no se les fija)")
	# Que no pasee mientras se prueba: se le fija el sitio
	a.radio_paseo = 0.01
	a._destino = a.global_position
	await _esperar(0.5)
	var r := Medidas.radio(Aldeano.RADIO_SALUDO)
	# 1. Con la coraza: reverencia al entrar en el radio 3
	var junto := a.global_position + Vector3(0.0, 0, 1.0)
	var lejos := a.global_position + Vector3(0.0, 0, r + 1.5)
	await _ir_a(lejos, 0.2, 3.0)
	_comprobar(a.estado == Aldeano.Estado.RUTINA, "aldea: (preparación) lejos, sigue con su rutina")
	await _ir_a(junto, 0.2, 3.0)
	await _esperar(0.5)
	await _foto("reverencia")
	_comprobar(a.estado == Aldeano.Estado.REVERENCIA and a.anim.accion == &"reverencia",
			"aldea: con la coraza, al acercarse hace la reverencia", Aldeano.Estado.keys()[a.estado])
	await _esperar(2.0)
	_comprobar(a.estado == Aldeano.Estado.RUTINA, "aldea: tras la reverencia vuelve a su rutina",
			Aldeano.Estado.keys()[a.estado])
	await _esperar(1.0)
	_comprobar(a.estado == Aldeano.Estado.RUTINA, "aldea: quedándose a su lado, no repite la reverencia")
	# Alejarse y volver en mitad de la reverencia es un encuentro nuevo: al acabarla, saluda otra vez. (Antes el
	# aldeano solo miraba la distancia en su rutina y no se enteraba de que el caballero se había ido.)
	var reverencias := [0]
	var contar := func() -> void:
		var previo := a.estado
		while true:
			await get_tree().physics_frame
			if not is_instance_valid(a):
				return
			if a.estado == Aldeano.Estado.REVERENCIA and previo != Aldeano.Estado.REVERENCIA:
				reverencias[0] += 1
			previo = a.estado
	await _ir_a(lejos, 0.2, 3.0)
	contar.call()
	await _ir_a(junto, 0.2, 3.0)
	await _esperar(0.1)
	await _ir_a(lejos, 0.2, 3.0)
	await _ir_a(junto, 0.2, 3.0)
	await _esperar(1.5)
	_comprobar(reverencias[0] == 2, "aldea: alejarse y volver durante la reverencia cuenta como un encuentro nuevo",
			"%d reverencias" % reverencias[0])
	await _esperar(1.0)
	# 2. Con la túnica: susto
	await _ir_a(lejos, 0.2, 3.0)
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	await _esperar(0.3)
	await _ir_a(junto, 0.2, 3.0)
	await _esperar(0.45)
	await _foto("susto")
	_comprobar(a.estado == Aldeano.Estado.SUSTO and a.anim.accion == &"asustarse",
			"aldea: con la túnica, al acercarse se asusta", Aldeano.Estado.keys()[a.estado])
	await _esperar(2.0)
	_comprobar(a.estado == Aldeano.Estado.RUTINA, "aldea: tras el susto vuelve a su rutina", Aldeano.Estado.keys()[a.estado])
	# 3. Un golpe: hostil y huye; la vecina también se entera, el lejano no
	jugador.equipar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	await _esperar(0.3)
	# La aldea es zona poblada: si las armas van guardadas, hay que sacarlas antes de pegar (ver guion «funda»).
	await _sacar_armas()
	var antes := a.global_position.distance_to(jugador.global_position)
	await _atacar_hacia(a.global_position, 1)
	await _esperar(0.2)
	_comprobar(a.vida == 1 and a.hostil, "aldea: un espadazo le quita 1 y le vuelve hostil", "vida %d, hostil %s" % [a.vida, a.hostil])
	_comprobar(vecina.hostil and not lejano.hostil, "aldea: la vecina cercana también se vuelve hostil; el lejano no",
			"vecina %s, lejano %s" % [vecina.hostil, lejano.hostil])
	await _esperar(1.3)
	var despues := a.global_position.distance_to(jugador.global_position)
	await _foto("huye")
	print("aldea: distancia al caballero %.2f → %.2f m, estado %s" % [antes, despues, Aldeano.Estado.keys()[a.estado]])
	_comprobar(despues > antes + 1.0, "aldea: herido, huye del caballero", "%.2f → %.2f m" % [antes, despues])
	_comprobar(Nivel.zona_en(a.global_position) == &"aldea", "aldea: huyendo no sale de la aldea")
	# Ya no saluda: acercarse con la coraza le hace huir
	await _ir_a(a.global_position + (jugador.global_position - a.global_position).normalized() * 1.0, 0.3, 3.0)
	await _esperar(0.2)
	_comprobar(a.estado == Aldeano.Estado.HUIDA, "aldea: hostil, ya no hace la reverencia: huye",
			Aldeano.Estado.keys()[a.estado])
	# 4. Segundo golpe: muere y el cuerpo se queda
	a.recibir_golpe(Golpe.new(jugador.global_position, 1.0, 1))
	await _esperar(3.0)
	await _foto("muerto")
	_comprobar(is_instance_valid(a) and a.is_inside_tree() and a.estado == Aldeano.Estado.MUERTO and a.visible,
			"aldea: con 2 golpes muere y el cuerpo se queda en el suelo")
	_comprobar(a.collision_layer == 0 and a.recibir_golpe(Golpe.new(jugador.global_position)) == Golpe.ESQUIVADO,
			"aldea: el cuerpo ya no estorba ni recibe golpes")
	await _oro_en_la_aldea()
	_terminar()


## Contador de oro en zona poblada (tarea mas-mejoras-tutorial, CA9): con 0, oculto; con oro, visible mientras se
## está en la aldea (aunque hayan pasado los 3 s del cambio); fuera, se esconde.
func _oro_en_la_aldea() -> void:
	var oro := (get_tree().get_first_node_in_group(&"interfaz") as Interfaz).contador_oro()
	var nivel := get_tree().get_first_node_in_group(&"nivel") as Nivel
	_comprobar(nivel.zona_poblada_en(jugador.global_position), "aldea: (preparación) el caballero está en la aldea")
	EstadoJuego.oro = 0
	await _esperar(0.6)
	_comprobar(not oro.visible, "aldea: con 0 de oro, el contador no sale en la aldea")
	EstadoJuego.sumar_oro(3)
	await _esperar(4.0)
	_comprobar(oro.texto() == "3" and oro.bajada() < 1.0, "aldea: con oro, el contador se ve en la aldea", oro.texto())
	_colocar(inicio())
	await _esperar(1.0)
	_comprobar(not nivel.zona_poblada_en(jugador.global_position) and not oro.visible,
			"aldea: al salir de la aldea, el contador se esconde")
	EstadoJuego.oro = 0
