extends "res://pruebas/piloto/piloto_camara.gd"
## La vista arcana (tarea vista-arcana, tutorial 04 ④ y ⑤; CA1–CA10): el pretil, el puente y el oratorio de la cámara de la llama.
## Antes de vencer al mago no hay zumbido, el pretil choca y el puente no existe; el zumbido empieza en el fotograma 84 de la derrota;
## con la túnica aparece el puente (el pretil se esfuma, el tapón se abre), se cruza, se rompen las nueve vasijas, se recoge el oro y la
## llamita; encima del puente la cruceta y el menú niegan el cambio (chisporroteo y `arcano_niega`); sin túnica no hay nada; un cambio
## forzado no tira al caballero del puente ni lo empotra en el pretil; la primera revelación es una cinemática (zonas-magicas): sin
## control 4,5 s, la cámara centrada en la boca del puente y el mensaje de la visión de mago, una sola vez; recargar con el jefe vencido arranca activo y coherente con el atuendo.
## Con `--capturas=<carpeta>`: fotos con y sin túnica y los fotogramas de la revelación para el GIF (`grab_NNNN.png`).

const Y_PUENTE := 10.1  ## m: pies sobre el suelo del puente y del oratorio

var _t_zumbido_54 := false  ## ¿estaba activa la vista en el fotograma 54?
var _llego := false
var _peso_max := 0.0
var _sin_control := 0
var _midiendo := false
var _y_min := 99.0  ## lo más bajo que han estado los pies del caballero en un tramo andado
var _niega := 0
var _revelados := 0
var _primeras := 0
var _grabando := false


func limite_s() -> float:
	return 200.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _midiendo:
		if combate and combate.camara:
			_peso_max = maxf(_peso_max, combate.camara.peso_enfoque)
		if not jugador.con_control() and not get_tree().paused:
			_sin_control += 1
	_y_min = minf(_y_min, jugador.global_position.y)


func _mundo_y(p: Vector2, y: float) -> Vector3:
	var v := _mundo(p)
	return Vector3(v.x, y, v.z)


## ¿Está en pantalla el mensaje de la visión de mago?
func _mensaje_de_mago() -> bool:
	var rotulo := interfaz.mensajes()._narrativo
	return rotulo.modulate.a > 0.9 and "la visión de un mago" in rotulo.text


## ¿Un rayo de «a» a «b» (locales del tramo 3, con su altura) topa con algo que para a quien anda?
func _topa(a: Vector3, b: Vector3) -> bool:
	var pa := _mundo_y(Vector2(a.x, a.z), a.y)
	var pb := _mundo_y(Vector2(b.x, b.z), b.y)
	var q := PhysicsRayQueryParameters3D.create(pa, pb, Capas.ANDAR)
	return not jugador.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _con_tunica() -> bool:
	return jugador.equipo.vestimenta == Equipo.TUNICA


func _atuendo(accion: StringName) -> void:
	await _pulsar(accion)
	await _esperar(0.6)


