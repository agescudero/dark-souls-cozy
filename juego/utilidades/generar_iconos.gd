extends SceneTree
## Genera los iconos de botón del mando de Xbox en ui/iconos/xbox/ (SVG neutros, sin logotipos: un círculo con la
## letra, una pastilla para LB / RB, un gatillo para RT, un stick y dos botones pequeños redondos para Start (tres
## rayas) y Back (dos ventanas superpuestas)). Los usa IconosEntrada.
##   herramientas/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path juego -s res://utilidades/generar_iconos.gd
## y después  --import  para que Godot los importe. Más adelante se pueden cambiar por el paquete «Input Prompts» de
## Kenney (CC0) con los mismos nombres de archivo.
##
## Las letras se dibujan con trazos (no con texto: el lector de SVG de Godot no trae fuentes), en una caja de 10 × 14.

const CARPETA := "res://ui/iconos/xbox"
const FONDO := "#1d1b20"
const BORDE := "#e8e2d0"
const CLARO := "#e8e2d0"

const LETRAS := {
	"A": "M0,14 L5,0 L10,14 M2.2,8.6 L7.8,8.6",
	"B": "M0,14 L0,0 L5.5,0 Q9.5,0 9.5,3.5 Q9.5,7 5.5,7 L0,7 M5.5,7 Q10,7 10,10.5 Q10,14 5.5,14 L0,14",
	"X": "M0,0 L10,14 M10,0 L0,14",
	"Y": "M0,0 L5,7 L10,0 M5,7 L5,14",
	"L": "M0.5,0 L0.5,14 L9,14",
	"R": "M0,14 L0,0 L5.5,0 Q10,0 10,3.6 Q10,7.2 5.5,7.2 L0,7.2 M5,7.2 L10,14",
	"T": "M0,0 L10,0 M5,0 L5,14",
	"3": "M0,1 Q2,0 5,0 Q10,0 10,3.4 Q10,6.8 4.5,6.8 Q10,6.8 10,10.4 Q10,14 5,14 Q2,14 0,13",
}
const COLOR_LETRA := {"A": "#6dbf5b", "B": "#e0604f", "X": "#5592e0", "Y": "#e8c547"}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	for l: String in ["A", "B", "X", "Y"]:
		_guardar(l.to_lower(), '<circle cx="32" cy="32" r="28" fill="%s" stroke="%s" stroke-width="3"/>' % [FONDO, BORDE]
				+ _texto(l, 32, 32, 2.0, COLOR_LETRA[l]))
	for par: Array in [["lb", "LB"], ["rb", "RB"]]:
		_guardar(par[0], '<rect x="5" y="16" width="54" height="32" rx="14" fill="%s" stroke="%s" stroke-width="3"/>'
				% [FONDO, BORDE] + _texto(par[1], 32, 32, 1.3, CLARO))
	# Gatillo: más alto que ancho, con la parte de arriba redonda
	_guardar("rt", '<path d="M14,58 L14,22 Q14,6 32,6 Q50,6 50,22 L50,58 Z" fill="%s" stroke="%s" stroke-width="3" stroke-linejoin="round"/>'
			% [FONDO, BORDE] + _texto("RT", 32, 36, 1.2, CLARO))
	# Stick: base, seta y cuatro flechas
	var flechas := ""
	for k in 4:
		var ang := k * PI / 2.0
		var c := Vector2(32, 32) + Vector2(cos(ang), sin(ang)) * 24.0
		var t := Vector2(cos(ang), sin(ang))
		var n := Vector2(-t.y, t.x)
		var p1 := c + t * 4.0
		var p2 := c - t * 2.0 + n * 4.0
		var p3 := c - t * 2.0 - n * 4.0
		flechas += '<path d="M%.1f,%.1f L%.1f,%.1f L%.1f,%.1f Z" fill="%s"/>' % [p1.x, p1.y, p2.x, p2.y, p3.x, p3.y, CLARO]
	_guardar("stick", '<circle cx="32" cy="32" r="28" fill="%s" stroke="%s" stroke-width="3"/>' % [FONDO, BORDE]
			+ '<circle cx="32" cy="32" r="13" fill="#4a4550" stroke="%s" stroke-width="2.5"/>' % CLARO + flechas)
	# R3: pulsar el stick derecho (fijar enemigo): el disco del mando, un aro de puntos y «R3» en medio.
	_guardar("r3", '<circle cx="32" cy="32" r="28" fill="%s" stroke="%s" stroke-width="3"/>' % [FONDO, BORDE]
			+ '<circle cx="32" cy="32" r="21" fill="none" stroke="#4a4550" stroke-width="2.5" stroke-dasharray="3 4"/>'
			+ _texto("R3", 32.0, 32.0, 1.2, CLARO))
	# Cruceta ← → (cambiar de atuendo): la cruz del mando con las puntas izquierda y derecha resaltadas.
	var cruz := '<path d="M26,6 L38,6 L38,26 L58,26 L58,38 L38,38 L38,58 L26,58 L26,38 L6,38 L6,26 L26,26 Z" fill="%s" stroke="%s" stroke-width="3" stroke-linejoin="round"/>' % [FONDO, BORDE]
	var puntas := ""
	for lado: int in [-1, 1]:
		var x := 32.0 + lado * 21.0
		puntas += '<path d="M%.1f,32 L%.1f,25 L%.1f,39 Z" fill="%s"/>' % [x + lado * 5.0, x - lado * 3.0, x - lado * 3.0, CLARO]
	_guardar("cruceta_lr", cruz + puntas)
	# Start y Back: botones pequeños del centro del mando (círculo más chico, con su símbolo).
	var boton_centro := '<circle cx="32" cy="32" r="22" fill="%s" stroke="%s" stroke-width="3"/>' % [FONDO, BORDE]
	var rayas := ""
	for y: int in [24, 32, 40]:
		rayas += '<path d="M21,%d L43,%d" stroke="%s" stroke-width="3.5" stroke-linecap="round"/>' % [y, y, CLARO]
	_guardar("start", boton_centro + rayas)
	_guardar("back", boton_centro
			+ '<rect x="20" y="21" width="16" height="13" rx="2" fill="none" stroke="%s" stroke-width="3"/>' % CLARO
			+ '<rect x="28" y="29" width="16" height="13" rx="2" fill="%s" stroke="%s" stroke-width="3"/>' % [FONDO, CLARO])
	print("Iconos generados en %s" % CARPETA)
	quit()


## Letras centradas en (cx, cy) a la escala dada (1 = 10 × 14 px por letra).
func _texto(letras: String, cx: float, cy: float, escala: float, color: String) -> String:
	var hueco := 4.0
	var ancho := letras.length() * 10.0 + (letras.length() - 1) * hueco
	var x0 := cx - ancho * escala * 0.5
	var y0 := cy - 7.0 * escala
	var s := ""
	for i in letras.length():
		var x := x0 + i * (10.0 + hueco) * escala
		s += ('<path transform="translate(%.2f,%.2f) scale(%.2f)" d="%s" fill="none" stroke="%s" stroke-width="%.2f" '
				+ 'stroke-linecap="round" stroke-linejoin="round"/>') % [x, y0, escala, LETRAS[letras[i]], color, 2.4 / escala * 1.4]
	return s


func _guardar(nombre: String, cuerpo: String) -> void:
	var f := FileAccess.open("%s/%s.svg" % [CARPETA, nombre], FileAccess.WRITE)
	f.store_string('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">%s</svg>\n' % cuerpo)
	f.close()
