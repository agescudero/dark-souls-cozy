extends "res://pruebas/piloto/piloto.gd"
## Muñecos de madera (tarea juguetes): en la demo, cada personaje con piel visible (realeza, corte, aldeanos) lleva
## madera en su piel y en las sombras de su cara, y los esqueletos llevan boj en los huesos, tal cual se ven en juego
## (material activo de cada superficie, después de que el juego tiña o duplique lo que necesite). Los demás
## materiales no llevan madera, y las telas (también la ropa teñida de cada aldeano) llevan la trama de tejido. Con --capturas (y con ventana) saca un retrato de cerca de cada uno, de tres cuartos
## y de frente, en arte/previews/juguetes/.

const RETRATADOS: Array[NodePath] = [
	^"Realeza/Rey", ^"Realeza/Reina", ^"Realeza/ReyOscuro", ^"Realeza/ReinaOscura", ^"Corte/Sacerdote",
	^"Corte/Curandero", ^"Corte/HechiceroOscuro", ^"Guardia/Capitan", ^"Aldeanos/AldeanoSombrero1",
	^"Aldeanos/AldeanaBufanda1", ^"Esqueleto", ^"Arquero", ^"Arena/SinEscudo1", ^"Arena/MagoIzq",
]
const SHADER := "res://arte/shaders/madera.gdshader"


func inicio() -> Vector3:
	return Vector3(9.5, 0, 14.2)  # en la sala del trono


func guion() -> void:
	Controles.forzado = true
	var nivel := get_parent()
	await _esperar(0.5)
	for ruta in RETRATADOS:
		var p := nivel.get_node_or_null(ruta) as Personaje
		_comprobar(p != null, "juguetes: está %s" % ruta)
		if p != null:
			_revisar(p)
	if _capturas != "":
		await _retratos(nivel)
		await _en_marcha(CamaraIso.Zoom.NORMAL, "marcha_normal")
		await _en_marcha(CamaraIso.Zoom.LEJOS, "marcha_lejos")
	_terminar()


## Fotogramas seguidos con la cámara del juego siguiendo al caballero mientras anda (su capa lleva la trama de tejido
## y la realeza pasea cerca): para ver si la veta o la trama parpadean al moverse (sustituye al GIF: sin Python).
func _en_marcha(zoom: CamaraIso.Zoom, nombre: String) -> void:
	_colocar(Vector3(8.6, 0, 11.0))
	jugador.camara.nivel = zoom
	await _esperar(0.8)
	_mover(Vector3(0, 0, -1))
	await _esperar(0.4)
	for k in 8:
		await get_tree().process_frame
		await get_tree().process_frame
		await _foto("%s_%d" % [nombre, k])
	_mover(Vector3.ZERO)


## Cada superficie: lleva madera si y solo si la tabla Maderas dice que su material la lleva.
func _revisar(p: Personaje) -> void:
	var glb := _glb(p.modelo)
	var con_madera := 0
	var mal: Array[String] = []
	for n: Node in p.modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat == null:
				continue
			var nombre := mi.mesh.surface_get_material(i).resource_name
			var quiere := not Maderas.madera(glb, nombre).is_empty()
			var sm := mat as ShaderMaterial
			var tiene := sm != null and sm.shader != null and sm.shader.resource_path == SHADER
			if tiene:
				con_madera += 1
			if quiere != tiene:
				mal.append("%s/%s" % [mi.name, nombre])
			# Las telas, también teñidas o duplicadas en juego (la ropa de cada aldeano), conservan la trama.
			var std := mat as StandardMaterial3D
			if std != null and Maderas.es_tela(nombre) and (std.detail_albedo == null
					or std.detail_albedo.resource_path != "res://arte/texturas/tejido.png"):
				mal.append("%s/%s sin tejido" % [mi.name, nombre])
	var esperadas := (Maderas.PERSONAJES.get(glb.get_file().get_basename(), {}) as Dictionary).size()
	_comprobar(mal.is_empty(), "juguetes: %s lleva madera justo donde dice la tabla" % p.name, ", ".join(mal))
	if esperadas > 0:
		_comprobar(con_madera > 0, "juguetes: %s enseña madera" % p.name, "%d superficies" % con_madera)


func _glb(modelo: Node) -> String:
	for n: Node in modelo.get_children():
		if n.scene_file_path.ends_with(".glb"):
			return n.scene_file_path
	return ""


## Retratos con una cámara ortográfica propia. Cada personaje se lleva a un «plató» despejado en medio de la sala del
## trono, mirando hacia donde mira la cámara del juego (de tres cuartos), y se congela para que pose. Tomas:
##   tres_cuartos: muy cerrada sobre la cabeza, desde arriba como el juego;
##   frente: más a nivel y de cara, para juzgar los rasgos;
##   normal / lejos: a la distancia de los zooms normal y lejos del juego (veta e impresión de lejos).
const PLATO := Vector3(8.6, 0, 7.0)
const TOMAS := [  # nombre, giro respecto a su frente (rad), altura de la cámara (grados), alto visible (m)
	["tres_cuartos", 0.6, 35.0, 1.1], ["frente", 0.15, 12.0, 0.75], ["normal", 0.6, 35.264, 8.5],
	["lejos", 0.6, 40.0, 11.0],
]


func _retratos(nivel: Node) -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.05
	cam.far = 60.0
	nivel.add_child(cam)
	var sitios := {}
	for ruta in RETRATADOS:
		var p := nivel.get_node_or_null(ruta) as Personaje
		if p != null:
			p.process_mode = Node.PROCESS_MODE_DISABLED
			sitios[p] = p.global_position
	jugador.visible = false  # fuera de cuadro (sacarlo del nivel lo haría caer y saldría «Has caído»)
	jugador.process_mode = Node.PROCESS_MODE_DISABLED
	var hacia_camara := jugador.camara.global_basis.z * Vector3(1, 0, 1)
	for ruta in RETRATADOS:
		var p := nivel.get_node_or_null(ruta) as Personaje
		if p == null:
			continue
		p.global_position = PLATO
		p.modelo.rotation.y = atan2(hacia_camara.x, hacia_camara.z) - 0.6  # su frente, girado: de tres cuartos
		var frente := p.frente_visual()
		var lado := frente.cross(Vector3.UP)
		var cabeza := PLATO + Vector3.UP * 0.62 * p.modelo.scale.y
		for toma: Array in TOMAS:
			var giro: float = toma[1]
			var alto := deg_to_rad(toma[2] as float)
			var dir := (frente * cos(giro) - lado * sin(giro)).normalized() * cos(alto) + Vector3.UP * sin(alto)
			cam.size = toma[3]
			var lejos := 3.0 if cam.size < 2.0 else 30.0
			cam.look_at_from_position(cabeza + dir * lejos, cabeza, Vector3.UP)
			cam.make_current()
			await get_tree().process_frame
			await get_tree().process_frame
			await _foto("%s_%s" % [p.name, toma[0]])
		p.global_position = sitios[p]
	jugador.visible = true
	jugador.process_mode = Node.PROCESS_MODE_INHERIT
	jugador.camara.make_current()
