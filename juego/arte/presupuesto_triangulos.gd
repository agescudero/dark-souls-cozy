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
	"rey_v1_animado": &"realeza",
	"rey_oscuro_v1_animado": &"realeza",
	"reina_v1_animado": &"realeza",
	"reina_oscura_v1_animado": &"realeza",
	"capitan_v1_animado": &"realeza",
	"sacerdote_v1_animado": &"realeza",
	"curandero_v1_animado": &"realeza",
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
	"aldeano_anciana_v1_animado": 8600,
	"aldeano_granjero_v1_animado": 9300,
	"aldeano_guardia_v1_animado": 9700,
	"aldeano_herrero_v1_animado": 8600,
	"aldeano_lenador_v1_animado": 9500,
	"aldeano_mercader_v1_animado": 10000,
	"aldeano_nina_v1_animado": 9100,
	"aldeano_nino_v1_animado": 8300,
	"aldeano_panadera_v1_animado": 9100,
	"aldeano_pastora_v1_animado": 8200,
	"aldeano_pescador_v1_animado": 8900,
	"aldeano_tabernera_v1_animado": 8800,
	"arquero_v1_animado": 3300,
	"capitan_v1_animado": 6400,
	"curandero_v1_animado": 6800,
	"esqueleto_v1_animado": 3300,
	"esqueleto_mago_v1_animado": 4000,
	"esqueleto_sin_escudo_v1_animado": 3200,
	"hechicero_oscuro_v1_animado": 6900,
	"mago_negro_v1_animado": 7200,
	"reina_oscura_v1_animado": 6800,
	"reina_v1_animado": 6800,
	"rey_oscuro_v1_animado": 6700,
	"rey_v1_animado": 7000,
	"rume_anciano_v1_animado": 8900,
	"rume_artesano_v1_animado": 7700,
	"rume_mujer_v1_animado": 8000,
	"sacerdote_v1_animado": 7500,
}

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


## Triángulos de las mallas visibles en reposo (sin las ocultas por defecto, como las fundas de armas), por conjunto
## que se lleva a la vez. Casi todos los modelos tienen un solo conjunto (&"todo"); el protagonista, dos vestimentas
## con sus armas: &"caballero" (coraza, espada, escudo) y &"hechicero" (túnica y bastón), como las reparte
## AparienciaJugador._clasificar_piezas (nombre «mago_*» o colgar de «baston»).
static func conjuntos(escena: Node, glb: String) -> Dictionary:
	var por_conjunto := {}
	for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not _visible(mi):
			continue
		var c := &"todo"
		if categoria_de(glb) == &"protagonista":
			c = &"hechicero" if String(mi.name).begins_with("mago_") or _cuelga_de(mi, "baston") else &"caballero"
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
