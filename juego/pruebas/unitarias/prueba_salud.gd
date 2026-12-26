extends "res://pruebas/prueba.gd"
## Salud del proyecto: scripts compilan con tipos, ficha de cada archivo, mapa de cobertura y presupuesto de triángulos.


# ══ de prueba_proyecto ══
func prueba_scripts_compilan() -> void:
	for ruta in _archivos("res://scripts", ".gd") + _archivos("res://utilidades", ".gd") + _archivos("res://pruebas", ".gd"):
		var s := load(ruta) as GDScript
		comprobar(s != null and s.can_instantiate(), "compila %s" % ruta)


func prueba_escenas_se_instancian() -> void:
	for ruta in _archivos("res://escenas", ".tscn"):
		var escena := load(ruta) as PackedScene
		comprobar(escena != null, "se carga %s" % ruta)
		if escena:
			var n := escena.instantiate()
			comprobar(n != null, "se instancia %s" % ruta)
			if n:
				n.free()


func prueba_escenas_sin_codigo_de_pruebas() -> void:
	for ruta in _archivos("res://escenas", ".tscn"):
		var texto := FileAccess.get_file_as_string(ruta)
		comprobar(not texto.contains("res://pruebas/"), "%s no usa nada de pruebas/" % ruta)


func prueba_tipado_obligatorio() -> void:
	iguales(ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration"), 2,
			"declarar sin tipo es un error de compilación")


func prueba_controles() -> void:
	# Acción → necesita botón o eje de mando (todas necesitan tecla; fijar_izq y fijar_der son solo del stick y la rueda es del ratón: ver sin_tecla). Reiniciar no va en el mando: se hace desde la
	# pausa (curar-tutorial-esperanza-menus; el mapa de los menús lo prueba prueba_controles).
	var acciones := {
		&"mover_izq": true, &"mover_der": true, &"mover_arriba": true, &"mover_abajo": true,
		&"saltar": true, &"rodar": true, &"atacar": true, &"defender": true, &"fijar": true,
		&"fijar_izq": true, &"fijar_der": true, &"atuendo_sig": true, &"atuendo_ant": true, &"rueda_arriba": false, &"rueda_abajo": false, &"zoom_cerca": true, &"zoom_lejos": true, &"volver": true, &"reiniciar": false, &"pausa": true, &"equipo": true,
		&"interactuar": true, &"confirmar": true, &"curar": true,
	}
	var sin_tecla: Array[StringName] = [&"fijar_izq", &"fijar_der", &"rueda_arriba", &"rueda_abajo"]
	for a: StringName in acciones:
		comprobar(InputMap.has_action(a), "existe la acción «%s»" % a)
		if not InputMap.has_action(a):
			continue
		var tecla := false
		var mando := false
		for ev: InputEvent in InputMap.action_get_events(a):
			tecla = tecla or ev is InputEventKey
			mando = mando or ev is InputEventJoypadButton or ev is InputEventJoypadMotion
		if a not in sin_tecla:
			comprobar(tecla, "«%s» tiene tecla" % a)
		if acciones[a]:
			comprobar(mando, "«%s» tiene botón de mando" % a)
	comprobar(_tiene_boton(&"volver", JOY_BUTTON_B), "círculo / B cierra menús («volver»)")
	comprobar(_tiene_boton(&"confirmar", JOY_BUTTON_A), "A confirma en los paneles")


func prueba_sonidos() -> void:
	var s: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"Sonidos")
	comprobar(s != null, "existe el autoload Sonidos")
	if not s:
		return
	for ev: StringName in s.EVENTOS:
		var banco: Array = s._bancos.get(ev, [])
		comprobar(not banco.is_empty(), "el evento «%s» tiene sonido (real o provisional)" % ev)


func _tiene_boton(accion: StringName, boton: JoyButton) -> bool:
	for ev: InputEvent in InputMap.action_get_events(accion):
		if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == boton:
			return true
	return false


