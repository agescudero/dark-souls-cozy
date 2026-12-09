# Juguetes: personajes que parecen muñecos de madera

- **Tarea:** `juguetes`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-09 · **Última revisión:** 2026-12-09

## Petición original

> Vamos a adoptar en la estética de los personajes un diseño que recuerde a muñecos de madera. En la práctica, apenas
> vamos a hacer cambios, ya que la mayoría de los elementos son así. El metal sigue siendo metal, las capas y ropas son
> telas (igual se le puede dar un poco más de textura de tela cosida y punto de cruz, valorar). Donde más cambio habrá
> será en la piel de los personajes a los que se les vea, que pasará a ser con una textura de madera, tipo cedro, roble,
> nogal... con sus vetas características. El efecto será suave, que no desdibuje los rasgos de la cara cuando se vean.
> Simplemente da la ilusión de que se trata de muñecos, y no modelos 3D con poca resolución.

## Resumen

La piel visible de los personajes pasa a ser **madera tallada y barnizada**. Cada personaje tiene su especie y sus
vetas suaves, y las pinceladas de sombra de la cara se leen como pintura sobre la madera. Los **huesos de los
esqueletos** pasan a ser **boj** (madera muy pálida de veta finísima). La tela gana una **trama de tejido grueso**
sutil, que solo se nota de cerca. El metal no cambia. El objetivo es que los personajes parezcan muñecos tallados y no
modelos 3D de pocos polígonos. Todo se hace en Godot, al importar. **No se toca ningún script de Blender ni se
regenera ningún `.glb`.**

## Experiencia de juego buscada

- Al acercar la cámara (zoom cerca, cinemáticas, sala del trono) se ve que la cara y las manos del rey, la reina, el
  sacerdote, el curandero y los aldeanos son de madera barnizada, con vetas largas y suaves. Los rasgos (las «L» bajo
  las cejas y la barbilla) se leen igual que ahora.
- A distancia normal de juego (1–2 cm por píxel; una cara ocupa unos 20–30 px), la veta es una **impresión**: 3–5
  bandas suaves en la cara, sin parpadeo ni moiré al moverse. En la distancia la madera se ve de un tono liso y
  natural, no ruidosa.
- Los esqueletos parecen **marionetas talladas en boj**: siguen leyéndose claros contra el escenario oscuro.
- La tela, de cerca, se ve tejida; de lejos, igual que ahora.
- Nada de esto afecta al control ni a las mecánicas.

## Alcance

- **Incluye:**
  - el sombreador de madera `juego/arte/shaders/madera.gdshader`;
  - la tabla de maderas por personaje (`juego/arte/maderas.gd`);
  - su aplicación al importar (`juego/arte/importar_personaje.gd`) en las pieles, las sombras de la cara y los huesos;
  - la textura de tejido (`generar_texturas.gd`) y su aplicación a las telas;
  - el color del greybox `MontonHuesos` del tutorial, ajustado al boj;
  - pruebas, capturas y documentación.
- **No incluye:**
  - **punto de cruz y trama fina:** miden 2–3 mm, menos de un píxel con esta cámara, y no se verían (descartado);
  - **pespuntes o costuras en dobladillos:** serían geometría nueva en cada personaje con tela; si se quieren, irán en
    otra tarea;
  - las vistas de Blender (siguen con la piel lisa de antes: ver «Decisiones»);
  - el escenario y los objetos (vasijas, cajas, tronos), el caballero, el capitán y el hechicero oscuro (no enseñan
    piel);
  - el mago enemigo v1 (no está en el juego);
  - cualquier cambio de geometría, de animación o de holguras;
  - variar la veta por instancia: los 5 aldeanos comparten veta, como muñecos del mismo molde.

## Diseño

### 1. Madera de la piel: `madera.gdshader` (sombreador `spatial`)

