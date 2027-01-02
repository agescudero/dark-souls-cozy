extends "res://pruebas/prueba.gd"
## Modelos y personajes: acabado, Rumes, penumbra, pasos y estatua de la diosa.


# ══ de prueba_acabado_personajes ══
const Importar := preload("res://arte/importar_personaje.gd")
const Fundir := preload("res://arte/fundir_personaje.gd")
const SHADER := "res://arte/shaders/madera.gdshader"
const SIN_PIEL: Array[String] = ["caballero_v3_animado", "capitan_v2_animado", "hechicero_oscuro_v1_animado"]
const TEJIDO := "res://arte/texturas/tejido.png"
const HEBRAS := "res://arte/texturas/hebras.png"
const PORO := "res://arte/texturas/poro.png"


func prueba_tabla_de_maderas() -> void:
	var reina := Maderas.madera("res://arte/realeza/reina_v2_animado.glb", "piel_reina")
	iguales(reina.get("especie"), &"arce", "la piel de la reina es de arce")
	casi(reina.get("oscurecer", 0.0) as float, 1.0, "la piel no se oscurece")
	var sombra := Maderas.madera("rey_oscuro_v2_animado.glb", "rostro_sombra")
	iguales(sombra.get("especie"), &"gris_envejecida", "la sombra del rey oscuro es su misma madera")
	casi(sombra.get("oscurecer", 0.0) as float, 0.45, "la sombra de un corrompido se oscurece ×0,45")
	iguales(Maderas.madera("esqueleto_mago_v1_animado", "hueso").get("especie"), &"boj", "los huesos son de boj")
	comprobar(Maderas.madera("mago_enemigo_v1_animado", "rostro_sombra").is_empty(),
			"la cara negra del mago enemigo no es madera (la clave lleva el archivo)")
	comprobar(Maderas.madera("rey_v2_animado", "capa_rey").is_empty(), "la capa del rey no es madera")
	for archivo: String in Maderas.PERSONAJES:
		for mat: String in Maderas.PERSONAJES[archivo]:
			var especie: StringName = Maderas.PERSONAJES[archivo][mat][0]
			comprobar(Maderas.ESPECIES.has(especie), "%s/%s: la especie %s existe" % [archivo, mat, especie])
	comprobar(Maderas.es_tela("ropa") and not Maderas.es_tela("sacerdote_terciopelo") and not Maderas.es_tela("cuero"),
			"la ropa es tela; el terciopelo y el cuero no llevan trama")


func prueba_modelos_de_madera() -> void:
	var vistos := 0
	for ruta in _glbs("res://arte/"):
		if ruta.begins_with("res://arte/poblado/"):  # su material lo pone KitPoblado (poblado.gdshader)
			continue
		var base := ruta.get_file().get_basename()
		# Los personajes van fundidos en un material: la tabla se mira sobre sus materiales acabados, antes de fundir (que
		# cada vértice fundido lleva el suyo lo mira prueba_personajes_fundidos).
		var personaje := PresupuestoTriangulos.ASIGNACION.has(base)
		if personaje:
			var fundido := (load(ruta) as PackedScene).instantiate()
			var de_madera := _vertices_de_madera(fundido)
			fundido.free()
			comprobar((de_madera > 0) == (base not in SIN_PIEL) or base not in Maderas.PERSONAJES and base not in SIN_PIEL,
					"%s enseña la madera que toca" % ruta.get_file(), "%d vértices" % de_madera)
		var escena: Node = _acabado(ruta) if personaje else (load(ruta) as PackedScene).instantiate()
		var con_madera := 0
		var mal: Array[String] = []
		for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i)
				if mat == null:
					continue
				var madera := Maderas.madera(ruta, mat.resource_name)
				var sm := mat as ShaderMaterial
				var es_madera := sm != null and sm.shader != null and sm.shader.resource_path == SHADER
				if es_madera:
					con_madera += 1
				if madera.is_empty():
					if es_madera:
						mal.append("%s no debería ser madera" % mat.resource_name)
					else:
						_revisar_tela(mat as StandardMaterial3D, mal)
				elif not es_madera:
					mal.append("%s debería ser madera" % mat.resource_name)
				elif sm.get_shader_parameter(&"color_claro") != madera["claro"] \
						or not is_equal_approx(sm.get_shader_parameter(&"oscurecer") as float, madera["oscurecer"] as float):
					mal.append("%s no lleva su especie (%s)" % [mat.resource_name, madera["especie"]])
		escena.free()
		comprobar(mal.is_empty(), "%s: madera y tejido donde dice la tabla" % ruta.get_file(), "; ".join(mal))
		if Maderas.PERSONAJES.has(base):
			vistos += 1
			comprobar(con_madera > 0, "%s enseña madera" % ruta.get_file())
		if base in SIN_PIEL:
			iguales(con_madera, 0, "%s no lleva madera (no enseña piel)" % ruta.get_file())
	iguales(vistos, Maderas.PERSONAJES.size(), "todos los .glb de la tabla están en el juego")


func _vertices_de_madera(escena: Node) -> int:
	var total := 0
	for mi: MeshInstance3D in escena.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var bits: Variant = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_CUSTOM3]
			if bits == null:
				continue
			for k in range(3, (bits as PackedFloat32Array).size(), 4):
				if int((bits as PackedFloat32Array)[k]) % 4 == 1:
					total += 1
	return total


## Las telas llevan la trama de tejido de capa de detalle; el pelo, las hebras; lo demás que no brilla, el poro.
func _revisar_tela(cual: Material, mal: Array[String]) -> void:
	var mat := cual as StandardMaterial3D
	if mat == null or mat.emission_enabled or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return
	var detalle := mat.detail_albedo.resource_path if mat.detail_albedo else ""
	var quiere := HEBRAS if Maderas.es_pelo(mat.resource_name) else (TEJIDO if Maderas.es_tela(mat.resource_name) else PORO)
	if detalle != quiere:
		mal.append("%s lleva de detalle %s" % [mat.resource_name, detalle.get_file()])


## tejido.png se repite sin costuras: el salto del último píxel al primero (de columna y de fila) se parece a los
## saltos entre píxeles vecinos de dentro.
func prueba_tejido_sin_costuras() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(TEJIDO))
	comprobar(img != null, "tejido.png existe")
	if img == null:
		return
	var n := img.get_width()
	var borde := 0.0
	var dentro := 0.0
	for k in n:
		borde += absf(img.get_pixel(n - 1, k).r - img.get_pixel(0, k).r)
		borde += absf(img.get_pixel(k, n - 1).r - img.get_pixel(k, 0).r)
		dentro += absf(img.get_pixel(n / 2 - 1, k).r - img.get_pixel(n / 2, k).r)
		dentro += absf(img.get_pixel(k, n / 2 - 1).r - img.get_pixel(k, n / 2).r)
	comprobar(borde <= dentro * 1.5 + 1.0, "tejido.png se repite sin costuras",
			"salto en el borde %.1f, dentro %.1f" % [borde, dentro])


