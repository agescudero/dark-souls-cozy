extends "res://pruebas/piloto/piloto_camara.gd"
## La derrota del mago negro entera (tarea t3-derrota-sombrero, ⑨; CA1–CA5): con el último golpe, cámara lenta 0,3× y zoom cercano
## sobre el mago; los nueve esqueletos se desmoronan a la vez sin soltar esperanza; rayos en los fotogramas 6, 14, 22 y 32, última
## explosión en el 54 (el farolillo se rompe: dos llamitas al caballero, +2 de esperanza, y la tercera vuelve a la pila, de donde resurge el
## cristal drazgo (t3-cristal-pila, no la llama blanca)), golpe del sombrero en el 66 y cambio por el sombrero en el 84; ahí la cámara vuelve al caballero en zoom normal, los
## braseros a naranja y el sombrero se puede inspeccionar. Los sellos siguen ardiendo y la barra se va.

const FPS := 24.0

var _t0 := -1.0
var _efectos: Dictionary = {}  ## fotograma → segundos de juego desde el golpe final
var _t_sombrero := -1.0
var _t_pila := -1.0
var _escala_vista := 99.0
var _escala_encoge := -1.0  ## Engine.time_scale al empezar el encogimiento (fotograma 40)
var _escala_tras_54 := -1.0  ## ... y al caer el sombrero
var _desvio_max := 0.0  ## mayor distancia del mago al centro de la pantalla (en fracción del alto), del enfoque al 66
var _t_vuelta := -1.0  ## cuándo empieza la cámara a volver al caballero


func limite_s() -> float:
	return 90.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _t0 < 0.0:
		return
	_escala_vista = minf(_escala_vista, Engine.time_scale)
	var cam := jugador.camara
	var mago := combate.mago
	if cam.peso_enfoque > 0.95 and _t_sombrero < 0.0 and _desde_golpe() < 66.0 / FPS + 1.0:  # centrado: enfocado del todo, hasta que cae el sombrero
		var p := mago.global_position + Vector3.UP * 0.7
		var tam := get_viewport().get_visible_rect().size
		var pantalla := cam.unproject_position(p)
		_desvio_max = maxf(_desvio_max, (pantalla - tam / 2.0).length() / tam.y)
		if cam.is_position_behind(p):
			_desvio_max = 9.0
	if _t_sombrero >= 0.0 and _t_vuelta < 0.0 and cam.peso_enfoque < 0.99:
		_t_vuelta = _desde_golpe()


func _desde_golpe() -> float:
	return _reloj - _t0


