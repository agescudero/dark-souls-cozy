# Vista libre en el mirador («Contemplar»)

- **Tarea:** `contemplar-libre`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Es muy complicado hacer que, la segunda vez que te asomas al mirador (no la cinemática, sino cuando le das a Y), te
> deje vista libre (aunque sobre raíles)? Y que el arco dé para ver bien tanto la Catedral como el pueblo portuario?
>
> (`/game-refine`) De la vista libre se sale con B.

## Resumen

«Contemplar» (la Y junto a la balaustrada) deja de repetir el plano guionado y pasa a una **vista libre sobre raíles**:
la cámara de vista, desde el mismo punto de asomo, gira con el stick (rumbo y cabeceo) dentro de unos límites que
nunca enseñan el borde del arte, de modo que caben la Catedral y el pueblo portuario. Se sale con **B**. La primera
vez, el plano de cine guionado sigue igual.

## Experiencia de juego buscada

Asomarse al mirador por segunda vez es un respiro: sin prisa, miras a tu aire la Lordania que te espera, de la bahía
y el pueblo pesquero (a la izquierda) al poblado, adonde bajarás, y la Catedral con su tormenta (a la derecha). El
giro es suave, con inercia, y los topes son blandos (se frena antes de llegar, nada de golpe seco). Las barras de cine
se quedan, como en el plano. Una pista discreta abajo recuerda cómo se mira y que B vuelve.

## Alcance

- **Incluye:**
  - Modo `LIBRE` de `Panoramica` para la repetición («Contemplar»); la primera vez no cambia.
  - Lógica pura `MiradaLibre` (inercia, topes blandos, límites según el campo de visión, paralaje) con su prueba.
  - `Controles.mirada()`: stick izquierdo o WASD, más el stick derecho, como un vector.
  - Salir con B (`volver`/`rodar`: mando B, teclado Retroceso y Mayús), con el fundido de siempre.
  - Pista en pantalla mientras dura (texto nuevo `t4_contemplar_pista`).
  - Fichas, pruebas y capturas en los dos extremos.
- **No incluye:**
  - Cambiar el plano de la primera vez (trigger, paseo, barrido, duración).
  - Zoom (el campo de visión se queda en 43°), mover al caballero o salirse del punto de asomo.
  - Ratón para mirar (el juego no captura el ratón; fuera de alcance).
  - Arte nuevo, luces o Aullido nuevos (son de `arreglo-panoramica`, ya fusionada).
  - Conservar la repetición guionada: se sustituye del todo (propuesta de Claude, no objetada).

## Diseño

**Flujo de «Contemplar»** (Y/E junto a la balaustrada, sin cambios): `repetir()` → `_empezar(j, false)` → `ENTRADA`
(cámara del juego se abre) → fundido a negro de 0,3 s → **`LIBRE`** (antes, `PLANO` guionado) → B → `SALIDA` (fundido) →
`_terminar()` (todo restaurado, «Contemplar» se reactiva, `panoramica_vista` sin cambiar).

**Entrada de la mirada** (`Controles.mirada() -> Vector2`, x derecha +, y arriba +): suma del stick izquierdo / WASD
(`mover_*`, `Controles.movimiento()`) y del stick derecho (ejes crudos `JOY_AXIS_RIGHT_X/Y` con zona muerta 0,18),
recortada a longitud 1. No toca las acciones de zoom ni de fijado (que quedan inertes: no hay jugador con control).

