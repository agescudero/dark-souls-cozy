extends SceneTree
## Batería de pruebas del juego. Se lanza desde la raíz del repositorio con  pruebas.bat  o:
##   herramientas/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path juego -s res://pruebas/ejecutar.gd
## Opciones (detrás de --):  unitarias  (solo las rápidas)  ·  <guion> ...  (solo esos guiones)  ·  secuencial
##   extra  (solo los guiones manuales: MANUALES, fuera de la batería normal)
##   rendimiento  (con ventana: órdenes de dibujo y percentil 99 de cada punto, rendimiento/presupuesto.gd)
##   La batería completa, y «cambios» si toca arte o niveles, pasan además la tirada rápida con ventana (solo dibujo).
##   <bloque> ...  (los de esos bloques de cobertura.txt: t5.terraplen, mec.combate…)
##   cambios  (humo, los bloques nombrados y los guiones de lo que has tocado respecto a main, según cobertura.txt)
##   desde=<rama o commit>  (con «cambios»: comparar con eso en vez de con main)
## Sin guiones, bloques ni «cambios», la batería completa: solo cuando la pide Álvaro. Una opción desconocida falla.
##
## Dos niveles, como en Java:
##   1. Unitarias (pruebas/unitarias/prueba_*.gd): lógica pura y salud del proyecto. Segundos.
##   2. De juego: cada guion del piloto automático (pruebas/guiones/<nombre>.gd) en su propio proceso de Godot,
##      jugando de verdad la demo. Cada guion anota «✓/✗» y sale con código 1 si algo falla. Además, cualquier
##      «SCRIPT ERROR» o «ERROR:» en su salida cuenta como fallo, aunque las comprobaciones pasen, y también
##      cualquier aviso de fuga de memoria al cerrar («leaked»).
## Los guiones se descubren solos: basta con crear el archivo en pruebas/guiones/.
## Los guiones van con reloj simulado (--fixed-fps: cada fotograma vale 1/60 s y el motor corre todo lo que puede),
## salvo los manuales y con «real». Se lanzan de más a menos duración según la última tirada (user://). Una tirada de
## más de SIN_TURNO guiones hace cola: solo corre una a la vez en el PC, sea del worktree que sea.
## Más opciones:  real  (en tiempo real)  ·  paralelo=<n>  (procesos a la vez, para medir)
## Al final escribe el informe completo en pruebas/resultado.txt y sale con código 1 si algo falló.

const Seleccion := preload("res://pruebas/seleccion.gd")
const Presupuesto := preload("res://pruebas/rendimiento/presupuesto.gd")
const PASADAS_RENDIMIENTO := 3  ## en «rendimiento», vale la mediana
const CARPETA_GUIONES := "res://pruebas/guiones"
const OPCIONES: Array[String] = ["unitarias", "secuencial", "extra", "cambios", "real", "rendimiento"]
## Sin medidas previas, por delante (los más largos que se conocen).
const PRIMEROS: Array[String] = ["t5_recorrido", "t5_limites", "t2_limites", "t5_troncos", "t4_sala_sello", "t4_limites"]
const EN_PARALELO := 8  ## procesos de Godot a la vez (8 núcleos; con reloj simulado: 4 → 652 s, 6 → 456 s, 8 → 393 s)
const FPS_SIMULADOS := 60
const LIMITE_RELOJ_S := 900.0  ## un guion que pase de esto por el reloj del PC está colgado: se corta
const SIN_TURNO := 4  ## hasta tantos guiones no se hace cola
const PUERTO_TURNO := 47831  ## quien lo escucha tiene el turno; se libera solo al morir el proceso
const DURACIONES := "user://duraciones_bateria.json"  ## común a todos los worktrees
## Guiones que miden o se miran a ojo (fps, capturas, cronometrajes): fuera de la batería normal; se lanzan con «extra».
const MANUALES: Array[String] = ["t3_pelea", "tutorial_rendimiento", "tutorial_atmosfera", "t2_atmosfera", "t3_atmosfera", "aldea_rendimiento", "base_rendimiento",
		"tutorial_base_rendimiento"]
