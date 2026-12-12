# Diseño del mago negro (minijefe recurrente): modelo y clips

- **Tarea:** `diseno-mago-negro`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-12 · **Última revisión:** 2026-12-12

## Petición original

> Vamos a mejorar el diseño del mago negro original. Tenemos un diseño de mago negro enemigo bastante simple (no el del
> personaje al ponerse la túnica). Usándolo como base (manteniendo ese rollo orko de he-man o black mages de final
> fantasy), lo vamos a mejorar, darle detalles, hacerle algo más amenazante, ya que se tratará de un minijefe recurrente
> a lo largo del juego. No necesariamente debe aumentar de tamaño.

## Resumen

Personaje nuevo, `mago_negro`, que sustituye como enemigo al mago v1 (`mago_enemigo`: sombrero gris, abrigo granate, ojos
de brasa). Un «Orko que ha salido mal»: travieso y siniestro. **Anda** encorvado cuando es un personaje más (cinemáticas,
escenarios) y **flota** cuando combate. Se entregan el modelo, sus clips y el sombrero caído, importados en el juego y
listos para usar. La IA, la pelea y los efectos van en otra tarea.

## Experiencia de juego buscada

- Se reconoce de un vistazo por la silueta (sombrero enorme y torcido, manos grandes) y por **los ojos de brasa, que se
  ven desde la cámara del juego**: en la v1 los tapaba el ala.
- Andando parece un viejo mago inofensivo y algo cómico. Cuando se despega del suelo, el jugador sabe que empieza la pelea.
- Da mal rollo y cae bien: es el enemigo que siempre vuelve.
- No se confunde con el caballero con la túnica v2 (sombrero y capa granates) ni con el hechicero oscuro de la corte
  (azul noche y oro, capucha, llama violeta, flota recto y solemne).

## Alcance

- **Incluye:** modelo `mago_negro`, los 16 clips de abajo, el sombrero caído como `.glb` aparte, sus holguras, la copia e
  importación en `juego/arte/`, una prueba unitaria y la ficha de diseño.
- **No incluye:**
  - IA, escena `.tscn`, vida, ataques reales ni colocación en la demo o el tutorial.
  - Efectos: rayos y explosiones de la derrota, bolas de fuego, luz del farolillo. Aquí solo se animan las reacciones del
    cuerpo y se fijan los fotogramas en que van (tabla «Fotogramas para el motor»).
  - La interacción con los restos (dar equipo u objetos). Queda decidida abajo para la tarea de la pelea.
  - Sonidos.
  - Cambios en la túnica v2 del protagonista o en el hechicero oscuro.

## Diseño

### Aspecto

| Pieza | Cómo es |
|---|---|
| Postura | Encorvado: torso hacia delante, cabeza adelantada, hombros subidos. |
| Sombrero | Gris carbón casi negro, mayor que el de la v1 (copa ≈ ×1,2 sobre ella). Torcido hacia un lado, con la copa **quebrada** en dos dobleces y la punta colgando. Ala ancha e irregular, **levantada por delante y hacia los lados (±60° del frente)** y caída por detrás, con un **mordisco** en el lado izquierdo. Dos o tres **remiendos** granates con puntadas gruesas de hilo claro. Cinta granate. Ala y copa flexibles, con muelles. |
| Cara | Hueco negro sin luz (material `negro_vacio`, acabado en `_vacio`). Sin rasgos. |
| Ojos | Rombos angulosos de brasa, más grandes que en la v1 (≈ ×1,35) y **desiguales**: el izquierdo más abierto, el derecho entrecerrado. Brillan. |
| Bufanda | Granate apagado, raída, sube hasta tapar donde iría la boca (guiño a Orko), con dos puntas sueltas que ondean con muelles. |
| Túnica | Carbón, hasta el suelo andando. El bajo acaba en **jirones** de largo desigual con muelles, con el forro granate asomando. Cinturón de cuero con hebilla de latón gastado. |
| Piernas | Cortas, con botas de cuero oscuro y puntera levantada. Solo se ven andando. |
| Manos | Mangas anchas y raídas de las que salen **manos enguantadas grandes** (≈ ×1,4 las de la v1) con cuatro dedos afilados. Es lo que telegrafía los hechizos. |
| Bastón | Propio, en la mano derecha: raíz nudosa y retorcida, con una **garra de raíz** arriba que aprieta una **brasa**. No usa `hechicero_v1.baston()`. |
| Farolillo | Jaulita de latón al cinto, en el lado izquierdo, con una **llamita de esperanza robada** dentro: **blanca**, como las llamitas del juego (`LlamaEsperanza.COLOR`): la única luz fría y limpia que lleva, entre tanta brasa. Se balancea con muelles. |
| Amuletos | Huesecillos y dientes colgando de la cinta del sombrero (3) y del cinturón (2), con muelles. |
| Grimorio | Pequeño, al costado derecho del cinturón, atado con dos correas cruzadas. Rígido. |

