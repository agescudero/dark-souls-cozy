extends SceneTree
## Batería de pruebas del juego. Se lanza desde la raíz del repositorio con  pruebas.bat  o:
##   herramientas/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path juego -s res://pruebas/ejecutar.gd
## Opciones (detrás de --):  unitarias  (solo las rápidas)  ·  <guion> ...  (solo esos guiones)  ·  secuencial
##   extra  (solo los guiones manuales: MANUALES, fuera de la batería normal)
##   cambios  (solo los guiones de lo que has tocado respecto a main, según cobertura.txt; si lo tocado es transversal
##   o no está en el mapa, todos)  ·  desde=<rama o commit>  (con «cambios»: comparar con eso en vez de con main)
##
## Dos niveles, como en Java:
##   1. Unitarias (pruebas/unitarias/prueba_*.gd): lógica pura y salud del proyecto. Segundos.
##   2. De juego: cada guion del piloto automático (pruebas/guiones/<nombre>.gd) en su propio proceso de Godot,
##      jugando de verdad la demo. Cada guion anota «✓/✗» y sale con código 1 si algo falla. Además, cualquier
##      «SCRIPT ERROR» o «ERROR:» en su salida cuenta como fallo, aunque las comprobaciones pasen, y también
##      cualquier aviso de fuga de memoria al cerrar («leaked»).
## Los guiones se descubren solos: basta con crear el archivo en pruebas/guiones/.
## Al final escribe el informe completo en pruebas/resultado.txt y sale con código 1 si algo falló.

const Seleccion := preload("res://pruebas/seleccion.gd")
const CARPETA_GUIONES := "res://pruebas/guiones"
## Los más largos primero, para repartir mejor el trabajo entre los procesos en paralelo; el resto, detrás.
const PRIMEROS: Array[String] = ["t2_limites", "t2_recorrido", "t4_limites", "poblado_rume", "sigilo", "equipo"]
const EN_PARALELO := 4  ## procesos de Godot a la vez (los guiones van en tiempo real)
## Guiones que miden o se miran a ojo (fps, capturas, cronometrajes): fuera de la batería normal; se lanzan con «extra».
const MANUALES: Array[String] = ["t3_pelea", "tutorial_rendimiento", "tutorial_atmosfera", "t2_atmosfera", "t3_atmosfera", "aldea_rendimiento"]
const CIERRE_BRUSCO := -1073741819  ## 0xC0000005 en Windows: acceso a memoria inválido (ver _trabajador)

var _informe: PackedStringArray = []
var _mutex := Mutex.new()
var _resultados := {}  ## guion → {codigo, salida}
var _empezado := false



func _process(_delta: float) -> bool:
	if _empezado:
		return false
	_empezado = true
	var args := OS.get_cmdline_user_args()
	var t0 := Time.get_ticks_msec()
	var fallos := 0
	fallos += _unitarias()
	if not "unitarias" in args:
		var completa := _lista_guiones(true)  # con los manuales: solo para ordenar y para nombrarlos a mano
		var todos := _lista_guiones(false)
		var elegidos: Array[String] = []
		for a in args:
			if a in completa:
				elegidos.append(a)
		if "extra" in args:
			for g in MANUALES:
				if not g in elegidos:
					elegidos.append(g)
		if "cambios" in args:
			for g in _guiones_de_los_cambios(args, todos):
				if not g in elegidos:
					elegidos.append(g)
			if elegidos.is_empty():
				_linea("")
				_linea("── Pruebas de juego: ninguna (lo cambiado no las necesita) ──")
		elif elegidos.is_empty():
			elegidos = todos
		if not elegidos.is_empty():
			# Se conserva el orden de la lista completa (los más largos primero).
			var ordenados: Array[String] = completa.filter(func(g: String) -> bool: return g in elegidos)
			fallos += _guiones(ordenados, "secuencial" in args)
	_linea("")
	_linea("══ %s: %d fallos (%.0f s) ══" % ["TODO BIEN" if fallos == 0 else "HAY FALLOS", fallos,
			(Time.get_ticks_msec() - t0) / 1000.0])
	var f := FileAccess.open("res://pruebas/resultado.txt", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(_informe) + "\n")
	quit(0 if fallos == 0 else 1)
	return false


func _linea(texto: String) -> void:
	print(texto)
	_informe.append(texto)


# --- 1. Unitarias ------------------------------------------------------------------------

