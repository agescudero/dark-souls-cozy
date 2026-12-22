extends "res://pruebas/prueba.gd"
## Mapa de las ruinas y geometría y decorado del escenario.


# ══ de prueba_mapa_ruinas ══
const PASO := 0.25
const CUESTA := 16.5  ## grados
const VISTA := 35.264  ## grados: lo que baja la cámara


func prueba_puntos_en_lo_pisable() -> void:
	for b: StringName in MapaRuinas.BEATS:
		var s := MapaRuinas.transitable(MapaRuinas.BEATS[b])
		comprobar(s > 0.0, "%s está en lo pisable" % b, "distancia al borde %.2f" % s)
	iguales(MapaRuinas.BEATS.size(), 20, "veinte beats")


func prueba_alturas_de_la_tabla() -> void:
	var casos := {
		Vector2(12.5, 48): 0.5, Vector2(33, 47): 0.5, Vector2(51, 57): -0.5, Vector2(33.25, 36.25): 1.5,
		Vector2(34, 23): 2.5, Vector2(8.5, 22.5): 2.5, Vector2(62, 25): 2.5, Vector2(66, 11): 5.5,
		Vector2(77, 50): 2.5, Vector2(89, 50.5): 2.5, Vector2(89, 34.5): 5.5, Vector2(89, 18.5): 8.5,
		Vector2(78.75, 30): 8.5, Vector2(87, 10): 8.5, Vector2(111, 25): 8.5, Vector2(111, 10): 9.0,
		Vector2(122, 27.5): 8.5,
	}
	for p: Vector2 in casos:
		casi(MapaRuinas.altura(p), casos[p], "altura en %s" % p, 0.02)


## Entre dos puntos pisables vecinos no hay escalón y ninguna cuesta pasa de CUESTA.
func prueba_sin_escalones_ni_cuestas() -> void:
	_cuestas(MapaRuinas.MAPA, PASO, "el santuario")
	_cuestas(Rect2(55, 11, 17.5, 13), 0.1, "la rampa, de cerca")


func _cuestas(zona: Rect2, paso: float, que: String) -> void:
	var tope := tan(deg_to_rad(CUESTA))
	var nx := int(zona.size.x / paso) + 1
	var antes := PackedFloat32Array()  # la fila de arriba (NAN: no pisable)
	antes.resize(nx)
	antes.fill(NAN)
	var peor := 0.0
	var donde := Vector2.ZERO
	for j in int(zona.size.y / paso) + 1:
		var izq := NAN
		for i in nx:
			var p := zona.position + Vector2(i, j) * paso
			var h := MapaRuinas.altura(p) if MapaRuinas.transitable(p) > 0.0 else NAN
			if MapaRuinas.transitable(p) > 0.0 and not is_finite(h):
				peor = INF  # una altura que no es un número también es un fallo
				donde = p
			for otra: float in [izq, antes[i]]:
				if not is_nan(h) and not is_nan(otra) and absf(h - otra) / paso > peor:
					peor = absf(h - otra) / paso
					donde = p
			antes[i] = h
			izq = h
	comprobar(peor <= tope + 0.005, "en %s no hay escalones ni cuestas de más de %.1f°" % [que, CUESTA],
			"%.1f° en %s" % [rad_to_deg(atan(peor)), donde])


func prueba_rampa_del_arquero() -> void:
	var largo := MapaRuinas.largo_rampa()
	comprobar(largo > 10.0 and largo < 14.0, "del patio a la repisa hay un camino por la rampa", "%.2f m" % largo)
	var antes := 2.5
	var mal: Array[String] = []
	for i in MapaRuinas.RAMPA.size() - 1:
		for k in 21:
			var p := MapaRuinas.RAMPA[i].lerp(MapaRuinas.RAMPA[i + 1], k / 20.0)
			var h := MapaRuinas.altura(p)
			if not is_finite(h) or h < antes - 0.05:  # siguiendo su eje, solo sube
				mal.append("%.2f en %s" % [h, p])
			else:
				antes = h
	comprobar(mal.is_empty(), "siguiendo la rampa se sube sin parar", ", ".join(mal.slice(0, 4)))
	casi(antes, 5.5, "hasta la repisa", 0.01)
	var grados := rad_to_deg(atan(3.0 / largo))
	comprobar(grados <= CUESTA, "la rampa no pasa de %.1f°" % CUESTA, "%.1f°" % grados)
	casi(MapaRuinas.altura(Vector2(69, 22)), 2.5, "empieza a la altura del patio")
	casi(MapaRuinas.altura(Vector2(62, 11.5)), 5.5, "y acaba a la de la repisa")


