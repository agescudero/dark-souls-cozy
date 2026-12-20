# Tramo 4 del tutorial en greybox: «El sello drazgo»

- **Tarea:** `t4-greybox`
- **Estado:** implementada
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Construye en greybox el tramo 4 del tutorial, «El sello drazgo», como tramo nuevo del mundo continuo. Lee
> docs/niveles/tutorial_04_prompt.md §1, §2, §3 (tramo 4) y los beats ⑥, ⑦, ⑩ y ⑪ de §4; mira
> docs/niveles/tutorial_04_mapa.png. Los datos están en docs/niveles/tutorial_04_nivel.json. Fichas: mundo_continuo y
> escenario_tramos.
>
> Alcance: `TramoSello` («Tramo4») en `NivelTutorial`, desplazado (188, 0, −115), con `MapaSello` (datos puros) y su
> prueba unitaria, como `MapaCamara`. Costura con la salida del tramo 3 (que aquí acaba en (20, 46)); el dibujo del tramo 4
> no se queda las celdas del arco ni de la cámara (§2). Suelos y alturas de §2 (escalinata de z = 43 a z = 37). Muros como
> cajas: 3,5 m al oeste y al norte del pasillo (y el chaflán del relieve), 5 m al norte, noroeste, noreste y oeste de la
> sala, pretil de 1 m en el resto. Balaustrada del mirador con límite de 3 m. Ladera al este y acantilado al norte. Puerta
> de la sala como caja de 6 × 4,5 m, cerrada, con un atajo de depuración para abrirla; pedestales en caja; relieve como un
> panel liso del kit. Rocas del mirador. Un `Marker3D` por beat (`T4_B06`…`T4_B11`). Sin zonas de enemigos ni checkpoint.
> El `FinProvisional` pasa del tramo 3 (línea z = 5) al tramo 4 (línea x = 19, de z = 4 a z = 7). Adapta los guiones que hoy
> llegan al «Continuará…» del tramo 3. Puntos «sala del sello» y «mirador» en `NivelTutorial.AVANCES`. Mide el arranque
> antes y después: si sube más de 1 s, pregúntame antes de optimizar.
>
> Hecha cuando: con los sellos apagados por atajo, voy andando de la cámara a la bajada sin carga, sin costura y sin
> atascarme; nada me tapa (el muro norte de la cámara y el marco de la puerta se vuelven transparentes); el relieve se ve
> de frente al subir los peldaños. Guiones `t4_recorrido` y `t4_limites`, con fotos por beat en
> `arte/previews/tutorial_04/greybox/`.

Respuestas de Álvaro en el refinado: (1) para jugar a mano, **tecla de depuración** que apaga los sellos de la cámara y abre
la puerta; (2) el botón «Avanzar» del menú **despliega un submenú** con cada salto (hoy solo «Batalla del mago negro»; se
añaden los nuevos), en vez de más botones sueltos en el menú inicial.

## Resumen

Se añade el tramo 4 al mundo continuo, tras la cámara de la llama: el pasillo del relieve, la sala del sello (con la
puerta grande cerrada y los dos pedestales) y el mirador, con la salida «bajada» al oeste. Es solo geometría, colisión,
marcadores y recorrido en cajas: los cristales, el puzle, la panorámica y la atmósfera son tareas posteriores
(`t4-cristal-pila`, `t4-sala-sello`, `t4-panoramica`, `t4-atmosfera`; ver `docs/niveles/tutorial_04_tareas.md`). El
«Continuará…» provisional se muda al final de este tramo.

## Experiencia de juego buscada

Tras vencer al mago, el caballero sale por el arco y sigue andando, sin cargas ni costura: el pasillo sube por una
escalinata, gira por un chaflán donde un relieve queda de frente a la cámara (sin que nada lo señale), entra en una sala
tranquila con una puerta enorme y dos pedestales, y, pasada la puerta, sale a una terraza sobre un acantilado. Nada
tapa al caballero: el muro norte de la cámara (al entrar en el pasillo) y el marco de la puerta (al salir al mirador) se
vuelven transparentes. En greybox todo son cajas lisas con los colores de siempre.

## Alcance

- **Incluye:**
  - `MapaSello` (datos puros) + `CampoSello` (relieve) + `TramoSello` + `DecoradoSello` (cajas), y su prueba unitaria.
  - Colgar `Tramo4` de `NivelTutorial` (desplazamiento (188, 0, −115), el último de la lista).
  - Muros, pretiles, balaustrada con límite de 3 m, ladera este, acantilado norte, rocas, relieve (panel liso), puerta
    cerrada (6 × 4,5 × 0,8 m) con atajo, pedestales en caja (sin cristal ni columna visible: ver «Diseño»).
  - Un `Marker3D` por beat: `T4_B06`…`T4_B11`.
  - `FinProvisional` del tramo 3 → tramo 4; adaptar los guiones.
  - Entradas `sala_sello` y `mirador` en `NivelTutorial.AVANCES` y submenú «Avanzar» con los tres saltos.
  - Tecla de depuración (solo `OS.is_debug_build()`): apaga los sellos de la cámara y abre la puerta del tramo 4.
  - Guiones `t4_recorrido` y `t4_limites`, con fotos por beat; medida de arranque antes/después.
