# Kit drazgo monumental para la cámara del jefe

- **Tarea:** `kit-drazgo-camara`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-17 · **Última revisión:** 2026-12-17

## Petición original

> Las piezas monumentales de la arquitectura drazga, para la cámara del jefe del tutorial 03 y para lo que venga
> después. Lee docs/drazgos.md, la ficha arte_reglas y docs/niveles/tutorial_03_prompt.md §3 y §6; mira
> docs/niveles/tutorial_03_grabados.png y docs/niveles/tutorial_03_vistas.png.
>
> Amplía arte/escenario/drazgo/ sin tocar las piezas que ya hay, con su mismo lenguaje (sillares enormes y biselados,
> friso de hojas, cuernos, la luna con la llama):
> - muro_monumental_4 (4 × 1 × 5 m) con un campo liso de 3,2 × 2,0 m, y muro_monumental_2 (2 × 1 × 5 m) con un campo
>   de 1,4 × 2,4 m. La base del campo, a 0,95 m del suelo. Remate roto e irregular: es viejo.
> - Los cinco grabados, como piezas aparte que encajan en esos campos. Los vértices están en
>   docs/niveles/tutorial_03_grabados.json, en metros, con el saliente de cada forma en centímetros: léelos y
>   extrúyelos con un bisel pequeño, no los redibujes. Los motivos son provisionales: cambiar el JSON y regenerar tiene
>   que bastar para cambiarlos.
> - contrafuerte_monumental (1 × 1 × 5,4 m, con su cuerno) para las juntas y las esquinas; media_columna adosada
>   (radio 0,45, alto 3,6 m).
> - pila_ritual: radio 0,8, alto 0,8, con un nodo Fuego para la llama.
> - circulo_ritual: inciso en el suelo, 6,4 m de diámetro, con diez lunas crecientes; se pisa, 1–2 cm de relieve. Las
>   losas del kit se descartaron en t2-atmosfera porque parecían manchas: compruébalo pronto en el juego, de noche.
>
> Primero, enséñame muro_monumental_4 con el grabado G3 desde la cámara del juego, de noche y con un brasero delante,
> y espera mi visto bueno. El relieve tiene que leerse a 14 m de alto visible: si no se lee, sube los salientes antes
> que la luz.
>
> Presupuesto: ≤ 2.500 triángulos por pieza y ≤ 1.500 por grabado. Choque simple aparte, sin cilindros. Añádelas a
> KitDrazgo.PIEZAS y a la escena de muestra.
>
> Hecha cuando: veo la hoja de vistas de las piezas nuevas y los cinco grabados colocados en la escena de muestra desde
> la cámara del juego, y doy el visto bueno.

## Resumen

Once piezas nuevas del kit drazgo (dos muros de 5 m con campo liso, cinco grabados extruidos desde el JSON del nivel,
contrafuerte y media columna, pila ritual y círculo del suelo), con el mismo lenguaje y el mismo cauce que el kit
actual: script de Blender → `.glb` → `KitDrazgo`. Son el arte de la cámara del jefe (`tutorial_03_prompt.md` §3 y §6).
Esta tarea **no construye el tramo 3**: solo deja las piezas y una escena de muestra. Se trabaja **por fases con una
puerta**: la fase 1 (muro + G3 + círculo, de noche, desde la cámara del juego) se enseña a Álvaro y no se sigue sin su
visto bueno.

## Experiencia de juego buscada

Entrar en una sala «imponente»: muros de 5 m con grabados que se leen aun a 14,3 m de alto visible, y una luna entera
en el suelo. Los grabados dibujan la silueta con la luz cálida de los braseros; de noche y lejos de un fuego, la piedra
sigue siendo gris azulada (`docs/drazgos.md`, «Color»). Nada de esto cambia cómo se juega.

## Alcance

- **Incluye:** las 6 piezas y los 5 grabados (11 ids, ver tabla), su choque, su entrada en
  `KitDrazgo.PIEZAS` y en `muestra_drazgo`, la hoja de vistas y las pruebas.
- **No incluye:** `Tramo3`/`MapaCamara`, el jefe, la luz y las partículas de la cámara (llama blanca de la pila,
  haces de luna, brasas), el desvanecido de las columnas, ni nada de §4–§5 del prompt. Tampoco toca las 21 piezas
  actuales ni sus `.glb`.

## Diseño