**Movimiento** (`MiradaLibre`, pura): velocidad objetivo = entrada × velocidad máxima; la velocidad real se acerca a la
objetivo con `1 − exp(−respuesta·dt)` (inercia). Cerca de un límite el objetivo se escala con `smoothstep` de la
distancia al tope (`margen_blando`), de modo que llega a cero justo en él; además, recorte duro por seguridad.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Rumbo de arranque | −5° (poblado) | sí | `Panoramica.rumbo_c` (el del final del plano) |
| Cabeceo de arranque | −14° | sí | `Panoramica.cabeceo_c` |
| Velocidad máxima de giro | 35 °/s en rumbo, 20 °/s en cabeceo | sí | `@export` de `Panoramica` (`libre_vel_rumbo`, `libre_vel_cabeceo`) |
| Respuesta (inercia) | 8 /s | sí | `libre_respuesta` |
| Margen blando | 10° (rumbo), 4° (cabeceo) | sí | `libre_margen_*` |
| Límite de cabeceo | −14°…+8° | sí | `libre_cabeceo_min/max` |
| Límite de rumbo | `ARCO_DESDE + semi_campo + 2°` … `ARCO_HASTA − semi_campo − 2°` | no (sale del arte) | `MiradaLibre.limites_rumbo(semi_campo)` |
| Semicampo horizontal | `atan(tan(fov/2) · aspecto)` de la ventana (≈ 35° en 16:9) | no | `Panoramica` lo calcula cada fotograma |
| Paralaje lateral | `(rumbo normalizado − 0,5) · paralaje` (±1 m con `paralaje` 2) | sí | `MiradaLibre.lateral()`, `Panoramica.paralaje` |
| Salir | `volver` o `rodar` (B / Retroceso / Mayús), pasado `t_ignorar_corte` (0,5 s) | sí | `Panoramica._input()` |
| Pista | «{mover} Mirar · {volver} Volver», todo el modo libre | texto sí | `textos.csv` `t4_contemplar_pista` |

- **Por qué esos límites:** el arte cubre −120°…+75° × −15°…+30,24° (la malla se prolonga hasta −40° hacia abajo). A
  16:9 el campo horizontal es ≈ 70°, así que el centro queda entre ≈ −83° y ≈ +38°: a la izquierda entran el pueblo
  pesquero (−106°) y el cementerio (−109°); a la derecha, Galen Lorian (+24°), el castillo (+39°) y la Catedral (+59°)
  con todo su Aullido (±9°). En pantalla panorámica (21:9) el límite se aprieta solo, para no ver el borde del arte.
  Con cabeceo máximo +8° el borde superior de la vista queda en ≈ +30°, el del arte; con −14° el inferior queda en la
  prolongación (≥ −40°).
- **Barras de cine:** se mantienen (decisión de Álvaro). Campo vertical visible ≈ 33°.

### Casos límite

- **Pausa** (Esc/P/Back): la lógica se congela (como el plano) y `_input` ignora `volver` mientras `get_tree().paused`
  (la misma B que cierra el menú de pausa no puede sacarte además de la vista).
- **Pantalla muy ancha o muy estrecha:** los límites de rumbo se recalculan cada fotograma con el aspecto actual; si el
  campo fuese ≥ el arco, se fija el centro del arco (sin giro).
