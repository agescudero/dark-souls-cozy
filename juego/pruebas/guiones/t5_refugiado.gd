extends "res://pruebas/piloto/piloto.gd"
## El refugiado del árbol hueco (tarea t5-refugiado): tiembla y solloza tras su zarza, ni la espada ni el fuego le
## hacen nada, sin esperanza no se mueve; con ella la recibe, da las gracias, se va al norte y desaparece. Tras morir:
## si no se le ayudó, vuelven la zarza y él; si se le ayudó, ni está ni vuelve su zarza. Con --capturas, fotos.

const BOCA := Vector2(77.5, 43.7)  ## delante de la boca del árbol

var nivel: NivelTutorial
var _sonados: Array[StringName] = []


func inicio() -> Vector3:
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	return _mundo(Vector2(68, 44))


func _mundo(p: Vector2, y := MapaDescenso.ALTURA_ZARZAL) -> Vector3:
	return Vector3(p.x + MapaDescenso.DESPLAZAMIENTO.x, y, p.y + MapaDescenso.DESPLAZAMIENTO.z)


func guion() -> void:
	Controles.forzado = true
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	nivel.descenso.fin.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.descenso.zarzal.distancia_alzar = 0.0
	Sonidos.reproducido.connect(func(e: StringName) -> void: _sonados.append(e))
	_restaurar_eventos(&"interactuar")
	EstadoJuego.reiniciar_partida()
	jugador.equipo.obtener(Equipo.ESPADA)
	jugador.equipar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	await _esperar(0.6)
	await _sacar_armas()
	await _escondido()
	await _sin_esperanza()
	await _morir_sin_ayudarle()
	await _ayudarle()
	await _despues()
	_terminar()


func _refugiado() -> Refugiado:
	var r := nivel.descenso.refugio.refugiado
	return r if is_instance_valid(r) else null


func _rincon() -> Zarza:
	return nivel.descenso.zarzal.zarzas[2]


## Quema su zarza y entra andando hasta la boca del árbol.
func _entrar() -> void:
	_colocar(_mundo(Vector2(68, 44)))
	await _esperar(0.3)
	_rincon().prender()
	await _esperar(1.8)
	await _ir_a(_mundo(Vector2(73.8, 43.3)), 0.3, 5.0)
	await _ir_a(_mundo(Vector2(75.8, 44.3)), 0.3, 4.0)
	await _ir_a(_mundo(BOCA), 0.25, 4.0)
	await _mirar_a(_mundo(MapaDescenso.REFUGIADO))
	await _esperar(0.3)


func _interfaz() -> Interfaz:
	return get_tree().get_first_node_in_group(&"interfaz") as Interfaz


func _escondido() -> void:
	var r := _refugiado()
	_comprobar(r != null and r.anim.accion == &"asustarse" and not r.has_method(&"recibir_golpe"),
			"t5_refugiado: está en el árbol, asustado y no es golpeable")
	_comprobar(r.sollozo != null and r.sollozo.playing, "t5_refugiado: solloza")
	var vivos: Array[String] = []  # la ropa de fugitivo, apagada en la tela y en las piezas unidas
	for mi: MeshInstance3D in r.modelo.find_children("*", "MeshInstance3D", true, false):
		if mi.name != Refugiado.Union.SOMBRA and mi.mesh.surface_get_material(0).resource_name == "ropa" \
				and mi.get_surface_override_material(0) == null:
			vivos.append(String(mi.name))
	_comprobar(vivos.is_empty(), "t5_refugiado: lleva la ropa apagada", ", ".join(vivos))
	var fotogramas: Array[float] = []
	for i in 8:
		await _esperar(0.25)
		fotogramas.append(r.anim.fotograma())
	_comprobar(fotogramas.all(func(f: float) -> bool: return f >= 8.5 and f <= 24.0),
			"t5_refugiado: tiembla sin parar, sin volver al reposo", str(fotogramas))
	await _entrar()
	var d := jugador.global_position.distance_to(r.global_position)
	_comprobar(d < r.interactuable.radio, "t5_refugiado: quemada la zarza se llega hasta él", "%.2f m" % d)
	await _foto("refugiado_escondido")
	_colocar(_mundo(Vector2(75, 41)))
	await _esperar(0.3)
	await _ir_a(_mundo(MapaDescenso.REFUGIADO), 0.2, 2.5)
	var hueco := jugador.global_position.distance_to(_mundo(MapaDescenso.ARBOL_HUECO))
	_comprobar(hueco > 1.1, "t5_refugiado: por detrás, el tronco no se atraviesa", "a %.2f m del centro" % hueco)
	_colocar(_mundo(BOCA))
	await _mirar_a(r.global_position)
	var sitio := r.global_position
	await _atacar_hacia(r.global_position, 1)
	var bola := BolaFuego.new()
	nivel.get_parent().add_child(bola)
	bola.lanzar_hostil(r.global_position + Vector3(0.3, 1.6, 0.8), Vector3(-0.15, -0.6, -0.4), null)
	await _esperar(0.8)
	_comprobar(_refugiado() == r and r.global_position.is_equal_approx(sitio) and r.estado == Refugiado.Estado.ESCONDIDO,
			"t5_refugiado: ni la espada ni el fuego le hacen nada")