Marco de Blender, como el kit: 1 unidad = 1 m, origen en el centro de la planta a ras de suelo, el frente mira a −Y
(+Z en Godot), arriba = +Z. Los `.glb` salen a `arte/exportados/drazgo/` con el nombre `drazgo_<id>_v1.glb` y se
copian a `juego/arte/drazgo/` como las demás (ver `arte.md`).

| Id | Planta (X × fondo) | Alto | Triángulos máx. | Choque | Nodos |
|---|---|---|---|---|---|
| `muro_monumental_4` | 4 × 1 | 5,0 | 2.500 | caja 4 × 5 × 1 | `Hueco` en el centro del campo |
| `muro_monumental_2` | 2 × 1 | 5,0 | 2.500 | caja 2 × 5 × 1 | `Hueco` en el centro del campo |
| `grabado_g1_ofrenda`, `grabado_g2_vigilia`, `grabado_g3_diosa_luna` | 3,2 × saliente | 2,0 | 1.500 c/u | ninguno | — |
| `grabado_g4_sombra`, `grabado_g5_ultima_llama` | 1,4 × saliente | 2,4 | 1.500 c/u | ninguno | — |
| `contrafuerte_monumental` | 1 × 1 | 5,4 (con el cuerno) | 2.500 | caja 1 × 4,8 × 1 | — |
| `media_columna` | 0,9 × 0,45 | 3,6 | 2.500 | caja 0,9 × 3,6 × 0,45 | — |
| `pila_ritual` | 1,6 × 1,6 | 0,8 | 2.500 | prisma de 8 lados, radio 0,8, alto 0,8 | `Fuego` en el centro de la boca |
| `circulo_ritual` | 6,4 × 6,4 (disco) | 0,02 | 2.500 | ninguno (se pisa) | — |

### Muros monumentales
- **Campo liso:** rehundido, de 3,2 × 2,0 m (el de 4) y 1,4 × 2,4 m (el de 2), **con la base a 0,95 m del suelo**
  (arriba, a 2,95 y 3,35 m). Centrado en X. El nodo `Hueco` está en el **centro de la base del campo** (para colgar
  el grabado de él, ver más abajo). Su fondo está a ~0,1 m de la cara frontal; el motivo sale hacia delante.
- **Lenguaje:** el de `muro()` del kit (zócalo de `verde_osc`, hiladas de sillares enormes, alba de `ocre`, friso de
  hojas por encima del campo con la luna y la llama en el 4). Con 5 m de alto: zócalo 0,3 m, 3 hiladas, alba 0,35 m.
  Sillares de ancho ~1,4–2,0 m como los actuales (menos sillares = menos triángulos).
- **Remate roto e irregular** (viejo): la cima no es plana. Cada tramo de ~1 m baja entre 0 y 0,35 m **sin pasar de
  5,0 m** (`recortar(alto)`), con 2–3 sillares caídos o astillados. El choque sigue siendo la caja entera (simple).
- **Musgo:** el del sombreador, abajo (`PIEDRAS`), como en los demás muros.

### Grabados
- **Fuente:** `docs/niveles/tutorial_03_grabados.json`. Cada motivo trae `id`, `ancho`, `alto` y `capas`; cada capa,
  `saliente_cm` y `formas` (cada una, un `borde` y `huecos`, vértices (x, y) en metros con el origen en la esquina
  inferior izquierda del campo, visto de frente). **No se redibuja:** el script lee el JSON tal cual y extruye cada
  forma `saliente_cm` desde el fondo del campo. Cambiar el JSON y regenerar basta para cambiar un motivo.
- **Origen de la pieza:** centro de la **base** del campo (x = ancho/2, y = 0) y a ras del fondo del campo. Colocar el
  grabado en la posición del nodo `Hueco` del muro lo deja encajado. El motivo sale hacia −Y (hacia delante).
- **Relieve:** bisel pequeño (≈ 0,5 cm y solo en la cara frontal, `segments=1`); si se pasa de 1.500 triángulos, se
  simplifica el borde (Douglas–Peucker, tolerancia ≤ 1 cm) antes de subir el límite.
- **Salientes de partida = ×2 los del JSON** (de 2–6 cm a 4–12 cm), ajustables con una constante `ESCALA_SALIENTE`
  en el script. Álvaro: «si no se lee, sube los salientes antes que la luz»; la fase 1 decide el valor definitivo y,
  si se cambia, se **actualiza `tutorial_03_grabados.json`** (los `saliente_cm`) y `tutorial_03_prompt.md` §3/§7, no
  se deja un factor escondido solo en el script.