const CIERRE_BRUSCO := -1073741819  ## 0xC0000005 en Windows: acceso a memoria inválido (ver _trabajador)

var _informe: PackedStringArray = []
var _mutex := Mutex.new()
var _resultados := {}  ## guion → {codigo, salida}
var _empezado := false
var _turno: TCPServer
var _reloj_simulado := true


func _process(_delta: float) -> bool:
	if _empezado:
		return false
	_empezado = true
	var args := OS.get_cmdline_user_args()
	_reloj_simulado = not "real" in args
	var t0 := Time.get_ticks_msec()
	var fallos := 0
	var cobertura := FileAccess.get_file_as_string("res://pruebas/cobertura.txt")
	var definidos: Dictionary = Seleccion.bloques(cobertura)
	var pedidos: Array[String] = []
	var desconocidos: Array[String] = []
	for a in args:
		if definidos.has(a):
			pedidos.append(a)
		elif not (a in OPCIONES or a.begins_with("desde=") or a.begins_with("paralelo=") or a in _lista_guiones(true)):
			desconocidos.append(a)
	# Una errata no puede acabar lanzando la batería entera: se falla sin probar nada.
	if not desconocidos.is_empty():
		fallos += 1
		_linea("✗ no hay guion, bloque ni opción «%s». Bloques: %s" % [" ".join(desconocidos), " ".join(definidos.keys())])
	else:
		fallos += _unitarias()
	if desconocidos.is_empty() and not "unitarias" in args:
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
		# Pasada con ventana: «completa» (dibujo y p99), «rapida» (solo dibujo) o ninguna.
		var ventana := "completa" if "rendimiento" in args else ""
		if "cambios" in args:
			if ventana == "" and Seleccion.pide_ventana(_archivos_cambiados(args)):
				ventana = "rapida"
			for g in _guiones_de_los_cambios(args, todos, cobertura, pedidos):
				if not g in elegidos:
					elegidos.append(g)
			if elegidos.is_empty():
				_linea("")
				_linea("── Pruebas de juego: ninguna (lo cambiado no las necesita) ──")
		elif not pedidos.is_empty():
			for b in pedidos:
				for g: String in definidos[b]:
					if not g in elegidos:
						elegidos.append(g)
		elif elegidos.is_empty() and not "extra" in args and ventana == "":
			elegidos = todos
			ventana = "rapida"
		if not elegidos.is_empty() or ventana != "":
			var paralelo := 1 if "secuencial" in args else EN_PARALELO
			for a in args:
				if a.begins_with("paralelo="):
					paralelo = maxi(a.trim_prefix("paralelo=").to_int(), 1)
			if elegidos.size() > SIN_TURNO or ventana != "":
				var espera := _pedir_turno()
				if espera > 0.0:
					_linea("(en cola %.0f s esperando a otra batería; no cuentan en el total)" % espera)
					t0 += int(espera * 1000.0)
			if not elegidos.is_empty():
				fallos += _guiones(Seleccion.ordenar(elegidos, _duraciones().get(_modo(), {}), PRIMEROS), paralelo)
			if ventana != "":  # después y de uno en uno: nada más dibujando a la vez
				fallos += _rendimiento(ventana == "completa")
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


func _guiones_de_los_cambios(args: PackedStringArray, todos: Array[String], cobertura: String,
		pedidos: Array[String]) -> Array[String]:
	var cambios := _archivos_cambiados(args)
	var r: Dictionary = Seleccion.elegir(cambios, Seleccion.leer(cobertura), todos, Seleccion.bloques(cobertura), pedidos)
	_linea("")
	_linea("── Cambios: %d archivos → %d guiones (%s) ──" % [cambios.size(), r["guiones"].size(), r["motivo"]])
	var res: Array[String] = []
	res.assign(r["guiones"])
	return res


