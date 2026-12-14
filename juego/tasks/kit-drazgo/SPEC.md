# Kit de arquitectura drazga

- **Tarea:** `kit-drazgo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-14 · **Última revisión:** 2026-12-14

## Petición original

> Kit de arquitectura de los drazgos, la civilización que vivió en Lordania antes que los humanos (mezcla de elfos y
> orcos). Primero se usará en las ruinas del tutorial 02 y después en la calzada drazga, el cruce y las puertas de
> piedra. Lee docs/biblia_arte.md, la ficha de arte_reglas, docs/mundo/lordania.md (§2.5 y §8) y
> docs/niveles/tutorial_02_prompt.md §5.9.
>
> Primero, antes de modelar todo, propónme el lenguaje visual con dos o tres piezas (un muro, una columna, el arco) y
> una hoja de vistas, y espera mi visto bueno. La idea de partida: sillares enormes y biselados; columnas gruesas con el
> fuste estriado (lo élfico) y capitel de cuernos (lo orco); arcos apuntados de dovelas grandes; la llama de Elanda
> tallada; puertas a 1,5 veces la escala humana. Piedra verdosa y ocre, distinta de las ruinas humanas del vado.
>
> Después, el kit completo en arte/escenario/drazgo/: muro (dos alturas), muro roto, columna entera, rota y caída, arco
> ciclópeo, peldaños para pintar sobre rampa, losas de 2 × 2 m, pretil, hornacina, panel de relieve (con un hueco para
> el motivo, que decidiré yo), brasero de piedra y la puerta-losa. Piezas modulares en una rejilla de 1 m, con su choque
> simple aparte, y una escena de muestra en Godot.
>
> Hecha cuando: veo la hoja de vistas del kit completo y la escena de muestra desde la cámara de juego.

Añadido por Álvaro al ver el primer boceto: «Los drazgos, estéticamente, son una mezcla entre los orcos de Warcraft y
los elfos nocturnos».

## Resumen

Un kit de piezas de arquitectura, modelado por código en `arte/escenario/drazgo/`, exportado a Godot con su choque
simple y enseñado en una escena de muestra. **El lenguaje visual ya está aprobado** (segundo boceto,
`recursos/boceto_v2_hoja.png`, fuente `recursos/boceto/boceto_v2.py`): no hay que volver a pedir visto bueno antes de
modelar.

## Experiencia de juego buscada

Un lugar viejo, solemne y que no construyeron humanos: piedras enormes y brutas (orco) trabajadas con curvas finas
(élfico). Se distingue de un vistazo de las ruinas humanas del vado. De noche, los remates claros (cuernos, colmillos,
nervio del arco, luna y llama) dibujan la silueta aunque la piedra se apague.

## Alcance

- **Incluye:** las piezas de la tabla de «Diseño», sus `.glb`, su choque, su acabado en Godot, la hoja de vistas, la
  escena de muestra con capturas desde la cámara de juego, la prueba unitaria y la documentación.
- **No incluye:**
  - **colocar el kit en el tutorial** ni tocar `MapaRuinas`, `DecoradoRuinas` o `TramoRuinas` (es `t2-atmosfera`);
  - el nodo `PuertaDrazga` que abre la losa (es `t2-sala-foso`): aquí solo la pieza, separada de su marco;
  - el motivo del relieve (lo decidirá Álvaro), el fuego, las luces y el sonido definitivos;
  - raíces, hiedra y musgo colgante del nivel; las estatuas (tarea `estatua-elanda-variantes`).

## Diseño

### Lenguaje visual (aprobado; la referencia es `recursos/boceto_v2_hoja.png`)

| Rasgo | Cómo es |
|---|---|
| Sillares | Enormes (1,4–2 m de largo), bisel de **una sola cara** de 7 cm (arista viva), vértices movidos 3,5 cm y 0–2 esquinas rotas; junta oscura rehundida |
| Muros | Zócalo saliente, hiladas y albardilla ocre algo torcida. El alto lleva **friso** de tallo ondulado con hojas apuntadas, **más grueso que en el boceto** (tallo ≥ 6 cm de radio, hojas ≥ 0,45 m): desde la cámara se veía fino |
| Columnas | Gruesas; fuste de 10 estrías anchas **en espiral** (55°) con éntasis; cincho de hierro con pinchos; corona de hojas apuntadas; ábaco cuadrado y **capitel de carnero** (dos cuernos estriados que caen y se enroscan hacia delante) |
| Arco | **Apuntado** y esbelto: luz 4 m, arranque 1,6 m, radio 3,8 m; dovelas grandes de canto desigual; nervio fino por delante que se riza en los arranques y acaba en una aguja corta; dos colmillos en cada imposta; cinchos de hierro |
| Emblema | **Media luna abierta hacia arriba que abraza la llama de Elanda** (la llama de tres lenguas de la estatua). Es el símbolo drazgo de la diosa |
| Orco | Desconchones, contrafuerte en talud rematado en colmillo, hierro oxidado, pinchos |
| Élfico | Curvas largas, espirales, hojas, lunas |

Warcraft es solo referencia de ambiente: **ningún motivo, pieza ni textura se copia** de ese juego.

### Paleta

| Nombre | Color | Uso |
|---|---|---|
| drazgo_verde / drazgo_verde_osc | `#68715A` / `#555E4B` | sillares (la mayoría) / zócalos, clave, fuste en sombra |
| drazgo_ocre | `#9C8552` (algún sillar, `#8C7750`) | albardillas, impostas, ábaco, sillares sueltos |
| drazgo_claro | `#CDB57C` | **remates**: cuernos, colmillos, nervio, aguja, luna, llama, friso |
| drazgo_junta | `#2B2F25` | juntas |
| drazgo_hierro | `#3E2C24` (metal 0,6; rugosidad 0,6) | cinchos y pinchos |