- **Color:** material por capa, **más claro cuanto más sale**: la capa de menos saliente en `verde`, las intermedias
  en `ocre` y la más alta en `claro` (los remates que dibujan la silueta de noche). Con tres capas: verde / ocre /
  claro; con dos: ocre / claro; con una: ocre. Siempre sobre el campo `verde` del muro.
- **Encajar:** la malla del grabado no debe salirse del campo (holgura ≥ 0 a cada lado) ni hundirse en el fondo.

### Contrafuerte y media columna
- `contrafuerte_monumental`: el `contrafuerte` actual, escalado en espíritu: tres sillares que se estrechan (1 × 1 m en
  la base) hasta ~4,8 m y un **cuerno** de carnero encima (`t.curva`, `claro`) hasta 5,4 m. Sirve para las juntas y
  las esquinas de los muros monumentales; lleva el mismo `fondo` que ellos (1 m) para que no queden escalones.
- `media_columna`: mitad de una columna estriada adosada al muro (fuste de `t.fuste` con estrías y aros, radio 0,45 m,
  alto 3,6 m con capitel de carnero). **Origen: el centro de su planta (0,9 × 0,45)**, con la espalda cortada a ras en Y = +0,225 (la cara del muro) y el fuste hacia −Y. Choque: caja
  (no prisma ni cilindro).

### Pila ritual y círculo
- `pila_ritual`: baja y ancha (radio 0,8, alto 0,8 m), de piedra del kit con pinchos de hierro en el borde; boca
  hundida con el nodo `Fuego` en su centro. No pone llama ni luz: la pone el nivel (la llama blanca es de la esperanza).
- `circulo_ritual`: **disco plano** de 6,4 m de diámetro con un anillo inciso y **diez lunas crecientes** repartidas
  por él (los sitios del corro del prompt §6), a 1–2 cm de relieve. **Riesgo conocido:** las losas del kit se
  descartaron en `t2-atmosfera` por parecer manchas. Para que se lea con 1–2 cm, el dibujo va **en un color que
  contraste** con el suelo (`claro` para las lunas, `junta` oscura para la incisión) además del relieve, y se pisa sin
  choque. Se valida en la **fase 1**, de noche.

### Colocación y escena de muestra
- Las piezas de la cámara se colocan con **giros de 45°** (el muro de G3 es la diagonal noroeste del octógono, de
  4,24 m): se amplía la regla «giros de 90°» de `docs/drazgos.md` (la cámara se rota a mano, `muestra_drazgo` lo hace).
  Los dos huecos de 0,12 m por esquina los cubren los contrafuertes de 1 × 1 m.
- `muestra_drazgo` gana un **«rincón de la cámara»**: la esquina noroeste a escala real (muros de 5 m, G1/G2 en el
  oeste, G3 en la diagonal, G4 al norte, contrafuertes y media columna, pila y círculo con un brasero P1 delante),
  visto con la cámara del juego. Los demás no se mueven.

### Casos límite
- Un grabado con un `huecos` vacío o con una forma de menos de 3 vértices: el script falla con mensaje claro, no
  fabrica una malla rota.
- Un motivo del JSON que no cabe en el campo (ancho/alto mayores): error, no se recorta en silencio.
- Un id de grabado nuevo en el JSON sin entrada en `PIEZAS`: el script lo recoge de todas formas (se recorre el
  JSON); `KitDrazgo` solo lo conoce si está en `PIEZAS` (lo detecta la prueba).
- Las piezas se desvanecen si tapan al caballero (como todo el kit: `no_tapar`). Los muros de 5 m del norte y del
  oeste no tapan; los del sur y el este son de 1 m y no llevan esta tarea.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Primer paso (muro + G3) | Fase 1 del SPEC con puerta de aprobación; se hace en `/game-implement` | Prototipo ya en refine: rompe la regla de oro («no se toca arte») | Álvaro |
