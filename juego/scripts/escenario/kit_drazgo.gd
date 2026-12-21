class_name KitDrazgo
extends RefCounted
## El kit de arquitectura drazga (docs/drazgos.md): el catálogo de piezas y cómo se pone una. El modelo sale de
## arte/escenario/drazgo/drazgo_v1.py; aquí se le dan el acabado y un choque simple, aparte de la malla.
##
## Rejilla de 1 m: el origen de cada pieza es el centro de su planta, a ras de suelo, y el frente mira a +Z. Se colocan
## con giros de 90°.

const RUTA := "res://arte/drazgo/drazgo_%s_v1.glb"

## id → planta (ancho X, fondo Z), altura máxima, triángulos máximos y choque: «cajas» [[centro, tamaño], ...] o
## «prisma» [radio, alto] (de ocho lados: el caballero se engancha en los cilindros). Sin choque: se pisa o va pintada.
const PIEZAS := {
	&"muro_alto_4": {"planta": Vector2(4, 1), "alto": 2.56, "tris": 2500,
			"cajas": [[Vector3(0, 1.25, 0), Vector3(4, 2.5, 1)]]},
	&"muro_alto_2": {"planta": Vector2(2, 1), "alto": 2.56, "tris": 2500,
			"cajas": [[Vector3(0, 1.25, 0), Vector3(2, 2.5, 1)]]},
	&"muro_bajo_4": {"planta": Vector2(4, 1), "alto": 1.0, "tris": 2500,
			"cajas": [[Vector3(0, 0.5, 0), Vector3(4, 1, 1)]]},
	&"muro_bajo_2": {"planta": Vector2(2, 1), "alto": 1.0, "tris": 2500,
			"cajas": [[Vector3(0, 0.5, 0), Vector3(2, 1, 1)]]},
	&"muro_roto": {"planta": Vector2(4, 1), "alto": 2.56, "tris": 2500,
			"cajas": [[Vector3(-1.3, 1.25, 0), Vector3(1.4, 2.5, 1)], [Vector3(0.1, 0.825, 0), Vector3(1.4, 1.65, 1)],
					[Vector3(1.4, 0.45, 0), Vector3(1.2, 0.9, 1)]]},
	&"contrafuerte": {"planta": Vector2(1, 1), "alto": 3.3, "tris": 2500,
			"cajas": [[Vector3(0, 1.2, 0), Vector3(1, 2.4, 1)]]},
	&"columna": {"planta": Vector2(1.35, 1.35), "alto": 3.6, "tris": 4500, "prisma": [0.6, 3.3]},
	&"columna_rota": {"planta": Vector2(1.7, 1.7), "alto": 1.7, "tris": 2500, "prisma": [0.8, 1.6]},
	&"columna_caida": {"planta": Vector2(4, 2), "alto": 1.1, "tris": 2500,
			"cajas": [[Vector3(-0.73, 0.45, 0), Vector3(2.35, 0.9, 1)], [Vector3(1.22, 0.5, 0), Vector3(1.35, 1, 1)]]},
	&"arco": {"planta": Vector2(6, 1), "alto": 6.7, "tris": 4500,
			"cajas": [[Vector3(-2.5, 1.25, 0), Vector3(1, 2.5, 1)], [Vector3(2.5, 1.25, 0), Vector3(1, 2.5, 1)]]},
	&"peldano_4": {"planta": Vector2(4, 0.7), "alto": 0.04, "tris": 300},
	&"peldano_2": {"planta": Vector2(2, 0.7), "alto": 0.04, "tris": 300},
	&"losa_a": {"planta": Vector2(2, 2), "alto": 0.02, "tris": 300},
	&"losa_b": {"planta": Vector2(2, 2), "alto": 0.02, "tris": 300},
	&"losa_c": {"planta": Vector2(2, 2), "alto": 0.02, "tris": 300},
	&"pretil_2": {"planta": Vector2(2, 0.55), "alto": 0.6, "tris": 2500,
			"cajas": [[Vector3(0, 0.3, 0), Vector3(2, 0.6, 0.5)]]},
	&"hornacina": {"planta": Vector2(2, 1), "alto": 2.56, "tris": 2500,
			"cajas": [[Vector3(0, 1.25, 0), Vector3(2, 2.5, 1)]]},
	&"panel_relieve": {"planta": Vector2(6, 0.5), "alto": 2.05, "tris": 2500,
			"cajas": [[Vector3(0, 1, 0), Vector3(6, 2, 0.5)]]},
	&"brasero": {"planta": Vector2(1, 1), "alto": 1.15, "tris": 2500, "prisma": [0.45, 1.0]},
	&"puerta_marco": {"planta": Vector2(5, 1), "alto": 3.35, "tris": 2500,
			"cajas": [[Vector3(-2.25, 1.3, 0), Vector3(0.5, 2.6, 1)], [Vector3(2.25, 1.3, 0), Vector3(0.5, 2.6, 1)]]},
	&"puerta_losa": {"planta": Vector2(4, 0.4), "alto": 2.6, "tris": 2500,
			"cajas": [[Vector3(0, 1.3, 0), Vector3(4, 2.6, 0.4)]]},
	# Cámara del jefe (kit-drazgo-camara). El grabado se cuelga del nodo «Hueco» del muro; no choca.
	&"muro_monumental_4": {"planta": Vector2(4, 1), "alto": 5.0, "tris": 2500,
			"cajas": [[Vector3(0, 2.5, 0), Vector3(4, 5, 1)]]},
	&"contrafuerte_monumental": {"planta": Vector2(1, 1), "alto": 5.4, "tris": 2500,
			"cajas": [[Vector3(0, 2.4, 0), Vector3(1, 4.8, 1)]]},
	&"media_columna": {"planta": Vector2(0.9, 0.45), "alto": 3.6, "tris": 2500,
			"cajas": [[Vector3(0, 1.8, 0), Vector3(0.9, 3.6, 0.45)]]},
	&"pila_ritual": {"planta": Vector2(1.6, 1.6), "alto": 0.8, "tris": 2500, "prisma": [0.8, 0.8]},
	&"muro_monumental_2": {"planta": Vector2(2, 1), "alto": 5.0, "tris": 2500,
			"cajas": [[Vector3(0, 2.5, 0), Vector3(2, 5, 1)]]},
	&"grabado_g1_ofrenda": {"planta": Vector2(3.2, 0.12), "alto": 2.0, "tris": 1500},
	&"grabado_g2_vigilia": {"planta": Vector2(3.2, 0.12), "alto": 2.0, "tris": 1500},
	&"grabado_g3_diosa_luna": {"planta": Vector2(3.2, 0.12), "alto": 2.0, "tris": 1500},
	&"grabado_g4_sombra": {"planta": Vector2(1.4, 0.12), "alto": 2.4, "tris": 1500},
	&"grabado_g5_ultima_llama": {"planta": Vector2(1.4, 0.12), "alto": 2.4, "tris": 1500},
	&"circulo_ritual": {"planta": Vector2(6.4, 6.4), "alto": 0.02, "tris": 2500},
	# El sello del tutorial 04 (kit-drazgo-sello). El cristal tiene el origen en su centro («centrado»: es su eje de giro y
	# de flotación) y no choca: lo hará CristalDrazgo. En la puerta, «cajas» es el marco y «cajas_losa» la losa, que el
	# código hunde por separado (nodo «Losa»). El relieve se cuelga de un muro; el tramo caído se pisa.
	&"cristal_drazgo": {"planta": Vector2(0.54, 0.54), "alto": 0.75, "tris": 2500, "centrado": true},
	&"pedestal_alto": {"planta": Vector2(2.4, 2.4), "alto": 3.1, "tris": 2500,
			"cajas": [[Vector3(0, 0.65, 0), Vector3(2.4, 1.3, 2.4)]], "prisma": [0.35, 3.0]},
	&"puerta_losa_grande": {"planta": Vector2(7.6, 1.0), "alto": 5.4, "tris": 2500,
			"cajas": [[Vector3(-3.4, 2.25, 0), Vector3(0.8, 4.5, 1)], [Vector3(3.4, 2.25, 0), Vector3(0.8, 4.5, 1)],
					[Vector3(0, 4.95, 0), Vector3(7.6, 0.9, 1)]],
			"cajas_losa": [[Vector3(0, 2.25, 0), Vector3(6, 4.5, 0.8)]]},
	&"relieve_baston": {"planta": Vector2(2.7, 0.32), "alto": 1.75, "tris": 1500},
	&"balaustrada_entera_2": {"planta": Vector2(2, 0.5), "alto": 1.0, "tris": 2500,
			"cajas": [[Vector3(0, 0.5, 0), Vector3(2, 1, 0.5)]]},
	&"balaustrada_huecos_2": {"planta": Vector2(2, 0.5), "alto": 1.0, "tris": 2500,
			"cajas": [[Vector3(-0.65, 0.5, 0), Vector3(0.7, 1, 0.5)], [Vector3(0.75, 0.5, 0), Vector3(0.5, 1, 0.5)]]},
	&"balaustrada_caida_2": {"planta": Vector2(2, 0.7), "alto": 0.3, "tris": 2500},
}