- **No incluye:**
  - Cristales, hilos de luz, fijar, maná, el hundimiento escalonado de la puerta (§5.5), la panorámica y su trigger
    (z = 9,5), el interactuable «Contemplar», luces, haces, antorcha, luciérnagas, sonido (`t4-atmosfera`, `t4-sala-sello`,
    `t4-panoramica`).
  - Los cambios del tramo 3 (cristal de la pila, oratorio, bloqueos nuevos): son de otras tareas. Aquí el tramo 3 solo
    pierde el `FinProvisional`.
  - Zonas de enemigos y checkpoints nuevos.
  - Arte final: el relieve es un panel liso; el motivo (figura con túnica y bastón) es de `kit-drazgo-sello`.

## Diseño

Coordenadas locales del tramo 4 (x, z) en metros; mundo = local + (188, 0, −115). Datos: `docs/niveles/tutorial_04_nivel.json`
(§3 y §2 de `docs/niveles/tutorial_04_prompt.md`); la hoja `tutorial_04_mapa.png` los dibuja.

**Formas pisables (`MapaSello.FORMAS`, como `MapaCamara.FORMAS`):**

| id | forma | datos | suelo | altura |
|---|---|---|---|---|
| `salida3` | camino ancho 4 | (20, 54,5) → (20, 46) | piedra | +10 (solo para que el dibujo del tramo 4 conozca su costura; ver «Costura») |
| `pasillo` | polígono | (18,47) (18,36,5) (21,5,33) (30,33) (30,26) (34,26) (34,37) (22,37) (22,47) | piedra | +10 hasta z = 43; +11,5 desde z = 37 |
| `escalinata` | camino ancho 4 | (20,43) → (20,37) | piedra | de +10 (z = 43) a +11,5 (z = 37); 14° |
| `sala` | polígono (octógono 18 × 14) | (25,12) (39,12) (41,14) (41,24) (39,26) (25,26) (23,24) (23,14) | losas | +11,5 |
| `umbral` | polígono | (29,11) (35,11) (35,12,2) (29,12,2) | losas | +11,5 |
| `mirador` | polígono | (27,11) (37,11) (40,8,5) (40,3) (22,3) (22,8) | losas | +11,5 |
| `bajada` | camino ancho 3 | (22, 5,5) → (16, 5,5) | tierra | +11,5 |

- **Pendiente:** solo `escalinata` (como en el tramo 3: peldaños pintados sobre una rampa; los peldaños visibles, si se
  hacen, son de `t4-atmosfera`). Donde se solapa con una forma llana, manda la llana.
- **La bajada es pisable solo hasta x = 16** (el JSON la dibuja rayada hasta x = 6: es «bloqueado», será la bajada de otro
  diseño). Más allá, ladera y límite invisible. La línea del «Continuará…» (x = 19) queda dentro de lo pisable.
- **Dibujo (`MAPA`) y costura.** El dibujo mide 48 × 56, pero `MapaSello.MAPA = Rect2(0, 0, 48, 46)` (z < 46): las celdas
  de z ≥ 46 son del tramo 3 (arco, cámara). Hecho comprobado en `NivelPorTramos.dueno()`: de los dibujos que contienen una
  celda gana el primero de la lista, y el tramo 3 va antes que el 4; el recorte es, pues, lo que deja claro el reparto
  y lo que fija la prueba. El pasillo empieza en z = 47 y la salida del tramo 3 acaba en (20, 46): se solapan 1 m más allá
  del dibujo, donde ya mide el tramo 3 (altura y pisable son el máximo de los tramos: sin escalón ni agujero).
  `MARGEN` de bosque como `MapaCamara` (15).
- **Alturas.** Pasillo +10 hasta z = 43; escalinata de z = 43 a z = 37 (de +10 a +11,5, 14°); todo lo demás +11,5.
- **Muros (cajas, grosor y alto del JSON `muros` + §2):**