## El seto que oculta el desnivel de la repisa desde el patio: ni en la rampa, ni en el patio ni en la repisa.
func prueba_seto_de_la_repisa() -> void:
	comprobar(MapaRuinas.SETO_REPISA.size() >= 8, "el seto de la repisa tiene árboles de sobra", "%d" % MapaRuinas.SETO_REPISA.size())
	var mal: Array[String] = []
	for p in MapaRuinas.SETO_REPISA:
		var en_rampa := Geometria.distancia_polilinea(p, MapaRuinas.RAMPA) < MapaRuinas.ANCHO_RAMPA * 0.5 + 0.3
		var en_suelo := Geometria.distancia_poligono(p, MapaRuinas.PATIO_ARQUERO) > -0.3 or Geometria.distancia_poligono(p, MapaRuinas.REPISA) > -0.3
		if en_rampa or en_suelo:
			mal.append("%s" % p)
	comprobar(mal.is_empty(), "ningún árbol del seto pisa la rampa, el patio ni la repisa", ", ".join(mal))


## Marcha desde cada punto pisable hacia la cámara (al sureste y hacia arriba): ningún terreno se cruza.
func prueba_nada_tapa() -> void:
	var campo := CampoRuinas.new()
	var sube := tan(deg_to_rad(VISTA))
	var tapados: Array[String] = []
	var z := MapaRuinas.MAPA.position.y
	while z < MapaRuinas.MAPA.end.y:
		var x := MapaRuinas.MAPA.position.x
		while x < MapaRuinas.MAPA.end.x:
			var p := Vector2(x, z)
			if campo.s(p) > 0.25:
				var h := campo.h(p)
				var d := 0.3
				while d < 18.0:
					var q := p + Vector2(d, d) * sqrt(0.5)
					if MapaRuinas.en_foso(q) < -0.5 and campo.h(q) > h + d * sube + 0.1:
						tapados.append("%s (por %s)" % [p, q])
						break
					d += 0.25
			x += 0.5
		z += 0.5
	comprobar(tapados.is_empty(), "nada del terreno tapa lo pisable",
			"%d puntos: %s" % [tapados.size(), ", ".join(tapados.slice(0, 4))])


func prueba_ladera() -> void:
	var campo := CampoRuinas.new()
	casi(campo.h(Vector2(89, 30)), MapaRuinas.altura_escalinata(30.0), "el terreno sigue a la escalinata", 0.02)
	casi(campo.h(Vector2(83, 30)), MapaRuinas.altura_escalinata(30.0), "bajo el muro va a la altura de los peldaños", 0.02)
	casi(campo.h(Vector2(81, 30)), 8.5, "y la galería llega entera hasta su borde", 0.02)
	comprobar(campo.h(Vector2(87.5, 1.5)) > 3.0, "junto a la terraza hay ladera, no un cortado",
			"Y %.1f" % campo.h(Vector2(87.5, 1.5)))
	casi(campo.h(Vector2(87.5, -15)), 0.0, "y en el borde del fondo ya está a ras", 0.05)


func prueba_muro_de_contencion() -> void:
	for z: float in [19.5, 21.0, 30.0, 45.0, 49.5]:
		casi(MapaRuinas.alto_muro_reten(z), minf(MapaRuinas.altura_escalinata(z) + 0.6, 8.5), "pretil en z = %s" % z)


func prueba_foso() -> void:
	comprobar(MapaRuinas.en_foso(Vector2(111, 18.3)) > 0.0, "el centro del foso es foso")
	comprobar(MapaRuinas.transitable(Vector2(111, 18.3)) < 0.0, "y no se pisa")
	var n := NivelTutorial.new()
	var t := n.santuario
	comprobar(not t.suelo_seguro(Vector2(111, 20.5)), "al filo del foso no se guarda el suelo seguro")
	comprobar(t.suelo_seguro(Vector2(111, 21.5)), "a más de un metro, sí")
	n.free()


