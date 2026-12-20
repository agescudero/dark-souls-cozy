extends Node
## Autoload «IconosEntrada»: convierte las marcas de botón de los textos en iconos.
##     IconosEntrada.formatear("Pulsa {atacar} para atacar.")  →  "Pulsa [img=…]res://ui/iconos/xbox/x.svg[/img] para atacar."
## El resultado es BBCode para un RichTextLabel (con bbcode_enabled). Todos los textos del tutorial pasan por aquí.
##
## Las marcas son las acciones «de diseño» del tutorial (mover, atacar, bloquear, interactuar, confirmar...), no las del
## InputMap: «bloquear» es la acción «defender» (RT). Cada familia de mando tiene su tabla marca → icono.
## De momento se fuerza XBOX. Para detectar el mando solo (por el último dispositivo usado) basta con cambiar
## familia_actual: quien enseñe textos escucha familia_cambiada y los vuelve a formatear.
##
## Iconos: SVG neutros, sin logotipos, generados con  godot --headless --path juego -s res://utilidades/generar_iconos.gd
## en ui/iconos/<familia>/. PlayStation y teclado tienen la tabla rellena pero aún no tienen iconos: se escribe
## el nombre de la tecla o del botón en negrita.

signal familia_cambiada(familia: Familia)

enum Familia { XBOX, PLAYSTATION, TECLADO }

const CARPETA := "res://ui/iconos"
const CARPETA_FAMILIA := {Familia.XBOX: "xbox", Familia.PLAYSTATION: "playstation", Familia.TECLADO: "teclado"}
const ALTO_ICONO := 30  ## px del icono dentro del texto

## Marca → nombre del icono (archivo <nombre>.svg) o, si no hay icono, el texto que se escribe.
const TABLAS := {
	Familia.XBOX: {
		&"mover": "stick", &"atacar": "x", &"bloquear": "rt", &"interactuar": "y", &"confirmar": "a",
		&"saltar": "a", &"rodar": "b", &"volver": "b", &"equipo": "start", &"pausa": "back", &"curar": "y", &"fijar": "r3", &"atuendo": "cruceta_lr",
	},
	Familia.PLAYSTATION: {
		&"mover": "L", &"atacar": "▢", &"bloquear": "R2", &"interactuar": "△", &"confirmar": "✕",
		&"saltar": "✕", &"rodar": "◯", &"volver": "◯", &"equipo": "Options", &"pausa": "Create", &"curar": "△", &"fijar": "R3", &"atuendo": "◀ ▶",
	},
	Familia.TECLADO: {
		&"mover": "WASD", &"atacar": "J", &"bloquear": "K", &"interactuar": "E", &"confirmar": "Espacio",
		&"saltar": "Espacio", &"rodar": "Mayús", &"volver": "Retroceso", &"equipo": "I", &"pausa": "Esc", &"curar": "F", &"fijar": "Q", &"atuendo": "← →",
	},
}

var familia_actual := Familia.XBOX:
	set(f):
		if f == familia_actual:
			return
		familia_actual = f
		familia_cambiada.emit(f)

var _marca := RegEx.create_from_string("\\{([a-z_]+)\\}")


## Cambia cada {marca} por el icono de la familia actual. Una marca desconocida se deja tal cual y se avisa.
func formatear(texto: String) -> String:
	return formatear_para(texto, familia_actual)


func formatear_para(texto: String, familia: Familia) -> String:
	var tabla: Dictionary = TABLAS[familia]
	var salida := ""
	var desde := 0
	for m: RegExMatch in _marca.search_all(texto):
		salida += texto.substr(desde, m.get_start() - desde)
		var marca := StringName(m.get_string(1))
		if tabla.has(marca):
			salida += _icono(tabla[marca], familia)
		else:
			push_warning("IconosEntrada: marca desconocida «%s» en «%s»" % [m.get_string(), texto])
			salida += m.get_string()
		desde = m.get_end()
	return salida + texto.substr(desde)


## Ruta del icono (o "" si esa familia aún no lo tiene).
func ruta_icono(nombre: String, familia: Familia) -> String:
	var ruta := "%s/%s/%s.svg" % [CARPETA, CARPETA_FAMILIA[familia], nombre]
	return ruta if ResourceLoader.exists(ruta) else ""


func _icono(nombre: String, familia: Familia) -> String:
	var ruta := ruta_icono(nombre, familia)
	if ruta == "":
		return "[b]%s[/b]" % nombre
	return "[img=%dx%d]%s[/img]" % [ALTO_ICONO, ALTO_ICONO, ruta]