Es una madera **procedural en 3D**: el color se calcula a partir de la posición del píxel **en el espacio de la propia
pieza** (el `VERTEX` del `vertex()` en espacio de modelo, pasado al `fragment()` como `varying`). Cada pieza del muñeco
es un nodo propio que se anima moviendo su transformación (rígida; ver `animaciones_v3.py`, exportación por nodos), así
que la veta va **pegada a la pieza** y no resbala al animar. No hacen falta coordenadas UV, que las piezas hechas por
código no tienen.

Modelo de la veta: «la pieza se talló de un tronco».
- **Anillos:** fase = distancia de la posición a un **eje vertical** (el eje del tronco, el Y de Godot), perturbada con
  ruido 3D suave (amplitud ≈ 0,3 del espaciado). El eje no pasa por el centro de la pieza: está **desplazado hacia
  atrás**, unas 1,5 veces el radio de la pieza. Así, en la cara (lo que mira la cámara) las vetas salen largas, casi
  paralelas y algo arqueadas, «en catedral», y no como una diana de anillos concéntricos sobre la nariz. En la frente y
  la coronilla se ven anillos abiertos, como en una cara de corte. El sentido del frente lo comprueba quien implemente:
  en Blender es −Y, que el glTF lleva a +Z.
- **Perfil de cada anillo:** madera temprana clara y ancha, y una banda tardía oscura y estrecha con transición suave
  (`smoothstep`, sin cortes).
- **Fibras:** estrías finas a lo largo del eje (≈ 3 mm), muy tenues, que solo se ven de cerca.
- **Suavidad y antialias (obligatorio):** el contraste de cada capa (anillos, fibras) se atenúa con `fwidth()` de su
  fase. Cuando un ciclo ocupa menos de ≈ 3 px, esa capa se funde con su color medio. Así no hay parpadeo ni moiré en la
  distancia, y lo que queda es un tono liso.
- **Barniz satinado:** rugosidad ≈ 0,45, `CLEARCOAT` ≈ 0,3 con `CLEARCOAT_ROUGHNESS` ≈ 0,35, sin metal y con un poco de
  luz de contorno, como el resto de personajes (rim 0,2, tinte 0,5).
- **Coste:** como mucho ~3 octavas de ruido de valor 3D, o 2 lecturas de una textura de ruido ya existente, por píxel.
  La cara de un personaje ocupa poca pantalla.

Uniformes (valores por material desde la tabla de maderas):

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| `color_claro` (madera temprana) | por especie (tabla de abajo) | sí | `Maderas` |
| `color_veta` (madera tardía) | por especie | sí | `Maderas` |
| `oscurecer` (multiplica ambos; las sombras de la cara) | 1,0 en la piel; ver tabla | sí | `Maderas` |
| `espaciado` (entre anillos) | 0,04 m (boj: 0,015 m) | sí | `Maderas` |
| `contraste` (cuánto se acerca la banda al color de veta) | 0,45 (boj: 0,2) | sí | `Maderas` |
| `ondulacion` (ruido en la fase, en fracción del espaciado) | 0,3 | sí | `madera.gdshader` |
| `desplazamiento_eje` (hacia atrás, en radios de la pieza) | 1,5 | sí | `madera.gdshader` |
| `fibra` (intensidad de las estrías) | 0,08 | sí | `madera.gdshader` |
| `rugosidad` / `barniz` / `barniz_rugosidad` | 0,45 / 0,3 / 0,35 | sí | `madera.gdshader` |

### 2. Especies por personaje (`juego/arte/maderas.gd`)

Es una clase de datos (`class_name Maderas`, solo constantes y una función pura de consulta). La clave es el **archivo
`.glb` + el nombre del material**: `rostro_sombra` se llama igual en varios personajes y en el mago enemigo, y la piel
del aldeano se llama solo `piel`. Si un material no está en la tabla, no se toca.

Colores de partida (sRGB, ajustables al ver las capturas). Se eligió una especie cercana al tono de piel actual de cada
personaje, para que no cambie su carácter:

| Personaje (`.glb`) | Material(es) de piel | Especie | `color_claro` | `color_veta` |
|---|---|---|---|---|
| reina (`reina_v1_animado`) | `piel_reina` | arce | `#E6C9A1` | `#B98E62` |
| rey (`rey_v1_animado`) | `piel_rey` | roble | `#C9A273` | `#8A6239` |
| reina oscura (`reina_oscura_v1_animado`) | `piel_reina` | madera blanqueada (corrompida) | `#CFCBC6` | `#8F8A86` |
| rey oscuro (`rey_oscuro_v1_animado`) | `piel_rey` | madera gris envejecida (corrompida; más contraste, 0,6) | `#8C8780` | `#4F4A45` |
| sacerdote (`sacerdote_v1_animado`) | `piel_sacerdote` | cedro (rojizo) | `#C98E68` | `#8E5538` |
| curandero (`curandero_v1_animado`) | `piel_curandero` | haya | `#D9AE8A` | `#A97A58` |
| aldeanos (`aldeano_sombrero…`, `aldeano_bufanda…`) | `piel` | nogal | `#8A5E3E` | `#4E3220` |
| esqueletos (`esqueleto`, `arquero`, `esqueleto_sin_escudo`, `esqueleto_mago`) | `hueso` | boj | `#E2CD98` | `#BFA56E` |
| esqueletos (los mismos) | `hueso_oscuro` | boj sombreado | `#A88E5E` | `#7A6440` |

**Sombras de la cara** (`rostro_sombra`): la **misma especie** del personaje con `oscurecer`. Se leen como tinte
pintado sobre la madera, con la veta debajo:
- sanos (rey, reina, sacerdote, curandero): **0,7** (la regla de la biblia);
- corrompidos: **0,45**. En el rey oscuro, la sombra tiene que seguir siendo honda, porque dentro le brillan los ojos;
- aldeanos: **0,3** (su banda de sombra bajo el sombrero y los ojos de la bufanda son casi negros hoy).

Los ojos que brillan (`ojo_rey`, `ojo_brasa`…) y las cuencas de los esqueletos (`cuenca`) **no cambian**. Comprueba los
nombres exactos de los archivos en `juego/arte/<personaje>/`.

### 3. Aplicación al importar (`importar_personaje.gd`)

- `_post_import` conoce el archivo de origen (`get_source_file()`). Para cada material de la tabla, sustituye el
  `StandardMaterial3D` de la superficie por un `ShaderMaterial` con `madera.gdshader` y los uniformes de su especie, con
  un **material compartido por especie y archivo** dentro del `.glb`. Mantén el `resource_name` original: el código del
  juego busca materiales por nombre.
- Los demás materiales siguen como hasta ahora (`acabar()`).
- **Importante:** cambiar el script de importación **no reimporta** los `.glb` por sí solo. Hay que forzarlo, por
  ejemplo borrando sus entradas de `juego/.godot/imported/` o tocando sus `.import`, y lanzar `--import`. Anótalo en
  `PROGRESO.md` y en el comentario del script.
- Comprobado al refinar: ningún script del juego toca por código los materiales de piel o de hueso. `aldeano.gd` tiñe
  `ropa`; `enemigo.gd`, las pupilas; `apariencia_jugador.gd` duplica los `BaseMaterial3D` del caballero, que no tiene
  piel; `aliado.gd` es el caballero. Si aparece una conversión `as StandardMaterial3D` sobre un material que ahora es de
  madera, adáptala.

### 4. Tejido de la tela

- Nueva textura en `generar_texturas.gd`: **`tejido.png`** (512 px, tafetán: hilos que se cruzan por encima y por
  debajo, sin costuras al repetirse) y **`tejido_n.png`** (su mapa de normales). Se importan sin pérdida y con filtrado
  anisótropo, igual que las demás.
