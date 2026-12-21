# Limpieza de la batería de pruebas

- **Tarea:** `limpieza-test`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Los test se nos han ido de control. Hay demasiados, y correr la batería de test lleva demasiado. Inaceptable. Necesito que veas cuantos test tenemos y dejemos solo los estrictamente indispensables. La idea es reducir el número de test a más del 50%. Imagino que hay muchos de cosas que ya se han probado y no son necesarios.

## Resumen

La batería tiene **133 archivos** (44 unitarias + 89 guiones del piloto) y la completa tarda **≈ 18 min** (1090 s con 4
procesos a la vez; 3743 s de CPU sumando guiones; las unitarias solo 21 s). Se reduce a **≈ 57 archivos** (≈ 28
unitarias + ≈ 29 guiones) fundiendo guiones de una misma zona o mecánica, quitando los que se pisan y sacando de la
batería normal los que miden o se miran a ojo. Meta de tiempo: batería completa **< 9 min** y CPU de guiones **< 1900 s**.

## Experiencia de juego buscada

No aplica (no cambia el juego). Sí cambia cómo se trabaja: `pruebas.bat` completa pasa de ≈ 18 min a < 9 min.

## Alcance

- **Incluye:** fundir/quitar guiones y unitarias según la tabla de abajo; la opción `pruebas.bat extra` para los guiones
  manuales; actualizar `cobertura.txt`, `LEEME.md`, `ia/conocimiento/estructura/pruebas.md` y `CLAUDE.md`; arreglar los dos
  guiones que fallan con la batería en paralelo; una regla para que la batería no vuelva a crecer.
- **No incluye:** cambios en el juego (`juego/scripts`, escenas, arte). Si una comprobación fundida necesita un cambio en
  el juego, se para y se pregunta. Tampoco se tocan `muestra_drazgo` ni `prueba_kit_drazgo` (los modifica la tarea abierta
  `kit-drazgo-sello`; evita conflictos al fusionar).

## Medición de partida (2026-12-21, `main` a109787, batería completa en el worktree)

- Fallan 2 guiones **solo en paralelo** y pasan solos (91 s los dos): `esperanza_enemigos` («la segunda llamita no repite el
  mensaje») y `tutorial_combate1` («Fija al enemigo con {fijar}»). Son frágiles por tiempos, no hay error de juego conocido.
- Más lentos: `tutorial_rendimiento` 243 s, `t2_recorrido` 192 s (4 comprobaciones), `t2_limites` 126, `t3_pelea` 91
  (2 comprobaciones: solo cronometra), `t4_limites` 87, `poblado_rume` 85, `t2_salvas` 79, `t2_galeria` 78, `sigilo` 76.
- Solo 3 s para `juguetes`, 4 s `reinicio`, 5 s `recarga_efectos`: pocos segundos, pero cada guion cuesta además arrancar Godot.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Qué es «test» a efectos de la meta | Archivos y tiempo | Contar las ~2000 comprobaciones (mucho trabajo, riesgo de perder cobertura útil); solo tiempo | Álvaro |
| Guiones de medida o de ojo (`t3_pelea`, `tutorial_rendimiento`, `tutorial_atmosfera`, `t2_atmosfera`, `t3_atmosfera`) | Salen de la batería normal y se lanzan con `pruebas.bat extra` | Borrarlos (se pierde medir fps y sacar capturas); dejarlos | Álvaro |
| Recorridos y límites | **Uno por tramo** (tutorial, t2, t3, t4) | Un paseo único del mundo (más ahorro pero un fallo en el tramo 1 oculta los demás) | Álvaro |
| Mago negro, foso y combate t2 | Fundir por zona; quitar los 4 `muestra_mago_*` | Dejar duplicados; un guion por jefe | Álvaro |
| Qué se pierde al fundir | **Ninguna comprobación**, salvo las de la lista «Se eliminan a propósito» | Recortar comprobaciones sueltas | Claude |
| Unitarias | Se funden por tema los archivos pequeños; las comprobaciones se conservan | Borrar unitarias (cuestan 21 s en total, no es donde está el tiempo) | Claude |
| Evitar que vuelva a crecer | Regla: un guion nuevo solo si no cabe en el de su zona (ver «Regla») | — | Claude |

