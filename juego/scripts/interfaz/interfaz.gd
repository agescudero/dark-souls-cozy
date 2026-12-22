class_name Interfaz
extends CanvasLayer
## Capa 2D por encima del juego: vida y maná, chuleta de controles, mensajes, fundido a negro, menú de pausa
## y menú de equipo. La esperanza (arriba a la derecha) la lleva su componente ContadorEsperanza y el oro (abajo a la
## derecha), ContadorOro; los textos del
## tutorial (aviso, mensaje narrativo, aviso flotante de interacción y panel), su componente Mensajes. Escucha las señales del jugador (vida, maná, muerte, sin maná): el jugador no sabe que
## existe una interfaz, solo avisa de lo que le pasa («señales hacia arriba», ver docs/arquitectura.md).

@export var jugador: Jugador
## La chuleta de controles de abajo a la izquierda. En el tutorial se oculta: allí se enseña paso a paso.
@export var mostrar_chuleta := true
## Una escena del nivel impide abrir el menú de equipo y curarse (la cinemática y el final del tutorial).
var menu_bloqueado := false

var _negro: ColorRect
var _mensaje: Label
var _pips: Array[Polygon2D] = []
var _pausa: Control
var _boton_continuar: Button
var _mana: Array[Polygon2D] = []
var _fila_mana: Node2D
var _equipo: Control
var _botones_equipo: Array[Button] = []
var _texto_equipo: Label
var _aviso_equipo: Label
var _reglas_equipo: Label
var _mensajes: Mensajes
var _contador: ContadorEsperanza
var _aviso_curar := false  ## el aviso «Cúrate» está en pantalla
var _oro: ContadorOro
var _cine: Cine
var _rotulo_zona: RotuloZona
var _barra_jefe: BarraJefe
var _t_negro: Tween

const COLOR_LLENO := Color(0.86, 0.25, 0.2)
const COLOR_VACIO := Color(0.2, 0.18, 0.2, 0.7)
const COLOR_MANA := Color(0.3, 0.55, 1.0)
const MAX_ROMBOS := 4  ## 3 de base + 1 de la coraza
const T_AVISO_CURAR := 6.0  ## s que se queda «Cúrate con Y» (salvo que se cure antes)


