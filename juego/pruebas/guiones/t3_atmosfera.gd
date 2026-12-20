extends "res://pruebas/piloto/piloto_camara.gd"
## La noche de la cámara de la llama (tarea t3-atmosfera): los muros de 5 m son del kit (sin cajas) con sus cinco grabados y la
## misma colisión; a lo sumo dos luces con sombra (la luna; el SPEC admitía un brasero, recortado por rendimiento); la pila late y se apaga con su llama; los emisores
## con nombre existen (el cántico, mudo) y `callar_ambiente()` los calla; al caer el jefe los braseros bajan a un naranja débil
## y vuelven en el reinicio; el haz de la salida se enciende al apagarse el sello. Con --capturas, una foto por beat y de cada
## fase (arte/previews/tutorial_03/).

var _tramo: TramoCamara
var _atm: AtmosferaCamara


func limite_s() -> float:
	return 200.0


func _luces_con_sombra() -> Array[Node]:
	var salida: Array[Node] = []
	for n: Node in _tramo.find_children("*", "Light3D", true, false):
		if (n as Light3D).shadow_enabled:
			salida.append(n)
	return salida


func _estructura() -> void:
	var cajas := 0
	for n: Node in _tramo.find_children("Muro*Malla", "MeshInstance3D", true, false):
		if String(n.name).begins_with("Muro0_") or String(n.name).begins_with("Muro1_"):
			cajas += 1
	_comprobar(cajas == 0, "t3_atmosfera: los muros de 5 m no llevan caja visible", "%d cajas" % cajas)
	var grabados: Array[Node] = []
	for g: Array in DecoradoCamara.GRABADOS:
		var nodo := _tramo.find_child(String(g[0]), true, false)
		if nodo:
			grabados.append(nodo)
	_comprobar(grabados.size() == 5, "t3_atmosfera: los cinco grabados, colgados de sus muros", "%d" % grabados.size())
	for g: Node in grabados:
		_comprobar(g.get_parent().name == &"Hueco", "t3_atmosfera: %s cuelga del Hueco de su muro" % g.name)
	var monumentales := 0
	for n: Node in _tramo.get_children():
		if String(n.name).begins_with("MuroMonumental") or String(n.name).begins_with("ContrafuerteMonumental"):
			monumentales += 1
	_comprobar(monumentales == DecoradoCamara.MONUMENTALES.size(), "t3_atmosfera: las piezas monumentales están puestas", "%d" % monumentales)
	for nombre: String in ["PilaRitual", "CirculoRitual", "MediaColumna"]:
		_comprobar(_tramo.get_node_or_null(nombre) != null, "t3_atmosfera: %s del kit" % nombre)
	var solidos := _tramo.objetos_solidos()
	var con_muro := false
	for s: Array in solidos:
		con_muro = con_muro or String(s[0]).begins_with("Muro0_")
	_comprobar(con_muro, "t3_atmosfera: la colisión de los muros sigue registrada")
	# La colisión: no se puede atravesar el muro oeste.
	var cuerpos := _tramo.get_node(^"Muros").get_child_count()
	_comprobar(cuerpos > 20, "t3_atmosfera: las cajas de colisión siguen", "%d" % cuerpos)


func _vegetacion() -> void:
	var v := _tramo.get_node_or_null(^"Vegetacion")
	_comprobar(v != null, "t3_atmosfera: hay vegetación en la cámara")
	if not v:
		return
	var esperadas := {"Raices": 0, "Hiedra": 0, "Losas": (MapaCamaraAtmosfera.LOSAS + MapaCamaraAtmosfera.LOSAS_PASILLO).size(),
			"Derrumbe": (MapaCamaraAtmosfera.DERRUMBE + MapaCamaraAtmosfera.SILLARES_PASILLO).size(), "Musgo": MapaCamaraAtmosfera.MUSGO_PASILLO.size()}
	for r: Array in MapaCamaraAtmosfera.RAICES + MapaCamaraAtmosfera.RAICES_PASILLO:
		esperadas["Raices"] += (r[1] as Array).size() - 1
	for h: Array in MapaCamaraAtmosfera.HIEDRA + MapaCamaraAtmosfera.HIEDRA_PASILLO:
		esperadas["Hiedra"] += int(h[4])
	for nombre: String in esperadas:
		var mm := v.get_node_or_null(NodePath(nombre)) as MultiMeshInstance3D
		_comprobar(mm != null and mm.multimesh.instance_count == esperadas[nombre], "t3_atmosfera: %s (%d copias)" % [nombre, esperadas[nombre]],
				"%d" % (mm.multimesh.instance_count if mm else -1))
	_comprobar(v.find_children("*", "CollisionObject3D", true, false).is_empty(), "t3_atmosfera: la vegetación no tiene colisión")


func _luz() -> void:
	var con_sombra := _luces_con_sombra()
	_comprobar(con_sombra.size() <= 2 and _atm.haz_pila.shadow_enabled, "t3_atmosfera: sombras solo en la luna y como mucho un brasero",
			"%d: %s" % [con_sombra.size(), con_sombra.map(func(n: Node) -> String: return n.name)])
	for i in 4:
		_comprobar(_tramo.find_child("LuzBrasero%d" % (i + 1), true, false) is LuzParpadeo, "t3_atmosfera: LuzBrasero%d" % (i + 1))
	_comprobar(_tramo.find_child("LuzAntorcha", true, false) != null, "t3_atmosfera: la antorcha del recodo tiene luz")
	_comprobar(not _atm.haz_salida.visible, "t3_atmosfera: el haz de la salida, apagado hasta ⑩")