func _glbs(carpeta: String) -> Array[String]:
	var r: Array[String] = []
	for f in DirAccess.get_files_at(carpeta):
		if f.ends_with(".glb"):
			r.append(carpeta + f)
	for d in DirAccess.get_directories_at(carpeta):
		r.append_array(_glbs(carpeta + d + "/"))
	return r


## hebras.png (el pelo, tarea mejora-modelos-realeza) también se repite sin costuras.
func prueba_hebras_sin_costuras() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(HEBRAS))
	comprobar(img != null, "hebras.png existe")
	if img == null:
		return
	var n := img.get_width()
	var borde := 0.0
	var dentro := 0.0
	for k in n:
		borde += absf(img.get_pixel(n - 1, k).r - img.get_pixel(0, k).r)
		borde += absf(img.get_pixel(k, n - 1).r - img.get_pixel(k, 0).r)
		dentro += absf(img.get_pixel(n / 2 - 1, k).r - img.get_pixel(n / 2, k).r)
		dentro += absf(img.get_pixel(k, n / 2 - 1).r - img.get_pixel(k, n / 2).r)
	comprobar(borde <= dentro * 1.5 + 1.0, "hebras.png se repite sin costuras",
			"salto en el borde %.1f, dentro %.1f" % [borde, dentro])
	comprobar(Maderas.es_pelo("pelo_rey") and Maderas.es_pelo("pelo_reina") and not Maderas.es_pelo("manto"),
			"el pelo de rey y reina lleva hebras; la tela, no")


# ══ de prueba_rumes ══
const MODELO := "res://arte/rume/rume_%s_v1_animado.glb"
const FPS := 24.0
const CLIPS := {
	"anciano": {"reposo": 48, "caminar": 24, "correr": 16, "saludar": 40, "hablar": 72, "magia": 60},
	"mujer": {"reposo": 48},
	"artesano": {"reposo": 48},
}
const BUCLES: Array[String] = ["reposo", "caminar", "correr", "hablar"]
const ALTURAS := {"anciano": 1.35, "mujer": 1.32, "artesano": 1.22}
const NODOS: Array[String] = ["Rume", "torso", "cabeza", "hombro_R", "hombro_L", "mano_R", "mano_L", "pierna_R", "pierna_L",
	"baston"]

var _modelo: Node3D
var _animador: AnimationPlayer


func prueba_clips() -> void:
	for variante: String in CLIPS:
		_cargar(variante)
		var clips: Dictionary = CLIPS[variante]
		iguales(_animador.get_animation_list().size(), clips.size(), "%s trae solo sus clips" % variante)
		for clip: String in clips:
			if not _animador.has_animation(clip):
				comprobar(false, "%s: está el clip %s" % [variante, clip])
				continue
			var dura := _animador.get_animation(clip).length * FPS
			# los bucles llevan una clave más, igual que la primera, para cerrar el ciclo
			var quiere: float = clips[clip] if clip in BUCLES else clips[clip] - 1
			comprobar(absf(dura - quiere) < 0.1, "%s: %s dura %d fotogramas" % [variante, clip, clips[clip]], "dura %.2f" % dura)
		_modelo.free()


func prueba_enlaces() -> void:
	_cargar("anciano")
	for clip: String in ["saludar", "hablar", "magia"]:
		if not _animador.has_animation(clip):
			comprobar(false, "está el clip %s" % clip)
			continue
		var fin := _animador.get_animation(clip).length
		for nodo in NODOS:
			var reposo := _pose("reposo", 0.0, nodo)
			comprobar(_lejos(_pose(clip, 0.0, nodo), reposo) < 0.01, "%s empieza en el reposo (%s)" % [clip, nodo],
					"a %.3f" % _lejos(_pose(clip, 0.0, nodo), reposo))
			comprobar(_lejos(_pose(clip, fin, nodo), reposo) < 0.01, "%s acaba en el reposo (%s)" % [clip, nodo],
					"a %.3f" % _lejos(_pose(clip, fin, nodo), reposo))
	_modelo.free()


# ══ clips y atrezo del esqueleto (tarea clips-esqueleto-descenso) ══
const ESQUELETO := "res://arte/esqueleto/esqueleto_v1_animado.glb"
const ATREZO := "res://arte/esqueleto/atrezo_esqueleto_v1.glb"
## Fotogramas de cada clip del descenso (docs/esqueleto.md); los bucles llevan una clave más.
const CLIPS_DESCENSO := {"jugar_tabas": 48, "jugar_tabas_lanzar": 30, "jugar_tabas_protestar": 30, "tocar_cuerno": 20,
	"empujar": 24, "golpear_escudo": 12, "golpear_suelo": 13}
const BUCLES_DESCENSO: Array[String] = ["jugar_tabas", "golpear_escudo"]


func prueba_clips_del_descenso() -> void:
	_clips_del_descenso(ESQUELETO)
	_clips_del_descenso("res://arte/esqueleto_sin_escudo/esqueleto_sin_escudo_v1_animado.glb")  # tabas y vigía


func _clips_del_descenso(ruta: String) -> void:
	_modelo = (load(ruta) as PackedScene).instantiate() as Node3D
	_animador = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for clip: String in ["reposo", "guardia", "rodar", "caer_bocabajo"]:
		comprobar(_animador.has_animation(clip), "el esqueleto conserva el clip %s" % clip)
	for clip: String in CLIPS_DESCENSO:
		if not _animador.has_animation(clip):
			comprobar(false, "el esqueleto trae el clip %s" % clip)
			continue
		var dura := _animador.get_animation(clip).length * FPS
		var quiere: float = CLIPS_DESCENSO[clip] if clip in BUCLES_DESCENSO else CLIPS_DESCENSO[clip] - 1
		comprobar(absf(dura - quiere) < 0.1, "%s dura %d fotogramas" % [clip, quiere], "dura %.2f" % dura)
	# Sentado de verdad: la raíz baja (el exportador tiraba las poses que no cambian en todo el clip).
	var sentado := _animador.get_animation("jugar_tabas")
	var pista := sentado.find_track(NodePath("Esqueleto"), Animation.TYPE_POSITION_3D) if sentado else -1
	var baja: float = (sentado.track_get_key_value(pista, 0) as Vector3).y if pista >= 0 else 0.0
	comprobar(baja < -0.1, "jugar_tabas sienta al esqueleto", "raíz a %.3f" % baja)
	if _animador.has_animation("golpear_escudo"):
		var fin := _animador.get_animation("golpear_escudo").length
		for nodo: String in ["torso", "cabeza", "hombro_R", "hombro_L", "mano_R", "mano_L"]:
			var salto := _lejos(_pose("golpear_escudo", 0.0, nodo), _pose("golpear_escudo", fin, nodo))
			comprobar(salto < 0.01, "golpear_escudo encadena sin salto (%s)" % nodo, "a %.3f" % salto)
	_modelo.free()


