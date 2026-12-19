extends SceneTree
## Genera las texturas de ruido del acabado (se repiten sin costuras) en res://arte/texturas/.
## Son la fuente de verdad: si se cambian aquí, se regeneran y se vuelven a importar.
##   godot --headless --path juego --script utilidades/generar_texturas.gd
##
##   grano.png       gris claro con manchas y grano fino: multiplica el color de los personajes (y su rugosidad)
##   poro.png        grano muy fino casi blanco: segunda capa («detalle») de los personajes, a escala pequeña;
##                   da textura de cerca sin manchar de lejos
##   relieve_n.png   mapa de normales de bultos pequeños: piel martillada en el metal, trama en la tela
##   tejido.png      trama de tafetán (hilos que se cruzan por encima y por debajo), casi blanca: capa de detalle de
##                   las telas (tarea juguetes); tejido_n.png es su mapa de normales. HILOS_TEJIDO hilos por lado
##   ruido.png       cuatro ruidos en RGBA para el escenario: R manchas grandes, G medianas, B grano fino,
##                   A celdas (piedras, losas)
## Las frecuencias van en «por píxel»: al doblar el lado se dividen por dos para que el dibujo mida lo mismo y lo
## que se gana es detalle (una octava más).
## Con argumento, solo esas:  ... --script utilidades/generar_texturas.gd -- tejido

const CARPETA := "res://arte/texturas/"
const LADO := 1024
const HILOS_TEJIDO := 32  ## hilos por lado de tejido.png (par: el cruce casa al repetirse)
const LADO_TEJIDO := 512
const FIBRAS_PELO := 24  ## hebras por lado de hebras.png


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	var solo := OS.get_cmdline_user_args()
	var todas := solo.is_empty()
	if todas or "grano" in solo:
		_grano()
	if todas or "poro" in solo:
		_poro()
	if todas or "relieve" in solo:
		_relieve()
	if todas or "tejido" in solo:
		_tejido()
	if todas or "hebras" in solo:
		_hebras()
	if todas or "ruido" in solo:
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


## Tafetán: en cada celda de la cuadrícula de hilos va por encima el hilo horizontal o el vertical, alternando como
## un tablero. El de encima es un bulto redondeado a lo ancho y algo arqueado a lo largo; entre hilos, un surco.
func _tejido() -> void:
	var lado := LADO_TEJIDO
	var celda := lado / HILOS_TEJIDO
	var fibras := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.35, 2, 51), lado)
	var alto := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	var color := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for y in lado:
		for x in lado:
			var i := x / celda
			var j := y / celda
			var u := (float(x % celda) + 0.5) / celda
			var v := (float(y % celda) + 0.5) / celda
			var encima_h := (i + j) % 2 == 0
			var ancho := v if encima_h else u  # a lo ancho del hilo de encima
			var largo := u if encima_h else v
			var h := sin(PI * ancho) * (0.65 + 0.35 * sin(PI * largo))
			h = clampf(h + 0.08 * (fibras.get_pixel(x, y).r - 0.5), 0.0, 1.0)
			alto.set_pixel(x, y, Color(h, h, h))
			var c := 0.8 + 0.2 * h
			color.set_pixel(x, y, Color(c, c, c))
	color.save_png(CARPETA + "tejido.png")
	alto.bump_map_to_normal_map(4.0)
	alto.save_png(CARPETA + "tejido_n.png")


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


## Hebras de pelo: fibras redondeadas casi verticales (con una ondulación suave y un hilo que se afina a ratos), cada
## una con su tono: a distancia se lee un mechón de hilos, no una lámina lisa. Se repite sin costuras en los dos ejes.
func _hebras() -> void:
	var lado := LADO_TEJIDO
	var fibras := _imagen(_ruido(FastNoiseLite.TYPE_VALUE, 0.05, 2, 77), lado)
	var alto := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	var color := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for y in lado:
		var t := float(y) / lado
		for x in lado:
			var u := float(x) / lado * FIBRAS_PELO
			var i := int(floor(u + 0.25 * sin(TAU * 3.0 * t + int(u) * 1.7)))
			var f := fposmod(u + 0.25 * sin(TAU * 3.0 * t + float(int(u)) * 1.7), 1.0)
			var tono := fposmod(sin(float(posmod(i, FIBRAS_PELO)) * 12.9898) * 43758.5453, 1.0)
			var h := pow(sin(PI * f), 0.7) * (0.85 + 0.15 * sin(TAU * 2.0 * t + tono * 6.0))
			h = clampf(h + 0.1 * (fibras.get_pixel(x, y).r - 0.5), 0.0, 1.0)
			alto.set_pixel(x, y, Color(h, h, h))
			var c := (0.5 + 0.5 * h) * (0.72 + 0.28 * tono)
			color.set_pixel(x, y, Color(c, c, c))
	color.save_png(CARPETA + "hebras.png")
	alto.bump_map_to_normal_map(5.0)
	alto.save_png(CARPETA + "hebras_n.png")