func _ready() -> void:
	add_to_group(&"interfaz")
	var ayuda := Label.new()
	ayuda.text = ("Mando: stick mover · A saltar · B rodar (mantener: correr) · X / RB atacar · RT defender (+ atacar = parry) · R3 fijar · stick der. ← → cambiar de enemigo · cruceta ← → atuendo · cruceta ↓ guardar armas · stick der. ↑ ↓ zoom · Y / △ curar (gasta esperanza) · Start equipo · Back / Select pausa\n"
			+ "Teclado: WASD mover (Ctrl caminar) · Espacio saltar · Shift rodar (mantener: correr) · J atacar · K defender · Q fijar · rueda cambiar de enemigo (con uno fijado; si no, zoom) · ← → atuendo · ↓ guardar armas · RePág AvPág zoom · F curar · I / Tab equipo · R reiniciar · Esc pausa")
	ayuda.add_theme_font_size_override(&"font_size", 15)
	ayuda.add_theme_color_override(&"font_color", Color(0.95, 0.92, 0.85, 0.75))
	ayuda.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.6))
	add_child(ayuda)
	ayuda.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	ayuda.visible = mostrar_chuleta

	# Vida: hasta cuatro rombos arriba a la izquierda (se ven tantos como vida máxima)
	for i in MAX_ROMBOS:
		var marco := Polygon2D.new()
		marco.polygon = _rombo(17.0)
		marco.color = Color(0.05, 0.05, 0.07, 0.8)
		marco.position = Vector2(34 + i * 38, 34)
		add_child(marco)
		var p := Polygon2D.new()
		p.polygon = _rombo(12.0)
		p.color = COLOR_LLENO
		marco.add_child(p)
		_pips.append(p)
	# Maná (solo con la túnica): tres rombos azules más pequeños bajo la vida
	_fila_mana = Node2D.new()
	_fila_mana.visible = false
	add_child(_fila_mana)
	for i in 3:
		var marco := Polygon2D.new()
		marco.polygon = _rombo(12.0)
		marco.color = Color(0.05, 0.05, 0.07, 0.8)
		marco.position = Vector2(34 + i * 30, 70)
		_fila_mana.add_child(marco)
		var p := Polygon2D.new()
		p.polygon = _rombo(8.5)
		p.color = COLOR_MANA
		marco.add_child(p)
		_mana.append(p)

	_mensaje = Label.new()
	_mensaje.add_theme_font_size_override(&"font_size", 54)
	_mensaje.add_theme_color_override(&"font_color", Color(0.92, 0.78, 0.5))
	_mensaje.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.8))
	_mensaje.add_theme_constant_override(&"shadow_offset_y", 3)
	_mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mensaje.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mensaje.modulate.a = 0.0
	add_child(_mensaje)
	_mensaje.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_negro = ColorRect.new()
	_negro.color = Color(0.04, 0.04, 0.06, 0.0)
	_negro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_negro)

	_mensajes = Mensajes.new()
	_mensajes.name = "Mensajes"
	add_child(_mensajes)
	move_child(_mensajes, _negro.get_index())  # por debajo del fundido a negro

	_contador = ContadorEsperanza.new()
	_contador.name = "ContadorEsperanza"
	add_child(_contador)
	move_child(_contador, _mensajes.get_index())
	EstadoJuego.esperanza_cambiada.connect(_al_cambiar_esperanza)

	_barra_jefe = BarraJefe.new()
	_barra_jefe.name = "BarraJefe"
	add_child(_barra_jefe)
	move_child(_barra_jefe, _mensajes.get_index())  # por debajo de los textos y del fundido

	_cine = Cine.new()
	_cine.name = "Cine"
	add_child(_cine)
	move_child(_cine, 0)  # por debajo de todo: el desaturado no tiñe la vida ni los textos

	_rotulo_zona = RotuloZona.new()
	_rotulo_zona.name = "RotuloZona"
	_rotulo_zona.vigilar(_mensajes, _cine, _negro)
	add_child(_rotulo_zona)
	move_child(_rotulo_zona, _mensajes.get_index())  # por debajo de los textos y del fundido

	if jugador:
		jugador.vida_cambiada.connect(_on_vida)
		jugador.interaccion.cambiado.connect(_mensajes.mostrar_flotante)
		jugador.mana_cambiado.connect(_on_mana)
		jugador.murio.connect(mensaje.bind("Has caído", 2.6))
		jugador.sin_mana.connect(_temblar_mana)
		jugador.curar_sin_esperanza.connect(_contador.parpadear)

	# La interfaz sigue funcionando con el árbol en pausa (get_tree().paused congela todo lo demás).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_crear_pausa()
	_crear_equipo()
	# Oro (tarea mas-mejoras-tutorial): abajo a la derecha, justo encima del menú de equipo (ahí se ve siempre).
	_oro = ContadorOro.new()
	_oro.name = "ContadorOro"
	add_child(_oro)
	move_child(_oro, _equipo.get_index() + 1)


func _rombo(r: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -r), Vector2(r * 0.8, 0), Vector2(0, r), Vector2(-r * 0.8, 0)])


func _on_vida(vida: int, maxima: int) -> void:
	for i in _pips.size():
		var p := _pips[i]
		p.get_parent().visible = i < maxima
		var lleno := i < vida
		if not lleno and p.color == COLOR_LLENO:  # el que se acaba de perder parpadea y encoge
			var t := create_tween()
			t.tween_property(p, "scale", Vector2(1.6, 1.6), 0.06)
			t.tween_property(p, "scale", Vector2.ONE, 0.15)
		p.color = COLOR_LLENO if lleno else COLOR_VACIO
	_avisar_curar(vida)