## Materiales que brillan con su propio color: [color, emisión]. Cobalto drazgo (docs/niveles/tutorial_04_prompt.md §1);
## ningún canal pasa de 0,9: nada blanco, el blanco puro es solo de la esperanza. Cada mitad del sello es un material
## aparte para poder apagarla sola (ojo: se cachean por nombre; quien las apague tiene que duplicar el material).
const CRISTALES := {
	"drazgo_cristal_nucleo": [Color("2a55ff"), Color("2a55ff")],
	"drazgo_cristal_aristas": [Color("8fb0ff"), Color("8fb0ff")],
	"drazgo_sello_izq": [Color("2a55ff"), Color("2a55ff")],
	"drazgo_sello_der": [Color("2a55ff"), Color("2a55ff")],
}

## Piedra: [oscuro, claro] de cada material de Blender (las manchas van de uno a otro) y hasta dónde sube el musgo.
const PIEDRAS := {
	"drazgo_verde": [Color("68725a"), Color("7c866a"), 0.45],
	"drazgo_verde_osc": [Color("555d49"), Color("666f57"), 0.45],
	"drazgo_ocre": [Color("947e4c"), Color("a58e59"), 0.3],
	"drazgo_claro": [Color("c0a872"), Color("dcc48c"), 0.0],  # remates: dibujan la silueta de noche
	"drazgo_hueso": [Color("d2c18a"), Color("eadba8"), 0.0],  # la capa más alta del relieve
	"drazgo_junta": [Color("23261e"), Color("333829"), 0.0],
}
const HIERRO := Color("3e2c24")
## Las que se pisan van sin musgo: a ras de suelo lo cubría todo y parecía camuflaje.
const PISABLES: Array[StringName] = [&"peldano_4", &"peldano_2", &"losa_a", &"losa_b", &"losa_c", &"circulo_ritual"]


