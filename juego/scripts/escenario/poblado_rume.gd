class_name PobladoRume
extends Node3D
## Poblado Rume (tarea poblado-rume): anexo subterráneo de la zona de inicio. Pone todo menos los suelos, que son
## bloques de Nivel: paredes de raíces, casas, árbol-raíz, pasarela con rampa y topes invisibles.
##
## La planta está en CAJAS, ARBOL y la pasarela (coordenadas del mundo, con el nodo en el origen):
## cajas sencillas con las que choca el caballero. Las raíces que se ven no chocan: el caballero se engancharía en ellas.

const ALTO_PARED := 2.6  ## m. Más alto taparía la cripta desde la cámara; desde la pasarela se salta hasta 1,9 m.
const ALTO_PASARELA := 0.9

## Choques rectos: [nombre, mínimo, máximo]. Todos llegan a 2,6 m aunque lo que se ve sea más bajo: las raíces de los
## lados que dan a la cámara (0,5 m) llevan encima un tope invisible, y de los tejados no se salta fuera.
const CAJAS := [
	["tunel_norte", Vector3(-7.0, 0, 13.2), Vector3(-4.0, ALTO_PARED, 13.6)],
	["tunel_sur", Vector3(-7.0, 0, 15.2), Vector3(-4.0, ALTO_PARED, 15.6)],
	["pared_norte", Vector3(-17.0, 0, 12.6), Vector3(-7.0, ALTO_PARED, 13.0)],
	["pared_oeste", Vector3(-17.0, 0, 13.0), Vector3(-16.6, ALTO_PARED, 21.6)],
	["borde_sur", Vector3(-16.6, 0, 21.2), Vector3(-7.0, ALTO_PARED, 21.6)],
	["borde_este_1", Vector3(-7.4, 0, 13.0), Vector3(-7.0, ALTO_PARED, 13.6)],
	["borde_este_2", Vector3(-7.4, 0, 15.2), Vector3(-7.0, ALTO_PARED, 21.2)],
	["casa_1", Vector3(-10.6, 0, 13.0), Vector3(-8.8, ALTO_PARED, 14.8)],
	["casa_2", Vector3(-16.6, 0, 18.7), Vector3(-14.8, ALTO_PARED, 20.5)],
]
## Árbol-raíz del centro: cápsula (los personajes se enganchan en las aristas de un cilindro).
const ARBOL := Vector2(-12.3, 17.2)
const RADIO_ARBOL := 0.8
const ALTO_ARBOL := 2.4

## Pasarela: la rampa sube en línea recta y arriba unos tramos a la misma altura dibujan la curva de la esquina.
const ANCHO_PASARELA := 1.4
const PIE_RAMPA := Vector2(-11.5, 13.72)
const ALTO_RAMPA_EN := Vector2(-14.4, 13.72)  ## donde la rampa llega arriba
## El primer tramo sigue recto tras la rampa: si girase ya ahí, una esquina asomaría sobre ella y sería un escalón.
const CURVA: Array[Vector2] = [ALTO_RAMPA_EN, Vector2(-15.1, 13.72), Vector2(-15.8, 14.5), Vector2(-15.85, 15.8)]
const MIRADOR := Vector2(-15.75, 16.4)  ## centro de la plataforma final
const LADO_MIRADOR := 1.7

## Lo que se ve: [pieza (arte/poblado_rume/poblado_<pieza>_v1.glb), x, z, giro en grados]. Paredes, túnel y pasarela están
## modeladas en su sitio alrededor de ORIGEN (el mismo de poblado_rume_v1.py).
const ORIGEN := Vector2(-12.0, 17.0)
const PIEZAS := [
	["paredes", ORIGEN, 0.0], ["tunel", ORIGEN, 0.0], ["pasarela", ORIGEN, 0.0],
	["arbol_raiz", ARBOL, 45.0],  # la llama tallada, hacia la cámara
	["casa_1", Vector2(-9.7, 13.9), 0.0], ["casa_2", Vector2(-15.7, 19.6), 90.0],
	["setas_alta", Vector2(-16.0, 17.9), 0.0], ["setas_alta", Vector2(-7.9, 20.7), 200.0], ["setas_alta", Vector2(-8.0, 13.35), 60.0],
	["setas_corro", Vector2(-13.1, 18.6), 0.0], ["setas_corro", Vector2(-7.8, 16.4), 140.0],
	["setas_corro", Vector2(-12.6, 20.85), 80.0], ["setas_corro", Vector2(-7.1, 13.75), 20.0], ["setas_corro", Vector2(-14.4, 15.1), 210.0],
]
const CARPETA := "res://arte/poblado_rume/poblado_%s_v1.glb"
## Setas con luz propia (seis como mucho): posición de la luz.
const LUCES: Array[Vector3] = [Vector3(-15.3, 1.5, 18.0), Vector3(-8.6, 1.4, 20.2), Vector3(-7.9, 1.5, 14.0),
	Vector3(-13.2, 1.0, 19.0), Vector3(-11.2, 1.3, 18.2), Vector3(-14.2, 0.6, 15.3)]