## La primera llamita de la partida: mensaje narrativo, una sola vez (el contador lo enseña ContadorEsperanza). Vale en el
## tutorial y en la demo (antes lo sacaba solo el tutorial; en la demo los enemigos sueltan llamitas: tarea esperanza-enemigos).
func _al_cambiar_esperanza(total: int) -> void:
	if total > 0 and not EstadoJuego.esperanza_vista:
		EstadoJuego.esperanza_vista = true
		mostrar_mensaje_narrativo(tr(&"esperanza_01"))


## Primera vez que quedan 2 rombos o menos: «Cúrate con Y» (la mecánica de la esperanza). Se quita al curarse.
func _avisar_curar(vida: int) -> void:
	if Curacion.debe_avisar(vida, EstadoJuego.curar_visto):
		EstadoJuego.curar_visto = true
		_aviso_curar = true
		_mensajes.mostrar_aviso(tr(&"tut_curar"), T_AVISO_CURAR)
	elif _aviso_curar and vida > Curacion.VIDA_AVISO:
		_aviso_curar = false
		_mensajes.ocultar_aviso()


func _on_mana(mana: int, maxima: int) -> void:
	_fila_mana.visible = maxima > 0
	for i in _mana.size():
		var p := _mana[i]
		var lleno := i < mana
		if lleno and p.color != COLOR_MANA and _fila_mana.visible:  # el que se recupera se hincha un momento
			var t := create_tween()
			t.tween_property(p, "scale", Vector2(1.5, 1.5), 0.08)
			t.tween_property(p, "scale", Vector2.ONE, 0.18)
		p.color = COLOR_MANA if lleno else COLOR_VACIO


## Atacar con el bastón sin maná: la fila de maná tiembla.
func _temblar_mana() -> void:
	var t := create_tween()
	for _k in 3:
		t.tween_property(_fila_mana, "position:x", 4.0, 0.03)
		t.tween_property(_fila_mana, "position:x", -4.0, 0.03)
	t.tween_property(_fila_mana, "position:x", 0.0, 0.03)


func mensaje(texto: String, duracion: float) -> void:
	_mensaje.text = texto
	var t := create_tween()
	t.tween_property(_mensaje, "modulate:a", 1.0, 0.4)
	t.tween_interval(duracion)
	t.tween_property(_mensaje, "modulate:a", 0.0, 0.5)


## Negro de golpe (sin transición): para empezar un nivel a oscuras y aclararlo con fundido().
func poner_negro(opacidad: float) -> void:
	if _t_negro:
		_t_negro.kill()
	_negro.color.a = opacidad


# --- Textos del tutorial (los lleva el componente Mensajes) -------------------------------------

## Aviso abajo en el centro durante «segundos». No bloquea. Las marcas {accion} salen como iconos.
func mostrar_aviso(texto: String, segundos: float) -> void:
	_mensajes.mostrar_aviso(texto, segundos)


func ocultar_aviso() -> void:
	_mensajes.ocultar_aviso()


## Texto del aviso visible ahora mismo ("" si no hay). Lo usan los tutoriales para recuperar el suyo tras otro aviso.
func aviso_visible() -> String:
	return _mensajes.aviso_visible()


## El contador de esperanza parpadea: se ha pedido gastar la que no hay.
func parpadear_esperanza() -> void:
	_contador.parpadear()


## Mensaje centrado en el tercio superior: entra en 0,6 s, se queda 3,5 s y sale en 0,8 s. No bloquea.
func mostrar_mensaje_narrativo(texto: String) -> void:
	_mensajes.mostrar_mensaje_narrativo(texto)


## El nombre de la zona a la que se acaba de llegar, en grande y con su sonido (clave de textos.csv).
func mostrar_rotulo_zona(clave: StringName) -> void:
	_rotulo_zona.mostrar(clave)


