# El vado bajo el fuego de dos magos

- **Tarea:** `t5-vado`
- **Estado:** implementada
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> El vado bajo el fuego de dos magos. Lee docs/niveles/tutorial_05_prompt.md, beat ⑩ y §7. Fichas: proyectiles,
> vida_muerte_reaparicion, enemigos.
>
> Alcance:
> - M1 y M2 por turnos (una bola cada 2,6 s en total) y el del escudo en la orilla norte, que no cruza.
> - Caer al agua: rescate a la orilla sin daño; los magos esperan 1,5 s; las piedras no cuentan como suelo firme.
> - Trigger en z = 76, sin sigilo.
> - El fuego de los magos hiere al del escudo, como hoy.
> - suelta_esperanza = true en los tres. Reinicio con ReinicioMundo.
>
> Hecha cuando: cruzo saltando y devolviendo bolas; una bola suya puede dar al del escudo; caer al agua me devuelve a
> la orilla sin daño; puedo pasar corriendo sin matarlos. Guion t5_vado.

## Resumen

Se pone el encuentro del beat ⑩ en el tramo 5, ya construido en greybox: dos magos en la orilla norte que tiran por
turnos y un esqueleto con escudo que espera al final de las piedras. El jugador cruza saltando y devolviendo bolas;
caer al agua no le quita nada.

## Experiencia de juego buscada

Un salto con consecuencias suaves. Desde la orilla sur se ven los dos magos y el escudo que aguarda. Cada bola se ve
venir: se para en una piedra, se devuelve o se salta a la siguiente. Fallar un salto es un remojón y otro intento, con
un respiro antes de la siguiente bola. Las segundas veces es un trámite corto: se puede cruzar corriendo sin pelear.

## Alcance

- **Incluye:** los tres esqueletos, su director de turnos, el trigger, la cámara de lejos, el reinicio, la muerte de
  los enemigos que caen al agua, la invulnerabilidad durante el rescate, el guion `t5_vado` y las fichas.
- **No incluye:** el brasero de (52,6, 59), niebla, luces y sonidos (`t5-atmosfera`); memoriales (`t5-ejercito`);
  modelos o clips nuevos; textos o avisos nuevos (devolver el fuego ya se enseñó en la sala del foso).

## Diseño

Coordenadas **locales del tramo 5**. Las piedras, el agua, el rescate sin daño (`TramoDescenso.cota_rescate()`,
`suelo_seguro()`) y el avance «vado» (42, 82) ya existen.

### Los tres
| Quién | Escena | Puesto (x, z) | Vida | Mira a |
|---|---|---|---|---|
| M1 | `esqueleto_mago.tscn` | (42, 61) | 2 | el sur |
| M2 | `esqueleto_mago.tscn` | (50,5, 61,5) | 2 | el sur |
| Escudo | `esqueleto.tscn` | (46, 62) | 3 | el sur |

Los tres: `zona` `t5_vado`, `sigilo = false`, `suelta_esperanza = true`, `reinicio_memorial = false` (los reinicia su
encuentro), sin rearme.

### Conducta
- **Trigger:** el encuentro empieza cuando el caballero está vivo, con control, en `t5_vado` y con **z ≤ 76** (a todo lo
  ancho de la orilla). Cubre también volver desde el norte.
- **Magos:** bajo un `DirectorDisparos` en modo turnos, una bola cada **2,6 s en total** (con dos o con uno). La primera
  bola se pide a 1,0 s del trigger. Antes del trigger no disparan.
- **Sin exigir línea libre:** el director del vado pide el turno aunque el del escudo esté en medio (hoy se saltaría el
  turno y su fuego nunca le daría). Los otros directores no cambian.
- **Se para** si el caballero muere, está en el rescate o sale de `t5_vado`; al volver, 1,0 s de espera; tras un
  rescate, **1,5 s**.
- **Del escudo:** conducta normal de espadachín. Espera en su puesto, ve al caballero a 7 m y se acerca al borde; no
  cruza (no salta ni sale de su zona). Nada de interponerse a propósito.
- **Fuego amigo:** como hoy (`DANO_AMIGO` 2). Con el del escudo en (46, 62), sus magos le dan sobre todo cuando el
  caballero, ya en la orilla norte, lo pone entre ellos y él. La bola devuelta va al fijado o al enemigo más cercano del
  cono, así que desde las piedras suele ir a por él si no hay nada fijado.

### Al agua
- **El caballero:** como hoy (rescate, 0 de daño). Nuevo: **no se le puede herir** mientras dura el rescate.
- **Un enemigo** que cae por debajo de la cota de rescate del nivel (en el vado, +1,5) **se desmorona** y sortea
  esperanza como cualquier muerte; la llamita aparece en la orilla, no en el agua. Fuera del vado la cota sigue en −6.