Los valores son los del boceto en Blender: **se ajustan en Godot** bajo la noche del tramo 2 (ahí la piedra tira a gris
azulado). Criterio: los remates claros deben seguir dibujando la silueta.

### Piezas

Medidas en metros, como `ancho (X) × fondo (Z) × alto`. **Rejilla de 1 m:** muros, losas, peldaños y marcos ocupan una
planta de metros enteros; el origen de toda pieza está **en el centro de su planta, a ras de suelo**, y su frente mira a
+Z de Godot (−Y en Blender), con giros de 90°. Los adornos (colmillos, nervio, cuernos) pueden sobresalir de la planta.
Los objetos sueltos (columnas, brasero) se centran en un punto de la rejilla.

| id | Planta × alto | Choque | Notas |
|---|---|---|---|
| `muro_alto_4`, `muro_alto_2` | 4 (2) × 1 × 2,5 | 1 caja | friso; el de 4 m, con emblema |
| `muro_bajo_4`, `muro_bajo_2` | 4 (2) × 1 × 1,0 | 1 caja | el del lado de la cámara: **nada por encima de 1 m**, adornos incluidos |
| `muro_roto` | 4 × 1 × 2,5 → 0,8 | 2–3 cajas escalonadas | sillares caídos al pie, dentro de su choque |
| `contrafuerte` | 1 × 1 × 2,5 (+ colmillo) | 1 caja | se arrima al frente de un muro alto |
| `columna` | basa 1,35; ≈ 3,5 | prisma de 8 lados, radio 0,6 | capitel de carnero |
| `columna_rota` | basa 1,7; 1,6 | prisma de 8 lados, radio 0,8 | la cobertura de la sala del foso |
| `columna_caida` | 4 × 2 × ≤ 1,1 | 2–3 cajas | tambores tumbados y el capitel |
| `arco` | 6 × 1 (jambas de x ±2 a ±3); vértice ≈ 6, más la aguja | 2 cajas (las jambas, hasta 2,5) | paso libre de 4 m |
| `peldano_4`, `peldano_2` | 4 (2) × 0,7 | **ninguno** | se inclina con la rampa; el labio sobresale ≤ 4 cm |
| `losa_a`, `losa_b`, `losa_c` | 2 × 2 | **ninguno** | entera, partida y hundida; cara alta ≤ 2 cm sobre el suelo |
| `pretil_2` | 2 × 0,5 × 0,6 | 1 caja | |
| `hornacina` | 2 × 1 × 2,5 | 1 caja | módulo de muro con nicho apuntado; el nicho, vacío |
| `panel_relieve` | 6 × 0,5 × 2,0 | 1 caja | marco drazgo y **campo liso rehundido** de ≈ 4,4 × 1,2, con un nodo vacío `Hueco` en su centro |
| `brasero` | 1 × 1 × 1,1 | prisma de 8 lados, radio 0,45 | cuenco con cuernos; nodo vacío `Fuego`; sin llama |
| `puerta_marco` | 5 × 1 × ≈ 3,2 | 2 cajas (jambas de x ±2 a ±2,5) | paso de 4 × 2,6; el dintel no choca |
| `puerta_losa` | 4 × 0,4 × 2,6 | 1 caja | pieza aparte: se hunde 2,6 m sin asomar; emblema en el frente |

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Triángulos por pieza | muros ≤ 2.500 · columna y arco ≤ 4.500 · losas y peldaños ≤ 300 · resto ≤ 2.500 | sí | `drazgo_v1.py` (`medir()`) |
| Catálogo (ruta, planta, choque) | la tabla de arriba | sí | `KitDrazgo` (`juego/scripts/escenario/kit_drazgo.gd`) |