| Color de los grabados | Un material por capa, más claro cuanto más sale | Misma piedra que el campo: se lee peor de noche | Álvaro |
| Círculo | Entra en la puerta de la fase 1, como segunda prueba | Dejarlo para el final: es el mayor riesgo (losas descartadas) | Álvaro |
| Tamaño | Una sola tarea con 4 fases | Dos tareas: más trámite | Álvaro |
| Origen del grabado | Centro de la base del campo, a ras del fondo | Esquina inferior izquierda (como el JSON): no encaja con un nodo `Hueco` centrado | Claude |
| Salientes de partida | ×2 los del JSON, vía `ESCALA_SALIENTE`; decide la fase 1 | Subir la luz: Álvaro pidió salientes antes que luz | Claude (a validar) |
| Media columna | Choque de caja | Prisma de 8 lados: no hace falta y se engancha | Claude |
| Giros de 45° | Permitidos en la muestra y en el nivel | Mantener solo 90°: no cabe el octógono | Claude (tocar `docs/drazgos.md`) |
| Triángulos de G3 | Bisel solo en la cara frontal; si no basta, simplificar el borde | Subir el límite a 2.500: solo con permiso de Álvaro | Claude |

## Impacto en lo existente

- `docs/drazgos.md` dice «Rejilla de 1 m, giros de 90°»: se amplía con 45° para las piezas monumentales y se anotan
  las piezas nuevas (en implementación).
- `KitDrazgo.PIEZAS` y `drazgo_v1.PIEZAS` pasan de 21 a 21 + 6 + 5 = 32 ids. La prueba `prueba_kit_drazgo`
  recorre `TODAS`: las nuevas entran ahí y deben cumplir sus mismas reglas (planta, alto, triángulos, choque sin
  cilindros, acabado, nodos). El choque del contrafuerte y de la media columna **no** debe salirse de la planta.
- Los grabados **no tienen choque** y no son `Hueco` de nadie: se cuelgan en el `Hueco` del muro desde fuera. La
  prueba de «choque cabe en la planta» los salta (solo se aplica a piezas con choque).
- El cauce de `arte_reglas`: la fuente de verdad son los scripts; los `.glb` se regeneran, no se editan.
- Presupuesto: ninguna de las piezas actuales cambia; el tramo 3 usará muchas instancias de pocos modelos (rendimiento
  correcto con `Recursos.obtener()` como hoy).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/drazgo/drazgo_v1.py` | Funciones nuevas (`muro_monumental`, `grabado`, `contrafuerte_monumental`, `media_columna`, `pila_ritual`, `circulo_ritual`), entradas en `PIEZAS`/`ROTULOS`, y recorrer el JSON para los ids de grabado; `hoja()` con las piezas nuevas |
| `arte/escenario/drazgo/tallas.py` | Utilidades compartidas si hacen falta: lectura de `tutorial_03_grabados.json`, extrusión con bisel frontal (`relieve()`), media luna incisa (`luna_inciso()`) |
| `juego/scripts/escenario/kit_drazgo.gd` | `PIEZAS`: los 11 ids nuevos (planta, alto, tris, choque); `PISABLES` incluye `circulo_ritual` |
| `juego/scripts/escenario/muestra_drazgo.gd` | «Rincón de la cámara»: constantes de colocación con giro de 45° |
| `juego/escenas/muestra_drazgo.tscn` | Solo si hace falta un nodo; normalmente nada |
| `juego/pruebas/unitarias/prueba_kit_drazgo.gd` | `TODAS` y nodos `Hueco`/`Fuego` nuevos; encaje de cada grabado en su campo |
| `juego/pruebas/guiones/muestra_drazgo.gd` | Fotos del rincón de la cámara (`FOTOS`) |
| `arte/exportados/drazgo/`, `juego/arte/drazgo/` | 11 `.glb` nuevos (+ `.import`) |
| `docs/drazgos.md`, `docs/niveles/tutorial_03_grabados.json`, `docs/niveles/tutorial_03_prompt.md` | Piezas nuevas, giros de 45°, salientes si cambian en la fase 1 |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md` (sección del kit drazgo),
  `escenario_objetos.md` (`KitDrazgo`, `muestra_drazgo`), `pruebas.md` (`prueba_kit_drazgo`, `muestra_drazgo`),
  `docs/drazgos.md`, `docs/niveles/tutorial_03_prompt.md` §3 y §6. Código: `drazgo_v1.py` (`muro`, `panel_relieve`,
  `brasero`, `PIEZAS`, `construir`, `medir`, `hoja`), `tallas.py` (`sillar`, `dovela`, `curva`, `emblema`, `friso`,
  `fuste`, `carnero`), `kit_drazgo.gd` (`PIEZAS`, `crear`, `_choque`), `muestra_drazgo.gd` (`PIEZAS`, `_fuego`).