### Cámara
De lejos (como la sala del foso) y desplazada un 60 % hacia el punto medio de los magos (`peso_encuadre`) mientras el
encuentro está en marcha, el caballero está en `t5_vado` y queda algún mago vivo.

### Reinicio
Con `ReinicioMundo` (al morir o descansar): grupo `reiniciables`, los tres vuelven a su puesto con vida llena, el
director se para y hay que volver a cruzar el trigger.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cadencia total | 2,6 s | sí (export) | `EncuentroVado` |
| Primera bola / al volver | 1,0 s | sí (export) | `EncuentroVado` |
| Espera tras rescate | 1,5 s | sí (export) | `EncuentroVado` |
| Línea del trigger | z = 76 | sí | `MapaDescenso` |
| Puestos | tabla de arriba | sí | `MapaDescenso` |

### Casos límite
- Pasar corriendo: al salir a `paso_zarzal` los magos callan y el del escudo vuelve; las bolas en vuelo siguen.
- Matar al del escudo primero, o a un mago: la cadencia sigue siendo 2,6 s.
- Muertos los dos magos: cámara normal; el del escudo sigue peleando.
- Bloquear en una piedra empuja ~0,2 m; recibir una bola, ~0,7 m (puede tirarte: no quita vida extra).
- Morir con el último rombo en una piedra: manda la muerte, no el rescate (como hoy).
- Pausa: director y esperas se congelan. Armas guardadas: no es zona poblada.
- Sin memorial en `t5_vado`: la zona nunca queda «limpia» para siempre.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Conducta del escudo | Normal | Interponerse: tapa las bolas a devolver y es conducta nueva. Tapar el desembarco: sus magos apenas le dan | Álvaro |
| Enemigo al agua | Se desmorona | Volver al puesto; freno en el borde | Álvaro |
| Cámara | De lejos | Normal: un mago puede quedar al borde | Álvaro |
| Ancho del trigger | Toda la orilla | x 40–44: en z = 76 la orilla llega a x ≈ 50,5 y se rodearía | Claude, avisado |
| Turnos sin línea libre | Sí, solo en el vado | Regla actual: el turno se salta con el escudo en medio | Claude, avisado |
| Cadencia con un mago | 2,6 s | Acelerar o frenar: la petición dice «en total» | Claude, avisado |
| Golpes durante el rescate | Invulnerable | Borrar las bolas: no cubre el fundido | Claude, avisado |
| Código del encuentro | Nodo propio `EncuentroVado` | Dentro de `TramoDescenso`: choca con las otras tareas del tramo | Claude |

## Impacto en lo existente

- El documento del nivel dice «el del escudo está en medio», pero en (46, 62) queda a ≥ 3 m de toda línea
  mago → piedras (la explosión llega a 0,75 m). Se mantiene el puesto y se corrige la frase en §4 ⑩.
- `t5_recorrido` y `t5_limites` cruzan y se caen en el vado: `TramoDescenso.apagar()` pasa a apagar también el
  encuentro (quitar los tres y parar el director).
- La regla «enemigo al agua» toca `enemigo.gd`: afecta a todos los niveles solo donde la cota de rescate no es −6 (hoy,
  el vado). La llamita: el rayo sale 1,2 m por encima del último suelo (`AparicionEsperanza._ARRIBA`); si ese último
  suelo es el lecho (+1,0), no encuentra la orilla (+2,8). No se actualiza `ultimo_suelo` donde el nivel veta con
  `suelo_seguro()`.
