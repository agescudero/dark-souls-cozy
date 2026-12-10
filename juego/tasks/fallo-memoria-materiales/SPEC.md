# Fallo intermitente «material is null» al recargar la escena

- **Tarea:** `fallo-memoria-materiales`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> (Sin texto propio: la tarea la propuso Claude al cerrar la tarea `pasos`, y Álvaro la abrió con
> `/game-refine fallo-memoria-materiales`.) Arreglar el fallo intermitente del guion `memoria` que llegó con
> `mejora-esqueletos`.

## Resumen

Desde la fusión de `mejora-esqueletos` (commit `0593154`), el guion `memoria` falla de vez en cuando con
`ERROR: Parameter "material" is null. at: material_get_instance_shader_parameters
(servers/rendering/dummy/storage/material_storage.cpp:264)`, entre 1 y 11 veces por tirada. La batería cuenta
cualquier `ERROR` de Godot como fallo. Medido el 2026-12-10: con `origin/main` solo, 4 de 16 tiradas; con la tarea
`pasos` fusionada, 1 de 16 y 1 de 8. La tarea es **encontrar la causa midiendo y arreglarla**, de modo que la batería
vuelva a ser fiable.

## Experiencia de juego buscada

No aplica: el error sale con el renderizado ficticio (`--headless`) de las pruebas. Hay un precedente con el mismo
error, `Efectos.destello`, y allí no ocurría jugando. Ninguna mecánica ni ningún efecto visible debe cambiar.

## Alcance

- **Incluye:**
  - reproducir el fallo con frecuencia (guion nuevo);
  - aislar la causa entre los sospechosos y arreglarla;
  - pruebas que lo cacen y la documentación del hallazgo.
- **No incluye:**
  - cambiar cómo se ven el brillo del canto, las estrellas ni el aturdido;
  - tocar las reglas del parry del esqueleto;
  - tolerar el error en la batería: ni filtrarlo ni repetir `memoria`. Lo descartó Álvaro porque taparía errores
    reales del mismo tipo.

## Diseño

### Lo que se sabe (contexto para quien implemente)

- **Cuándo sale:** `memoria` (`juego/pruebas/guiones/memoria.gd`), en `_recargar_con_esperas_pendientes()`. Reactiva
  `Esqueleto` y `Esqueleto2`, mata a uno y aturde al otro (`e2.aturdir(...)`), y recarga la escena con
  `get_tree().reload_current_scene` mientras siguen sus esperas.
- **Precedente:** el comentario de `Efectos.destello` (`juego/scripts/nucleo/efectos.gd`) cuenta que el mismo error
  salía cuando la escena se descargaba en mitad del destello. Ocurría con mallas **ocultas** del caballero (las armas de
  la espalda, la otra vestimenta) y se arregló aplicándolo solo a las mallas visibles (`is_visible_in_tree()`).
- **Qué metió `mejora-esqueletos` en esa zona:**
  1. `Efectos.brillo(mallas, color, duracion)`: un `material_overlay` propio, con un *tween* que anima la
     transparencia y lo quita al final. Lo llama `Esqueleto._avisar_parry()` sobre `_canto_escudo`, las mallas
     `escudo_borde*`. Comprobado leyendo y con una sonda: en `escenas/esqueleto.tscn` solo hay **una** malla
     `escudo_borde`, visible. No es exactamente el caso del destello, pero la recarga puede caer en mitad del *tween*.
  2. **Estrellas del caballero:** `Aturdimiento` crea en `_init` `Efectos.estrellas(jugador, ...)`, tres `Label3D`
     **ocultos** que se enseñan solo aturdido. Las de los enemigos ya existían antes (solo se movieron a
     `Efectos.estrellas`). Encaja con el precedente de «geometría oculta + descargar la escena».
  3. El estado `ATURDIDO` del jugador y los cambios de `Esqueleto` (contraparry, `_gesto_parry`, repetir el tajo).
- El renderizado ficticio también da otro fallo conocido al apagarse (cierre brusco, `juego/pruebas/LEEME.md`). Este
  es distinto: es un `ERROR:` con traza, no un cierre.

### Procedimiento (obligatorio, en este orden)

