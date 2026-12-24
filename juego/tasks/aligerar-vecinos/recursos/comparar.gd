extends SceneTree
## Compara las fotos de fotos.gd: píxeles que cambian por unir (antes ↔ unido) frente a los que cambian solos (antes ↔
## antes2), y monta por foto una tira «antes | unido | diferencias».
##   godot --headless --path juego -s <ruta>/comparar.gd -- <carpeta con antes/ antes2/ unido/> <salida>
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var d := args[0]
	var salida := args[1]
	DirAccess.make_dir_recursive_absolute(salida)
	for f: String in DirAccess.get_files_at(d + "/antes"):
		if not f.ends_with(".png"):
			continue
		var a := _abrir(d + "/antes/" + f)
		var b := _abrir(d + "/unido/" + f)
		var c := _abrir(d + "/antes2/" + f)
		var mapa := Image.create_empty(a.get_width(), a.get_height(), false, Image.FORMAT_RGB8)
		var solos := 0
		var unir := 0
		var fuertes := 0
		for y: int in a.get_height():
			for x: int in a.get_width():
				var p := a.get_pixel(x, y)
				var s := _dif(p, c.get_pixel(x, y))
				var u := _dif(p, b.get_pixel(x, y))
				solos += 1 if s > 0.03 else 0
				unir += 1 if u > 0.03 else 0
				fuertes += 1 if u > 0.12 and s <= 0.03 else 0
				mapa.set_pixel(x, y, Color(1, 0, 1) if u > 0.03 else p.darkened(0.6))
		var total := float(a.get_width() * a.get_height())
		print("%-28s solos %.3f %%  al unir %.3f %%  fuertes %.3f %%" % [f, 100.0 * solos / total, 100.0 * unir / total,
				100.0 * fuertes / total])
		var w := a.get_width()
		var tira := Image.create_empty(w * 3 + 16, a.get_height(), false, Image.FORMAT_RGB8)
		tira.fill(Color.WHITE)
		var i := 0
		for img: Image in [a, b, mapa]:
			tira.blit_rect(img, Rect2i(0, 0, w, a.get_height()), Vector2i(i * (w + 8), 0))
			i += 1
		tira.save_png(salida + "/" + f)
	quit()


func _abrir(ruta: String) -> Image:
	var i := Image.load_from_file(ruta)
	i.convert(Image.FORMAT_RGB8)
	return i


func _dif(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))