func rotulo_zona() -> RotuloZona:
	return _rotulo_zona


## Panel modal (estilo «pergamino» o «tutorial»): pausa el juego hasta que se cierra con «confirmar» (no antes de
## 0,8 s). Con await, espera a que se cierre.
func mostrar_panel(texto: String, estilo: StringName) -> void:
	await _mensajes.mostrar_panel(texto, estilo)
	if jugador:
		jugador.ignorar_entrada(0.2)  # «confirmar» es también saltar (A, Espacio)


func panel_abierto() -> bool:
	return _mensajes.panel_abierto()


func mensajes() -> Mensajes:
	return _mensajes


func contador_oro() -> ContadorOro:
	return _oro


func contador_esperanza() -> ContadorEsperanza:
	return _contador


## La barra de vida de un jefe (componente BarraJefe): `mostrar()`, `poner()`, `ocultar()` o `vincular()`.
func barra_jefe() -> BarraJefe:
	return _barra_jefe


## Barras de cine y desaturado (componente Cine).
func cine() -> Cine:
	return _cine


func fundido(opacidad: float, duracion: float) -> void:
	if _t_negro:
		_t_negro.kill()
	_t_negro = create_tween()
	_t_negro.tween_property(_negro, "color:a", opacidad, duracion)
	await _t_negro.finished


# --- Pausa ------------------------------------------------------------------------

## Antes que la GUI: el botón de equipo abre y cierra su menú (Tab movería el foco), y ← → cambian la
## pieza de la ranura seleccionada.
func _input(evento: InputEvent) -> void:
	if _mensajes.panel_abierto():
		# Con el panel abierto nada llega al juego ni a los menús: solo «confirmar» lo cierra.
		if evento.is_pressed() and not evento.is_echo():
			_mensajes.entrada_panel(evento)
			_consumir()
		return
	# Y es a la vez «interactuar» y «curar»: si hay algo delante con su aviso, interactúa y no cura.
	if evento.is_action_pressed(&"interactuar") and not get_tree().paused and jugador and jugador.con_control() \
			and jugador.interaccion.interactuar():
		_consumir()
	elif evento.is_action_pressed(&"curar") and not get_tree().paused and _menu_permitido():
		jugador.curarse.intentar()
		_consumir()
	elif evento.is_action_pressed(&"equipo") and not _pausa.visible and (_equipo.visible or _menu_permitido()):
		abrir_equipo(not _equipo.visible)
		_consumir()
	elif _equipo.visible and _es_volver(evento):  # aquí, antes de que la GUI pueda quedarse el evento
		abrir_equipo(false)
		_consumir()
	elif _equipo.visible and (evento.is_action_pressed(&"ui_left") or evento.is_action_pressed(&"ui_right")):
		var i := _botones_equipo.find(get_viewport().gui_get_focus_owner())
		if i >= 0:
			_cambiar_pieza(i, -1 if evento.is_action_pressed(&"ui_left") else 1)
		_consumir()


## El menú de equipo no se abre mientras una escena del nivel lleva al caballero (despertar, recoger...).
func _menu_permitido() -> bool:
	return jugador != null and jugador.con_control() and not menu_bloqueado


## Marca la pulsación como atendida (que no llegue a nadie más). Si un botón acaba de sacar la interfaz del
## árbol (Reiniciar), ya no hay viewport y no hace falta.
func _consumir() -> void:
	var vp := get_viewport()
	if vp:
		vp.set_input_as_handled()


## Círculo / B (acción «volver») o Esc (ui_cancel): cierra el menú abierto.
func _es_volver(evento: InputEvent) -> bool:
	return evento.is_action_pressed(&"volver") or evento.is_action_pressed(&"ui_cancel")