- Se aplica a las telas como **capa de detalle**, en lugar del poro: `detail_albedo = tejido` en modo multiplicar,
  suave, y `detail_normal = tejido_n`. Paso de hilo ≈ **6 mm** (ajustable) y relieve suave. Sigue siendo un
  `StandardMaterial3D`, así que el teñido de `ropa` de los aldeanos (`aldeano.gd`, `duplicate()`) lo conserva.
- De lejos, los mipmaps la funden en un tono uniforme. De cerca se ve la trama. No debe parpadear.
- **Lista inicial de telas** (constante `TELAS` en `Maderas`, o junto a la importación). Quien implemente la verifica
  con el doc de cada personaje y anota lo que cambie:
  `tela`, `tela_verde`, `azul_gastado`, `tunica_morada`, `tunica_morada_osc`, `ropa`, `ropa_oscura`, `lino`,
  `panuelo`, `capa_rey`, `manto`, `manto_osc`, `vestido`, `vestido_osc`, `camisa_pizarra`, `tabardo`, `rojo` (capa del
  caballero), `capitan_ocre`, `capitan_granate`, `mago_granate`, `mago_granate_forro`, `mago_negro`, `mago_ribete`,
  `sacerdote_rojo`, `sacerdote_rojo_osc`, `sacerdote_granate`, `sacerdote_vino`, `curandero_pardo`, `curandero_gris`,
  `curandero_tunica`, `curandero_tunica_osc`, `oscuro_noche`, `oscuro_banda`, `granate`, `granate_oscuro` (solo si son
  tela en su personaje).
  **Quedan fuera:** `sacerdote_terciopelo` (el terciopelo no tiene trama), `encaje`, `arminio`, pieles, plumas,
  penachos, cuero y cuerdas.
- Si `rojo` también colorea el penacho del caballero, el tejido en el penacho es aceptable. Si se ve mal, se separa el
  material en otra tarea, porque requiere tocar Blender.

### 5. Greybox del tutorial

- En el tutorial, el montón de huesos del que se alza el esqueleto, `"hueso"` en `nivel_tutorial.gd`
  (`Color("cfc6ad")`), pasa al tono del boj (`#D9C28F` aprox.), para que no desentone con el esqueleto que sale de él.

### Casos límite

- **Zoom lejos y cámara en movimiento:** sin parpadeo de la veta ni de la trama (antialias por `fwidth` y mipmaps).
- **Cinemáticas con desaturado** (`desaturar.gdshader`, fase 4 del tutorial): la madera tiene que seguir viéndose bien
  en gris; se mira en la captura de `tutorial_ruinas`.
- **Muerte y cuerpo tendido** (aldeano y esqueleto bocabajo): la veta sigue pegada a la pieza.
- **Esqueleto que se desmorona o reaparece:** el material es el mismo; nada que hacer.
- **Escala del capitán (1,08) y otras:** la veta está en espacio de modelo y escala con la pieza; es aceptable.
- **Sombra proyectada y pase de profundidad:** el sombreador opaco por defecto los resuelve; no usa `discard`.
- **Pinceladas de sombra con origen propio:** si no comparten origen con la esfera de la cara, su veta no continuará la
  de la cara. Es aceptable, porque son finas y van teñidas. Si comparten origen, mejor.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Color de la madera | Especie real por personaje, cercana a su piel actual (tabla) | Conservar el tono de piel y solo añadir vetas (menos «madera»); una sola madera para todos (los personajes pierden identidad) | Álvaro |