| Dónde | Alto |
|---|---|
| Pasillo, oeste y norte (incluido el chaflán del relieve): (17,5 47)→(17,5 36,29)→(21,29 32,5)→(29,5 32,5)→(29,5 29); de ahí a (29,5 26,5), pretil de 1 m (un muro alto en el final taparía el rincón suroeste de la sala) | 3,5 m |
| Pasillo, sur y este (22,5 47)→(22,5 37,5)→(34,5 37,5)→(34,5 26,5) | pretil 1 m |
| Sala, oeste y noroeste: (22,5 24,21)→(22,5 13,79)→(24,79 11,5)→(29, 11,5) | 5 m |
| Sala, norte (junto a la puerta) y noreste: (35, 11,5)→(39,21 11,5)→(41,5 13,79) | 5 m |
| Sala, este y sureste, sur, suroeste: (41,5 13,79)→(41,5 24,21)→(39,21 26,5)→(34,5 26,5); (29,5 26,5)→(24,79 26,5)→(22,5 24,21) | pretil 1 m |
| Mirador (balaustrada): (22, 2,5)→(40,5 2,5)→(40,5 8,7)→(37,5 11,2) | pretil 1 m |

  Los muros de 5 m van como cajas enterradas `FONDO_MURO` (6 m) bajo el suelo, como en `DecoradoCamara`; los de 3,5 m,
  igual. Los pretiles son cajas de 1 m (el salto es de 1 m: no se salta por encima de un pretil en el tramo; no es un
  problema porque el otro lado es la ladera con límite invisible).
- **Límites.** La ladera y el bosque salen de `CampoRelieve`/`ConstructorTerreno` como en el tramo 3 (límite invisible en
  la capa `Capas.LIMITES`). Al norte del mirador, el acantilado: más allá de la balaustrada el terreno cae mucho (el
  JSON lo dibuja como una franja de 2,1 m de «barranco» a lo ancho del tramo) y el límite invisible mide 3 m. Al este de la
  sala, ladera (JSON: barranco x 42,3–48, z 2,1–30). Ningún árbol entre la cámara de juego y lo pisable (`tapa_lo_pisable()`,
  copiado de `TramoCamara`) ni dentro de lo pisable (`admite_arbol`).
- **Puerta de la sala.** `PuertaDrazga` (ya existe) con `tam = Vector3(0.8, 4.5, 6.0)` en (32, 11,5), cerrada; `alto_colision`
  = 4,5. A la vista es la losa del kit estirada: sirve de greybox. Expuesta como `TramoSello.puerta`. «Atajo»: `puerta.abrir_ya()`
  para los guiones y la tecla de depuración (siguiente punto).
- **Pedestales.** Dos cajas de 2,4 × 1,3 × 2,4 m en (26,5, 15) y (37,5, 15), con colisión (no se suben). Sin columna ni
  cristal (es de `t4-sala-sello`).
- **Relieve.** Un panel liso del kit drazgo de (18,9, 35,6) a (20,6, 33,9), en el chaflán, mirando al sureste: se coloca
  igual que el panel de relieve de `DecoradoCamara` (`KitDrazgo`; leer cómo lo hace antes de elegir la pieza).
  Sin luz propia.
- **Rocas del mirador.** (24,2, 9,6) radio 0,9 y (38,6, 3,9) radio 0,7, con colisión (como `_cuerpo_prisma`, o el
  decorado de rocas que ya exista; elegir lo que haya).
- **Beats (`Marker3D`, a ras del suelo, `MapaSello.BEATS`):** `T4_B06` (20,6, 35,6) (el punto del JSON está sobre el borde del chaflán); `T4_B07` (32, 13) y `T4_B09` (32, 13) (el
  punto del JSON, (32, 11,5), cae dentro de la puerta: se usa 1,5 m delante de la losa); `T4_B08` (37,5, 17,5), delante del
  pedestal este (el JSON da el plinto); `T4_B10` (32, 3,3); `T4_B11` (19, 5,5). *(Ajustable: el marcador sirve para colocar
  al caballero y la cámara en los guiones.)*
- **`FinProvisional` en el tramo 4.** `a = (19, 4)`, `b = (19, 7)`, `distancia` 0,8 como hoy. `puerta = TramoSello.puerta`:
  no salta hasta que la puerta esté abierta (lo mismo que hará `permitido` con la panorámica en `t4-panoramica`; en greybox
  la panorámica no existe y basta la puerta). En el tramo 3: se quita `fin`, `FIN_A`/`FIN_B` y el `permitido` ligado al sello.
  Nota de diseño: sin el `permitido`, nada impide pisar la línea con el sello de salida ardiendo… porque el sello
  bloquea físicamente el paso a la salida del tramo 3 y la puerta del tramo 4 está cerrada hasta el atajo.
- **Tecla de depuración.** Sin acción nueva en `project.godot`: se lee en `NivelTutorial._unhandled_input`
  (`InputEventKey` F9) y solo si `OS.is_debug_build()`. Efecto: `camara.apagar_combate()` (sellos fuera **y combate
  desconectado**, que es lo que ya hacen los guiones) y `sello.puerta.abrir_ya()`. Se quita cuando la implemente `t4-sala-sello`
  (los sellos los apaga el cristal de la pila; la puerta, los dos cristales). Comentario en el código que lo diga.
