extends "res://pruebas/prueba.gd"
## El mago negro como jefe y el final de la cámara de la llama: FasesJefe, BarraJefe, clips del mago, recordatorio de devolver, PistaCristal y PrimerFuego.


# ══ de prueba_jefe ══
# ══ de prueba_fases_jefe ══
const T := FasesJefe.Tipo


## Quita «n» de vida con tajos sueltos, acabando cada cambio de fase para que siga entrando daño.
func _tajos(f: FasesJefe, n: int) -> void:
	for i in n:
		f.golpear(T.TAJO)
		if f.en_cambio():
			f.terminar_cambio()


func prueba_inicio() -> void:
	var f := FasesJefe.new()
	iguales(f.vida(), 40, "empieza con 40 de vida")
	iguales(f.fase(), 1, "empieza en la fase 1")
	comprobar(not f.en_cambio() and not f.derrotado(), "ni en cambio ni derrotado")


func prueba_dano_por_tipo() -> void:
	var f := FasesJefe.new()
	iguales(f.golpear(T.TAJO)["dano"], 1, "tajo: 1")
	iguales(f.golpear(T.CAIDA)["dano"], 2, "ataque en caída: 2")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 2, "primera devuelta de una ráfaga: 2")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 1, "segunda de la misma ráfaga: 1")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 1, "tercera: 1")
	iguales(f.golpear(T.BOLA_DEVUELTA, 8)["dano"], 2, "otra ráfaga: su primera vuelve a valer 2")
	iguales(f.vida(), 40 - 1 - 2 - 2 - 1 - 1 - 2, "la vida resta lo aplicado")
	var g := FasesJefe.new()
	iguales(g.golpear(T.OTRO, -1, 9)["dano"], 2, "otro golpe: su daño, con tope 2")
	iguales(g.golpear(T.OTRO, -1, 1)["dano"], 1, "otro golpe de 1: 1")


func prueba_umbrales_exactos() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)
	iguales(f.vida(), 31, "con 9 tajos quedan 31")
	iguales(f.fase(), 1, "31 sigue en la fase 1")
	var r := f.golpear(T.TAJO)
	iguales(f.vida(), 30, "el décimo la deja en 30")
	iguales(f.fase(), 2, "30 es la fase 2")
	comprobar(r["cambio_de_fase"], "avisa del cambio de fase")
	f.terminar_cambio()
	_tajos(f, 10)
	iguales(f.vida(), 20, "20")
	iguales(f.fase(), 3, "20 es la fase 3")
	_tajos(f, 10)
	iguales(f.vida(), 10, "10")
	iguales(f.fase(), 4, "10 es la fase 4")
	var u := f.golpear(T.CAIDA)
	_tajos(f, 8)
	iguales(f.vida(), 0, "0")
	comprobar(f.derrotado(), "a 0 está derrotado")
	comprobar(not u["derrotado"], "el golpe de la fase 4 que no vacía no derrota")


func prueba_dano_sobrante_se_pierde() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)  # 31
	var r := f.golpear(T.CAIDA)  # 2 de daño con 1 hasta el umbral
	iguales(f.vida(), 30, "se queda justo en 30")
	iguales(r["dano"], 1, "solo se aplica lo que llega al umbral")
	comprobar(r["cambio_de_fase"], "y cambia de fase")


func prueba_cambio_de_fase_no_deja_pasar_dano() -> void:
	var g := FasesJefe.new()
	for i in 10:
		g.golpear(T.TAJO)  # no se termina el cambio al llegar a 30
	comprobar(g.en_cambio(), "está en cambio de fase")
	var r := g.golpear(T.CAIDA)
	iguales(r["dano"], 0, "durante el cambio no entra daño")
	iguales(g.vida(), 30, "la vida no se mueve")
	g.terminar_cambio()
	iguales(g.golpear(T.TAJO)["dano"], 1, "acabado el cambio vuelve a entrar")


