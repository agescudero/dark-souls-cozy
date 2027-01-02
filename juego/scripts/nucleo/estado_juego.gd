extends Node
## Autoload «EstadoJuego»: lo que la partida recuerda aunque cambie o se recargue la escena (≈ un bean singleton de
## Spring con estado de sesión). Un autoload es un nodo que Godot crea al arrancar y no borra al cambiar de escena:
## por eso puede guardar estado sin usar «static var» (ver docs/arquitectura.md).
##
##   - esperanza: las llamitas recogidas; curarse gasta una. Al morir queda en un montón y se reaparece con 1; se conserva al pasar a
##     la demo.
##   - memorial_activo: dónde reaparecer al morir (Memorial lo fija; Jugador._reaparecer lo usa), solo en su escena. El montón
##     de esperanza que deja la muerte (muerte-souls) y las llamitas fijas ya soltadas.
##   - indicadores de lo que ya se ha visto: el mensaje de la primera llamita y la cinemática de las ruinas, para no
##     repetirlos.
##   - oro: las monedas recogidas (tarea mas-mejoras-tutorial). Se conserva siempre, también al morir y al pasar a la
##     demo; gastar_oro() es para los comerciantes futuros.
##   - muertes_sin_esperanza: el contador global del seguro del sorteo de esperanza (tarea esperanza-enemigos). No se
##     toca al morir el caballero ni al descansar; sí con «Reiniciar».
## reiniciar_partida() lo pone todo a cero (lo llama «Reiniciar», desde la pausa o con R).

signal esperanza_cambiada(total: int)
signal oro_cambiado(total: int, cambio: int)
signal monton_cambiado  ## el montón de esperanza se creó, se recogió o se perdió (muerte-souls)

## Montar los niveles por proximidad (tarea carga-por-proximidad). Solo al jugar: con el piloto o con un guion suelto
## (unitarias, utilidades), de golpe, salvo que se pida lo contrario. No es de la partida: «Reiniciar» no lo toca.
var carga_gradual := not ("--piloto" in OS.get_cmdline_user_args() or "--script" in OS.get_cmdline_args()
		or "-s" in OS.get_cmdline_args())
var esperanza := 0
var avance: StringName = &""  ## punto al que saltar al empezar el tutorial (opción «Avanzar» del menú); NivelTutorial lo consume
var oro := 0
## Último memorial formado o descansado (muerte-souls): {escena, id, transform}. Vacío = ninguno: se reaparece al inicio.
var memorial_activo := {}
## Montón de esperanza dejado al morir (muerte-souls): {escena, posicion, valor}. Vacío = no hay. Morir de nuevo sin
## recogerlo lo pierde para siempre.
var monton := {}
var llamitas_fijas := {}  ## «<escena>#<id>» de las llamitas fijas del tutorial ya soltadas: cada una cae una vez por partida
var tablones_descenso := false  ## el hoyo del zarzal ya está abierto (t5-zarzal)
var refugiado_descenso := false  ## el niño del árbol hueco ya está a salvo (t5-refugiado)
var muertes_sin_esperanza := 0  ## muertes seguidas con sorteo encendido y sin premio (ver SorteoEsperanza)
var esperanza_vista := false  ## ya salió el mensaje de la primera llamita
var curar_visto := false  ## ya salió el aviso «Cúrate con Y» (poca vida; una sola vez en toda la partida)
var cinematica_ruinas_vista := false
var cinematica_foso_vista := false  ## ya cayó K en la sala del foso (tutorial 02, ⑯): la cinemática es una sola vez
var cinematica_mago_vista := false  ## ya se vio el ritual interrumpido en la cámara de la llama (tutorial 03, ④): la cinemática es una sola vez
var mago_negro_vencido := false  ## el mago negro cayó (tutorial 03, ⑨): al recargar, la cámara de la llama ya no repite el combate
var sombrero_inspeccionado := false  ## ya se inspeccionó su sombrero (⑨): se tienen la túnica y el bastón y los sellos están apagados
var cristal_pila_roto := false  ## ya se rompió con magia el cristal de la pila (tutorial 04, ③): los sellos de la cámara de la llama están apagados y la pila, vacía
var cristal_sello_oeste_roto := false  ## ya se rompió el cristal oeste (CO) de la sala del sello (tutorial 04, ⑧): su hilo recogido y su mitad del sello apagada
var cristal_sello_este_roto := false  ## ídem, el cristal este (CE)
var puerta_sello_abierta := false  ## la puerta grande de la sala del sello ya se hundió (tutorial 04, ⑨)
var ejercito_vencido := false  ## cayeron los ocho del descenso (tutorial 05, ⑨): no vuelven nunca (Ejercito)
var panoramica_vista := false  ## ya empezó la panorámica de Lordania del mirador (tutorial 04, ⑩): una vez por partida; el «Continuará…» de la bajada la exige
var vista_arcana_vista := false  ## ya se reveló por primera vez un conjunto arcano con la túnica (vista arcana): una vez por partida; la deriva de cámara de ④ la usa
var primer_fuego_visto := false  ## ya hizo el gesto de mirar el bastón antes de su primer disparo (tutorial 04, ③): una vez por partida
var presagio_t2_visto := false  ## ya cayó la flecha del presagio (tutorial 02, ⑧): una sola vez
var salva_t2_vista := false  ## ya sonó la primera salva en cámara lenta (⑪): una sola vez
var rodar_visto := false  ## ya rodó en el tutorial 02 tras el aviso de rodar (⑪)
var parry_visto := false  ## ya contraatacó con un parry en las ruinas: su lección no vuelve a salir
var fijar_visto := false  ## ya fijó a un enemigo en el combate del claro: su aviso «Fija al enemigo» no vuelve a salir
var despertar_visto := false  ## ya salió la cinemática del despertar del caballero (tutorial ①): una sola vez por partida
var rotulo_drazgas_visto := false  ## ya salió «Ruinas Drazgas» al cruzar el arco: una sola vez
var titulo_descenso_visto := false  ## ya salió «El Descenso de los Caídos» al empezar el tramo 5: una vez por partida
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