- **Avances (`NivelTutorial.AVANCES`):** hoy `&"camara"` (20, 29,5) del tramo 3. Se añaden `&"sala_sello"` →
  (32, 22) del tramo 4 mirando al norte `(0,0,-1)`, con la puerta cerrada, y `&"mirador"` → (32, 8) mirando al norte, con la
  puerta abierta (`abrir_ya()`). En ambos, los sellos de la cámara apagados (`camara.apagar_combate()`), porque son lugares
  que se alcanzan tras el jefe. `aplicar_avance()` hoy usa `MapaCamara.altura()`: se cambia a `altura_pisable()` del nivel
  para valer con cualquier tramo, y el desplazamiento del tramo sale de la entrada (como ya hace).
- **Submenú «Avanzar».** Hoy el botón «Avanzar» de `escenas/menu_inicio.tscn` (metadato `avance = camara`, texto
  `menu_avanzar`) carga el tutorial directamente. Pasa a **abrir un submenú** (en la misma escena: una caja oculta que se
  muestra y esconde al pulsar «Avanzar»), con tres botones y «Volver»: «Batalla del mago negro» (`camara`), «Sala del sello»
  (`sala_sello`), «Mirador» (`mirador`). «Volver» (y «cancelar») regresa al menú principal. Foco en el primer botón;
  teclado, ratón y mando como hoy. Textos nuevos en `juego/datos/textos.csv` (y el `.translation` que se regenere al
  importar). «Batalla del mago negro» hace lo que hacía «Avanzar».

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Desplazamiento | (188, 0, −115) | no | `MapaSello.DESPLAZAMIENTO` |
| Dibujo | `Rect2(0, 0, 48, 46)` | no | `MapaSello.MAPA` |
| Margen de bosque | 15 m | sí | `MapaSello.MARGEN` |
| Alturas | +10 / +11,5 | no (diseño) | `MapaSello.ALTURA_PASILLO`, `ALTURA_SALA` |
| Escalinata | z = 43 → 37 | no | `MapaSello.ESCALINATA_ABAJO`, `ESCALINATA_ARRIBA` |
| Alto de muros | 3,5 / 5 / 1 m | sí | `MapaSello.ALTO_MURO_PASILLO`, `ALTO_MURO_SALA`, `ALTO_PRETIL` |
| Límite del mirador | ≥ 3 m (el genérico de `ConstructorTerreno`: 4 m) | sí | `ConstructorTerreno.ALTO_MURO` |
| Puerta | 6 × 4,5 × 0,8 m en (32, 11,5) | no | `MapaSello.PUERTA_*` |
| Pedestales | 2,4 × 1,3 × 2,4 m | no | `MapaSello.PEDESTALES` |
| Tecla de depuración | F9 | sí | `NivelTutorial` |

### Casos límite

- **Morir en el tramo 4:** sin checkpoint nuevo, reaparece en el memorial de K (tramo 2), como manda §2. Al reaparecer se
  reinicia el mundo (`reiniciar_mundo`): hoy los sellos y el jefe del tramo 3 vuelven a su estado. El tramo 4 no tiene nada
  que reiniciar; la puerta (si se abrió por atajo) se queda abierta. *(En el greybox no se puede morir aquí: sin enemigos ni
  vacío; el acantilado lo impide el límite de 3 m.)*
- **Caer fuera de lo pisable** (si un guion o un salto lo consigue): `suelo_seguro()` del `Tramo` devuelve el último suelo.
  El tramo 4 no declara foso.
- **Pausa o menú abierto:** `FinProvisional` ya exige `jugador.con_control()`.
- **Con mando y teclado:** nada nuevo; la tecla de depuración es solo de teclado y solo en depuración.
- **Avance «mirador»** con el «Continuará…» a 13 m: no salta hasta pisar la línea con la puerta abierta; ya lo está.
- **Reaparición tras un avance:** `aplicar_avance()` fija el punto como memorial activo (hoy lo hace así): el punto del tramo 4
  pasa a ser el sitio de reaparición en esa partida; es el comportamiento actual del avance «cámara».
- **Tapar:** el muro norte de la cámara (z₃ = 9,5) lo vuelve transparente el sombreador `no_tapar`, que lee los
  materiales de los muros; los muros de cajas del tramo 4 deben usar el mismo material que los de `DecoradoCamara`.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cómo se juega a mano con sellos y puerta cerrados | Tecla de depuración F9, solo en builds de depuración | Puerta interactuable provisional (adelanta el beat ⑦ y hay que tirarla); solo guiones (no podría recorrerlo) | Álvaro |