**Asimetría a propósito:** ningún detalle se repite en espejo. Prioridad si sobran triángulos: ojos, sombrero, manos y
farolillo se quedan; grimorio y amuletos del cinto se simplifican primero.

### Paleta (valores iniciales, ajustables a ojo en el juego)

| Material | Color | Uso |
|---|---|---|
| `negro_carbon` | `#26252B` | túnica, sombrero, mangas |
| `negro_carbon_osc` | `#18171C` | pliegues, cara interior del ala |
| `negro_granate` | `#5A1820` | bufanda, forro, cinta, remiendos |
| `negro_hilo` | `#A8977A` | puntadas |
| `negro_cuero` | `#3A2A1E` | cinturón, correas, botas, grimorio |
| `negro_guante` | `#1B181A` | guantes |
| `negro_laton` | `#9A7434` (metal) | hebilla, farolillo |
| `negro_hueso` | `#D8C79C` | amuletos |
| `negro_raiz` | `#3B2A20` | bastón |
| `negro_brasa` | `#FF7A2A` (brilla) | ojos, brasa del bastón |
| `negro_esperanza` | `#FFFFFF`, el de `LlamaEsperanza.COLOR` (brilla) | llamita del farolillo |
| `negro_vacio` | `#000000`, sin luz | cara |

### Medidas

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cuerpo | el del caballero (mismos pivotes, escala 1) | no | `mago_negro_v1.py` |
| Altura de vuelo | 0,20 m ± 0,03 m de vaivén | sí | `medidas()["flota"]`, solo en los clips de vuelo |
| Inclinación en vuelo | 8–12° hacia delante, con un balanceo lateral irregular | sí | clips `flotar*` |
| Triángulos | < 8.000, incluido el sombrero suelto oculto | no | — |

### Dos formas de moverse, un solo modelo

- **Andando:** pies en el suelo, túnica casi hasta el suelo, piernas visibles.
- **En combate:** flota. Las piernas se recogen dentro de la túnica (la escala de sus pivotes baja a ≈ 0,05 durante
  `elevarse`) y los jirones se juntan y cuelgan hacia abajo y atrás.
- Todo va **horneado en los clips**: el juego solo cambia de animación, no mueve ni oculta nada. La colisión del personaje
  no sube con él: se queda en el suelo, así que la espada lo alcanza igual.

### Clips (24 fps, en el sitio)