const FIN_SUELO := -4.0  ## x donde el suelo de madera del túnel se deshace en el de la zona de inicio

@export var color_setas := Color("5fe0b8")
@export var energia_setas := 1.0
@export var alcance_setas := 3.5  ## m
@export var brillo_setas := 0.9  ## solo el material
@export var color_ventanas := Color("ffc27a")
@export var brillo_ventanas := 1.2  ## solo el material: las ventanas no alumbran
@export var brillo_savia := 0.36  ## venas de la madera viva, en lo alto del latido (solo el material)
@export var brillo_savia_suelo := 0.34
@export var copos := 24  ## motas de luz que flotan por la plaza


func _ready() -> void:
	for c: Array in CAJAS:
		var mn := c[1] as Vector3
		var mx := c[2] as Vector3
		_cuerpo(c[0] as String, Transform3D(Basis.IDENTITY, (mn + mx) * 0.5), mx - mn)
	_arbol()
	_pasarela()
	for p: Array in PIEZAS:
		_pieza(p[0] as String, p[1] as Vector2, p[2] as float)
	_suelo()
	for l in LUCES:
		_luz(l)
	_copos()


func _arbol() -> void:
	var cuerpo := _cuerpo("arbol_raiz", Transform3D(Basis.IDENTITY, Vector3(ARBOL.x, ALTO_ARBOL * 0.5, ARBOL.y)), Vector3.ZERO)
	var forma := CapsuleShape3D.new()
	forma.radius = RADIO_ARBOL
	forma.height = ALTO_ARBOL + RADIO_ARBOL * 2.0  # la parte redonda queda bajo el suelo y sobre la copa
	_forma(cuerpo, forma)


func _pasarela() -> void:
	# La rampa: una losa inclinada cuya cara de arriba va del suelo a lo alto. Se alarga medio metro por abajo, enterrada,
	# para que no haya canto al pisarla.
	var pie := Vector3(PIE_RAMPA.x, 0.0, PIE_RAMPA.y)
	var cima := Vector3(ALTO_RAMPA_EN.x, ALTO_PASARELA, ALTO_RAMPA_EN.y)
	var dir := (cima - pie).normalized()
	pie -= dir * 0.5
	var grueso := 0.9
	var marco := Basis.looking_at(dir, Vector3.UP)
	var centro := (pie + cima) * 0.5 - marco.y * grueso * 0.5
	var tam := Vector3(ANCHO_PASARELA, grueso, pie.distance_to(cima))
	_cuerpo("rampa", Transform3D(marco, centro), tam)
	for i in CURVA.size() - 1:
		var a := CURVA[i]
		var b := CURVA[i + 1]
		if i > 0:
			a -= (b - a).normalized() * 0.25  # se pisan unos a otros, a la misma altura: sin huecos en el giro
		_tramo("pasarela_%d" % (i + 1), (a + b) * 0.5, Vector2(ANCHO_PASARELA, a.distance_to(b)), b - a)
	_tramo("mirador", MIRADOR, Vector2.ONE * LADO_MIRADOR, Vector2(0, 1))


## Tramo macizo de pasarela, del suelo a su altura: «tam» es ancho y largo; «dir», hacia dónde va lo largo.
func _tramo(nombre: String, centro: Vector2, tam: Vector2, dir: Vector2) -> void:
	var marco := Basis(Vector3.UP, atan2(dir.x, dir.y))
	_cuerpo(nombre, Transform3D(marco, Vector3(centro.x, ALTO_PASARELA * 0.5, centro.y)),
			Vector3(tam.x, ALTO_PASARELA, tam.y))


## Cuerpo del escenario; con «tam» distinto de cero, con una caja de ese tamaño.
func _cuerpo(nombre: String, donde: Transform3D, tam: Vector3) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.transform = donde
	add_child(cuerpo)
	if tam != Vector3.ZERO:
		var caja := BoxShape3D.new()
		caja.size = tam
		_forma(cuerpo, caja)
	return cuerpo


func _forma(cuerpo: StaticBody3D, forma: Shape3D) -> void:
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)


# --- Lo que se ve ------------------------------------------------------------------------------------------

func _pieza(nombre: String, donde: Vector2, giro: float) -> void:
	var pieza := (load(CARPETA % nombre) as PackedScene).instantiate() as Node3D
	pieza.position = Vector3(donde.x, 0.0, donde.y)
	pieza.rotation_degrees.y = giro
	add_child(pieza)
	for n: Node in pieza.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var mat := mi.mesh.surface_get_material(0).resource_name
		mi.material_override = Recursos.obtener(StringName(mat), _material.bind(mat))


