extends Node
## Autoload «Arranque»: lee las opciones de la línea de comandos al arrancar.
##
## Escena: el juego arranca en el menú de inicio (run/main_scene), donde se elige el nivel tutorial o la demo (la
## escena de pruebas con todo lo hecho hasta ahora). Con  -- --tutorial  o  -- --demo  se salta el menú.
##
## Con  -- --piloto  añade a la escena el piloto automático del guion pedido (--guion=<nombre>, por defecto
## «recorrido»), y lo vuelve a añadir cada vez que la escena se recarga. Así el código de pruebas no vive en
## las escenas del juego: sin esa opción, no se carga nada de pruebas/ (y esa carpeta puede quedarse fuera de
## la versión que se publique). Los guiones que empiezan por «tutorial_» se juegan en el tutorial; los demás,
## en la demo (se escribieron para ella).

const CARPETA_GUIONES := "res://pruebas/guiones"
const ESCENA_DEMO := "res://escenas/demo.tscn"
const ESCENA_TUTORIAL := "res://escenas/tutorial.tscn"
const ESCENA_MENU := "res://escenas/menu_inicio.tscn"
const SEMILLA_PRUEBAS := 12345  ## con el piloto, el azar sale igual en cada tirada
const PREFIJOS_TUTORIAL: Array[String] = ["tutorial_", "t2_", "t3_", "t4_", "t5_", "vista_arcana"]  ## guiones que se juegan en el tutorial
const ESCENA_MUESTRA := "res://escenas/muestra_drazgo.tscn"  ## la de los guiones «muestra_»
const ESCENA_MUESTRA_MAGO := "res://escenas/muestra_mago_negro.tscn"  ## la de los guiones «muestra_mago_»
const ESCENA_MUESTRA_CRISTAL := "res://escenas/muestra_cristal.tscn"  ## la del guion «fijar_cristal»

var _guion := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var piloto := "--piloto" in args
	if piloto:
		# Antes de que la escena haga sus _ready: el azar, siempre el mismo, y el reloj de juego si va simulado.
		seed(SEMILLA_PRUEBAS)
		for a: String in args:
			if a.begins_with("--reloj-fijo="):
				Recursos.fps_fijos = a.trim_prefix("--reloj-fijo=").to_int()
		_guion = "recorrido"
		for a: String in args:
			if a.begins_with("--guion="):
				_guion = a.trim_prefix("--guion=")
		get_tree().scene_changed.connect(_poner_piloto)
	_decidir_escena.call_deferred(escena_inicial(args), piloto)


## Ya con la escena principal cargada (o la que se pasó a Godot como argumento, como hace la batería de pruebas):
## si no es la que toca, se cambia; el piloto llega entonces con la señal scene_changed.
func _decidir_escena(escena: String, piloto: bool) -> void:
	var actual := get_tree().current_scene
	if actual and se_queda(actual.scene_file_path, escena):
		return
	if actual == null or actual.scene_file_path != escena:
		get_tree().change_scene_to_file(escena)
	elif piloto:
		_poner_piloto()


## Las muestras (kit drazgo, mago negro) se prueban sueltas (F6): sin opciones no se cambia por el menú.
static func se_queda(actual: String, destino: String) -> bool:
	return (actual == ESCENA_MUESTRA or actual == ESCENA_MUESTRA_MAGO or actual == ESCENA_MUESTRA_CRISTAL) and destino == ESCENA_MENU


## La escena con la que empieza el juego según las opciones (--demo, --tutorial, o el guion del piloto).
static func escena_inicial(args: PackedStringArray) -> String:
	if "--demo" in args:
		return ESCENA_DEMO
	if "--tutorial" in args:
		return ESCENA_TUTORIAL
	if "--piloto" in args:
		var guion := "recorrido"
		for a: String in args:
			if a.begins_with("--guion="):
				guion = a.trim_prefix("--guion=")
		if guion == "fijar_cristal":
			return ESCENA_MUESTRA_CRISTAL
		if guion.begins_with("muestra_mago_"):
			return ESCENA_MUESTRA_MAGO
		if guion.begins_with("muestra_"):
			return ESCENA_MUESTRA
		var del_tutorial := PREFIJOS_TUTORIAL.any(func(p: String) -> bool: return guion.begins_with(p))
		return ESCENA_TUTORIAL if del_tutorial else ESCENA_DEMO
	return ESCENA_MENU


func _poner_piloto() -> void:
	var escena := get_tree().current_scene
	# Un guion que cambia de escena se cuelga de la raíz para sobrevivir (tutorial_carga): no se le pone otro.
	if escena == null or escena.has_node(^"Piloto") or get_tree().root.has_node(^"Piloto"):
		return
	var ruta := "%s/%s.gd" % [CARPETA_GUIONES, _guion]
	var script := load(ruta) as GDScript if ResourceLoader.exists(ruta) else null
	if script == null or not script.can_instantiate():  # no existe o no compila: falla en vez de quedarse colgado
		printerr("ERROR: no existe o no compila el guion «%s» (%s)" % [_guion, ruta])
		print("RESULTADO %s: 0 bien, 1 fallos" % _guion)
		get_tree().quit(1)
		return
	var piloto: Node = script.new()
	piloto.name = "Piloto"
	escena.add_child(piloto)