func prueba_atrezo_del_esqueleto() -> void:
	var atrezo := (load(ATREZO) as PackedScene).instantiate() as Node3D
	for nombre: String in ["espada_clavada", "escudo_apoyado", "cuerno"]:
		var nodo := atrezo.find_child(nombre, true, false) as Node3D
		comprobar(nodo != null and not nodo.find_children("*", "MeshInstance3D", true, false).is_empty(),
				"el atrezo trae «%s» con sus mallas" % nombre)
	atrezo.free()


## Solo las mallas rígidas (las de tela y pelo van en el marco de su esqueleto); la coronilla lo es en los tres.
func prueba_alturas() -> void:
	for variante: String in ALTURAS:
		_modelo = _sin_unir(MODELO % variante)  # la altura es la del arte: con las piezas aún sueltas
		var alto := 0.0
		for n: Node in _modelo.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.skin != null or String(mi.name).begins_with("cayado") or String(mi.name).begins_with("oreja") \
					or String(mi.name).begins_with("diadema"):
				continue
			alto = maxf(alto, (_global(mi) * mi.get_aabb()).end.y)
		comprobar(absf(alto - float(ALTURAS[variante])) < 0.06, "%s mide %.2f m" % [variante, ALTURAS[variante]], "%.3f m" % alto)
		_modelo.free()


func _cargar(variante: String) -> void:
	_modelo = (load(MODELO % variante) as PackedScene).instantiate() as Node3D
	_animador = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer


## Transformada local de un nodo en el segundo t de un clip; lo que el clip no anima vale lo que traiga el modelo.
func _pose(clip: String, t: float, nodo: String) -> Transform3D:
	var anim := _animador.get_animation(clip)
	var n := _modelo.find_child(nodo, true, false) as Node3D
	if n == null:
		return Transform3D(Basis(), Vector3.INF)
	var ruta := NodePath(_modelo.get_path_to(n))
	var pos := n.transform.origin
	var giro := n.transform.basis.get_rotation_quaternion()
	for i in anim.get_track_count():
		if anim.track_get_path(i) != ruta:
			continue
		match anim.track_get_type(i):
			Animation.TYPE_POSITION_3D:
				pos = anim.position_track_interpolate(i, t)
			Animation.TYPE_ROTATION_3D:
				giro = anim.rotation_track_interpolate(i, t)
	return Transform3D(Basis(giro), pos)


func _global(n: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	while n and n != _modelo:
		total = n.transform * total
		n = n.get_parent() as Node3D
	return total


func _lejos(a: Transform3D, b: Transform3D) -> float:
	return maxf(a.origin.distance_to(b.origin), maxf((a.basis.x - b.basis.x).length(), (a.basis.y - b.basis.y).length()))


# ══ de prueba_penumbra_rume ══
func prueba_por_zonas() -> void:
	for z: StringName in Nivel.ZONAS:
		var r := Nivel.ZONAS[z] as Rect2
		var esperada := 1.0 if z == &"poblado_rume" else 0.0
		var mal := ""
		for i in 21:
			for k in 21:
				var p := r.position + r.size * Vector2(i, k) / 20.001
				if PenumbraRume.cantidad(Vector3(p.x, 0.5, p.y)) != esperada:
					mal = str(p)
		comprobar(mal == "", "en «%s» vale %.0f" % [z, esperada], mal)


func prueba_tunel_sin_saltos() -> void:
	var antes := PenumbraRume.cantidad(Vector3(-4.0, 0, 14.4))
	iguales(antes, 0.0, "en la entrada del túnel, 0")
	var baja := false
	var salto := 0.0
	for i in 301:
		var c := PenumbraRume.cantidad(Vector3(-4.0 - i * 0.01, 0, 14.4))
		baja = baja or c < antes
		salto = maxf(salto, c - antes)
		antes = c
	iguales(antes, 1.0, "al salir a la plaza, 1")
	comprobar(not baja, "crece siempre hacia dentro")
	comprobar(salto < 0.01, "sin saltos: menos de 0,01 por centímetro", "%.4f" % salto)


# ══ de prueba_pasos ══
const FRENTE := Animador.APOYOS_FRENTE
const LADO := Animador.APOYOS_LADO


func prueba_cruce_simple() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.52, FRENTE) == [0.5], "de 0,45 a 0,52 se cruza el apoyo 0,5")
	comprobar(Animador.apoyos_cruzados(0.1, 0.2, FRENTE).is_empty(), "de 0,1 a 0,2 no hay apoyo de frente")
	comprobar(Animador.apoyos_cruzados(0.1, 0.2, LADO) == [1.0 / 6.0], "de lado, de 0,1 a 0,2 se planta el pie (1/6)")


func prueba_vuelta() -> void:
	comprobar(Animador.apoyos_cruzados(0.97, 0.02, FRENTE) == [0.0], "de 0,97 a 0,02 se cruza el apoyo 0 (vuelta)")
	comprobar(Animador.apoyos_cruzados(0.97, 0.0, FRENTE) == [0.0], "llegar justo a 0 cuenta")
	comprobar(Animador.apoyos_cruzados(0.0, 0.03, FRENTE).is_empty(), "salir de 0 no vuelve a contar")


func prueba_dos_apoyos() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.7, LADO) == [0.5, 2.0 / 3.0], "dos apoyos en un paso: los dos, una vez")


func prueba_sin_avance() -> void:
	comprobar(Animador.apoyos_cruzados(0.3, 0.3, FRENTE).is_empty(), "fase quieta: nada")
	comprobar(Animador.apoyos_cruzados(0.6, 0.4, FRENTE).is_empty(), "hacia atrás (salto de más de medio ciclo): nada")