func guion() -> void:
	await _preparar()
	_restaurar_eventos(&"interactuar")
	Sonidos.reproducido.connect(func(e: StringName) -> void: if e == &"arcano_niega": _niega += 1)
	jugador.equipo.obtener(Equipo.TUNICA)
	jugador.equipo.obtener(Equipo.BASTON)
	var arc := nivel.camara.arcano
	var pretil := arc.pretil
	var puente := arc.puente
	var der := combate.derrota
	puente.revelado.connect(func() -> void: _revelados += 1)
	puente.revelado_por_primera_vez.connect(func() -> void: _primeras += 1)
	EstadoJuego.vista_arcana_vista = false

	# 0. Es una ruina espectral, no cajas (tarea sala-magica).
	var cajas: Array[String] = []
	var suelos := 0
	for m: MeshInstance3D in puente.contenido.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is BoxMesh and m.material_override is ShaderMaterial:
			cajas.append(String(m.name))
		if String(m.name).begins_with("Suelo") and (m.material_override as ShaderMaterial).get_shader_parameter(&"suelo") == 1.0:
			suelos += 1
	_comprobar(cajas.is_empty(), "vista_arcana: ni pilares ni pretiles arcanos son cajas (sala-magica)", ", ".join(cajas))
	_comprobar(suelos == 2, "vista_arcana: el puente y el oratorio llevan el material de suelo (losas y fondo deformado)", "%d" % suelos)

	# 0b. La boca del puente no comparte altura con el suelo de la cámara, que se mete bajo él: parpadeaba (zonas-magicas).
	var losa := puente.contenido.get_node(^"SueloPuente") as MeshInstance3D
	var cara := losa.position.y + losa.mesh.get_aabb().end.y
	var holgura := INF
	for x: float in [28.0, 28.2, 28.4]:
		holgura = minf(holgura, cara - nivel.camara.terreno.h_en(Vector2(x, 18.0)))
	_comprobar(holgura >= 0.01, "vista_arcana: la losa del puente queda por encima del suelo que solapa en la boca (zonas-magicas)",
			"holgura %.4f m" % holgura)

	# 1. Antes de vencer al mago: nada suena, el pretil es el muro de siempre y no hay puente (CA1, CA2).
	_comprobar(not arc.esta_activo() and puente._zumbido != null and not puente._zumbido.playing,
			"vista_arcana: antes de la derrota la vista está apagada y no suena el zumbido (CA1)")
	_comprobar(pretil.progreso == 1.0 and pretil.con_colision and puente.progreso == 0.0 and not puente.con_colision,
			"vista_arcana: antes de la derrota el pretil existe y choca y el puente no existe (CA2)")
	_comprobar(arc.tapon.process_mode != Node.PROCESS_MODE_DISABLED, "vista_arcana: el tapón del paso cierra el borde de la cámara (CA9)")
	_comprobar(_topa(Vector3(26.5, 10.5, 18), Vector3(30.5, 10.5, 18)), "vista_arcana: no se puede salir de la cámara por el pretil este (CA9)")
	_comprobar(not jugador.sobre_suelo_arcano(), "vista_arcana: en la cámara no se pisa suelo arcano")

	# 2. Vencer al mago: la vista se enciende en el fotograma 84 (sombrero), no en el 54 (llamita a la pila).
	await _empezar_combate()
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	await _mago_herible()
	combate.mago.fases.restaurar(1)
	combate.mago.vida = 1
	combate.llama_llego.connect(func() -> void: _llego = true)
	combate.mago.encogimiento_empieza.connect(func() -> void: _t_zumbido_54 = arc.esta_activo())  # fotograma 40, antes del 84
	await _esperar(0.2)
	await _golpear_al_mago(1)
	await _hasta(func() -> bool: return _llego, 8.0)
	_comprobar(_llego and not _t_zumbido_54, "vista_arcana: en el fotograma 40 (el mago se encoge) aún no suena el zumbido (CA1)")
	await _hasta(func() -> bool: return der.sombrero_listo, 8.0)
	await _esperar(0.3)
	_comprobar(arc.esta_activo() and puente._zumbido.playing,
			"vista_arcana: en el fotograma 84 (el sombrero cae) empieza el zumbido (CA1)")
	_comprobar(puente.progreso == 0.0 and not puente.con_colision and pretil.con_colision,
			"vista_arcana: con la vista activa y sin túnica no hay puente y el pretil sigue (CA2)")
	_comprobar(not EstadoJuego.vista_arcana_vista and _primeras == 0, "vista_arcana: sin túnica aún no hay primera revelación")
	await _esperar(2.0)

	# 3. Junto al pretil, con la túnica: la cruceta cambia, aparece el puente y empieza la cinemática (CA2, CA7; zonas-magicas).
	_colocar(_mundo(Vector2(26, 18)))
	await _esperar(0.4)
	_comprobar(puente._zumbido.volume_db - puente._zumbido_db > -3.0, "vista_arcana: junto al pretil el zumbido se oye entero (t5-isla-arcana)",
			"%.1f dB" % (puente._zumbido.volume_db - puente._zumbido_db))
	await _foto("sin_tunica_antes")
	_midiendo = true
	_grabando = _capturas != ""
	if _grabando:
		_grabar()
	await _atuendo(&"atuendo_sig")
	_comprobar(_con_tunica(), "vista_arcana: la cruceta pone la túnica en la cámara (fuera de lo arcano se puede cambiar)")
	await _foto("revelacion_0")
	await _esperar(0.7)
	await _foto("con_tunica_puente")
	_comprobar(EstadoJuego.vista_arcana_vista and _primeras == 1 and _revelados >= 1,
			"vista_arcana: la primera vez sale `revelado_por_primera_vez` una sola vez y se marca `vista_arcana_vista` (CA7)")
	_comprobar(puente.progreso == 1.0 and puente.con_colision and pretil.progreso == 0.0 and not pretil.con_colision,
			"vista_arcana: con la túnica aparece el puente (existe y choca) y el pretil se esfuma (CA2)")
	_comprobar(arc.tapon.process_mode == Node.PROCESS_MODE_DISABLED, "vista_arcana: con el puente el tapón del paso se abre (CA9)")
	_comprobar(not jugador.con_control() and combate.camara.peso_enfoque > 0.99,
			"vista_arcana: la primera vez el caballero se para y la cámara se centra en la boca del puente (zonas-magicas)",
			"peso %.2f, control %s" % [combate.camara.peso_enfoque, jugador.con_control()])
	_comprobar(_mensaje_de_mago(), "vista_arcana: con la cámara allí sale el mensaje de la visión de mago (zonas-magicas)")
	await _foto("cinematica")
	# Pausa y menú de equipo a media cinemática: se congela y el control vuelve igual.
	if _capturas == "":  # grabando no: el mensaje se gastaría durante la pausa y el GIF mentiría
		get_tree().paused = true
		interfaz._cambiar_pieza(Equipo.Ranura.VESTIMENTA, 1)
		interfaz._cambiar_pieza(Equipo.Ranura.VESTIMENTA, 1)
		await _esperar(5.0)
		_comprobar(_con_tunica() and not jugador.con_control() and combate.camara.peso_enfoque > 0.99,
				"vista_arcana: en pausa la cinemática se congela (zonas-magicas)")
		get_tree().paused = false
	await _hasta(func() -> bool: return jugador.con_control(), 6.0)
	await _esperar(0.2)
	_midiendo = false
	_grabando = false
	var segundos := _sin_control / float(Engine.physics_ticks_per_second)
	_comprobar(arc.derivas == 1 and _peso_max > 0.99 and segundos > 4.3 and segundos < 4.7,
			"vista_arcana: la cinemática dura 4,5 s sin control, con la cámara centrada (zonas-magicas)",
			"derivas %d, peso %.2f, %.2f s sin control" % [arc.derivas, _peso_max, segundos])
	_comprobar(jugador.con_control() and not combate.camara.enfocando(),
			"vista_arcana: después vuelven el control y la cámara al caballero (zonas-magicas)")

	_comprobar(not _topa(Vector3(26.5, 10.5, 18), Vector3(30.5, 10.5, 18)), "vista_arcana: con la túnica se sale de la cámara por donde estaba el pretil (CA2)")
	_comprobar(_topa(Vector3(31, 12, 18), Vector3(31, 9.0, 18)), "vista_arcana: el puente se pisa (un rayo desde arriba topa con su suelo) (CA2)")

	# 4. Se cruza el puente andando, sin caerse (CA4, CA6).
	var llamita_ok := is_instance_valid(arc.llamita) and arc.vasijas.size() == 9
	var esperanza_antes := EstadoJuego.esperanza
	_y_min = 99.0
	await _andar_local(Vector2(31, 18), 8.0)
	await _andar_local(Vector2(34.5, 18), 8.0)
	await _andar_local(Vector2(36, 16.6), 8.0)
	_comprobar(_local(jugador).x > 33.0 and _y_min > 9.7 and jugador.global_position.y > 9.8,
			"vista_arcana: se cruza el puente andando hasta el oratorio sin caerse (CA4, CA6)", "x %.2f, y mín %.2f" % [_local(jugador).x, _y_min])

	# 5. Encima del puente y del oratorio no se cambia de atuendo: chisporroteo y `arcano_niega` (CA5).
	for p: Vector2 in [Vector2(28.2, 18), Vector2(31, 18), Vector2(36, 16.6), Vector2(39.6, 19)]:
		_colocar(_mundo_y(p, Y_PUENTE))
		await _esperar(0.3)
		_comprobar(jugador.sobre_suelo_arcano(), "vista_arcana: %s es suelo arcano (CA5)" % p)
	_colocar(_mundo_y(Vector2(31, 18), Y_PUENTE))
	await _esperar(0.5)
	var antes := _niega
	await _pulsar(&"atuendo_sig")
	await _pulsar(&"atuendo_ant")  # enseguida: el enfriamiento de 0,4 s no repite el ruido
	await _esperar(0.6)
	_comprobar(_con_tunica() and jugador.estado == Jugador.Estado.LIBRE, "vista_arcana: sobre el puente la cruceta no cambia de atuendo (CA5)")
	_comprobar(_niega == antes + 1, "vista_arcana: la negación suena `arcano_niega` una sola vez por enfriamiento (CA5)", "%d" % (_niega - antes))
	antes = _niega
	await _esperar(0.5)
	interfaz._cambiar_pieza(Equipo.Ranura.VESTIMENTA, 1)  # el menú de equipo (Start): coraza <-> túnica
	_comprobar(_con_tunica() and _niega == antes + 1, "vista_arcana: el menú de equipo tampoco cambia la vestimenta sobre suelo arcano (CA5)")
	_comprobar(not _topa(Vector3(31, 12, 18), Vector3(31, 11.0, 18)), "vista_arcana: (control) el rayo sobre el puente no topa a esa altura")
	_foto("puente")

	# 6. El oratorio: nueve vasijas con oro y la llamita (CA4).
	var monedas0 := get_tree().get_nodes_in_group(&"monedas").size()
	_comprobar(llamita_ok, "vista_arcana: el oratorio tiene nueve vasijas y la llamita (CA4)")
	var oro_esperado := 0
	for n: int in MapaCamara.ARCANO_ORO:
		oro_esperado += n
		_comprobar(n >= 2 and n <= 4, "vista_arcana: cada vasija lleva de 2 a 4 monedas (%d)" % n)
	for v in arc.vasijas:
		var g := Golpe.new(v.global_position + Vector3(0, 0, 2), 1.0, 1)
		v.recibir_golpe(g)
	await _esperar(0.3)
	var rotas := 0
	for v in arc.vasijas:
		if v.esta_roto():
			rotas += 1
	_comprobar(rotas == 9, "vista_arcana: las nueve vasijas del oratorio se rompen (CA4)", "%d rotas" % rotas)
	await _esperar(1.0)
	var monedas := get_tree().get_nodes_in_group(&"monedas").size() - monedas0
	_comprobar(monedas == oro_esperado, "vista_arcana: sueltan las monedas de sus datos (CA4)", "%d de %d" % [monedas, oro_esperado])
	var oro_antes := EstadoJuego.oro
	for p: Vector2 in [Vector2(35.4, 15.6), Vector2(37.5, 15.6), Vector2(39.4, 16.2), Vector2(39.4, 19.8), Vector2(37.5, 20.4), Vector2(35.4, 20.4), Vector2(34.3, 19.0)]:
		await _andar_local(p, 4.0)
	_comprobar(EstadoJuego.oro > oro_antes, "vista_arcana: las monedas del oratorio se recogen (CA4)", "%d -> %d" % [oro_antes, EstadoJuego.oro])
	await _andar_local(Vector2(36.0, 18.0), 4.0)
	await _esperar(1.5)
	_comprobar(arc.llamita == null or not is_instance_valid(arc.llamita) or arc.llamita.esta_recogida(),
			"vista_arcana: la llamita del altar se recoge (CA4)")
	_comprobar(EstadoJuego.esperanza == esperanza_antes + 1, "vista_arcana: la llamita da 1 de esperanza (CA4)", "%d -> %d" % [esperanza_antes, EstadoJuego.esperanza])
	_comprobar(_y_min > 9.7, "vista_arcana: nunca se cae en el oratorio (CA6)", "y mín %.2f" % _y_min)

	# 7. Desde fuera del oratorio no se salta al vacío: paredes de 3 m en el borde y a los lados del puente (CA9).
	_comprobar(_topa(Vector3(40.0, 10.5, 18), Vector3(43.0, 10.5, 18)), "vista_arcana: el borde este del oratorio tiene su límite invisible (CA9)")
	_comprobar(_topa(Vector3(31, 10.5, 18), Vector3(31, 10.5, 15.5)) and _topa(Vector3(31, 10.5, 18), Vector3(31, 10.5, 20.5)),
			"vista_arcana: el puente tiene límites a los dos lados (CA9)")

	# 8. Un cambio «forzado» (que no pasa por la negación) no tira al caballero del puente: el puente espera a que salga (CA6).
	_colocar(_mundo_y(Vector2(31, 18), Y_PUENTE))
	await _esperar(0.4)
	_y_min = 99.0
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.5)
	_comprobar(not _con_tunica() and puente.progreso == 1.0 and puente.con_colision and jugador.global_position.y > 9.8 and _y_min > 9.7,
			"vista_arcana: quitarse la túnica a la fuerza encima del puente no lo esfuma bajo sus pies (red de seguridad) (CA6)",
			"progreso %.2f, y %.2f" % [puente.progreso, jugador.global_position.y])
	# ... y mientras alguien está dentro del pretil, este no choca; en cuanto sale, sí.
	jugador.equipar_atuendo(&"hechicero")
	await _esperar(1.0)
	_comprobar(_con_tunica() and pretil.progreso == 0.0, "vista_arcana: (control) con la túnica puesta de nuevo el pretil se esfuma")
	_colocar(_mundo_y(Vector2(28.5, 18), Y_PUENTE))
	await _esperar(0.4)
	jugador.equipar_atuendo(&"caballero")
	await _esperar(1.2)
	_comprobar(puente.progreso == 1.0, "vista_arcana: parado en la boca del puente (28,5, 18) el puente sigue ahí")
	_comprobar(pretil.progreso > 0.0 and not pretil.con_colision, "vista_arcana: el pretil que reaparece no choca mientras hay alguien dentro (CA6)",
			"progreso %.2f, colisión %s" % [pretil.progreso, pretil.con_colision])
	_colocar(_mundo(Vector2(25, 18)))
	await _esperar(1.5)
	_comprobar(pretil.progreso == 1.0 and pretil.con_colision, "vista_arcana: en cuanto sale, el pretil vuelve a chocar (CA6)")
	_comprobar(puente.progreso == 0.0 and not puente.con_colision, "vista_arcana: al salir, el puente se esfuma (CA2, CA6)")
	_comprobar(arc.tapon.process_mode != Node.PROCESS_MODE_DISABLED, "vista_arcana: sin puente el tapón vuelve a cerrar el paso (CA9)")
	await _foto("sin_tunica")

	# 9. Sin túnica no hay nada: no se cruza ni se ve (CA2).
	await _andar_local(Vector2(31, 18), 3.0)
	_comprobar(_local(jugador).x < 28.1, "vista_arcana: sin túnica no se pasa del pretil este (CA2)", "x %.2f" % _local(jugador).x)
	_comprobar(not puente.contenido.visible and pretil.contenido.visible, "vista_arcana: sin túnica el puente está oculto y el pretil, a la vista (CA2)")
	_comprobar(not _topa(Vector3(31, 12, 18), Vector3(31, 9.0, 18)) or not puente.con_colision, "vista_arcana: sin túnica el suelo del puente no existe (CA2)")

	# 10. Ponerse la túnica otra vez: aparece de nuevo (`revelado` otra vez) sin repetir la primera vez ni la deriva (CA7).
	var rev := _revelados
	_colocar(_mundo(Vector2(25, 18)))
	await _esperar(0.4)
	await _atuendo(&"atuendo_sig")
	await _esperar(0.5)  # el cambio dura 0,35 s y el fundido 0,6 s
	_comprobar(_con_tunica() and puente.progreso == 1.0 and _revelados == rev + 1 and _primeras == 1 and arc.derivas == 1,
			"vista_arcana: la segunda vez aparece de nuevo sin repetir la primera vez ni la deriva (CA7)", "rev %d→%d, primeras %d, derivas %d" % [rev, _revelados, _primeras, arc.derivas])

	# 10b. Primera revelación desde el menú de equipo: la cinemática espera a que se cierre. Y en 10 no se repitió el mensaje.
	_comprobar(jugador.con_control() and not _mensaje_de_mago(), "vista_arcana: la segunda vez no hay cinemática ni mensaje (zonas-magicas)")
	await _atuendo(&"atuendo_sig")  # coraza
	await _esperar(0.6)
	EstadoJuego.vista_arcana_vista = false
	get_tree().paused = true
	interfaz._cambiar_pieza(Equipo.Ranura.VESTIMENTA, 1)
	await _esperar(1.0)
	_comprobar(_con_tunica() and jugador.con_control() and not combate.camara.enfocando() and arc.derivas == 1,
			"vista_arcana: con el menú abierto la cinemática aún no empieza (zonas-magicas)")
	get_tree().paused = false
	await _esperar(1.3)
	_comprobar(arc.derivas == 2 and not jugador.con_control() and _mensaje_de_mago(),
			"vista_arcana: al cerrar el menú empieza la cinemática (zonas-magicas)", "derivas %d" % arc.derivas)
	await _hasta(func() -> bool: return jugador.con_control(), 6.0)
	_comprobar(jugador.con_control(), "vista_arcana: y devuelve el control (zonas-magicas)")

	# 11. Recarga con el jefe vencido: otra vista nace ya activa y coherente con el atuendo (túnica puesta), sin fundido ni deriva (CA8).
	var otra := ArcanoCamara.new()
	nivel.camara.add_child(otra)
	await _esperar(0.3)
	_comprobar(otra.esta_activo() and otra.puente.progreso == 1.0 and otra.pretil.progreso == 0.0 and otra.derivas == 0,
			"vista_arcana: al recargar con el jefe vencido la vista ya está activa y coherente con la túnica puesta (CA8)")
	otra.queue_free()
	await get_tree().physics_frame

	# 12. Árboles: ninguno bajo el oratorio ni entre la cámara y el puente (CA10).
	var tc := nivel.camara
	_comprobar(tc.estorba_arbol(Vector2(37, 18)) and tc.estorba_arbol(Vector2(39, 22.5)) and tc.estorba_arbol(Vector2(31, 18.5)),
			"vista_arcana: bajo el oratorio y el puente no se planta ningún árbol (CA10)")
	_comprobar(not tc.admite_esparcido(Vector2(37, 18), false), "vista_arcana: nada de esparcido bajo el oratorio (CA10)")
	_terminar()


## Con `--capturas=<carpeta>`: los fotogramas de la revelación para el GIF (`grab_NNNN.png`).
func _grabar() -> void:
	var n := 0
	while _grabando:
		await RenderingServer.frame_post_draw
		if get_tree().paused:
			continue
		n += 1
		var img := get_viewport().get_texture().get_image()
		img.resize(640, 360, Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/grab_%04d.png" % [_capturas, n])