func prueba_zonas_y_suelos() -> void:
	var zonas := {Vector2(34, 47): &"t2_patio", Vector2(34, 23): &"t2_plaza", Vector2(62, 25): &"t2_arquero",
			Vector2(63, 15.7): &"t2_arquero", Vector2(66, 11): &"t2_arquero", Vector2(46, 14.5): &"",
			Vector2(89, 34): &"t2_escalinata", Vector2(78.75, 30): &"t2_escalinata",
			Vector2(78.75, 43): &"t2_escalinata", Vector2(111, 25): &"t2_foso", Vector2(111, 10): &"t2_foso",
			Vector2(12.5, 48): &"", Vector2(87, 10): &""}
	for p: Vector2 in zonas:
		iguales(MapaRuinas.zona_en(p), zonas[p], "zona en %s" % p)
	var suelos := {Vector2(34, 23): &"piedra", Vector2(12.2, 61): &"piedra", Vector2(89, 34): &"piedra",
			Vector2(15, 18.5): &"tierra", Vector2(44, 54.5): &"tierra", Vector2(5, 5): &"tierra"}
	for p: Vector2 in suelos:
		iguales(MapaRuinas.suelo_en(p), suelos[p], "suelo en %s" % p)


## Combates de ③ y ⑥ (t2-emboscada): cada puesto está en su zona y en lo pisable (sin zona, un enemigo no se
## reiniciaría con la muerte del caballero), y los puestos de F4 quedan dentro del claro de la plaza.
func prueba_puestos_de_los_combates() -> void:
	var patio: Array[Vector2] = [MapaRuinas.PATIO_P1, MapaRuinas.PATIO_P2, MapaRuinas.PATIO_CENTRO]
	for p: Vector2 in patio:
		iguales(MapaRuinas.zona_en(p), &"t2_patio", "%s es del patio" % p)
		comprobar(MapaRuinas.transitable(p) > 0.5, "%s es pisable" % p)
	var plaza: Array[Vector2] = [MapaRuinas.PLAZA_F1]
	plaza.append_array(MapaRuinas.PLAZA_RUTA_F1)
	plaza.append_array(MapaRuinas.PLAZA_SALIDAS)
	for p: Vector2 in plaza:
		iguales(MapaRuinas.zona_en(p), &"t2_plaza", "%s es de la plaza" % p)
		comprobar(MapaRuinas.transitable(p) > 0.5, "%s es pisable" % p)
	iguales(MapaRuinas.PLAZA_SALIDAS.size(), 3, "tres salidas: oeste, este y sur")
	comprobar(MapaRuinas.PLAZA_SALIDAS[0].x < MapaRuinas.PLAZA.x and MapaRuinas.PLAZA_SALIDAS[1].x > MapaRuinas.PLAZA.x
			and MapaRuinas.PLAZA_SALIDAS[2].y > MapaRuinas.PLAZA.y, "F2 al oeste, F3 al este y F4 al sur del centro")
	for p: Vector2 in MapaRuinas.PLAZA_SALIDAS:
		comprobar(p.distance_to(MapaRuinas.PLAZA) < 7.6, "el puesto en %s queda a ≥ 0,4 m del borde de la plaza" % p)
		comprobar(p.distance_to(MapaRuinas.PLAZA) > 6.0, "el puesto en %s está en la boca de la salida, no en el centro" % p)
		for pilar: Vector2 in MapaRuinas.PILARES:
			comprobar(p.distance_to(pilar) > 1.2, "el puesto en %s no se solapa con el pilar %s" % [p, pilar])
	comprobar(MapaRuinas.PLAZA_TRIGGER_X.x < MapaRuinas.PLAZA_TRIGGER_X.y, "el trigger tiene sentido")
	comprobar(MapaRuinas.zona_en(Vector2(34, MapaRuinas.PLAZA_TRIGGER_Z)) == &"t2_plaza", "el trigger cae en la plaza")


## Estatuas, vasijas y llamitas de los desvíos (tarea t2-desvios-estatuas), todo dentro de lo pisable.
func prueba_desvios() -> void:
	iguales(MapaRuinas.ESTATUAS.size(), 5, "cinco estatuas")
	iguales(MapaRuinas.ESTATUAS.map(func(e: Array) -> bool: return e[1]), [true, true, true, true, false],
			"se observan E1 a E4; E5, no")
	for e: Array in MapaRuinas.ESTATUAS:
		comprobar(MapaRuinas.transitable(e[0]) > 0.0, "la estatua de %s está en lo pisable" % e[0])
	iguales(MapaRuinas.VASIJAS.size(), 11, "once vasijas")
	var monedas := 0
	for v: Array in MapaRuinas.VASIJAS:
		monedas += v[1] as int
		var s := MapaRuinas.transitable(v[0])
		comprobar(s > 0.15, "la vasija de %s está en lo pisable" % v[0], "distancia al borde %.2f" % s)
	iguales(monedas, 20, "veinte monedas en total (doce del atrio y los desvíos, ocho de la repisa)")
	iguales(MapaRuinas.LLAMITAS.size(), 2, "dos llamitas")
	for p in MapaRuinas.LLAMITAS:
		comprobar(MapaRuinas.transitable(p) > 0.0, "la llamita de %s está en lo pisable" % p)


