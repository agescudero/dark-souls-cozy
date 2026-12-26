extends SceneTree
## Medición base de rendimiento (tarea rendimiento-base): exporta, lanza cada punto en un Godot aparte, uno detrás de
## otro, y escribe el informe. Se lanza con rendimiento.bat (raíz del repo), con Godot cerrado.
## Opciones:  --pasadas=<n> (3)  --solo=<punto,punto>  --sin-exportar  --sin-integrada  --segundos=<s> (ventana corta)
##   --variantes=<v,v> (por defecto, las de la medición base; con ellas la integrada mide las mismas y con las mismas
##   pasadas)  --sin-editor
##   --ciclo (con --variantes: cada punto se monta una vez por gráfica y las variantes se alternan en rondas)
##   --ocupado (no exige el equipo libre: el informe queda marcado como no válido)  --salida=<carpeta>
## Sale con 1 si algo falla, si un punto no se montó como toca o si las pasadas no se repiten.

const Resumen := preload("res://pruebas/rendimiento/resumen.gd")
const PUERTO_TURNO := 47831  ## el mismo turno que la batería (ejecutar.gd): no corren a la vez
## Punto → guion que lo mide.
const PUNTOS := {"campamento": "tutorial_base_rendimiento", "aldea": "base_rendimiento", "camara_llama": "tutorial_base_rendimiento",
		"ejercito": "tutorial_base_rendimiento", "poblado_rume": "base_rendimiento", "panoramica": "tutorial_base_rendimiento"}
const VARIANTES: Array[String] = ["base", "sin_personajes", "ocultos", "sin_animar", "sin_sombras", "media_resolucion"]
const PRESET := "Medicion"
const EXE := "export/medicion/rendimiento.exe"
const LIMITE_S := 500.0  ## un punto que pase de esto está colgado
const SALIDA := "res://tasks/rendimiento-base/recursos"
const PARTES := {"exportado": "Exportado", "editor": "Desde el editor", "integrada": "Gráfica integrada (exportado)"}

var _pasadas := 3
var _puntos: Array = PUNTOS.keys()
var _exportar := true
var _integrada := true
var _editor := true
var _variantes: Array = VARIANTES
var _variantes_pedidas := false
var _ciclo := false
var _segundos := 0.0
var _ocupado := false
var _carpeta := ""
var _turno: TCPServer
var _medidas: Array = []
var _fallos: Array[String] = []
var _empezado := false


func _process(_delta: float) -> bool:
	if not _empezado:
		_empezado = true
		var codigo := _lanzar_todo()
		quit(codigo)
	return false


func _lanzar_todo() -> int:
	_carpeta = ProjectSettings.globalize_path(SALIDA)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--pasadas="):
			_pasadas = maxi(a.trim_prefix("--pasadas=").to_int(), 1)
		elif a.begins_with("--solo="):
			_puntos = Array(a.trim_prefix("--solo=").split(","))
		elif a == "--sin-exportar":
			_exportar = false
		elif a == "--sin-integrada":
			_integrada = false
		elif a == "--ciclo":
			_ciclo = true
		elif a == "--sin-editor":
			_editor = false
		elif a.begins_with("--variantes="):
			_variantes = Array(a.trim_prefix("--variantes=").split(","))
			_variantes_pedidas = true
		elif a.begins_with("--segundos="):
			_segundos = a.trim_prefix("--segundos=").to_float()
		elif a == "--ocupado":
			_ocupado = true
		elif a.begins_with("--salida="):
			_carpeta = a.trim_prefix("--salida=")
		else:
			printerr("Opción desconocida: " + a)
			return 1
	for p: String in _puntos:
		if not PUNTOS.has(p):
			printerr("No hay punto «%s». Puntos: %s" % [p, ", ".join(PUNTOS.keys())])
			return 1
	if not _ocupado and not _libre():
		return 1
	_turno = TCPServer.new()
	if _turno.listen(PUERTO_TURNO, "127.0.0.1") != OK:
		printerr("Hay una batería u otra medición en marcha: no se mide.")
		return 1
	var proyecto := ProjectSettings.globalize_path("res://")
	DirAccess.make_dir_recursive_absolute(_carpeta + "/fotos")
	_marcar_ignorada(_carpeta)
	var exe := proyecto.path_join(EXE)
	if _exportar and not _exportar_juego(proyecto, exe):
		return 1
	var crudo := _carpeta + "/medidas.jsonl"
	DirAccess.remove_absolute(crudo)
	if _ciclo:
		return _lanzar_ciclo(exe, crudo)
	var partes: Array[String] = []
	if _editor or not _exportar:
		partes.append("editor")
	if _exportar:
		partes.push_front("exportado")

	print("— Calentamiento (cachés de sombreadores; no cuenta)")
	for parte in partes:
		for punto: String in _puntos:
			_correr(parte, exe, punto, "base", 0, "", 2.0)
	for pasada in range(1, _pasadas + 1):
		for parte in partes:
			for variante: String in _variantes:
				if parte == "editor" and variante != "base" and not _variantes_pedidas:
					continue
				for punto: String in _puntos:
					if not _ocupado and not _libre():
						return 1
					print("— Pasada %d/%d · %s · %s · %s" % [pasada, _pasadas, parte, punto, variante])
					_correr(parte, exe, punto, variante, pasada, crudo)
	if _exportar and _integrada:
		_medir_integrada(exe, crudo)
	_escribir_informe()
	for f in _fallos:
		printerr("✗ " + f)
	print("Informe: %s/informe.md" % _carpeta)
	return 0 if _fallos.is_empty() else 1