func _archivos(carpeta: String, extension: String) -> Array[String]:
	var lista: Array[String] = []
	for f in ResourceLoader.list_directory(carpeta):
		if f.ends_with("/"):
			lista.append_array(_archivos(carpeta.path_join(f.trim_suffix("/")), extension))
		elif f.ends_with(extension):
			lista.append(carpeta.path_join(f))
	return lista


## El juego arranca en el menú de inicio (elegir tutorial o demo); «--demo» va directo a la demo, «--tutorial» al
## tutorial, y los guiones del piloto a la escena para la que se escribieron (tarea tutorial-v1).
func prueba_escena_inicial() -> void:
	var arranque := load("res://scripts/nucleo/arranque.gd") as GDScript
	iguales(ProjectSettings.get_setting("application/run/main_scene"), "res://escenas/menu_inicio.tscn",
			"la escena principal es el menú de inicio")
	iguales(arranque.escena_inicial(PackedStringArray()), "res://escenas/menu_inicio.tscn", "sin opciones, el menú")
	iguales(arranque.escena_inicial(PackedStringArray(["--tutorial"])), "res://escenas/tutorial.tscn",
			"con --tutorial, el tutorial")
	iguales(arranque.escena_inicial(PackedStringArray(["--demo"])), "res://escenas/demo.tscn", "con --demo, la demo")
	iguales(arranque.escena_inicial(PackedStringArray(["--piloto", "--guion=zoom"])), "res://escenas/demo.tscn",
			"los guiones de siempre, en la demo")
	iguales(arranque.escena_inicial(PackedStringArray(["--piloto", "--guion=tutorial_recorrido"])),
			"res://escenas/tutorial.tscn", "los guiones «tutorial_*», en el tutorial")


## Menú de inicio: tres botones, Tutorial (con el foco, para el mando), Demo y Avanzar (tutorial con avance), cada uno hacia su escena.
func prueba_menu_inicio() -> void:
	var escena := load("res://escenas/menu_inicio.tscn") as PackedScene
	comprobar(escena != null, "existe el menú de inicio")
	if escena == null:
		return
	var menu := escena.instantiate()
	var botones: Array[Button] = []
	for n: Node in menu.find_children("*", "Button", true, false):
		botones.append(n as Button)
	iguales(botones.size(), 12, "el menú tiene doce botones: tres en el principal y nueve en el submenú de Avanzar")
	var destinos: Array[String] = []
	for b: Button in botones:
		destinos.append(String(b.get_meta(&"escena", "")))
	var con_destino: Array[String] = []
	for d: String in destinos:
		if d != "":
			con_destino.append(d)
	var esperados: Array[String] = ["res://escenas/tutorial.tscn", "res://escenas/demo.tscn"]
	for i in 8:
		esperados.append("res://escenas/tutorial.tscn")
	iguales(con_destino, esperados,
			"el primero lleva al tutorial, el segundo a la demo y los ocho saltos de Avanzar otra vez al tutorial (Avanzar y Volver no llevan a ninguna escena)")
	menu.free()


# ══ de prueba_conocimiento ══
## Carpetas que no se recorren (versiones antiguas, cachés).
const IGNORADAS: Array[String] = ["historico", "__pycache__", ".godot"]

var _raiz := ""


func _init() -> void:
	_raiz = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()


func prueba_archivos_en_fichas_de_estructura() -> void:
	var texto := _texto_de_fichas(_raiz.path_join("ia/conocimiento/estructura"))
	comprobar(texto != "", "hay fichas en ia/conocimiento/estructura/")
	if texto == "":
		return
	var faltan: Array[String] = []
	var con_extension: Array[String] = []
	con_extension.append_array(_buscar("juego/scripts", [".gd"]))
	con_extension.append_array(_buscar("juego/escenas", [".tscn"]))
	con_extension.append_array(_buscar("juego/arte", [".gd", ".gdshader", ".gdshaderinc"]))
	con_extension.append_array(_buscar("juego/utilidades", [".gd"]))
	con_extension.append_array(_buscar("arte", [".py"]))
	for ruta: String in con_extension:
		var nombre := ruta.get_file()
		if not (texto.contains("`%s`" % nombre) or texto.contains("/%s`" % nombre)):
			faltan.append(ruta)
	var pruebas: Array[String] = []
	pruebas.append_array(_buscar("juego/pruebas/guiones", [".gd"]))
	pruebas.append_array(_buscar("juego/pruebas/unitarias", [".gd"]))
	for ruta: String in pruebas:
		if not texto.contains("`%s`" % ruta.get_file().get_basename()):
			faltan.append(ruta)
	comprobar(faltan.is_empty(), "cada archivo del juego y del arte está en su ficha de ia/conocimiento/estructura/",
			"faltan: " + ", ".join(faltan))


