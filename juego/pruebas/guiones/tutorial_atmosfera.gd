extends "res://pruebas/piloto/piloto.gd"
## Tutorial, fase 6a: atmósfera (CA22, lo que se puede medir). Noche con niebla volumétrica, ACES y resplandor; luna
## fría desde el noroeste con sombras; cuatro haces con el radio de los datos que iluminan la niebla; cinco luces cálidas
## que parpadean (el brasero, la más fuerte); ninguna luz blanca pura salvo las de las llamitas de esperanza;
## luciérnagas, brasas y humo; niebla sobre cada tramo del arroyo; los ambientes suenan en bucle; los pasos suenan a
## madera en el puente y a tierra fuera; al morir B el ambiente calla 2,5 s y vuelve.

var _u := MapaTutorial.PUENTE_DIR.normalized()


func inicio() -> Vector3:
	return _en(MapaTutorial.PUENTE - _u * 5.0)


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	Controles.forzado = true
	nivel.inicio.omitir()
	var atm := nivel.atmosfera
	await _esperar(0.5)
	# Entorno y luna.
	var entorno := (get_parent().get_node(^"Entorno") as WorldEnvironment).environment
	_comprobar(entorno.volumetric_fog_enabled and entorno.volumetric_fog_density > 0.0,
			"tutorial_atmosfera: niebla volumétrica")
	_comprobar(entorno.tonemap_mode == Environment.TONE_MAPPER_ACES and entorno.glow_enabled,
			"tutorial_atmosfera: ACES y resplandor")
	var luna := get_parent().get_node(^"Luna") as DirectionalLight3D
	var hacia := -luna.global_basis.z  # hacia dónde viaja la luz
	_comprobar(luna.shadow_enabled and hacia.x > 0.2 and hacia.z > 0.2 and hacia.y < -0.3,
			"tutorial_atmosfera: luna con sombras desde el noroeste", str(hacia))
	# Haces.
	var haces := get_tree().get_nodes_in_group(&"haces_luna")
	_comprobar(haces.size() == 4, "tutorial_atmosfera: cuatro haces de luna", str(haces.size()))
	for n: Node in haces:
		var h := n as SpotLight3D
		var r_suelo := tan(deg_to_rad(h.spot_angle)) * AtmosferaTutorial.ALTURA_HAZ
		_comprobar(absf(r_suelo - float(h.get_meta(&"radio"))) < 0.05 and h.light_volumetric_fog_energy > 0.0
				and h.spot_range > AtmosferaTutorial.ALTURA_HAZ,
				"tutorial_atmosfera: %s llega al suelo con su radio y se ve en la niebla" % h.name, "%.2f m" % r_suelo)
	# Luces cálidas.
	var calidas := get_tree().get_nodes_in_group(&"luces_calidas")
	_comprobar(calidas.size() == 5, "tutorial_atmosfera: cinco luces cálidas", str(calidas.size()))
	var antes := {}
	var mas_fuerte := ""
	var maxima := 0.0
	for n: Node in calidas:
		var l := n as LuzParpadeo
		antes[l] = l.light_energy
		if l.energia_base > maxima:
			maxima = l.energia_base
			mas_fuerte = l.name
	_comprobar(mas_fuerte == "Brasero", "tutorial_atmosfera: el brasero es la luz cálida más fuerte", mas_fuerte)
	# Parpadean: en 1 s su energía recorre al menos un 5 % de la base (muestreada cada 0,1 s).
	var minimo := antes.duplicate()
	var maximo := antes.duplicate()
	for i in 10:
		await _esperar(0.1)
		for n: Node in calidas:
			var e := (n as LuzParpadeo).light_energy
			minimo[n] = minf(minimo[n], e)
			maximo[n] = maxf(maximo[n], e)
	var quietas: Array[String] = []
	for n: Node in calidas:
		if float(maximo[n]) - float(minimo[n]) < 0.05 * (n as LuzParpadeo).energia_base:
			quietas.append(n.name)
	_comprobar(quietas.is_empty(), "tutorial_atmosfera: las cinco parpadean", "quietas: %s" % [quietas])
	# Blanco puro solo en las llamitas (CA22).
	var blancas: Array[String] = []
	for n: Node in get_tree().root.find_children("*", "Light3D", true, false):
		var l := n as Light3D
		if l.visible and l.light_color.s < 0.15 and not _en_llamita(l):
			blancas.append(str(get_parent().get_path_to(l)))
	_comprobar(blancas.is_empty(), "tutorial_atmosfera: ninguna luz blanca salvo las llamitas (CA22)", str(blancas))
	# Partículas y niebla.
	var luciernagas := get_tree().get_nodes_in_group(&"luciernagas")
	_comprobar(luciernagas.size() == 5, "tutorial_atmosfera: cinco nubes de luciérnagas", str(luciernagas.size()))
	var brasas := atm.get_node_or_null(^"Brasas") as GPUParticles3D
	var humo := atm.get_node_or_null(^"Humo") as GPUParticles3D
	_comprobar(brasas != null and brasas.emitting and humo != null and humo.emitting,
			"tutorial_atmosfera: brasas y humo en la hoguera")
	var fuego := atm.get_node_or_null(^"Fuego") as GPUParticles3D
	var hoguera := atm.get_node_or_null(^"LucesCalidas/Hoguera") as LuzParpadeo
	_comprobar(fuego != null and fuego.emitting and fuego.draw_pass_1.surface_get_material(0) != null
			and (fuego.draw_pass_1.surface_get_material(0) as BaseMaterial3D).blend_mode == BaseMaterial3D.BLEND_MODE_ADD,
			"tutorial_atmosfera: la hoguera tiene llamas (partículas de fuego)")
	_comprobar(hoguera != null and hoguera.shadow_enabled and hoguera.omni_range >= 9.0
			and hoguera.light_color.g < hoguera.light_color.r * 0.45,
			"tutorial_atmosfera: la hoguera alumbra el campamento con luz rojiza y sombras",
			"%s, %.1f m" % [hoguera.light_color if hoguera else Color(), hoguera.omni_range if hoguera else 0.0])
	var rastro := get_tree().get_nodes_in_group(&"rastro_salida")
	_comprobar(rastro.size() == MapaTutorial.RASTRO_SALIDA.size(),
			"tutorial_atmosfera: rastro de luciérnagas hacia la salida del campamento", str(rastro.size()))
	# Luna que acompaña: sobre el caballero (desde el noroeste), apuntando a sus pies.
	var luna_j := get_tree().get_first_node_in_group(&"luna_jugador") as SpotLight3D
	var al_pie := false
	if luna_j:
		var a_pies := (jugador.global_position - luna_j.global_position).normalized()
		al_pie = a_pies.dot(-luna_j.global_basis.z) > 0.99 and luna_j.global_position.y > jugador.global_position.y + 8.0
	_comprobar(al_pie and luna_j.light_color.s >= 0.15, "tutorial_atmosfera: un foco pálido de luna sigue al caballero")
	# El carro (⑤) se ve: su malla de tablas (madera clara) en lugar de la caja oscura, con la colisión de siempre.
	var carro := nivel.campamento.get_node_or_null(^"Objetos/Carro") as Node3D
	var tablas := carro.get_node_or_null(^"Carro/Tablas") as MeshInstance3D if carro else null
	_comprobar(tablas != null and tablas.is_visible_in_tree() and not (carro.get_node(^"Caja") as Node3D).visible
			and carro.get_node_or_null(^"CajaColision") != null
			and Color((tablas.material_override as ShaderMaterial).get_shader_parameter(&"claro")).get_luminance() > 0.3,  # madera_decorado
			"tutorial_atmosfera: el carro se ve (malla clara) y conserva su colisión")
	var tramos := get_tree().get_nodes_in_group(&"niebla_arroyo")
	var sobre_el_agua := 0
	for n: Node in tramos:
		var p := (n as Node3D).global_position
		if MapaTutorial.distancia_polilinea(Vector2(p.x, p.z), MapaTutorial.ARROYO) < 0.5:
			sobre_el_agua += 1
	_comprobar(tramos.size() == MapaTutorial.ARROYO.size() - 1 and sobre_el_agua == tramos.size(),
			"tutorial_atmosfera: niebla sobre cada tramo del arroyo", "%d/%d" % [sobre_el_agua, tramos.size()])
	# Ambientes.
	var suenan := 0
	for e in atm.emisores:
		if e.playing and e.stream != null:
			suenan += 1
	_comprobar(atm.emisores.size() >= 9 and suenan == atm.emisores.size(),
			"tutorial_atmosfera: los ambientes suenan en bucle", "%d/%d" % [suenan, atm.emisores.size()])
	# Pasos: tierra antes del puente, madera encima.
	var pasos := jugador.pasos  # (tarea pasos: los hace sonar el caballero, con los pies de la animación)
	# Trotando suena un paso por metro (tarea pasos: con los pies, no cada 0,62 m): primero se aleja del puente para
	# tener unos 6 m de camino.
	await _ir_a(_en(MapaTutorial.PUENTE - _u * 6.5), 0.3, 4.0)
	await _ir_a(_en(MapaTutorial.PUENTE - _u * 2.8), 0.3, 4.0)
	var tierra := int(pasos.cuantos[&"tierra"])
	_comprobar(tierra >= 2, "tutorial_atmosfera: pasos de tierra al andar por el camino", "%s en %s, suelo %s" % [pasos.cuantos, jugador.global_position, jugador.is_on_floor()])
	await _ir_a(_en(MapaTutorial.PUENTE + _u * 1.8), 0.3, 4.0)
	_comprobar(int(pasos.cuantos[&"madera"]) >= 3, "tutorial_atmosfera: pasos de madera en el puente",
			str(pasos.cuantos))
	# Silencio al morir B.
	nivel.ruinas.b_murio.emit()
	await _esperar(0.6)
	_comprobar(atm.silenciado and _bajados(atm) == atm.emisores.size(),
			"tutorial_atmosfera: al morir B el ambiente calla", str(_bajados(atm)))
	await _esperar(1.8)
	_comprobar(atm.silenciado, "tutorial_atmosfera: sigue callado a los 2,4 s")
	await _esperar(2.4)
	_comprobar(not atm.silenciado and _bajados(atm) == 0, "tutorial_atmosfera: y vuelve")
	_terminar()


func _en_llamita(n: Node) -> bool:
	while n:
		if n is LlamaEsperanza or n.name == &"Reclamo":  # la llamita que se ve bajo los tablones del tramo 5
			return true
		n = n.get_parent()
	return false


## Cuántos emisores están al menos 20 dB por debajo de su volumen normal.
func _bajados(atm: AtmosferaTutorial) -> int:
	var c := 0
	for e in atm.emisores:
		if e.volume_db < float(e.get_meta(&"base_db")) - 20.0:
			c += 1
	return c