# --- 2. Guiones del piloto ------------------------------------------------------------------

func _lista_guiones(con_manuales: bool) -> Array[String]:
	var lista: Array[String] = []
	for f in ResourceLoader.list_directory(CARPETA_GUIONES):
		if f.ends_with(".gd") and (con_manuales or not f.get_basename() in MANUALES):
			lista.append(f.get_basename())
	lista.sort()
	return lista


## Espera a que no haya otra batería grande en marcha. Devuelve los segundos esperados.
func _pedir_turno() -> float:
	_turno = TCPServer.new()
	var t0 := Time.get_ticks_msec()
	var avisado := false
	while _turno.listen(PUERTO_TURNO, "127.0.0.1") != OK:
		if not avisado:
			print("Hay otra batería en marcha en este PC: en cola…")
			avisado = true
		OS.delay_msec(2000)
	return (Time.get_ticks_msec() - t0) / 1000.0 if avisado else 0.0


func _modo() -> String:
	return "simulado" if _reloj_simulado else "real"


## {modo: {guion: segundos de la última vez}}
func _duraciones() -> Dictionary:
	if not FileAccess.file_exists(DURACIONES):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DURACIONES))
	return d if d is Dictionary else {}


func _guardar_duraciones() -> void:
	var todas := _duraciones()
	var mias: Dictionary = todas.get(_modo(), {})
	for g: String in _resultados:
		mias[g] = _resultados[g]["s"]
	todas[_modo()] = mias
	var f := FileAccess.open(DURACIONES, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(todas))


func _guiones(lista: Array[String], paralelo: int) -> int:
	_linea("")
	_linea("── Pruebas de juego (piloto automático; %d guiones, %s) ──" % [lista.size(),
			"%d a la vez" % paralelo])
	var pendientes := lista.duplicate()
	var hilos: Array[Thread] = []
	for i in paralelo:
		var h := Thread.new()
		h.start(_trabajador.bind(pendientes))
		hilos.append(h)
	for h in hilos:
		h.wait_to_finish()
	_guardar_duraciones()
	var fallos := 0
	for g in lista:
		fallos += _analizar(g, _resultados[g])
	return fallos


# --- 3. Presupuesto de rendimiento (con ventana) ----------------------------------------------

func _rendimiento(completa: bool) -> int:
	_linea("")
	_linea("── Rendimiento (con ventana; %s) ──" % ("órdenes de dibujo y p99" if completa else "órdenes de dibujo"))
	var otro := completa and _hay_otro_godot()
	var medidas: Array = []
	var fallos := 0
	for pasada in (PASADAS_RENDIMIENTO if completa else 1):
		for g in Presupuesto.GUIONES:
			var args := PackedStringArray(["--audio-driver", "Dummy", "--path", ProjectSettings.globalize_path("res://"),
					"--", "--piloto", "--guion=" + g, "--pasada=%d" % (pasada + 1)])
			if not completa:
				args.append("--segundos=%.1f" % Presupuesto.SEGUNDOS_RAPIDA)
			var t0 := Time.get_ticks_msec()
			var r := _lanzar(args)
			r["s"] = (Time.get_ticks_msec() - t0) / 1000.0
			medidas.append_array(Presupuesto.medidas(r["salida"]))
			fallos += _analizar(g, r)
	var v: Dictionary = Presupuesto.juzgar(medidas, completa, otro)
	for l: String in v["bien"]:
		_linea("  ✓ " + l)
	for l: String in v["avisos"]:
		_linea("  ⚠ " + l)
	for l: String in v["fallos"]:
		_linea("  ✗ " + l)
	return fallos + (v["fallos"] as Array).size()