- **Sin mando conectado / ejes con deriva:** la zona muerta 0,18 evita el desvío.
- **Morir o salir del árbol** a mitad: `_restaurar()` ya lo cubre; se oculta también la pista.
- **Primera vez:** no hay vista libre (cinemática intacta, no se puede cortar).
- **Pulsar saltar/atacar:** ya no cortan nada en la vista libre (solo B/Mayús/Retroceso), para no salir sin querer.
- **Equipo y demás menús:** siguen bloqueados mientras dura (`menu_bloqueado`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Salida | B (`volver`/`rodar`; en teclado Retroceso y Mayús) | Y otra vez o saltar/atacar: se salía sin querer; Y es entrar | Álvaro (B), Claude (equivalentes de teclado) |
| Pista en pantalla | Sí, durante toda la vista libre | Solo al entrar, o ninguna | Álvaro |
| Barras de cine | Se mantienen | Quitarlas: más campo, pero deja de ser «plano» | Álvaro |
| Arranque | Al poblado (−5°, −14°), como el final del plano | Bahía (−80°) o norte (0°) | Álvaro |
| Repetición guionada | Se sustituye por la vista libre | Mantener ambas con un atajo: complica sin aportar | Claude (propuesta, sin objeción) |
| Control | Stick izquierdo / WASD y stick derecho | Ratón (el juego no lo captura); flechas (son «atuendo»); Re Pág/Av Pág | Claude |
| Límite de rumbo | Calculado del campo de visión y el arte | Constantes fijas: enseñarían el borde en pantallas anchas | Claude |
| Lógica | Clase pura `MiradaLibre` (no dentro de `Panoramica`, que ya es grande) | Todo en `panoramica.gd`: no se prueba sin el motor | Claude |

## Impacto en lo existente

- `Panoramica` ya tiene `repetir()`/`es_primera`; solo cambia lo que pasa tras la entrada en la repetición.
  `GuionPanoramica` sigue siendo el de la primera vez (no se toca; sus pruebas valen).
- `t4_recorrido` comprueba hoy «Contemplar repite el plano… se puede cortar con rodar»: se reescribe esa sección para la
  vista libre (el trigger, el plano de la primera vez y el «Continuará…» quedan igual).
- `Panoramica._input()` pasa de cortar con `saltar/rodar/atacar` a cortar con `volver/rodar` en `LIBRE`.
- `t_a`, `t_barrido`… siguen existiendo (primera vez). Sin otras tareas abiertas que toquen estos archivos
  (`animacion-despertar` y otras de la lista no tocan `escenario/panoramica`; verificar con `git diff` al implementar).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mirada_libre.gd` (nuevo) | `MiradaLibre` (RefCounted): `actualizar()`, `limites_rumbo()`, `lateral()`, `pose()` |
| `juego/scripts/escenario/panoramica.gd` | `Estado.LIBRE`; `_process` (rama LIBRE), `_input()`, `_poner_pose_libre()`, pista; `@export` de la vista libre |
| `juego/scripts/nucleo/controles.gd` | `mirada() -> Vector2` y la nota de la cabecera |
| `juego/datos/textos.csv` | `t4_contemplar_pista` (y la traducción que haya) |
| `juego/pruebas/unitarias/prueba_guion_panoramica.gd` | pruebas de `MiradaLibre` (inercia, topes, límites por aspecto, paralaje) |
| `juego/pruebas/guiones/t4_recorrido.gd` | sección «Contemplar» → vista libre; capturas en los extremos |
| `juego/pruebas/cobertura.txt` | fila de `mirada_libre` |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/camara_y_fijado.md` («El plano de la panorámica»),
  `ia/conocimiento/mecanicas/interfaz_y_controles.md` (mapa de botones), `ia/conocimiento/estructura/escenario_tramos.md`
  («La panorámica del mirador»), `ia/conocimiento/estructura/nucleo.md` (`Controles`), `ia/conocimiento/estructura/pruebas.md`
  (`prueba_guion_panoramica`, `t4_recorrido`), `ia/conocimiento/estructura/interfaz.md` (avisos de `Mensajes`).
- **Actualizar al terminar:** `camara_y_fijado.md` (Contemplar = vista libre, números, historia), `interfaz_y_controles.md`
  (fila «Mirar en el mirador» y la chuleta si procede), `escenario_tramos.md` (`mirada_libre.gd` nuevo; `Panoramica`
  con `LIBRE`), `nucleo.md` (`Controles.mirada()`), `pruebas.md`; `INDICE` de estructura y de mecánicas con las palabras
  clave «vista libre», «mirar», «contemplar».
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica (sin arte nuevo). Sonido: ninguno nuevo (el fundido y los pasos ya existentes). Referencias: capturas de
`juego/tasks/arreglo-panoramica/recursos/`.

## Plan de implementación

1. **Pruebas primero:** unitarias de `MiradaLibre` en `prueba_guion_panoramica.gd` (no compilan aún); verlas fallar.
2. `MiradaLibre` (lógica pura) hasta dejar las unitarias en verde.
3. `Controles.mirada()` (y su nota de cabecera).
4. `Panoramica`: `Estado.LIBRE`, entrada desde `ENTRADA` solo en la repetición, `_poner_pose_libre()`, salida con B/Mayús/Retroceso
   (`_input`), pausa, pista (`mostrar_aviso` larga + `ocultar_aviso` al salir) y limpieza. Texto `t4_contemplar_pista`.
5. `t4_recorrido`: sección «Contemplar» nueva (giro con `Input.action_press(&"mover_der")`, tope derecho, tope izquierdo, cabeceo,
   salida con B, restauración); capturas en el extremo izquierdo (pueblo pesquero) y derecho (Catedral).
6. Enseñar capturas a Álvaro; medir con `tutorial_rendimiento` (≥ 60 fps).
7. Romper a propósito (ver Pruebas), restaurar y pasar `pruebas.bat cambios`.
8. Actualizar el conocimiento (sección «Conocimiento»).

## Criterios de aceptación

- [x] **CA1** — Con «Contemplar» se entra en vista libre (no el plano guionado) y la cámara arranca mirando al poblado (−5°, −14°) · *guion `t4_recorrido`*
- [x] **CA2** — Giro con inercia: sin entrada la velocidad decae a 0; con entrada sostenida llega a la máxima sin saltos · *unitaria `MiradaLibre`*
- [x] **CA3** — Los topes son blandos y no se superan: rumbo en [límite izq., límite der.] y cabeceo en [−14°, +8°], con cualquier entrada y cualquier `dt` · *unitaria + guion (mantener el stick hasta el tope)*
- [ ] **CA4** — A 16:9 se alcanzan el pueblo pesquero (−106°) y la Catedral con su Aullido (+59° ± 9°) dentro del encuadre, sin ver el borde del arte; a 21:9 el límite se estrecha solo · *unitaria (límites por aspecto) + capturas en los dos extremos; Álvaro lo valida jugando*
- [x] **CA5** — B (y Mayús/Retroceso) sale con el fundido de siempre y todo vuelve a su sitio; saltar/atacar no salen; con la pausa abierta B no sale · *guion `t4_recorrido`*
- [x] **CA6** — La pista sale mientras dura y se oculta al salir · *guion (`aviso_visible()`)*
- [x] **CA7** — La primera vez no cambia (plano guionado, no se corta, «Continuará…» exige haberla visto) · *guion `t4_recorrido` (partes existentes)*
- [x] **CA8** — ≥ 60 fps y sin `ERROR`/fugas; archivos nuevos en su ficha · *`tutorial_rendimiento`, `pruebas.bat cambios` + `prueba_salud`*

## Pruebas

- **Unitaria (ampliar `prueba_guion_panoramica.gd`, no crear otra):** inercia y velocidad máxima, topes blandos (llega a
  0 en el límite), recorte duro con `dt` enorme, límites por aspecto (16:9, 4:3 y 21:9), paralaje en [−1, +1] m, entrada
  nula = quieta.
- **Guion `t4_recorrido` (ampliar la sección «Contemplar»):** entra en `LIBRE`, pista visible, giro con `Input.action_press`,
  topes, B sale (y con la pausa abierta no), restauración, «Contemplar» se reactiva; capturas en los extremos.
- **Romper a propósito:** (a) quitar el recorte de rumbo → falla el tope; (b) poner la salida en `atacar` → falla CA5;
  (c) devolver el arranque a −80° → falla CA1; (d) quitar `ocultar_aviso()` al salir → falla CA6.

## Riesgos

- **B hace dos cosas** (`volver` cierra menús, `rodar` esquiva): se mitiga ignorando la entrada en pausa y que
  «Contemplar» ya tiene los menús bloqueados. Si el piloto/guion emite `rodar`, también sale (intencionado).
- **Bordes del arte en aspectos raros:** el límite se calcula por aspecto, pero hay que mirar la captura en 21:9
  (`--resolution 2560x1080`).
- **Pista sobre las barras de cine:** puede solaparse con el borde inferior; se ajusta con la captura.

## Preguntas abiertas

- (Ninguna. Valores por defecto aceptados: velocidades 35 / 20 °/s, margen blando 10° / 4°, cabeceo −14°…+8°.)

## Historial

- 2026-12-21 — creada (decisiones de Álvaro: pista sí, barras se mantienen, arranque al poblado; salida con B).
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementada. Desviaciones: (1) el tope blando usa una aproximación críticamente amortiguada (velocidad máxima proporcional a la distancia al tope) en vez de `smoothstep`; desaparecen `libre_margen_*` (el margen sale de la velocidad máxima: ≈ 17,5° en rumbo y 10° en cabeceo). (2) `tutorial_rendimiento` (manual) medía la repetición guionada; ahora mide 10 s de vista libre girando (145 fps medios, peor fotograma 17 ms a 1080p). CA4 (que se vea bien) y la sensación del giro los valida Álvaro jugando: capturas de los extremos en `recursos/`. Álvaro pidió después ocultar la bajada en la vista libre (por ahí seguirá el juego y quiere vista plena): el shader del suelo recibe `recorte_oeste` y `Panoramica._recortar_bajada()` lo pone mientras dura (comprobado en `t4_recorrido`).