- **Actualizar o crear al terminar:** `escenario_objetos.md` (32 piezas, los ids nuevos, rincón de la cámara),
  `arte.md` (los scripts y el JSON como fuente de los grabados), `pruebas.md` (cambios de `prueba_kit_drazgo` y
  `muestra_drazgo`), `cobertura.txt` si se añade algún archivo, `arte_reglas.md` con la lección de la fase 1
  (relieve legible a 14 m) y `docs/drazgos.md`. Palabras clave: «monumental», «grabado», «círculo ritual», «pila».
  Ficha de `mundo_continuo` / `niveles_demo` solo si cambian (no se espera).
- **Corregido durante el refinado:** nada; las fichas del kit coinciden con el código.

## Arte y sonido

- **Sonido:** no aplica.
- **Referencias:** `recursos/tutorial_03_grabados.png` (los cinco motivos, «más claro = más relieve» y dónde van) y
  `recursos/tutorial_03_vistas.png` (lo que se ve jugando: isométrica, 40° de inclinación, 14,3 m de alto visible).
  Los vértices, en `docs/niveles/tutorial_03_grabados.json`.
- **Medidas en Blender** (`medir()` de `drazgo_v1.py`): planta, alto, triángulos; y para cada grabado, holgura ≥ 0
  con el campo de su muro (se mide con las mallas ya construidas).
- **Cómo se ve:** hoja de vistas `arte/previews/drazgo/hoja_kit.png` con las piezas nuevas; fotos del rincón de la
  cámara (`muestra_drazgo --capturas`).

## Plan de implementación

**Fase 1 — La puerta (muro + G3 + círculo).** *Se para al terminar; sigue solo con el visto bueno de Álvaro.*
1. En `tallas.py`: lectura del JSON y extrusión con bisel frontal; en `drazgo_v1.py`: `muro_monumental_4` y
   `grabado_g3_diosa_luna`, con `Hueco`. Medir (≤ 2.500 y ≤ 1.500 triángulos, alto 5 m, encaje).
2. `circulo_ritual` (disco con anillo y 10 lunas incisas, colores de contraste).
3. Las tres en `KitDrazgo.PIEZAS` (+ `PISABLES` del círculo) y un primer «rincón de la cámara» en `muestra_drazgo`: la
   diagonal noroeste a 45° con G3, brasero delante y el círculo; foto desde la cámara del juego, **de noche**, con
   `--capturas`. Tomar dos fotos como la del prompt (zoom ×1,3, 14,3 m de alto visible) y una más cerca.
4. Pruebas unitarias de las tres. **Mostrar las fotos a Álvaro y esperar su visto bueno.** Si el relieve no se lee:
   subir `ESCALA_SALIENTE` (×3, ×4) antes de tocar la luz; si el círculo parece una mancha, subir contraste y relieve.
   Lo decidido se anota en este SPEC y en el JSON.

**Fase 2 — El resto de muros y grabados.**
5. `muro_monumental_2` y los grabados G1, G2, G4, G5 (cada uno medido).
6. Colocar en la muestra G1, G2 (oeste) y G4/G5 (norte), con sus muros y contrafuertes de junta.

**Fase 3 — Contrafuerte, media columna y pila.**
7. `contrafuerte_monumental`, `media_columna`, `pila_ritual` con sus nodos y choques; en `PIEZAS` y en la muestra.

**Fase 4 — Cierre.**
8. `hoja()` con todas las piezas nuevas y los cinco grabados colocados; enseñar la hoja y las fotos del rincón.
9. Probar romper cada prueba nueva a propósito. `pruebas.bat cambios` en verde.
10. Actualizar el conocimiento (fichas de «Conocimiento», índices, `docs/drazgos.md`).

## Criterios de aceptación

- [x] **CA1** — Los 11 `.glb` nuevos existen, caben en su planta y su alto, y respetan el presupuesto (≤ 2.500 por pieza,
  ≤ 1.500 por grabado) · *Cómo se comprueba:* `medir()` de `drazgo_v1.py` y `prueba_kit_drazgo`
- [x] **CA2** — Cada muro tiene el campo del tamaño pedido (3,2 × 2,0 y 1,4 × 2,4), con la base a 0,95 m y el nodo
  `Hueco` en el centro de la base · *Cómo se comprueba:* `prueba_kit_drazgo` (nodo y posición) y medida en Blender