- Otras tareas del tramo 5 abiertas en sus ramas (`t5-titulo-caido`, `t5-tabas-vigia`, `t5-ejercito`,
  `troncos-rodantes`) tocarán `tramo_descenso.gd` y `mapa_descenso.gd`: choques pequeños al fusionar. El memorial desde
  el que se vuelve a cruzar («ejercito») lo pone `t5-ejercito`; hasta entonces se prueba con el avance «vado».

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/encuentro_vado.gd` (nuevo) | Los tres, director, trigger, cámara, reinicio. Modelo: `tramo_ruinas_magos.gd` |
| `juego/scripts/escenario/tramo_descenso.gd` | Crea el encuentro; `apagar()` |
| `juego/scripts/escenario/mapa_descenso.gd` | Puestos y línea del trigger |
| `juego/scripts/personajes/director_disparos.gd` | `@export var exige_linea := true`, mirado en `_dar_turno()` |
| `juego/scripts/personajes/enemigo.gd` | Cota de rescate en `_physics_process()`; `ultimo_suelo` |
| `juego/pruebas/guiones/t5_vado.gd` (nuevo), `juego/pruebas/cobertura.txt` | Guion |
| `juego/pruebas/unitarias/prueba_mapas_descenso.gd` | Puestos y trigger |
| `docs/niveles/tutorial_05_prompt.md` §4 ⑩ | «en medio» y ancho del trigger |

## Conocimiento

- **Leer para implementar:** `mecanicas/enemigos.md`, `mecanicas/proyectiles.md`,
  `mecanicas/vida_muerte_reaparicion.md`, `estructura/escenario_tramos.md`, `estructura/personajes.md`,
  `estructura/pruebas.md`.
- **Actualizar al terminar:** `escenario_tramos` (`EncuentroVado`), `enemigos` (vado, turnos sin línea, muerte en el
  agua), `proyectiles`, `vida_muerte_reaparicion` (invulnerable en el rescate), `pruebas` (`t5_vado`).
- **Corregido durante el refinado:** `mecanicas/proyectiles.md` (el fuego amigo solo constaba en «Historia»: ahora
  está en «Qué hace» y en la tabla).

## Arte y sonido

No aplica: modelos, clips y sonidos existentes.

## Plan de implementación

1. `MapaDescenso` (puestos, trigger) y su unitaria.
2. `exige_linea` en el director; `EncuentroVado` con los tres, turnos, trigger y reinicio; `apagar()`.
3. Cámara de lejos.
4. Muerte de enemigos en el agua y sitio de la llamita; invulnerabilidad en el rescate.
5. Guion `t5_vado`, `cobertura.txt`; pasar `t5_recorrido` y `t5_limites`.
6. Capturas o GIF del cruce para Álvaro.
7. Documento del nivel y fichas; `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Nadie dispara antes de z = 76; después, una bola cada 2,6 s alternando M1 y M2 (con un mago vivo,
  igual). · `t5_vado`
- [ ] **CA2** — Se cruza por las tres piedras y una bola parada con parry vuelve y hiere. · `t5_vado`; Álvaro
- [x] **CA3** — Una bola de un mago quita 2 al del escudo cuando está en medio, y el turno no se salta. · `t5_vado`
- [x] **CA4** — Caer al agua: orilla, mismos rombos, invulnerable durante el rescate, siguiente bola ≥ 1,5 s después.
  · `t5_vado`
- [x] **CA5** — El del escudo no cruza; empujado al agua, muere y su llamita queda en la orilla. · `t5_vado`
- [ ] **CA6** — Se llega a `paso_zarzal` sin matar a nadie y dejan de disparar. · `t5_vado`; Álvaro
- [x] **CA7** — Los tres sueltan esperanza (`suelta_esperanza`) y vuelven tras morir el caballero. · `t5_vado`
- [x] **CA8** — Cámara de lejos solo mientras toca; se leen los dos magos. · `t5_vado`; captura
- [x] **CA9** — `pruebas.bat cambios` en verde.

Evidencia: `t5_vado` 23/23 (CA1, CA3, CA4, CA5, CA7). CA9: batería `cambios` completa con tres fallos, resueltos o explicados en `PROGRESO.md`. CA2 y CA6 pasan en el guion y falta que Álvaro los juegue. CA8: se ven los dos magos desde la orilla sur (`t5_vado` 27/27; `arte/previews/tutorial_05/vado/v3/`).

## Pruebas

- Guion nuevo `t5_vado` (CA1–CA8): necesita un encuentro que ningún guion tiene; corto, para no pasar de 10 min la
  batería.
- Unitaria `prueba_mapas_descenso`: puestos pisables, en `t5_vado` y fuera del agua.
- Romper a propósito: trigger en x 40–44; `exige_linea` a true; sin la cota en `enemigo.gd`; sin `_t_gracia` en el
  rescate; `suelta_esperanza` a false.

## Riesgos

- Con 2,6 s y una piedra de 1,6 m el cruce puede ser muy fácil o agobiante: se ajusta jugando.
- El del escudo en el borde puede quedar encima de la última salida (44,8, 66,1 → orilla): si tapa el desembarco más de
  la cuenta, retrasar su puesto.

## Preguntas abiertas

- (ninguna)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — CA8: la cámara se desplaza hacia los magos (Álvaro lo aprueba); estado implementada.
- 2026-12-22 — implementada salvo CA8, pendiente de decisión. Cambios técnicos: `DirectorDisparos.no_tapan` en vez de «sin línea libre» (así M1 no tira a través de M2); `jugador.gd` sin cambios (en el rescate ya no se le puede herir); `TramoDescenso.suelo_seguro()` veta también el cauce.