### Casos límite

- **Tapar al caballero:** todo material del kit usa un sombreador con `no_tapar` (el arco, la columna y el marco quedan
  a menudo entre la cámara y él).
- **Choques:** nunca `CylinderShape3D` (se engancha); cajas o prismas convexos en la capa `Capas.ESCENARIO`. El choque
  no sigue los adornos: colmillos y cuernos no enganchan.
- **Piezas giradas:** el adorno va solo en el frente; la espalda es sillar liso pero cerrado (sin caras abiertas).
- **Piezas repetidas:** materiales y formas por `Recursos.obtener()`; nada de estado mutable en `static var`.
- **Sin parpadeo:** losas y peldaños no comparten plano con el suelo sobre el que van.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Capitel | Carnero | Toro (la recomendación de Claude) y corona de cuatro cuernos | Álvaro |
| Estilo | Orco + elfo nocturno (boceto v2) | El boceto v1, demasiado liso | Álvaro |
| Escala | Arco ≈ 6 m, columna ≈ 3,5 m | Más grande (tapa) y más contenido (impresiona menos) | Álvaro |
| Noche | Aclarar los remates | Saturar todo; dejarlo así | Álvaro |
| Símbolo | Media luna que abraza la llama | Solo la llama | Álvaro |
| Choque | Datos en `KitDrazgo`, aparte de la malla | Una `.tscn` por pieza (el nivel se monta por código) | Claude |
| Acabado | `piedra_tallada.gdshader` con la paleta drazga (ya tiene `no_tapar`, ruido y musgo); hierro con `liso.gdshader` | Un sombreador nuevo (solo si el anterior no basta, sin cambiar la estatua) | Claude |
| Llama | Importar `llama_relieve` de `estatua_diosa_v1.py` sin editarlo | Copiarla (duplicado) o moverla a `kit.py` (chocaría con `estatua-elanda-variantes`) | Claude |
| Fundido | Importar `fundir()` de `poblado_rume_v1.py` (una malla por material, oclusión en el vértice) | Otra copia de la función | Claude |
| Puerta | Marco y losa separados, paso 4 × 2,6 (una puerta humana serían ≈ 1,6 m) | Una sola pieza (no se podría hundir) | Claude |

## Impacto en lo existente