func guion() -> void:
	await _preparar()
	await _empezar_combate()
	var mago := combate.mago
	var lac := combate.lacayos
	var cam := jugador.camara
	jugador.invulnerable_guion = true
	_colocar(_mundo(Vector2(20, 22)))
	await _esperar(0.3)
	mago.efecto_derrota.connect(func(f: int) -> void: _efectos[f] = _desde_golpe())
	mago.sombrero_caido.connect(func() -> void: _t_sombrero = _desde_golpe())
	mago.encogimiento_empieza.connect(func() -> void:  # `DerrotaMago` se conecta después que el guion: se lee ya puesta la escala
		await get_tree().process_frame
		_escala_encoge = Engine.time_scale)
	mago.sombrero_caido.connect(func() -> void: _escala_tras_54 = Engine.time_scale)
	combate.llama_llego.connect(func() -> void: _t_pila = _desde_golpe())

	# 1. El último golpe, a un punto de vida (en la fase 1, con los nueve peleando).
	await _mago_herible()
	mago.fases.restaurar(1)
	mago.vida = 1
	await _esperar(0.2)
	var esperanza_antes := EstadoJuego.esperanza
	var llamas_antes := get_tree().get_nodes_in_group(&"llamas_esperanza").size()
	_comprobar(not EstadoJuego.mago_negro_vencido and cam.en_duelo(), "t3_derrota: (preparación) aún no vencido y con la cámara de duelo")
	_grabar()
	await _esperar(0.4)
	_t0 = _reloj
	await _golpear_al_mago(1)
	await get_tree().physics_frame
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA, "t3_derrota: a 0 de vida, estado de derrota", "estado %d" % combate.estado)
	_comprobar(EstadoJuego.mago_negro_vencido, "t3_derrota: queda anotado `mago_negro_vencido` en el primer fotograma")
	_comprobar(is_equal_approx(Engine.time_scale, 0.3), "t3_derrota: cámara lenta de 0,3× con el golpe final", "%.2f" % Engine.time_scale)
	_comprobar(jugador.invulnerable_guion, "t3_derrota: el caballero no puede ser herido durante la caída")
	var todos := true
	for e in lac.lacayos:
		todos = todos and e.estado == Enemigo.Estado.MUERTO
	_comprobar(todos, "t3_derrota: los nueve esqueletos se desmoronan a la vez")
	_comprobar(combate.proyectiles_en_vuelo() == 0, "t3_derrota: sin proyectiles")
	# La cámara lenta dura 0,6 s reales y vuelve a 1.
	await _esperar(0.9)
	_comprobar(is_equal_approx(Engine.time_scale, 1.0), "t3_derrota: pasados 0,6 s reales, el tiempo vuelve a 1×", "%.2f" % Engine.time_scale)
	# 2. Cámara: zoom cercano, centrada en el mago (sin duelo).
	_comprobar(not cam.en_duelo() and cam.nivel_efectivo() == CamaraIso.Zoom.CERCA and cam.enfocando(),
			"t3_derrota: la cámara se centra en el mago con el zoom más cercano", "nivel %d, enfoque %.2f" % [cam.nivel_efectivo(), cam.peso_enfoque])
	_comprobar(cam.zoom_bloqueado(), "t3_derrota: el jugador no puede cambiar el zoom durante la caída")
	# 3. Fotogramas: 6, 14, 22, 32 (rayos), 54 (última explosión) y 66 (golpe del sombrero), cada uno a su hora (± 2 fotogramas).
	await _hasta(func() -> bool: return _t_sombrero >= 0.0, 6.0)
	var bien := true
	var detalle := ""
	for f: int in [6, 14, 22, 32, 54, 66]:
		var t: float = _efectos.get(f, -9.0)
		if absf(t - f / FPS) > 2.0 / FPS + 0.04:
			bien = false
			detalle += "[%d: %.2f s contra %.2f] " % [f, t, f / FPS]
	_comprobar(bien and _efectos.size() == 6, "t3_derrota: rayos y explosiones en 6, 14, 22, 32, 54 y golpe del sombrero en 66", detalle)
	_comprobar(absf(_t_sombrero - 84.0 / FPS) < 3.0 / FPS, "t3_derrota: el cuerpo se cambia por el sombrero en el fotograma 84", "%.2f s" % _t_sombrero)
	_comprobar(absf(mago.sombrero().global_position.y - jugador.global_position.y) < 0.2, "t3_derrota: el sombrero queda en el suelo, no en el aire", "sombrero y %.2f, suelo %.2f" % [mago.sombrero().global_position.y, jugador.global_position.y])
	# 3b. Cámara que sigue al mago (CA1) y cámara lenta del encogimiento (CA2).
	_comprobar(_desvio_max < 0.15, "t3_derrota: el mago queda a menos del 15 % del alto de pantalla del centro hasta que cae el sombrero", "desvío máximo %.2f" % _desvio_max)
	_comprobar(is_equal_approx(_escala_encoge, 0.3), "t3_derrota: cámara lenta 0,3× al empezar el encogimiento (fotograma 40)", "%.2f" % _escala_encoge)
	_comprobar(is_equal_approx(_escala_tras_54, 1.0), "t3_derrota: el tiempo vuelve a 1× al terminar el encogimiento", "%.2f" % _escala_tras_54)
	# 4. El farolillo (fotograma 54): dos llamitas al caballero y la tercera a la pila.
	_comprobar(combate.derrota.llamitas.size() == 2, "t3_derrota: el farolillo suelta dos llamitas hacia el caballero", "%d" % combate.derrota.llamitas.size())
	await _hasta(func() -> bool: return _t_pila >= 0.0, 4.0)
	_comprobar(_t_pila >= 0.0 and _t_pila - _efectos.get(54, 0.0) < 2.3, "t3_derrota: la tercera vuelve a la pila en ≈ 1,8 s", "%.2f s después del 54" % (_t_pila - _efectos.get(54, 0.0)))
	var cristal := combate.derrota.cristal_pila.cristal
	_comprobar(is_instance_valid(cristal) and not combate._llama_pila.visible and cristal.position.is_equal_approx(combate.punto(MapaCamara.PILA)),
			"t3_derrota: al llegar la tercera llamita resurge el cristal drazgo en la pila y la llama blanca no se enciende (tutorial 04 ①)")
	await _hasta(func() -> bool: return EstadoJuego.esperanza == esperanza_antes + 2, 3.0)
	_comprobar(EstadoJuego.esperanza == esperanza_antes + 2, "t3_derrota: llegan las dos al caballero: +2 de esperanza, y no más (sin sorteo)", "%d" % (EstadoJuego.esperanza - esperanza_antes))
	await _esperar(0.3)
	_comprobar(get_tree().get_nodes_in_group(&"llamas_esperanza").size() == llamas_antes, "t3_derrota: no queda ninguna llamita suelta (las de los esqueletos, ninguna)",
			"%d contra %d" % [get_tree().get_nodes_in_group(&"llamas_esperanza").size(), llamas_antes])
	# 5. Tras el 84: cámara de vuelta con zoom normal y libre, braseros naranja, barra oculta, sellos ardiendo, sombrero usable.
	await _esperar(2.0)
	_comprobar(_t_vuelta >= 0.0 and _t_vuelta - _t_sombrero > 0.8 and _t_vuelta - _t_sombrero < 1.5,
			"t3_derrota: la cámara se queda ≈ 1 s en el sombrero antes de volver al caballero", "%.2f s después del 84" % (_t_vuelta - _t_sombrero))
	_comprobar(cam.nivel_efectivo() == CamaraIso.Zoom.NORMAL and not cam.zoom_bloqueado() and not cam.enfocando(),
			"t3_derrota: la cámara vuelve al caballero con el zoom normal y libre", "nivel %d, enfoque %.2f, bloqueado %s" % [cam.nivel_efectivo(), cam.peso_enfoque, cam.zoom_bloqueado()])
	var naranja := true
	for l in combate.vuelo.braseros.luces:
		naranja = naranja and absf(l.light_color.r - LuzParpadeo.COLOR.r) + absf(l.light_color.g - LuzParpadeo.COLOR.g) + absf(l.light_color.b - LuzParpadeo.COLOR.b) < 0.1
	_comprobar(naranja and not combate.vuelo.braseros.violeta, "t3_derrota: los braseros vuelven a naranja")
	_comprobar(not interfaz.barra_jefe().visible, "t3_derrota: la barra de vida del jefe se ha ido")
	_comprobar(combate.sello_entrada.esta_bloqueando() and combate.sello_salida.esta_bloqueando(), "t3_derrota: los dos sellos siguen ardiendo")
	var ins := combate.derrota.inspeccion
	_comprobar(is_instance_valid(ins.interactuable) and ins.interactuable.activo and ins.interactuable.texto_clave == &"t3_inspeccionar",
			"t3_derrota: el sombrero se puede inspeccionar (aviso `t3_inspeccionar`)")
	_grabando = false
	_comprobar(not jugador.invulnerable_guion and jugador.con_control(), "t3_derrota: el caballero ya puede ser herido y tiene el control")
	_comprobar(EstadoJuego.esperanza >= esperanza_antes and not EstadoJuego.sombrero_inspeccionado, "t3_derrota: aún sin inspeccionar")
	_terminar()


## Con `--capturas=<carpeta>`: todos los fotogramas desde un instante antes del golpe hasta 7,5 s de juego después, para montar el GIF
## de la derrota (`grab_NNNN.png`). Sin `--capturas`, no hace nada.
var _grabando := false


func _grabar() -> void:
	if _capturas == "":
		return
	_grabando = true
	var n := 0
	while _grabando:
		await RenderingServer.frame_post_draw
		n += 1
		var img := get_viewport().get_texture().get_image()
		img.resize(640, 360, Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/grab_%04d.png" % [_capturas, n])