func prueba_no_se_salta_umbrales() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)
	f.golpear(T.CAIDA)  # 31 -> 30
	f.terminar_cambio()
	_tajos(f, 8)  # 22
	f.golpear(T.CAIDA)
	f.golpear(T.CAIDA)  # 22 -> 20, se queda en el umbral
	iguales(f.vida(), 20, "el golpe que cruza se queda en el primer umbral")
	iguales(f.fase(), 3, "fase 3")


func prueba_derrota() -> void:
	var f := FasesJefe.new()
	f.restaurar(1)
	var r := f.golpear(T.CAIDA)
	iguales(f.vida(), 0, "no baja de 0")
	iguales(r["dano"], 1, "solo se aplica la vida que quedaba")
	comprobar(r["derrotado"] and f.derrotado(), "derrotado")
	iguales(f.golpear(T.TAJO)["dano"], 0, "no entra más daño")


func prueba_tope_del_aturdimiento() -> void:
	var f := FasesJefe.new()
	f.empezar_aturdimiento()
	for i in 4:
		var r := f.golpear(T.TAJO)
		comprobar(not r["fin_aturdimiento"], "el golpe %d no corta el aturdimiento" % (i + 1))
	iguales(f.dano_del_aturdimiento(), 4, "van 4")
	var r5 := f.golpear(T.TAJO)
	comprobar(r5["fin_aturdimiento"], "el quinto lo corta")
	iguales(f.dano_del_aturdimiento(), 5, "tope de 5")
	iguales(f.vida(), 35, "5 de vida perdida")
	# Un golpe grande no pasa de 5.
	var g := FasesJefe.new()
	g.empezar_aturdimiento()
	g.golpear(T.CAIDA)
	g.golpear(T.CAIDA)
	var r2 := g.golpear(T.CAIDA)  # llevaba 4, solo caben 1
	iguales(r2["dano"], 1, "el golpe que completa se limita a lo que falta")
	comprobar(r2["fin_aturdimiento"], "y lo corta")
	iguales(g.vida(), 35, "tope de 5 con golpes grandes")
	# Fuera de un aturdimiento no hay tope.
	var h := FasesJefe.new()
	_tajos(h, 6)
	iguales(h.vida(), 34, "sin aturdimiento no hay tope")


func prueba_cambio_de_fase_corta_el_aturdimiento() -> void:
	var f := FasesJefe.new()
	_tajos(f, 8)  # 32
	f.empezar_aturdimiento()
	f.golpear(T.TAJO)  # 31
	var r := f.golpear(T.TAJO)  # 30: cambio de fase
	comprobar(r["cambio_de_fase"] and r["fin_aturdimiento"], "prima el cambio de fase y corta el aturdimiento")


# ══ de prueba_barra_jefe ══
const MARCAS: Array[float] = [0.25, 0.5, 0.75]


func _barra() -> BarraJefe:
	var b := BarraJefe.new()
	b.mostrar("El mago negro", 40, MARCAS)
	return b


func _avanzar(b: BarraJefe, segundos: float) -> void:
	var t := 0.0
	while t < segundos:
		b.avanzar(0.05)
		t += 0.05


func prueba_llenado() -> void:
	var b := _barra()
	casi(b.llenado(), 0.0, "empieza vacía")
	_avanzar(b, 0.4)
	comprobar(b.llenado() > 0.4 and b.llenado() < 0.6, "a los 0,4 s va por la mitad", str(b.llenado()))
	_avanzar(b, 0.5)
	casi(b.llenado(), 1.0, "a los 0,8 s está llena")
	b.free()


func prueba_baja_al_momento_y_deja_rastro() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	b.poner(30)
	casi(b.fraccion(), 0.75, "la vida baja al momento")
	casi(b.fraccion_rastro(), 1.0, "lo perdido se queda marcado")
	_avanzar(b, 0.3)
	casi(b.fraccion_rastro(), 1.0, "a los 0,3 s sigue en dorado")
	_avanzar(b, 0.3)  # 0,6: pasados los 0,4 s empieza a vaciarse
	comprobar(b.fraccion_rastro() < 1.0, "pasados 0,4 s se vacía", str(b.fraccion_rastro()))
	_avanzar(b, 0.5)
	casi(b.fraccion_rastro(), 0.75, "y acaba en la vida actual")
	b.free()