## --ciclo: un proceso por punto y gráfica; el medidor alterna las variantes y deja una línea por variante y ronda.
func _lanzar_ciclo(exe: String, crudo: String) -> int:
	var graficas := {"exportado": -1}
	if _integrada:
		var principal := _correr("exportado", exe, _puntos[0], "base", 0, "", 1.0)
		for i in 3:
			var m := _correr("exportado", exe, _puntos[0], "base", 0, "", 1.0, i)
			if not m.is_empty() and not principal.is_empty() and m["gpu_nombre"] != principal["gpu_nombre"]:
				graficas["integrada"] = i
				break
		if not graficas.has("integrada"):
			_fallos.append("no se encuentra la gráfica integrada")
	for parte: String in graficas:
		for punto: String in _puntos:
			if not _ocupado and not _libre():
				return 1
			print("— Ciclo · %s · %s" % [parte, punto])
			var temporal := _carpeta + "/ultima.jsonl"
			DirAccess.remove_absolute(temporal)
			var args: Array[String] = []
			if graficas[parte] >= 0:
				args.append_array(["--gpu-index", str(graficas[parte])])
			args.append_array(["--", "--piloto", "--guion=" + String(PUNTOS[punto]), "--punto=" + punto,
					"--ciclo=" + ",".join(PackedStringArray(_variantes)), "--salida=" + temporal])
			var codigo := OS.execute(exe, args)
			var lineas := FileAccess.get_file_as_string(temporal).split("\n", false)
			DirAccess.remove_absolute(temporal)
			if codigo != 0 or lineas.is_empty():
				_fallos.append("%s · %s: ciclo con código %d y %d líneas" % [parte, punto, codigo, lineas.size()])
			var f := FileAccess.open(crudo, FileAccess.READ_WRITE if FileAccess.file_exists(crudo) else FileAccess.WRITE)
			f.seek_end()
			for linea in lineas:
				var m: Dictionary = JSON.parse_string(linea)
				m["parte"] = parte
				_medidas.append(m)
				f.store_line(JSON.stringify(m))
			f.close()
	_escribir_informe()
	for f in _fallos:
		printerr("✗ " + f)
	print("Informe: %s/informe.md" % _carpeta)
	return 0 if _fallos.is_empty() else 1


## Ningún otro Godot (editor incluido) ni el juego exportado; el propio lanzador no cuenta.
func _libre() -> bool:
	var salida := []
	var orden := "Get-CimInstance Win32_Process | Where-Object { ($_.Name -like 'Godot*' -or $_.Name -like 'rendimiento*')" \
			+ " -and $_.CommandLine -notlike '*lanzar.gd*' } | ForEach-Object { '{0} {1}' -f $_.ProcessId, $_.CommandLine }"  # sin comillas dobles: no llegan bien
	if OS.execute("powershell", ["-NoProfile", "-Command", orden], salida) != 0:
		printerr("No se puede mirar si hay otro Godot abierto: no se mide.")
		return false
	var otros := "".join(salida).strip_edges()
	if otros == "":
		return true
	printerr("El equipo no está libre; cierra esto y vuelve a lanzar:\n" + otros)
	return false


func _marcar_ignorada(carpeta: String) -> void:
	if not FileAccess.file_exists(carpeta + "/.gdignore"):
		FileAccess.open(carpeta + "/.gdignore", FileAccess.WRITE).close()


func _exportar_juego(proyecto: String, exe: String) -> bool:
	DirAccess.make_dir_recursive_absolute(exe.get_base_dir())
	_marcar_ignorada(proyecto.path_join("export"))
	DirAccess.remove_absolute(exe)
	print("— Exportando (%s)" % PRESET)
	var salida := []
	var codigo := OS.execute(OS.get_executable_path(), ["--headless", "--path", proyecto, "--export-release", PRESET, exe],
			salida, true)
	if codigo != 0 or not FileAccess.file_exists(exe):
		printerr("La exportación ha fallado:\n" + "".join(salida))
		return false
	return true


