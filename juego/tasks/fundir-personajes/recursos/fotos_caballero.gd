extends SceneTree
## Fotos repetibles de unos personajes en poses fijas, de cerca y a la distancia del juego, y comparación con otra tanda.
##   godot --path juego --script res://tasks/fundir-personajes/recursos/fotos.gd -- <carpeta> [antes] [modelos...]
## <carpeta> es relativa a recursos/. Con [antes] (otra carpeta), imprime cuántos píxeles cambian y deja «dif_*.png».
## Modelos: «carpeta/archivo» bajo res://arte/, sin extensión.

const RECURSOS := "res://tasks/fundir-personajes/recursos/"
const PILOTO := ["aldeano/aldeano_granjero_v1_animado", "esqueleto/esqueleto_v1_animado"]
## clip → fracción de su duración (los que no tenga el modelo se saltan)
const POSES := {"rodar": 0.25, "reposo": 0.0, "caminar": 0.3, "guardia": 0.5, "atacar": 0.5, "caer_bocabajo": 1.0, "cavar": 0.5,
		"reverencia": 0.5}
const PLANOS := {"cerca": 1.5, "juego": 9.0}  ## m que abarca el alto de la imagen


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var carpeta: String = a[0]
	var antes: String = a[1] if a.size() > 1 else ""
	var modelos: Array = a.slice(2) if a.size() > 2 else PILOTO
	_hacer.call_deferred(carpeta, antes, modelos)


func _hacer(carpeta: String, antes: String, modelos: Array) -> void:
	DirAccess.make_dir_recursive_absolute(RECURSOS + carpeta)
	physics_interpolation = false
	for i in 10:
		await process_frame
	if current_scene:  # el menú de inicio
		current_scene.free()
	DisplayServer.window_set_size(Vector2i(900, 900))
	var entorno := Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.background_color = Color(0.25, 0.27, 0.3)
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color(0.55, 0.6, 0.7)
	entorno.ambient_light_energy = 0.7
	var mundo := WorldEnvironment.new()
	mundo.environment = entorno
	root.add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-45, -30, 0)
	sol.light_energy = 1.3
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 30.0
	root.add_child(sol)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(30, 30)
	var gris := StandardMaterial3D.new()
	gris.albedo_color = Color(0.45, 0.43, 0.4)
	plano.material = gris
	suelo.mesh = plano
	root.add_child(suelo)
	var camara := Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camara)
	camara.make_current()

	# Se cargan ya en marcha: usan autoloads, que no existen al compilar este guion.
	var Caido := load("res://scripts/escenario/cuerpo_caido.gd") as GDScript
	for caso: String in ["coraza", "tunica", "espalda", "sentado", "tendido", "armas"]:
		var nodo: Node3D
		if caso == "armas":
			nodo = Caido.armas_enteras(Transform3D(Basis.IDENTITY, Vector3(-0.4, 0.05, 0)),
					Transform3D(Basis.IDENTITY, Vector3(0.4, 0.05, 0)))
			root.add_child(nodo)
		elif caso in ["sentado", "tendido"]:
			var c: Node3D = Caido.new()
			c.armas_rotas = false
			c.sentado = caso == "sentado"
			c.tinte_capa = Color(0.3, 0.4, 0.2) if caso == "sentado" else Color(0, 0, 0, 0)
			root.add_child(c)
			nodo = c
		else:
			nodo = (load("res://arte/caballero/caballero_v3_animado.glb") as PackedScene).instantiate() as Node3D
			root.add_child(nodo)
			var ap := nodo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			ap.play("reposo")
			ap.seek(0.0, true)
			ap.pause()
			var apariencia: RefCounted = (load("res://scripts/personajes/apariencia_jugador.gd") as GDScript).new(nodo, nodo)
			var puestas: Array = [&"tunica", &"baston"] if caso == "tunica" else [&"coraza", &"espada", &"escudo"]
			for k: StringName in [&"coraza", &"tunica", &"espada", &"baston", &"escudo"]:
				var en_mano := k in puestas and not (caso == "espalda" and k in [&"espada", &"escudo"])
				for mi: MeshInstance3D in apariencia.mallas(k):
					mi.visible = en_mano
				for mi: MeshInstance3D in apariencia.mallas_espalda(k):
					mi.visible = caso == "espalda" and k in puestas
			(nodo.find_child("fundas", true, false) as Node3D).visible = caso == "espalda"
		for plano_nombre: String in PLANOS:
			for giro: float in [30.0, 210.0]:
				camara.size = PLANOS[plano_nombre] * 1.3
				var dir := Basis.from_euler(Vector3(deg_to_rad(-35), deg_to_rad(giro), 0))
				camara.transform = Transform3D(dir, Vector3(0, 0.55, 0) + dir.z * 8.0)
				for i in 6:
					await process_frame
				await RenderingServer.frame_post_draw
				var nombre := "caballero_%s_%s_%d.png" % [caso, plano_nombre, int(giro)]
				var img := root.get_texture().get_image()
				img.save_png(RECURSOS + carpeta + "/" + nombre)
				if antes != "":
					_comparar(img, RECURSOS + antes + "/" + nombre, RECURSOS + carpeta + "/dif_" + nombre, nombre)
		nodo.free()
	quit()


func _comparar(ahora: Image, ruta_antes: String, salida: String, nombre: String) -> void:
	var antes := Image.load_from_file(ruta_antes)
	if antes == null or antes.get_size() != ahora.get_size():
		print("sin pareja: ", nombre)
		return
	antes.convert(Image.FORMAT_RGB8)
	ahora.convert(Image.FORMAT_RGB8)
	var dif := Image.create(ahora.get_width(), ahora.get_height(), false, Image.FORMAT_RGB8)
	var cambiados := 0
	var mucho := 0
	for y in ahora.get_height():
		for x in ahora.get_width():
			var p := antes.get_pixel(x, y)
			var q := ahora.get_pixel(x, y)
			var d := maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))
			if d > 3.5 / 255.0:
				cambiados += 1
				dif.set_pixel(x, y, Color(1, 0, 1) if d > 16.0 / 255.0 else Color(1, 1, 0))
				if d > 16.0 / 255.0:
					mucho += 1
			else:
				dif.set_pixel(x, y, p.darkened(0.6))
	var total := float(ahora.get_width() * ahora.get_height())
	print("%s: cambian %.3f %% (mucho %.3f %%)" % [nombre, cambiados * 100.0 / total, mucho * 100.0 / total])
	if mucho > 0:
		dif.save_png(salida)