| Clip | Fotogramas | Bucle | Qué hace |
|---|---|---|---|
| `reposo` | 48 | sí | En pie, encorvado, apoyado en el bastón; mira de reojo una vez. |
| `caminar` | 24 | sí | Pasitos cortos, el bastón toca el suelo una vez por ciclo. |
| `correr` | 16 | sí | Carrera apresurada, sujetándose el sombrero con la izquierda **por delante del ala**, nunca dentro. |
| `reir` | 36 | no | Los hombros suben y bajan y se balancea el sombrero. Para cinemáticas. |
| `elevarse` | 30 | no | Se agacha (1–8), abre los brazos y sube a 0,20 m (8–22), se asienta (30 = primer fotograma de `flotar`). |
| `flotar` | 48 | sí | Reposo de combate: vaivén irregular, dedos de la izquierda inquietos. |
| `flotar_avanzar` / `flotar_atras` | 24 | sí | Se inclina hacia donde va y los jirones quedan detrás. |
| `flotar_der` / `flotar_izq` | 24 | sí | Igual, de lado. |
| `lanzar` | 28 | no | Recoge la izquierda junto a la cadera (8) y empuja a la altura del pecho (12). Vuelve a `flotar`. |
| `conjuro_grande` | 60 | no | Sube 8 cm más y recoge los brazos (1–16), carga temblando con el bastón al frente (16–34), suelta (36) y se queda abierto y vulnerable (36–52) antes de volver. |
| `recibir_dano` | 18 | no | Sacudida hacia atrás en el aire; el sombrero se descoloca y vuelve. |
| `aturdido` | 48 | sí | Baja a 0,10 m, ladeado, con los brazos caídos y la cabeza dando vueltas. |
| `posarse` | 24 | no | Inverso de `elevarse`; acaba en `reposo`. |
| `derrota` | 84 | no | Ver abajo. |

Nada por encima del hombro ni por detrás de la cabeza (`arte_reglas`): los gestos grandes van al frente y a los lados.

### La derrota

1. **1–40, los impactos:** cuatro sacudidas bruscas en direcciones distintas (6, 14, 22 y 32), cada una más fuerte. Suelta
   el bastón en la última.
2. **40–54, se esfuma en su sombrero:** la túnica se encoge y se retuerce hacia arriba, hasta que el sombrero se traga
   cuerpo, brazos y bufanda. Los ojos son lo último que se ve (hasta el 52).
3. **54–84, cae el sombrero:** cae solo desde donde estaba, rebota una vez (66) y queda **ladeado, apoyado en el suelo** (76–84).

El último fotograma coincide con `sombrero_caido_v1.glb` (mismo sitio y giro), para que el juego pueda cambiar uno por otro
sin que se note. Ese sombrero son los **restos**: el caballero interactúa con ellos y normalmente recibe equipo o un objeto.
Se hará en la tarea de la pelea con `Interactuable`.

### Fotogramas para el motor (se copian a la ficha de diseño)

| Clip | Fotograma | Qué disparará la tarea de la pelea |
|---|---|---|
| `lanzar` | 12 | Bola de fuego desde la mano izquierda |
| `conjuro_grande` | 16–34 / 36 | Carga en la brasa del bastón / suelta |
| `derrota` | 6, 14, 22, 32 | Rayo y explosión sobre el cuerpo |
| `derrota` | 54 | Última explosión, la que tapa el cambio al sombrero suelto |
| `derrota` | 66 | Golpe del sombrero en el suelo |
| `derrota` | 84 | Cambiar por `sombrero_caido_v1.glb`, interactuable |

### Casos límite

- **Le pegan andando** (cinemática interrumpida): no hay clip de daño en el suelo; la pelea empieza siempre por `elevarse`.
- **Lo derrotan durante `conjuro_grande` o `aturdido`:** `derrota` parte de la pose de `flotar`; la mezcla de Godot (≈ 0,1 s)
  cubre la diferencia de altura.
