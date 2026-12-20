class_name ReinicioMundo
extends RefCounted
## El mundo vuelve a su sitio (tarea muerte-souls), con la pantalla en negro, en el sitio y sin recargar la escena: lo
## llama el caballero al reaparecer tras morir (Jugador._reaparecer) y el memorial al descansar (Memorial._descansar).
##   - Enemigos: los que dicta ReglasReinicio (ni jefes, ni lacayos, ni los de la zona de un memorial formado) vuelven a su
##     puesto con la vida llena. Los que llevan «reinicio_memorial = false» los devuelve su propio encuentro.
##   - Proyectiles, llamitas soltadas por enemigos y monedas sin recoger: se borran.
##   - Todo lo del grupo «reiniciables» atiende reiniciar_mundo(): vasijas y cajas, y cada encuentro (triggers y
##     temporizadores a cero). Las cinemáticas y avisos ya vistos (EstadoJuego) no se repiten.

const GRUPO := &"reiniciables"
const META_SUELTA := &"suelta_por_enemigo"  ## marca de las llamitas que suelta un enemigo (las fijas no la llevan)


static func ejecutar(arbol: SceneTree) -> void:
	for n: Node in arbol.get_nodes_in_group(&"enemigos"):
		var e := n as Enemigo
		if e and se_reinicia(arbol, e):
			e.revivir()
	for p: Node in arbol.get_nodes_in_group(&"proyectiles"):
		p.queue_free()
	for l: Node in arbol.get_nodes_in_group(&"llamas_esperanza"):
		if l.has_meta(META_SUELTA) and not (l as LlamaEsperanza).es_monton:
			l.queue_free()
	for m: Node in arbol.get_nodes_in_group(&"monedas"):
		m.queue_free()
	for r: Node in arbol.get_nodes_in_group(GRUPO):
		if r.has_method(&"reiniciar_mundo"):
			r.call(&"reiniciar_mundo")


## ¿Vuelve este enemigo a su puesto con el reinicio general?
static func se_reinicia(arbol: SceneTree, e: Enemigo) -> bool:
	return ReglasReinicio.se_reinicia(e.jefe, e.reinicio_memorial, e.zona, zonas_con_memorial(arbol))


## ¿Lo reinicia el encuentro que lo gobierna (marcado «reinicio_memorial = false» pero no jefe ni lacayo)? Los
## encuentros lo consultan para respetar la zona de un memorial formado.
static func zona_protegida(arbol: SceneTree, zona: StringName) -> bool:
	return zona != &"" and zonas_con_memorial(arbol).has(zona)


## Zonas con un memorial formado: su gente se limpió para poder usarlo y no vuelve.
static func zonas_con_memorial(arbol: SceneTree) -> Array:
	var zonas := []
	for n: Node in arbol.get_nodes_in_group(&"memoriales"):
		var m := n as Memorial
		if m and m.esta_formado():
			zonas.append(m.zona())
	return zonas


## Las llamitas fijas del tutorial caen una sola vez por partida: ¿hay que soltar ahora la «id»? Solo la primera vez
## (la marca de EstadoJuego.llamitas_fijas); si el enemigo revive y vuelve a morir, no suelta otra.
static func toca_soltar_fija(arbol: SceneTree, id: StringName) -> bool:
	return not EstadoJuego.soltar_llamita_fija(MontonEsperanza.escena_actual(arbol), id)
