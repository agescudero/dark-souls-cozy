# Vida, muerte y reaparición — mecánica

> Rombos de vida, recibir daño, morir, reaparecer, el montón de esperanza y el reinicio del mundo. **Palabras clave:**
> vida, rombo, daño, herido, invulnerable, gracia, morir, «Has caído», reaparecer, punto de reaparición, memorial activo,
> montón, esperanza perdida, Souls, reinicio del mundo, reiniciables, reiniciar, R.

## Qué hace (para el jugador)
- La vida son rombos: 3 sin coraza, 4 con ella. Un golpe sin cubrir quita su daño, empuja, destella en rojo y deja
  unos instantes sin control y otros de invulnerabilidad.
- **Al morir** («Has caído», fundido a negro), estilo Souls (tarea `muerte-souls`):
  - **Reaparece** en el último memorial formado o descansado, con la vida llena y **1 de esperanza** (siempre, aunque
    llevara 0). Sin memorial aún: al inicio del nivel (tutorial: el inicio del campamento, sin repetir el despertar;
    demo: el marcador `reaparicion` más cercano).
  - **El montón:** lo que llevaba de esperanza queda donde cayó en una llamita grande. Al recogerlo suma su valor, suena
    el alivio (`esperanza_recuperada`) y sale «Has recuperado la esperanza». Si se muere antes de recogerlo, **se
    pierde para siempre** y se crea uno nuevo con lo que se llevaba (con 0, ninguno).
  - **El mundo se reinicia** en el sitio (sin recargar la escena): ver [Reinicio del mundo](#reinicio-del-mundo).
  - **Caída al vacío:** se vuelve al último suelo firme pisado; junto a un foso no cuenta como firme (a < 1 m). Se cae al vacío por debajo de −6, salvo donde el tramo lo sube (`Tramo.cota_rescate()`: en el vado del tramo 5, +1,5, y rescata sin daño). Durante el rescate no se le puede herir (`esta_vivo()` es falso).
  - **En el santuario de Elanda, caer quita 1 rombo** al reaparecer en el borde, sin empujón (con el último, muerte normal). Es del tramo: `Tramo.dano_caida()`, 0 en el resto del juego. Un cadáver no se rescata.
- **Reiniciar** (menú de pausa o R) recarga la escena y pone la partida a cero (esperanza, montón, oro, memorial activo).
- El oro se conserva al morir.

## Reinicio del mundo
Lo hace `ReinicioMundo.ejecutar()` con la pantalla en negro, al morir (`Jugador._reaparecer(true)`) **y al descansar o
formar un memorial** (`Memorial._descansar()`), con las mismas reglas.
- **Vuelven a su puesto con la vida llena** (vivos o muertos) los enemigos que dicta `ReglasReinicio.se_reinicia`: ni
  jefes, ni los marcados `reinicio_memorial = false`, ni los de la **zona de un memorial formado**.
  `reinicio_memorial = false` significa hoy «lo reinicia su propio encuentro» (los del tutorial) o «lacayo de jefe».
- **Se borran:** proyectiles, llamitas soltadas por enemigos y no recogidas (meta `suelta_por_enemigo`) y monedas sin recoger.
- **Todo lo del grupo `reiniciables` atiende `reiniciar_mundo()`:** `Destructible` (las vasijas y cajas rotas vuelven
  enteras, con su oro; al romperse se ocultan, ya no se borran) y cada encuentro: `TutorialCombate` (el esqueleto del
  claro vuelve a dormir), `SecuenciaRuinas` (B vuelve a su puesto y espera), `TramoRuinasCombates` (patio y plaza),
  `TramoRuinasArqueros` (emboscada, G1–G3, línea de la galería), `SecuenciaFoso` (los magos, si K no está enterrado) y
  `CombateMagoNegro` (sala, nueve esqueletos y jefe desde la fase 1, solo si murió en pleno combate y no está vencido).
- **No se repiten:** cinemáticas y avisos ya vistos (`EstadoJuego.cinematica_*_vista`, `presagio_t2_visto`,
  `rodar_visto`…), el jefe vencido, los memoriales formados y su zona. Las **llamitas fijas** del tutorial
  (`LlamitaClaro`, `LlamitaF1`, `LlamitaE2`, `LlamitaA2`, `LlamitaRuinas`, `LlamitaFoso`) caen **una sola vez por
  partida** (`EstadoJuego.llamitas_fijas`, `ReinicioMundo.toca_soltar_fija()`); sin recoger, siguen donde cayeron.
- El trigger del umbral de los arqueros (`salva_disparada`, local) sí se repite; `EstadoJuego.salva_t2_vista` solo
  recuerda que ya se vio la primera salva.

- **Excepción del ejército (`t5-ejercito`):** sus ocho llevan `reinicio_memorial = false` y los devuelve `Ejercito.reiniciar_mundo()` (todos, o ninguno si ya están vencidos).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Vida sin coraza / con coraza | 3 / 4 | `Jugador.vida_maxima`, `Equipo.vida_extra()` |
| Sin control tras un golpe | 0,45 s | `Jugador.t_aturdido` |
| Invulnerable tras un golpe | 0,9 s | `Jugador.t_invulnerable_herido` |
| Espera tras caer antes de reaparecer | 2,8 s | `Jugador._morir()` |
| Invulnerable al reaparecer | 1,5 s | `Jugador._reaparecer()` |
| Esperanza al reaparecer | 1 | `ReglasReinicio.ESPERANZA_AL_REAPARECER`, `EstadoJuego.dar_esperanza_inicial()` |
| Valor del montón | todo lo llevado (0 = ninguno) | `ReglasReinicio.monton_al_morir()`, `EstadoJuego.perder_esperanza()` |
| Montón | llamita con `ESCALA_GRANDE` 1,7, luz `ALCANCE_GRANDE`/`ENERGIA_GRANDE`, imán 2,5 m, sin espera | `LlamaEsperanza.soltar_monton()`, `MontonEsperanza` |
| Dónde se deja el montón | punto pisable más cercano a ≥ 0,3 m del borde | `AparicionEsperanza.punto_de_aparicion()` desde `Jugador._dejar_monton()` |
| Sitio de reaparición | último memorial formado/descansado (`memorial_activo`), si no el marcador `reaparicion` (tutorial: «Inicio», con meta `mirar`) | `EstadoJuego.fijar_memorial_activo()`, `Jugador._reaparecer()` |

## Cómo está hecho
- `Jugador._resolver_golpe()` quita vida; `_morir()` → `_dejar_monton()` (esperanza a 0 y montón nuevo en el registro) →
  señal `murio` → a los 2,8 s `_reaparecer(true)`: fundido, destino, vida llena, 1 de esperanza,
  `ReinicioMundo.ejecutar()`, `MontonEsperanza.sincronizar()` y señal `reaparecio(revivido)` aún en negro.
  Si hay memorial activo, sale el mensaje «Siempre queda un rayo de esperanza» (`esperanza_rayo`), cada vez.
- `EstadoJuego` guarda `memorial_activo`, `monton` (`{escena, posicion, valor}`) y `llamitas_fijas`; el montón de otra escena
  se descarta (`MontonEsperanza.sincronizar()`, también al arrancar el jugador).
- `ReinicioMundo` (estático) y `ReglasReinicio` (pura, con `prueba_estado`).
- Archivos: [jugador](../estructura/jugador.md), [escenario_objetos](../estructura/escenario_objetos.md),
  [nucleo](../estructura/nucleo.md) (`EstadoJuego`), [escenario_niveles](../estructura/escenario_niveles.md).

## Pruebas
- Unitarias `prueba_estado`.
- Guiones `muerte_souls` (demo), `tutorial_muerte`, `reinicio`, `tutorial_memorial`, `t2_muerte_plaza`,
  `t2_salvas`, `t3_muerte_jefe`.

## Relacionadas
- [memorial](memorial.md): el punto de reaparición y el reinicio del mundo al descansar. [curacion_y_esperanza](curacion_y_esperanza.md).
- [enemigos](enemigos.md): `reiniciar()`, `revivir()` y `volver_a_dormir()`.

## Historia
- Tarea `tutorial-v1` (fase 5): checkpoints y muerte. Tarea `mecanica-memorial`: el memorial como punto de reaparición
  y el reinicio en la demo. Tarea `t2-mundo-continuo`: orden por punto y «descansar manda».
- Tarea `t3-ritual-fase1`: morir contra el mago negro reinicia la sala entera al reaparecer (`CombateMagoNegro._reiniciar_todo`; vale también con el tope a 30); la cinemática no se repite (`EstadoJuego.cinematica_mago_vista`).
- Tarea `muerte-souls`: muerte tipo Souls. Los `Checkpoint` desaparecen (reaparición solo en memoriales o al inicio); la
  esperanza no se conserva: se deja en un montón y se reaparece con 1; el mundo se reinicia en el sitio (también al
  descansar) y las vasijas vuelven.
