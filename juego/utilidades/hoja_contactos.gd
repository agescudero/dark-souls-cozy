extends SceneTree
# Uso: --script hoja.gd -- <carpeta> <desde> <hasta> <paso> <salida.png> [recorte_ancho]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var dir: String = a[0]
	var desde := int(a[1]); var hasta := int(a[2]); var paso := int(a[3])
	var salida: String = a[4]
	var rw := int(a[5]) if a.size() > 5 else 420
	var rh := int(rw * 0.75)
	var cols := 6
	var tw := 300; var th := int(tw * 0.75)
	var idx: Array[int] = []
	for i in range(desde, hasta + 1, paso): idx.append(i)
	var filas := ceili(idx.size() / float(cols))
	var hoja := Image.create(cols * tw, filas * th, false, Image.FORMAT_RGB8)
	for k in idx.size():
		var img := Image.load_from_file("%s/f%08d.png" % [dir, idx[k]])
		if img == null: continue
		img.convert(Image.FORMAT_RGB8)
		var c := img.get_region(Rect2i(img.get_width() / 2 - rw / 2, img.get_height() / 2 - rh / 2 - 20, rw, rh))
		c.resize(tw, th, Image.INTERPOLATE_LANCZOS)
		hoja.blit_rect(c, Rect2i(0, 0, tw, th), Vector2i((k % cols) * tw, (k / cols) * th))
	hoja.save_png(salida)
	print("hoja ", salida, " ", idx.size(), " fotogramas")
	quit()