func prueba_fichas_en_su_indice() -> void:
	for carpeta: String in ["mecanicas", "estructura"]:
		var dir := _raiz.path_join("ia/conocimiento").path_join(carpeta)
		var indice := FileAccess.get_file_as_string(dir.path_join("INDICE.md"))
		comprobar(indice != "", "existe ia/conocimiento/%s/INDICE.md" % carpeta)
		var fuera: Array[String] = []
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".md") and f != "INDICE.md" and not indice.contains("(%s)" % f):
				fuera.append(f)
		comprobar(fuera.is_empty(), "todas las fichas de %s están en su índice" % carpeta, ", ".join(fuera))


func prueba_enlaces_entre_fichas() -> void:
	var enlace := RegEx.create_from_string("\\]\\(([^)#<>]+\\.md)\\)")
	var rotos: Array[String] = []
	for carpeta: String in ["mecanicas", "estructura"]:
		var dir := _raiz.path_join("ia/conocimiento").path_join(carpeta)
		for f: String in DirAccess.get_files_at(dir):
			if not f.ends_with(".md"):
				continue
			var texto := FileAccess.get_file_as_string(dir.path_join(f))
			for m: RegExMatch in enlace.search_all(texto):
				var destino := dir.path_join(m.get_string(1)).simplify_path()
				if not FileAccess.file_exists(destino):
					rotos.append("%s/%s → %s" % [carpeta, f, m.get_string(1)])
	comprobar(rotos.is_empty(), "los enlaces entre fichas de conocimiento llevan a fichas que existen", ", ".join(rotos))


## Todo el texto de las fichas .md de una carpeta, junto.
func _texto_de_fichas(dir: String) -> String:
	var texto := ""
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".md"):
			texto += FileAccess.get_file_as_string(dir.path_join(f)) + "\n"
	return texto


## Rutas (relativas a la raíz del repo) de los archivos con esas extensiones bajo «carpeta», recursivo.
func _buscar(carpeta: String, extensiones: Array[String]) -> Array[String]:
	var lista: Array[String] = []
	var dir := _raiz.path_join(carpeta)
	if not DirAccess.dir_exists_absolute(dir):
		return lista
	for f: String in DirAccess.get_files_at(dir):
		for ext: String in extensiones:
			if f.ends_with(ext):
				lista.append(carpeta.path_join(f))
				break
	for d: String in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d in IGNORADAS:
			continue
		lista.append_array(_buscar(carpeta.path_join(d), extensiones))
	return lista


# ══ de prueba_cobertura ══
const Seleccion := preload("res://pruebas/seleccion.gd")

const TODOS: Array[String] = ["combate", "arena", "foso", "zonas", "memoria"]
const MAPA := """
# comentario
@humo = memoria
@demo = zonas foso   # cola
@mec.pelea = combate arena
juego/scripts/combate/ | combate arena
juego/scripts/escenario/mapa_x | zonas foso   # cola
juego/scripts/nucleo/ | @humo
juego/audio/ | -
"""


func _elegir(cambios: Array[String], pedidos: Array[String] = []) -> Dictionary:
	return Seleccion.elegir(PackedStringArray(cambios), Seleccion.leer(MAPA), TODOS, Seleccion.bloques(MAPA), pedidos)


