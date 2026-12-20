extends Node
## Autoload «EstadoJuego»: lo que la partida recuerda aunque cambie o se recargue la escena (≈ un bean singleton de
## Spring con estado de sesión). Un autoload es un nodo que Godot crea al arrancar y no borra al cambiar de escena:
## por eso puede guardar estado sin usar «static var» (ver docs/arquitectura.md).
##
##   - esperanza: las llamitas recogidas; curarse gasta una. Se conserva al morir (decisión provisional) y al pasar a
##     la demo.
##   - checkpoint: dónde reaparecer al morir (Checkpoint lo guarda; Jugador._reaparecer lo usa), solo en su escena.
##   - indicadores de lo que ya se ha visto: el mensaje de la primera llamita y la cinemática de las ruinas, para no
##     repetirlos.
##   - oro: las monedas recogidas (tarea mas-mejoras-tutorial). Se conserva siempre, también al morir y al pasar a la
##     demo; gastar_oro() es para los comerciantes futuros.
##   - muertes_sin_esperanza: el contador global del seguro del sorteo de esperanza (tarea esperanza-enemigos). No se
##     toca al morir el caballero ni al descansar; sí con «Reiniciar».
## reiniciar_partida() lo pone todo a cero (lo llama «Reiniciar», desde la pausa o con R).

signal esperanza_cambiada(total: int)
signal oro_cambiado(total: int, cambio: int)

var esperanza := 0
var avance: StringName = &""  ## punto al que saltar al empezar el tutorial (opción «Avanzar» del menú); NivelTutorial lo consume
var oro := 0
var hay_checkpoint := false
var checkpoint := Transform3D.IDENTITY  ## posición y giro donde reaparecer
var checkpoint_orden := 0  ## orden del último checkpoint (0 = ninguno): uno anterior no lo sustituye
var checkpoint_escena := ""  ## escena del checkpoint: en otra (al pasar a la demo) no vale
var checkpoint_es_memorial := false  ## el punto guardado es el de un memorial (al reaparecer en él sale «Siempre queda un rayo de esperanza»)
var muertes_sin_esperanza := 0  ## muertes seguidas con sorteo encendido y sin premio (ver SorteoEsperanza)
var esperanza_vista := false  ## ya salió el mensaje de la primera llamita
var curar_visto := false  ## ya salió el aviso «Cúrate con Y» (poca vida; una sola vez en toda la partida)
var cinematica_ruinas_vista := false
var cinematica_foso_vista := false  ## ya cayó K en la sala del foso (tutorial 02, ⑯): la cinemática es una sola vez
var cinematica_mago_vista := false  ## ya se vio el ritual interrumpido en la cámara de la llama (tutorial 03, ④): la cinemática es una sola vez
var mago_negro_vencido := false  ## el mago negro cayó (tutorial 03, ⑨): al recargar, la cámara de la llama ya no repite el combate
var sombrero_inspeccionado := false  ## ya se inspeccionó su sombrero (⑨): se tienen la túnica y el bastón y los sellos están apagados
var presagio_t2_visto := false  ## ya cayó la flecha del presagio (tutorial 02, ⑧): una sola vez
var salva_t2_vista := false  ## ya sonó la primera salva en cámara lenta (⑪): una sola vez
var rodar_visto := false  ## ya rodó en el tutorial 02 tras el aviso de rodar (⑪)
var parry_visto := false  ## ya contraatacó con un parry en las ruinas: su lección no vuelve a salir
var fijar_visto := false  ## ya fijó a un enemigo en el combate del claro: su aviso «Fija al enemigo» no vuelve a salir
var rotulo_drazgas_visto := false  ## ya salió «Ruinas Drazgas» al cruzar el arco: una sola vez
var _azar := RandomNumberGenerator.new()  ## dado del sorteo de esperanza (se siembra solo; fijar_semilla() en guiones)
var memoriales := {}  ## memoriales formados (tarea mecanica-memorial): "<escena>#<id>" → giro del túmulo (rad). Morir no los borra.


