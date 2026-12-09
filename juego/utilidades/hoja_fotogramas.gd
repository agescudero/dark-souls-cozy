extends SceneTree
## Hoja de fotogramas renderizados por Blender (carpetas con 001.png, 002.png...), sobre fondo claro.
## Uso: --script utilidades/hoja_fotogramas.gd -- <salida.png> <lado> <carpeta>:<f1,f2,...> [<carpeta>:<...> ...]
## Cada carpeta ocupa una fila. (Sustituye a Pillow, que no está instalado en este PC.)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var salida: String = a[0]
	var lado := int(a[1])
	var filas: Array[PackedStringArray] = []
	var cols := 0
	for spec: String in a.slice(2):
		var partes := spec.rsplit(":", true, 1)
		var fila := PackedStringArray()
		for f: String in partes[1].split(","):
			fila.append("%s/%03d.png" % [partes[0], int(f)])
		filas.append(fila)
		cols = maxi(cols, fila.size())
	var hoja := Image.create(cols * lado, filas.size() * lado, false, Image.FORMAT_RGBA8)
	hoja.fill(Color("E8E3D8"))
	for r in filas.size():
		for c in filas[r].size():
			var img := Image.load_from_file(filas[r][c])
			if img == null:
				continue
			img.convert(Image.FORMAT_RGBA8)
			img.resize(lado, lado, Image.INTERPOLATE_LANCZOS)
			hoja.blend_rect(img, Rect2i(0, 0, lado, lado), Vector2i(c * lado, r * lado))
	hoja.save_png(salida)
	print("hoja ", salida)
	quit()