func prueba_desfase() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.52, FRENTE, 0.05).is_empty(), "con desfase 0,05, en 0,52 aún no")
	comprobar(Animador.apoyos_cruzados(0.52, 0.56, FRENTE, 0.05) == [0.5], "con desfase 0,05, en 0,55")


func prueba_suelos_demo() -> void:
	comprobar(Nivel.suelo_en(Vector3(0, 0, -22)) == &"tierra", "aldea: tierra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 0)) == &"piedra", "ruinas: piedra")
	comprobar(Nivel.suelo_en(Vector3(8.6, 0, 5)) == &"piedra", "sala del trono: piedra")
	comprobar(Nivel.suelo_en(Vector3(-12, 0, 16)) == &"madera", "poblado Rume: madera")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 13)) == &"piedra", "inicio: piedra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, -38)) == &"piedra", "arena: piedra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 8)) == &"piedra", "pasillo: piedra")


# ══ de prueba_estatua_diosa ══
const ESCENA := "res://escenas/estatua_diosa.tscn"


func _poner() -> EstatuaDiosa:
	var e := (load(ESCENA) as PackedScene).instantiate() as EstatuaDiosa
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():  # la batería corre antes del primer fotograma
		e.request_ready()
		e._ready()
	return e


func _cuantos(e: EstatuaDiosa, tipo: String) -> int:
	return e.find_children("*", tipo, true, false).size()


func prueba_modelo() -> void:
	var e := _poner()
	for v in EstatuaDiosa.VACIOS:
		comprobar(e.find_child(String(v), true, false) is Node3D, "el modelo trae el vacío «%s»" % v)
	var alta := e.find_child("llama_alta", true, false) as Node3D
	var baja := e.find_child("llama_baja", true, false) as Node3D
	comprobar(alta.position.y > 3.0 and baja.position.y < 2.3, "una antorcha en alto y otra baja",
			"%.2f y %.2f m" % [alta.position.y, baja.position.y])
	var tris := 0
	for n: Node in e.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		comprobar(mi.material_override is ShaderMaterial, "%s es de piedra tallada" % mi.name)
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(i)
			tris += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			comprobar(a[Mesh.ARRAY_COLOR] != null, "%s trae la oclusión en el color de sus vértices" % mi.name)
	comprobar(tris > 1000 and tris < 8000, "menos de 8.000 triángulos", str(tris))
	iguales(e.collision_layer, Capas.ESCENARIO, "choca como el escenario")
	comprobar(not e.has_method(&"recibir_golpe"), "no es golpeable")
	e.free()


func prueba_estados() -> void:
	var e := _poner()
	comprobar(not e.encendida, "nace apagada")
	iguales(_cuantos(e, "Light3D") + _cuantos(e, "CPUParticles3D"), 0, "apagada: ni luces ni chispas")
	for i in 5:
		e.encendida = true
		e.encendida = true
		iguales(_cuantos(e, "OmniLight3D"), 2, "encendida (vez %d): dos luces" % (i + 1))
		iguales(_cuantos(e, "CPUParticles3D"), 2, "encendida (vez %d): dos llamas" % (i + 1))
		for v in EstatuaDiosa.VACIOS:
			iguales(e.find_child(String(v), true, false).get_child_count(), 1, "una llama en «%s»" % v)
		for n: Node in e.find_children("*", "OmniLight3D", true, false):
			var l := n as OmniLight3D
			comprobar(l.light_color == Color.WHITE and not l.shadow_enabled, "luz blanca y sin sombras")
		for n: Node in e.find_children("*", "", true, false):
			if n.is_in_group(&"llamas_esperanza"):
				comprobar(false, "sus llamas no son llamitas que se recogen", String(n.name))
		e.encendida = false
		iguales(_cuantos(e, "Light3D") + _cuantos(e, "CPUParticles3D"), 0, "apagada (vez %d): no queda nada" % (i + 1))
	e.free()


# --- Las variantes de Elanda (tarea estatua-elanda-variantes) ----------------------------------------

const MUSGO := "res://escenas/estatua_elanda_musgo.tscn"
const ROTA := "res://escenas/estatua_elanda_rota.tscn"
const ROSTRO := Vector3(0.0, 2.60, -0.03)  ## centro de la cabeza en la estatua entera (ejes de Godot)


func _colocar(escena: String) -> Node3D:
	var e := (load(escena) as PackedScene).instantiate() as Node3D
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():
		e.request_ready()
		e._ready()
	return e


func _mallas(e: Node) -> Array[Node]:
	return e.find_children("*", "MeshInstance3D", true, false)