## Lanza un punto y recoge sus líneas. Sin «crudo» (calentamiento) el resultado se descarta.
func _correr(parte: String, exe: String, punto: String, variante: String, pasada: int, crudo: String,
		segundos := 0.0, gpu := -1) -> Dictionary:
	var programa := exe
	var args: Array[String] = []
	if parte == "editor":
		programa = OS.get_executable_path()
		args.append_array(["--path", ProjectSettings.globalize_path("res://")])
	if gpu >= 0:
		args.append_array(["--gpu-index", str(gpu)])
	var temporal := _carpeta + "/ultima.jsonl"
	DirAccess.remove_absolute(temporal)
	args.append_array(["--", "--piloto", "--guion=" + String(PUNTOS[punto]), "--punto=" + punto, "--variante=" + variante,
			"--pasada=%d" % pasada, "--salida=" + temporal])
	if segundos <= 0.0:
		segundos = _segundos
	if segundos > 0.0:
		args.append("--segundos=%f" % segundos)
	if pasada == 1 and crudo != "" and (parte == "exportado" or not _exportar):
		args.append("--capturas=" + _carpeta + "/fotos")
	var pid := OS.create_process(programa, args)
	var t0 := Time.get_ticks_msec()
	while pid > 0 and OS.is_process_running(pid):
		if Time.get_ticks_msec() - t0 > LIMITE_S * 1000.0:
			OS.kill(pid)
		OS.delay_msec(200)
	var codigo := OS.get_process_exit_code(pid) if pid > 0 else -1
	var texto := FileAccess.get_file_as_string(temporal)
	DirAccess.remove_absolute(temporal)
	var m: Variant = JSON.parse_string(texto.strip_edges()) if texto.strip_edges() != "" else null
	var nombre := "%s · %s · %s · pasada %d" % [parte, punto, variante, pasada]
	if not m is Dictionary:
		_fallos.append("%s: no ha dado resultado (código %d)" % [nombre, codigo])
		return {}
	if crudo == "":
		return m
	m["parte"] = parte
	if not m["valida"] or codigo != 0:
		_fallos.append("%s: el punto no se montó como toca" % nombre)
	_medidas.append(m)
	var f := FileAccess.open(crudo, FileAccess.READ_WRITE if FileAccess.file_exists(crudo) else FileAccess.WRITE)
	f.seek_end()
	f.store_line(JSON.stringify(m))
	f.close()
	return m


## La integrada se busca probando índices: la primera cuyo nombre no sea el de la gráfica con la que se ha medido.
func _medir_integrada(exe: String, crudo: String) -> void:
	var principal: String = _medidas[0]["gpu_nombre"] if not _medidas.is_empty() else ""
	var indice := -1
	for i in 3:
		var m := _correr("exportado", exe, _puntos[0], "base", 0, "", 1.0, i)
		if not m.is_empty() and m["gpu_nombre"] != principal:
			indice = i
			break
	if indice < 0:
		_fallos.append("no se encuentra la gráfica integrada")
		return
	for punto: String in _puntos:
		_correr("exportado", exe, punto, "base", 0, "", 2.0, indice)
	for pasada in range(1, (_pasadas if _variantes_pedidas else 1) + 1):
		for variante: String in (_variantes if _variantes_pedidas else ["base"]):
			for punto: String in _puntos:
				print("— Gráfica integrada · pasada %d · %s · %s" % [pasada, punto, variante])
				var m := _correr("exportado", exe, punto, variante, pasada, "", 0.0, indice)
				if m.is_empty():
					continue
				m["parte"] = "integrada"
				_medidas.append(m)
				var f := FileAccess.open(crudo, FileAccess.READ_WRITE if FileAccess.file_exists(crudo) else FileAccess.WRITE)
				f.seek_end()
				f.store_line(JSON.stringify(m))
				f.close()


func _de(parte: String, punto: String, variante: String) -> Array:
	return _medidas.filter(func(m: Dictionary) -> bool:
		return m["parte"] == parte and m["punto"] == punto and m["variante"] == variante)


func _consola(programa: String, argumentos: Array) -> String:
	var salida := []
	OS.execute(programa, argumentos, salida)
	return "".join(salida).strip_edges()


## Solo el nombre, que powercfg da entre paréntesis (el resto de la frase llega con las tildes rotas).
func _plan_de_energia() -> String:
	var texto := _consola("powercfg", ["/getactivescheme"])
	return texto.get_slice("(", 1).get_slice(")", 0) if "(" in texto else "?"