func prueba_late_al_cruzar_marcas() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	b.poner(35)
	iguales(b.latidos, 0, "bajar sin cruzar una marca no late")
	b.poner(30)
	iguales(b.latidos, 1, "llegar a la marca del 75 % late una vez")
	b.poner(29)
	iguales(b.latidos, 1, "pasada la marca, no vuelve a latir")
	b.poner(10)
	iguales(b.latidos, 3, "cruzar el 50 % y llegar al 25 % late dos veces más")
	b.poner(20)  # curarse no late
	iguales(b.latidos, 3, "subir no late")
	b.free()


func prueba_ocultar() -> void:
	var b := _barra()
	_avanzar(b, 1.0)
	comprobar(b.esta_activa() and b.visible, "visible mientras dura el combate")
	b.ocultar(1.0)
	_avanzar(b, 0.9)
	comprobar(b.esta_activa(), "a los 0,9 s aún está")
	_avanzar(b, 0.5)
	comprobar(not b.esta_activa() and not b.visible, "a 1 s más el fundido, se ha ido")
	b.free()


# ══ de prueba_mago_negro ══
const MODELO := "res://arte/mago_negro/mago_negro_v1_animado.glb"
const SOMBRERO := "res://arte/mago_negro/sombrero_caido_v1.glb"
const FPS := 24.0
const CLIPS := {
	"reposo": 48, "caminar": 24, "correr": 16, "reir": 36, "elevarse": 30, "flotar": 48, "flotar_avanzar": 24,
	"flotar_atras": 24, "flotar_der": 24, "flotar_izq": 24, "lanzar": 28, "conjuro_grande": 60, "recibir_dano": 18,
	"aturdido": 48, "posarse": 24, "derrota": 84,
}
const BUCLES: Array[String] = ["reposo", "caminar", "correr", "flotar", "flotar_avanzar", "flotar_atras", "flotar_der",
	"flotar_izq", "aturdido"]
const VUELO: Array[String] = ["flotar", "flotar_avanzar", "flotar_atras", "flotar_der", "flotar_izq", "lanzar",
	"conjuro_grande", "recibir_dano", "aturdido"]

var _modelo: Node3D
var _animador: AnimationPlayer


func prueba_clips() -> void:
	_cargar()
	iguales(_animador.get_animation_list().size(), CLIPS.size(), "el modelo trae sus 16 clips y ninguno más")
	for clip: String in CLIPS:
		if not _animador.has_animation(clip):
			comprobar(false, "está el clip %s" % clip)
			continue
		# los bucles llevan una clave más, igual que la primera, para cerrar el ciclo
		var dura := _animador.get_animation(clip).length * FPS
		var quiere: float = CLIPS[clip] if clip in BUCLES else CLIPS[clip] - 1
		comprobar(absf(dura - quiere) < 0.1, "%s dura %d fotogramas" % [clip, CLIPS[clip]], "dura %.2f" % dura)
	_modelo.free()


func prueba_piernas() -> void:
	_cargar()
	for clip: String in ["reposo", "caminar", "correr", "reir"]:
		comprobar(_pierna(clip, 5) > 0.9, "en %s se ven las piernas" % clip, "escala %.2f" % _pierna(clip, 5))
	for clip: String in VUELO:
		for f: int in [1, int(CLIPS[clip] / 2.0), CLIPS[clip]]:
			comprobar(_pierna(clip, f) < 0.1, "en %s van recogidas (fotograma %d)" % [clip, f],
					"escala %.2f" % _pierna(clip, f))
	_modelo.free()


