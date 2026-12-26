@tool
class_name PresupuestoTriangulos
extends RefCounted
## Directriz permanente de triángulos por personaje (tarea «mejora-modelos-triangulos»). Cuatro categorías con un tope
## duro y un suelo (el 85 %): el tope garantiza que nada pese de más y el suelo, que la jerarquía de detalle no se rompa
## (protagonista > realeza > jefe > gente común... por cifra: 20.000 > 18.000 > 16.000 > 12.000). Solo datos y consultas puras.
## La hace cumplir la unitaria prueba_presupuesto_triangulos.

const SUELO := 0.85

## Categoría → tope de triángulos.
const TOPES := {
	&"protagonista": 20000,
	&"jefe": 18000,
	&"realeza": 16000,
	&"comun": 12000,
}

## Archivo .glb de personaje (sin extensión) → categoría.
const ASIGNACION := {
	"caballero_v3_animado": &"protagonista",
	"mago_negro_v1_animado": &"jefe",
	"rey_v2_animado": &"realeza",
	"rey_oscuro_v2_animado": &"realeza",
	"reina_v2_animado": &"realeza",
	"reina_oscura_v2_animado": &"realeza",
	"capitan_v2_animado": &"realeza",
	"sacerdote_v2_animado": &"realeza",
	"curandero_v2_animado": &"realeza",
	"esqueleto_v1_animado": &"comun",
	"arquero_v1_animado": &"comun",
	"esqueleto_sin_escudo_v1_animado": &"comun",
	"esqueleto_mago_v1_animado": &"comun",
	"hechicero_oscuro_v1_animado": &"comun",
	"rume_anciano_v1_animado": &"comun",
	"rume_mujer_v1_animado": &"comun",
	"rume_artesano_v1_animado": &"comun",
	"aldeano_anciana_v1_animado": &"comun",
	"aldeano_granjero_v1_animado": &"comun",
	"aldeano_guardia_v1_animado": &"comun",
	"aldeano_herrero_v1_animado": &"comun",
	"aldeano_lenador_v1_animado": &"comun",
	"aldeano_mercader_v1_animado": &"comun",
	"aldeano_nina_v1_animado": &"comun",
	"aldeano_nino_v1_animado": &"comun",
	"aldeano_panadera_v1_animado": &"comun",
	"aldeano_pastora_v1_animado": &"comun",
	"aldeano_pescador_v1_animado": &"comun",
	"aldeano_tabernera_v1_animado": &"comun",
}

## Modelos aún sin rediseñar: cota provisional (su recuento actual redondeado hacia arriba); solo se les exige no crecer.
## Cada tarea de rediseño saca de aquí a su grupo (pasa a tope + suelo). Cuando quede vacía, se borra.
## Un glb con varios conjuntos (el protagonista: coraza y túnica) se pendientea por «glb:conjunto».
const PENDIENTES := {
}

## Superficies (órdenes de dibujo) que puede tener un modelo fundido (tarea fundir-personajes), ocultas incluidas y sin
## contar las de solo sombra: 15, y 25 el protagonista.
static func tope_superficies(glb: String) -> int:
	return 25 if categoria_de(glb) == &"protagonista" else 15


## Escenario y atrezo (tarea presupuesto-rendimiento): todo `.glb` de arte/ que no sea de un personaje. Ocultas
## incluidas, sin contar las de solo sombra.
const TOPE_ESCENA := 10

## Modelos que ya pasaban de TOPE_ESCENA al poner el tope: congelados, no pueden crecer. Los que bajen de él se sacan
## de la lista (lo exige prueba_salud).
const PENDIENTES_ESCENA := {
	"trono_reina_v1": 40,
	"trono_rey_v1": 36,
	"memorial_v1": 36,
	"atrezo_esqueleto_v1": 34,
	"armas_rotas_v1": 16,
	"sombrero_caido_v1": 14,
}


## Un `.glb` de personaje, o la versión sin animar de uno (no se funde ni sale en el juego).
static func es_de_personaje(glb: String) -> bool:
	var base := _base(glb)
	return ASIGNACION.has(base) or ASIGNACION.has(base + "_animado")


## Lo que puede tener un modelo de escenario o atrezo: su cifra congelada o TOPE_ESCENA.
static func tope_superficies_escena(glb: String) -> int:
	return PENDIENTES_ESCENA.get(_base(glb), TOPE_ESCENA) as int


static func superficies(escena: Node) -> int:
	var total := 0
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh and mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			total += mi.mesh.get_surface_count()
	return total


static func categoria_de(glb: String) -> StringName:
	return ASIGNACION.get(_base(glb), &"") as StringName


static func tope(glb: String) -> int:
	return TOPES.get(categoria_de(glb), 0) as int


static func suelo(glb: String) -> int:
	return int(tope(glb) * SUELO)



static func _visible(n: Node3D) -> bool:
	var actual: Node = n
	while actual != null:
		if actual is Node3D and not (actual as Node3D).visible:
			return false
		actual = actual.get_parent()
	return true


static func _base(glb: String) -> String:
	return glb.get_file().get_basename()


## Clave de PENDIENTES de un conjunto de un glb («glb» a secas si solo tiene uno).
static func clave_pendiente(glb: String, conjunto: StringName) -> String:
	var base := _base(glb)
	return base if conjunto == &"todo" else "%s:%s" % [base, conjunto]


## Cota provisional de un conjunto, o 0 si ya se le exige tope y suelo.
static func cota_pendiente(glb: String, conjunto: StringName) -> int:
	return PENDIENTES.get(clave_pendiente(glb, conjunto), 0) as int


## Triángulos de las mallas visibles en reposo (sin las ocultas por defecto, como las fundas de armas, ni las que solo
## proyectan sombra), por conjunto
## que se lleva a la vez. Casi todos los modelos tienen un solo conjunto (&"todo"); el protagonista, dos vestimentas
## con sus armas: &"caballero" (coraza, espada, escudo) y &"hechicero" (túnica y bastón), como las reparte
## AparienciaJugador._clasificar_piezas (nombre «mago_*» o colgar de «baston»).
static func conjuntos(escena: Node, glb: String) -> Dictionary:
	var por_conjunto := {}
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not _visible(mi) or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		var c := &"todo"
		if categoria_de(glb) == &"protagonista":
			var suya := mi.get_meta(&"categoria", &"") as StringName  # fundido (Piezas.CATEGORIA)
			var mago := suya == &"tunica" or suya == &"baston"
			c = &"hechicero" if mago or String(mi.name).begins_with("mago_") else &"caballero"
		var tris := 0
		for i in mi.mesh.get_surface_count():
			tris += (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		por_conjunto[c] = (por_conjunto.get(c, 0) as int) + tris
	return por_conjunto


static func _cuelga_de(n: Node, padre: String) -> bool:
	var p := n.get_parent()
	while p:
		if p.name == padre:
			return true
		p = p.get_parent()
	return false