- **Nada del juego cambia:** el kit no se coloca en ningún nivel.
- **Para `t2-atmosfera`** (anotar en `docs/niveles/tutorial_02_tareas.md`): las columnas (basa 1,35 m) son más gordas
  que los pilares del greybox (0,7 × 0,7 × 2,4); el arco deja 4 m de paso frente a los 5 del greybox y mide 6 m de
  ancho frente a 6,6; los muros del kit tienen 1 m de fondo (greybox: 1,4 en el atrio, 0,9 en el foso). El marco de la
  puerta de salida queda en el lado de la cámara: confiar en `no_tapar` o dejar solo las jambas.
- `estatua-elanda-variantes` (otra rama, abierta) toca `estatua_diosa_v1.py`: aquí solo se importa.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/drazgo/drazgo_v1.py` (nuevo) | `PIEZAS` (una función por pieza), `materiales()`, `medir()`, `exportar()`, `vistas()` |
| `arte/escenario/drazgo/tallas.py` (nuevo) | Sillar, dovela, curva, emblema, friso, fuste (salen del boceto) |
| `arte/exportados/drazgo/`, `juego/arte/drazgo/` (nuevos) | `drazgo_<id>_v1.glb` (LFS) y su copia para Godot |
| `juego/scripts/escenario/kit_drazgo.gd` (nuevo) | `KitDrazgo`: catálogo tipado y `crear(id) -> Node3D` (modelo, material, choque) |
| `juego/escenas/muestra_drazgo.tscn` y `juego/scripts/escenario/muestra_drazgo.gd` (nuevos) | La muestra |
| `juego/pruebas/unitarias/prueba_kit_drazgo.gd` (nuevo) | Ver «Pruebas» |
| `juego/pruebas/guiones/…` (nuevo, `muestra_drazgo`) | Fotos desde la cámara de juego |
| `docs/drazgos.md` (nuevo), `docs/biblia_arte.md`, `docs/mundo/lordania.md` §2.5, `docs/niveles/tutorial_02_prompt.md` §5.9, `tutorial_02_tareas.md` | Lenguaje visual, paleta y notas |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `escenario_tramos.md`,
  `pruebas.md`, `herramientas.md`; `ia/conocimiento/mecanicas/acabado_visual.md`.
  Código de referencia: `poblado_rume.gd` (`_pieza()`, `_cuerpo()`, `_material()`), `poblado_rume_v1.py` (`fundir()`,
  `exportar()`, `medir()`, `vistas()`), `juego/arte/shaders/no_tapar.gdshaderinc`.
- **Actualizar o crear al terminar:** `arte.md` (`arte/escenario/drazgo/`, `juego/arte/drazgo/`, comando),
  `escenario_objetos.md` (o ficha nueva) para `KitDrazgo` y la muestra, `escenas.md`, `pruebas.md`,
  `documentacion.md` (`docs/drazgos.md`), índices con las palabras «drazgo», «kit», «arco», «columna».
- **Corregido durante el refinado:** `estructura/escenario_tramos.md` decía que `DecoradoRuinas` es `Node3D`; es
  `RefCounted`.

## Arte y sonido

- Fuente de partida: `recursos/boceto/boceto_v2.py` (y `boceto_v1.py`, que importa). **Es desechable:** se pasa a
  `arte/escenario/drazgo/` limpio, con tipos de pieza, semilla fija por pieza y sin las tomas del boceto.
- Fallos conocidos del boceto, a corregir: friso fino; los tubos tienen el origen en (0, 0, 0) (cada pieza necesita su
  origen en el centro de la planta); colmillos y cuernos deben nacer dentro de la piedra, sin huecos.
- Hoja de vistas: `arte/previews/drazgo/hoja_kit.png`, con todas las piezas rotuladas desde el ángulo del juego
  (azimut 315, elevación 35,264 en Blender), el caballero para la escala y un detalle de capitel, emblema y puerta.
- Sin sonido.

### Escena de muestra

Un rincón de santuario que use **todas** las piezas: entrada por el arco, muros altos y bajos, columnas entera, rota y
caída, una rampa de ≤ 16° con peldaños, losas, pretil, hornacina, panel, dos braseros (con una luz naranja
provisional) y la puerta. Luz y ambiente de la noche del tramo del tutorial, cámara de juego (`CamaraIso`) y el
caballero andando (se abre y se juega con F6). Si `Jugador` exige demasiado del nivel para funcionar suelto, se le da
lo mínimo (grupos `mapa` / `nivel`), sin tocar su código.

## Plan de implementación

1. `tallas.py` y `drazgo_v1.py` con `muro_alto_4`, `columna` y `arco`: exportar, medir y comparar con el boceto v2.
2. El resto de piezas; `medir()` comprueba planta, altura, origen y triángulos. Enseñar la hoja de vistas.
3. `KitDrazgo` con materiales y choque, y su prueba unitaria.
4. Escena de muestra, ajuste de color bajo la noche, guion de fotos. Enseñar las capturas.
5. Documentación (`docs/`) y conocimiento; `pruebas.bat` en verde.

## Criterios de aceptación

- [x] **CA1** — Existen los `.glb` de todas las piezas de la tabla. · *Cómo se comprueba:* `prueba_kit_drazgo`.
- [x] **CA2** — Cada pieza respeta su planta, altura (los bajos, ≤ 1 m) y presupuesto de triángulos, con el origen en el
  centro de la planta. · *Cómo se comprueba:* `medir()` en Blender y `prueba_kit_drazgo` sobre las cajas envolventes.
- [x] **CA3** — Cada pieza con choque lo tiene dentro de su planta, en `Capas.ESCENARIO` y sin cilindros; losas y
  peldaños no tienen. · *Cómo se comprueba:* `prueba_kit_drazgo`.
- [x] **CA4** — Todo material del kit desvanece lo que tapa al caballero. · *Cómo se comprueba:* `prueba_kit_drazgo` y
  una captura con el caballero detrás de una columna y del arco.
- [x] **CA5** — Hoja de vistas del kit completo, fiel al boceto v2. · *Cómo se comprueba:* Álvaro la valida.
- [x] **CA6** — Escena de muestra desde la cámara de juego, donde los remates se leen de noche y se distingue del estilo
  del vado. · *Cómo se comprueba:* capturas en `arte/previews/drazgo/` y Álvaro andando por ella.
- [x] **CA7** — `pruebas.bat` en verde. · *Cómo se comprueba:* `juego/pruebas/resultado.txt`.

## Pruebas

`prueba_kit_drazgo.gd` (unitaria): carga cada pieza del catálogo, mide su caja envolvente, revisa choques y
materiales. Para validarla se rompe a propósito: una ruta mal escrita, un choque fuera de la planta, un
`CylinderShape3D` y un material sin `no_tapar`. Guion `muestra_drazgo`: el caballero cruza el arco y sube la rampa sin
atascarse.

## Riesgos

- De noche el verde y el ocre se apagan: puede hacer falta subir los remates o el color en Godot.
- El acabado de Godot (grano, relieve) cambia el aspecto respecto a Blender: validar allí antes de dar por bueno.
- `piedra_tallada.gdshader` dibuja en coordenadas del modelo: en piezas repetidas las manchas se repiten. Si canta,
  añadir un parámetro de desplazamiento, sin cambiar la estatua.
- Importar módulos de otras piezas de arte (`estatua_diosa_v1`, `poblado_rume_v1`) acopla los scripts.

## Preguntas abiertas

- Motivo del relieve: lo decidirá Álvaro. Por defecto, el campo liso (no bloquea).

## Historial

- 2026-12-14 — creada. Lenguaje visual aprobado en el refinado, tras dos bocetos.
- 2026-12-14 — aprobada: Álvaro lanzó `/game-implement` cuando se le preguntó si la aprobaba.
- 2026-12-14 — implementada: 21 piezas, `KitDrazgo`, escena de muestra y `pruebas.bat` en verde (0 fallos). CA5 y CA6 pendientes del
  visto bueno de Álvaro. Desviaciones: colores del juego más claros y menos contrastados que los de la paleta (tabla en
  `docs/drazgos.md`), sin musgo en el suelo; los `.glb` pasan por `importar_personaje.gd`.
- 2026-12-15 — Álvaro da el visto bueno (CA5 y CA6).