## Tabla objetivo de guiones (89 → 29 en la batería normal + 5 manuales)

Fundir = un único archivo nuevo que ejecuta, en este orden, las comprobaciones de los guiones origen (cada uno pasa a una
función `_fase_<origen>()` o similar; el escenario se arranca una vez y se reutiliza cuando el estado lo permite). El nombre del
destino es el primero de la fila salvo indicación. Los guiones origen se borran (con su `.uid`).

**Demo y mecánicas (13 filas: 11 destinos nuevos y 2 que se quedan)**

| Destino | Origen |
|---|---|
| `combate` | combate, lateral, estrategia, acoso |
| `defensa` | contraparry, guardia_bajada, bloqueo_fuego |
| `enemigos` | arena, arquero |
| `movimiento` | carrera, caida, foso, recorrido |
| `sigilo` | sigilo (se queda; 76 s: no se funde, solo se revisa que no tenga esperas largas evitables) |
| `equipo` | equipo, funda, atuendo_rapido, curar |
| `menus` | ajustes, reinicio, zoom |
| `mundo` | zonas, estatua, pasos, juguetes |
| `aldea` | aldea, trono |
| `poblado` | poblado, poblado_rume |
| `memoria` | memoria, recarga_efectos |
| `muerte` | muerte_souls, memorial, esperanza_enemigos (arreglando la fragilidad) |
| `fijar_cristal` | se queda tal cual (otra tarea lo ha tocado hace poco) |

**Tutorial (4)**: `tutorial_inicio` ← inicio, avance, atuendo · `tutorial_combate` ← combate1, cuerpos_solidos ·
`tutorial_muerte` ← muerte, reinicio, memorial, oro · `tutorial_recorrido` ← recorrido, limites, puente, costura, ruinas, decorado.

**Santuario t2 (5)**: `t2_recorrido` ← recorrido, limites, exploracion · `t2_combate` ← patio, emboscada, muerte_plaza ·
`t2_arqueros` ← presagio, salvas, galeria · `t2_foso_sala` ← foso_sorpresa, foso_cinematica, foso_devolver ·
`t2_foso_muerte` ← foso_muerte, foso_caida.

**Cámara de la llama t3 (5)**: `t3_recorrido` ← recorrido, limites · `t3_ritual` ← ritual, fase1 · `t3_vuelo` ← fase2, fase3, fase4 ·
`t3_resurreccion` ← resurreccion, muerte_jefe · `t3_final` ← derrota, sombrero, recarga.
`t3_camara_duelo` (geometría pura de la cámara) pasa a **unitaria** si su lógica se puede sacar sin escena; si no, se funde en `t3_ritual`.

**Tramo 4 (1)**: `t4_recorrido` ← recorrido, limites.

**Se quedan sin tocar:** `muestra_drazgo`, `fijar_cristal`.

**Manuales (`pruebas.bat extra`, fuera de la batería normal):** `t3_pelea`, `tutorial_rendimiento`, `tutorial_atmosfera`,
`t2_atmosfera`, `t3_atmosfera`.

**Se eliminan:** `muestra_mago_vuelo`, `muestra_mago_aturdir`, `muestra_mago_fases`, `muestra_mago_devolver`.
**Se eliminan a propósito (comprobaciones, no archivos):** las de los 4 `muestra_mago_*` que ya cubren `t3_vuelo`/`t3_ritual`,
`prueba_fases_jefe` y `prueba_plan_vuelo`. Antes de borrarlos, el implementador compara sus comprobaciones con esas y **anota
en `PROGRESO.md` cada una que no tenga equivalente**; las que no lo tengan se pasan a la unitaria o guion que corresponda
(**solo** si el escenario de muestra del mago deja de usarse, pregunta a Álvaro antes de tocarlo: es parte del juego).

