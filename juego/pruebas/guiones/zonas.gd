extends "res://pruebas/piloto/piloto.gd"
## Zonas: el caballero empieza en la zona de inicio (sin enemigos), los pasillos se pueden recorrer y los
## enemigos no le siguen por ellos (ni los esqueletos de las ruinas ni los de la arena; los magos dejan de
## disparar). Recorre las cuatro zonas y saca una foto de cada una.


func inicio() -> Vector3:
	return Vector3(0, 0, 13)


func guion() -> void:
	Controles.forzado = true
	var nivel := get_parent()
	await _esperar(0.8)
	# 1. Inicio: aquí empieza la escena de verdad (no solo este guion) y no hay enemigos
	# (se lee del SceneState, sin instanciar: instanciar otra demo entera y tirarla favorecía el cierre brusco del
	# motor al apagarse en --headless; ver juego/pruebas/LEEME.md)
	var inicio_escena := _posicion_en_escena("res://escenas/demo.tscn", ^"Jugador")
	_comprobar(Nivel.zona_en(inicio_escena) == &"inicio", "zonas: la escena empieza en la zona de inicio",
			"empieza en %s (%s)" % [inicio_escena, Nivel.zona_en(inicio_escena)])
	var enemigos_inicio := 0
	for e: Node in get_tree().get_nodes_in_group(&"enemigos"):
		if Nivel.zona_en((e as Node3D).global_position) == &"inicio":
			enemigos_inicio += 1
	_comprobar(enemigos_inicio == 0, "zonas: no hay enemigos en la zona de inicio", "%d" % enemigos_inicio)
	await _foto("inicio")
	# 2. Por el pasillo hasta las ruinas
	await _ir_a(Vector3(0, 0, 8.0), 0.2, 4.0)
	_comprobar(Nivel.zona_en(jugador.global_position) == &"", "zonas: el pasillo no es de ninguna zona")
	await _ir_a(Vector3(0, 0, 4.6), 0.2, 4.0)
	_comprobar(Nivel.zona_en(jugador.global_position) == &"ruinas", "zonas: el pasillo lleva a las ruinas",
			str(jugador.global_position))
	# 3. Un esqueleto de las ruinas persigue, pero no entra en el pasillo
	var e := nivel.get_node(^"Esqueleto") as Esqueleto
	for otro: Node in [nivel.get_node(^"Esqueleto2"), nivel.get_node(^"Esqueleto3"), nivel.get_node(^"Arquero")]:
		_apartar(otro as Enemigo)
	e.ataca = false
	jugador._t_gracia = 999.0
	await _esperar(1.5)
	_comprobar(e.estado == Enemigo.Estado.PERSEGUIR or e.estado == Enemigo.Estado.ACECHO,
			"zonas: (preparación) el esqueleto le persigue en las ruinas", Enemigo.Estado.keys()[e.estado])
	await _ir_a(Vector3(0, 0, 8.6), 0.2, 4.0)
	var z_max := e.global_position.z
	for i in 150:
		z_max = maxf(z_max, e.global_position.z)
		await get_tree().physics_frame
	await _foto("pasillo_esqueleto_se_queda")
	print("zonas: esqueleto de las ruinas: z máxima %.2f (la boca del pasillo está en z 6), estado %s" % [z_max,
			Enemigo.Estado.keys()[e.estado]])
	_comprobar(z_max < 6.0, "zonas: el esqueleto de las ruinas no entra en el pasillo", "llegó a z %.2f" % z_max)
	_comprobar(e.estado == Enemigo.Estado.REPOSO, "zonas: con el caballero en el pasillo, deja de perseguir",
			Enemigo.Estado.keys()[e.estado])
	# 4. Aldea
	_colocar(Vector3(-1.5, 0, -15.0))
	await _ir_a(Vector3(-1.5, 0, -18.0), 0.2, 4.0)
	_comprobar(Nivel.zona_en(jugador.global_position) == &"aldea", "zonas: el pasillo de las ruinas lleva a la aldea")
	await _esperar(0.6)
	await _foto("aldea")
	# 5. Arena: los esqueletos sin escudo persiguen dentro, pero no por el pasillo; los magos solo disparan dentro
	_colocar(Vector3(0, 0, -30.0))
	await _esperar(0.3)
	var arena := nivel.get_node(^"Arena")
	var magos: Array[EsqueletoMago] = []
	var sin_escudo: Array[Esqueleto] = []
	for n: Node in arena.get_children():
		if n is EsqueletoMago:
			magos.append(n as EsqueletoMago)
		elif n is Esqueleto:
			(n as Esqueleto).ataca = false
			sin_escudo.append(n as Esqueleto)
	_comprobar(magos.size() == 2 and sin_escudo.size() == 5, "zonas: en la arena hay 2 magos y 5 esqueletos sin escudo",
			"%d y %d" % [magos.size(), sin_escudo.size()])
	_comprobar(not magos[0].a_tiro() and not magos[1].a_tiro(), "zonas: desde el pasillo, los magos no le tienen a tiro")
	await _ir_a(Vector3(0, 0, -33.6), 0.2, 4.0)
	_comprobar(magos[0].a_tiro(), "zonas: dentro de la arena, los magos le tienen a tiro")
	await _esperar(1.2)
	await _foto("arena")
	var persiguen := 0
	for s in sin_escudo:
		if s.estado == Enemigo.Estado.PERSEGUIR or s.estado == Enemigo.Estado.ACECHO:
			persiguen += 1
	_comprobar(persiguen > 0, "zonas: (preparación) los esqueletos de la arena le persiguen", "%d" % persiguen)
	await _ir_a(Vector3(0, 0, -30.0), 0.2, 4.0)
	var z_arena := -99.0
	for i in 150:
		for s in sin_escudo:
			z_arena = maxf(z_arena, s.global_position.z)
		await get_tree().physics_frame
	_comprobar(z_arena < -32.0, "zonas: los esqueletos de la arena no entran en el pasillo", "llegaron a z %.2f" % z_arena)
	_terminar()


## Posición con que un nodo hijo directo de la raíz empieza en una escena, leída sin instanciarla.
static func _posicion_en_escena(ruta: String, nodo: NodePath) -> Vector3:
	var estado := (load(ruta) as PackedScene).get_state()
	for i in estado.get_node_count():
		if estado.get_node_path(i) == NodePath("./" + str(nodo)):
			for p in estado.get_node_property_count(i):
				if estado.get_node_property_name(i, p) == &"transform":
					return (estado.get_node_property_value(i, p) as Transform3D).origin
	return Vector3.INF
