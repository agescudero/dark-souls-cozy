extends SceneTree
## Una hoja por ajuste con las fotos de fotos_sombra.gd. Cada fila es un punto: antes | después (zoom normal, media
## resolución) y, a la derecha, antes | después del centro a zoom cerca, a tamaño real.
##   godot --headless --path juego --script res://tasks/sombras-y-luces/recursos/hojas.gd -- <variante> [...]

const FOTOS := "res://tasks/sombras-y-luces/recursos/fotos/"
const SALIDA := "res://tasks/sombras-y-luces/recursos/hojas/"
const PUNTOS := ["aldea", "camara_llama", "ejercito", "poblado_rume", "panoramica"]
const ENTERA := Vector2i(640, 360)
const RECORTE := Vector2i(480, 360)
const RAYA := 4  ## entre antes y después
const HUECO := 16  ## entre las dos parejas y entre filas

var _carpeta := FOTOS


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(SALIDA)
	for variante: String in OS.get_cmdline_user_args():
		_hoja(variante)
	quit()


## «antes» es el conjunto: va a la izquierda, y sus fotos están aparte, con el juego ya cambiado como «base».
func _pareja(variante: String) -> Array[String]:
	if variante == "antes":
		_carpeta = FOTOS + "conjunto/"
		return ["antes", "base"]
	_carpeta = FOTOS
	return ["base", variante]


func _hoja(variante: String) -> void:
	var ancho := 2 * ENTERA.x + 2 * RECORTE.x + 2 * RAYA + HUECO
	var hoja := Image.create(ancho, PUNTOS.size() * (ENTERA.y + HUECO), false, Image.FORMAT_RGB8)
	hoja.fill(Color.WHITE)
	for fila in PUNTOS.size():
		var y := fila * (ENTERA.y + HUECO)
		var x := 0
		for quien: String in _pareja(variante):
			var img := _foto(PUNTOS[fila], "normal", quien)
			if img:
				img.resize(ENTERA.x, ENTERA.y, Image.INTERPOLATE_LANCZOS)
				hoja.blit_rect(img, Rect2i(Vector2i.ZERO, ENTERA), Vector2i(x, y))
			x += ENTERA.x + RAYA
		x += HUECO - RAYA
		for quien: String in _pareja(variante):
			var img := _foto(PUNTOS[fila], "cerca", quien)
			if img:
				var centro := (img.get_size() - RECORTE) / 2
				hoja.blit_rect(img, Rect2i(centro, RECORTE), Vector2i(x, y))
			x += RECORTE.x + RAYA
	hoja.save_png(SALIDA + variante + ".png")
	print(SALIDA + variante + ".png")


## La panorámica solo tiene un zoom («unico»).
func _foto(punto: String, zoom: String, variante: String) -> Image:
	for z: String in [zoom, "unico"]:
		var ruta := "%s%s_%s_%s.png" % [_carpeta, punto, z, variante]
		if FileAccess.file_exists(ruta):
			var img := Image.load_from_file(ruta)
			img.convert(Image.FORMAT_RGB8)
			return img
	return null