| Menú «Avanzar» | Submenú con un botón por salto (Batalla del mago negro, Sala del sello, Mirador) | Botones sueltos en el menú inicial | Álvaro |
| Cuántos saltos nuevos | Dos, uno por punto pedido en `AVANCES` | Uno solo («sala del sello»): `AVANCES` pide dos | Claude (Álvaro dijo «otro»; se confirma al aprobar) |
| Puerta | `PuertaDrazga` con `tam` 6 × 4,5 × 0,8 | Caja nueva sin clase: `t4-sala-sello` la amplía (§5.5) y `FinProvisional.puerta` ya la entiende | Claude |
| Recorte del dibujo | `MAPA = Rect2(0, 0, 48, 46)` | Compositor que filtre celdas: innecesario, el reparto ya es «el primero de la lista» | Claude |
| Bajada pisable | Hasta x = 16 | Hasta x = 6 como el dibujo (sería un camino a ningún sitio) | Claude |
| `FinProvisional` | Cierra con `puerta`; sin `permitido` | `permitido` con «panorámica vista» (esa bandera es de `t4-panoramica`) | Claude |
| Marcadores `T4_B07`, `T4_B08` | Delante de la puerta y del pedestal | El punto exacto del JSON (caen dentro de la puerta y del plinto) | Claude |
| Medir el arranque | `print_verbose` de `NivelTutorial: construido en N ms` (ya existe), 5 arranques antes y 5 después con `--verbose`, mediana | Medir a ojo | Claude |

## Impacto en lo existente

- **Reglas de código:** `CLAUDE.md`, «Mundo continuo»: se cumple (un tramo, sin escena nueva, no nombra a otro tramo;
  `FinProvisional` y `Tramo4` solo conocen su propio mapa). `TramoSello` **no** puede nombrar a `TramoCamara`: lo que
  necesite del tramo 3 lo hace `NivelTutorial` (apagar sellos, avances).
- **`TramoCamara`:** pierde `fin`, el `FinProvisional` y su `permitido`; se quita `MapaCamara.FIN_A`/`FIN_B`. Cualquier
  `tramo.fin` de un guion se rompe: lista en «Archivos». `apagar()` del tramo 3 pierde el desactivar el fin; si el tramo 4 existe,
  `NivelTutorial` ofrece un `apagar_fin()`/`apagar_tramo_4()` para los guiones que cruzan sin probarlo (ver abajo).
- **Guiones que dependen del «Continuará…» del tramo 3** (hecho al leer `grep`): `t3_recorrido`, `t3_sombrero`,
  `t3_recarga` (solo `permitido`), `tutorial_ruinas`, `tutorial_memorial`, `tutorial_costura`, `t2_recorrido`,
  `t2_foso_devolver`, `piloto_camara`. Los que solo comprueban «no se ha cruzado» pasan a `nivel.sello.fin`; los que llegan a la
  línea (`t3_recorrido`, `tutorial_ruinas`, `tutorial_memorial`) siguen andando por el tramo 4 con la puerta abierta por
  atajo (`MapaSello.RUTA`: una lista de puntos que `t4_recorrido` también usa). **`t3_sombrero` y `t3_recarga`** comprobaban
  que el permiso de «Continuará…» depende del sello: ese permiso ya no existe; se sustituye por `sello_salida.esta_bloqueando()`
  (la propiedad real que decide si se sale de la cámara), sin andar hasta el final.
- **Tarea posterior que reajusta el tramo 3:** `t4-cristal-pila` cambia los bloqueos (z = 10,9 y z = 25,7) y apaga los sellos
  con el cristal; no choca con esta (aquí no se tocan).
- **`prueba_conocimiento`:** exige que cada archivo nuevo tenga ficha en `ia/conocimiento/estructura/`.
- **`cobertura.txt`:** añadir las líneas de los archivos nuevos (`mapa_sello`, `campo_sello`, `tramo_sello`, `decorado_sello`) con
  `t4_recorrido t4_limites` y las de `tramo_camara`/`nivel_tutorial` con los guiones nuevos.