func prueba_enlaces() -> void:
	_cargar()
	for enlace: Array in [["elevarse", 30, "flotar"], ["posarse", 24, "reposo"], ["lanzar", 28, "flotar"],
			["conjuro_grande", 60, "flotar"], ["recibir_dano", 18, "flotar"]]:
		for nodo: String in ["MagoNegro", "torso", "cabeza", "hombro_L", "hombro_R", "pierna_R"]:
			var a := _pose(enlace[0] as String, enlace[1] as int, nodo)
			var b := _pose(enlace[2] as String, 1, nodo)
			comprobar(_lejos(a, b) < 0.01, "%s acaba donde empieza %s (%s)" % [enlace[0], enlace[2], nodo],
					"a %.3f" % _lejos(a, b))
	_modelo.free()


func prueba_derrota_mago_negro() -> void:
	_cargar()
	comprobar(_pose("derrota", 84, "torso").basis.get_scale().x < 0.1, "al final el cuerpo se ha esfumado")
	var fin := _pose("derrota", 84, "sombrero")
	var peor := 0.0
	casi(fin.basis.get_scale().x, 1.0, "el sombrero conserva su tamaño")
	for k in range(40 * 4, 84 * 4):  # cuartos de fotograma: entre claves también (el juego va a más de 24 fps)
		var escala := _pose("derrota", k / 4.0, "sombrero").basis.get_scale().x
		peor = maxf(peor, absf(escala - 1.0))
	comprobar(peor < 0.05, "ni se hincha ni encoge mientras se traga el cuerpo y cae", "hasta un %.1f %%" % (peor * 100))
	var caido := (load(SOMBRERO) as PackedScene).instantiate() as Node3D
	var resto := _global(caido, caido.find_child("sombrero_caido", true, false) as Node3D)
	comprobar(fin.origin.distance_to(resto.origin) < 0.01, "el sombrero caído está donde acaba la derrota",
			"a %.3f m" % fin.origin.distance_to(resto.origin))
	var giro := rad_to_deg(fin.basis.get_rotation_quaternion().angle_to(resto.basis.get_rotation_quaternion()))
	comprobar(giro < 2.0, "y con el mismo giro", "%.1f°" % giro)
	caido.free()
	_modelo.free()


func _cargar() -> void:
	_modelo = (load(MODELO) as PackedScene).instantiate() as Node3D
	_animador = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer


func _pierna(clip: String, f: int) -> float:
	return _pose(clip, f, "pierna_R").basis.get_scale().x


## Transformada de un nodo respecto a la raíz del modelo en un fotograma. Se lee de las pistas (sin árbol de escena); lo
## que el clip no anima vale lo que traiga el modelo, como en el juego.
func _pose(clip: String, f: float, nodo: String) -> Transform3D:
	var anim := _animador.get_animation(clip)
	var t := (f - 1) / FPS
	var total := Transform3D.IDENTITY
	var n: Node3D = null
	# Fundido: las partes son huesos de «Huesos»; por encima de él siguen los nodos.
	var esqueleto := Piezas.huesos(_modelo)
	var i := esqueleto.find_bone(nodo) if esqueleto else -1
	if i < 0:
		n = _modelo.find_child(nodo, true, false) as Node3D
	else:
		while i >= 0:
			var ruta_hueso := NodePath("%s:%s" % [_modelo.get_path_to(esqueleto), esqueleto.get_bone_name(i)])
			total = _local(anim, ruta_hueso, esqueleto.get_bone_rest(i), t) * total
			i = esqueleto.get_bone_parent(i)
		n = esqueleto.get_parent() as Node3D
	while n and n != _modelo:
		total = _local(anim, NodePath(_modelo.get_path_to(n)), n.transform, t) * total
		n = n.get_parent() as Node3D
	return total


## La transformada local de «ruta» en el segundo «t»: la de sus pistas y, donde no las haya, la de reposo.
func _local(anim: Animation, ruta: NodePath, reposo: Transform3D, t: float) -> Transform3D:
	var pos := reposo.origin
	var rot := reposo.basis.get_rotation_quaternion()
	var esc := reposo.basis.get_scale()
	for i in anim.get_track_count():
		if anim.track_get_path(i) != ruta:
			continue
		match anim.track_get_type(i):
			Animation.TYPE_POSITION_3D:
				pos = anim.position_track_interpolate(i, t)
			Animation.TYPE_ROTATION_3D:
				rot = anim.rotation_track_interpolate(i, t)
			Animation.TYPE_SCALE_3D:
				esc = anim.scale_track_interpolate(i, t)
	return Transform3D(Basis(rot).scaled_local(esc), pos)