func _sin_esperanza() -> void:
	jugador.vida = jugador.vida_max()
	_colocar(_mundo(BOCA))
	await _mirar_a(_mundo(MapaDescenso.REFUGIADO))
	await _esperar(1.0)
	_sonados.clear()
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar(0.3)
	var r := _refugiado()
	_comprobar(_sonados.has(&"curar_no") and r.estado == Refugiado.Estado.ESCONDIDO and not EstadoJuego.refugiado_descenso,
			"t5_refugiado: sin esperanza, «toc» y no se mueve", str(_sonados))
	_comprobar(tr(&"t5_refugiado_miedo") != "t5_refugiado_miedo"
			and tr(&"t5_refugiado_miedo") in _interfaz().mensajes().narrativo_visible(),
			"t5_refugiado: y sale «demasiado asustado»", _interfaz().mensajes().narrativo_visible())


func _morir_sin_ayudarle() -> void:
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.4)
	_comprobar(_rincon().estado == Zarza.Estado.SECA and _refugiado() != null
			and _refugiado().estado == Refugiado.Estado.ESCONDIDO,
			"t5_refugiado: tras morir sin ayudarle, vuelven la zarza y él")


func _ayudarle() -> void:
	nivel.descenso.zarzal.zarzas[0].prender()
	await _entrar()
	EstadoJuego.sumar_esperanza(2)
	var r := _refugiado()
	_sonados.clear()
	await _boton_mando(JOY_BUTTON_Y)
	await _boton_mando(JOY_BUTTON_Y)
	await _esperar(0.35)
	_comprobar(EstadoJuego.esperanza == 1 and EstadoJuego.refugiado_descenso,
			"t5_refugiado: cuesta 1 (una sola vez) y queda a salvo en el acto", "esperanza %d" % EstadoJuego.esperanza)
	_comprobar(r.sollozo == null and r.has_node(^"Ofrenda") and jugador.estado != Jugador.Estado.CURAR,
			"t5_refugiado: deja de llorar y la llamita vuela hacia él")
	await _foto("refugiado_ofrenda")
	await _esperar(1.5)
	_comprobar(EstadoJuego.esperanza == 1 and r.anim.accion == &"reverencia", "t5_refugiado: hace la reverencia", r.anim.accion)
	_comprobar(tr(&"t5_refugiado_gracias") in _interfaz().mensajes().narrativo_visible(),
			"t5_refugiado: y da las gracias", _interfaz().mensajes().narrativo_visible())
	await _foto("refugiado_gracias")
	var antes := r.position
	await _esperar(3.0)
	_comprobar(is_instance_valid(r) and r.estado == Refugiado.Estado.HUYENDO and r.andado > 1.5,
			"t5_refugiado: se va andando", "andado %.1f" % (r.andado if is_instance_valid(r) else -1.0))
	await _foto("refugiado_se_va")
	var ultimo := antes
	var fuera: Array[bool] = []
	r.se_fue.connect(func(f: bool) -> void: fuera.append(f and not r.a_la_vista() or not f and ultimo.z < 25.0))
	var t := 0.0
	while is_instance_valid(r) and t < 30.0:
		ultimo = r.position
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_comprobar(not is_instance_valid(r) and ultimo.z < antes.z - 3.0,
			"t5_refugiado: se pierde hacia el norte y desaparece", "z %.1f → %.1f, %.0f s" % [antes.z, ultimo.z, t])
	_comprobar(fuera == [true], "t5_refugiado: desaparece fuera de la vista",
			"z %.1f, fuera %s" % [ultimo.z, fuera])


func _despues() -> void:
	ReinicioMundo.ejecutar(get_tree())
	await _esperar(0.5)
	var z := nivel.descenso.zarzal.zarzas
	_comprobar(_refugiado() == null and nivel.descenso.refugio.get_child_count() == 0,
			"t5_refugiado: tras morir ya no está")
	_comprobar(z[2].estado == Zarza.Estado.CENIZA and z[0].estado == Zarza.Estado.SECA,
			"t5_refugiado: su zarza no vuelve; las otras sí", "%d, %d" % [z[2].estado, z[0].estado])
	_colocar(_mundo(Vector2(68, 44)))
	await _esperar(0.3)
	await _ir_a(_mundo(Vector2(73.8, 43.3)), 0.3, 5.0)
	_comprobar(jugador.global_position.x > _mundo(Vector2(73, 43)).x, "t5_refugiado: el rincón queda abierto")
	await _foto("rincon_vacio")
