extends RefCounted
## Fotos de los ajustes de sombra (tarea sombras-y-luces): con el punto ya montado, congela la escena y fotografía la
## base y cada variante en el mismo instante, en los tres zooms. Lo pide el medidor con --fotos=<carpeta>.
## Deja <punto>_<zoom>_<variante>.png y añade a diferencias.jsonl cuánto cambia cada una respecto a la base
## («control» es la base repetida: el ruido que hay sin tocar nada).

const Sombras := preload("res://pruebas/piloto/variantes_sombra.gd")
const FOTOGRAMAS := 30  ## para que se asienten el mapa de sombras y la niebla


static func hacer(punto: String, escena: Node, camara: CamaraIso, carpeta: String, variantes: Array) -> void:
	var arbol := escena.get_tree()
	var vista := escena.get_viewport()
	var con_zoom := camara != null and camara.current
	var zooms := {"cerca": CamaraIso.Zoom.CERCA, "normal": CamaraIso.Zoom.NORMAL, "lejos": CamaraIso.Zoom.LEJOS} \
			if con_zoom else {"unico": CamaraIso.Zoom.NORMAL}
	for zoom: String in zooms:
		if con_zoom:
			camara.forzar_nivel(zooms[zoom])
			escena.get_tree().call_group(&"jugador", &"set", &"invulnerable_guion", true)  # las escenas lo apagan
			await arbol.create_timer(1.2).timeout
		var escala := Engine.time_scale
		Engine.time_scale = 0.0
		arbol.paused = true
		var base := await _foto(vista, "%s/%s_%s_base.png" % [carpeta, punto, zoom])
		for nombre: String in (["control"] + variantes) as Array:
			var cambios := Sombras.aplicar_reversible(nombre, escena, vista)
			var foto := await _foto(vista, "%s/%s_%s_%s.png" % [carpeta, punto, zoom, nombre])
			Sombras.restaurar(vista, cambios)
			_anotar(carpeta, {"punto": punto, "zoom": zoom, "variante": nombre,
					"diferencia": base.compute_image_metrics(foto, false)})
		arbol.paused = false
		Engine.time_scale = escala


static func _foto(vista: Viewport, ruta: String) -> Image:
	for i in FOTOGRAMAS:
		await vista.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var imagen := vista.get_texture().get_image()
	imagen.save_png(ruta)
	return imagen


static func _anotar(carpeta: String, datos: Dictionary) -> void:
	var ruta := carpeta + "/diferencias.jsonl"
	var f := FileAccess.open(ruta, FileAccess.READ_WRITE if FileAccess.file_exists(ruta) else FileAccess.WRITE)
	f.seek_end()
	f.store_line(JSON.stringify(datos))
	f.close()