func prueba_lectura_del_mapa() -> void:
	var filas := Seleccion.leer(MAPA)
	iguales(filas.size(), 4, "se leen 4 filas (sin comentarios, vacías ni bloques)")
	iguales(filas[1][0], "juego/scripts/escenario/mapa_x", "el prefijo va sin espacios")
	iguales(filas[1][1], ["zonas", "foso"], "los guiones van separados, sin el comentario de cola")


func prueba_une_las_filas_que_encajan() -> void:
	var r := _elegir(["juego/scripts/combate/golpe.gd", "juego/scripts/escenario/mapa_x.gd"])
	iguales(r["guiones"], ["arena", "combate", "foso", "memoria", "zonas"], "unión ordenada de las dos filas y el humo")


func prueba_transversal_pasa_solo_el_humo() -> void:
	var r := _elegir(["juego/scripts/nucleo/efectos.gd"])
	iguales(r["guiones"], ["memoria"], "un archivo compartido pasa el humo, no todo")


func prueba_archivo_sin_fila_pasa_el_humo() -> void:
	var r := _elegir(["juego/scripts/interfaz/nuevo.gd"])
	iguales(r["guiones"], ["memoria"], "sin fila: solo el humo")
	comprobar("cobertura.txt" in r["motivo"], "el motivo lo explica", r["motivo"])


func prueba_bloques_pedidos() -> void:
	var r := _elegir([], ["mec.pelea"])
	iguales(r["guiones"], ["arena", "combate", "memoria"], "el bloque pedido más el humo")
	r = _elegir(["juego/scripts/escenario/mapa_x.gd"], ["mec.pelea"])
	iguales(r["guiones"], ["arena", "combate", "foso", "memoria", "zonas"], "bloque, filas y humo")


func prueba_lectura_de_bloques() -> void:
	var b := Seleccion.bloques(MAPA)
	iguales(b.size(), 3, "tres bloques")
	iguales(b["demo"], ["zonas", "foso"], "sin el comentario de cola")


func prueba_fuera_de_juego_no_cuenta() -> void:
	var r := _elegir(["docs/arquitectura.md", "ia/conocimiento/estructura/pruebas.md", "CLAUDE.md"])
	comprobar(r["guiones"].is_empty(), "docs y fichas no piden guiones")


func prueba_solo_unitarias() -> void:
	var r := _elegir(["juego/audio/impacto/a.ogg", "juego/audio/impacto/a.ogg.import"])
	comprobar(r["guiones"].is_empty(), "un archivo marcado «-» no pide guiones")


func prueba_un_guion_cambiado_se_pasa_a_si_mismo() -> void:
	var r := _elegir(["juego/pruebas/guiones/foso.gd", "juego/pruebas/guiones/foso.gd.uid"])
	iguales(r["guiones"], ["foso", "memoria"], "ese guion y el humo")
	r = _elegir(["juego/pruebas/guiones/inexistente.gd"])
	comprobar(r["guiones"].is_empty(), "un guion borrado no se intenta pasar")


func prueba_uid_e_import_siguen_a_su_archivo() -> void:
	var r := _elegir(["juego/scripts/combate/golpe.gd.uid"])
	iguales(r["guiones"], ["arena", "combate", "memoria"], "el .uid cuenta como su script")


func prueba_sin_cambios() -> void:
	var r := _elegir([])
	comprobar(r["guiones"].is_empty(), "sin cambios, solo unitarias")


## La tirada con ventana solo la piden el arte, los niveles, el proyecto y los propios topes.
func prueba_pide_ventana() -> void:
	for ruta: String in ["juego/arte/trono/trono_rey_v1.glb", "juego/escenas/demo.tscn", "juego/project.godot",
			"juego/scripts/escenario/decorado.gd", "juego/pruebas/rendimiento/presupuesto.gd"]:
		comprobar(Seleccion.pide_ventana(PackedStringArray([ruta])), "%s pide ventana" % ruta)
	comprobar(not Seleccion.pide_ventana(PackedStringArray(["juego/scripts/personajes/enemigo.gd", "docs/x.md",
			"arte/kit/kit.py"])), "lo demás no")