func _triangulos(e: Node) -> int:
	var tris := 0
	for n in _mallas(e):
		var malla := (n as MeshInstance3D).mesh
		for i in malla.get_surface_count():
			tris += (malla.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return tris


func _caja_de(e: Node3D, nombres: Array) -> AABB:
	var caja := AABB()
	for n in _mallas(e):
		if nombres.is_empty() or nombres.has(String(n.name)):
			var mi := n as MeshInstance3D
			var a := e.global_transform.affine_inverse() * mi.global_transform * mi.mesh.get_aabb()
			caja = a if caja.size == Vector3.ZERO else caja.merge(a)
	return caja


## El mayor valor de la máscara de musgo (verde) entre los vértices de una malla que cumplen «donde».
func _musgo_max(mi: MeshInstance3D, donde: Callable) -> float:
	var maximo := 0.0
	for i in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(i)
		var vertices := a[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var colores := a[Mesh.ARRAY_COLOR] as PackedColorArray
		for v in vertices.size():
			if donde.call(vertices[v]):
				maximo = maxf(maximo, colores[v].g)
	return maximo


func _param(mi: Node, nombre: StringName) -> Variant:
	return ((mi as MeshInstance3D).material_override as ShaderMaterial).get_shader_parameter(nombre)


func prueba_musgo() -> void:
	var e := _colocar(MUSGO)
	var original := _poner()
	comprobar(_triangulos(e) <= 22000, "musgo: 22.000 triángulos como mucho", str(_triangulos(e)))
	var a := _caja_de(e, ["pedestal", "figura"])
	var b := _caja_de(original, ["pedestal", "figura"])
	comprobar(a.position.distance_to(b.position) < 0.06 and a.end.distance_to(b.end) < 0.06,
			"musgo: la piedra mide lo que la original", "%s frente a %s" % [a, b])
	for nombre: StringName in EstatuaDiosa.PLANTAS:
		var planta := e.find_child(String(nombre), true, false) as MeshInstance3D
		comprobar(planta != null and (planta.material_override as ShaderMaterial).shader == EstatuaDiosa.LISO,
				"musgo: trae «%s», de color liso y sin piedra" % nombre)
		if planta == null:
			continue
		var caja := _caja_de(e, [String(nombre)])
		comprobar(maxf(-caja.position.x, caja.end.x) < 1.45 and maxf(-caja.position.z, caja.end.z) < 1.15,
				"musgo: «%s» no se desparrama" % nombre, str(caja))
		for i in planta.mesh.get_surface_count():
			var cerca := 9.0
			for v: Vector3 in planta.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
				cerca = minf(cerca, v.distance_to(ROSTRO))
			comprobar(cerca > 0.22, "musgo: «%s» no tapa el rostro" % nombre, "%.2f m" % cerca)
	# Invadida: las plantas trepan hasta arriba, no se quedan en el pedestal.
	comprobar(_caja_de(e, ["hiedra", "hiedra_clara"]).end.y > 2.8, "musgo: la hiedra llega a lo alto del ala")
	comprobar(float(_param(e.find_child("figura", true, false), &"musgo_pintado")) > 1.0, "musgo: cubre de más")
	var rostro := func(v: Vector3) -> bool: return v.distance_to(ROSTRO) < 0.22
	casi(_musgo_max(e.find_child("figura", true, false), rostro), 0.0, "musgo: nada de musgo en el rostro", 0.01)
	casi(_musgo_max(e.find_child("sombra", true, false), func(_v: Vector3) -> bool: return true), 0.0,
			"musgo: nada en las sombras de la cara", 0.01)
	comprobar(_musgo_max(e.find_child("figura", true, false), func(v: Vector3) -> bool: return v.y > 2.15 and v.y < 2.4) > 0.8,
			"musgo: en los hombros")
	for v in EstatuaDiosa.VACIOS:
		comprobar(e.find_child(String(v), true, false) is Node3D, "musgo: conserva «%s»" % v)
	comprobar(not (e as EstatuaDiosa).encendida, "musgo: antorchas apagadas")
	var piedra := e.find_child("figura", true, false)
	var vieja := original.find_child("figura", true, false)
	iguales(_param(vieja, &"musgo_pintado"), 0.0, "la original no pinta musgo")
	iguales(_param(vieja, &"grietas_extra"), 0.0, "la original no gana grietas")
	iguales(_param(vieja, &"color_claro"), EstatuaDiosa.COLOR_CLARO, "la original conserva su tono")
	comprobar((_param(piedra, &"color_claro") as Color).v < EstatuaDiosa.COLOR_CLARO.v, "musgo: piedra más oscura")
	e.free()
	original.free()


func prueba_rota() -> void:
	var e := _colocar(ROTA) as EstatuaRota
	comprobar(_triangulos(e) <= 10000, "rota: 10.000 triángulos como mucho", str(_triangulos(e)))
	var pie := _caja_de(e, ["pedestal", "figura"])
	comprobar(pie.end.y > 3.0 and pie.end.y < 3.2, "rota: la antorcha alta sigue alzada", "%.2f m" % pie.end.y)
	var alta := e.find_child("llama_alta", true, false) as Node3D
	comprobar(alta != null and alta.get_parent().name != &"trozo_brazo" and alta.global_position.y > 3.0,
			"rota: la llama alta sigue en su sitio")
	var baja := e.find_child("llama_baja", true, false)
	comprobar(baja != null and baja.get_parent().name == &"trozo_brazo", "rota: la llama baja va en el brazo caído")
	for nombre in EstatuaRota.TROZOS:
		var malla := e.find_child(String(nombre), true, false) as MeshInstance3D
		comprobar(malla != null, "rota: trae «%s»" % nombre)
		if malla == null:
			continue
		var caja := _caja_de(e, [String(nombre)])
		comprobar(caja.position.y > -0.05 and caja.position.y < 0.005, "%s apoya en el suelo" % nombre,
				"%.3f m" % caja.position.y)
		comprobar(Vector2(malla.position.x, malla.position.z).length() < 2.2, "%s, cerca del pedestal" % nombre)
		comprobar(float(_param(malla, &"musgo_hasta")) < 0.0, "%s: sin musgo por altura, que taparía la cara" % nombre)
		var suelto := e.trozo(nombre)
		comprobar(suelto.get_child(0) is MeshInstance3D and (suelto.get_child(0) as Node3D).position == Vector3.ZERO,
				"%s suelto se coloca desde su apoyo" % nombre)
		comprobar((suelto.get_child(0) as MeshInstance3D).material_override == malla.material_override,
				"%s suelto lleva su material" % nombre)
		iguales(_cuantos_de(suelto, "CollisionShape3D"), 1 if EstatuaRota.SOLIDOS.has(nombre) else 0,
				"%s suelto: choque solo si abulta" % nombre)
		if nombre == &"trozo_brazo":
			comprobar(suelto.find_child("llama_baja", true, false) != null, "el brazo suelto conserva su llama")
		suelto.free()
	casi(_musgo_max(e.find_child("trozo_cabeza_sombra", true, false), func(_v: Vector3) -> bool: return true), 0.0,
			"rota: sin musgo en la cara caída", 0.01)
	iguales(_cuantos_de(e, "CollisionShape3D"), 3, "rota: chocan el tronco, la cabeza y el torso")
	iguales(e.collision_layer, Capas.ESCENARIO, "rota: choca como el escenario")
	comprobar(not e.has_method(&"recibir_golpe"), "rota: no es golpeable")
	e.free()


func prueba_rota_sin_trozos() -> void:
	var e := (load(ROTA) as PackedScene).instantiate() as EstatuaRota
	e.con_trozos = false
	(Engine.get_main_loop() as SceneTree).root.add_child(e)
	if not e.is_node_ready():
		e.request_ready()
		e._ready()
	for nombre in EstatuaRota.TROZOS:
		comprobar(e.find_child(String(nombre), true, false) == null, "sin trozos: no está «%s»" % nombre)
	iguales(_cuantos_de(e, "CollisionShape3D"), 1, "sin trozos: solo choca el tronco")
	var suelto := e.trozo(&"trozo_cabeza")
	comprobar(suelto != null, "sin trozos puestos, se pueden pedir igual")
	suelto.free()
	e.free()


func _cuantos_de(n: Node, tipo: String) -> int:
	return n.find_children("*", tipo, true, false).size()


# ══ Kit de poblado (tarea kit-poblado) ══
func prueba_piezas_del_poblado() -> void:
	var mal: Array[String] = []
	for pieza: StringName in ComposicionesPoblado.PIEZAS:
		var escena := (load("res://arte/poblado/poblado_%s_v1.glb" % pieza) as PackedScene).instantiate()
		var mallas := escena.find_children("*", "MeshInstance3D", true, false)
		if mallas.size() != 1 or (mallas[0] as MeshInstance3D).mesh.get_surface_count() != 1:
			mal.append("%s: no es una malla con un material" % pieza)
			escena.free()
			continue
		var malla := (mallas[0] as MeshInstance3D).mesh
		var datos := malla.surface_get_arrays(0)
		var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
		var colores: PackedColorArray = datos[Mesh.ARRAY_COLOR]
		var triangulos := indices.size() / 3
		var tope := 150 if pieza in ComposicionesPoblado.PEQUENAS else (1500 if pieza in [&"carro", &"puesto_a", &"puesto_b", &"telar"] else 500)
		if triangulos > tope:
			mal.append("%s: %d triángulos (tope %d)" % [pieza, triangulos, tope])
		if colores.is_empty():
			mal.append("%s: sin color en el vértice" % pieza)
		for c: Color in colores:
			var v := c.linear_to_srgb()
			if maxf(v.r, maxf(v.g, v.b)) > 0.9:
				mal.append("%s: un color pasa de 0,90" % pieza)
				break
		escena.free()
	comprobar(mal.is_empty(), "poblado: cada pieza cabe en su tope, con un material, color por vértice y sin blanco", "; ".join(mal))


# ══ de las tareas aligerar-vecinos y fundir-personajes: piezas fundidas sin que cambie nada de sitio ══
const HOLGURA := 0.001  ## m: lo que puede moverse un vértice respecto al modelo sin unir
## Esqueletos y arquero: un hueso aplica la escala en sus ejes y un nodo con las tres pistas, en los de su padre; en
## «tocar_cuerno» y «empujar» se separan hasta 3,7 mm (aprobado por Álvaro).
const HOLGURA_FUNDIDOS := 0.005


## La referencia es el .glb tal cual, sin pasar por la importación.
func _sin_unir(ruta: String) -> Node3D:
	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	doc.append_from_file(ruta, estado)
	return doc.generate_scene(estado, 30.0, false, false) as Node3D  # sin quitar pistas: la importación las conserva


## De «n» a los ejes de «raiz», sin depender de que el árbol se haya actualizado.
func _en_raiz(n: Node, raiz: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != raiz:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _clave(parte: String, p: Vector3) -> String:
	return "%s %d %d %d" % [parte, roundi(p.x * 2000.0), roundi(p.y * 2000.0), roundi(p.z * 2000.0)]


func _mismas_poses(tipo: String, antes: Node3D, ahora: Node3D, esq: Skeleton3D, cajas: Dictionary) -> void:
	var a := antes.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var b := ahora.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var partes := {}
	for parte: String in cajas:
		partes[parte] = antes.find_child(parte, true, false)
	var peor := 0.0
	var donde := ""
	var reposo := {}
	for parte: String in cajas:
		reposo[parte] = (partes[parte] as Node3D).position
	for clip: StringName in b.get_animation_list():
		var anim := b.get_animation(clip)
		a.play(clip)
		b.play(clip)
		for f in 5:
			var t := anim.length * f / 4.0
			a.seek(t, true)
			b.seek(t, true)
			# Sin importar faltan las pistas de lo que no cambia: el reproductor pone a cero el nodo y el hueso se queda
			# en reposo (en el juego, importado, las pistas están).
			var suya := a.get_animation(clip)
			for parte: String in cajas:
				if suya.find_track(antes.get_path_to(partes[parte]), Animation.TYPE_POSITION_3D) < 0:
					(partes[parte] as Node3D).position = reposo[parte]
			for parte: String in cajas:
				var de_antes := _en_raiz(partes[parte], antes)
				var de_ahora := _en_raiz(esq, ahora) * esq.get_bone_global_pose(esq.find_bone(parte))
				var caja: AABB = cajas[parte]
				for k in 8:
					var d := (de_antes * caja.get_endpoint(k)).distance_to(de_ahora * caja.get_endpoint(k))
					if d > peor:
						peor = d
						donde = "%s en %s %.2f s" % [parte, clip, t]
	var holgura := HOLGURA_FUNDIDOS if tipo.begins_with("esqueleto") or tipo.begins_with("arquero") else HOLGURA
	comprobar(peor <= holgura, "%s: ninguna parte se mueve distinta" % tipo, "%.4f m (%s)" % [peor, donde])


## En el modelo importado, cada pista (la de una parte, ahora a su hueso, y la de la tela) tiene destino.
func _pistas_con_destino(tipo: String, escena: Node3D) -> void:
	var ap := escena.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var rotas := 0
	for clip: StringName in ap.get_animation_list():
		var anim := ap.get_animation(clip)
		for i in anim.get_track_count():
			var ruta := anim.track_get_path(i)
			var nodo := escena.get_node_or_null(NodePath(ruta.get_concatenated_names()))
			var hueso := String(ruta.get_concatenated_subnames())
			if nodo == null or (hueso != "" and (nodo as Skeleton3D).find_bone(hueso) < 0):
				rotas += 1
	iguales(rotas, 0, "%s: ninguna pista apunta al vacío" % tipo)


# ══ de la tarea fundir-personajes: pocas mallas, un material, sin que cambie nada ══

func _ruta_de(archivo: String) -> String:
	for carpeta: String in DirAccess.get_directories_at("res://arte"):
		var ruta := "res://arte/%s/%s.glb" % [carpeta, archivo]
		if ResourceLoader.exists(ruta):
			return ruta
	return ""


## El .glb sin importar, con los materiales acabados como los deja importar_personaje.gd.
func _acabado(ruta: String) -> Node3D:
	var escena := _sin_unir(ruta)
	var hechos := {}
	for mi: MeshInstance3D in escena.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if not hechos.has(mat):
				var madera := Maderas.madera(ruta, mat.resource_name)
				if madera.is_empty():
					Importar.acabar(mat)
					hechos[mat] = mat
				else:
					hechos[mat] = Importar.de_madera(mat.resource_name, madera)
			if hechos[mat] != mat:
				mi.mesh.surface_set_material(s, hechos[mat])
	return escena


## ¿Alguna de las piezas que había en ese punto tenía el color, el acabado y la textura de detalle de este vértice?
func _esta_el_acabado(habia: Array, a: Array, k: int) -> bool:
	var c: Color = (a[Mesh.ARRAY_COLOR] as PackedColorArray)[k]
	var c2: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM2]
	var c3: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM3]
	return habia.any(func(datos: Dictionary) -> bool:
		if datos.is_empty():
			return false
		var d: Color = datos["color"]
		if maxf(absf(c.r - d.r), maxf(absf(c.g - d.g), absf(c.b - d.b))) >= 1.5 / 255.0:
			return false
		for i in 4:
			if absf(c2[k * 4 + i] - (datos["c2"][i] as float)) > 0.001:
				return false
		for i in 3:
			if absf(c3[k * 4 + i] - (datos["c3"][i] as float)) > 0.001:
				return false
		return int(c3[k * 4 + 3]) % 4 == int(datos["c3"][3]) % 4)


func prueba_personajes_fundidos() -> void:
	var raiz := (Engine.get_main_loop() as SceneTree).root
	for archivo: String in PresupuestoTriangulos.ASIGNACION:
		var ruta := _ruta_de(archivo)
		var antes := _acabado(ruta)
		var ahora := (load(ruta) as PackedScene).instantiate() as Node3D
		raiz.add_child(antes)
		raiz.add_child(ahora)
		var esq := Piezas.huesos(ahora)
		comprobar(esq != null, "%s: está fundido" % archivo)
		if esq == null:
			antes.free()
			ahora.free()
			continue
		var tope := PresupuestoTriangulos.tope_superficies(ruta)
		var cuantas := PresupuestoTriangulos.superficies(ahora)
		comprobar(cuantas <= tope, "%s: %d superficies (tope %d)" % [archivo, cuantas, tope])

		# Antes: triángulos, dónde está cada punto (en los ejes de su parte) y de qué color, y lo que se esconde.
		var triangulos := 0
		var puntos := {}
		var cajas := {}
		var de_mano := {"mano_R": 0, "mano_L": 0}
		var sin_hueso := 0
		for mi: MeshInstance3D in antes.find_children("*", "MeshInstance3D", true, false):
			for s in mi.mesh.get_surface_count():
				var a := mi.mesh.surface_get_arrays(s)
				var n := (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				triangulos += n
				if Piezas.sin_hueso(String(mi.name)):
					sin_hueso += n
				var p: Node = mi.get_parent()
				while p != antes:
					if de_mano.has(String(p.name)):
						de_mano[String(p.name)] += n
						break
					p = p.get_parent()
				var acabado: Dictionary = Fundir._datos(mi.mesh.surface_get_material(s))
				var t := mi.transform
				var padre := mi.get_parent() as Node3D
				while padre is MeshInstance3D:
					t = padre.transform * t
					padre = padre.get_parent() as Node3D
				var parte := "tela" if mi.skin != null else String(padre.name)
				if parte in Fundir.OCULTABLES:  # no es hueso: va con el que la llevaba
					t = padre.transform * t
					parte = String(padre.get_parent().name)
				for v: Vector3 in a[Mesh.ARRAY_VERTEX]:
					var q := v if mi.skin != null else t * v
					var clave := _clave(parte, q)
					if not puntos.has(clave):
						puntos[clave] = []
					(puntos[clave] as Array).append(acabado)
					if mi.skin == null:
						cajas[parte] = (cajas[parte] as AABB).expand(q) if cajas.has(parte) else AABB(q, Vector3.ZERO)

		# Ahora.
		var vistos := 0
		var ocultos := 0
		var fuera := 0
		var otro_color := 0
		var total := 0
		var sueltas: Array[String] = []
		for mi: MeshInstance3D in ahora.find_children("*", "MeshInstance3D", true, false):
			# Sin piel solo quedan las que tienen que quedar: lo que se cuelga de algo y las armas a la espalda.
			var sin_piel := mi.skin == null
			if sin_piel and not (String(mi.name) in Fundir.SUELTAS or String(mi.name).begins_with("funda_")):
				sueltas.append(String(mi.name))
				continue
			var sombra := mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			if sombra:
				continue
			var tela := not sin_piel and mi.get_parent() != esq
			for s in mi.mesh.get_surface_count():
				var a := mi.mesh.surface_get_arrays(s)
				var n := (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				vistos += n
				if Piezas.sin_hueso(String(mi.name)):
					ocultos += n
				var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var huesos := PackedInt32Array() if sin_piel else a[Mesh.ARRAY_BONES] as PackedInt32Array
				var mat := mi.mesh.surface_get_material(s)
				for k in vs.size():
					total += 1
					var parte := String(mi.get_parent().name) if sin_piel \
							else ("tela" if tela else esq.get_bone_name(huesos[k * 4]))
					var clave := _clave(parte, mi.transform * vs[k] if sin_piel else vs[k])
					if not puntos.has(clave):
						fuera += 1
					elif mat.resource_name == "personaje_comun" 							and not _esta_el_acabado(puntos[clave], a, k):
						otro_color += 1
		comprobar(sueltas.is_empty(), "%s: no queda ninguna pieza suelta" % archivo, ", ".join(sueltas))
		# Sin animar (las animaciones reescriben la pose y taparían un hueso mal puesto).
		var movidas: Array[String] = []
		for i in esq.get_bone_count():
			var parte := esq.get_bone_name(i)
			var nodo := antes.find_child(parte, true, false) as Node3D
			var sin_animar := _en_raiz(nodo, antes).origin
			var del_hueso := _en_raiz(esq, ahora) * esq.get_bone_global_pose(i).origin
			if sin_animar.distance_to(del_hueso) > HOLGURA:
				movidas.append(parte)
		comprobar(movidas.is_empty(), "%s: cada parte descansa donde descansaba" % archivo, ", ".join(movidas))
		iguales(vistos, triangulos, "%s: los mismos triángulos a la vista" % archivo)
		comprobar(fuera <= total / 1000, "%s: cada vértice está donde estaba en su parte" % archivo, "%d de %d" % [fuera, total])
		comprobar(otro_color <= total / 1000, "%s: cada vértice conserva su color y su acabado" % archivo, "%d de %d" % [otro_color, total])
		for oculta: String in Fundir.OCULTABLES:
			if antes.find_child(oculta, true, false):
				var suya := ahora.find_child(oculta, true, false) as MeshInstance3D
				comprobar(suya != null and suya.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
						"%s: «%s» se puede ocultar entera, sombra incluida" % [archivo, oculta])
		if archivo.begins_with("esqueleto") or archivo.begins_with("arquero"):
			iguales(ocultos, sin_hueso, "%s: lo que se esconde sigue fuera del hueso" % archivo)
			for mano: String in de_mano:
				var n := 0
				for mi in Piezas.de_parte(ahora, mano):
					if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
						n += (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				iguales(n, de_mano[mano], "%s: con las armas dejadas se esconde lo mismo de %s" % [archivo, mano])
			if antes.find_child("escudo_borde*", true, false):
				comprobar(ahora.find_child("escudo_borde", true, false) is MeshInstance3D, "%s: el canto del escudo va aparte" % archivo)
			comprobar(not ahora.find_children("pupila*", "MeshInstance3D", true, false).is_empty(), "%s: las pupilas van aparte" % archivo)
		_pistas_con_destino(archivo, ahora)
		var copia := _acabado(ruta)
		Fundir.fundir(copia, ruta)
		raiz.add_child(copia)
		_capas_del_animador(archivo, antes, copia)
		for parte: String in cajas.keys():
			if esq.find_bone(parte) < 0:
				cajas.erase(parte)
		if archivo.begins_with("caballero"):
			_caido_y_armas(antes, ahora)
		_mismas_poses(archivo, antes, copia, Piezas.huesos(copia), cajas)
		copia.free()
		antes.free()
		ahora.free()


## La guardia y los brazos de Animador mueven las mismas partes fundido que suelto.
func _capas_del_animador(archivo: String, antes: Node3D, ahora: Node3D) -> void:
	var listas := []
	for modelo: Node3D in [antes, ahora]:
		var ap := modelo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		if not ap.has_animation(&"guardia") or not ap.has_animation(&"caminar"):
			return
		var anim := Animador.new(modelo, [&"guardia"] as Array[StringName], 1.0, 2.0, true)
		var arbol := anim._arbol.tree_root as AnimationNodeBlendTree
		var filtradas := {}
		for capa: Array in [["guardia_alta", &"guardia"], ["brazos", &"sacar"]]:
			if not arbol.has_node(StringName(capa[0])):
				continue
			var clip := ap.get_animation(capa[1])
			var nodo := arbol.get_node(StringName(capa[0]))
			for i in clip.get_track_count():
				if nodo.is_path_filtered(clip.track_get_path(i)):
					var trozos := Piezas.ruta_por_partes(modelo, clip.track_get_path(i)).split("/")
					var parte := trozos[trozos.size() - 1].get_slice(":", 0)
					filtradas["%s %s %d" % [capa[0], parte, clip.track_get_type(i)]] = true
		listas.append(filtradas.keys())
		(listas[-1] as Array).sort()
	comprobar(listas.size() < 2 or not (listas[0] as Array).is_empty(), "%s: la guardia filtra alguna pista" % archivo)
	if listas.size() == 2:
		iguales(listas[1], listas[0], "%s: la guardia y los brazos mueven las mismas partes" % archivo)


## El montón de huesos sale de las mallas fundidas: los mismos trozos, del mismo tamaño, que con las piezas sueltas.
func prueba_monton_de_huesos() -> void:
	var antes := _acabado(MontonHuesos.MODELO)
	var monton := MontonHuesos.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(monton)
	iguales(monton.get_child_count(), MontonHuesos.PIEZAS.size(), "el montón tiene todas sus piezas")
	var mal: Array[String] = []
	for i in monton.get_child_count():
		var parte: String = MontonHuesos.PIEZAS[i][0]
		var caja := AABB()
		var caras := 0
		var pivote := antes.find_child(parte, true, false) as Node3D
		for mi: MeshInstance3D in pivote.find_children("*", "MeshInstance3D", true, false):
			var t := _en_raiz(mi, pivote)
			var p: Node = mi.get_parent()
			while p != pivote and not String(p.name).begins_with("mano"):
				p = p.get_parent()
			if p != pivote or mi.skin != null:
				continue
			for v: Vector3 in mi.mesh.get_faces():
				caja = AABB(t * v, Vector3.ZERO) if caras == 0 else caja.expand(t * v)
				caras += 1
		var suya := (monton.get_child(i) as MeshInstance3D).mesh
		var ahora := suya.get_faces()
		var otra := suya.get_aabb()
		if ahora.size() != caras or caja.position.distance_to(otra.position) > HOLGURA or caja.size.distance_to(otra.size) > HOLGURA:
			mal.append("%s: %d/%d vértices, %s/%s" % [parte, ahora.size(), caras, otra.size, caja.size])
	comprobar(mal.is_empty(), "cada pieza del montón es la del esqueleto", "; ".join(mal))
	monton.free()
	antes.free()


## Del caballero fundido salen la misma caja de cuerpo tendido y las mismas armas sueltas que con las piezas.
func _caido_y_armas(antes: Node3D, ahora: Node3D) -> void:
	for mi: MeshInstance3D in antes.find_children("*", "MeshInstance3D", true, false):
		mi.visible = not (String(mi.name).begins_with("mago_") or Fundir._bajo(mi, ["mano_R", "mano_L", "fundas"]))
	for mi: MeshInstance3D in ahora.find_children("*", "MeshInstance3D", true, false):
		mi.visible = (mi.get_meta(Piezas.CATEGORIA, &"coraza") as StringName) == &"coraza" \
				and not String(mi.name).begins_with("mago_") and not String(mi.name).begins_with("funda_")
	var una := CuerpoCaido.caja_silueta(antes, antes, CuerpoCaido.ALTO_TENDIDO)
	var otra := CuerpoCaido.caja_silueta(ahora, ahora, CuerpoCaido.ALTO_TENDIDO)
	comprobar(una.position.distance_to(otra.position) < HOLGURA and una.size.distance_to(otra.size) < HOLGURA,
			"caballero: la misma caja de cuerpo tendido", "%s / %s" % [una, otra])
	for mano: String in ["mano_R", "mano_L"]:
		var piezas := 0
		for n: Node in antes.find_child(mano, true, false).get_children():
			if n is MeshInstance3D:
				piezas += (n as MeshInstance3D).mesh.get_faces().size()
		var sueltas := 0
		for mi in Piezas.armas_de(ahora, mano):
			sueltas += mi.mesh.get_faces().size()
			mi.free()
		iguales(sueltas, piezas, "caballero: el arma suelta de %s es la de la mano" % mano)


# ══ el cuerno del vigía (pulir-descenso) ══
func prueba_cuerno_del_vigia() -> void:
	var ruta := "res://audio/cuerno_vigia/cuerno.wav"
	var audio := load(ruta) as AudioStream if ResourceLoader.exists(ruta) else null
	comprobar(audio != null and audio.get_length() >= 1.8, "el cuerno del vigía suena con su archivo (≥ 1,8 s)",
			"%s" % ("sin archivo" if audio == null else "%.2f s" % audio.get_length()))