| Corrompidos | Madera gris envejecida (rey) y blanqueada (reina) | La misma especie que el sano: se pierde la corrupción contada con el material | Álvaro (con la especie por personaje) |
| Acabado | Barniz satinado | Mate a la cera (menos juguete); lacado brillante (choca con el tono sombrío) | Álvaro |
| Tela | Tejido grueso sutil como capa de detalle | Punto de cruz o trama fina (< 1 px, invisible); pespuntes (geometría nueva en cada personaje, otra tarea); nada | Álvaro |
| Esqueletos | Huesos de boj, como marionetas talladas | Seguir siendo hueso: menos coherente con el mundo de juguete | Álvaro |
| Técnica de la veta | Sombreador procedural 3D en espacio de la pieza, con el eje del tronco desplazado hacia atrás | Triplanar con textura 2D en `StandardMaterial3D`: con la misma textura en los tres ejes la veta cambia de sentido entre caras y se ve falsa. Texturas horneadas con UV: las piezas no tienen UV | Claude |
| Dónde se define la madera | Solo en Godot (tabla `Maderas` + script de importación) | Cambiar los colores en los scripts de Blender: obligaría a regenerar 13 `.glb`, cambiaría las huellas y aportaría poco | Claude |
| Vistas de Blender | Siguen lisas, con el color de piel antiguo; lo que cuenta es la captura de Godot | Imitar la madera también en Blender (nodo Wave): dos versiones que acabarían distintas | Claude |
| Clave de la tabla | Archivo `.glb` + nombre del material | Solo el nombre: `rostro_sombra` y `piel` se repiten entre personajes, y el mago enemigo tiene una cara negra | Claude |
| Veta por instancia | Todas iguales (muñecos del mismo molde) | Desfase por instancia: a 20–30 px por cara no se apreciaría | Claude |

## Impacto en lo existente

- **Nuevo:** `juego/arte/shaders/madera.gdshader`, `juego/arte/maderas.gd`,
  `juego/arte/texturas/tejido.png`, `tejido_n.png` (generadas) y la prueba unitaria `prueba_acabado_personajes.gd`.
- **Cambia:**
  - `juego/arte/importar_personaje.gd` (madera y tejido);
  - `juego/utilidades/generar_texturas.gd` (tejido);
  - `juego/scripts/escenario/nivel_tutorial.gd` (color de `"hueso"`);
  - los `.import` o la reimportación de los `.glb` de personajes (todos llevan telas).
- **Docs:**
  - `docs/biblia_arte.md`: en «Estilo», que los personajes son muñecos de madera; en «Acabado», la madera, el barniz y
    el tejido; en «Rostros», que la sombra es la madera oscurecida y la cara una pieza de madera; una nueva tabla de
    «Maderas»;
  - `docs/esqueleto.md` (huesos de boj), `docs/realeza.md`, `docs/sacerdote.md`, `docs/curandero.md` y
    `docs/aldeano.md` (una línea: su madera);
  - `CLAUDE.md` («Estado actual»).
- **Contradicciones:**
  - La biblia dice «sin texturas pintadas a mano: colores de una paleta fija con acabado por código». Se cumple: la
    madera es procedural.
  - La regla de la sombra (×0,7) se mantiene, aplicada sobre la madera.
  - El tono de los corrompidos lo marcan ahora maderas grises, no pieles grises: hay que anotarlo en `docs/realeza.md`.
- **Pruebas que pueden cambiar:** ninguna mecánica cambia. Los guiones con `--capturas` producirán imágenes distintas,
  como se espera.

## Arte y sonido

- No hay modelos ni animaciones nuevos y la geometría no cambia, así que **no hace falta `comprobar_choques.py`**.
- Sin sonido.
- Capturas (en Godot, ventana 1280×720) en `arte/previews/juguetes/`:
  - sala del trono con los tres zooms (rey, reina, capitán, sacerdote, curandero, hechicero oscuro);
  - un plano muy cercano de una cara sana y otro de una corrompida, para juzgar la veta y los rasgos;
  - aldea (aldeanos de cerca);
  - arena y claro del tutorial (esqueletos de boj);
  - un momento desaturado de `tutorial_ruinas`.

  Antes de cambiar nada, saca las mismas capturas y guárdalas como `antes/`, para comparar.
- Un GIF corto con la cámara moviéndose con el zoom lejos, para comprobar que no parpadea.