## Arqueros de ⑧–⑬ (t2-arqueros): cada puesto en su zona y en lo pisable (A1–A3 y G2, en la galería; G1, en la
## escalinata; E1 y E2, en la repisa; S1, en el patio), con la altura de su suelo.
func prueba_puestos_de_los_arqueros() -> void:
	var arquero: Array[Vector2] = [MapaRuinas.REPISA_E1, MapaRuinas.REPISA_E2, MapaRuinas.PRESAGIO_ORIGEN, MapaRuinas.PATIO_S1]
	for p: Vector2 in arquero:
		iguales(MapaRuinas.zona_en(p), &"t2_arquero", "%s es de la zona del arquero" % p)
		comprobar(MapaRuinas.transitable(p) > 0.5, "%s es pisable" % p)
	casi(MapaRuinas.altura(MapaRuinas.REPISA_E1), 5.5, "E1 está a +5,5", 0.01)
	casi(MapaRuinas.altura(MapaRuinas.REPISA_E2), 5.5, "E2 está a +5,5", 0.01)
	var escalinata: Array[Vector2] = [MapaRuinas.ESCALINATA_G1, MapaRuinas.ESCALINATA_CENTRO]
	escalinata.append_array(MapaRuinas.ESCALINATA_RUTA_G1)

	escalinata.append(MapaRuinas.GALERIA_G2)
	for p: Vector2 in escalinata:
		iguales(MapaRuinas.zona_en(p), &"t2_escalinata", "%s es de la zona de la escalinata" % p)
		comprobar(MapaRuinas.transitable(p) > 0.5, "%s es pisable" % p)
	iguales(MapaRuinas.forma_en(MapaRuinas.GALERIA_G2)[0], &"galeria", "G2 está en la galería")
	for p: Vector2 in MapaRuinas.PUESTOS_ARQUEROS:
		iguales(MapaRuinas.forma_en(p)[0], &"galeria", "A1–A3 están en la galería")
	iguales(MapaRuinas.forma_en(MapaRuinas.ESCALINATA_G1)[0], &"escalinata", "G1 está en la escalinata")
	# Los triggers caen sobre el suelo que recorre el caballero.
	var t_presagio := Vector2(MapaRuinas.PRESAGIO_TRIGGER_X + 0.75, (MapaRuinas.PRESAGIO_TRIGGER_Z.x + MapaRuinas.PRESAGIO_TRIGGER_Z.y) * 0.5)
	comprobar(MapaRuinas.transitable(t_presagio) > 0.5, "el trigger del presagio está en el paso")
	var t_salva := Vector2((MapaRuinas.SALVA_TRIGGER_X.x + MapaRuinas.SALVA_TRIGGER_X.y) * 0.5, MapaRuinas.SALVA_TRIGGER_Z - 0.75)
	iguales(MapaRuinas.zona_en(t_salva), &"t2_escalinata", "el trigger de la primera salva está en la zona de la escalinata")
	for p: Vector2 in MapaRuinas.PUESTOS_ARQUEROS:  # pegados al canto: no hace falta que sean pisables, sí que sean de la zona
		iguales(MapaRuinas.zona_en(p), &"t2_escalinata", "%s (arquero de la galería) es de la zona de la escalinata" % p)


# ══ de prueba_escenario ══
## La caja biselada mide lo pedido, está cerrada y todas sus caras miran hacia fuera.
func prueba_caja_biselada() -> void:
	var tam := Vector3(2.0, 0.5, 0.8)
	var m := Geometria.caja_biselada(tam, 0.06)
	var caja := m.get_aabb()
	comprobar(caja.size.is_equal_approx(tam) and caja.get_center().is_zero_approx(), "la caja biselada mide lo pedido",
			str(caja))
	_cerrada_y_hacia_fuera(m, "la caja biselada")


## La roca también: si una cara quedara del revés, se vería hueca (como pasó con la vasija).
func prueba_roca() -> void:
	for semilla: int in [1, 2, 3]:
		_cerrada_y_hacia_fuera(Geometria.roca(semilla), "la roca %d" % semilla)