- **Otras specs abiertas:** `grep -m1 "Estado:" juego/tasks/*/SPEC.md` — ninguna otra toca `nivel_tutorial.gd` ni `tramo_camara.gd`
  con estado distinto de «implementada» que yo haya visto; **comprobarlo al empezar** (`/game-implement`) y avisar si
  `atuendo-rapido` o `fijar-blancos` (worktrees abiertos) han tocado `AVANCES` o el menú.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_sello.gd` (nuevo) | Datos puros: `DESPLAZAMIENTO`, `MAPA`, `MARGEN`, `FORMAS`, `PENDIENTES`, `MUROS`, `PUERTA_*`, `PEDESTALES`, `ROCAS`, `RELIEVE`, `BEATS`, `FIN_A/FIN_B`, `RUTA`; consultas `transitable`, `altura`, `forma_en`, `altura_escalinata`, `losas`, `suelo_en`, `zona_en` (siempre `&""`), `admite_arbol` |
| `juego/scripts/escenario/campo_sello.gd` (nuevo) | `CampoSello` (CampoRelieve) como `CampoCamara`; el acantilado norte y la ladera este vía `_alto_ladera()`/`_retocar()` si hace falta |
| `juego/scripts/escenario/tramo_sello.gd` (nuevo) | `TramoSello`: copia la estructura de `TramoCamara` (`_ready`, `mapa`, `campo`, `transitable`, `tapa_lo_pisable`, `_marcadores`); `fin`, `puerta` |
| `juego/scripts/escenario/decorado_sello.gd` (nuevo) | `DecoradoSello`: muros, pretiles, pedestales, rocas, relieve; sigue `DecoradoCamara` (`_muro`, `_pieza_muro`, `_pretil`, `_cuerpo_prisma`) |
| `juego/scripts/escenario/nivel_tutorial.gd` | `var sello: TramoSello`, `agregar_tramo(..., "Tramo4", MapaSello.DESPLAZAMIENTO)`; `AVANCES` + `aplicar_avance()` (altura del nivel, sellos y puerta); tecla de depuración |
| `juego/scripts/escenario/tramo_camara.gd` | Quita `fin`, `permitido` y el nodo; `apagar()` sin `fin` |
| `juego/scripts/escenario/mapa_camara.gd` | Quita `FIN_A`/`FIN_B` |
| `juego/scripts/escenario/fin_provisional.gd` | Solo comentarios («hoy, ⑪ del tramo 4») |
| `juego/scripts/interfaz/menu_inicio.gd`, `juego/escenas/menu_inicio.tscn`, `juego/datos/textos.csv` | Submenú de «Avanzar» |
| `juego/pruebas/unitarias/prueba_mapa_sello.gd` (nueva) | Ver «Pruebas» |
| `juego/pruebas/unitarias/prueba_mapa_camara.gd` | Quita lo del `FIN_A/FIN_B` |
| `juego/pruebas/guiones/t4_recorrido.gd`, `t4_limites.gd` (nuevos) | Ver «Pruebas» |
| `juego/pruebas/guiones/t3_recorrido.gd`, `t3_sombrero.gd`, `t3_recarga.gd`, `tutorial_ruinas.gd`, `tutorial_memorial.gd`, `tutorial_costura.gd`, `t2_recorrido.gd`, `t2_foso_devolver.gd`, `tutorial_avance.gd`, `pruebas/piloto/piloto_camara.gd` | De `nivel.camara.fin` a `nivel.sello.fin` (o `apagar`); `tutorial_avance` pasa a probar el submenú y los tres avances |
| `juego/pruebas/cobertura.txt`, `juego/pruebas/LEEME.md` | Líneas de los archivos y guiones nuevos |
| `arte/previews/tutorial_04/greybox/` | Fotos por beat (las genera `t4_recorrido --capturas`) |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/mundo_continuo.md`, `ia/conocimiento/estructura/escenario_tramos.md` (secciones
  «Base y composición», «El tramo 3», `FinProvisional`, `PuertaDrazga`), `ia/conocimiento/estructura/escenario_niveles.md`
  (solo `NivelTutorial`/`AVANCES`) y la de `interfaz` (menú de inicio) si el índice la nombra. Código: `tramo_camara.gd`, `mapa_camara.gd`,
  `decorado_camara.gd`, `campo_camara.gd`, `nivel_por_tramos.gd` (`dueno`, `muestra`).
- **Actualizar o crear al terminar:**
  - `escenario_tramos.md`: sección nueva «El tramo 4, «El sello drazgo»» (`tramo_sello`, `mapa_sello`, `campo_sello`,
    `decorado_sello`); `FinProvisional` ahora en el tramo 4; `TramoCamara` sin `fin`; prueba y guiones en «Pruebas y mecánicas».
  - `mundo_continuo.md`: la tabla (desplazamiento, alturas y muros del tramo 4, «Continuará…» en el tramo 4), el texto del jugador
    y la historia (`t4-greybox`).
  - `escenario_niveles.md`: `NivelTutorial` con el tramo 4, `AVANCES`, tecla de depuración; la ficha del menú si la hay.
  - `ia/conocimiento/estructura/INDICE.md` y `mecanicas/INDICE.md`: palabras clave (tramo 4, sello, mirador, sala del sello, relieve, avanzar).
  - `juego/pruebas/LEEME.md`.