func _pila() -> void:
	_comprobar(_atm.llama_pila.visible and _atm.luz_pila.visible and _atm.motas.emitting, "t3_atmosfera: la pila, encendida al empezar")
	_atm.llama_pila.visible = false
	await _esperar(0.8)
	_comprobar(not _atm.luz_pila.visible and not _atm.luz_escalinata.visible and not _atm.motas.emitting,
			"t3_atmosfera: apagada la llama, se apagan su luz, su resplandor de la escalinata y sus motas")
	_atm.llama_pila.visible = true
	await _esperar(0.8)
	_comprobar(_atm.luz_pila.visible and _atm.luz_escalinata.visible and _atm.motas.emitting, "t3_atmosfera: encendida la llama, vuelven")


func _sonido() -> void:
	var s := _atm.get_node(^"Sonido")
	for n: String in ["BrasasBrasero1", "BrasasBrasero2", "BrasasBrasero3", "BrasasBrasero4", "BrasasAntorcha", "VientoArco", "CantoRitual"]:
		_comprobar(s.get_node_or_null(n) != null, "t3_atmosfera: emisor %s" % n)
	var canto := s.get_node(^"CantoRitual") as AudioStreamPlayer3D
	_comprobar(canto != null and canto.stream == null, "t3_atmosfera: el cántico, sin grabación todavía")
	_comprobar(_atm.emisores.size() > 0, "t3_atmosfera: hay ambientes en bucle", "%d" % _atm.emisores.size())


func guion() -> void:
	await _preparar()
	_tramo = nivel.camara
	_atm = _tramo.atmosfera
	_estructura()
	_vegetacion()
	_luz()
	_sonido()
	await _pila()
	# Del pasillo al umbral, con una foto por beat.
	_colocar(_mundo(Vector2(8, 43)))
	await _esperar(0.6)
	await _foto("b01_pasillo")
	await _andar_local(Vector2(20, 36.6), 14.0)
	await _esperar(0.6)
	await _foto("b02_escalinata")
	await _andar_local(Vector2(21.4, 25.6), 8.0)
	await _foto("b03_umbral")
	# ④ El ritual y la fase 1.
	await _andar_local(Vector2(20, 24.2), 10.0)
	await _esperar(2.5)
	await _foto("b04_ritual")
	await _hasta_estado(CombateMagoNegro.Estado.FASE1, 12.0)
	_comprobar(not _atm.llama_pila.visible and not _atm.luz_pila.visible, "t3_atmosfera: tras ④ la pila queda a oscuras")
	jugador.invulnerable_guion = true
	await _esperar(1.0)
	await _foto("b05_fase1")
	# Fase 2, 3 y 4.
	await _cruzar_a(2)
	await _hasta_estado(CombateMagoNegro.Estado.FASE2, 6.0)
	await _esperar(1.5)
	await _foto("b06_fase2")
	await _cruzar_a(3)
	await _hasta_estado(CombateMagoNegro.Estado.FASE3, 6.0)
	await _esperar(1.5)
	await _foto("b07_fase3")
	await _cruzar_a(4)
	await _hasta_estado(CombateMagoNegro.Estado.FASE4, 8.0)
	await _esperar(1.5)
	await _foto("b08_fase4")
	# Derrota: braseros bajos, ambiente callado, y el haz de la salida cuando se apaga el sello.
	var mago := combate.mago
	mago.fases.restaurar(1)
	mago.vida = 1
	await _hasta(func() -> bool: return not mago.invulnerable and not mago.en_vuelo, 8.0)
	await _golpear_al_mago(1)
	await _hasta_estado(CombateMagoNegro.Estado.DERROTA, 4.0)
	await _esperar(0.3)
	_comprobar(_atm.silenciado, "t3_atmosfera: al caer el jefe, el ambiente se calla")
	await _esperar(3.0)
	await _foto("b09_derrota")
	var bajos := combate.vuelo.braseros.bajo
	for i in combate.vuelo.braseros.luces.size():
		var l := combate.vuelo.braseros.luces[i]
		var reposo: float = MapaCamaraAtmosfera.FUEGOS[i][3]
		bajos = bajos and absf(l.energia_base - reposo * MapaCamaraAtmosfera.ENERGIA_BAJA) < 0.05
	_comprobar(bajos, "t3_atmosfera: y los braseros bajan a un naranja débil")
	_comprobar(_atm.llama_pila.visible and _atm.luz_pila.visible and _atm.motas.emitting, "t3_atmosfera: la llama vuelve a la pila (⑨) y con ella su luz y sus motas")
	_comprobar(not combate.vuelo.braseros.violeta, "t3_atmosfera: sin violeta al final")
	_tramo.sello_salida.apagar(0.1)
	await _esperar(0.6)
	_comprobar(_atm.haz_salida.visible, "t3_atmosfera: al apagarse el sello de salida, se enciende su haz de luna")
	_colocar(_mundo(Vector2(20, 9.0)))
	await _esperar(0.8)
	await _foto("b10_salida")
	_terminar()
