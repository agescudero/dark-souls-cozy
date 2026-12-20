# Vida, muerte y reaparición — mecánica

> Rombos de vida, recibir daño, morir, reaparecer y reiniciar la partida. **Palabras clave:** vida, rombo, daño,
> herido, invulnerable, gracia, morir, «Has caído», reaparecer, checkpoint, punto de reaparición, reiniciar, R.

## Qué hace (para el jugador)
- La vida son rombos: 3 sin coraza, 4 con ella. Un golpe sin cubrir quita su daño, empuja, destella en rojo y deja
  unos instantes sin control y otros de invulnerabilidad.
- Al morir: «Has caído», fundido a negro y se reaparece con la vida llena.
  - **Tutorial:** en el último checkpoint (CP1, CP2) o memorial; los enemigos vivos de la zona donde se cayó vuelven a
    su puesto con la vida llena; los muertos siguen muertos.
  - **Caída al vacío:** se vuelve al último suelo firme pisado; junto a un foso no cuenta como firme (a < 1 m).
  - **En el santuario de Elanda, caer quita 1 rombo** al reaparecer en el borde, sin empujón (con el último, muerte normal). Es del tramo: `Tramo.dano_caida()`, 0 en el resto del juego. Un cadáver no se rescata.
  - **Demo:** en el último memorial formado o, si no hay, en el marcador de reaparición más cercano; morir reinicia a
    los enemigos (salvo jefes).
- **Reiniciar** (menú de pausa o R) recarga la escena y pone la partida a cero (esperanza, oro, checkpoints).
- La esperanza y el oro se conservan al morir.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Vida sin coraza / con coraza | 3 / 4 | `Jugador.vida_maxima`, `Equipo.vida_extra()` |
| Sin control tras un golpe | 0,45 s | `Jugador.t_aturdido` |
| Invulnerable tras un golpe | 0,9 s | `Jugador.t_invulnerable_herido` |
| Espera tras caer antes de reaparecer | 2,8 s | `Jugador._morir()` |
| Invulnerable al reaparecer | 1,5 s | `Jugador._reaparecer()` |
| Radio de un checkpoint | 3 m | `Checkpoint.radio` |
| Orden de checkpoints | CP1 = 1, CP2 = 2, memorial del aliado = 3; santuario: CP3 = 4, CP4 = 5, CP5 = 6 memorial de K = 7; uno automático anterior no sustituye al último; descansar en un memorial sí | `Checkpoint.orden`, `Memorial.orden`, `EstadoJuego.guardar_checkpoint()` |

## Cómo está hecho
- `Jugador._resolver_golpe()` quita vida; `_morir()` → `_reaparecer(true)`: fundido, destino (checkpoint de la escena
  en `EstadoJuego` o el marcador del grupo `reaparicion` más cercano), vida llena, señal `reaparecio(revivido)` aún en
  negro para que el nivel recoloque a los enemigos.
- Tutorial: `NivelTutorial._al_reaparecer()` → `Enemigo.reiniciar()` en la zona de la muerte.
- **Memorial:** si el punto de reaparición es un memorial (`EstadoJuego.checkpoint_es_memorial`), al volver del negro sale el mensaje narrativo «Siempre queda un rayo de esperanza» (`esperanza_rayo`), cada vez.
  Demo: `Nivel._al_reaparecer()` → `Memorial.reiniciar_enemigos()`.
- `EstadoJuego.reiniciar_partida()` lo pone todo a cero.
- Archivos: [jugador](../estructura/jugador.md), [escenario_objetos](../estructura/escenario_objetos.md) (`Checkpoint`),
  [nucleo](../estructura/nucleo.md) (`EstadoJuego`), [escenario_niveles](../estructura/escenario_niveles.md).

## Pruebas
- Guiones `tutorial_muerte`, `tutorial_reinicio`, `reinicio`, `memorial`; unitaria `prueba_estado_juego`.

## Relacionadas
- [memorial](memorial.md): el punto de reaparición y el reinicio de enemigos. [curacion_y_esperanza](curacion_y_esperanza.md).
- [enemigos](enemigos.md): `reiniciar()` y `revivir()`.

## Historia
- Tarea `tutorial-v1` (fase 5): checkpoints y muerte. Tarea `mecanica-memorial`: el memorial como punto de reaparición
  y el reinicio en la demo.
  Tarea `t2-mundo-continuo`: orden por punto y «descansar manda».
- Tarea `t3-ritual-fase1`: morir contra el mago negro reinicia la sala entera al reaparecer (`CombateMagoNegro._reiniciar_todo`; vale también con el tope a 30); la cinemática no se repite (`EstadoJuego.cinematica_mago_vista`).