## El mapa real: cada guion sale en alguna fila, nadie nombra guiones ni bloques que no existen y cada guion normal
## está en un solo bloque (además del humo).
func prueba_mapa_real_al_dia() -> void:
	var texto := FileAccess.get_file_as_string("res://pruebas/cobertura.txt")
	comprobar(texto != "", "existe pruebas/cobertura.txt")
	var todos: Array[String] = []
	for f in ResourceLoader.list_directory("res://pruebas/guiones"):
		if f.ends_with(".gd"):
			todos.append(f.get_basename())
	var bloques := Seleccion.bloques(texto)
	var h := Seleccion.huecos(Seleccion.leer(texto), todos, bloques)
	comprobar(h["sin_fila"].is_empty(), "todo guion sale en alguna fila de cobertura.txt", "faltan: " + ", ".join(h["sin_fila"]))
	comprobar(h["inexistentes"].is_empty(), "cobertura.txt no nombra guiones ni bloques que no existen", ", ".join(h["inexistentes"]))
	comprobar(bloques.has(Seleccion.HUMO), "existe el bloque de humo")
	for b: String in bloques:
		comprobar(not b in todos, "el bloque «%s» no se llama como un guion" % b)
	var manuales: Array = load("res://pruebas/ejecutar.gd").get_script_constant_map()["MANUALES"]
	for g in todos:
		if g in manuales:
			continue
		var en: Array[String] = []
		for b: String in bloques:
			if b != Seleccion.HUMO and g in bloques[b]:
				en.append(b)
		comprobar(en.size() == 1, "%s está en un solo bloque" % g, "en: " + ", ".join(en))


## Cambiar un archivo compartido pasa el humo, nunca la batería entera.
func prueba_mapa_real_compartido() -> void:
	var texto := FileAccess.get_file_as_string("res://pruebas/cobertura.txt")
	var bloques := Seleccion.bloques(texto)
	var todos: Array[String] = []
	for b: String in bloques:
		for g: String in bloques[b]:
			if not g in todos:
				todos.append(g)
	var humo: Array = bloques.get(Seleccion.HUMO, []).duplicate()
	humo.sort()
	for ruta: String in ["juego/scripts/nucleo/sonidos.gd", "juego/scripts/nucleo/estado_juego.gd",
			"juego/scripts/personajes/jugador.gd", "juego/scripts/personajes/enemigo.gd", "juego/project.godot"]:
		var r: Dictionary = Seleccion.elegir(PackedStringArray([ruta]), Seleccion.leer(texto), todos, bloques, [] as Array[String])
		comprobar(not humo.is_empty() and humo.all(func(g: String) -> bool: return g in r["guiones"]), "%s pasa el humo" % ruta)
		comprobar(r["guiones"].size() < todos.size() / 2, "%s no pasa la batería entera" % ruta, str(r["guiones"].size()))


func prueba_todo_archivo_del_juego_tiene_fila() -> void:
	var filas := Seleccion.leer(FileAccess.get_file_as_string("res://pruebas/cobertura.txt"))
	var rutas := PackedStringArray()
	for ruta in _archivos("res://", ""):
		if not ruta.trim_prefix("res://").begins_with("."):  # la caché del motor no es del proyecto
			rutas.append("juego/" + ruta.trim_prefix("res://"))
	var faltan := Seleccion.sin_fila(rutas, filas)
	comprobar(faltan.is_empty(), "todo archivo de juego/ tiene fila en cobertura.txt",
			"%d sin fila: %s" % [faltan.size(), ", ".join(faltan.slice(0, 200))])


# ══ de prueba_presupuesto_triangulos ══
const CARPETA := "res://arte/"