func _unhandled_input(evento: InputEvent) -> void:
	if _equipo.visible and (evento.is_action_pressed(&"pausa") or _es_volver(evento)):
		abrir_equipo(false)
		_consumir()
	elif evento.is_action_pressed(&"pausa"):
		# El botón de pausa siempre alterna: en el menú, reanuda esté donde esté la selección.
		pausar(not get_tree().paused)
		_consumir()
	elif not get_tree().paused:
		return
	elif _es_volver(evento):
		pausar(false)
		_consumir()
	elif not evento is InputEventMouseButton \
			and (evento.is_action_pressed(&"atacar") or evento.is_action_pressed(&"saltar")):
		# Atacar o saltar eligen la opción seleccionada (A y Enter ya lo hacen por ser ui_accept).
		var b := get_viewport().gui_get_focus_owner() as Button
		if b:
			b.pressed.emit()
		_consumir()


func pausar(si: bool) -> void:
	get_tree().paused = si
	_pausa.visible = si
	if si:
		_boton_continuar.grab_focus()  # con el foco puesto, el mando navega con la cruceta y acepta con A
	elif jugador:
		jugador.ignorar_entrada(0.15)  # que el botón que cierra el menú no se convierta en un ataque o un salto


func _crear_pausa() -> void:
	_pausa = ColorRect.new()
	(_pausa as ColorRect).color = Color(0.03, 0.03, 0.05, 0.6)
	_pausa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pausa.visible = false
	add_child(_pausa)
	var caja := VBoxContainer.new()
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override(&"separation", 14)
	caja.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pausa.add_child(caja)
	var titulo := Label.new()
	titulo.text = "Pausa"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override(&"font_size", 54)
	titulo.add_theme_color_override(&"font_color", Color(0.92, 0.78, 0.5))
	caja.add_child(titulo)
	_boton_continuar = _boton(caja, "Continuar", func() -> void: pausar(false))
	_boton(caja, "Reiniciar", func() -> void:
		get_tree().paused = false
		EstadoJuego.reiniciar_partida()
		# Aplazado: recargar en mitad del manejo de la pulsación saca a esta interfaz del árbol y lo que
		# quede de la función (marcar la pulsación como atendida) fallaría sin viewport.
		get_tree().reload_current_scene.call_deferred())
	_boton(caja, "Salir", func() -> void: Sonidos.salir())