## Una pieza lista para colgar en el nivel: el modelo con su acabado y, si choca, un StaticBody3D «Choque».
static func crear(id: StringName) -> Node3D:
	var datos: Dictionary = PIEZAS[id]
	var pieza := Node3D.new()
	pieza.name = String(id)
	var modelo := (load(RUTA % id) as PackedScene).instantiate() as Node3D
	pieza.add_child(modelo)
	for n: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var nombre := mi.mesh.surface_get_material(0).resource_name
		mi.material_override = material(nombre, id in PISABLES)
	if datos.has("cajas") or datos.has("prisma"):
		pieza.add_child(_choque(id, datos))
	if datos.has("cajas_losa"):
		pieza.add_child(_choque(id, datos, "ChoqueLosa", "cajas_losa"))
	return pieza


static func _choque(id: StringName, datos: Dictionary, nombre := "Choque", clave := "cajas") -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var cajas: Array = datos.get(clave, [])
	for i in cajas.size():
		var col := CollisionShape3D.new()
		col.shape = Recursos.obtener(StringName("drazgo_%s_%s_%d" % [id, clave, i]), _caja.bind(cajas[i][1] as Vector3))
		col.position = cajas[i][0]
		cuerpo.add_child(col)
	if clave == "cajas" and datos.has("prisma"):
		var col := CollisionShape3D.new()
		col.shape = Recursos.obtener(StringName("drazgo_%s_prisma" % id),
				_prisma.bind(float(datos["prisma"][0]), float(datos["prisma"][1])))
		cuerpo.add_child(col)
	return cuerpo


static func _caja(tam: Vector3) -> BoxShape3D:
	var forma := BoxShape3D.new()
	forma.size = tam
	return forma


static func _prisma(radio: float, alto: float) -> ConvexPolygonShape3D:
	var puntos := PackedVector3Array()
	for i in 8:
		var d := Vector2.from_angle(TAU * (i + 0.5) / 8.0) * radio
		puntos.append(Vector3(d.x, 0.0, d.y))
		puntos.append(Vector3(d.x, alto, d.y))
	var forma := ConvexPolygonShape3D.new()
	forma.points = puntos
	return forma


## El acabado de uno de los materiales de Blender, compartido por todo lo que lo lleva.
static func material(nombre: String, pisable := false) -> ShaderMaterial:
	var clave := StringName(nombre + ("_suelo" if pisable else ""))
	return Recursos.obtener(clave, _material.bind(nombre, pisable))


## Todos se desvanecen si tapan al caballero (ver no_tapar.gdshaderinc).
static func _material(nombre: String, pisable: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if PIEDRAS.has(nombre):
		var p: Array = PIEDRAS[nombre]
		m.shader = load("res://arte/shaders/piedra_tallada.gdshader")
		m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
		m.set_shader_parameter(&"color_oscuro", p[0])
		m.set_shader_parameter(&"color_claro", p[1])
		m.set_shader_parameter(&"musgo_hasta", -1.0 if pisable else p[2])
		return m
	if CRISTALES.has(nombre):
		m.shader = load("res://arte/shaders/liso.gdshader")
		m.set_shader_parameter(&"color", (CRISTALES[nombre] as Array)[0])
		m.set_shader_parameter(&"rugosidad", 0.4)
		m.set_shader_parameter(&"emision", (CRISTALES[nombre] as Array)[1])
		return m
	if nombre != "drazgo_hierro":
		push_error("KitDrazgo: material sin acabado «%s»" % nombre)
	m.shader = load("res://arte/shaders/liso.gdshader")
	m.set_shader_parameter(&"color", HIERRO)
	m.set_shader_parameter(&"rugosidad", 0.6)
	return m
