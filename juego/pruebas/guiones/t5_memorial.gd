extends "res://pruebas/piloto/piloto.gd"
## La entrada del tramo 5 (tarea t5-titulo-caido), desde la bajada del tramo 4:
##   - CA1: andando al este no sale nada; hacia el oeste sale «El Descenso de los Caídos», una vez, con su sonido y sin
##     perder el control;
##   - CA2: el rótulo se oculta en pausa y espera a que acabe un mensaje narrativo;
##   - CA4: el caído lleva capa y penacho verdes; se forma el memorial nada más llegar, con la cinta verde;
##   - CA6: la vasija del bancal C se rompe y suelta 3 monedas;
##   - CA5: morir en los bancales hace reaparecer en el memorial, con la vasija entera y sin repetir el título;
##   - recargando la escena queda el túmulo y no el cuerpo.

static var _fase := 0

var nivel: NivelTutorial
var interfaz: Interfaz
var entrada: EntradaDescenso
var _sonidos: Array[StringName] = []
var _reapariciones := 0


func inicio() -> Vector3:
	return _en(Vector2(19.5, 185.5))


## Un punto del tramo 5 (local) sobre su suelo, en el mundo.
func _en(p: Vector2) -> Vector3:
	return Vector3(p.x + MapaDescenso.DESPLAZAMIENTO.x, MapaDescenso.altura(p), p.y + MapaDescenso.DESPLAZAMIENTO.z)


func guion() -> void:
	Controles.forzado = true
	nivel = get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	nivel.santuario.combates.apagar()
	nivel.santuario.arqueros.apagar()
	nivel.santuario.foso.apagar()
	nivel.sello.apagar()
	interfaz = get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	entrada = nivel.descenso.entrada
	_restaurar_eventos(&"confirmar")
	await _esperar(0.5)
	if _fase == 1:
		await _tras_recargar()
		return
	Sonidos.reproducido.connect(_anotar)
	jugador.reaparecio.connect(func(_r: bool) -> void: _reapariciones += 1)
	await _titulo()
	await _caido()
	await _vasija_y_muerte()
	_fase = 1
	get_tree().reload_current_scene()


func _anotar(evento: StringName) -> void:
	_sonidos.append(evento)


func _titulo() -> void:
	var rotulo := interfaz.rotulo_zona()
	await _ir_a(_en(Vector2(20.5, 185.5)), 0.15, 3.0)
	await _esperar(0.2)
	_comprobar(not EstadoJuego.titulo_descenso_visto and rotulo.texto_visible() == "",
			"t5_memorial: andando hacia el este, o antes de la línea, no sale el título")
	await _ir_a(_en(Vector2(15.0, 185.5)), 0.2, 6.0)
	_comprobar(EstadoJuego.titulo_descenso_visto and jugador.con_control(),
			"t5_memorial: al cruzar hacia el oeste sale el título sin perder el control")
	await _esperar(1.0)
	_comprobar(rotulo.texto_visible() == tr(&"t5_titulo"), "t5_memorial: «El Descenso de los Caídos»", rotulo.texto_visible())
	await _foto("titulo")
	interfaz.pausar(true)
	await get_tree().process_frame
	_comprobar(rotulo.texto_visible() == "", "t5_memorial: en pausa el rótulo se oculta")
	interfaz.pausar(false)
	await get_tree().process_frame
	_comprobar(rotulo.texto_visible() == tr(&"t5_titulo"), "t5_memorial: al volver, sigue")
	await _esperar(4.0)
	_comprobar(rotulo.texto_visible() == "", "t5_memorial: el título se va solo")
	await _ir_a(_en(Vector2(18.5, 185.5)), 0.15, 4.0)
	await _ir_a(_en(Vector2(15.0, 185.5)), 0.2, 4.0)
	await _esperar(1.0)
	_comprobar(_sonidos.count(&"zona_nueva") == 1 and rotulo.texto_visible() == "" and not rotulo.esperando(),
			"t5_memorial: al volver a cruzar no se repite", str(_sonidos.count(&"zona_nueva")))
	# Con un mensaje narrativo en pantalla, el rótulo espera su turno.
	interfaz.mostrar_mensaje_narrativo(tr(&"esperanza_01"))
	interfaz.mostrar_rotulo_zona(&"t5_titulo")
	await _esperar(1.5)
	_comprobar(rotulo.esperando() and rotulo.texto_visible() == "" and _sonidos.count(&"zona_nueva") == 1,
			"t5_memorial: el rótulo espera al mensaje narrativo, sin sonar")
	await _esperar(5.0)
	_comprobar(not rotulo.esperando() and rotulo.texto_visible() != "" and _sonidos.count(&"zona_nueva") == 2,
			"t5_memorial: y sale, con su sonido, cuando el mensaje acaba")