func _global(raiz: Node3D, n: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	while n and n != raiz:
		total = n.transform * total
		n = n.get_parent() as Node3D
	return total


func _lejos(a: Transform3D, b: Transform3D) -> float:
	return maxf(a.origin.distance_to(b.origin), (a.basis.x - b.basis.x).length())


# ══ de prueba_recordatorio_devolucion ══
func prueba_cuatro_paradas() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	comprobar(not r.toca(), "con 3 bolas paradas, todavía no")
	r.anotar(Golpe.BLOQUEADO)
	comprobar(r.toca(), "con la cuarta, sí")


func prueba_tres_impactos() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 2:
		r.anotar(Golpe.HERIDO)
	comprobar(not r.toca(), "con 2 impactos, todavía no")
	r.anotar(Golpe.HERIDO)
	comprobar(r.toca(), "con el tercero, sí")


func prueba_no_se_mezclan() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	for i in 2:
		r.anotar(Golpe.HERIDO)
	comprobar(not r.toca(), "3 paradas y 2 impactos no suman")


func prueba_esquivar_no_cuenta() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 10:
		r.anotar(Golpe.ESQUIVADO)
	comprobar(not r.toca(), "esquivar no es ni parar ni recibir")


func prueba_devolver_pone_a_cero() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 3:
		r.anotar(Golpe.BLOQUEADO)
	r.anotar(Golpe.PARRY)
	r.anotar(Golpe.BLOQUEADO)
	comprobar(not r.toca() and r.paradas == 1, "una devolución vuelve a empezar la cuenta")


func prueba_reiniciar() -> void:
	var r := RecordatorioDevolucion.new()
	for i in 4:
		r.anotar(Golpe.BLOQUEADO)
	r.reiniciar()
	comprobar(not r.toca() and r.paradas == 0 and r.impactos == 0, "tras mostrarlo, a cero")


# ══ de prueba_pista_cristal ══
func _correr(p: PistaCristal, segundos: float, en_camara := true, arcano := false, roto := false, cambio := false) -> StringName:
	var que: StringName = &""
	var t := 0.0
	while t < segundos and que == &"":
		que = p.avanzar(0.1, en_camara, arcano, roto, cambio)
		t += 0.1
	return que


func prueba_toca_a_los_30_s() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 29.0) == &"", "a los 29 s aún no toca")
	comprobar(_correr(p, 2.0) == PistaCristal.PISTA_ATUENDO, "a los 30 s toca `t4_atuendo` (sin cambio de atuendo)")


func prueba_con_cambio_toca_fijar() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 31.0, true, false, false, true) == PistaCristal.PISTA_FIJAR, "con un cambio de atuendo ya hecho toca `t4_fijar`")


func prueba_una_sola_vez() -> void:
	var p := PistaCristal.new()
	_correr(p, 31.0)
	comprobar(p.dada, "queda anotada")
	comprobar(_correr(p, 120.0) == &"", "no vuelve a tocar")


func prueba_solo_cuenta_dentro_de_la_camara() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 100.0, false) == &"", "fuera de la cámara no avanza")
	casi(p.transcurrido, 0.0, "la cuenta sigue en 0")
	comprobar(_correr(p, 29.0) == &"", "dentro, a los 29 s no toca")
	comprobar(_correr(p, 2.0) == PistaCristal.PISTA_ATUENDO, "y a los 30 s dentro, sí")


func prueba_sobre_un_conjunto_arcano_se_para() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 25.0) == &"", "25 s dentro")
	comprobar(_correr(p, 100.0, true, true) == &"", "sobre suelo arcano la cuenta se para (puente, oratorio)")
	comprobar(p.transcurrido < 26.0, "y no avanza", str(p.transcurrido))
	comprobar(_correr(p, 6.0) == PistaCristal.PISTA_ATUENDO, "al volver, quedan 5 s")