## Otro Godot que no sea una batería (p. ej. el editor): el p99 de la medida no vale.
func _hay_otro_godot() -> bool:
	var salida := []
	var orden := "Get-CimInstance Win32_Process | Where-Object { $_.Name -like 'Godot*' -and $_.CommandLine -notlike '*ejecutar.gd*' }" \
			+ " | ForEach-Object { $_.ProcessId }"  # sin comillas dobles: no llegan bien
	if OS.execute("powershell", ["-NoProfile", "-Command", orden], salida) != 0:
		return false
	return "".join(salida).strip_edges() != ""


func _trabajador(pendientes: Array) -> void:
	while true:
		_mutex.lock()
		var g: String = pendientes.pop_front() if not pendientes.is_empty() else ""
		_mutex.unlock()
		if g == "":
			return
		# Sin escena en los argumentos: arranca en el menú y Arranque cambia a la del guion (los «tutorial_*», el
		# tutorial; los demás, la demo), como en el juego. Pasar la escena como argumento hacía que el motor se
		# cerrara de golpe al apagarse en --headless en ≈ 1 de cada 10 guiones (medido el 2026-12-10; solo con el
		# renderizado ficticio: con ventana, 0 de 40).
		var args := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://")])
		var simulado := _reloj_simulado and not g in MANUALES  # los manuales miden fps: en tiempo real
		if simulado:
			args.append_array(PackedStringArray(["--fixed-fps", str(FPS_SIMULADOS)]))
		args.append_array(PackedStringArray(["--", "--piloto", "--guion=" + g]))
		if simulado:
			args.append("--reloj-fijo=%d" % FPS_SIMULADOS)
		var t0 := Time.get_ticks_msec()
		var r := _lanzar(args)
		# Cierre brusco del motor DESPUÉS de terminar el guion (acceso a memoria inválido al apagarse, sin traza):
		# fallo del renderizado ficticio de Godot 4.7.2 al apagarse (ver arriba y pruebas/LEEME.md). Se repite el guion
		# una vez y el informe lo avisa siempre con «⚠»; si se repite, cuenta como fallo.
		var reintento := false
		if r["codigo"] == CIERRE_BRUSCO and "RESULTADO" in (r["salida"] as String):
			reintento = true
			r = _lanzar(args)
		_mutex.lock()
		_resultados[g] = {"codigo": r["codigo"], "salida": r["salida"], "s": (Time.get_ticks_msec() - t0) / 1000.0,
				"reintento": reintento}
		_mutex.unlock()


## Lanza un Godot y recoge lo que escribe (salida y, detrás, errores). Si no acaba en LIMITE_RELOJ_S, lo corta.
func _lanzar(args: PackedStringArray) -> Dictionary:
	var p := OS.execute_with_pipe(OS.get_executable_path(), args, false)
	if p.is_empty():
		return {"codigo": -1, "salida": "ERROR: no se pudo lanzar Godot"}
	var pid: int = p["pid"]
	var salida := PackedByteArray()
	var errores := PackedByteArray()
	var t0 := Time.get_ticks_msec()
	var cortado := false
	while true:
		var vivo := OS.is_process_running(pid)  # antes de leer: al morir queda una última pasada
		var leido := _vaciar(p["stdio"], salida) + _vaciar(p["stderr"], errores)
		if not vivo:
			break
		if not cortado and Time.get_ticks_msec() - t0 > LIMITE_RELOJ_S * 1000.0:
			cortado = true
			OS.kill(pid)
		if leido == 0:
			OS.delay_msec(20)
	var texto := salida.get_string_from_utf8() + "\n" + errores.get_string_from_utf8()
	if cortado:
		texto += "\n  ✗ cortado: más de %.0f s de reloj" % LIMITE_RELOJ_S
	return {"codigo": OS.get_process_exit_code(pid), "salida": texto.replace("\r", "")}


func _vaciar(tubo: FileAccess, destino: PackedByteArray) -> int:
	var total := 0
	while true:
		var trozo := tubo.get_buffer(4096)
		if trozo.is_empty():
			return total
		destino.append_array(trozo)
		total += trozo.size()
	return total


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