func _boton(padre: Control, texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(240, 48)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override(&"font_size", 24)
	b.pressed.connect(accion)
	padre.add_child(b)
	return b


# --- Equipo ----------------------------------------------------------------------
# Panel a la izquierda (el personaje se sigue viendo en el centro y cambia de aspecto al momento).
# Una fila por ranura; ↑ ↓ elige ranura, ← → (o atacar/A) cambia la pieza. Pausa el juego.

func abrir_equipo(si: bool) -> void:
	if not jugador:
		return
	get_tree().paused = si
	_equipo.visible = si
	_oro.menu_equipo(si)
	if si:
		_aviso_equipo.text = ""
		_refrescar_equipo()
		_botones_equipo[0].grab_focus()
	else:
		jugador.ignorar_entrada(0.15)


func _cambiar_pieza(fila: int, sentido: int) -> void:
	# Tipos explícitos: al reiniciar la escena, Godot vuelve a analizar el script y no siempre sabe deducirlos.
	var ranura: Equipo.Ranura = fila as Equipo.Ranura
	var pieza: StringName = jugador.equipo.siguiente(ranura, sentido)
	if pieza == jugador.equipo.pieza(ranura):
		return
	if ranura == Equipo.Ranura.VESTIMENTA and not jugador.puede_cambiar_vestimenta():
		jugador.negar_arcano()  # vista arcana: sobre suelo arcano no se cambia de túnica a coraza ni al revés
		return
	var quitadas: Array[StringName] = jugador.equipar(ranura, pieza)
	var nombres: Array[String] = []
	for q in quitadas:
		nombres.append(Equipo.datos(q).nombre)
	_aviso_equipo.text = ("Guardado (no va con %s): %s" % [Equipo.datos(pieza).nombre.to_lower(), ", ".join(nombres)]) \
			if not nombres.is_empty() else ""
	_refrescar_equipo()


func _refrescar_equipo() -> void:
	var e: Equipo = jugador.equipo
	var lineas: Array[String] = []
	for r: int in Equipo.OPCIONES:
		var p: StringName = e.pieza(r as Equipo.Ranura)
		var datos := Equipo.datos(p)
		_botones_equipo[r].text = "◀   %s   ▶" % datos.nombre
		if datos.descripcion != "":
			lineas.append("%s: %s" % [datos.nombre, datos.descripcion])
	if e.arma == Equipo.NADA:
		lineas.append("Sin arma, atacar no hace nada.")
	if e.defensa == Equipo.NADA:
		lineas.append("Sin escudo no hay guardia ni parry.")
	_texto_equipo.text = "\n".join(lineas)
	# Las reglas hablan de la túnica y el bastón: solo si ya se tienen (en el tutorial, no).
	_reglas_equipo.visible = e.tiene(Equipo.TUNICA) or e.tiene(Equipo.BASTON)


func _crear_equipo() -> void:
	_equipo = ColorRect.new()
	(_equipo as ColorRect).color = Color(0.03, 0.03, 0.05, 0.35)
	_equipo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_equipo.visible = false
	add_child(_equipo)
	var panel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.07, 0.06, 0.08, 0.88)
	estilo.border_color = Color(0.92, 0.78, 0.5, 0.6)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(24)
	panel.add_theme_stylebox_override(&"panel", estilo)
	panel.position = Vector2(36, 120)  # estrecho y a la izquierda: el personaje (centro de pantalla) se ve
	_equipo.add_child(panel)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override(&"separation", 14)
	panel.add_child(caja)
	var titulo := Label.new()
	titulo.text = "Equipo"
	titulo.add_theme_font_size_override(&"font_size", 38)
	titulo.add_theme_color_override(&"font_color", Color(0.92, 0.78, 0.5))
	caja.add_child(titulo)
	for r: int in Equipo.OPCIONES:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override(&"separation", 16)
		caja.add_child(fila)
		var etiqueta := Label.new()
		etiqueta.text = Equipo.NOMBRE_RANURA[r]
		etiqueta.custom_minimum_size = Vector2(120, 0)
		etiqueta.add_theme_font_size_override(&"font_size", 21)
		fila.add_child(etiqueta)
		var fila_i := r
		var b := _boton(fila, "", func() -> void: _cambiar_pieza(fila_i, 1))
		b.custom_minimum_size = Vector2(310, 44)
		b.add_theme_font_size_override(&"font_size", 21)
		_botones_equipo.append(b)
	_aviso_equipo = Label.new()
	_aviso_equipo.add_theme_font_size_override(&"font_size", 16)
	_ajustar(_aviso_equipo)
	_aviso_equipo.add_theme_color_override(&"font_color", Color(1.0, 0.6, 0.45))
	caja.add_child(_aviso_equipo)
	_texto_equipo = Label.new()
	_texto_equipo.add_theme_font_size_override(&"font_size", 16)
	_ajustar(_texto_equipo)
	_texto_equipo.add_theme_color_override(&"font_color", Color(0.9, 0.88, 0.82, 0.85))
	caja.add_child(_texto_equipo)
	_reglas_equipo = Label.new()
	_reglas_equipo.text = ("Espada y escudo: solo con la coraza · Bastón: solo con la túnica\n"
			+ "↑ ↓ ranura · ← → o atacar: cambiar · △ / Y, I o Tab: cerrar")
	_reglas_equipo.add_theme_font_size_override(&"font_size", 14)
	_ajustar(_reglas_equipo)
	_reglas_equipo.add_theme_color_override(&"font_color", Color(0.75, 0.72, 0.68, 0.8))
	caja.add_child(_reglas_equipo)


func _ajustar(l: Label) -> void:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(446, 0)