## Plan de implementación

1. **Capturas «antes»** (sala del trono, aldea, arena, claro del tutorial y ruinas desaturadas) en
   `arte/previews/juguetes/antes/`. Para sacarlas, usa los guiones del piloto con `--capturas` o, si hace falta, un
   guion de captura solo para esto en `juego/pruebas/`.
2. **Sombreador `madera.gdshader`** y **`Maderas`** (tabla y consulta), con la prueba unitaria de la consulta. El juego
   no cambia todavía.
3. **Importación de la madera** en `importar_personaje.gd` solo para la reina sana. Se fuerza su reimportación y se
   sacan capturas muy cercanas. Se ajusta el eje, el espaciado y el contraste hasta que la cara se lea bien y la veta
   salga «en catedral» y suave.
4. **Resto de pieles y sombras:** rey, corrompidos, sacerdote, curandero y aldeanos. Reimportación, capturas y la prueba
   `prueba_acabado_personajes.gd`.
5. **Esqueletos de boj** (los cuatro `.glb`) y el color del montón de huesos del tutorial. Capturas de la arena y del
   claro.
6. **Tejido:** la textura en `generar_texturas.gd`, su aplicación a `TELAS` y la reimportación de todos los personajes.
   Capturas y comprobación de que `aldea` sigue tiñendo la ropa.
7. **Comprobación de distancia:** zoom lejos y GIF en movimiento, ajustando el antialias si hay parpadeo.
8. **Docs y `pruebas.bat`** en verde. Se enseña a Álvaro la comparación antes/después.

## Criterios de aceptación

- [x] **CA1** — Cada `.glb` de la tabla, cargado en Godot, tiene sus materiales de piel y de `rostro_sombra` como
  `ShaderMaterial` con `madera.gdshader`, los uniformes de su especie y el `resource_name` original. · *Cómo se
  comprueba:* prueba unitaria `prueba_acabado_personajes.gd` (se rompe a propósito quitando una entrada de la tabla).
- [x] **CA2** — En los cuatro esqueletos, `hueso` y `hueso_oscuro` son de boj; `cuenca` y los ojos que brillan siguen
  igual. · *Cómo se comprueba:* misma prueba (se rompe cambiando la especie del esqueleto).
- [x] **CA3** — Ningún otro material lleva madera: el caballero, el capitán y el hechicero oscuro no tienen ninguna
  superficie con `madera.gdshader`, y el metal sigue siendo `StandardMaterial3D` con su acabado. · *Cómo se comprueba:*
  misma prueba (se rompe aplicando la madera a todo `rostro_sombra` sin mirar el archivo).
- [x] **CA4** — Las telas de la lista llevan `tejido.png` como capa de detalle; el terciopelo, el cuero y el metal no.
  El teñido por vecino de los aldeanos conserva el tejido. · *Cómo se comprueba:* prueba unitaria y guion `aldea` en
  verde.
- [x] **CA5** — `tejido.png` se repite sin costuras: los bordes opuestos coinciden dentro de una tolerancia. · *Cómo se
  comprueba:* prueba unitaria (se rompe desplazando medio hilo el patrón).
- [x] **CA6** — De cerca, la piel se ve como madera barnizada con vetas suaves de su especie, y los rasgos de la cara se
  leen igual de bien que antes. · *Cómo se comprueba:* capturas antes/después de cerca. Lo valida Álvaro.
- [x] **CA7** — Con los zooms normal y lejos no hay parpadeo ni moiré en la veta ni en la trama, y los esqueletos de boj
  se leen contra el escenario. · *Cómo se comprueba:* GIF en movimiento y capturas. Lo valida Álvaro.
- [x] **CA8** — En la cinemática desaturada del tutorial la madera se ve bien. · *Cómo se comprueba:* captura de
  `tutorial_ruinas`. Lo valida Álvaro.