func prueba_con_el_cristal_roto_no_toca() -> void:
	var p := PistaCristal.new()
	comprobar(_correr(p, 100.0, true, false, true) == &"", "con el cristal roto no toca")
	comprobar(not p.dada, "y no queda dada")


func prueba_reiniciar_pista_cristal() -> void:
	var p := PistaCristal.new()
	_correr(p, 31.0)
	p.reiniciar()
	comprobar(not p.dada and p.transcurrido == 0.0, "reiniciar la deja a cero")
	comprobar(_correr(p, 31.0) == PistaCristal.PISTA_ATUENDO, "y toca otra vez")


func prueba_gancho_de_los_arcanos() -> void:
	var arbol := Engine.get_main_loop() as SceneTree
	var raiz := Node3D.new()
	arbol.root.add_child(raiz)
	comprobar(not PistaCristal.pisa_arcano(arbol, raiz), "sin ConjuntoArcano en el grupo, nunca para la cuenta")
	var falso := FalsoArcano.new()
	falso.add_to_group(&"arcanos")
	arbol.root.add_child(falso)
	comprobar(not PistaCristal.pisa_arcano(arbol, raiz), "un conjunto que dice «no lo pisa» no la para")
	falso.pisado = true
	comprobar(PistaCristal.pisa_arcano(arbol, raiz), "uno que dice «lo pisa» sí")
	falso.free()
	raiz.free()


## Un conjunto arcano de mentira: solo lo que la pista le pregunta.
class FalsoArcano extends Node:
	var pisado := false

	func pisa(_quien: Node3D) -> bool:
		return pisado


# ══ de prueba_primer_fuego ══
func prueba_solo_la_primera_vez_y_con_mana() -> void:
	comprobar(PrimerFuego.debe_hacerse(false, 3), "primera vez y con maná: toca el gesto")
	comprobar(not PrimerFuego.debe_hacerse(true, 3), "si ya se hizo, no")
	comprobar(not PrimerFuego.debe_hacerse(false, 0), "sin maná no hay gesto (el cristal solo chisporrotea)")


func prueba_fotogramas_del_clip() -> void:
	casi(PrimerFuego.FOTOGRAMA_ENCENDIDO, 8.0, "el cristal se enciende en el fotograma 8")
	comprobar(not PrimerFuego.toca_encender(7.9) and PrimerFuego.toca_encender(8.0), "antes del 8 apagado, desde el 8 encendido")
	comprobar(not PrimerFuego.terminado(21.9) and PrimerFuego.terminado(22.0), "el clip acaba en el fotograma 22")
	casi(PrimerFuego.FOTOGRAMAS / 24.0, 0.9167, "dura ≈ 0,9 s", 0.01)
	casi(PrimerFuego.FOTOGRAMA_RECOGE, 6.0, "sigue con `lanzar` desde su fotograma 6")


func prueba_el_estado_se_reinicia_con_la_partida() -> void:
	EstadoJuego.primer_fuego_visto = true
	EstadoJuego.cristal_pila_roto = true
	EstadoJuego.reiniciar_partida()
	comprobar(not EstadoJuego.primer_fuego_visto and not EstadoJuego.cristal_pila_roto, "reiniciar_partida pone a cero los dos indicadores nuevos")


# ══ de prueba_pista_sello (t4-sala-sello) ══
func _correr_sello(p: PistaSello, segundos: float, fijado := false, abierta := false) -> bool:
	var toca := false
	var t := 0.0
	while t < segundos and not toca:
		toca = p.avanzar(0.1, fijado, abierta)
		t += 0.1
	return toca


func prueba_sello_no_cuenta_sin_leer_la_puerta() -> void:
	var p := PistaSello.new()
	comprobar(not _correr_sello(p, 200.0), "sin leer la puerta no hay cuenta")
	casi(p.transcurrido, 0.0, "la cuenta sigue en 0")