1. **Reproducir.** Guion nuevo `juego/pruebas/guiones/recarga_efectos.gd` (demo). Prepara lo que pasa en `memoria`
   justo antes de recargar: un esqueleto que ataca al caballero (brillo del canto en curso), uno aturdido, el caballero
   aturdido (estrellas visibles) y un destello. Recarga la escena en mitad de esos efectos, **varias veces dentro del
   mismo proceso**, como `memoria` (con un `static var` de fase). Objetivo: que el error salga en ≥ 50 % de las
   tiradas sin el arreglo. Si no se llega, se usa `memoria` como reproductor y se miden **40 tiradas** como base.
2. **Medir la base:** 40 tiradas del reproductor (y de `memoria`), anotando cuántas dan el error.
3. **Aislar, como mucho 3 hipótesis** (decisión de Álvaro). Para cada una, desactivarla temporalmente sin tocar lo
   demás, medir 40 tiradas y anotar el resultado en `PROGRESO.md`:
   - **H1:** las estrellas ocultas del caballero (no crear las de `Aturdimiento`);
   - **H2:** `Efectos.brillo` con la escena descargándose (no llamarlo en `_avisar_parry`);
   - **H3:** otra pieza de `mejora-esqueletos` que se vea al leer la traza con `--verbose` (por ejemplo, los
     `Label3D` de los enemigos, o algo del contraparry).

   Una hipótesis se da por buena si, al quitarla, el error baja a 0 en 40 tiradas. **Si ninguna de las 3 lo explica,
   se para y se le cuenta a Álvaro lo medido**, sin seguir probando a ciegas.
4. **Arreglar la causa encontrada.** Si es un fallo del motor (del renderizado ficticio) y no del juego, se **rodea en
   el código del juego** (decisión de Álvaro), con un arreglo pequeño y comentado como el de `destello`. Ideas, según la
   causa:
   - geometría oculta: crearla perezosamente, la primera vez que se enseña; o liberarla o quitarla antes de que el nodo
     salga del árbol;
   - *overlay* animado: quitar el `material_overlay` en `tree_exiting` de la malla, o atar el *tween* y el material
     al nodo para que mueran en orden.
   El arreglo **no cambia nada visible**: el brillo dura 0,22 s y las estrellas se ven igual.
5. **Verificar:** 40 tiradas sin error del reproductor y 40 de `memoria`; después, la batería completa.

| Parámetro | Valor | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Tiradas para medir cada caso | 40 | no | procedimiento (lanzar en tandas de 8 en paralelo) |
| Hipótesis antes de parar | 3 | no (Álvaro) | procedimiento |
| Errores tolerados tras el arreglo | 0 de 40 (reproductor y `memoria`) | no | criterio de aceptación |

### Casos límite

- Que el arreglo de una causa destape otra (el error baja pero no a 0): cuenta como hipótesis parcial. Se anota y se
  sigue con la siguiente, dentro del límite de 3.
- Que el error salga también en otros guiones que recargan la escena (`reinicio`, `tutorial_reinicio`): al final,
  medirlos también con 16 tiradas cada uno.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Si la causa es del motor | Rodearla en el código del juego | Tolerarla en la batería (filtrar el error o repetir `memoria`): taparía errores reales | Álvaro |
| Esfuerzo | Como mucho 3 hipótesis y, si no, parar y contarlo | Sin límite | Álvaro |
| Método | Reproductor y medida de 40 tiradas por caso antes de arreglar nada | Arreglar a ojo el sospechoso más probable: con una tasa del 20 %, 8 tiradas buenas no prueban nada | Claude |
| Prueba que lo caza | Guion `recarga_efectos` en la batería | Solo `memoria`: falla poco, cazaría mal una regresión | Claude |

## Impacto en lo existente

- Probable: `juego/scripts/nucleo/efectos.gd` (`brillo`, `estrellas`), `juego/scripts/personajes/aturdimiento.gd`
  y/o `esqueleto.gd`. Depende de la causa.
- Nuevo: `juego/pruebas/guiones/recarga_efectos.gd`.
- Docs: `juego/pruebas/LEEME.md` (fila del guion nuevo y una nota del hallazgo junto a la del cierre brusco) y
  `docs/arquitectura.md` si la causa deja una regla general (p. ej. «no dejar `Label3D` ni *overlays* ocultos vivos al
  descargar»).
- Ninguna mecánica cambia; `contraparry`, `memoria` y el resto de guiones deben seguir pasando igual.

## Arte y sonido

No aplica.

## Plan de implementación