## Material del juego para uno de los de Blender («poblado_raiz», «poblado_seta»...): todos se vuelven transparentes si
## tapan al caballero.
func _material(nombre: String) -> ShaderMaterial:
	match nombre.trim_prefix("poblado_"):
		"raiz":
			return _viva(_de_raiz(0, Color("6a5239"), Color("3f2f21"), 0.6), brillo_savia)
		"raiz_osc":
			return _viva(_de_raiz(0, Color("4a3828"), Color("2a1f17"), 0.6), brillo_savia)
		"tabla":
			return _de_raiz(0, Color("806243"), Color("553f2a"), 0.15)
		"talla":
			return _de_raiz(0, Color("b8935e"), Color("94713f"), 0.0)
		"roca":
			return _de_raiz(2, Color("4a474c"), Color("2f2d32"), 0.5)
		"cobre":
			return _liso(Color("a8622f"), 0.45)
		"seta":
			return _liso(Color("e9d9b4"), 0.7)
		"seta_luz":
			return _liso(color_setas, 0.5, color_setas * brillo_setas)
		"ventana":
			return _liso(color_ventanas, 0.5, color_ventanas * brillo_ventanas)
	push_error("PobladoRume: material sin acabado «%s»" % nombre)
	return _liso(Color.MAGENTA, 1.0)


func _de_raiz(modo: int, claro: Color, oscuro: Color, musgo: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/raiz.gdshader")
	m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
	m.set_shader_parameter(&"modo", modo)
	m.set_shader_parameter(&"claro", claro)
	m.set_shader_parameter(&"oscuro", oscuro)
	m.set_shader_parameter(&"cuanto_musgo", musgo)
	return m


## Le corre savia que alumbra, con el latido saliendo del árbol. Las tablas y la talla, ya cortadas, no llevan.
func _viva(m: ShaderMaterial, brillo: float) -> ShaderMaterial:
	m.set_shader_parameter(&"savia", brillo)
	m.set_shader_parameter(&"color_savia", color_setas)
	m.set_shader_parameter(&"centro", ARBOL)
	return m


func _liso(color: Color, rugosidad: float, emision := Color.BLACK) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/liso.gdshader")
	m.set_shader_parameter(&"color", color)
	m.set_shader_parameter(&"rugosidad", rugosidad)
	m.set_shader_parameter(&"emision", emision)
	return m


## El suelo: el corte de un tocón gigante, con los anillos alrededor del árbol. Es una lámina sobre los bloques de Nivel.
func _suelo() -> void:
	var mat := _viva(_de_raiz(1, Color("6b533a"), Color("48372a"), 0.15), brillo_savia_suelo)
	mat.set_shader_parameter(&"fin_x", FIN_SUELO)
	for r: Rect2 in [Rect2(-17, 12.6, 10, 9), Rect2(-7, 13.2, 3, 2.4)]:
		var plano := PlaneMesh.new()
		plano.size = r.size
		var mi := MeshInstance3D.new()
		mi.mesh = plano
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(r.get_center().x, 0.006, r.get_center().y)
		add_child(mi)


func _luz(donde: Vector3) -> void:
	var l := OmniLight3D.new()
	l.light_color = color_setas
	l.light_energy = energia_setas
	l.omni_range = alcance_setas
	l.position = donde
	add_child(l)


## Motas de luz, pocas y lentas, por toda la plaza: se encienden, derivan y se apagan.
func _copos() -> void:
	var p := GPUParticles3D.new()
	p.name = "Copos"
	p.amount = copos
	p.lifetime = 12.0
	p.preprocess = 12.0  # ya flotando al llegar
	p.process_material = Recursos.obtener(&"poblado_copos_pm", _pm_copos)
	p.draw_pass_1 = Recursos.obtener(&"poblado_copo", AtmosferaTutorial.quad.bind(0.07, color_setas, 1.5, 0.75))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-6, -2, -6), Vector3(12, 5, 12))
	p.position = Vector3(ORIGEN.x, 1.3, ORIGEN.y)
	add_child(p)


static func _pm_copos() -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(4.2, 0.9, 3.8)
	m.direction = Vector3.DOWN
	m.spread = 60.0
	m.initial_velocity_min = 0.02
	m.initial_velocity_max = 0.07
	m.gravity = Vector3.ZERO
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.15
	m.turbulence_noise_speed_random = 0.2
	m.scale_min = 0.5
	var curva := CurveTexture.new()
	curva.curve = Curve.new()
	curva.curve.add_point(Vector2(0, 0))
	curva.curve.add_point(Vector2(0.25, 1))
	curva.curve.add_point(Vector2(0.75, 1))
	curva.curve.add_point(Vector2(1, 0))
	m.scale_curve = curva
	return m