- **Pendientes y escalones:** el vuelo es relativo al origen del personaje, sin nada especial.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuerpo | Anda como NPC; flota en combate | Solo flotar; solo piernas | Álvaro |
| Paleta | Negro, granate y brasa | La original envejecida (se confunde con la túnica v2); verde veneno (pierde el fuego) | Álvaro |
| Carácter | Travieso y siniestro | Solemne (se acerca al hechicero oscuro); espectro roto (poco cozy) | Álvaro |
| Alcance | Modelo y clips | Solo modelo; colocarlo en la demo | Álvaro |
| Arma | Bastón propio retorcido | Solo manos; bastón que levita | Álvaro |
| Derrota | Explosiones y rayos, se esfuma en su sombrero y este cae; los restos son interactuables y suelen dar equipo u objeto | Huir volando; muerte final aparte | Álvaro |
| Detalles | Farolillo, amuletos, remiendos y mordisco, y grimorio | — | Álvaro |
| Tamaño | Igual que el caballero; gana altura al flotar | +15 %; más pequeño | Álvaro |
| Nombre | Personaje nuevo `mago_negro` (v1) | `mago_enemigo_v2`: la v1 es parte del caballero y esta es un personaje de tela propio | Claude |
| La v1 | Se conserva: `hechicero_v2.py` importa su `baston()` y `comprobar_choques.py` la usa por defecto | Borrarla | Claude |
| Recoger las piernas | Escala horneada en el clip | Ocultar mallas desde GDScript: cada escena tendría que acordarse | Claude |
| Sombrero de la derrota | Copia rígida `sombrero_suelto`, colgada de la raíz y a escala ≈ 0 en los demás clips | Animar el de la cabeza: heredaría la escala del cuerpo que se encoge | Claude |
| Efectos de la derrota | En la tarea de la pelea, con los fotogramas fijados aquí | Hacerlos ya: son de Godot y sin escena no hay dónde probarlos | Claude |

## Impacto en lo existente

- **Dos personajes que flotan:** `flotar()` se aplica hoy a todos los clips del personaje. Hay que permitir que sea por clip
  sin cambiar el hechicero oscuro.
- **Personaje de tela con sombrero:** hoy el sombrero (`rig_ala`, `rig_copa`, sus colisiones y `BAST_REPOSO`) lee sus medidas
  de `HECH`, y la ropa larga, de `TELA`. El mago negro necesita los dos: `HECH = TELA` en su rama, con `ALA_*`, `COPA_*`,
  `CARA_*`, `ala_radio()` y `ala_punto()` en su script.
- **Prefijo de las mallas: `negro_`, nunca `mago_`.** `min_z()` ignora las piezas `mago_*`; con ese prefijo no mediría nada
  y el personaje no se apoyaría en el suelo.
- **`clave()` acorta la zancada y los brazos** de los personajes de tela (`MEDIDAS["zancada"]`, `["brazos"]`): declararlos.
- **`colision_faldon` mantiene la tela al 92 % de su forma de reposo:** en vuelo hay que relajarlo para que los jirones
  se junten.
