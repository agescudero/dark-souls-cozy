extends "res://pruebas/prueba.gd"
## Iconos de botón en los textos (autoload IconosEntrada; tutorial-v1, CA5).


func _iconos() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"IconosEntrada")


func prueba_formatear() -> void:
	var ic := _iconos()
	comprobar(ic != null, "existe el autoload IconosEntrada")
	if not ic:
		return
	iguales(ic.formatear("Pulsa {atacar}"), "Pulsa [img=30x30]res://ui/iconos/xbox/x.svg[/img]",
			"«{atacar}» es el icono de X de Xbox")
	iguales(ic.formatear("{bloquear} Protegerte"), "[img=30x30]res://ui/iconos/xbox/rt.svg[/img] Protegerte",
			"«{bloquear}» es RT (la guardia del juego), no LB")
	iguales(ic.formatear("Sin marcas"), "Sin marcas", "un texto sin marcas no cambia")
	iguales(ic.formatear("Pulsa {inventada} ya"), "Pulsa {inventada} ya", "una marca desconocida se deja tal cual (y avisa)")
	iguales(ic.formatear_para("{interactuar} Leer", ic.Familia.TECLADO), "[b]E[/b] Leer",
			"sin iconos de teclado, se escribe la tecla")


## Cada marca de Xbox tiene su SVG, y las tres familias tienen las mismas marcas.
func prueba_tablas_completas() -> void:
	var ic := _iconos()
	if not ic:
		return
	var xbox: Dictionary = ic.TABLAS[ic.Familia.XBOX]
	for marca: StringName in xbox:
		comprobar(ic.ruta_icono(xbox[marca], ic.Familia.XBOX) != "", "«{%s}» tiene icono de Xbox" % marca)
		for f: int in [ic.Familia.PLAYSTATION, ic.Familia.TECLADO]:
			comprobar((ic.TABLAS[f] as Dictionary).has(marca), "«{%s}» está en la tabla de %s" % [marca, ic.Familia.keys()[f]])
	for nombre: String in ["a", "b", "x", "y", "lb", "rb", "rt", "stick", "start", "back"]:
		comprobar(ResourceLoader.exists("res://ui/iconos/xbox/%s.svg" % nombre), "existe el icono %s.svg" % nombre)


## Marcas de los botones nuevos (curar-tutorial-esperanza-menus): Y cura, Start es el equipo y Back la pausa.
func prueba_marcas_de_menu_y_curar() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear("{curar}"), "[img=30x30]res://ui/iconos/xbox/y.svg[/img]", "«{curar}» es Y")
	iguales(ic.formatear("{equipo}"), "[img=30x30]res://ui/iconos/xbox/start.svg[/img]", "«{equipo}» es Start")
	iguales(ic.formatear("{pausa}"), "[img=30x30]res://ui/iconos/xbox/back.svg[/img]", "«{pausa}» es Back")
	iguales(ic.formatear_para("{curar}", ic.Familia.TECLADO), "[b]F[/b]", "en teclado, «{curar}» es F")


## Marca {fijar} (tarea pulido-tutorial): R3 en Xbox (icono propio), «R3» escrito en PlayStation y Q en teclado.
func prueba_marca_fijar() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear("{fijar}"), "[img=30x30]res://ui/iconos/xbox/r3.svg[/img]", "«{fijar}» es R3 en Xbox")
	iguales(ic.formatear_para("{fijar}", ic.Familia.PLAYSTATION), "[b]R3[/b]", "en PlayStation se escribe R3")
	iguales(ic.formatear_para("{fijar}", ic.Familia.TECLADO), "[b]Q[/b]", "en teclado, «{fijar}» es Q")
	comprobar(ResourceLoader.exists("res://ui/iconos/xbox/r3.svg"), "existe el icono r3.svg")


func prueba_familia_cambiada() -> void:
	var ic := _iconos()
	if not ic:
		return
	var avisos: Array[int] = []
	var al_cambiar := func(f: int) -> void: avisos.append(f)
	ic.familia_cambiada.connect(al_cambiar)
	ic.familia_actual = ic.Familia.PLAYSTATION
	iguales(ic.formatear("{atacar}"), "[b]▢[/b]", "con PlayStation, atacar es el cuadrado")
	ic.familia_actual = ic.Familia.PLAYSTATION
	ic.familia_actual = ic.Familia.XBOX
	ic.familia_cambiada.disconnect(al_cambiar)
	iguales(avisos.size(), 2, "familia_cambiada avisa solo cuando cambia de verdad")


## Marca {atuendo} (tarea atuendo-rapido): la cruceta ← → en Xbox (icono propio), «◀ ▶» en PlayStation y «← →» en teclado.
func prueba_marca_atuendo() -> void:
	var ic := _iconos()
	if not ic:
		return
	iguales(ic.formatear_para("{atuendo}", ic.Familia.XBOX), "[img=30x30]res://ui/iconos/xbox/cruceta_lr.svg[/img]", "«{atuendo}» es la cruceta en Xbox")
	iguales(ic.formatear_para("{atuendo}", ic.Familia.PLAYSTATION), "[b]◀ ▶[/b]", "en PlayStation se escribe ◀ ▶")
	iguales(ic.formatear_para("{atuendo}", ic.Familia.TECLADO), "[b]← →[/b]", "en teclado, «{atuendo}» es ← →")
	comprobar(ResourceLoader.exists("res://ui/iconos/xbox/cruceta_lr.svg"), "existe el icono cruceta_lr.svg")