func sumar_oro(n: int) -> void:
	if n <= 0:
		return
	oro += n
	oro_cambiado.emit(oro, n)


## Gasta «n» de oro. Devuelve false y no cambia nada si no hay bastante: nunca baja de 0.
func gastar_oro(n: int) -> bool:
	if n <= 0 or oro < n:
		return false
	oro -= n
	oro_cambiado.emit(oro, -n)
	return true


func sumar_esperanza(n: int) -> void:
	if n <= 0:
		return
	esperanza += n
	esperanza_cambiada.emit(esperanza)


## Fija la semilla del dado del sorteo (guiones y pruebas: secuencia repetible).
func fijar_semilla(semilla: int) -> void:
	_azar.seed = semilla


## Sortea una muerte que participa: tira el dado, aplica el seguro y actualiza el contador global. Devuelve true si hay
## premio. Es síncrono: con varias muertes a la vez, cada una ve el contador que dejó la anterior.
func sortear_esperanza(probabilidad: float, jefe := false) -> bool:
	var premio := SorteoEsperanza.hay_premio(muertes_sin_esperanza, probabilidad, _azar.randf(), jefe)
	muertes_sin_esperanza = SorteoEsperanza.contador_tras(muertes_sin_esperanza, premio)
	return premio


## Gasta «n» de esperanza (curarse). Devuelve false y no cambia nada si no hay bastante: nunca baja de 0.
func gastar_esperanza(n: int) -> bool:
	if n <= 0 or esperanza < n:
		return false
	esperanza -= n
	esperanza_cambiada.emit(esperanza)
	return true


## Guarda dónde reaparecer, si «orden» no es anterior al último guardado. «escena», la ruta de la escena activa.
## «a_proposito» (descansar en un memorial): se guarda aunque sea anterior, y el avance vuelve a contar desde él.
func guardar_checkpoint(t: Transform3D, orden := 1, escena := "", a_proposito := false, es_memorial := false) -> void:
	if not a_proposito and checkpoint_en(escena) and orden < checkpoint_orden:
		return
	checkpoint_es_memorial = es_memorial
	checkpoint = t
	checkpoint_orden = orden
	checkpoint_escena = escena
	hay_checkpoint = true


## ¿Hay checkpoint para esta escena?
func checkpoint_en(escena: String) -> bool:
	return hay_checkpoint and checkpoint_escena == escena


## Marca como formado el memorial «id» de la escena «escena» (ruta del .tscn), con su túmulo girado «giro» rad (en Y).
func formar_memorial(escena: String, id: StringName, giro := 0.0) -> void:
	memoriales["%s#%s" % [escena, id]] = giro


## Giro (en Y, rad) con que se formó el túmulo; 0 si no está formado.
func giro_memorial(escena: String, id: StringName) -> float:
	return float(memoriales.get("%s#%s" % [escena, id], 0.0))


func memorial_formado(escena: String, id: StringName) -> bool:
	return memoriales.has("%s#%s" % [escena, id])


func reiniciar_partida() -> void:
	memoriales.clear()
	var habia := esperanza
	esperanza = 0
	muertes_sin_esperanza = 0
	hay_checkpoint = false
	checkpoint = Transform3D.IDENTITY
	checkpoint_orden = 0
	checkpoint_escena = ""
	checkpoint_es_memorial = false
	esperanza_vista = false
	curar_visto = false
	cinematica_ruinas_vista = false
	cinematica_foso_vista = false
	cinematica_mago_vista = false
	mago_negro_vencido = false
	sombrero_inspeccionado = false
	presagio_t2_visto = false
	salva_t2_vista = false
	rodar_visto = false
	parry_visto = false
	fijar_visto = false
	rotulo_drazgas_visto = false
	if habia != 0:
		esperanza_cambiada.emit(esperanza)
	var oro_habia := oro
	oro = 0
	if oro_habia != 0:
		oro_cambiado.emit(oro, -oro_habia)