func _unitarias() -> int:
	_linea("── Pruebas unitarias ──")
	var fallos := 0
	for archivo in ResourceLoader.list_directory("res://pruebas/unitarias"):
		if not (archivo.begins_with("prueba_") and archivo.ends_with(".gd")):
			continue
		var script := load("res://pruebas/unitarias/" + archivo) as GDScript
		if script == null or not script.can_instantiate():
			_linea("  ✗ %s no compila" % archivo)
			fallos += 1
			continue
		for m in script.get_script_method_list():
			var nombre: String = m["name"]
			if not nombre.begins_with("prueba_"):
				continue
			var p: RefCounted = script.new()  # (sin class_name: no depende de la caché de clases del editor)
			p.call(nombre)
			if p.fallos.is_empty():
				_linea("  ✓ %s · %s (%d)" % [archivo.get_basename(), nombre.trim_prefix("prueba_"), p.bien])
			else:
				fallos += p.fallos.size()
				_linea("  ✗ %s · %s" % [archivo.get_basename(), nombre.trim_prefix("prueba_")])
				for fa: String in p.fallos:
					_linea("      ✗ " + fa)
	return fallos


# --- 1b. Qué guiones tocan según los cambios ---------------------------------------------------

## Archivos cambiados respecto a main (o a «desde=»): lo confirmado, lo sin confirmar y lo sin seguir.
func _archivos_cambiados(args: PackedStringArray) -> PackedStringArray:
	var proyecto := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var base := "main"
	for a in args:
		if a.begins_with("desde="):
			base = a.trim_prefix("desde=")
	var punto := _git(proyecto, ["merge-base", base, "HEAD"]).strip_edges()
	var desde := punto if punto != "" else "HEAD"
	var salida := _git(proyecto, ["diff", "--name-only", desde]) + "\n" \
			+ _git(proyecto, ["ls-files", "--others", "--exclude-standard", "--full-name"])
	var cambios := PackedStringArray()
	for l in salida.split("\n"):
		if l.strip_edges() != "":
			cambios.append(l.strip_edges())
	return cambios


func _git(carpeta: String, argumentos: Array[String]) -> String:
	var salida := []
	var cmd: Array[String] = ["-C", carpeta, "-c", "core.quotepath=false"]
	cmd.append_array(argumentos)
	var codigo := OS.execute("git", PackedStringArray(cmd), salida, false)
	return "".join(salida) if codigo == 0 else ""


func _guiones_de_los_cambios(args: PackedStringArray, todos: Array[String]) -> Array[String]:
	var cambios := _archivos_cambiados(args)
	var filas := Seleccion.leer(FileAccess.get_file_as_string("res://pruebas/cobertura.txt"))
	var r: Dictionary = Seleccion.elegir(cambios, filas, todos)
	_linea("")
	_linea("── Cambios: %d archivos → %s (%s) ──" % [cambios.size(),
			"batería completa" if r["completa"] else "%d guiones" % r["guiones"].size(), r["motivo"]])
	var res: Array[String] = []
	res.assign(r["guiones"])
	return res


# --- 2. Guiones del piloto ------------------------------------------------------------------

func _lista_guiones(con_manuales: bool) -> Array[String]:
	var lista: Array[String] = []
	for f in ResourceLoader.list_directory(CARPETA_GUIONES):
		if f.ends_with(".gd") and (con_manuales or not f.get_basename() in MANUALES):
			lista.append(f.get_basename())
	lista.sort_custom(func(a: String, b: String) -> bool:
		var ia := PRIMEROS.find(a)
		var ib := PRIMEROS.find(b)
		if ia >= 0 or ib >= 0:
			return ia >= 0 and (ib < 0 or ia < ib)
		return a < b)
	return lista


func _guiones(lista: Array[String], secuencial: bool) -> int:
	_linea("")
	_linea("── Pruebas de juego (piloto automático; %d guiones, %s) ──" % [lista.size(),
			"de uno en uno" if secuencial else "%d a la vez" % EN_PARALELO])
	var pendientes := lista.duplicate()
	var hilos: Array[Thread] = []
	for i in (1 if secuencial else EN_PARALELO):
		var h := Thread.new()
		h.start(_trabajador.bind(pendientes))
		hilos.append(h)
	for h in hilos:
		h.wait_to_finish()
	var fallos := 0
	for g in lista:
		fallos += _analizar(g, _resultados[g])
	return fallos