## Los árboles con tronco (lo único del decorado que choca) están en rincones: a menos de 0,8 m de una esquina de su
## zona por dentro de los muros, lejos de por donde se pasa.
func prueba_arboles_en_rincones() -> void:
	for a: Array in Decorado.ARBOLES:
		var p: Vector2 = a[0]
		var cerca := INF
		for z: StringName in Nivel.ZONAS:
			var r := (Nivel.ZONAS[z] as Rect2).grow(-Decorado.GROSOR_MURO)
			for esquina: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
				cerca = minf(cerca, p.distance_to(esquina))
		comprobar(cerca < 0.8, "el árbol de %s está en un rincón" % p, "a %.2f m de la esquina más cercana" % cerca)


## Cada arista la comparten dos triángulos (malla cerrada) y cada triángulo, recorrido como lo dibuja Godot
## (sentido horario visto desde delante), tiene la cara delantera hacia fuera del centro.
func _cerrada_y_hacia_fuera(m: ArrayMesh, que: String) -> void:
	var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var aristas := {}
	var del_reves := 0
	var centro := m.get_aabb().get_center()
	for i in range(0, v.size(), 3):
		var t := [v[i], v[i + 1], v[i + 2]]
		var c := (v[i] + v[i + 1] + v[i + 2]) / 3.0
		# en sentido horario visto desde delante, este producto apunta hacia atrás: hacia dentro
		if (v[i + 1] - v[i]).cross(v[i + 2] - v[i]).dot(c - centro) > 0.0:
			del_reves += 1
		for k in 3:
			var a: Vector3 = t[k]
			var b: Vector3 = t[(k + 1) % 3]
			var clave := [_redondo(a), _redondo(b)]
			clave.sort()
			aristas[clave] = aristas.get(clave, 0) + 1
	var abiertas := 0
	for k: Array in aristas:
		if aristas[k] != 2:
			abiertas += 1
	iguales(del_reves, 0, "%s: ninguna cara del revés" % que)
	iguales(abiertas, 0, "%s: cerrada (cada arista entre dos caras)" % que)


func _redondo(p: Vector3) -> String:
	return str((p * 1000.0).round())


## Todos los modelos importados llevan el acabado (arte/importar_personaje.gd): grano, poro y relieve en cada
## material que no brilla, y los «*_vacio» sin luz. Si un .glb nuevo se importa sin «import_script/path», saldría
## liso y de plástico.
func prueba_modelos_con_acabado() -> void:
	var modelos := _glbs("res://arte/")
	comprobar(modelos.size() >= 8, "hay modelos que revisar", "%d" % modelos.size())
	for ruta in modelos:
		if ruta.begins_with("res://arte/poblado/"):  # su material lo pone KitPoblado (poblado.gdshader)
			continue
		var escena := (load(ruta) as PackedScene).instantiate()
		var lisos: Array[String] = []
		for n: Node in escena.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
				if not mat or mat.emission_enabled:
					continue
				if mat.resource_name.ends_with("_vacio"):  # hueco negro: sin luz en vez de grano
					if mat.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
						lisos.append(mat.resource_name)
				elif not (mat.albedo_texture and mat.detail_enabled and mat.normal_enabled):
					lisos.append(mat.resource_name)
		escena.free()
		comprobar(lisos.is_empty(), "%s lleva el acabado en todos sus materiales" % ruta.get_file(), ", ".join(lisos))


func _glbs(carpeta: String) -> Array[String]:
	var r: Array[String] = []
	for f in DirAccess.get_files_at(carpeta):
		if f.ends_with(".glb"):
			r.append(carpeta + f)
	for d in DirAccess.get_directories_at(carpeta):
		r.append_array(_glbs(carpeta + d + "/"))
	return r


## Interactuable (tutorial-v1): se elige el más cercano dentro de su radio que esté delante del caballero.
func prueba_elegir_interactuable() -> void:
	var r := Medidas.radio(3)
	casi(r, 1.75, "el radio de interacción es radio 3 = 1,75 m")
	var radios := PackedFloat32Array([r, r, r])
	var frente := Vector3(0, 0, 1)
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, 1.0), Vector3(0, 0, 1.5),
			Vector3(0.3, 0, 0.6)]), radios), 2, "gana el más cercano que está delante")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, -0.5), Vector3(0, 0, 1.6),
			Vector3(1.0, 0, 0)]), radios), 1, "lo de detrás y lo de al lado no cuentan, aunque estén más cerca")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 0, 1.8)]),
			PackedFloat32Array([r])), -1, "fuera del radio, nada")
	iguales(Interactuable.indice_elegido(Vector3.ZERO, frente, PackedVector3Array([Vector3(0, 1.2, 1.0)]),
			PackedFloat32Array([r])), 0, "la altura no cuenta: se mide en el suelo")