func _caido() -> void:
	for p: Vector2 in [Vector2(13, 185.5), Vector2(10, 180), Vector2(10.4, 177)]:
		await _ir_a(_en(p), 0.3, 6.0)
	await _ir_a(_en(Vector2(10.5, 174.0)), 0.3, 5.0)
	var mem := entrada.memorial
	_comprobar(mem != null and not mem.esta_formado() and mem.zona() == &"t5_caido",
			"t5_memorial: el caído tiene su memorial, en su zona")
	for pieza: String in ["capa_tela", "penacho"]:
		var mi := entrada.cuerpo.modelo.find_child(pieza, true, false) as MeshInstance3D
		var tinte: Variant = mi.get_instance_shader_parameter(&"tinte_ropa")  # fundido: el color va por instancia
		_comprobar(tinte is Color and (tinte as Color).is_equal_approx(EntradaDescenso.VERDE),
				"t5_memorial: %s, verde musgo" % pieza, str(tinte))
	_comprobar(mem.color_cinta.is_equal_approx(EntradaDescenso.VERDE), "t5_memorial: la cinta, del mismo verde")
	await _foto("caido")
	await _mirar_a(mem.global_position)
	await _esperar(0.2)
	_comprobar(mem.interactuable.activo, "t5_memorial: se puede formar nada más llegar")
	mem.usar()
	var t := 0.0
	while not interfaz.panel_abierto() and t < 16.0:
		await _esperar(0.1)
		t += 0.1
	await _esperar(0.9)
	await _boton_mando(JOY_BUTTON_A)
	await _esperar(0.4)
	_comprobar(mem.esta_formado() and jugador.con_control()
			and EstadoJuego.memorial_activo_en(get_tree().current_scene.scene_file_path),
			"t5_memorial: el memorial queda formado y es el punto de reaparición")
	await _ir_a(_en(Vector2(11.8, 174.2)), 0.3, 4.0)  # apartado: que se vea la cinta
	await _esperar(0.8)
	await _foto("tumulo")


func _vasija_y_muerte() -> void:
	for p: Vector2 in [Vector2(13, 171), Vector2(19, 169), Vector2(24, 167), Vector2(26.8, 166.6), Vector2(31.5, 166.6)]:
		await _ir_a(_en(p), 0.3, 7.0)
	await _ir_a(_en(Vector2(32.7, 166.3)), 0.15, 3.0)
	var v := entrada.vasija
	_comprobar(absf(jugador.global_position.y - v.global_position.y) < 0.2, "t5_memorial: la vasija está en el bancal C")
	await _foto("vasija")
	var antes := get_tree().root.find_children("*", "MonedaOro", true, false).size()
	await _atacar_hacia(v.global_position, 1)
	await _esperar(0.3)
	var monedas := get_tree().root.find_children("*", "MonedaOro", true, false).size() - antes
	_comprobar(v.esta_roto() and monedas == 3 and v.oro == 3, "t5_memorial: la vasija se rompe y suelta 3 monedas",
			"rota %s, %d monedas" % [v.esta_roto(), monedas])
	jugador.vida = 1
	jugador._t_gracia = 0.0
	jugador.recibir_golpe(Golpe.new(jugador.global_position + Vector3.FORWARD, 1.0, 9))
	var t := 0.0
	while _reapariciones == 0 and t < 12.0:
		await _esperar(0.2)
		t += 0.2
	await _esperar(2.0)
	var mem := entrada.memorial
	var d := jugador.global_position.distance_to(mem.punto_reaparicion().origin)
	_comprobar(_reapariciones == 1 and d < 0.6, "t5_memorial: muerto en los bancales, reaparece en el caído", "a %.2f m" % d)
	_comprobar(not v.esta_roto(), "t5_memorial: la vasija vuelve entera")
	_comprobar(EstadoJuego.titulo_descenso_visto and _sonidos.count(&"zona_nueva") == 2, "t5_memorial: el título no vuelve a salir")


func _tras_recargar() -> void:
	var mem := entrada.memorial
	_comprobar(mem.esta_formado() and not is_instance_valid(entrada.cuerpo),
			"t5_memorial: al recargar está el túmulo y no el cuerpo")
	_comprobar(EstadoJuego.titulo_descenso_visto and interfaz.rotulo_zona().texto_visible() == "",
			"t5_memorial: al recargar no sale el título")
	_fase = 0
	_terminar()
