extends SceneTree
## Paso previo de pruebas.bat: si algún script declara un «class_name» que Godot aún no tiene registrado (tras fusionar
## una rama, o en un worktree recién creado), reimporta el proyecto. Sin esto la batería falla en bloque con
## «Could not find type». Cuando no falta nada, solo cuesta arrancar el motor.


func _initialize() -> void:
	var registradas := {}
	for c: Dictionary in ProjectSettings.get_global_class_list():
		registradas[String(c["class"])] = true
	var falta := _primera_sin_registrar("res://", registradas)
	if falta != "":
		print("Clase «%s» sin registrar: reimportando el proyecto…" % falta)
		OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--import"])
	quit()


func _primera_sin_registrar(carpeta: String, registradas: Dictionary) -> String:
	for f: String in DirAccess.get_files_at(carpeta):
		if not f.ends_with(".gd"):
			continue
		for linea: String in FileAccess.get_file_as_string(carpeta.path_join(f)).split("\n"):
			if linea.begins_with("class_name "):
				var nombre := linea.trim_prefix("class_name ").get_slice(" ", 0).strip_edges()
				if not registradas.has(nombre):
					return nombre
	for d: String in DirAccess.get_directories_at(carpeta):
		# Las carpetas con .gdignore (recursos de tareas) y las ocultas no son del proyecto.
		if d.begins_with(".") or FileAccess.file_exists(carpeta.path_join(d).path_join(".gdignore")):
			continue
		var falta := _primera_sin_registrar(carpeta.path_join(d), registradas)
		if falta != "":
			return falta
	return ""
