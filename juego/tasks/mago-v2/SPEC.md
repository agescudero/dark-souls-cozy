# Mago v2: nueva túnica de mago del protagonista (sombrero y capa granates, túnica negra) y el v1 como enemigo

- **Tarea:** `mago-v2`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-08

## Petición original

Se separó de la tarea `sacerdote-curandero-oscuro` (ver su SPEC). La parte de la petición que corresponde a esta tarea:

> También necesito que dupliques al mago que ya tenemos, y le suavices un poco para no hacerlo tan tenebroso. Manten lo
> que ya hay hecho, pues lo reutilizaremos como enemigo, pero para nuestro mago, nos basaremos en la siguiente imagen
> que te envío [Image #2]. Necesito que las ropas (sombrero, capa, túnica) tengan buena flexibilidad y queden
> naturales. El sombrero, como ves, es lo bastante ancho como para ocultar el rostro en sombras por completo.

Referencia: [`recursos/mago_v2_ref.png`](recursos/mago_v2_ref.png).

## Resumen

La vestimenta «túnica de mago» del protagonista se rehace siguiendo la referencia:
- sombrero granate de ala muy ancha y punta doblada, que deja la cara en negro total;
- capa granate larga con cuello alto;
- túnica negra cruzada hasta el tobillo, con abertura delantera;
- cinturón con zurrón y colgante, y botas negras.

Toda la tela se mueve con muelles en los clips del protagonista. El mago actual (v1) no se pierde: sale del `.glb` del
caballero a un `.glb` propio (`mago_enemigo`), con sus 20 clips, listo para una futura tarea de enemigo.

## Experiencia de juego buscada

No cambian ni las reglas ni el control: la túnica sigue dando 3 de maná, sin penalización de velocidad, y el bastón
lanza la bola de fuego igual que ahora. Cambia lo que se ve:
- Una silueta de mago clásica y entrañable: un sombrero enorme, rojo y blando que se cimbrea al correr, y una capa
  roja que ondea detrás. Con el cuerpo negro, desde la cámara isométrica se leen bien sombrero y capa.
- **Menos tenebroso que el v1:** sin ojos de brasa. La cara es un hueco negro bajo el ala, como en la referencia. Lo
  suavizan el rojo cálido y las formas redondeadas y blandas.
- La ropa tiene que parecer de tela de verdad: ondea con el viento del movimiento, se queda atrás al arrancar, se
  asienta al parar, y las piernas salen por la abertura al andar.

### Descripción de la referencia (por si la imagen no se puede ver)

Figura de frente sobre fondo gris claro:
- **Sombrero granate** puntiagudo, de copa alta cuya punta se **dobla y se enrosca** hacia un lado y atrás. El ala es
  muy ancha y algo caída, con una cinta oscura.
- La **cara no se ve**: bajo el ala solo hay sombra negra.
- **Capa granate** muy larga, hasta el suelo, abierta por delante y amplia, que cae en pliegues grandes. Lleva un
  **cuello alto** levantado alrededor de la nuca.
- Debajo, **túnica negra** larga hasta los tobillos, cruzada en V en el pecho, con mangas anchas.
- **Cinturón negro** de cuero con hebilla plateada y una caída larga del cinturón por delante. **Zurrón** negro en la
  cadera izquierda y un **colgante** pequeño (un abalorio metálico con borla) que cuelga del cinturón.
- **Botas negras.** Manos ocultas o de negro.
- No lleva bastón.

## Alcance

- **Incluye:**
  - Nuevo script `arte/personajes/caballero/hechicero_v2.py` con las piezas de la v2 (prefijo `mago_`, como la v1).
  - El `.glb` del protagonista (`caballero_v3_animado.glb`) pasa a llevar la v2 y deja de llevar la v1.
  - Capa propia del mago, que solo se ve con la túnica. La del caballero queda para la coraza, sin teñir.
  - Exportar la v1 como `.glb` propio: `mago_enemigo`, con los 20 clips y sus vistas, **sin meterlo en el juego**.
  - Muelles nuevos y sus colisiones en `animaciones_v3.py`. Holguras ampliadas en `comprobar_choques.py`.
  - Cambio pequeño en `AparienciaJugador` (la capa) y en `importar_personaje.gd` (la cara negra sin luz).
  - Prueba nueva en el guion `equipo`, fichas en `docs/` y actualización de `CLAUDE.md`.
- **No incluye** (que nadie lo añada por su cuenta):
  - Cambiar el bastón: Álvaro quiere que se quede igual. Solo se puede reorientar su reposo si choca con el ala.
  - Cambiar las reglas de la túnica o del bastón (maná, velocidad, bola de fuego).
  - IA, escena ni colocación del mago enemigo en el juego: va en una tarea de enemigo futura.
  - Ojos en la cara, de ningún tipo.

## Diseño

### Piezas de la v2

| Pieza | Pivote | Cómo es |
|---|---|---|
| Sombrero: ala | `cabeza` → `sombrero` | Granate. **Más ancha que la v1** y casi pareja alrededor: radio ≈ 0,40 m delante y 0,46 m detrás (v1: 0,31 y 0,42). Delante cae lo justo para que, desde la vista `cara` (elevación 6°), **no se vea nada de la cara salvo el negro**, ni siquiera su contorno. Ondulación suave de fieltro. Malla con esqueleto (`rig_ala`) y muelles, como en la v1 (8 cadenas de 2 huesos o más, si hace falta para el ala mayor). |
| Sombrero: copa | `sombrero` | Granate, ≈ 1,2 veces más alta que la v1. **La punta se dobla** hacia atrás y a su izquierda y se enrosca un poco (≈ 120° de giro acumulado en el último tercio), como en la referencia. Tubo con piel sobre una cadena de 5 huesos (`rig_copa`): firme en la base y blanda hacia la punta, que se cimbrea y cabecea. La forma doblada es la de reposo de los muelles. |
| Sombrero: cinta | `sombrero` | Granate muy oscuro / casi negra (`mago_cinta`), con una hebilla pequeña de plata. |
| Cara | `cabeza` | Esfera (o elipsoide) del tamaño de la v1 (`CARA_R` 0,20 m), **negro total**, **sin ojos**. Material `mago_vacio`: el importador lo deja sin luz (`unshaded`), sin grano ni luz de contorno, para que se lea negro desde cualquier ángulo. |
| Capa | `torso` → `mago_capa` | Granate por fuera y forro granate oscuro por dentro (copia de la malla unos 4 mm hacia dentro, con los mismos pesos, como el forro del capitán). Cuelga de los hombros, envuelve los costados y queda **abierta por delante**: los bordes llegan a los lados del pecho. Llega hasta **≈ 6 cm del suelo** en reposo. Amplia, con 6–8 ondas grandes en el bajo. Malla con esqueleto (`rig_mago_capa`) de **7 cadenas de 3 huesos**, más blanda que la del caballero. |
| Cuello alto | `torso` | De la capa, granate. Se levanta ≈ 8–10 cm alrededor de la nuca y los lados, abierto por delante, sin rozar la cabeza al girarla. Rígido. El ala se apoya por encima sin atravesarlo (colisión del ala). |
| Túnica: cuerpo | `torso` | Negra (`mago_negro`), con cuello cruzado en V (la solapa izquierda sobre la derecha) y ribete de un negro algo más claro. Rígida del pecho a la cintura. |
| Túnica: faldón | `torso` | Negro, de la cintura **hasta el tobillo**, con el bajo a 4 cm del suelo (`SUELO_FALDON`). **Abertura delantera desde la altura de la rodilla**: por debajo, los dos paneles delanteros no se unen y las piernas salen entre ellos al andar. 16 cadenas de 3 huesos (`rig_faldon`), con 10–12 pliegues suaves en el bajo. |
| Mangas | `hombro_R/L` | Negras, anchas y acampanadas, con muelles (6 cadenas de 2 huesos por manga, como la realeza). Ribete negro claro en el puño. |
| Guantes | `hombro_R/L` | Negros (como los guantes de la v1 en forma, en color `mago_guante`). |
| Cinturón | `torso` | Cuero negro, con hebilla rectangular de plata. Una **caída larga** del cinturón por delante, algo a su izquierda (≈ 25 cm), con muelles (1 cadena de 3 huesos). |
| Zurrón | `torso` | Cuero negro con solapa, en la cadera izquierda. Rígido. |
| Colgante | `torso` | Pequeño abalorio de plata con borla negra, colgado del cinturón a su derecha, con un muelle (1 cadena de 2 huesos). |
| Piernas | `pierna_R/L` | Pantalón negro y **botas negras** altas (en forma, como las de la v1). |
| Bastón | `mano_R` → `baston` | **El de la v1, sin cambios** (`baston_*`: vara, contera, anillo, garfio, cristal). Si choca con el ala nueva, se aleja ajustando `BAST_REPOSO` (y la clave `BAST` de `lanzar` si hace falta), nunca cambiando su forma. |

### Paleta (se añade a `docs/biblia_arte.md`; ajustable al ver las vistas)

| Nombre | Color | Uso |
|---|---|---|
| `mago_granate` | `#7E1C27` (rugosidad 0,85) | sombrero, capa, cuello alto |
| `mago_granate_forro` | `#4A1018` | forro de la capa |
| `mago_cinta` | `#2A1F22` | cinta del sombrero |
| `mago_negro` | `#1C1B20` (rugosidad 0,9) | túnica, faldón, mangas, pantalón |
| `mago_ribete` | `#2E2C33` | ribetes y solapa |
| `mago_cuero` | `#221E1E` | cinturón, zurrón, botas |
| `mago_guante` | `#18171B` | guantes |
| `mago_plata` | `#A9ADB3` (metal 0,6, rugosidad 0,35) | hebillas, colgante |
| `mago_vacio` | `#000000`, sin luz | cara |

No se usa el nombre `granate` a secas: hoy el juego tiñe la capa con ese color por código, y esta tarea lo quita.

### Clips

El protagonista exporta los mismos 20 clips (`docs/caballero.md`). Las piezas de la túnica van en todos, pero
**con la túnica solo se pueden ver 11**, porque la espada y el escudo exigen la coraza (`Equipo`: `espada.requiere`
y `escudo.requiere` = `CORAZA`): `reposo`, `caminar`, `correr`, `caminar_atras`, `paso_der`, `paso_izq`, `saltar`,
`rodar`, `recibir_dano`, `caer_bocabajo` y `lanzar`. Las holguras se exigen en esos 11 (ver «Arte y sonido»).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ala: radio delante / detrás | 0,40 / 0,46 m | sí | `hechicero_v2.py` (`ala_radio()`) |
| Copa: escala y giro de la punta | ×1,2 sobre la v1; ≈ 120° | sí | `hechicero_v2.py` (`COPA_RUTA`) |
| Capa: cadenas × huesos, holgura al suelo | 7 × 3, ≈ 6 cm | sí | `hechicero_v2.py`, `animaciones_v3.cadenas()` |
| Faldón: cadenas × huesos, bajo, abertura | 16 × 3, 4 cm del suelo, desde la rodilla | sí | `hechicero_v2.py`, `SUELO_FALDON` |
| Mangas | 6 × 2 por manga | sí | `hechicero_v2.py` |
| Triángulos de lo visible con la túnica (piezas `mago_*` + bastón) | < 6.000 | no (presupuesto del protagonista) | `kit.tri_count` |

### El mago v1 como `mago_enemigo`

- `hechicero_v1.py` **no se modifica** (salvo, si hace falta, sacar a funciones lo que comparta con la v2, sin cambiar
  su resultado).
- `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje mago_enemigo` construye el
  caballero, le añade la v1 y **borra** lo que no es del mago: coraza, yelmo, penacho y su esqueleto, espada y escudo.
  Quedan `mago_*`, `baston*` y la capa del caballero (`capa_tela`), **con el material granate de la v1 ya puesto**
  (ya no lo tiñe el juego). Raíz `MagoEnemigo`.
- Salida: `arte/exportados/mago_enemigo/mago_enemigo_v1_animado.glb`, con los 20 clips. Vistas en
  `arte/previews/mago_enemigo/` (`frente`, `juego`, `cara`, `espalda`).
- **No se copia a `juego/`** ni tiene escena. Va en una tarea de enemigo futura, que decidirá IA, escala y clips.

### En el juego

- `AparienciaJugador._clasificar_piezas()`: la capa del caballero (`capa*`) pasa a la categoría **coraza**. La capa del
  mago se llama `mago_capa*`, así que va a la túnica por su prefijo. Se borran la constante `GRANATE`, `_mat_capa`,
  `_color_capa` y el teñido de `aplicar()`.
- `arte/importar_personaje.gd`: los materiales `mago_vacio` (o, en general, los que acaben en `_vacio`) se importan sin
  luz (`SHADING_MODE_UNSHADED`), negros, sin el acabado de grano ni la luz de contorno.
- `AparienciaJugador.cristal` (de donde sale la bola de fuego) sigue apuntando a `baston_cristal`: el bastón no cambia.

### Casos límite

- **Cambiar de vestimenta en el menú de equipo**, en pausa: se ve al momento la capa que toca (una u otra, nunca las
  dos ni ninguna). Lo comprueba el guion `equipo`.
- **Voltereta y caída bocabajo:** el sombrero se aplasta como en la v1 (`aplastar_sombrero`), ahora con un ala mayor.
  La capa y el faldón no atraviesan el suelo ni se meten dentro del cuerpo.
- **Saltar:** la capa y el faldón suben con el viento relativo de `saltar` y no tapan la sombra de mancha (que va en el
  suelo, en otra capa visual).
- **Cámara en zoom «cerca»** (más a nivel): la cara sigue siendo un hueco negro sin contorno visible.
- **Rayos X:** la silueta del caballero tras un muro también vale para las piezas nuevas (lo hace `_preparar_mallas`
  sobre todas las mallas). El material sin luz de la cara también lleva el modo rayos X: comprobarlo con captura.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Tarea propia | `mago-v2`, separada de `sacerdote-curandero-oscuro` | Todo junto (demasiado grande y toca al protagonista) | Álvaro |
| Qué lo suaviza | Sin ojos: hueco negro, rojo cálido, formas redondas | Ojos redondos suaves; mantener las brasas | Álvaro |
| Largo de túnica y capa | Túnica al tobillo con abertura delantera desde la rodilla; capa a ≈ 6 cm del suelo | Media caña (menos fiel a la referencia); hasta el suelo y cerrada (la pierna la atravesaría al correr y atacar; acortar el paso hace patinar los pies, porque el protagonista se desplaza igual) | Álvaro |
| Mago v1 | `.glb` propio `mago_enemigo` con 20 clips, fuera del juego | Solo guardar el script (se pudre sin probarse); meterlo ya en la sala | Álvaro |
| Bastón | Se queda igual | Rediseñarlo a juego | Álvaro |
| Capa | Capa propia del mago (`mago_capa`), la del caballero solo con coraza | Seguir tiñendo la capa corta del caballero (no se parece a la referencia: corta y sin cuello) | Claude |
| v1 fuera del `.glb` del protagonista | Sí | Llevar las dos túnicas en el mismo `.glb` (más triángulos y nombres `mago_*` duplicados) | Claude |
| Cara negra | Material sin luz con nombre `_vacio` | Esfera oscura con luz (el acabado le pone grano y contorno, y deja de leerse negra) | Claude |
| Código compartido | `animaciones_v3.py` y `comprobar_choques.py` eligen el módulo del hechicero (`hechicero_v2` para el protagonista, `hechicero_v1` para `mago_enemigo`). Las funciones de tela (faldón, manga) salen del kit si ya están ahí (tarea `sacerdote-curandero-oscuro`, paso 1); si no, esta tarea las lleva al kit con la misma regla (la realeza sale idéntica, por hash) | Copiar el código | Claude |

## Impacto en lo existente

- `arte/personajes/caballero/hechicero_v2.py` (nuevo). `hechicero_v1.py`, intacto.
- `arte/personajes/caballero/animaciones_v3.py`:
  - el protagonista construye con `hechicero_v2`;
  - rama nueva `mago_enemigo`;
  - cadenas nuevas en `cadenas()` (capa del mago, faldón de 3 huesos con abertura, mangas, copa de 5 huesos,
    caída del cinturón, colgante);
  - colisiones: capa contra tronco, piernas, cabeza y suelo; faldón contra piernas, botas y suelo, sin hundirse por
    dentro; ala contra cara y cuello alto;
  - `colision_ala` y `colision_copa`, con las medidas del módulo elegido.
- `arte/personajes/caballero/comprobar_choques.py`: medidas del módulo elegido y holguras nuevas.
- `arte/exportados/caballero/caballero_v3_animado.glb` y su copia en `juego/arte/caballero/` (+ `--import`).
- `arte/exportados/mago_enemigo/` (nuevo, solo arte).
- `juego/scripts/personajes/apariencia_jugador.gd` (capa) y `juego/arte/importar_personaje.gd` (`_vacio`).
- `juego/pruebas/guiones/equipo.gd`: comprobación nueva (ver «Pruebas»).
- Docs:
  - `docs/hechicero.md` pasa a ser la ficha de la v2;
  - lo de la v1 se mueve a `docs/mago_enemigo.md`;
  - paleta en `docs/biblia_arte.md`;
  - `CLAUDE.md`: estado, comandos de Blender y lista de docs.
- **Ninguna prueba existente mira la capa ni las piezas `mago_*`** (comprobado con grep en `juego/pruebas/`).

## Arte y sonido

- Referencia: `recursos/mago_v2_ref.png`.
- Vistas de la v2 (`blender --background --python arte/personajes/caballero/hechicero_v2.py`): `v2_frente`, `v2_juego`,
  `v2_cara` y `v2_espalda` en `arte/previews/hechicero/`, más una **comparativa v1 / v2** lado a lado.
- **Hojas de fotogramas** (a tamaño grande, no solo GIF): `caminar` y `correr` de perfil (`AZIMUT=180`) y desde la
  cámara del juego; `rodar`, `saltar`, `lanzar` y `caer_bocabajo`.
- **Holguras** (`comprobar_choques.py -- <clips>`; los 11 clips de la túnica, todos los fotogramas, **todas ≥ 0**):
  - las de la v1, con las formas nuevas: bastón y mangas/guantes frente a cara y sombrero, bastón–suelo y
    sombrero–suelo (ala y copa ya deformadas);
  - **tela–piernas**: lo que le falta a una pierna o una bota para atravesar el faldón. Como en la realeza, los pies
    que asoman por debajo del bajo o por la abertura no cuentan;
  - **capa–cuerpo**: la capa deformada frente a tronco, cabeza y piernas;
  - **capa–suelo** y **faldón–suelo** (deformados);
  - **cuello alto–cabeza** y **ala–cuello alto**;
  - **caída del cinturón y colgante–piernas**.
  - En los otros 9 clips (combo, defensa, ataque en caída) se imprimen pero no se exigen: con la túnica no se pueden
    jugar. Anotarlo en la ficha.
  - No se miden: mangas contra túnica y capa contra brazos (anotarlo).
- Holguras de `mago_enemigo`: las de la v1 en sus 11 clips de túnica, que deben salir iguales a la tabla de
  `docs/hechicero.md` (prueba de que no se ha roto nada).
- **Sonido:** no aplica.

## Plan de implementación

1. **Separar la v1.** Rama `mago_enemigo` en `animaciones_v3.py` y `comprobar_choques.py` eligiendo el módulo del
   hechicero. Exportar `mago_enemigo` y comprobar que sus holguras coinciden con la tabla de la v1. El protagonista
   aún lleva la v1: el juego no cambia. Pruebas en verde.
2. **Kit de tela** (solo si la tarea `sacerdote-curandero-oscuro` no lo ha hecho ya): faldón y manga al kit; la realeza
   sale idéntica (hash).
3. **Modelo v2** (`hechicero_v2.py`): piezas, rigs y vistas estáticas, más la comparativa. Enseñar a Álvaro antes de
   animar.
4. **Animación v2:** el protagonista construye con la v2. Muelles y colisiones nuevos. Holguras de los 11 clips y hojas
   de fotogramas.
5. **Juego:** copiar el `.glb` y lanzar `--import`. Cambios en `AparienciaJugador` e `importar_personaje.gd`. Prueba en
   el guion `equipo`. Capturas en el juego con túnica: sala de inicio, zoom normal y cerca, y tras un muro (rayos X).
   `pruebas.bat` en verde.
6. **Cierre:** fichas (`docs/hechicero.md` v2, `docs/mago_enemigo.md`), paleta, `CLAUDE.md`. Estado a `implementada`.

## Criterios de aceptación

- [x] **CA1** *(Álvaro: «me gusta», con dos colisiones que se arreglaron; vistas y comparativa en `arte/previews/hechicero/`)* — La v2 se corresponde con la referencia y la tabla de piezas: sombrero granate de ala ancha con la punta
  doblada, cara negra sin ojos (no se ve su contorno ni en la vista `cara`), capa granate larga con cuello alto y
  forro, túnica negra cruzada al tobillo con abertura, cinturón, zurrón, colgante y botas negras. · *Cómo se comprueba:*
  vistas y comparativa; lo valida Álvaro.
- [ ] **CA2** — La ropa es flexible y natural: ala, copa, capa, faldón, mangas, caída del cinturón y colgante se mecen
  en `reposo`, quedan atrás en `caminar` y `correr`, y se asientan al parar. Las piernas salen por la abertura.
  · *Cómo se comprueba:* hojas de fotogramas; lo valida Álvaro.
- [x] **CA3** *(todas ≥ 0 salvo la excepción aceptada por Álvaro el 2026-12-08: la punta de la bota asoma 3–4 cm por la cintura en `correr` f1 y `rodar` f4; tabla en `docs/hechicero.md`)* — Todas las holguras de «Arte y sonido» ≥ 0 en los 11 clips de la túnica. · *Cómo se comprueba:*
  `comprobar_choques.py`; tabla en `docs/hechicero.md`.
- [x] **CA4** *(5.312 triángulos)* — Triángulos visibles con la túnica (piezas `mago_*` + bastón) < 6.000. · *Cómo se comprueba:* recuento
  impreso por `hechicero_v2.py`, anotado en la ficha.
- [x] **CA5** *(paso 1: 20 clips, solo piezas del mago y capa granate; holguras iguales a la tabla de la v1)* — `mago_enemigo_v1_animado.glb` existe con los 20 clips, lleva solo las piezas del mago y la capa
  granate, y sus holguras coinciden con las de la v1. · *Cómo se comprueba:* salida de la exportación (lista de clips
  y de mallas) y `comprobar_choques.py -- personaje mago_enemigo`.
- [x] **CA6** *(guion `equipo`, `_comprobar_ropa`, validado rompiendo `AparienciaJugador` y el importador; capturas `arte/previews/hechicero/v2_juego_*.png`)* — En el juego, con la túnica se ve la capa del mago y no la del caballero, y con la coraza al revés,
  también al cambiar de vestimenta en el menú. La cara se ve negra. · *Cómo se comprueba:* guion `equipo` + capturas.
- [x] **CA7** *(guion `equipo` en verde: bola de fuego desde el cristal)* — La bola de fuego sigue saliendo del cristal del bastón. · *Cómo se comprueba:* los guiones que ya lanzan
  bolas de fuego, en verde.
- [x] **CA8** *(`pruebas.bat`: TODO BIEN, 0 fallos)* — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo se comprueba:* `pruebas.bat`.

## Pruebas

- **Guion `equipo`** (ampliar), con túnica y con coraza, y tras cambiar de vestimenta:
  - con túnica: todas las mallas `mago_capa*` visibles y `capa_tela` oculta; con coraza, al revés;
  - con túnica no queda visible ninguna malla de la coraza (yelmo, penacho...);
  - el material de la cara (`mago_vacio`) es `SHADING_MODE_UNSHADED`.
- **Romper a propósito:**
  - dejar la capa del caballero en «todas las vestimentas» → debe fallar la comprobación de capas;
  - quitar la regla `_vacio` del importador → debe fallar la de la cara;
  - restaurar y ver el verde.
- **Holguras:** para validar las nuevas, alargar a propósito el faldón hasta el suelo o cerrar la abertura y ver que
  tela–piernas o faldón–suelo salen negativas.

## Riesgos

- **Capa larga en la voltereta y la caída:** puede meterse por dentro del cuerpo, porque la colisión de la capa solo
  conoce un cilindro de tronco. Mitigación: colisión también con cabeza y piernas, y la capa más alejada del cuerpo
  durante el giro si hace falta. Holgura capa–cuerpo.
- **Ala ancha y bastón en `lanzar`:** el brazo empuja el bastón al frente a la altura del pecho, justo bajo el ala
  delantera. Mitigación: ajustar la dirección del bastón (`BAST`) o subir un poco el ala delantera. No se toca su
  forma.
- **Ala ancha en la voltereta:** se aplasta más. El mínimo de escala del aplastado (0,6) puede no bastar; subir el
  margen o dejar que los muelles lo doblen.
- **Abertura del faldón:** con un panel abierto, los bordes pueden aletear demasiado al correr. Mitigación: borde con
  algo más de rigidez en las dos cadenas de la abertura.
- **Dependencia con `sacerdote-curandero-oscuro`:** las dos tareas tocan `animaciones_v3.py`, `comprobar_choques.py` y
  el kit. Implementarlas una detrás de otra, no a la vez.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye. Colores, radios y largos son valores iniciales ajustables al ver las vistas.)

## Historial

- 2026-12-08 — creada a partir de la petición de `sacerdote-curandero-oscuro`. Ya estaban decididos: tarea propia y
  sin ojos. En esta ronda: túnica al tobillo con abertura y capa a 6 cm del suelo, v1 exportada como `mago_enemigo`,
  bastón sin cambios.
- 2026-12-08 — aprobada por Álvaro.
- 2026-12-08 — implementada. Desviaciones: caída del cinturón de 11 cm (no 25); puño sin ribete; capa con 9 cadenas (no 7)
  y menos envolvente (bordes tras los brazos), bastón en reposo más abierto, abertura del faldón desde t = 0,4: los tres
  últimos para arreglar las colisiones capa–brazos y bastón–sombrero que vio Álvaro. Se miden también capa–brazos y
  bastón–ala (el SPEC decía no medir capa–brazos). Excepción aceptada en tela–piernas (ver CA3). CA2 queda para Álvaro.