func prueba_sello_toca_a_los_60_s() -> void:
	var p := PistaSello.new()
	p.empezar()
	comprobar(not _correr_sello(p, 59.0), "a los 59 s aún no toca")
	comprobar(_correr_sello(p, 2.0), "a los 60 s toca `t4_fijar`")
	comprobar(not _correr_sello(p, 200.0), "una sola vez")


func prueba_sello_no_toca_si_se_fijo_o_esta_abierta() -> void:
	var p := PistaSello.new()
	p.empezar()
	comprobar(not _correr_sello(p, 70.0, true), "con un cristal fijado no toca")
	var q := PistaSello.new()
	q.empezar()
	comprobar(not _correr_sello(q, 70.0, false, true), "con la puerta abierta no toca")


func prueba_sello_releer_no_reinicia() -> void:
	var p := PistaSello.new()
	p.empezar()
	_correr_sello(p, 30.0)
	p.empezar()
	comprobar(_correr_sello(p, 31.0), "leer otra vez la puerta no reinicia la cuenta (toca a los 60 s desde la primera)")


# ══ de prueba_puerta_grande (t4-sala-sello) ══
const ATASCOS: Array = [[0.3, 0.5], [0.65, 0.7]]


func prueba_apertura_perfil() -> void:
	casi(PuertaDrazga.progreso(0.0, 7.0, ATASCOS), 0.0, "empieza sin hundir")
	casi(PuertaDrazga.progreso(PuertaDrazga.duracion_total(7.0, ATASCOS), 7.0, ATASCOS), 1.0, "acaba hundida")
	casi(PuertaDrazga.duracion_total(7.0, ATASCOS), 8.2, "7,0 s de movimiento + 1,2 s de atascos")
	# Primer atasco: llega al 30 % a los 2,1 s y se queda quieta 0,5 s.
	casi(PuertaDrazga.progreso(2.1, 7.0, ATASCOS), 0.3, "al llegar al primer atasco, 30 %")
	casi(PuertaDrazga.progreso(2.4, 7.0, ATASCOS), 0.3, "quieta durante el atasco")
	casi(PuertaDrazga.progreso(2.59, 7.0, ATASCOS), 0.3, "sigue quieta casi 0,5 s después")
	comprobar(PuertaDrazga.progreso(2.8, 7.0, ATASCOS) > 0.3, "tras 0,5 s vuelve a bajar")
	# Segundo atasco: el 65 % cae a 2,1 + 0,5 + 2,45 = 5,05 s y dura 0,7 s.
	casi(PuertaDrazga.progreso(5.05, 7.0, ATASCOS), 0.65, "al llegar al segundo atasco, 65 %")
	casi(PuertaDrazga.progreso(5.7, 7.0, ATASCOS), 0.65, "quieta durante el segundo atasco")


func prueba_apertura_monotona_sin_saltos() -> void:
	var antes := 0.0
	var t := 0.0
	var salto := 0.0
	while t <= 8.2:
		var p := PuertaDrazga.progreso(t, 7.0, ATASCOS)
		comprobar(p >= antes - 0.000001, "no sube de nuevo (t = %.2f)" % t)
		salto = maxf(salto, p - antes)
		antes = p
		t += 0.02
	comprobar(salto < 0.02, "sin saltos: el mayor paso a 50 Hz es %.4f" % salto)


func prueba_apertura_sin_atascos_es_la_de_siempre() -> void:
	casi(PuertaDrazga.progreso(1.5, 3.0, []), 0.5, "a la mitad del tiempo, la mitad")
	casi(PuertaDrazga.duracion_total(3.0, []), 3.0, "sin atascos dura lo que dice")


func prueba_los_indicadores_de_la_sala_del_sello_se_reinician() -> void:
	EstadoJuego.cristal_sello_oeste_roto = true
	EstadoJuego.cristal_sello_este_roto = true
	EstadoJuego.puerta_sello_abierta = true
	EstadoJuego.reiniciar_partida()
	comprobar(not EstadoJuego.cristal_sello_oeste_roto and not EstadoJuego.cristal_sello_este_roto and not EstadoJuego.puerta_sello_abierta,
			"reiniciar_partida pone a cero los tres indicadores de la sala del sello")
