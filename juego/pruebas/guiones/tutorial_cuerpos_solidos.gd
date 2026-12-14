extends "res://pruebas/piloto/piloto.gd"
## Cadáveres sólidos (tarea mecanica-memorial, CA1): los cuerpos de la compañía (tendidos, el de ② y los sentados: ④ y
## los de mas-mejoras-tutorial) y el aliado tendido de las ruinas no se atraviesan andando ni rodando; los esqueletos
## chocan con ellos (su máscara
## incluye el escenario). Para cada cuerpo, el caballero sale a 1,4 m por un lado y empuja hacia el otro: no pasa del
## centro. Las armas de ② se siguen recogiendo (lo prueba tutorial_inicio).

var nivel: NivelTutorial


func inicio() -> Vector3:
	return Vector3(12, MapaTutorial.altura_pisable(Vector2(12, 33)), 33)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()  # de pie y armado
	jugador._t_gracia = 999.0
	await _esperar(0.3)
	var cuerpos := get_tree().get_nodes_in_group(&"cuerpos")
	var esperados := 8 + MapaTutorial.SENTADOS.size()  # tendidos (con el de ②) y sentados
	_comprobar(cuerpos.size() == esperados, "tutorial_cuerpos_solidos: %d cuerpos en el tutorial" % esperados, "%d" % cuerpos.size())
	var sin_colision: Array[String] = []
	for c: Node in cuerpos:
		var cc := c as CuerpoCaido
		var col := cc.colision
		if not is_instance_valid(col) or col.collision_layer != Capas.ESCENARIO:
			sin_colision.append(String(cc.get_parent().name))
	_comprobar(sin_colision.is_empty(), "tutorial_cuerpos_solidos: cada cuerpo tiene su colisión de escenario",
			"sin ella: %s" % [sin_colision])
	# Andando y rodando contra varios cuerpos (tendidos de lado y de punta, y dos sentados).
	# (De punta, el de ② no: a 0,6 m tiene el asiento 1, que desvía al caballero y le hace rodearlo.)
	for nombre: String in ["Cuerpo1", "Cuerpo3", "Cuerpo2", "CuerpoArmas", "CaballeroSentado", "SentadoCurva"]:
		var cc := nivel.campamento.get_node(NodePath("Objetos/%s/Cuerpo" % nombre)) as CuerpoCaido
		await _empujar(cc.colision, cc.global_basis.x, nombre + " de lado, andando", false)
		if nombre != "CuerpoArmas":
			await _empujar(cc.colision, cc.global_basis.z, nombre + " de punta, andando", false)
	var c4 := nivel.campamento.get_node(^"Objetos/Cuerpo4/Cuerpo") as CuerpoCaido
	await _empujar(c4.colision, c4.global_basis.x, "Cuerpo4 de lado, rodando", true)
	var esq := load("res://escenas/esqueleto.tscn") as PackedScene
	var e := esq.instantiate() as Esqueleto
	_comprobar((e.collision_mask & Capas.ESCENARIO) != 0, "tutorial_cuerpos_solidos: los esqueletos chocan con ellos")
	e.free()
	# El aliado tendido (la cinemática ya vista: SecuenciaRuinas._ya_vista).
	var ruinas := nivel.ruinas
	ruinas._ya_vista()
	await _esperar(0.5)
	_comprobar(is_instance_valid(ruinas.aliado.cuerpo_solido), "tutorial_cuerpos_solidos: el aliado tendido es sólido")
	if is_instance_valid(ruinas.aliado.cuerpo_solido):
		var col := ruinas.aliado.cuerpo_solido
		var forma := (col.get_child(0) as CollisionShape3D).shape as BoxShape3D
		_comprobar(forma.size.z > 0.8 and forma.size.x < 0.8 and forma.size.y <= CuerpoCaido.ALTO_TENDIDO + 0.01,
				"tutorial_cuerpos_solidos: la caja del aliado tiene su silueta tendida", "%s" % forma.size)
		var b := ruinas.b
		if is_instance_valid(b):
			b.global_position += Vector3(30, 0, 0)  # que B no se meta por medio
			b.set_physics_process(false)
		await _empujar(col, col.global_basis.x, "el aliado de lado, andando", false)
	_terminar()


## Coloca al caballero a 1,4 m del centro de «col» por el lado −«eje» y le hace avanzar hacia el otro lado 1,6 s.
## No debe pasar del centro (proyección sobre el eje < 0).
func _empujar(col: StaticBody3D, eje: Vector3, que: String, rodando: bool) -> void:
	var centro := col.global_position
	var e := Vector3(eje.x, 0, eje.z).normalized()
	var p := centro - e * 1.4
	_colocar(Vector3(p.x, MapaTutorial.altura_pisable(Vector2(p.x, p.z)) + 0.05, p.z))
	await _esperar(0.3)
	if rodando:
		await _rodar_hacia(e)
	else:
		_mover(e)
		await _esperar(1.6)
		_mover(Vector3.ZERO)
	var avance := (jugador.global_position - centro).dot(e)
	var forma := (col.get_child(0) as CollisionShape3D).shape as BoxShape3D
	var lateral := (jugador.global_position - centro) - e * avance
	_comprobar(avance < -0.1, "tutorial_cuerpos_solidos: %s, no lo atraviesa" % que,
			"%.2f m del centro, %.2f de lado; caja %s" % [avance, Vector3(lateral.x, 0, lateral.z).length(), forma.size])