- [x] **CA3** — Cada grabado cabe en el campo de su muro (holgura ≥ 0) y sus vértices son los del JSON · *Cómo se
  comprueba:* prueba unitaria de encaje; cambiar un vértice del JSON y regenerar cambia el `.glb`
- [x] **CA4** — Ninguna pieza nueva lleva choque de cilindro; el choque de cada una cabe en su planta · *Cómo se
  comprueba:* `prueba_kit_drazgo`
- [x] **CA5** — Todas se desvanecen al tapar al caballero y traen la oclusión · *Cómo se comprueba:*
  `prueba_kit_drazgo` (`prueba_acabado`)
- [x] **CA6** — `pila_ritual` trae el nodo `Fuego` · *Cómo se comprueba:* `prueba_kit_drazgo`
- [x] **CA7** — Las 21 piezas actuales no cambian (mismos `.glb`) · *Cómo se comprueba:* `arte/kit/huella.py` o el hash
  de los `.glb` antes y después, y `prueba_kit_drazgo`
- [x] **CA8** — **Puerta de la fase 1:** G3 en `muro_monumental_4` se lee desde la cámara del juego, de noche y con un
  brasero delante, a 14,3 m de alto visible; el círculo no parece una mancha · *Cómo se comprueba:* **Álvaro mirando
  las fotos y dando su visto bueno**
- [x] **CA9** — Los cinco grabados, colocados en la escena de muestra, se ven desde la cámara del juego y hay una hoja
  de vistas de las piezas nuevas · *Cómo se comprueba:* fotos de `muestra_drazgo --capturas` y
  `arte/previews/drazgo/hoja_kit.png`; **lo valida Álvaro**
- [x] **CA10** — `pruebas.bat cambios` en verde, sin `ERROR` de Godot ni fugas, y `prueba_conocimiento` en verde ·
  *Cómo se comprueba:* `juego/pruebas/resultado.txt`

## Pruebas

- `prueba_kit_drazgo` (unitaria): `TODAS` pasa a incluir los 11 ids; los grabados se saltan «choque cabe en la planta»
  y se comprueba su encaje en el campo; nodos `Hueco` (los dos muros) y `Fuego` (pila).
- `muestra_drazgo` (guion): el caballero no atraviesa el muro monumental ni la pila; fotos del rincón de la cámara.
- **Validar rompiendo a propósito:** agrandar un grabado por encima de su campo, quitar el nodo `Fuego`, meter un
  cilindro como choque de la pila, subir un muro por encima de 5 m y mover el campo a otra altura; cada prueba tiene
  que fallar.

## Riesgos

- **G3 puede pasar de 1.500 triángulos** (varias formas de ~40 vértices, con bisel). No se sabe hasta medirlo; plan
  de reserva en «Diseño».
- **El relieve de 2–6 cm no se lee a 14 m** sin más salientes o color: por eso la fase 1 es una puerta.
- **El círculo se ve como una mancha** (las losas se descartaron por eso): contraste de color + relieve, y se mira en
  la fase 1; si no vale, se propone otra solución (decalque o material del terreno) a Álvaro, no se impone.
- Aquí no hay Python en el PATH (Git Bash): los scripts se lanzan con Blender, que lleva el suyo.
- 32 `.glb` en `juego/arte/drazgo/`: el arranque no debería notarlo (se cargan al construir el tramo), pero si el
  tramo 3 sube el arranque más de 1 s, se pregunta antes de cachear o cargar por proximidad (norma del mundo continuo).

## Preguntas abiertas

- Ninguna. Valores por defecto aceptados: salientes ×2 (se decide en la fase 1), bisel frontal de 0,5 cm.

## Historial

- 2026-12-17 — creada y aprobada por Álvaro.
- 2026-12-18 — implementada. Fase 1 aprobada por Álvaro con los salientes ×2: escritos en el JSON (4–12 cm) y `ESCALA_SALIENTE` = 1. Desviaciones: el origen de `media_columna` es el centro de su planta (0,9 × 0,45), con la espalda a ras del muro, para cumplir la regla «origen en el centro de la planta» de la prueba del kit; el muro oeste de la muestra se hizo de 4 + 2 + 4 m (10 m, como el de la cámara); al rincón de la cámara se llega rodeando por el sur (el muro oeste cierra el paso).