- El `.glb` del caballero y los de los demás personajes **no se regeneran**.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/personajes/mago_negro/mago_negro_v1.py` (nuevo) | `pivotes()`, `rigs()`, `medidas()`, `construir()`, `CLIPS`, `MUELLES`, medidas del sombrero, `sombrero_caido()`, vistas. Modelo a imitar: `hechicero_oscuro_v1.py` |
| `arte/personajes/caballero/animaciones_v3.py` | `CORTE` (añadirlo) y `HECH = TELA` en su rama; `flotar()` y su llamada en `grabar()` por clip; `colision_faldon()`; claves nuevas y sus entradas en `ANIMS`, **antes de `rodar`**; `VIENTO` de los clips de vuelo |
| `arte/personajes/caballero/comprobar_choques.py` | Rama del mago negro: pares de «Arte y sonido» |
| `arte/exportados/mago_negro/`, `arte/previews/mago_negro/` (nuevos) | `.glb`, vistas y hojas de clips |
| `juego/arte/mago_negro/` (nuevo) | `mago_negro_v1_animado.glb` y `sombrero_caido_v1.glb`, con `importar_personaje.gd` en su `.import` |
| `juego/arte/maderas.gd` | Materiales de tela nuevos en `TELAS` |
| `juego/pruebas/unitarias/prueba_mago_negro.gd` (nuevo) | Ver «Pruebas» |
| `docs/mago_negro.md` (nuevo), `docs/biblia_arte.md`, `docs/mago_enemigo.md` | Ficha de diseño, paleta y una línea que diga que la v1 queda sustituida |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `herramientas.md`, `pruebas.md`;
  `docs/hechicero_oscuro.md` (flotar, llama), `docs/mago_enemigo.md` (v1) y `docs/hechicero.md`, «Tela con muelles».
- **Actualizar o crear al terminar:**
  - `estructura/arte.md`: script y carpetas nuevas, `mago_negro` en la lista de nombres, la v1 como sustituida.
  - `estructura/arte_reglas.md`: lección sobre flotar por clip y recoger las piernas, si sale algo no evidente.
  - `estructura/documentacion.md`: fila de `docs/mago_negro.md`.
  - `estructura/pruebas.md`: la unitaria nueva.
  - Sin ficha de mecánica: todavía no se juega.
- **Corregido durante el refinado:** `estructura/arte.md` y `estructura/INDICE.md` no llevaban a este personaje si se
  buscaba «mago negro» o «mago enemigo»; añadidas las palabras clave y dónde está la v1.

## Arte y sonido

- **Referencias en el repo:** la base es `arte/previews/mago_enemigo/` (`frente`, `cara`, `juego`, `espalda`). Para no
  parecerse: `arte/previews/hechicero/v2_frente.png` y `arte/previews/hechicero_oscuro/hechicero_oscuro_frente.png`.
- **Holguras (≥ 0 en todos los fotogramas, con las mallas ya deformadas):** manos, mangas y bastón frente a cara y sombrero;
  manos frente al tronco; bastón–suelo; sombrero–suelo; jirones–suelo andando; tela–piernas andando; farolillo y grimorio
  frente a las piernas. En `derrota` se miden los fotogramas 1–40 y el sombrero suelto contra el suelo (54–84).
- **Sonidos:** ninguno en esta tarea.

## Plan de implementación

1. **Modelo quieto.** `mago_negro_v1.py` sin clips. Vistas `frente`, `cara`, `juego` (elevación 35°), `espalda` y una
   comparativa con la v1, la túnica v2 y el hechicero oscuro. **Parada obligatoria: enseñárselo a Álvaro y no animar hasta
   que lo apruebe.**
2. Integrarlo en `animaciones_v3.py` (rama, muelles, `flotar()` por clip) con `reposo`, `caminar` y `correr`.
3. `elevarse`, los cinco `flotar*` y `posarse`.
4. `lanzar`, `conjuro_grande`, `recibir_dano`, `aturdido` y `reir`.
5. `derrota` y `sombrero_caido_v1.glb`.
6. Holguras de todos los clips y hojas de fotogramas. **Segunda parada: enseñar los clips a Álvaro.**
7. Copiar a `juego/arte/mago_negro/`, importar, `TELAS` y la unitaria. Captura con la luz y la cámara del juego mediante un
   script desechable que no se versiona (no se coloca en la demo).
8. Ficha de diseño, paleta y conocimiento.
9. `pruebas.bat` en verde.

## Criterios de aceptación

- [x] **CA1** (aprobado el 2026-12-12) — Álvaro aprueba el modelo quieto antes de animar · *Cómo se comprueba:* vistas del paso 1
- [x] **CA2** (`arte/previews/mago_negro/ojos_desde_la_camara.png`: se ven los dos; a 45°, del lejano solo un filo) — Desde la cámara del juego (35°), de frente y girado 45° a cada lado, se ven los dos ojos · *Cómo se comprueba:*
  tres renders en `reposo` y tres en `flotar`, y lo valida Álvaro
- [x] **CA3** (`comparativa.png`, enseñada con el modelo quieto) — No se confunde con la túnica v2 ni con el hechicero oscuro · *Cómo se comprueba:* comparativa a tamaño de
  juego; lo valida Álvaro
- [x] **CA4** (`en_el_motor.png`, `detalle.png`) — Lleva los cuatro detalles elegidos (farolillo, amuletos, remiendos y mordisco, grimorio) · *Cómo se comprueba:* vistas
- [x] **CA5** (7.194) — < 8.000 triángulos · *Cómo se comprueba:* `kit.tri_count`
- [x] **CA6** (`prueba_mago_negro` (clips, enlaces)) — Los 16 clips existen con su duración, y los enlaces encajan (`elevarse` acaba donde empieza `flotar`;
  `posarse`, donde empieza `reposo`) · *Cómo se comprueba:* `prueba_mago_negro.gd`
- [x] **CA7** (cambiado: no hay sombrero suelto aparte, es el de siempre; `prueba_mago_negro` (piernas, derrota)) — Andando se ven las piernas y en vuelo no; el sombrero suelto solo se ve en `derrota` desde el 54 · *Cómo se
  comprueba:* `prueba_mago_negro.gd` (escalas de los pivotes)
- [x] **CA8** (los 16 clips; mínima 0,0 cm (túnica–suelo en `posarse`)) — Todas las holguras ≥ 0 · *Cómo se comprueba:* `comprobar_choques.py -- personaje mago_negro`
- [x] **CA9** (`prueba_mago_negro` (derrota)) — El final de `derrota` coincide con `sombrero_caido_v1.glb` (< 1 cm, < 2°) · *Cómo se comprueba:* `prueba_mago_negro.gd`
- [x] **CA10** (poses de sus 38 clips idénticas a `main` (diferencia 0)) — El hechicero oscuro sigue igual · *Cómo se comprueba:* sus holguras coinciden con la tabla de
  `docs/hechicero_oscuro.md`
- [x] **CA11** (aprobados el 2026-12-12 («Todo bien»)) — Álvaro aprueba los clips · *Cómo se comprueba:* hojas de fotogramas del paso 6
- [x] **CA12** (0 fallos, 278 s) — `pruebas.bat` en verde · *Cómo se comprueba:* `juego/pruebas/resultado.txt`

## Pruebas

- **Nueva:** `prueba_mago_negro.gd`: clips y duraciones (CA6), piernas y sombrero suelto (CA7), final de la derrota (CA9).
- **Se romperá a propósito:** exportar sin `posarse`; dejar las piernas a escala 1 en `flotar`; mover 10 cm el sombrero
  caído. Cada cambio debe hacer fallar su caso.
- **Ya existentes que lo vigilan:** `prueba_acabado_personajes` (tela y acabado) y `prueba_conocimiento` (archivos en su ficha).

## Riesgos

- **Demasiado detalle a tamaño de juego:** si a la distancia normal se lee como ruido, mandan ojos, sombrero y manos.
- **Negro sobre suelo oscuro:** el hechicero oscuro ya se ve casi negro. Comprobar el carbón con la luz del juego (paso 7)
  y aclararlo si la silueta se pierde.
- **Muchos muelles a la vez** (ala, copa, bufanda, jirones, mangas, farolillo, amuletos): hornear tarda más. Los amuletos
  pueden llevar un solo hueso.
- **La pose del último clip es el reposo del `.glb`** (lección de `arte_reglas`): tras `derrota` hay que volver a la pose
  normal, o Godot rellenaría pistas con el cuerpo encogido. Todos los clips deben animar la escala de las piernas y del
  sombrero suelto.

## Preguntas abiertas

- Ninguna que cambie lo que se construye.
- *Idea para la tarea de la pelea, sin decidir:* al derrotarlo, la esperanza del farolillo se libera y vuelve al caballero.

## Historial

- 2026-12-12 — creada.
- 2026-12-12 — aprobada: Álvaro lanza `/game-implement` sobre ella sin cambios. En curso.
- 2026-12-12 — Álvaro aprueba el modelo quieto con un cambio: cara de madera negra y ropa con más textura de tela.
- 2026-12-12 — cambios al implementar (detalle en `PROGRESO.md`): sin `sombrero_suelto`, clips en archivo propio, el sombrero se traga también el bastón, en `correr` no se lo sujeta. Álvaro aprueba los clips.
- 2026-12-12 — implementada: `pruebas.bat` completo en verde.
