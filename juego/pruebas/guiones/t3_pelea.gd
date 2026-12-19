extends "res://pruebas/piloto/piloto_camara.gd"
## La pelea entera contra el mago negro, de la fase 1 a la derrota, jugada por el piloto (tarea t3-fases-vuelo, CA14) y cronometrada
## por fase para ajustar la vida del jefe. El piloto no es una persona: en la fase 1 se acerca (2 s) y da un combo de cinco tajos
## (0,55 s entre uno y otro) cada vez que puede herirle, y en las fases 2–4 se queda al sur de la sala con el escudo en alto y
## se pega al jefe (a 3 m de su esquina, pues la devuelta ya no le persigue) y devuelve cada bola con probabilidad `devuelve` (1,0 = perfecto; la variable de entorno T3_DEVUELVE lo cambia: 0,5 = devuelve la mitad).
## Es una cota inferior de lo que tarda una persona (no esquiva, no pierde bolas por mirar a otro lado ni se cura) y no cuenta los
## esqueletos que le acosan. La vida del caballero se mantiene llena: aquí no se mide si se muere, sino cuánto dura cada fase.

var devuelve := 1.0
var _atacando := false
var _entradas := {}  ## estado → instante en que se entró
var _salidas := {}  ## estado → instante en que se salió
var _bolas_devueltas := 0
var _bolas_total := 0
var _tajos := 0
var _derrota_en := -1.0
var _sombrero := false


func limite_s() -> float:
	return 330.0


func guion() -> void:
	var env := OS.get_environment("T3_DEVUELVE")
	if env != "":
		devuelve = float(env)
	seed(2026)
	await _preparar()
	await _empezar_combate()
	var mago := combate.mago
	_colocar(_mundo(Vector2(20, 21)))
	Input.action_press(&"defender")
	_pegarse_al_jefe(3.0)  # la devuelta ya no persigue: hay que estar cerca del jefe (a 3 m de su esquina) para que le llegue
	mago.bola_lanzada.connect(_al_lanzar)
	mago.sombrero_caido.connect(func() -> void: _sombrero = true)
	var t0 := _reloj
	var anterior := combate.estado
	_entradas[anterior] = _reloj
	while combate.estado != CombateMagoNegro.Estado.DERROTA and _reloj - t0 < 300.0:
		await get_tree().physics_frame
		jugador.vida = jugador.vida_max()
		jugador.fijador.objetivo = mago
		if combate.estado != anterior:
			_salidas[anterior] = _reloj
			_entradas[combate.estado] = _reloj
			anterior = combate.estado
		if combate.estado == CombateMagoNegro.Estado.FASE1 and not _atacando and not mago.invulnerable and not mago.en_vuelo:
			_atacando = true
			_combo()
	_derrota_en = _reloj - t0
	var t_clip := 0.0
	while not _sombrero and t_clip < 8.0:
		await get_tree().physics_frame
		t_clip += get_physics_process_delta_time()
	Input.action_release(&"defender")
	_comprobar(combate.estado == CombateMagoNegro.Estado.DERROTA, "t3_pelea: el piloto vence al jefe", "estado %d tras %.0f s" % [combate.estado, _derrota_en])
	var fases := {
		"fase 1": [CombateMagoNegro.Estado.FASE1, CombateMagoNegro.Estado.CAMBIO],
		"fase 2": [CombateMagoNegro.Estado.FASE2, CombateMagoNegro.Estado.CAMBIO],
		"fase 3": [CombateMagoNegro.Estado.FASE3, CombateMagoNegro.Estado.CAMBIO],
		"fase 4": [CombateMagoNegro.Estado.FASE4, CombateMagoNegro.Estado.DERROTA],
	}
	var linea := "t3_pelea · devuelve %d %% de las bolas (%d de %d), %d tajos" % [roundi(devuelve * 100.0), _bolas_devueltas, _bolas_total, _tajos]

	# La duración de cada fase: de su `FASE_n` a la salida de ese estado. (El cambio de fase, 2,5 s, no cuenta.)
	var duraciones := {}
	for k: String in fases:
		var en: CombateMagoNegro.Estado = fases[k][0]
		if _entradas.has(en):
			var fin: float = _salidas.get(en, _reloj)
			duraciones[k] = fin - _entradas[en]
	var texto := "%s\nduración por fase (s): fase 1 %.1f · fase 2 %.1f · fase 3 %.1f · fase 4 %.1f · total %.0f\n" % [linea, duraciones.get("fase 1", 0.0), duraciones.get("fase 2", 0.0),
			duraciones.get("fase 3", 0.0), duraciones.get("fase 4", 0.0), _derrota_en]
	var f := FileAccess.open(ProjectSettings.globalize_path("res://tasks/t3-fases-vuelo/recursos/pelea_%d.txt" % roundi(devuelve * 100.0)), FileAccess.WRITE)
	if f:
		f.store_string(texto)
		f.close()
	_comprobar(duraciones.size() == 4, "t3_pelea: pasa por las cuatro fases", str(duraciones))
	_terminar()


## Un combo: se acerca (2 s) y da cinco tajos mientras pueda herirle.
func _combo() -> void:
	await _esperar(2.0)
	for i in 5:
		var mago := combate.mago
		if combate.estado != CombateMagoNegro.Estado.FASE1 or mago.invulnerable or mago.en_vuelo:
			break
		await _golpear_al_mago(1)
		_tajos += 1
		await _esperar(0.55)
	_atacando = false


func _al_lanzar(b: BolaFuego) -> void:
	_bolas_total += 1
	if randf() < devuelve:
		_devolver(b)


func _devolver(b: BolaFuego) -> void:
	await _esperar_cerca(b, 1.5)
	if _viva(b) and not b.devuelta:
		await _pulsar(&"atacar")
		_bolas_devueltas += 1