func _fila(titulo: String, m: Dictionary) -> String:
	var celdas: Array[String] = [titulo]
	for c: Array in Resumen.COLUMNAS:
		celdas.append("%.2f" % m[c[0]] if c[2] else "%d" % roundi(m[c[0]]))
	return "| %s |" % " | ".join(celdas)


func _cabecera_tabla() -> Array[String]:
	var titulos: Array[String] = ["medida"]
	for c: Array in Resumen.COLUMNAS:
		titulos.append(c[1])
	return ["| %s |" % " | ".join(titulos), "|" + "---|".repeat(titulos.size())]


func _escribir_informe() -> void:
	var proyecto := ProjectSettings.globalize_path("res://")
	var l: Array[String] = ["# Medición base de rendimiento", ""]
	if _ocupado or _segundos > 0.0:
		l.append("**NO VÁLIDO como medición: %s.**" % ("equipo no libre" if _ocupado else "ventana recortada"))
		l.append("")
	var primera: Dictionary = _medidas[0] if not _medidas.is_empty() else {}
	l.append_array(["- Fecha: %s · commit `%s`" % [Time.get_datetime_string_from_system(false, true),
			_consola("git", ["-C", proyecto, "describe", "--always", "--dirty"])],
			"- CPU: %s · GPU: %s (%s) · Godot %s" % [primera.get("cpu_nombre", "?"), primera.get("gpu_nombre", "?"),
			primera.get("controlador", "?"), primera.get("version", "?")],
			"- Plan de energía: %s" % _plan_de_energia(),
			"- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de %d pasadas." % _pasadas, ""])

	l.append_array(["## Resumen", "", "| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |",
			"|---|---|---|---|---|---|---|"])
	var parte_principal := "exportado" if _exportar else "editor"
	for punto: String in _puntos:
		var base := _de(parte_principal, punto, "base")
		if base.is_empty():
			continue
		var mb := Resumen.medianas(base)
		var sin := _de(parte_principal, punto, "sin_personajes")
		var media := _de(parte_principal, punto, "media_resolucion")
		var limita := Resumen.limita(mb, Resumen.medianas(media)) if not media.is_empty() else "?"
		var ahorro := "?"
		var son := "?"
		if not sin.is_empty():
			var ms := Resumen.medianas(sin)
			ahorro = "%.0f %%" % (Resumen.ahorro(mb, ms) * 100.0)
			son = "sí" if Resumen.son_los_personajes(mb, ms) else "**no**"
		var inestables: Array[String] = []
		for parte: String in ["exportado", "editor"]:
			var p := _de(parte, punto, "base")
			if not p.is_empty():
				for i in Resumen.inestables(p):
					inestables.append("%s: %s" % [parte, i])
		if not inestables.is_empty():
			_fallos.append("%s: las pasadas difieren de más en %s" % [punto, ", ".join(inestables)])
		l.append("| %s | %.2f | %.2f | %s | %s | %s | %s |" % [punto, mb["ms"], mb["p99"], limita, ahorro, son,
				"sí" if inestables.is_empty() else "no: " + ", ".join(inestables)])
	l.append("")

	for punto: String in _puntos:
		l.append_array(["## %s" % punto, ""])
		for parte: String in PARTES:
			var base := _de(parte, punto, "base")
			if base.is_empty():
				continue
			l.append_array(["### %s" % PARTES[parte], ""])
			l.append_array(_cabecera_tabla())
			if parte != "integrada":
				for m: Dictionary in base:
					l.append(_fila("base, pasada %d" % int(m["pasada"]), m))
			var mb := Resumen.medianas(base)
			l.append(_fila("**base, mediana**", mb))
			if parte != "integrada":
				var difs: Array[String] = ["diferencia entre pasadas"]
				for c: Array in Resumen.COLUMNAS:
					difs.append("%.1f %%" % (Resumen.diferencia(Resumen.columna(base, c[0])) * 100.0))
				l.append("| %s |" % " | ".join(difs))
			for variante: String in _variantes:
				var p := _de(parte, punto, variante)
				if variante != "base" and not p.is_empty():
					var mv := Resumen.medianas(p)
					l.append(_fila("%s (%+.0f %% ms)" % [variante, -Resumen.ahorro(mb, mv) * 100.0], mv))
			l.append("")
	if not _fallos.is_empty():
		l.append_array(["## Fallos", ""])
		for f in _fallos:
			l.append("- " + f)
	var archivo := FileAccess.open(_carpeta + "/informe.md", FileAccess.WRITE)
	archivo.store_string("\n".join(l) + "\n")
	archivo.close()
