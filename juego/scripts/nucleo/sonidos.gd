extends Node
## Sonidos del juego por EVENTO (autoload «Sonidos»). Quien quiere sonar llama a:
##     Sonidos.reproducir(&"espadazo", global_position)
##
## De dónde sale cada sonido:
##   1. Si hay archivos en  res://audio/<evento>/  (.wav, .ogg o .mp3), elige uno al azar en cada disparo
##      (varias tomas por evento = menos repetitivo) con una pequeña variación de tono.
##   2. Si la carpeta está vacía, usa un sonido PROVISIONAL sintetizado aquí mismo (ruido y senos), para que
##      el juego ya tenga respuesta sonora. Son marcadores de posición, no sonido final.
## Ver juego/audio/LEEME.md: qué archivo poner en cada carpeta y cómo sacarlo del paquete Sonniss GDC 2026.
##
## Volumen por distancia: la cámara isométrica está lejos y es ortográfica, así que no se usa audio 3D;
## se atenúa según la distancia al caballero (quien escucha es él).

const CARPETA := "res://audio"
const EXTENSIONES := ["wav", "ogg", "mp3"]
const VOCES := 16  ## sonidos simultáneos como máximo

## Evento → descripción (para la documentación y para buscar en el paquete) y volumen base en dB.
const EVENTOS := {
	&"espadazo": ["La espada corta el aire (swish/whoosh corto)", -4.0],
	&"impacto": ["Golpe que hiere: carne/hueso con armadura (hit, punch, body impact)", -2.0],
	&"bloqueo_espada": ["Espada contra escudo: metal y madera (sword block, shield hit, clang)", -3.0],
	&"bloqueo_flecha": ["Flecha que rebota o se clava en un escudo (arrow hit shield, wood knock)", -4.0],
	&"flecha_impacta": ["Flecha que se clava en cuerpo, suelo o piedra (arrow impact, thud)", -4.0],
	&"esqueleto_herido": ["Huesos que crujen al recibir un golpe (bone crack, skeleton hit)", -3.0],
	&"esqueleto_muere": ["Esqueleto que se desmorona (bones collapse, rattle)", -2.0],
	&"esqueleto_dispara": ["Cuerda de arco que suelta una flecha (bow release, twang)", -5.0],
	&"fuego_lanzar": ["Bola de fuego que sale del bastón (fireball cast, whoosh fire)", -4.0],
	&"fuego_devuelto": ["Bola de fuego devuelta con el escudo: golpe de escudo y rugido de fuego que se aleja (fire whoosh, shield deflect)", 0.0],
	&"fuego_explota": ["Explosión pequeña de fuego (fire burst, small explosion)", -3.0],
	&"fuego_fallo": ["Hechizo sin maná: chisporroteo que se apaga (fizzle, sizzle)", -8.0],
	&"aldeano_reverencia": ["Aldeano que saluda con respeto: «hum» grave, boca cerrada (male hum, low murmur)", -4.0],
	&"aldeano_susto": ["Aldeano asustado: «uoooh» grave que cae (male gasp, scared oh, low voice)", -3.0],
	&"aldeano_herido": ["Aldeano que recibe un golpe: quejido corto (male grunt, pain short)", -3.0],
	&"aldeano_muere": ["Aldeano que cae: quejido largo que se apaga (male death groan)", -3.0],
	&"despertar_respira": ["El caballero respira hondo y con dificultad al despertar: soplo lento y ronco, de pecho (heavy breath, labored inhale exhale, male)", -9.0],
	&"despertar_quejido": ["El caballero se queja al incorporarse, herido: «ugh» grave y contenido, boca casi cerrada (male pained groan low, effort grunt)", -6.0],
	&"armas_recoger": ["Recoger espada y escudo: metal que se ajusta y roce de cuero (sword equip, armor pickup)", -4.0],
	&"esperanza": ["Recoger una llamita de esperanza: tintineo suave y cálido (chime, soft bell, magic pickup)", -6.0],
	&"esperanza_recuperada": ["Recuperar el montón de esperanza perdido al morir: alivio, acorde cálido y descendente, suave, sin tintineo agudo (relief chime, warm soft descending chord, gentle restore)", -5.0],
	&"moneda": ["Recoger una moneda de oro: tintineo metálico agudo y corto (coin pickup, small metal clink)", -8.0],
	&"golpe_escudos": ["Tres esqueletos golpean sus escudos con la espada a la vez (swords banging shields, war drum)", -1.0],
	&"marcha_huesos": ["Pasos de esqueletos marchando al unísono (bone footsteps marching)", -8.0],
	&"arco_tensa": ["Cuatro arcos tensándose: crujido de madera y cuerda (bow draw, creaking wood)", -4.0],
	&"aviso_ataque": ["Un esqueleto prepara el tajo: crujido seco y silbido grave (bone creak, low whoosh, warning)", -3.0],
	&"parry_esqueleto": ["Un esqueleto desvía la espada del caballero con el escudo: choque metálico seco y agudo (parry, sword deflect, sharp metal clash)", -1.0],
	&"aturdido": ["El caballero queda aturdido: zumbido breve y tintineo que da vueltas (stun, dizzy, short ringing)", -6.0],
	&"huesos": ["Huesos que se mueven y entrechocan: un esqueleto que se alza o camina (bones rattle, skeleton rise)", -3.0],
	&"tabas": ["Huesecillos que caen y chocan sobre tierra: dos esqueletos jugando a las tabas (knucklebones, small bones dice)", -10.0],
	&"cuerno_vigia": ["Cuerno de alarma, un toque largo y grave (war horn, alarm call, low)", -2.0],
	# Ambiente del tutorial (F6). Los cuatro primeros suenan en bucle desde un emisor 3D (reproducir_bucle).
	&"grillos": ["Grillos de noche, continuo (crickets night ambience loop)", -14.0],
	&"viento": ["Viento suave entre las hojas, continuo (wind leaves forest loop)", -16.0],
	&"brasas": ["Brasas que crepitan, continuo (embers crackle, campfire low loop)", -10.0],
	&"arroyo": ["Arroyo que corre, continuo (stream, creek water loop)", -12.0],
	&"buho": ["Un búho ulula a lo lejos (owl hoot)", -10.0],
	&"pasos_tierra": ["Paso sobre tierra y hojas (footstep dirt, forest floor)", -14.0],
	&"pasos_madera": ["Paso sobre tablas de madera (footstep wood plank)", -12.0],
	&"pasos_piedra": ["Paso sobre losas de piedra (footstep stone)", -13.0],
	&"aterrizaje_tierra": ["Caída sobre tierra: golpe sordo y polvo (body fall dirt, landing thud)", -8.0],
	&"aterrizaje_madera": ["Caída sobre tablas: golpe hueco de madera (landing wood plank, thump)", -7.0],
	&"aterrizaje_piedra": ["Caída sobre piedra: golpe seco con roce de armadura (landing stone, armor thud)", -7.0],
	&"curar": ["Curarse con esperanza: campanilla grave y cálida con un soplo suave (heal, warm chime, magic restore)", -5.0],
	&"atuendo_cambio": ["Cambio rápido de atuendo: soplo suave con un tintineo cálido y corto (quick outfit change, soft whoosh, warm chime)", -7.0],
	&"sollozo": ["Un niño que solloza bajito, con pausas, en bucle (child sobbing quietly, soft weeping, loop)", -4.0],
	&"curar_no": ["No se puede curar (vida llena o sin esperanza): toc sordo y corto (dull knock, ui deny)", -8.0],
	&"guardar_armas": ["Guardar las armas a la espalda: roce de cuero y golpe sordo (sheath, holster)", -6.0],
	&"sacar_armas": ["Sacar las armas: raspado metálico corto y brillante (sword draw)", -6.0],
	&"parry_fallido": ["Parry fallido (toque antes de tiempo): tac seco y apagado del escudo, madera y metal amortiguados (shield tap, dull wood knock, muted)", -8.0],
	# Memorial (tarea mecanica-memorial). memorial_candil suena en bucle junto al túmulo (reproducir_bucle).
	&"memorial_piedras": ["Formar el memorial, en negro: piedras que se apilan, golpes secos y roces (stones stacking, rock place, gravel)", -5.0],
	&"memorial_acorde": ["Vuelve la imagen ante el memorial recién formado: acorde suave, grave y cálido (soft warm chord, low pad, solemn)", -7.0],
	&"memorial_descanso": ["Descansar en el memorial: acorde corto y cálido (short warm chord, rest, soft chime low)", -8.0],
	&"memorial_candil": ["Candil del memorial: llama pequeña que chisporrotea muy suave, continuo (small flame, candle crackle loop)", -18.0],
	&"zona_nueva": ["Entrar en una zona con nombre, a la vez que su rótulo: un «shooon» grave y largo, barrido de aire que se abre en campana profunda con cola (area reveal, deep whoosh, low gong, boom reverb tail)", -5.0],
	&"esqueleto_alerta": ["Un esqueleto te descubre: chasquido seco de huesos y silbido corto que sube (bone snap, alert sting, rattle)", -3.0],
	&"esqueleto_vigia": ["El vigía va a girarse: crujido suave de huesos (bone creak soft, neck crack)", -8.0],
	&"golpe_furtivo": ["Golpe crítico por sorpresa: impacto muy grave y contundente, crujido de huesos y un «shing» metálico brillante (critical hit, heavy impact, bone crunch, sword ring, backstab)", 3.0],
	&"cristal_zumbido": ["Cristal drazgo que zumba, continuo y grave con un brillo agudo (crystal hum loop, low resonant drone)", -14.0],
	&"cristal_rompe": ["Un cristal drazgo estalla: cristal que revienta y cae en esquirlas, con un fogonazo grave (crystal shatter, glass burst, magic break)", -3.0],
	&"cristal_surge": ["Un cristal drazgo resurge de la pila: acorde cristalino suave que sube, con un soplo (crystal rise, soft magic swell, glass chime)", -6.0],
	&"onda_cristal": ["Onda de luz cobalto que corre por el suelo tras estallar el cristal: soplo largo y suave, sin explosión (soft magic wave whoosh)", -9.0],
	&"zumbido_arcano": ["Zumbido de la vista arcana: coral etéreo, aireado y agudo, con algo de viento; otro timbre que el del cristal (ethereal choir pad, ghostly hum, airy drone loop)", -16.0],
	&"arcano_aparece": ["Lo arcano se materializa: soplo luminoso que sube (magic shimmer in)", -8.0],
	&"arcano_desaparece": ["Lo arcano se esfuma: el mismo soplo luminoso, al revés (reverse shimmer)", -8.0],
	&"zarza_arde": ["Una zarza seca prende: fogonazo y crepitar de ramas (dry bush ignite, fire crackle)", -5.0],
	&"tablon_cruje": ["Tabla podrida que cruje al pisarla (old wood creak step)", -10.0],
	&"tablon_rompe": ["Suelo de tablas podridas que cede: madera que se parte y cae (wood floor collapse, planks break)", -2.0],
	&"arcano_niega": ["Cambiar de atuendo sobre suelo arcano: chisporroteo apagado y corto (magic fizzle, spell fail soft)", -7.0],
	&"hilo_luz": ["Hilo de luz cobalto de la sala del sello: zumbido fino que viaja, muy bajo, continuo (thin energy beam loop)", -22.0],
	&"hilo_recoge": ["Un hilo de luz se recoge hacia la puerta: latigazo de luz hacia dentro (energy snap back, reverse zap)", -6.0],
	&"sello_mitad_apaga": ["Se apaga media marca del sello: un acorde que pierde una nota (magic seal break, chime fade)", -6.0],
	&"sello_deshace": ["El sello entero se deshace en motas: un acorde que se abre y se disuelve (chime dissolve, magic seal release)", -3.0],
	&"puerta_estremece": ["La puerta grande cede 5 cm: piedra que cruje y polvo que cae (stone creak short, dust fall)", -4.0],
	&"puerta_grande_hunde": ["La losa grande se hunde: retumbo grave continuo y piedra que rechina contra piedra (heavy stone door slide, rumble long, stone grind)", -6.0],
	&"tronco_rueda": ["Un tronco que rueda cuesta abajo: retumbo grave de madera sobre tierra, continuo (log rolling loop, wooden rumble)", -5.0],
	&"tronco_astillas": ["El tronco se deshace: madera que se parte en astillas (wood splinter, log break)", -5.0],
	&"cuna_golpe": ["La cuña del tronco recibe un golpe: taco de madera que cede (wood knock, wedge hit)", -4.0],
	&"empezar_partida": ["Elegir en el menú de inicio y empezar: campanada muy grave y solemne con cola larga (deep bell toll, dark gong, boom with long tail)", -5.0],
	&"menu_mover": ["Pasar de una opción a otra en el menú de inicio: «tic» muy corto y discreto (ui tick, soft click, menu move)", -10.0],
}
## Eventos que se oyen en bucle (ambientes): con reproducir_bucle, no con reproducir.
const BUCLES: Array[StringName] = [&"grillos", &"viento", &"brasas", &"arroyo", &"memorial_candil", &"cristal_zumbido", &"zumbido_arcano", &"hilo_luz", &"puerta_grande_hunde", &"tronco_rueda"]