func prueba_tabla() -> void:
	iguales(PresupuestoTriangulos.TOPES[&"protagonista"], 20000, "protagonista: 20.000")
	iguales(PresupuestoTriangulos.TOPES[&"realeza"], 16000, "realeza: 16.000")
	iguales(PresupuestoTriangulos.TOPES[&"jefe"], 18000, "jefe: 18.000")
	iguales(PresupuestoTriangulos.TOPES[&"comun"], 12000, "común: 12.000")
	iguales(PresupuestoTriangulos.suelo("rey_v2_animado.glb"), 13600, "suelo de la realeza: 85 %")
	iguales(PresupuestoTriangulos.categoria_de("res://arte/realeza/capitan_v2_animado.glb"), &"realeza", "el capitán es realeza")
	iguales(PresupuestoTriangulos.categoria_de("mago_negro_v1_animado"), &"jefe", "el mago negro es jefe")
	comprobar(PresupuestoTriangulos.categoria_de("inventado") == &"", "un glb desconocido no tiene categoría")
	comprobar(PresupuestoTriangulos.TOPES[&"protagonista"] > PresupuestoTriangulos.TOPES[&"jefe"]
			and PresupuestoTriangulos.TOPES[&"jefe"] > PresupuestoTriangulos.TOPES[&"realeza"]
			and PresupuestoTriangulos.TOPES[&"realeza"] > PresupuestoTriangulos.TOPES[&"comun"], "la jerarquía de detalle se mantiene")


func prueba_modelos_dentro_de_su_presupuesto() -> void:
	var vistos := 0
	for ruta in _glbs_de_personaje():
		var base := ruta.get_file().get_basename()
		if PresupuestoTriangulos.categoria_de(ruta) == &"":
			comprobar(false, "%s: tiene categoría en PresupuestoTriangulos.ASIGNACION" % base)
			continue
		var escena := (load(ruta) as PackedScene).instantiate()
		var por_conjunto := PresupuestoTriangulos.conjuntos(escena, ruta)
		var superficies := PresupuestoTriangulos.superficies(escena)
		escena.free()
		var tope_s := PresupuestoTriangulos.tope_superficies(ruta)
		comprobar(superficies <= tope_s, "%s: como mucho %d superficies" % [base, tope_s], str(superficies))
		var tope := PresupuestoTriangulos.tope(ruta)
		var suelo := PresupuestoTriangulos.suelo(ruta)
		for c: StringName in por_conjunto:
			var n: int = por_conjunto[c]
			var cota := PresupuestoTriangulos.cota_pendiente(ruta, c)
			var que := "%s (%s)" % [base, c]
			if cota > 0:
				comprobar(n <= cota, "%s: no crece sobre su cota provisional %d" % [que, cota], str(n))
			else:
				comprobar(n <= tope and n >= suelo, "%s: entre %d y %d triángulos" % [que, suelo, tope], str(n))
		vistos += 1
	comprobar(vistos >= 28, "se han medido todos los personajes", str(vistos))


func prueba_escenario_y_atrezo_dentro_de_sus_superficies() -> void:
	var vistos := {}
	for ruta in _glbs_de_escena():
		var base := ruta.get_file().get_basename()
		var escena := (load(ruta) as PackedScene).instantiate()
		var cuantas := PresupuestoTriangulos.superficies(escena)
		escena.free()
		var tope := PresupuestoTriangulos.tope_superficies_escena(ruta)
		comprobar(cuantas <= tope, "%s: como mucho %d superficies" % [base, tope], str(cuantas))
		vistos[base] = cuantas
	comprobar(vistos.size() >= 75, "se han medido todos los modelos de escenario y atrezo", str(vistos.size()))
	for base: String in PresupuestoTriangulos.PENDIENTES_ESCENA:
		comprobar(vistos.get(base, 0) > PresupuestoTriangulos.TOPE_ESCENA,
				"pendiente %s: existe y aún pasa del tope (si no, sácalo de la lista)" % base, str(vistos.get(base, "no está")))


func _glbs_de_escena() -> Array[String]:
	var lista: Array[String] = []
	for sub in DirAccess.get_directories_at(CARPETA):
		for f in DirAccess.get_files_at(CARPETA + sub):
			if f.ends_with(".glb") and not PresupuestoTriangulos.es_de_personaje(f):
				lista.append("%s%s/%s" % [CARPETA, sub, f])
	return lista