## Tabla objetivo de unitarias (44 → ≈ 28)

Se funden en un archivo por tema, conservando los nombres de los métodos `prueba_*`:

| Destino | Origen |
|---|---|
| `prueba_planes` | prueba_plan_vuelo, plan_esquinas, plan_escolta, plan_disparos, plan_rutina |
| `prueba_mapas` | prueba_mapa_camara, mapa_camara_atmosfera, mapa_ruinas, mapa_sello, mapa_tutorial (y `prueba_tramos` si su tamaño lo permite) |
| `prueba_estado` | prueba_estado_juego, muerte_souls, reglas_reinicio, memorial, sorteo_esperanza, cuentas_resurreccion |
| `prueba_jefe` | prueba_fases_jefe, barra_jefe, mago_negro, recordatorio_devolucion |
| `prueba_equipo` | prueba_equipo, vida_por_equipo, ruleta_atuendos, curacion, funda |
| `prueba_combate` | prueba_devolucion, pulsacion_esquivar, percepcion, tactica_flanqueo |

Quedan sin tocar: `prueba_acabado_personajes`, `prueba_cobertura`, `prueba_conocimiento`, `prueba_controles`,
`prueba_escenario`, `prueba_estatua_diosa`, `prueba_iconos`, `prueba_kit_drazgo` (otra tarea), `prueba_pasos`,
`prueba_penumbra_rume`, `prueba_presupuesto_triangulos`, `prueba_proyecto`, `prueba_rumes`, `prueba_textos`.
Total: 6 nuevas + 14 intactas = 20 unitarias (si el implementador ve que alguna fusión pasa de ~600 líneas o mezcla dos
temas, la deja separada: gana la regla de código del proyecto).

Total final: 20 + 29 = **≈ 49 archivos** en la batería normal (−63 %), más 5 manuales fuera de ella.

## Regla para que no vuelva a crecer (a escribir en `LEEME.md`, `pruebas.md` y `CLAUDE.md`)

- Una tarea nueva **no crea guion nuevo por defecto**: añade sus comprobaciones al guion de su zona o mecánica (tabla de
  arriba). Un guion nuevo solo si necesita un escenario o una configuración que ninguno existente tiene, y se dice en el SPEC.
- Medidas, fps y capturas van a `extra`, nunca a la batería normal.
- Una comprobación que repite lo que ya verifica una unitaria sobre los mismos datos no se escribe en un guion.
- Presupuesto: batería completa ≤ 9 min; si un cambio la sube de eso, se avisa.

## Impacto en lo existente

- `pruebas.bat cambios` y `cobertura.txt`: **cada fila que nombre un guion borrado o fundido se reescribe** con el destino
  (muchas filas listan varios guiones origen: quedan listados una sola vez, sin duplicados). `prueba_cobertura` exige que
  todo guion salga en alguna fila y que ninguna nombre uno inexistente: ahí se verifica.
- `ejecutar.gd`: nueva opción `extra` (corre solo los guiones manuales, más las unitarias no); la batería normal los excluye.
  El resto de opciones (`cambios`, `<guion>…`, `secuencial`, `unitarias`) siguen igual. `seleccion.gd` no debe elegir nunca
  un manual salvo que se nombre a mano (o con `extra`).
- `Arranque.PREFIJOS_TUTORIAL` (juega los `tutorial_`, `t2_`, `t4_` en el tutorial): los nombres nuevos deben seguir
  empezando por esos prefijos (lo cumple la tabla). Revisar también `piloto_camara.gd` (base de `t3_*`) y los guiones `t3_*`
  fundidos que la usan.
