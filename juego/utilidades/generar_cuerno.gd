extends SceneTree
## Sintetiza el cuerno de alarma del vigía (tarea pulir-descenso): tres variantes para elegir de oído. La elegida se copia
## a res://audio/cuerno_vigia/cuerno.wav. Determinista.
##   godot --headless --path juego -s res://utilidades/generar_cuerno.gd -- [carpeta de salida]
## Sin carpeta, escribe en res://tasks/pulir-descenso/recursos/.

const HZ := 22050
const PICO := 0.85  ## ≈ −1,4 dBFS
## variante: toques [empieza (s), dura (s), nota (Hz)], cuánto satura, aspereza, y ecos [retraso (s), fuerza]
const VARIANTES := {
	"a": {"toques": [[0.0, 1.75, 146.8]], "satura": 1.4, "aspereza": 0.0,
			"ecos": [[0.23, 0.28], [0.41, 0.16]], "total": 2.25},
	"b": {"toques": [[0.0, 0.42, 130.8], [0.5, 1.5, 196.0]], "satura": 1.4, "aspereza": 0.0,
			"ecos": [[0.23, 0.22], [0.39, 0.12]], "total": 2.45},
	"c": {"toques": [[0.0, 1.6, 123.5]], "satura": 2.6, "aspereza": 0.22,
			"ecos": [[0.33, 0.42], [0.66, 0.24], [0.98, 0.13]], "total": 2.75},
}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var carpeta: String = args[0] if not args.is_empty() else "res://tasks/pulir-descenso/recursos"
	for nombre: String in VARIANTES:
		var ruta := "%s/cuerno_%s.wav" % [carpeta, nombre]
		var error := _guardar(_componer(VARIANTES[nombre]), ruta)
		print("%s: %s" % [ruta, error_string(error)])
	quit()


func _componer(v: Dictionary) -> PackedFloat32Array:
	var seco := PackedFloat32Array()
	seco.resize(int((v["total"] as float) * HZ))
	for toque: Array in v["toques"]:
		_toque(seco, toque[0], toque[1], toque[2], v["satura"], v["aspereza"])
	# El barranco: cada eco vuelve más flojo y más apagado.
	var out := seco.duplicate()
	for eco: Array in v["ecos"]:
		var retraso := int((eco[0] as float) * HZ)
		var apagado := 0.0
		for i in range(retraso, out.size()):
			apagado += (seco[i - retraso] - apagado) * 0.22
			out[i] += apagado * (eco[1] as float)
	var pico := 0.0
	for i in out.size():
		out[i] *= clampf((out.size() - i) / (0.15 * HZ), 0.0, 1.0)  # sin chasquido al final
		pico = maxf(pico, absf(out[i]))
	for i in out.size():
		out[i] *= PICO / pico
	return out


## Un soplido: diente de sierra por armónicos con un filtro que se abre al atacar (el «metal» del cuerno), el tono que
## sube hasta la nota, la resonancia del pabellón, vibrato y algo de aire.
func _toque(out: PackedFloat32Array, t0: float, dur: float, nota: float, satura: float, aspereza: float) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = int(nota)
	var fase := 0.0
	var fase_2 := 0.0
	var aire := 0.0
	var inicio := int(t0 * HZ)
	for i in int(dur * HZ):
		if inicio + i >= out.size():
			return
		var t := float(i) / HZ
		var f := nota * (1.0 - 0.13 * exp(-t / 0.055)) * (1.0 + 0.007 * sin(TAU * 5.2 * t) * clampf((t - 0.35) * 2.0, 0.0, 1.0))
		f *= 1.0 - 0.03 * clampf((t - dur + 0.22) / 0.22, 0.0, 1.0)  # se vence al quedarse sin aire
		fase = fmod(fase + f / HZ, 1.0)
		fase_2 = fmod(fase_2 + f * 1.004 / HZ, 1.0)
		var soplo := clampf(t / 0.09, 0.0, 1.0) * clampf((dur - t) / minf(0.28, dur * 0.4), 0.0, 1.0)
		var corte := 260.0 + 1250.0 * (1.0 - exp(-t / 0.11)) * soplo
		var s := 0.0
		for k in range(1, 19):
			var hz := f * k
			var filtro := 1.0 / sqrt(1.0 + pow(hz / corte, 4.0))
			var pabellon := 1.0 + 1.6 * exp(-pow((hz - 560.0) / 230.0, 2.0))
			s += (sin(TAU * fase * k) + 0.55 * sin(TAU * fase_2 * k)) * filtro * pabellon / k
		aire += (azar.randf_range(-1.0, 1.0) - aire) * 0.18
		s += aire * (0.12 + 0.5 * exp(-t / 0.07))
		s *= 1.0 - aspereza * (0.5 + 0.5 * sin(TAU * 31.0 * t))
		out[inicio + i] += tanh(s * satura * 0.55) * soplo * (0.88 + 0.12 * clampf(t / 0.8, 0.0, 1.0))


func _guardar(muestras: PackedFloat32Array, ruta: String) -> Error:
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = HZ
	wav.data = datos
	return wav.save_to_wav(ruta)