func _trabajador(pendientes: Array) -> void:
	while true:
		_mutex.lock()
		var g: String = pendientes.pop_front() if not pendientes.is_empty() else ""
		_mutex.unlock()
		if g == "":
			return
		var salida := []
		# Sin escena en los argumentos: arranca en el menú y Arranque cambia a la del guion (los «tutorial_*», el
		# tutorial; los demás, la demo), como en el juego. Pasar la escena como argumento hacía que el motor se
		# cerrara de golpe al apagarse en --headless en ≈ 1 de cada 10 guiones (medido el 2026-12-10; solo con el
		# renderizado ficticio: con ventana, 0 de 40).
		var args := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
				"--", "--piloto", "--guion=" + g])
		var t0 := Time.get_ticks_msec()
		var codigo := OS.execute(OS.get_executable_path(), args, salida, true)
		# Cierre brusco del motor DESPUÉS de terminar el guion (acceso a memoria inválido al apagarse, sin traza):
		# fallo del renderizado ficticio de Godot 4.7.2 al apagarse (ver arriba y pruebas/LEEME.md). Se repite el guion
		# una vez y el informe lo avisa siempre con «⚠»; si se repite, cuenta como fallo.
		var reintento := false
		if codigo == CIERRE_BRUSCO and "RESULTADO" in "".join(salida):
			reintento = true
			salida.clear()
			codigo = OS.execute(OS.get_executable_path(), args, salida, true)
		_mutex.lock()
		_resultados[g] = {"codigo": codigo, "salida": _reparar("".join(salida)), "s": (Time.get_ticks_msec() - t0) / 1000.0,
				"reintento": reintento}
		_mutex.unlock()


func _analizar(g: String, r: Dictionary) -> int:
	var lineas: PackedStringArray = (r["salida"] as String).split("\n")
	var bien := 0
	var malas: Array[String] = []
	var terminado := false
	for i in lineas.size():
		var l := lineas[i].strip_edges(false, true)
		if l.begins_with("  ✓"):
			bien += 1
		elif l.begins_with("  ✗"):
			malas.append(l.strip_edges())
		elif l.begins_with("RESULTADO"):
			terminado = true
		elif l.begins_with("SCRIPT ERROR") or l.begins_with("ERROR:"):
			var donde := lineas[i + 1].strip_edges() if i + 1 < lineas.size() else ""
			malas.append("✗ error de Godot: %s %s" % [l, donde])
		elif l.contains("leaked"):  # «ObjectDB instances leaked at exit», «RID allocations ... leaked»
			malas.append("✗ fuga de memoria al cerrar: %s" % l)
	if not terminado:
		malas.append("✗ el guion no llegó al final (¿colgado o cerrado antes?), código %d" % r["codigo"])
	elif r["codigo"] != 0 and malas.is_empty():
		malas.append("✗ salió con código %d" % r["codigo"])
	var contexto: Array[String] = []
	if r["codigo"] != 0 and r["codigo"] != 1 or malas.any(func(m: String) -> bool: return m.contains("fuga")):
		# Cierre brusco o fuga: se enseñan las últimas líneas para poder diagnosticarlo (no cuentan como fallos).
		for l: String in lineas.slice(maxi(lineas.size() - 8, 0)):
			if l.strip_edges() != "":
				contexto.append("    │ " + l.strip_edges())
	_linea("  %s %s: %d bien, %d fallos (%.0f s)" % ["✓" if malas.is_empty() else "✗", g, bien, malas.size(), r["s"]])
	if r.get("reintento", false):
		_linea("      ⚠ el motor se cerró de golpe al salir (código %d) tras terminar el guion; repetido" % CIERRE_BRUSCO)
	for m in malas + contexto:
		_linea("      " + m)
	return malas.size()


## En Windows, OS.execute lee la salida del otro proceso (UTF-8) como si fuera Windows-1252: «✓» llega como «âœ“».
## Se deshace devolviendo cada carácter a su byte (tabla 1252 para 0x80–0x9F) y leyendo los bytes como UTF-8.
const _CP1252 := "€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ"

func _reparar(texto: String) -> String:
	if OS.get_name() != "Windows":
		return texto
	var bytes := PackedByteArray()
	for i in texto.length():
		var c := texto.unicode_at(i)
		if c < 0x80 or (c >= 0xA0 and c <= 0xFF):
			bytes.append(c)
		else:
			var j := _CP1252.find(texto[i])
			if j < 0:
				return texto  # no era doble codificación: se deja tal cual
			bytes.append(0x80 + j)
	return bytes.get_string_from_utf8()