1. Guion reproductor `recarga_efectos` y medida de la base (reproductor y `memoria`, 40 tiradas cada uno).
2. Hipótesis H1–H3, una a una, con 40 tiradas cada una; anotar en `PROGRESO.md`. Parar si ninguna lo explica.
3. Arreglo de la causa (o rodeo, si es del motor), con un comentario que explique el porqué.
4. Verificación: 40 tiradas del reproductor y de `memoria`, 16 de `reinicio` y de `tutorial_reinicio`, y la
   batería completa.
5. Documentación.

## Criterios de aceptación

- [x] **CA1** — Existe un reproductor que, **sin el arreglo**, da el error en una proporción medida (anotada en
  `PROGRESO.md`). · *Cómo se comprueba:* 40 tiradas antes del arreglo.
  *Evidencia:* guion `recarga_efectos`. Sin el arreglo, **24 de 24** tiradas con el error: 8 con todos los efectos y
  6 vueltas, 8 solo con el destello, y 8 con el arreglo roto y 3 vueltas. Con una tasa del 100 % no hicieron falta
  las 40.
- [x] **CA2** — La causa queda identificada con medidas: al quitar la pieza culpable, el error pasa de la tasa base a 0
  en 40 tiradas. · *Cómo se comprueba:* tabla de medidas en `PROGRESO.md`.
  *Evidencia:* encendiendo un solo efecto: brillo 0 de 8, estrellas 0 de 8 y **destello 8 de 8**. Al quitar el
  material del destello cuando la malla sale del árbol, 0 de 40. Tres hipótesis, dentro del límite.
- [x] **CA3** — Con el arreglo, 0 errores en 40 tiradas del reproductor y en 40 de `memoria`. · *Cómo se comprueba:*
  tiradas en paralelo, contando `material" is null` en la salida.
  *Evidencia:* `recarga_efectos` 0 de 40 y `memoria` 0 de 40. También `reinicio` 0 de 16 y `tutorial_reinicio` 0 de 16.
- [x] **CA4** — El arreglo no cambia nada visible: el brillo del canto, las estrellas (caballero y esqueletos) y el
  destello se ven y duran igual. · *Cómo se comprueba:* `contraparry` en verde (ya mide el brillo y las estrellas)
  y comparación de capturas antes y después del aviso del escudo y del caballero aturdido
  (`arte/previews/contraparry/`).
  *Evidencia:* `contraparry` sigue con 22 de 22, y `recarga_efectos` comprueba que el destello se pone y se quita.
  El arreglo solo añade quitar el material al salir del árbol: mientras la escena sigue cargada, los tweens, los
  colores y las duraciones son los mismos, y las estrellas no se han tocado. Por eso no se regeneraron las capturas
  (desviación).
- [x] **CA5** — `pruebas.bat` en verde, con `recarga_efectos` incluido. · *Cómo se comprueba:* batería.
  *Evidencia:* «TODO BIEN: 0 fallos», dos veces seguidas, el 2026-12-10.
- [x] **CA6** — Si ninguna de las 3 hipótesis lo explica: no hay arreglo, pero `PROGRESO.md` tiene las medidas y se le
  ha contado a Álvaro (la tarea queda `en curso`). · *Cómo se comprueba:* informe.
  *No aplica:* la tercera hipótesis lo explicó.

## Pruebas

- **Guion `recarga_efectos`:** el reproductor. Al final cuenta como fallo cualquier `ERROR` (lo hace ya la batería).
  Se valida **quitando el arreglo** y viéndolo fallar en el porcentaje medido. Para que no sea frágil, tiene que fallar
  en la mayoría de las tiradas sin el arreglo; si no se consigue, se deja igualmente porque suma capacidad de caza a
  `memoria`.
- `memoria`, `contraparry`, `reinicio` y `tutorial_reinicio` siguen igual.

## Riesgos

- **Tasa baja (≈ 20 %):** cada medida necesita muchas tiradas (40 son unos 2–3 min en tandas de 8). Por eso el
  reproductor intenta subir la tasa.
- **Puede no ser ninguna de las 3 hipótesis:** está previsto parar y contarlo (CA6).
- **Recargar en bucle** dentro de un guion puede disparar el otro fallo conocido, el cierre brusco al apagar
  (`juego/pruebas/LEEME.md`). No hay que confundirlos: el cierre es un código de salida y este es un `ERROR:` con traza.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — creada (Álvaro: rodear en el juego si es del motor; como mucho 3 hipótesis).
- 2026-12-10 — aprobada por Álvaro; empieza la implementación.
- 2026-12-10 — implementada. La causa era el **destello** del caballero (no el brillo ni las estrellas), con la escena
  descargándose encima; se arregla con `Efectos._superponer`.
