extends SceneTree
## Bordes del conjunto ampliados ×3 (antes | después) a zoom cerca: la sombra del caballero en el ejército y la aldea.
## godot --headless --path juego --script res://tasks/sombras-y-luces/recursos/ampliado.gd


func _init() -> void:
	var carpeta := "res://tasks/sombras-y-luces/recursos/"
	var recorte := Vector2i(320, 220)
	var sitios := {"ejercito": Vector2i(800, 540), "aldea": Vector2i(850, 530)}  # esquina del recorte en la foto
	var hoja := Image.create(recorte.x * 6 + 8, recorte.y * 3 * sitios.size() + 8, false, Image.FORMAT_RGB8)
	hoja.fill(Color.WHITE)
	var fila := 0
	for sitio: String in sitios:
		var columna := 0
		for quien: String in ["antes", "base"]:
			var img := Image.load_from_file(ProjectSettings.globalize_path("%sfotos/conjunto/%s_cerca_%s.png" % [carpeta, sitio, quien]))
			img.convert(Image.FORMAT_RGB8)
			var trozo := img.get_region(Rect2i(sitios[sitio], recorte))
			trozo.resize(recorte.x * 3, recorte.y * 3, Image.INTERPOLATE_NEAREST)
			hoja.blit_rect(trozo, Rect2i(Vector2i.ZERO, recorte * 3), Vector2i(columna * (recorte.x * 3 + 8), fila * (recorte.y * 3 + 8)))
			columna += 1
		fila += 1
	hoja.save_png(ProjectSettings.globalize_path(carpeta + "hojas/conjunto_bordes.png"))
	quit()