- **Corregido durante el refinado:** `mundo_continuo.md` tenía una frase duplicada («Tras la puerta. Tras ella…»): arreglada.

## Arte y sonido

No aplica (greybox: cajas, el panel liso y la losa estirada del kit). Referencias: `docs/niveles/tutorial_04_mapa.png`,
`docs/niveles/tutorial_04_nivel.json`.

## Plan de implementación

1. **Medir el arranque antes** (sin tocar nada): 5 arranques con `--verbose`, mediana de «NivelTutorial: construido en N ms» y,
   si `tutorial_rendimiento` lo da, los fps. Apuntarlo en `PROGRESO.md`.
2. `MapaSello` + `prueba_mapa_sello` (datos y consultas; pasa en verde sin el motor). Romperla a propósito.
3. `CampoSello` y `TramoSello` mínimos (suelo + bosque + marcadores), colgado de `NivelTutorial`; `prueba_tramos`/`prueba_mapa_camara` en verde.
4. `DecoradoSello` (muros, pretiles, límites, pedestales, relieve, rocas) y la puerta cerrada con atajo.
5. `FinProvisional` al tramo 4 y adaptar los guiones que lo usan (lista en «Impacto»).
6. `AVANCES`, `aplicar_avance()` y tecla de depuración.
7. Submenú «Avanzar» y textos; `tutorial_avance` ampliado.
8. Guiones `t4_recorrido` y `t4_limites` con fotos; ver las fotos, ajustar lo que tape o atasque.
9. **Medir el arranque después**; si sube más de 1 s respecto a antes, **parar y preguntar a Álvaro** (no optimizar por cuenta propia).
10. Actualizar el conocimiento (ver «Conocimiento»), `cobertura.txt` y `LEEME.md`.
11. `pruebas.bat cambios` en verde (se pasa también `prueba_conocimiento`).

## Criterios de aceptación

- [x] **CA1** — `MapaSello`: alturas (+10 hasta z = 43, +11,5 desde z = 37, 14° en la escalinata), todas las formas pisables conectadas sin
  escalón > 0,3 m ni cuesta > 16,5°, los 6 beats en lo pisable, sin zona de enemigos, la línea del «Continuará…» pisable ·
  *unitaria `prueba_mapa_sello`*
- [x] **CA2** — Costura: el dibujo del tramo 4 acaba en z = 46 y no incluye celdas de tramo 3 (`MapaSello.MAPA` y `NivelTutorial.dueno()`
  para puntos del arco y de la cámara dan `Tramo3`); en (20, 46) las dos alturas valen +10 y ambos tramos dan pisable · *unitaria
  (en `prueba_tramos` o la nueva)* y *guion `tutorial_costura`*
- [x] **CA3** — Nada que tape: desde cada punto pisable del pasillo, la sala y el mirador, ningún muro, tronco ni árbol tapa al
  caballero mirando desde la cámara, salvo lo que se vuelve transparente por `no_tapar` (el muro norte de la cámara y el marco de
  la puerta); sin árboles dentro de lo pisable ni bajo +10 en el oratorio (no aplica aquí) · *guion `t4_limites`*
- [x] **CA4** — Límites: no se sale del tramo andando, corriendo, saltando ni rodando por ≥ 20 bordes (oeste y norte del pasillo, chaflán,
  sala, balaustrada y acantilado, ladera este, final de la bajada); el límite del mirador mide 3 m · *guion `t4_limites`*
- [x] **CA5** — Recorrido: con la puerta abierta por atajo, de la sala del foso a la bajada andando, sin carga ni fundido ni costura
  visible, sin atascos ni caídas, pasando por `T4_B06`, `T4_B07`, `T4_B08`, `T4_B09`, `T4_B10` y `T4_B11`, que existen a ras de
  suelo; sin checkpoint nuevo · *guion `t4_recorrido`*
- [x] **CA6** — La puerta cerrada **bloquea** (el caballero no la cruza) y, tras `abrir_ya()`, no · *`t4_recorrido`*
- [x] **CA7** — El «Continuará…» salta en la línea x = 19 (z de 4 a 7) con la puerta abierta, y **no** en el tramo 3; no salta con la
  puerta cerrada · *`t4_recorrido`, `t3_recorrido` adaptado*
- [x] **CA8** — El relieve está a la vista de frente al subir los peldaños: el panel mira al sureste y está en el cuadro de la cámara
  de juego cuando el caballero está en la escalinata (z entre 43 y 37) · *captura del guion + `prueba_mapa_sello` (la orientación)*
- [x] **CA9** — `AVANCES` tiene `sala_sello` y `mirador`; con cada uno el caballero aparece a ras de suelo en su sitio, con el
  control y los sellos de la cámara apagados; en `mirador` la puerta está abierta · *guion `tutorial_avance`*