## Zonas pobladas (tarea guardar-armas): donde hay NPC no hostiles. En la demo, la aldea, la sala del trono y el poblado Rume; el
## resto de zonas y los pasillos, no. El tutorial no tiene ninguna (lo declara cada nivel, no los rectángulos de la demo).
func prueba_zonas_pobladas() -> void:
	comprobar(Nivel.es_poblada(&"aldea") and Nivel.es_poblada(&"trono") and Nivel.es_poblada(&"poblado_rume"),
			"la aldea, la sala del trono y el poblado Rume son pobladas")
	for z: StringName in [&"inicio", &"ruinas", &"arena", &""]:
		comprobar(not Nivel.es_poblada(z), "«%s» no es poblada" % z)
	var demo := Nivel.new()
	var centro_aldea := (Nivel.ZONAS[&"aldea"] as Rect2).get_center()
	var centro_ruinas := (Nivel.ZONAS[&"ruinas"] as Rect2).get_center()
	comprobar(demo.zona_poblada_en(Vector3(centro_aldea.x, 0, centro_aldea.y)), "el centro de la aldea es poblado")
	comprobar(not demo.zona_poblada_en(Vector3(centro_ruinas.x, 0, centro_ruinas.y)), "las ruinas no son pobladas")
	demo.free()
	var tutorial := NivelTutorial.new()
	comprobar(not tutorial.zona_poblada_en(Vector3(centro_aldea.x, 0, centro_aldea.y)),
			"en el tutorial nada es poblado, aunque caiga en el rectángulo de la aldea de la demo")
	tutorial.free()


# ══ Kit de poblado (tarea kit-poblado): dónde caen las composiciones en la aldea ══
func prueba_composiciones_dejan_libres_los_pasos() -> void:
	var rompibles: Array[Vector2] = [Vector2(-2.6, -21.0), Vector2(2.65, -18.3), Vector2(2.7, -27.2), Vector2(-2.5, -27.4)]
	var guardias: Array[Vector2] = [Vector2(-1.5, -17.9), Vector2(0.0, -27.2)]
	var mal: Array[String] = []
	for sitio: Array in PobladoAldea.COMPOSICIONES:
		for d: Array in ComposicionesPoblado.colocadas(sitio[0], sitio[1], sitio[2]):
			var pieza: StringName = d[0]
			var p := Vector2((d[1] as Transform3D).origin.x, (d[1] as Transform3D).origin.z)
			var planta: Vector2 = ComposicionesPoblado.PIEZAS[pieza][0]
			var radio := minf(planta.x, planta.y) / 2.0
			var quien := "%s/%s (%.1f, %.1f)" % [sitio[0], pieza, p.x, p.y]
			if not (Nivel.ZONAS[&"aldea"] as Rect2).grow(-radio).has_point(p):
				mal.append(quien + " fuera de la aldea")
			if not pieza in ComposicionesPoblado.PEQUENAS:
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(-1.5, -16.5), Vector2(0, -28.5))) < 1.2 + radio:
					mal.append(quien + " en el paso")
			if ComposicionesPoblado.PIEZAS[pieza][1] != Vector3.ZERO and p.distance_to(Nivel.POZO) < 2.5:
				mal.append(quien + " junto al pozo")
			for g: Vector2 in guardias:
				if p.distance_to(g) < 1.2:
					mal.append(quien + " en un puesto de guardia")
			for r: Vector2 in rompibles:
				if p.distance_to(r) < 1.2:
					mal.append(quien + " junto a un rompible")
			for puesto: Array in PobladoAldea.PUESTOS:
				var usada: bool = pieza in [&"tajo", &"mesa", &"banco", &"puesto_a", &"puesto_b"]
				if not usada and p.distance_to(Vector2(puesto[1], puesto[2])) < 0.6:
					mal.append("%s en el puesto %s" % [quien, puesto[0]])
	comprobar(mal.is_empty(), "poblado: las composiciones dejan libres pasos, guardias, pozo, puestos y rompibles", "; ".join(mal))