## Marca «id» como el último memorial formado o descansado de «escena»; «t», su punto de reaparición.
func fijar_memorial_activo(escena: String, id: StringName, t: Transform3D) -> void:
	memorial_activo = {"escena": escena, "id": id, "transform": t}


## ¿Hay un memorial al que volver en esta escena?
func memorial_activo_en(escena: String) -> bool:
	return not memorial_activo.is_empty() and memorial_activo["escena"] == escena


## Al empezar a morir: el montón viejo sin recoger se pierde para siempre; lo que se llevaba (si algo) forma un montón
## nuevo en «posicion»; la esperanza queda a 0. Devuelve el valor del montón nuevo (0 = no hay).
func perder_esperanza(escena: String, posicion: Vector3) -> int:
	monton = {}
	var valor := ReglasReinicio.monton_al_morir(esperanza)
	if valor > 0:
		monton = {"escena": escena, "posicion": posicion, "valor": valor}
	if esperanza != 0:
		esperanza = 0
		esperanza_cambiada.emit(esperanza)
	monton_cambiado.emit()
	return valor


## Al reaparecer: la esperanza vale 1, se llevara lo que se llevara (la curación mínima).
func dar_esperanza_inicial() -> void:
	if esperanza == ReglasReinicio.ESPERANZA_AL_REAPARECER:
		return
	esperanza = ReglasReinicio.ESPERANZA_AL_REAPARECER
	esperanza_vista = true  # ya sabe qué es la esperanza: el mensaje de la primera llamita no sale por esta
	esperanza_cambiada.emit(esperanza)


## Olvida el montón sin sumar nada (era de otra escena).
func descartar_monton() -> void:
	if monton.is_empty():
		return
	monton = {}
	monton_cambiado.emit()


func hay_monton_en(escena: String) -> bool:
	return not monton.is_empty() and monton["escena"] == escena


## Se recoge el montón: suma su valor y el registro se borra. Devuelve lo recuperado (0 si no había).
func recoger_monton() -> int:
	if monton.is_empty():
		return 0
	var valor: int = monton["valor"]
	monton = {}
	sumar_esperanza(valor)
	monton_cambiado.emit()
	return valor


## ¿Se ha soltado ya la llamita fija «id» de esta escena? Si no, la marca (devuelve false: «suéltala ahora»).
func soltar_llamita_fija(escena: String, id: StringName) -> bool:
	var clave := "%s#%s" % [escena, id]
	if llamitas_fijas.has(clave):
		return true
	llamitas_fijas[clave] = true
	return false


## ¿Está ya marcada la llamita fija «id»? Solo consulta (la del hoyo del zarzal se marca al recogerla).
func llamita_fija_soltada(escena: String, id: StringName) -> bool:
	return llamitas_fijas.has("%s#%s" % [escena, id])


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
	memorial_activo = {}
	llamitas_fijas = {}
	tablones_descenso = false
	refugiado_descenso = false
	if not monton.is_empty():
		monton = {}
		monton_cambiado.emit()
	var habia := esperanza
	esperanza = 0
	muertes_sin_esperanza = 0
	esperanza_vista = false
	curar_visto = false
	cinematica_ruinas_vista = false
	cinematica_foso_vista = false
	cinematica_mago_vista = false
	mago_negro_vencido = false
	sombrero_inspeccionado = false
	cristal_pila_roto = false
	cristal_sello_oeste_roto = false
	cristal_sello_este_roto = false
	puerta_sello_abierta = false
	ejercito_vencido = false
	panoramica_vista = false
	vista_arcana_vista = false
	primer_fuego_visto = false
	presagio_t2_visto = false
	salva_t2_vista = false
	rodar_visto = false
	parry_visto = false
	fijar_visto = false
	despertar_visto = false
	rotulo_drazgas_visto = false
	titulo_descenso_visto = false
	if habia != 0:
		esperanza_cambiada.emit(esperanza)
	var oro_habia := oro
	oro = 0
	if oro_habia != 0:
		oro_cambiado.emit(oro, -oro_habia)