- [x] **CA9** — `pruebas.bat` en verde, sin `ERROR` de Godot ni fugas. · *Cómo se comprueba:* `pruebas.bat`.
- [x] **CA10** — La biblia de arte, los docs de los personajes y `CLAUDE.md` describen la madera, el barniz y el tejido.
  · *Cómo se comprueba:* revisión.

## Pruebas

- **Nueva unitaria `juego/pruebas/unitarias/prueba_acabado_personajes.gd`:** carga los `.glb` importados
  (`res://arte/<personaje>/...glb`) y recorre las superficies (CA1–CA4), y comprueba que `Maderas` devuelve lo esperado
  para claves conocidas y desconocidas.
  - Roturas a propósito: quitar una entrada de la tabla; aplicar la madera solo por nombre de material; no aplicar el
    tejido a `ropa`.
- **Costuras de `tejido.png` (CA5):** en la misma prueba o en la de texturas si existe. Rotura: desplazar el patrón.
- **Guion `aldea`:** sin cambios; tiene que seguir en verde con la ropa teñida.
- **Capturas:** reutiliza los guiones existentes con `--capturas`. Si no cubren la sala del trono de cerca, añade un
  guion de captura en `juego/pruebas/guiones/` que no entre en la batería, o que entre sin aserciones visuales.

## Riesgos

- **La veta se pierde a distancia de juego.** Es lo esperado: el efecto luce de cerca. Si Álvaro la quiere más visible
  a distancia normal, se ensanchan las bandas (`espaciado` mayor) o se sube el contraste, a costa de la suavidad.
- **Parpadeo o moiré** con el zoom lejos si el antialias por `fwidth` no basta: subir el umbral de píxeles o quitar las
  fibras.
- **La madera oscura del aldeano (nogal) pierde los rasgos** de la franja de cara o del cráneo bajo el sombrero: subir
  la sombra a 0,25 o aclarar el nogal.
- **El barniz brilla demasiado** con el sol bajo: bajar el `CLEARCOAT`.
- **La reimportación no ocurre** (el editor de Álvaro en `main` reimportará al fusionar). Al probar en el worktree hay
  que forzarla; en `main`, el `.import` modificado la provoca.
- **El frente del modelo está en otro eje** del que se supone: el eje desplazado hacia atrás quedaría de lado. Se ve en
  la primera captura (paso 3) y se corrige allí.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye. Los colores de la tabla son de partida y se ajustan con Álvaro a la vista de
  las capturas.)

## Historial

- 2026-12-09 — creada (refinada con Álvaro: especie por personaje, barniz satinado, tejido grueso sutil, esqueletos de
  boj).
- 2026-12-09 — aprobada por Álvaro.
- 2026-12-09 — implementada. Evidencias:
  - CA1–CA5: `prueba_acabado_personajes.gd` y el guion `juguetes` (material activo en juego), validados con cinco
    roturas a propósito;
  - CA9: `pruebas.bat` en verde (0 fallos);
  - CA6–CA8: capturas en `arte/previews/juguetes/` (`antes_despues.png`, `despues/`, `despues/hoja_marcha.png`,
    `despues/ruinas/`), que valida Álvaro.

  Desviaciones respecto al SPEC (detalle en `PROGRESO.md`):
  - el eje del tronco va **a un lado** y algo detrás, no justo detrás: con el eje detrás solo se veía una diana sobre la
    nariz;
  - boj con espaciado 0,022 m y contraste 0,32: con 0,015 y 0,2 no se veía la veta;
  - el GIF se sustituye por una hoja de fotogramas seguidos, porque no hay Python;
  - en `main` hay que reimportar los `.glb` a mano una vez: cambiar el script de importación no los reimporta, y tocar
    los `.import` dejaría cambios sueltos en `main`.
- 2026-12-09 — Álvaro valida CA6–CA8 jugando (madera de cerca, sin parpadeo de lejos, cinemática desaturada). Tarea cerrada.
