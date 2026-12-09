extends SceneTree
## Genera las texturas de ruido del acabado (se repiten sin costuras) en res://arte/texturas/.
## Son la fuente de verdad: si se cambian aquí, se regeneran y se vuelven a importar.
##   godot --headless --path juego --script utilidades/generar_texturas.gd
##
##   grano.png       gris claro con manchas y grano fino: multiplica el color de los personajes (y su rugosidad)
##   poro.png        grano muy fino casi blanco: segunda capa («detalle») de los personajes, a escala pequeña;
##                   da textura de cerca sin manchar de lejos
##   relieve_n.png   mapa de normales de bultos pequeños: piel martillada en el metal, trama en la tela
##   ruido.png       cuatro ruidos en RGBA para el escenario: R manchas grandes, G medianas, B grano fino,
##                   A celdas (piedras, losas)
## Las frecuencias van en «por píxel»: al doblar el lado se dividen por dos para que el dibujo mida lo mismo y lo
## que se gana es detalle (una octava más).

const CARPETA := "res://arte/texturas/"
const LADO := 1024


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	_grano()
	_poro()
	_relieve()
	_ruido_escenario()
	print("TEXTURAS OK")
	quit()


func _ruido(tipo: FastNoiseLite.NoiseType, frecuencia: float, octavas: int, semilla: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = tipo
	n.frequency = frecuencia
	n.fractal_octaves = octavas
	n.seed = semilla
	return n


## Imagen de un ruido que se repite sin costuras, en 0..1.
func _imagen(n: FastNoiseLite, lado: int) -> Image:
	var img := n.get_seamless_image(lado, lado, false, false, 0.15, true)
	img.convert(Image.FORMAT_L8)
	return img


func _grano() -> void:
	var lado := LADO
	var manchas := _imagen(_ruido(FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.003, 5, 11), lado)
	var medio := _imagen(_ruido(FastNoiseLite.TYPE_SIMPLEX, 0.02, 3, 13), lado)
	var fino := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.25, 2, 12), lado)
	var img := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for y in lado:
		for x in lado:
			var v := 0.66 + 0.2 * manchas.get_pixel(x, y).r + 0.08 * medio.get_pixel(x, y).r + 0.06 * fino.get_pixel(x, y).r
			img.set_pixel(x, y, Color(v, v, v))
	img.save_png(CARPETA + "grano.png")


func _poro() -> void:
	var lado := 512
	var a := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.12, 2, 41), lado)
	var b := _imagen(_ruido(FastNoiseLite.TYPE_CELLULAR, 0.04, 1, 42), lado)
	var img := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for y in lado:
		for x in lado:
			var v := 0.7 + 0.18 * a.get_pixel(x, y).r + 0.12 * b.get_pixel(x, y).r
			img.set_pixel(x, y, Color(v, v, v))
	img.save_png(CARPETA + "poro.png")


func _relieve() -> void:
	var lado := LADO
	var bultos := _imagen(_ruido(FastNoiseLite.TYPE_CELLULAR, 0.025, 1, 21), lado)
	var fino := _imagen(_ruido(FastNoiseLite.TYPE_SIMPLEX, 0.045, 4, 22), lado)
	var poros := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.3, 1, 23), lado)
	var alto := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for y in lado:
		for x in lado:
			var v := 0.55 * bultos.get_pixel(x, y).r + 0.35 * fino.get_pixel(x, y).r + 0.1 * poros.get_pixel(x, y).r
			alto.set_pixel(x, y, Color(v, v, v))
	alto.bump_map_to_normal_map(6.0)
	alto.save_png(CARPETA + "relieve_n.png")


func _ruido_escenario() -> void:
	var lado := LADO
	var r := _imagen(_ruido(FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.003, 5, 31), lado)
	var g := _imagen(_ruido(FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.0125, 5, 32), lado)
	var b := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.15, 3, 33), lado)
	var celdas := _ruido(FastNoiseLite.TYPE_CELLULAR, 0.01, 1, 34)
	celdas.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	var a := _imagen(celdas, lado)
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	for y in lado:
		for x in lado:
			img.set_pixel(x, y, Color(r.get_pixel(x, y).r, g.get_pixel(x, y).r, b.get_pixel(x, y).r, a.get_pixel(x, y).r))
	img.save_png(CARPETA + "ruido.png")