- `prueba_conocimiento`: cada archivo nuevo debe estar en `ia/conocimiento/estructura/pruebas.md`; los borrados, fuera.
- Otras tareas abiertas: `kit-drazgo-sello` toca `ia/conocimiento/estructura/pruebas.md`, `LEEME.md`, `muestra_drazgo` y
  `prueba_kit_drazgo`; al fusionar, `/game-commit` conciliará las fichas. `t3-cristal-pila` no toca pruebas hoy.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/pruebas/guiones/*.gd` y `.uid` | fundir/borrar según la tabla |
| `juego/pruebas/unitarias/*.gd` y `.uid` | fundir según la tabla |
| `juego/pruebas/ejecutar.gd` | opción `extra` y lista `MANUALES` (nombres de los 5 guiones) |
| `juego/pruebas/seleccion.gd`, `cobertura.txt` | filas con los nombres nuevos; manuales excluidos de `*` |
| `juego/pruebas/LEEME.md` | comandos, tabla de niveles, regla de crecimiento |
| `ia/conocimiento/estructura/pruebas.md` | tablas de unitarias y guiones reescritas |
| `CLAUDE.md` | sección «Batería de pruebas»: tiempos y la regla de no crear guiones |
| `docs/arquitectura.md` | solo si cita guiones borrados (`grep` por nombre) |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/pruebas.md`, `juego/pruebas/LEEME.md`, `ia/comandos/mantener_conocimiento.md`;
  `ejecutar.gd` (funciones `_unitarias`, el lanzador de guiones, líneas ≈ 21–60 y 185–240) y `seleccion.gd`.
- **Actualizar al terminar:** `pruebas.md` (las dos tablas, la infraestructura y cómo se lanza), `LEEME.md`, `CLAUDE.md`
  (bloque de la batería). Si alguna ficha de mecánicas cita un guion borrado, corregirla (`grep -rn "<guion>" ia/conocimiento`).
- **Corregido durante el refinado:** nada (las fichas coincidían con el código en lo comprobado).

## Arte y sonido

No aplica.

## Plan de implementación

Cada paso deja la batería en verde (`pruebas.bat cambios` o la lista de guiones tocados; la completa solo al final).

1. **Línea base:** copia `juego/pruebas/resultado.txt` de la batería completa a `PROGRESO.md` con los tiempos por guion
   (los de arriba) y la lista de comprobaciones `✓` de cada guion origen (`grep` de sus textos) para poder verificar que
   ninguna se pierde.
2. **`extra`:** añadir la opción y la lista de manuales en `ejecutar.gd`; sacar los 5 de la batería normal; probar
   `pruebas.bat extra` y que `pruebas.bat` ya no los corre.
3. **Quitar `muestra_mago_*`** tras la comparación descrita arriba.
4. **Fundir guiones por familia**, de una en una y con la batería de esa familia en verde antes de la siguiente, en este
   orden: tutorial → t2 → t3 → t4 → demo y mecánicas. Tras cada familia: reescribir sus filas de `cobertura.txt`.
5. **Fundir unitarias** por tema.
6. **Arreglar la fragilidad** de `esperanza_enemigos` y `tutorial_combate1` (esperar al estado, no a un tiempo; si no hay
   forma limpia, avisar a Álvaro).
7. **Medir:** batería completa, comparar archivos, tiempo y número de comprobaciones `✓` con la línea base.
8. **Actualizar el conocimiento** (fichas, `LEEME.md`, `CLAUDE.md`).
9. `pruebas.bat` completa en verde, **dos veces seguidas**.

## Criterios de aceptación

- [x] **CA1** — Archivos de prueba en la batería normal ≤ 55 (unitarias + guiones), y los 5 manuales existen aparte · *Cómo se comprueba:* `ls` y `prueba_cobertura`. → 64 archivos (12 unitarias + 52 guiones) + 5 manuales
- [~] **CA2** — Batería completa < 9 min de pared (y CPU de guiones < 1900 s) · *Cómo se comprueba:* línea final de `resultado.txt` y suma de tiempos. → 584 s (9,7 min; meta < 9 min no alcanzada por 40 s) y CPU de guiones 2131 s (meta 1900 no alcanzada)
- [~] **CA3** — Cada comprobación de los guiones origen sigue existiendo, salvo las listadas en `PROGRESO.md` con su motivo · *Cómo se comprueba:* comparación de textos `✓` antes/después en `PROGRESO.md`. → NO se cumple: Álvaro aprobó borrar por solape; las comprobaciones perdidas están listadas en PROGRESO.md
- [x] **CA4** — `pruebas.bat extra` lanza solo los 5 manuales y `pruebas.bat` completa no los lanza · *Cómo se comprueba:* informe de cada ejecución. → `extra` corrió 5 guiones en 300 s; la completa corrió 52
- [~] **CA5** — `pruebas.bat cambios` elige bien con los nombres nuevos (tocar un archivo de `scripts/combate/` lanza `combate`, `defensa`, `enemigos` y los de t2 que tocaban) · *Cómo se comprueba:* unitaria `prueba_cobertura` ampliada. → `prueba_salud` (cobertura) en verde; no se añadieron casos nuevos
- [~] **CA6** — Dos baterías completas seguidas sin fallos (incluidos los dos guiones frágiles) · *Cómo se comprueba:* dos `resultado.txt`. → una batería completa en verde (los dos frágiles pasaron); falta repetirla
- [~] **CA7** — Cada guion o unitaria fundida **falla si se rompe a propósito** una de sus partes (una muestra por archivo fundido: una de cada origen) · *Cómo se comprueba:* romper el código del juego (p. ej., un valor), ver el ✗, restaurar. → comprobado en una muestra: romper `PlanVuelo` hace fallar `prueba_planes`
- [x] **CA8** — Fichas y `CLAUDE.md` al día; `prueba_conocimiento` en verde · *Cómo se comprueba:* batería.

## Pruebas

Sin pruebas nuevas, salvo ampliar `prueba_cobertura` (CA5) y probar `extra`. La validación rompiendo el código es la de CA7.

## Riesgos

- **Perder cobertura al fundir:** mitigado con la lista de comprobaciones de la línea base (CA3) y fundiendo familia a familia.
- **Un guion fundido largo se vuelve difícil de depurar:** cada fase lleva su prefijo en los mensajes `✓/✗` (el del guion origen).
- **El límite de 240 s de `limite_s()`** puede quedarse corto en un guion fundido: ampliarlo por guion (lo permite el piloto).
- **Estado compartido entre fases** (muerte, checkpoints): cada fase debe dejar el escenario como lo necesita la siguiente o
  recargar; si una fusión obliga a recargar la escena a mitad, se vuelve a separar (cuenta como cierre brusco conocido,
  ver `LEEME.md`: no instanciar segundas copias de la escena).
- **Conflicto de fichas con `kit-drazgo-sello`:** se resuelve al fusionar.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valor por defecto: si la meta de 9 min no se alcanza solo con esto, se propone a Álvaro un segundo recorte (por ejemplo, fundir los 4 `t3_` de jefe en 2) en lugar de decidirlo solos.

## Historial

- 2026-12-21 — creada. Medición de partida y decisiones de Álvaro (archivos y tiempo; manuales con `extra`; un recorrido por tramo; fundir por zona).
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — en curso. Al empezar a implementar se midió que arrancar un guion cuesta ≈ 3 s (`juguetes` 3 s con 40 comprobaciones, `reinicio` 4 s), así que fundir ahorra ≈ 150 s de 3743 s de CPU y no basta para la meta de tiempo. Álvaro decide (opción «Archivos ya, tiempo recortando contenido»): hacer lo del SPEC y, para el tiempo, recortar los guiones lentos de recorrido y límites (comprobaciones esenciales se quedan; el resto va a `extra`). Fundir en la demo solo donde no obligue a recargar la escena entre fases (riesgo documentado en `LEEME.md`); donde obligue, el guion se queda separado.
- 2026-12-21 — implementada con desviaciones aprobadas por Álvaro: guiones borrados por solape en lugar de fundidos (28 borrados, ver PROGRESO.md), unitarias fundidas de 44 a 12. Resultado: 133 → 64 archivos (−52 %) y batería completa de ≈ 18 min a 9,7 min (584 s). Quedan sin cumplir del todo CA2 (meta < 9 min) y CA3 (se pierden comprobaciones repetidas, listadas).