func prueba_pendientes_existen() -> void:
	for clave: String in PresupuestoTriangulos.PENDIENTES:
		var base := clave.get_slice(":", 0)
		comprobar(PresupuestoTriangulos.ASIGNACION.has(base), "pendiente %s está asignado a una categoría" % clave)


func _glbs_de_personaje() -> Array[String]:
	var lista: Array[String] = []
	for sub in DirAccess.get_directories_at(CARPETA):
		for f in DirAccess.get_files_at(CARPETA + sub):
			if f.ends_with("_animado.glb"):
				lista.append("%s%s/%s" % [CARPETA, sub, f])
	return lista


## Deuda con disparador: el suelo de los tramos alarga el arranque (juego/tasks/arranque-suelo/SPEC.md). Antes de añadir
## un sexto tramo se hace esa tarea.
func prueba_arranque_pendiente() -> void:
	var nivel := NivelTutorial.new()
	var tramos := nivel.tramos.size()
	nivel.free()
	var hecha := FileAccess.get_file_as_string("res://tasks/arranque-suelo/SPEC.md").contains("**Estado:** implementada")
	comprobar(tramos <= 5 or hecha, "hay %d tramos: toca la tarea arranque-suelo antes (/game-refine arranque-suelo)" % tramos)


## Con reloj simulado (--fixed-fps) el reloj del PC va por libre: la lógica del juego y de los guiones mide el tiempo
## con Recursos.ahora_ms() (tarea bateria-estable). Se quedan con el del PC las medidas y la espera al hilo de audio.
func prueba_nadie_mira_el_reloj_del_pc() -> void:
	const PERMITIDOS: Array[String] = ["recursos.gd", "sonidos.gd", "rendimiento.gd", "poblado.gd", "poblado_rume.gd", "medidor.gd"]
	for ruta in _archivos("res://scripts", ".gd") + _archivos("res://pruebas/guiones", ".gd") + _archivos("res://pruebas/piloto", ".gd"):
		if PERMITIDOS.any(func(p: String) -> bool: return ruta.ends_with(p)):
			continue
		var usos := 0
		var lineas := FileAccess.get_file_as_string(ruta).split("\n")
		for l in lineas:
			# Cronometrar cuánto tarda en construirse un tramo (_t0 y su print_verbose) es una medida.
			if l.contains("Time.get_ticks") and not l.contains("print_verbose") and not l.strip_edges().begins_with("var t0 := ") \
					and l.strip_edges() != "_t0 = Time.get_ticks_msec()":
				usos += 1
		comprobar(usos == 0, "%s mide el tiempo con Recursos.ahora_ms()" % ruta, "%d usos del reloj del PC" % usos)


func prueba_reloj_de_juego() -> void:
	var recursos := load("res://scripts/nucleo/recursos.gd") as GDScript
	iguales(recursos.ms_de(90, 60, 777777), 1500, "con reloj simulado, 90 fotogramas a 60 son 1,5 s")
	iguales(recursos.ms_de(90, 0, 777777), 777777, "al jugar, el reloj del PC")


func prueba_orden_de_reparto() -> void:
	var lista: Array[String] = ["combate", "arena", "foso", "zonas", "memoria"]
	var primeros: Array[String] = ["zonas"]
	iguales(Seleccion.ordenar(lista, {"foso": 90.0, "arena": 10.0, "combate": 200.0}, primeros),
			["zonas", "memoria", "combate", "foso", "arena"] as Array[String],
			"los sin medir delante (los de «primeros» antes) y los medidos de más a menos")
	iguales(Seleccion.ordenar(lista, {}, primeros), ["zonas", "arena", "combate", "foso", "memoria"] as Array[String],
			"sin medidas: «primeros» y el resto por nombre")


## GDScript repartido en hilos cerraba el motor de golpe al montar el relieve (tarea bateria-estable).
func prueba_sin_gdscript_en_hilos() -> void:
	for ruta in _archivos("res://scripts", ".gd"):
		var texto := FileAccess.get_file_as_string(ruta)
		comprobar(not texto.contains("WorkerThreadPool.") and not texto.contains("Thread.new()"), "%s no lanza hilos" % ruta)