signal reproducido(evento: StringName)  ## cada sonido que suena (lo escuchan las pruebas)

var _bancos := {}  ## evento → Array[AudioStream]
var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _saliendo := false  ## cerrando el juego: ya no se aceptan sonidos nuevos
var _bucles: Array[AudioStreamPlayer3D] = []  ## emisores en bucle vivos (para cortarlos al cerrar)
## Copias en bucle de los sonidos (solo las tiene su emisor y, mientras suena, el servidor de audio). Al cerrar se
## espera a que se liberen: si se cierra antes de que el hilo de audio suelte la reproducción, Godot avisa de fuga.
var _copias_bucle: Array[WeakRef] = []


func _ready() -> void:
	for i in VOCES:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voces.append(v)
	for evento: StringName in EVENTOS:
		var lista: Array[AudioStream] = []
		var dir := "%s/%s" % [CARPETA, evento]
		for archivo in ResourceLoader.list_directory(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
			if archivo.get_extension().to_lower() in EXTENSIONES:
				var s := load(dir.path_join(archivo)) as AudioStream
				if s:
					lista.append(s)
		if lista.is_empty():
			lista.append(_provisional(evento))
		_bancos[evento] = lista


## Corta todo lo que esté sonando. Hay que llamarlo un fotograma ANTES de cerrar el juego: un sonido a medias al
## salir deja su reproducción viva más allá del recuento de fugas de Godot (lo cazó la batería:
## «AudioStreamPlaybackWAV leaked»). Cortarlo en _exit_tree, ya cerrando, hacía caer el proceso.
func callar() -> void:
	for v in _voces:
		v.stop()
	for b in _bucles:
		if is_instance_valid(b):
			b.stop()
			b.stream = null
	_bucles.clear()


## Cierra el juego con orden:
##   1. pausa el juego y deja de aceptar sonidos (antes, en la espera, un esqueleto o un mago lanzaba uno nuevo
##      que quedaba a medias: fuga intermitente en la batería);
##   2. corta y suelta lo que suena;
##   3. descarga la escena con el motor aún entero (si se deja para el apagado, Godot la libera cuando algunos
##      de sus servidores ya no están: cierre brusco ocasional);
##   4. espera a que el hilo de audio suelte las copias en bucle (unos fotogramas; como mucho 2 s: con una espera
##      fija, a veces cerraba antes y Godot avisaba de 20 objetos fugados), da unas centésimas más y cierra.
func salir(codigo := 0) -> void:
	_saliendo = true
	var arbol := get_tree()
	arbol.paused = true
	callar()
	for v in _voces:
		v.stream = null
	print_verbose("salir: descargo la escena")
	arbol.unload_current_scene()
	print_verbose("salir: escena descargada")
	await arbol.process_frame
	await arbol.process_frame
	print_verbose("salir: dos fotogramas")
	var limite := Time.get_ticks_msec() + 2000
	while _copias_bucle.any(func(w: WeakRef) -> bool: return w.get_ref() != null) and Time.get_ticks_msec() < limite:
		await arbol.process_frame
	print_verbose("salir: bucles soltados (quedaban %d ms de margen)" % (limite - Time.get_ticks_msec()))
	# Por reloj del PC: el hilo de audio va en tiempo real aunque el juego vaya con reloj simulado (pruebas).
	var margen := Time.get_ticks_msec() + 150
	while Time.get_ticks_msec() < margen:
		await arbol.process_frame
	print_verbose("salir: quit")
	arbol.quit(codigo)


## Toca el sonido del evento. pos: dónde ocurre (para atenuar con la distancia); null = a todo volumen.
func reproducir(evento: StringName, pos: Variant = null, volumen_db := 0.0) -> void:
	if _saliendo:
		return
	var lista: Array = _bancos.get(evento, [])
	if lista.is_empty():
		push_warning("Sonidos: evento desconocido %s" % evento)
		return
	reproducido.emit(evento)
	var v := _voces[_siguiente]
	_siguiente = (_siguiente + 1) % VOCES
	v.stream = lista.pick_random()
	v.pitch_scale = randf_range(0.93, 1.07)
	var db: float = EVENTOS[evento][1] + volumen_db
	if pos is Vector3:
		var oyente := get_tree().get_first_node_in_group(&"jugador") as Node3D
		if oyente:
			db -= maxf(0.0, oyente.global_position.distance_to(pos) - 4.0) * 0.8
	v.volume_db = db
	v.play()


## Un emisor 3D de «evento» sin bucle, parado: quien lo crea le da a play() cuando toque. Es hijo de «padre».
func crear_emisor(evento: StringName, padre: Node3D, volumen_db := 0.0, distancia_max := 30.0) -> AudioStreamPlayer3D:
	var e := AudioStreamPlayer3D.new()
	var lista: Array = _bancos.get(evento, [])
	if lista.is_empty():
		push_warning("Sonidos: evento desconocido %s" % evento)
	else:
		e.stream = lista.pick_random()
		e.volume_db = EVENTOS[evento][1] + volumen_db
	e.max_distance = distancia_max
	e.unit_size = 6.0
	padre.add_child(e)
	return e



## Un ambiente en bucle (grillos, viento, brasas, arroyo) que suena desde «padre»: un AudioStreamPlayer3D, el
## altavoz «colocado en el mundo» de Godot, que baja de volumen con la distancia al oyente (la cámara) y se apaga del
## todo a «distancia_max» m. Es hijo de «padre»: se borra con él. Devuelve el emisor (para bajarle el volumen).
func reproducir_bucle(evento: StringName, padre: Node3D, volumen_db := 0.0, distancia_max := 30.0) -> AudioStreamPlayer3D:
	var lista: Array = _bancos.get(evento, [])
	if lista.is_empty() or _saliendo:
		push_warning("Sonidos: evento de bucle desconocido %s" % evento)
		return null
	var e := AudioStreamPlayer3D.new()
	e.name = "Bucle_%s" % evento
	e.stream = _en_bucle(lista.pick_random() as AudioStream)
	e.volume_db = EVENTOS[evento][1] + volumen_db
	e.max_distance = distancia_max
	e.unit_size = 6.0
	e.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	e.autoplay = true
	padre.add_child(e)
	# Fuera los que ya se borraron con su escena (al recargar el nivel). Sin filter: un nodo liberado no pasa el tipo.
	for i in range(_bucles.size() - 1, -1, -1):
		if not is_instance_valid(_bucles[i]):
			_bucles.remove_at(i)
	_bucles.append(e)
	_copias_bucle.append(weakref(e.stream))
	return e


## Copia del sonido que se repite sin fin (un WAV real se suelta y vuelve al principio; un OGG o MP3 tiene «loop»).
func _en_bucle(s: AudioStream) -> AudioStream:
	if s is AudioStreamWAV:
		var w := (s as AudioStreamWAV).duplicate() as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = w.data.size() / (2 * (2 if w.stereo else 1)) if w.format == AudioStreamWAV.FORMAT_16_BITS \
				else w.get_length() * w.mix_rate
		return w
	if &"loop" in s:
		var d := s.duplicate()
		d.set(&"loop", true)
		return d
	return s


## ¿Cerrando el juego? (Transicion: no seguir cargando.)
func saliendo() -> bool:
	return _saliendo


## Cuántos archivos reales (no provisionales) tiene cada evento; lo usa el piloto para el informe.
func archivos_reales(evento: StringName) -> int:
	var lista: Array = _bancos.get(evento, [])
	return 0 if lista.size() == 1 and lista[0] is AudioStreamWAV and (lista[0] as AudioStreamWAV).resource_name == "provisional" else lista.size()


# --- Provisionales sintetizados ------------------------------------------------------------------
# Cada uno es una mezcla de: ruido filtrado (soplidos, golpes sordos), senos que decaen (metal, cuerda) y
# chasquidos (huesos). Se generan una vez al arrancar: unos pocos KB de memoria.

const MUESTREO := 22050


func _provisional(evento: StringName) -> AudioStreamWAV:
	var m := PackedFloat32Array()
	match evento:
		&"espadazo": m = _soplido(0.2, 0.25, 0.35)
		&"impacto": m = _mezclar(_golpe_sordo(0.16, 95.0), _ruido_corto(0.06, 0.25, 0.6))
		&"bloqueo_espada": m = _mezclar(_metal(0.45, [520.0, 1230.0, 1870.0, 2650.0]), _ruido_corto(0.03, 0.7, 0.9))
		&"bloqueo_flecha": m = _mezclar(_metal(0.14, [900.0, 2100.0]), _ruido_corto(0.025, 0.6, 0.6))
		&"flecha_impacta": m = _mezclar(_golpe_sordo(0.1, 180.0), _ruido_corto(0.05, 0.3, 0.5))
		&"esqueleto_herido": m = _chasquidos(0.22, 6)
		&"esqueleto_muere": m = _chasquidos(0.7, 22)
		&"esqueleto_dispara": m = _mezclar(_cuerda(0.25, 140.0), _soplido(0.12, 0.6, 0.25))
		&"fuego_lanzar": m = _soplido(0.32, 0.12, 0.5)
		&"fuego_devuelto": m = _mezclar(_metal(0.2, [700.0, 1650.0]), _soplido(0.45, 0.2, 0.6))
		&"fuego_explota": m = _mezclar(_golpe_sordo(0.45, 60.0), _ruido_corto(0.4, 0.08, 1.0))
		&"fuego_fallo": m = _ruido_corto(0.25, 0.9, 0.25)
		# Voces: (duración, tono inicial → final en Hz, formantes inicial → final). Boca cerrada = formantes graves.
		# Cortas y graves (voz de bajo: 70–130 Hz).
		&"armas_recoger": m = _mezclar(_metal(0.5, [690.0, 1480.0, 2310.0]), _ruido_corto(0.05, 0.5, 0.5))
		&"esperanza": m = _mezclar(_metal(0.9, [1318.5, 1975.5]), _metal(0.6, [2637.0, 3951.0]))
		&"esperanza_recuperada": m = _mezclar(_metal(1.2, [392.0, 587.3]), _mezclar(_retrasar(_metal(1.0, [329.6, 493.9]), 0.2), _retrasar(_metal(0.9, [261.6, 392.0]), 0.4)))
		&"moneda": m = _mezclar(_metal(0.18, [2093.0, 3136.0]), _retrasar(_metal(0.22, [2637.0, 4186.0]), 0.06))
		&"golpe_escudos": m = _mezclar(_golpe_sordo(0.2, 80.0), _metal(0.35, [430.0, 990.0, 1610.0]))
		&"marcha_huesos": m = _mezclar(_golpe_sordo(0.1, 130.0), _chasquidos(0.14, 3))
		&"arco_tensa": m = _mezclar(_chasquidos(0.35, 6), _soplido(0.3, 0.08, 0.2))
		&"aviso_ataque": m = _mezclar(_chasquidos(0.16, 4), _mezclar(_cuerda(0.32, 98.0), _soplido(0.3, 0.1, 0.35)))
		# Parry del esqueleto (tarea mejora-esqueletos): el desvío, más seco y agudo que bloqueo_espada; el aturdido, un tintineo que sube y baja (dos metales desfasados).
		&"parry_esqueleto": m = _mezclar(_metal(0.3, [880.0, 1975.0, 3010.0]), _ruido_corto(0.025, 0.85, 1.0))
		&"aturdido": m = _mezclar(_metal(0.55, [1568.0, 2349.0]), _retrasar(_metal(0.45, [1760.0, 2637.0]), 0.18))
		&"huesos": m = _chasquidos(1.1, 30)
		&"zarza_arde": m = _mezclar(_soplido(1.4, 0.15, 0.5), _chasquidos(1.4, 26))
		&"tablon_cruje": m = _chasquidos(0.25, 3)
		&"tablon_rompe": m = _mezclar(_golpe_sordo(0.4, 80.0), _chasquidos(0.6, 14))
		# Ambientes en bucle (2–4 s; sin chasquido al volver al principio: empiezan y acaban en silencio o en ruido).
		&"grillos": m = _grillos(3.0)
		&"viento": m = _ruido_continuo(4.0, 0.02, 0.5, 0.25)
		&"brasas": m = _mezclar(_ruido_continuo(3.0, 0.05, 0.15, 0.6), _chasquidos(3.0, 26))
		&"arroyo": m = _ruido_continuo(3.0, 0.35, 0.3, 2.5)
		&"buho": m = _mezclar(_voz(0.45, 330.0, 300.0, Vector2(320, 700), Vector2(300, 650), 0.5),
				_retrasar(_voz(0.7, 320.0, 280.0, Vector2(320, 700), Vector2(290, 620), 0.45), 0.6))
		&"pasos_tierra": m = _mezclar(_golpe_sordo(0.08, 110.0), _ruido_corto(0.09, 0.15, 0.5))
		&"pasos_madera": m = _mezclar(_golpe_sordo(0.12, 210.0), _metal(0.1, [420.0, 980.0]))
		&"pasos_piedra": m = _mezclar(_golpe_sordo(0.06, 160.0), _ruido_corto(0.05, 0.6, 0.45))
		# Aterrizajes: como los pasos, pero más graves, largos y fuertes (el peso del caballero).
		&"aterrizaje_tierra": m = _mezclar(_golpe_sordo(0.18, 70.0), _ruido_corto(0.2, 0.12, 0.7))
		&"aterrizaje_madera": m = _mezclar(_golpe_sordo(0.22, 130.0), _metal(0.18, [260.0, 610.0]))
		&"aterrizaje_piedra": m = _mezclar(_golpe_sordo(0.14, 95.0), _mezclar(_ruido_corto(0.1, 0.5, 0.6),
				_metal(0.12, [1100.0, 2300.0])))
		&"curar": m = _mezclar(_metal(1.1, [659.3, 987.8]), _soplido(0.5, 0.1, 0.25))
		&"atuendo_cambio": m = _mezclar(_soplido(0.28, 0.35, 0.3), _metal(0.3, [880.0, 1318.5]))
		&"curar_no": m = _golpe_sordo(0.09, 140.0)
		&"sollozo": m = _sollozo()
		&"guardar_armas": m = _mezclar(_ruido_corto(0.22, 0.25, 0.4), _golpe_sordo(0.12, 120.0))
		&"sacar_armas": m = _mezclar(_soplido(0.22, 0.5, 0.3), _metal(0.25, [1650.0, 2480.0, 3300.0]))
		# Más agudo y con un pellizco de metal que curar_no, para no confundirlos.
		&"parry_fallido": m = _mezclar(_golpe_sordo(0.08, 230.0), _mezclar(_ruido_corto(0.02, 0.5, 0.3),
				_metal(0.06, [880.0, 1760.0])))
		# Memorial: golpes de piedra escalonados con roces; acordes de campana grave (do mayor abierto) que duran.
		&"memorial_piedras": m = _piedras()
		&"memorial_acorde": m = _mezclar(_metal(2.2, [130.8, 196.0, 261.6]), _retrasar(_metal(1.8, [329.6, 392.0]), 0.12))
		&"memorial_descanso": m = _metal(1.1, [196.0, 293.7, 392.0])
		&"memorial_candil": m = _mezclar(_ruido_continuo(3.0, 0.04, 0.08, 0.5), _chasquidos(3.0, 7))
		&"tabas": m = _chasquidos(0.35, 9)
		&"cuerno_vigia": m = _zumbido(1.4, 165.0)
		&"cristal_zumbido": m = _zumbido(3.0, 110.0)
		&"cristal_rompe": m = _mezclar(_metal(0.7, [1480.0, 2220.0, 3330.0, 4400.0]), _mezclar(_golpe_sordo(0.3, 70.0), _ruido_corto(0.12, 0.6, 0.9)))
		&"cristal_surge": m = _mezclar(_metal(1.2, [523.3, 784.0, 1174.7]), _soplido(0.6, 0.2, 0.25))
		&"onda_cristal": m = _soplido(0.9, 0.3, 0.25)
		&"hilo_luz": m = _zumbido(2.0, 880.0)
		&"zumbido_arcano": m = _coral(4.0, 440.0)
		&"arcano_aparece": m = _mezclar(_soplido(0.6, 0.5, 0.3), _metal(0.5, [1318.5, 1976.0, 2637.0]))
		&"arcano_desaparece": m = _inversa(_mezclar(_soplido(0.6, 0.5, 0.3), _metal(0.5, [1318.5, 1976.0, 2637.0])))
		&"arcano_niega": m = _mezclar(_ruido_corto(0.22, 0.7, 0.5), _metal(0.15, [320.0, 480.0]))
		&"hilo_recoge": m = _mezclar(_soplido(0.25, 0.6, 0.35), _metal(0.2, [1760.0, 2640.0]))
		&"sello_mitad_apaga": m = _mezclar(_metal(0.9, [523.3, 784.0, 1046.5]), _retrasar(_metal(0.8, [523.3, 784.0]), 0.25))
		&"sello_deshace": m = _mezclar(_metal(1.6, [392.0, 587.3, 784.0, 1174.7]), _soplido(1.0, 0.15, 0.3))
		&"puerta_estremece": m = _mezclar(_ruido_corto(0.45, 0.2, 0.7), _golpe_sordo(0.35, 80.0))
		&"puerta_grande_hunde": m = _mezclar(_ruido_continuo(3.0, 0.03, 0.6, 3.0), _zumbido(3.0, 45.0))
		# Zona con nombre: un soplo que se abre y, en su cresta, una campana muy grave con cola larga («shooon»).
		&"zona_nueva": m = _mezclar(_soplido(1.5, 0.05, 0.55), _retrasar(_mezclar(_golpe_sordo(1.4, 58.0),
				_metal(3.4, [65.4, 98.0, 130.8, 196.0])), 0.55))
		# Sigilo: el chasquido de la alerta sube (cuerda que se tensa); el del vigía es un crujido suelto y bajo.
		&"esqueleto_alerta": m = _mezclar(_chasquidos(0.18, 7), _cuerda(0.22, 196.0))
		&"esqueleto_vigia": m = _chasquidos(0.25, 3)
		# Crítico: golpe grave y largo, crujido abundante, chasquido de choque y un «shing» metálico que se queda sonando.
		&"golpe_furtivo": m = _mezclar(_mezclar(_golpe_sordo(0.5, 52.0), _golpe_sordo(0.18, 110.0)),
				_mezclar(_mezclar(_chasquidos(0.32, 16), _ruido_corto(0.09, 0.25, 1.0)), _metal(0.6, [1180.0, 1770.0, 2650.0])))
		&"aldeano_reverencia": m = _voz(0.4, 92.0, 80.0, Vector2(230, 760), Vector2(210, 720), 0.55)
		&"aldeano_susto": m = _voz(0.5, 130.0, 82.0, Vector2(300, 700), Vector2(450, 780), 0.8)
		&"aldeano_herido": m = _voz(0.2, 140.0, 105.0, Vector2(560, 1000), Vector2(470, 880), 0.8)
		&"aldeano_muere": m = _voz(0.6, 120.0, 66.0, Vector2(520, 920), Vector2(330, 700), 0.75)
		&"despertar_respira": m = _mezclar(_soplido(1.1, 0.08, 0.35), _voz(0.9, 90.0, 80.0, Vector2(300, 700), Vector2(280, 650), 0.12))
		&"despertar_quejido": m = _voz(0.55, 110.0, 78.0, Vector2(480, 900), Vector2(360, 760), 0.7)
		&"tronco_rueda": m = _mezclar(_ruido_continuo(2.0, 0.02, 0.8, 6.0), _zumbido(2.0, 55.0))
		&"tronco_astillas": m = _mezclar(_chasquidos(0.45, 18), _golpe_sordo(0.3, 85.0))
		&"cuna_golpe": m = _mezclar(_golpe_sordo(0.14, 240.0), _ruido_corto(0.05, 0.35, 0.6))
		&"empezar_partida": m = _campana()
		&"menu_mover": m = _mezclar(_metal(0.06, [1760.0, 2640.0]), _ruido_corto(0.012, 0.6, 0.5))
		_: m = _ruido_corto(0.05, 0.5, 0.5)
	var datos := PackedByteArray()
	datos.resize(m.size() * 2)
	for i in m.size():
		datos.encode_s16(i * 2, int(clampf(m[i], -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MUESTREO
	w.stereo = false
	w.data = datos
	w.resource_name = "provisional"
	return w


## Ruido con filtro paso bajo (corte 0..1: 1 = sin filtrar) y caída exponencial.
func _ruido_corto(dur: float, corte: float, vol: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	for i in n:
		y += corte * (randf_range(-1.0, 1.0) - y)
		out[i] = y * vol * exp(-5.0 * float(i) / n)
	return out


## Soplido: ruido filtrado cuyo volumen sube y baja (campana), como algo que pasa rápido.
func _soplido(dur: float, corte: float, vol: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	for i in n:
		var t := float(i) / n
		var c := corte * (0.5 + t)  # se vuelve más agudo al pasar
		y += c * (randf_range(-1.0, 1.0) - y)
		out[i] = y * vol * sin(PI * t) * 2.0
	return out


## Golpe sordo: seno grave que baja de tono y se apaga.
func _golpe_sordo(dur: float, f0: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / n
		fase += TAU * f0 * (1.0 - 0.5 * t) / MUESTREO
		out[i] = sin(fase) * 0.9 * exp(-6.0 * t)
	return out


## Metal: senos inarmónicos que decaen (los agudos antes).
func _metal(dur: float, frecuencias: Array) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / MUESTREO
		var s := 0.0
		for k in frecuencias.size():
			var f: float = frecuencias[k]
			s += sin(TAU * f * t) * exp(-t * (6.0 + 3.0 * k) / dur * 0.4) / (k + 1.0)
		out[i] = s * 0.45
	return out


## Cuerda: diente de sierra suavizado que cae de tono (arco al soltar).
func _cuerda(dur: float, f0: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var fase := 0.0
	var y := 0.0
	for i in n:
		var t := float(i) / n
		fase = fmod(fase + f0 * (1.0 - 0.3 * t) / MUESTREO, 1.0)
		y += 0.3 * ((fase * 2.0 - 1.0) - y)
		out[i] = y * 0.6 * exp(-7.0 * t)
	return out


## Chasquidos secos repartidos en el tiempo (huesos que entrechocan), cada vez más flojos.
func _chasquidos(dur: float, cuantos: int) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	for c in cuantos:
		var ini := int(randf_range(0.0, 0.85) * n * (0.3 + 0.7 * float(c) / cuantos))
		var largo := int(randf_range(0.008, 0.02) * MUESTREO)
		var f := randf_range(900.0, 2400.0)
		var vol := randf_range(0.4, 0.8) * (1.0 - 0.6 * float(ini) / n)
		for i in largo:
			if ini + i < n:
				var t := float(i) / largo
				out[ini + i] += (sin(TAU * f * i / MUESTREO) * 0.6 + randf_range(-0.4, 0.4)) * vol * (1.0 - t) ** 2
	return out


## Voz humana muy simple: un tren de pulsos (la vibración de las cuerdas vocales, aquí un diente de sierra) que
## pasa por dos resonadores, los «formantes» F1 y F2, que son los que hacen que suene a una vocal u otra.
## El tono va de f_ini a f_fin con un vibrato leve; los formantes, de fo_ini a fo_fin (p. ej. u → o).
func _voz(dur: float, f_ini: float, f_fin: float, fo_ini: Vector2, fo_fin: Vector2, vol: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var fase := 0.0
	var y1 := [0.0, 0.0]
	var y2 := [0.0, 0.0]
	var pico := 1e-6
	for i in n:
		var t := float(i) / n
		var f0 := lerpf(f_ini, f_fin, t) * (1.0 + 0.012 * sin(TAU * 5.5 * i / MUESTREO))
		fase = fmod(fase + f0 / MUESTREO, 1.0)
		var x := (fase * 2.0 - 1.0) + randf_range(-0.05, 0.05)  # algo de aire
		var fo := fo_ini.lerp(fo_fin, t)
		var a := _resonar(x, fo.x, 90.0, y1) + 0.5 * _resonar(x, fo.y, 140.0, y2)
		var env := minf(t / 0.08, 1.0) * minf((1.0 - t) / 0.25, 1.0)
		out[i] = a * env
		pico = maxf(pico, absf(out[i]))
	for i in n:
		out[i] *= vol / pico
	return out


## Resonador de dos polos (filtro paso banda estrecho) centrado en f Hz con ancho de banda bw. «y» guarda las
## dos salidas anteriores entre llamadas.
func _resonar(x: float, f: float, bw: float, y: Array) -> float:
	var r := exp(-PI * bw / MUESTREO)
	var b1 := 2.0 * r * cos(TAU * f / MUESTREO)
	var b2 := -r * r
	var s := (1.0 - r) * x + b1 * float(y[0]) + b2 * float(y[1])
	y[1] = y[0]
	y[0] = s
	return s


## Ruido continuo filtrado con el volumen ondulando «ondas» veces (viento que sube y baja, agua que corre). Entra y
## sale con un fundido corto para que el bucle no chasquee al empalmar.
func _ruido_continuo(dur: float, corte: float, vol: float, ondas: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	for i in n:
		var t := float(i) / n
		y += corte * (randf_range(-1.0, 1.0) - y)
		var fundido := minf(minf(t, 1.0 - t) / 0.03, 1.0)
		out[i] = y * vol * (0.7 + 0.3 * sin(TAU * ondas * t)) * fundido / sqrt(corte)
	return out


## Grillos: trinos agudos (un seno de ~4,5 kHz cortado en ráfagas rápidas), en grupos de tres.
func _grillos(dur: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	for g in int(dur * 2.0):
		var ini := int((g + randf_range(0.0, 0.3)) * 0.5 * MUESTREO)
		var f := randf_range(4200.0, 4800.0)
		for pulso in 3:
			var p0 := ini + int(pulso * 0.045 * MUESTREO)
			var largo := int(0.03 * MUESTREO)
			for i in largo:
				if p0 + i < n:
					out[p0 + i] += sin(TAU * f * i / MUESTREO) * 0.25 * sin(PI * float(i) / largo)
	return out


func _retrasar(a: PackedFloat32Array, s: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(s * MUESTREO))
	out.append_array(a)
	return out


func _mezclar(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate() if a.size() >= b.size() else b.duplicate()
	var otro := b if a.size() >= b.size() else a
	for i in otro.size():
		out[i] += otro[i]
	return out


## La campanada de empezar partida (≈ 3,6 s): un golpe sordo muy grave, la campana (parciales graves que decaen
## despacio, los agudos antes) y un soplo. Se apaga del todo al final y se ajusta a un pico fijo para que no sature.
func _campana() -> PackedFloat32Array:
	var n := int(3.6 * MUESTREO)
	var campana := PackedFloat32Array()
	campana.resize(n)
	var parciales := [[55.0, 1.0, 0.8], [110.3, 0.7, 1.0], [164.8, 0.45, 1.4], [220.9, 0.3, 1.9], [331.0, 0.16, 2.8], [467.0, 0.09, 4.0]]
	for i in n:
		var t := float(i) / MUESTREO
		var v := 0.0
		for p: Array in parciales:
			v += sin(TAU * float(p[0]) * t) * float(p[1]) * exp(-t * float(p[2]))
		campana[i] = v
	var m := _mezclar(campana, _mezclar(_golpe_sordo(1.2, 62.0), _soplido(1.3, 0.04, 0.25)))
	var pico := 1e-6
	for i in m.size():
		var resta := float(m.size() - 1 - i) / MUESTREO  # s hasta el final
		m[i] *= minf(resta / 0.8, 1.0) * minf(float(i) / (0.006 * MUESTREO), 1.0)
		pico = maxf(pico, absf(m[i]))
	for i in m.size():
		m[i] *= 0.85 / pico
	return m


## Tres hipidos de niño y un silencio: en bucle, un llanto bajito.
func _sollozo() -> PackedFloat32Array:
	var m := PackedFloat32Array()
	var hipos := [[0.0, 0.28, 520.0, 410.0, 0.5], [0.45, 0.22, 560.0, 470.0, 0.4], [0.82, 0.5, 500.0, 330.0, 0.45]]
	for h: Array in hipos:
		var voz := _voz(h[1], h[2], h[3], Vector2(700, 1400), Vector2(550, 1100), h[4])
		m = _mezclar(m, _retrasar(voz, h[0]))
	m.resize(int(2.6 * MUESTREO))
	return m


## Piedras que se apilan (memorial, ≈ 1,8 s): cinco golpes secos de piedra, cada uno con su roce de grava.
func _piedras() -> PackedFloat32Array:
	var m := PackedFloat32Array()
	var golpes := [[0.0, 150.0], [0.32, 120.0], [0.7, 170.0], [1.05, 135.0], [1.45, 110.0]]
	for g: Array in golpes:
		var uno := _mezclar(_golpe_sordo(0.12, g[1] as float), _ruido_corto(0.18, 0.35, 0.45))
		m = _mezclar(m, _retrasar(uno, g[0] as float))
	return m


## Coral etéreo de la vista arcana: cuatro notas altas con trémolo lento y un soplo de viento. Las frecuencias son
## múltiplos de 1/dur (el bucle cierra sin chasquido); el soplo es continuo.
func _coral(dur: float, f0: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var notas: Array[float] = [1.0, 1.25, 1.5, 2.0]
	for i in n:
		var t := float(i) / MUESTREO
		var v := 0.0
		for k in notas.size():
			var f := roundf(f0 * notas[k] * dur) / dur
			v += sin(TAU * f * t + sin(TAU * t / dur * (k + 1)) * 0.6) * 0.18 * (0.7 + 0.3 * sin(TAU * (k + 1) * t / dur))
		out[i] = v
	return _mezclar(out, _ruido_continuo(dur, 0.05, 0.05, 1.0))


## El mismo sonido, al revés.
func _inversa(a: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(a.size())
	for i in a.size():
		out[i] = a[a.size() - 1 - i]
	return out


## Zumbido continuo (cristal drazgo): un tono grave con su quinta y un brillo agudo. Todas las frecuencias son múltiplos
## de 1/dur, así que el bucle cierra sin chasquido.
func _zumbido(dur: float, f0: float) -> PackedFloat32Array:
	var n := int(dur * MUESTREO)
	var out := PackedFloat32Array()
	out.resize(n)
	var f := roundf(f0 * dur) / dur
	for i in n:
		var t := float(i) / MUESTREO
		var lento := 0.75 + 0.25 * sin(TAU * t / dur)
		out[i] = (sin(TAU * f * t) * 0.5 + sin(TAU * f * 1.5 * t) * 0.25 + sin(TAU * f * 8.0 * t) * 0.08) * lento
	return out
