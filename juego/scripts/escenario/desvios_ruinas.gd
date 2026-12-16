class_name DesviosRuinas
extends Node3D
## Lo que premia explorar el santuario (tarea t2-desvios-estatuas; datos en MapaRuinas): las estatuas de Elanda, las
## vasijas y las llamitas sueltas. Vive en TramoRuinas, en sus coordenadas locales.
## Las estatuas no son la de la demo (ni velas, ni esperanza, ni viaje) ni brillan: E1–E4 solo se observan, y la que
## está en una zona de enemigos deja de ofrecerlo mientras quede alguno en pie (así Y cura en vez de observar).

const ROTAS: Array[int] = [1, 2]  ## E2 y E3 están partidas por la cintura; las demás, con musgo
const ELANDA_ROTA := preload("res://escenas/estatua_elanda_rota.tscn")
const ELANDA_MUSGO := preload("res://escenas/estatua_elanda_musgo.tscn")
const LLAMA := preload("res://escenas/llama_esperanza.tscn")
const ALTURA_AVISO := 1.8  ## m: el aviso, a la altura del pecho de la estatua

## Huella de las estatuas, para que no se esparza nada encima (mismo formato que DecoradoRuinas.solidos).
var solidos: Array = []

var _en_zona: Array[Interactuable] = []  ## los «Observar» que dependen de los enemigos de su zona
var _zonas: Array[StringName] = []  ## la zona de cada uno


func _ready() -> void:
	_estatuas()
	_vasijas()
	_llamitas()
	set_physics_process(not _en_zona.is_empty())


func _physics_process(_delta: float) -> void:
	for i in _en_zona.size():
		_en_zona[i].activo = ReglasMemorial.puede_usarse(Memorial.vivos(get_tree(), _zonas[i]))


func _estatuas() -> void:
	for n in MapaRuinas.ESTATUAS.size():
		var p: Vector2 = MapaRuinas.ESTATUAS[n][0]
		var estatua: StaticBody3D
		if n in ROTAS:
			estatua = ELANDA_ROTA.instantiate() as EstatuaRota
		else:
			var musgo := ELANDA_MUSGO.instantiate() as EstatuaDiosa  # su tono es el de la escena
			musgo.radio_hueco = MapaRuinas.HUECO_ESTATUAS
			estatua = musgo
		estatua.name = "E%d" % (n + 1)
		estatua.position = _en(p)
		var mira: Vector2 = MapaRuinas.ESTATUAS[n][2] - p
		estatua.rotation.y = atan2(mira.x, mira.y)  # su frente (+Z), hacia donde llega el caballero
		add_child(estatua)
		solidos.append([String(estatua.name), p, MapaRuinas.HUELLA_ESTATUA, rad_to_deg(estatua.rotation.y), true])
		if MapaRuinas.ESTATUAS[n][1]:
			_observable(estatua, MapaRuinas.zona_en(p))


func _observable(estatua: StaticBody3D, zona: StringName) -> void:
	var i := Interactuable.new()
	i.name = "Observar"
	i.texto_clave = &"t2_observar"
	i.altura_aviso = ALTURA_AVISO
	i.interactuado.connect(_observar)
	estatua.add_child(i)
	if zona != &"":
		_en_zona.append(i)
		_zonas.append(zona)


func _observar(_quien: Node3D) -> void:
	var interfaz := get_tree().get_first_node_in_group(&"interfaz") as Interfaz
	interfaz.mostrar_mensaje_narrativo(tr(&"t2_elanda"))


func _vasijas() -> void:
	for n in MapaRuinas.VASIJAS.size():
		var vasija := Destructible.new()
		vasija.name = "Vasija%d" % (n + 1)
		vasija.tipo = Destructible.Tipo.VASIJA
		vasija.oro = MapaRuinas.VASIJAS[n][1]
		vasija.position = _en(MapaRuinas.VASIJAS[n][0])
		add_child(vasija)


func _llamitas() -> void:
	for n in MapaRuinas.LLAMITAS.size():
		var llama := LLAMA.instantiate() as LlamaEsperanza
		llama.name = "Llamita%d" % (n + 1)
		llama.valor = MapaRuinas.VALOR_LLAMITA
		llama.alcance_luz = MapaRuinas.LUZ_LLAMITA.x
		llama.energia_luz = MapaRuinas.LUZ_LLAMITA.y
		llama.position = _en(MapaRuinas.LLAMITAS[n])
		add_child(llama)


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaRuinas.altura(p), p.y)
