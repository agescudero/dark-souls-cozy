class_name Pieza
extends Resource
## Una pieza de equipo como DATOS: nombre, ranura y lo que cambia (velocidad, vida, maná...). Es un Resource
## (en Godot, un objeto de datos que se puede guardar como archivo .tres y editar en el inspector; aquí se
## crean por código en el catálogo de Equipo).
##
## ¿Por qué no una jerarquía Arma / Armadura / Escudo? Porque hoy las piezas solo se diferencian en NÚMEROS,
## no en comportamiento: una sola clase con campos es más simple y añadir una pieza es añadir una línea al
## catálogo. Cuando una pieza traiga comportamiento propio (p. ej. cada arma con su tabla de golpes), entonces
## sí: una subclase (Arma extends Pieza) con lo que la distinga. Ver docs/arquitectura.md.

@export var id: StringName  ## identificador (Equipo.ESPADA, Equipo.CORAZA...)
@export var nombre := ""
@export_multiline var descripcion := ""
@export var ranura := Equipo.Ranura.VESTIMENTA
## Suma al factor de velocidad: −0,2 = un 20 % más lento sobre Equipo.VELOCIDAD_BASE.
@export var mod_velocidad := 0.0
## Rombos de vida que añade (la coraza: +1).
@export var vida_extra := 0
## Maná máximo que da (la túnica: 3). Sin ninguna pieza con maná, no hay barra de maná.
@export var mana := 0
## Vestimenta necesaria para llevarla (&"" = ninguna): la espada y el escudo piden la coraza.
@export var requiere: StringName = &""
## Arma cuerpo a cuerpo: tiene el ataque en caída.
@export var cuerpo_a_cuerpo := false


static func crear(p_id: StringName, p_ranura: Equipo.Ranura, p_nombre: String, p_descripcion: String) -> Pieza:
	var p := Pieza.new()
	p.id = p_id
	p.ranura = p_ranura
	p.nombre = p_nombre
	p.descripcion = p_descripcion
	return p