- [x] **CA10** — «Avanzar» despliega un submenú con tres saltos y «Volver»; cada uno pone `EstadoJuego.avance` · *guion `tutorial_avance`*
- [x] **CA11** — F9 en depuración apaga los sellos y abre la puerta; en un build exportado no existe · *guion* (con `OS.is_debug_build()` verdadero en el piloto) y revisión del código
- [x] **CA12** — Arranque: la mediana del tiempo de construcción de `NivelTutorial` no sube más de 1 s; si sube, se para y se pregunta · *medida en `PROGRESO.md`*
- [ ] **CA13** — Álvaro, jugando con F9: va de la cámara a la bajada de una tacada, sin atascarse; el relieve se ve de frente al subir; nada le tapa
  · *lo valida Álvaro jugando* y **fotos por beat** en `arte/previews/tutorial_04/greybox/`
- [x] **CA14** — `pruebas.bat cambios` en verde y `prueba_conocimiento` sin archivos huérfanos

## Pruebas

- **Unitaria nueva `prueba_mapa_sello`:** alturas de la tabla, continuidad y pendientes, beats pisables, costura, muros (alto y posición), relieve,
  puerta y pedestales fuera de lo pisable, línea del fin pisable. *Se rompe a propósito:* cambiar la altura de la sala a +11, mover el pasillo
  1 m, cambiar un muro de 5 a 1 m y recortar mal el `MAPA`.
- **Unitaria `prueba_mapa_camara`:** sin `FIN_A/FIN_B`.
- **Guion `t4_recorrido`** (modelo: `t3_recorrido`): arranca con la puerta abierta por atajo y sin enemigos (`apagar_combate()`), anda de la sala del foso o de la
  salida del tramo 3 por los seis beats hasta la bajada, comprueba marcadores, que no hay carga y que sale «Continuará…»; la
  parte de la puerta cerrada la prueba antes. Con `--capturas`, una foto por beat. *Se rompe:* levantar un muro en medio, no abrir la puerta, mover la línea del fin.
- **Guion `t4_limites`** (modelo: `t3_limites`): bordes, árboles, tapar; encuadre del mirador. *Se rompe:* quitar el límite de 3 m y bajar un muro.
- **Guiones adaptados:** ver «Impacto». `tutorial_avance` pasa a cubrir el submenú.
- **Rendimiento:** `tutorial_rendimiento` en verde.

## Riesgos

- **Arranque:** el tramo 4 es un tramo más con bosque y terreno (48 × 56 + margen). El coste de `CampoRelieve` y `ConstructorBosque` del tramo 3
  fue notable; si sube > 1 s se pregunta antes de cachear, repartir o cargar por proximidad (norma de `CLAUDE.md`).
- **`dueno()` y el recorte:** la tarea `t3-greybox` ya tuvo que recortar `MapaRuinas.MAPA`; un error aquí deja celdas con dos
  dueños o agujeros en la costura (de ahí CA2).
- **Transparencia:** que se vuelva transparente el muro norte de la cámara depende de su material, no de este tramo; el marco de la puerta del mirador
  depende de que la puerta y los muros de la sala usen el mismo sombreador `no_tapar`. Si la puerta estirada del kit no lo
  usa, se vería en CA13: se corrige en `PuertaDrazga` (la ficha dice que «el acabado del kit se desvanece si tapa al caballero»).
- **Muchos guiones tocados** (10): riesgo de olvidar uno; `grep -rn "camara.fin"` debe quedar vacío.
- **Conflicto de fusión** con `atuendo-rapido` y `fijar-blancos` (worktrees abiertos) si tocan `nivel_tutorial.gd`, el menú o `AVANCES`.
- **Menú:** el submenú toca una escena y los textos (`.translation` binario): regenerar al importar.

## Preguntas abiertas

- **Un salto nuevo o dos.** Álvaro escribió «añadiríamos otro aquí»; `AVANCES` pide «sala del sello» y «mirador». Valor por
  defecto: **dos** botones (Sala del sello, Mirador). Si quiere solo uno, se queda con «Sala del sello» y `mirador` solo en `AVANCES`.
- **Tecla.** F9 por defecto (ninguna acción actual la usa; comprobarlo con `grep` antes).

## Historial

- 2026-12-20 — creada (borrador).
- 2026-12-20 — aprobada por Álvaro con los valores por defecto de las preguntas abiertas (dos saltos nuevos en «Avanzar»; tecla F9).
- 2026-12-20 — implementada en greybox (ver PROGRESO.md): ajustes sobre el diseño por lo que mostraron las pruebas (marcador B06 desplazado, formas solapadas ≥ 0,5 m en cada unión, muro alto del pasillo acortado 2,5 m, límite del mirador el genérico de 4 m).
