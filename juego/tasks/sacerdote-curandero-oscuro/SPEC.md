# Tres personajes nuevos para la sala del trono: alto sacerdote, curandero y hechicero oscuro

- **Tarea:** `sacerdote-curandero-oscuro`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-08

## Petición original

> Vamos a crear 3 personajes nuevos.
> El primero es un alto sacerdote, como un potífice de sotana rojo oscuro. Será uno de los pocos personajes a los que
> se les vea parte del rostro, aunque la mayoría estará oculta por la corona papal (no tengo claro de como se llama la
> prenda)
> El segundo será un curandero. Será un hombre de frondosa barba blanca, calvo, con pelo blanco solo en la coronilla.
> Será un hombre orondo, con una capa que le cubre bien el cuello de colores pardos y grises oscuros.
> El ultimo será un hechicero oscuro y siniestro, con el rostro envuelto en sombras. Toma como referencia la imagen que
> te adjunto [Image #1]
>
> También necesito que dupliques al mago que ya tenemos, y le suavices un poco para no hacerlo tan tenebroso. Manten lo
> que ya hay hecho, pues lo reutilizaremos como enemigo, pero para nuestro mago, nos basaremos en la siguiente imagen
> que te envío [Image #2]. Necesito que las ropas (sombrero, capa, túnica) tengan buena flexibilidad y queden
> naturales. El sombrero, como ves, es lo bastante ancho como para ocultar el rostro en sombras por completo.

(El nombre llegó como `SACERDOTE_CURANDERO_OSCURO` y se normalizó a `sacerdote-curandero-oscuro`. **El mago v2 se
separa en otra tarea, `mago-v2`**: decisión de Álvaro. Ver «Fuera de alcance: el mago v2» al final.)

## Resumen

Se modelan por código tres personajes nuevos sobre el muñeco articulado de siempre (mismos pivotes que el caballero):
un **alto sacerdote** con sotana rojo oscuro y tiara, un **curandero** orondo, calvo y de barba blanca, y un
**hechicero oscuro** encapuchado que flota, con el rostro en negro y un bastón con llama violeta. Cada uno lleva su tela
con muelles (faldones, mangas, capa, barba, cintas) horneados en tres clips (`reposo`, `caminar`, `correr`). En el
juego pasean por la sala del trono, el probador de personajes, como la realeza y el capitán.

## Experiencia de juego buscada

No cambia nada de cómo se juega. Al entrar en la sala del trono, el jugador ve una corte más poblada, con tres siluetas
que se distinguen bien desde la cámara isométrica:
- el **sacerdote**: alto, vertical y rojo, con la tiara clara como punto de luz;
- el **curandero**: ancho, redondo y pardo, con la barba blanca muy visible;
- el **hechicero oscuro**: azul casi negro, con una llama violeta que ilumina el suelo a su alrededor y una forma de
  campana que se desliza sin pasos. Tiene que dar algo de mal rollo incluso parado.

Tono «dark souls cozy»: el sacerdote y el curandero son entrañables (formas blandas y redondeadas, colores cálidos y
apagados). El hechicero oscuro es la nota inquietante.

## Alcance

- **Incluye:**
  - Tres modelos por código (`arte/personajes/sacerdote/`, `curandero/`, `hechicero_oscuro/`), con sus vistas.
  - Tela con muelles en los tres, horneada en `reposo`, `caminar` y `correr`.
  - Exportar los tres `.glb` animados e importarlos en Godot con `arte/importar_personaje.gd`.
  - Escenas `sacerdote.tscn`, `curandero.tscn` y `hechicero_oscuro.tscn` (`Deambulante`), en un nodo nuevo `Corte` de
    `demo.tscn`, dentro de la sala del trono.
  - Luz violeta que parpadea en la llama del hechicero oscuro.
  - Llevar al kit las piezas de tela que ya usa la realeza y ahora reutilizan los tres nuevos.
  - Comprobación de holguras, ampliación del guion `trono`, fichas en `docs/` y actualización de `CLAUDE.md`.
- **No incluye** (que nadie lo añada por su cuenta):
  - **El mago v2 del protagonista**: va en la tarea `mago-v2` (ver al final).
  - IA, diálogo, comercio, curación ni combate de ninguno de los tres. El hechicero oscuro **no ataca** todavía.
  - Clips propios (bendecir, conjurar, curar...): otra tarea.
  - Báculo del sacerdote o cayado del curandero: Álvaro eligió las manos libres para el curandero, y el sacerdote no
    lleva nada en las manos.
  - Iconografía religiosa real (cruces): la iglesia es propia del mundo.

## Diseño

### Base común

- **Muñeco articulado** con los pivotes del caballero (`torso`, `cabeza`, `pierna_R/L`, `hombro_R/L`, `mano_R/L`). Raíces:
  `Sacerdote`, `Curandero`, `HechiceroOscuro`. Usan las animaciones de `animaciones_v3.py` y solo se exportan
  `reposo`, `caminar` y `correr`, como la realeza (`REALEZA.CLIPS`).
- **Pasos cortos** (las piernas giran al 45 % de lo que gira el caballero, como `ZANCADA_REALEZA`) en el sacerdote y el
  curandero: con la ropa larga, la zancada completa hace que los zapatos atraviesen la falda (lección de la realeza).
- **Rostro** (sacerdote y curandero): el **rostro estándar**, `kit.rostro`, sin ojos ni boca, con pinceladas de sombra
  a ×0,7 de la piel (`docs/biblia_arte.md`, «Rostros»). Cabeza en elipsoide `(0,86, 0,92, 1,07)`, radio 0,18–0,19 m.
- **Pelo y barba en tiras** finas, paralelas y pegadas, cada una con su muelle (biblia de arte, «Pelo en tiras»).
- **Presupuesto:** objetivo 7.000 triángulos por personaje, como la realeza. Tope 7.500 (el hechicero oscuro, por las
  runas, es el que más riesgo tiene).

### 1. Alto sacerdote

| Pieza | Cómo es |
|---|---|
| Sotana | Rojo oscuro, hasta el suelo, con un bajo 4 cm por encima (`SUELO_FALDON`). Cuerpo rígido en el torso y faldón con muelles (16 cadenas de 3 huesos, 12 pliegues en el bajo) del que asoman las puntas de los zapatos al andar. Fila de botones dorados por delante, del cuello a la cintura. |
| Esclavina | Capa corta sobre los hombros, hasta medio brazo, del mismo rojo, con ribete de oro. Rígida en el torso. |
| Estola | Banda dorada que cuelga del cuello por delante, a los dos lados de los botones, hasta las rodillas. Con el rombo del reino bordado abajo en cada extremo. La parte de abajo va en el faldón con sus mismos pesos, para que se mueva con él. |
| Fajín | Faja ancha granate más oscuro que la sotana, con dos caídas a la izquierda. |
| Mangas | Acampanadas, con muelles (6 cadenas de 2 huesos cada una) y puño dorado. |
| Manos | Guantes blancos y un anillo de oro con gema roja en la mano derecha. |
| Tiara | Alta (≈ 0,30 m sobre la frente), en forma de colmena, color marfil. Tres coronas de oro superpuestas, cada vez más estrechas, y arriba un remate en forma de orbe con el **rombo del reino** (el emblema del rey, `docs/realeza.md`). **Calada hasta las cejas**: tapa la frente y las sienes, y del rostro solo se ven la nariz y la barbilla. Por detrás le cuelgan dos **ínfulas** (cintas con flecos dorados en la punta) hasta media espalda, con muelles (2 cadenas de 3 huesos). |
| Rostro | Estándar. Piel pálida, algo envejecida. Las L invertidas nacen bajo el borde de la tiara: se ven sus tramos de bajada junto a la nariz y la pincelada de la barbilla. Sin pelo visible. |
| Emblema | El rombo del reino en oro, en el pecho (colgante sobre los botones) y en el remate de la tiara. |
| Escala | 1,10 en el juego. |

### 2. Curandero

| Pieza | Cómo es |
|---|---|
| Cuerpo | **Orondo**: el tronco es un elipsoide bastante más ancho y hondo que el del caballero (≈ ×1,35 de ancho y ×1,4 de fondo, ajustable), con barriga que sobresale por delante. Brazos algo separados para que las manos no se metan en la barriga al balancearse. Piernas cortas. |
| Túnica | Gris pardo, hasta media caña, con faldón con muelles (16 cadenas de 3 huesos, 12 pliegues). Asoman unas botas de cuero gastadas. |
| Cinturón | Cuero bajo la barriga, con hebilla de hierro. De él cuelgan: **zurrón** de cuero (cadera derecha), **tres frascos** de vidrio (cadera izquierda) y **dos o tres ramilletes de hierbas secas**. |
| Frascos | Vidrio verdoso translúcido con un líquido que brilla suave: uno verde, uno ámbar y uno rojizo (emisión baja, no deben parecer lámparas). Rígidos. |
| Ramilletes | Manojos de tallos atados con cordel, verde oliva y ocre desvaído. Cuelgan del cinturón y del borde de la capa. Rígidos en esta versión; con muelles si se ven de plástico (v1.1). |
| Capa | Parda, hasta debajo de las rodillas, con muelles (5 cadenas de 3 huesos, como la del rey). Ondas suaves en el bajo. |
| Cuello | Un **cuello alto envolvente** de paño gris oscuro, como una bufanda gruesa unida a la capa, que tapa todo el cuello y parte de la barba por los lados. Rígido. |
| Cabeza | Rostro estándar con piel cálida y sonrosada. **Calvo arriba**, con el cráneo liso a la vista. |
| Pelo | **Herradura**: una corona de tiras blancas por los lados y la nuca, de oreja a oreja (≈ 16 tiras cortas, rizadas hacia fuera en la punta), con muelles. |
| Cejas | Dos mechones blancos pobladísimos que caen sobre la zona de los ojos (sustituyen al tramo alto de las L invertidas). Rígidos. |
| Barba | **Frondosa** y blanca: ≈ 20–24 tiras desde las mejillas y la barbilla, que caen sobre el pecho hasta la parte alta de la barriga, abombadas hacia delante. Bigote en dos mechones que caen sobre la barba. Cada tira con su muelle (como `rig_pelo`); chocan con la barriga. |
| Manos | Libres. Desnudas, piel cálida. |
| Escala | 1,00 en el juego; cilindro de colisión más ancho (radio 0,30 m). |

### 3. Hechicero oscuro (referencia: `recursos/hechicero_oscuro_ref.png`)

Descripción de la referencia, por si la imagen no se puede ver: figura alta y encapuchada en un templo gótico en
penumbra. Túnica azul noche casi negra hasta el suelo, muy amplia, con estrellitas sueltas. Capucha honda y puntiaguda
con un ribete dorado en el borde y un adorno en la frente; dentro, **negro absoluto, sin rasgos**. Esclavina ancha
que acaba en picos, con ribete dorado ancho lleno de runas y dos emblemas bordados en el pecho. Broche en el cuello con
una gema que brilla en blanco azulado y un disco dorado con una estrella debajo. Por delante baja una **banda central**
del cuello al bajo con una columna de runas doradas. Mangas anchas con puños bordados en oro y guantes azul oscuro. En
la mano derecha (la izquierda de la imagen), un **bastón retorcido** de madera o metal oscuro, más alto que él, con un
remate de garras doradas en forma de flor que sujeta una **llama violeta**.

| Pieza | Cómo es |
|---|---|
| Movimiento | **Flota** (decisión de Álvaro): sin piernas ni pies visibles. El cuerpo va ≈ 6 cm más alto que en reposo y sube y baja 2 cm en un vaivén lento (un ciclo por clip: 2 s en `reposo`, 1 s en `caminar`, 0,67 s en `correr`). En `caminar` y `correr` se inclina un poco hacia delante y los brazos se balancean al 40 % (nada de zancadas). Las piernas del muñeco existen pero no llevan mallas. |
| Túnica | Azul noche `#141B33`, hasta 3 cm del suelo, en campana amplia. Faldón con muelles (16 cadenas de 3 huesos, 14 pliegues) que queda atrás al deslizarse, con el viento relativo de cada clip. Unas 20 estrellitas doradas diminutas sueltas por la tela, que se mueven con el faldón. |
| Banda central | Del broche al bajo, azul algo más claro con filo dorado. Encima, una **columna de 10–12 runas** doradas. Las runas son de un **alfabeto propio** generado por código: combinaciones de 2–4 trazos rectos o en ángulo (prismas finos), deterministas (semilla fija). La parte del faldón lleva sus mismos pesos. |
| Esclavina | Ancha, sobre los hombros, acabada en picos por delante y por los lados. Ribete dorado ancho con una fila de runas pequeñas y dos emblemas en el pecho (un rombo con un ojo cerrado, propio). Rígida. |
| Capucha | Honda y alta, acabada en una punta caída hacia atrás. Ribete dorado en el borde de la abertura y un pequeño adorno dorado en la frente. Rígida en el cuerpo y la punta con un muelle (1 cadena de 2 huesos). |
| Rostro | **Negro absoluto**: el interior de la capucha es una superficie negra mate sin luz (como el pozo de la aldea), sin ojos ni rasgos. Tiene que leerse negro desde cualquier ángulo de la cámara isométrica. |
| Broche | Disco dorado con una gema que brilla en blanco azulado (emisión) y, debajo, un medallón dorado con una estrella de cuatro puntas. |
| Mangas | Anchas, con muelles (6 cadenas de 2 huesos) y puño ancho bordado en oro (ribete y runas). |
| Manos | Guantes azul oscuro. |
| Bastón | En la mano derecha, más alto que él (≈ 1,2 × su altura). Vara retorcida: 2–3 hebras en hélice de madera negra con reflejos. Remate: 4–5 garras doradas abiertas como una flor alrededor de la llama. Usa el pivote propio `baston` del protagonista (en cada clave se reorienta erguido; `BAST_REPOSO`): no sigue los giros de muñeca y así no atraviesa la capucha ni el suelo. |
| Llama | Violeta `#9B4DFF` con el centro casi blanco, emisiva. 4–5 lenguas, cada una con un muelle de 2 huesos con la «gravedad» invertida (tira hacia arriba): se quedan atrás y ondean al moverse. En Godot, una `OmniLight3D` violeta (alcance ≈ 2,5 m) colocada en la llama, cuya intensidad parpadea con ruido. |
| Escala | 1,12 en el juego. |

### Paleta (se añade a `docs/biblia_arte.md`; ajustable al ver las vistas)

Los nombres llevan prefijo propio porque el juego tiñe algunos materiales por su nombre (`granate`, el de la túnica del
hechicero).

| Nombre | Color | Uso |
|---|---|---|
| `sacerdote_rojo` | `#5E1418` (rugosidad 0,8) | sotana, esclavina, mangas |
| `sacerdote_granate` | `#3E0E12` | fajín |
| `sacerdote_marfil` | `#E6DCC4` | tiara, ínfulas |
| `sacerdote_guante` | `#E8E4DA` | guantes |
| oro (el del caballero) | `#C8962E` | coronas, ribetes, estola, botones, rombos |
| `curandero_pardo` | `#5A4632` | capa |
| `curandero_gris` | `#3E3D3A` | cuello envolvente |
| `curandero_tunica` | `#6B5E4E` | túnica |
| `curandero_cuero` | `#6A4A2E` | cinturón, zurrón, botas |
| `curandero_barba` | `#E9E6DF` | pelo, cejas, barba |
| `curandero_hierba` | `#6E6A3A` / `#9A7E45` | ramilletes |
| `oscuro_noche` | `#141B33` | túnica, capucha, esclavina |
| `oscuro_banda` | `#1E2747` | banda central |
| `oscuro_oro` | `#B8923A` (oro algo apagado) | runas, ribetes, garras |
| `oscuro_guante` | `#1A2140` | guantes |
| `oscuro_vacio` | `#000000`, sin luz | interior de la capucha |
| `oscuro_llama` | `#9B4DFF` (emisión) / centro `#EBDDFF` | llama |
| `oscuro_gema` | `#CFE6FF` (emisión) | gema del broche |

### En el juego

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Nodo padre | `Corte` (nuevo; no `Realeza`, porque el guion `trono` cuenta 4 allí, ni `Guardia`) | no | `demo.tscn` |
| Sacerdote: posición, `radio_paseo` | (7,0, 0, 4,6), 1,5 m | sí | `demo.tscn` |
| Curandero: posición, `radio_paseo` | (10,2, 0, 4,6), 1,5 m | sí | `demo.tscn` |
| Hechicero oscuro: posición, `radio_paseo` | (8,6, 0, 15,0), 1,0 m (lejos de los demás, junto a la entrada al fondo de la sala) | sí | `demo.tscn` |
| Escalas | sacerdote 1,10; curandero 1,00; oscuro 1,12 | sí | `Modelo` de cada `.tscn` |
| Colisión | cilindro; radio 0,26 m (sacerdote, oscuro) y 0,30 m (curandero); capa `NEUTRALES` | no | cada `.tscn` |
| Velocidades | las de `Deambulante` por defecto; oscuro `prob_correr` 0,1 (casi nunca «corre») | sí | cada `.tscn` |
| Luz de la llama | `OmniLight3D` `#9B4DFF`, energía 1,2 ± 0,3 con ruido, alcance 2,5 m, sin sombras | sí | `hechicero_oscuro.tscn` + componente pequeño |

### Casos límite

- El jugador los golpea: no hacen nada. Son `NEUTRALES` sin `recibir_golpe`, igual que la realeza y el capitán.
  Cualquier reacción va en otra tarea.
- Se chocan entre ellos o con la realeza: lo resuelve `Deambulante` como ahora. Las posiciones separan los radios de
  paseo.
- Pausa: `Deambulante` ya se detiene; la luz de la llama también debe dejar de parpadear (que su proceso respete la pausa).
- Reiniciar el nivel: el guion `reinicio` no debe dar fugas. Todo cuelga de la escena y la luz no se crea en código.
- Zoom de la cámara en «cerca»: el interior de la capucha sigue negro y la cara del sacerdote sigue tapada salvo nariz y
  barbilla (se comprueba con captura).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Trocear | Esta tarea: los tres PNJ. Mago v2: tarea `mago-v2` | Todo en una (demasiado grande y toca al protagonista); cuatro tareas (más rondas para tres PNJ parecidos) | Álvaro |
| Prenda del sacerdote | Tiara («corona papal») calada hasta las cejas, con ínfulas con muelles | Mitra (tapa menos la cara); tiara con velo | Álvaro |
| Iconografía | Rombo del reino en oro, esclavina y estola dorada | Cruz (religión real, no del mundo); sol radiante | Álvaro |
| Pelo del curandero | Herradura (lados y nuca) | Mechón en la coronilla; tonsura | Álvaro |
| Accesorios del curandero | Zurrón, frascos, ramilletes; manos libres | Cayado | Álvaro |
| Movimiento del hechicero oscuro | Flota y se desliza, sin pies | Caminar con pasos cortos | Álvaro |
| Papel en el juego | Pasean por la sala del trono (`Deambulante`, 3 clips) | Solo arte; el oscuro como enemigo ya (IA, clip y proyectil: otra tarea) | Álvaro |
| Piezas de tela compartidas | Pasan de `realeza_v1.py` al kit: faldón con pliegues, manga con muelles, tiras de pelo y pesos en banda (`kit.faldon`, `kit.manga`, `kit.tiras_pelo`, `kit.pesos_banda`, nombres orientativos). La realeza las llama desde el kit y **tiene que salir idéntica** (mismo hash de vértices, como se hizo con el penacho del capitán) | Copiar el código en cada script (regla 3 de «Arte como código»: lo que sirve a más de un personaje va al kit) | Claude |
| Rostro negro del oscuro | Material negro sin luz (`unshaded`) dentro de la capucha | Esfera en sombra con material normal (la luz de la llama la iluminaría) | Claude |
| Runas | Alfabeto propio generado por código con prismas finos, semilla fija | Textura pintada (la biblia prohíbe texturas a mano); copiar runas reales | Claude |
| Luz de la llama | `OmniLight3D` en la escena + componente que la coloca en el nodo `llama` del modelo y la hace parpadear | Solo emisión (no ilumina el entorno: se pierde la gracia) | Claude |
| Flotar | Desplazamiento y vaivén horneados en los clips del oscuro (la raíz no se mueve en Godot) | Moverlo en GDScript (duplicaría lógica de `Deambulante`) | Claude |

## Impacto en lo existente

- `arte/kit/kit.py`: nuevas funciones de tela (sacadas de `realeza_v1.py`).
- `arte/personajes/realeza/realeza_v1.py`: llama al kit. **La realeza no debe cambiar**: se comprueba con hash.
- `arte/personajes/caballero/animaciones_v3.py`: ramas nuevas en la selección de personaje (`sacerdote`, `curandero`,
  `hechicero_oscuro`), con `CLIPS`, `PIVOTES` y `MEDIDAS` como la realeza. Pasos cortos para sacerdote y curandero.
  Flotar, brazos al 40 % y lenguas de llama con gravedad invertida para el oscuro. Las cadenas nuevas, en `cadenas()`.
- `arte/personajes/caballero/comprobar_choques.py`: modo `personaje <nombre>` para los tres (ver «Arte y sonido»).
- `juego/arte/sacerdote/`, `curandero/`, `hechicero_oscuro/`: `.glb` con `import_script/path` = `arte/importar_personaje.gd`.
- `juego/escenas/`: `sacerdote.tscn`, `curandero.tscn`, `hechicero_oscuro.tscn`. `demo.tscn`: nodo `Corte`.
- `juego/scripts/personajes/` (o `escenario/`): componente pequeño para la luz de la llama (seguir el nodo y parpadear).
- `juego/pruebas/guiones/trono.gd`: amplía lo que comprueba (ver «Pruebas»). El resto de guiones no cambia.
- Docs: `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md` (fichas como la de la realeza);
  `docs/biblia_arte.md` (paletas); `juego/README.md` (sala del trono); `CLAUDE.md` (estado, comandos de Blender,
  carpetas de `juego/arte/`, lista de docs).
- **Contradicción resuelta:** la biblia dice «caras siempre tapadas». El sacerdote y el curandero usan el rostro
  estándar, que es la excepción prevista, y casi todo queda tapado (la tiara; las cejas y la barba).
- **Sin contradicción con el mago v1:** esta tarea no toca `hechicero_v1.py` ni el `.glb` del caballero.

## Arte y sonido

Referencia: `recursos/hechicero_oscuro_ref.png` (hechicero oscuro). Del sacerdote y el curandero no hay imagen: valen
las descripciones de arriba.

- **Scripts:** `arte/personajes/<nombre>/<nombre>_v1.py`, con `construir()`, `pivotes()`, `medidas()` y `CLIPS`, como
  `realeza_v1.py`. Al ejecutarlos solos, sacan las vistas `<nombre>_frente|juego|espalda|cara.png` en
  `arte/previews/<nombre>/`.
- **Animado:** `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje <nombre>` →
  `arte/exportados/<nombre>/<nombre>_v1_animado.glb`.
- **Muelles nuevos** (todos horneados en los tres clips, con el viento relativo de cada uno):
  - sacerdote: `rig_faldon` (16×3), `rig_manga_R/L` (6×2), `rig_infulas` (2×3);
  - curandero: `rig_faldon` (16×3), `rig_capa` (5×3), `rig_pelo` (herradura + barba + bigote, una cadena por tira);
  - oscuro: `rig_faldon` (16×3), `rig_manga_R/L` (6×2), `rig_capucha` (1×2), `rig_llama` (una cadena de 2 por lengua, gravedad hacia arriba).
- **Colisiones de la tela** (en la simulación): faldón contra piernas, pies y suelo, sin hundirse por dentro de su forma
  de reposo (como la realeza); faldón del oscuro contra el suelo teniendo en cuenta que flota; barba contra la barriga
  y el pecho del curandero; ínfulas contra la espalda y la esclavina; capa del curandero contra la espalda y la barriga.
- **Holguras que hay que medir** (`comprobar_choques.py -- personaje <nombre> reposo caminar correr`, todos los
  fotogramas, todas ≥ 0):
  - los tres: **manos–cabeza/tronco** (mallas reales; en el curandero, la barriga) y **mangas–manos**;
  - sacerdote y curandero: **tela–piernas** (como la realeza: lo que le falta a una pierna o un zapato para atravesar
    la falda; los pies que asoman por debajo no cuentan);
  - curandero: **manos–barba** y **frascos/zurrón–manos**;
  - oscuro: **bastón–capucha**, **bastón–suelo** y **faldón–suelo** (el bajo nunca toca el suelo).
  - No se miden (anotarlo en las fichas): pelo, barba entre sí, capa contra brazos e ínfulas.
- **Fotogramas clave revisados a tamaño grande**, no solo el GIF: `caminar` y `correr` de perfil (`AZIMUT=180`) y
  desde la cámara del juego, de cada personaje.
- **Sonido:** no aplica.

## Plan de implementación

Cada paso deja el juego funcionando y `pruebas.bat` en verde.

1. **Kit de tela.** Sacar de `realeza_v1.py` al kit las funciones de faldón, manga, tiras de pelo y pesos en banda.
   Regenerar las cuatro variantes de la realeza y comprobar que el hash de vértices y de pesos no cambia. Pruebas en verde.
2. **Sacerdote.** Script, vistas (enseñar a Álvaro), clips, holguras, `.glb`, importación, `sacerdote.tscn` y nodo `Corte`
   en `demo.tscn`. Guion `trono` ampliado para el sacerdote. Captura en el juego.
3. **Curandero.** Igual: cuerpo orondo, pelo, barba, accesorios, holguras. `curandero.tscn` y guion.
4. **Hechicero oscuro.** Igual, más: flotar, brazos al 40 %, bastón con el pivote `baston`, llama con muelles,
   componente de la luz con parpadeo y pausa, interior negro sin luz. `hechicero_oscuro.tscn` y guion.
5. **Cierre.** Captura de la sala del trono con los siete personajes (con zoom normal y cerca), fichas en `docs/`, paletas
   en la biblia, `juego/README.md` y `CLAUDE.md`. `pruebas.bat` en verde. Estado del SPEC a `implementada`.

## Criterios de aceptación

- [x] **CA1** — La realeza sale idéntica tras pasar la tela al kit. · *Cómo se comprueba:* hash de vértices y pesos de
  las 4 variantes antes y después (anotado en `PROGRESO.md`).
  → Huellas idénticas (`arte/kit/huella.py`) y animación de la reina idéntica.
- [ ] **CA2** — El sacerdote se corresponde con su tabla: sotana rojo oscuro hasta el suelo, esclavina, estola, tiara
  marfil con tres coronas y rombo, ínfulas, y del rostro solo se ven nariz y barbilla. · *Cómo se comprueba:* vistas
  frente, juego, espalda y cara; lo valida Álvaro.
  → Pendiente de Álvaro: `arte/previews/sacerdote/` (vistas, `hoja_clips.png`, `juego/06_corte.png`).
- [ ] **CA3** — El curandero se corresponde con su tabla: orondo, calvo con herradura blanca, cejas y barba frondosas en
  tiras, cuello envolvente gris, capa parda, zurrón, frascos y ramilletes, manos libres. · *Cómo se comprueba:* vistas;
  lo valida Álvaro.
  → Pendiente de Álvaro: `arte/previews/curandero/` (vistas, `hoja_clips.png`, `juego/06_corte.png`).
- [ ] **CA4** — El hechicero oscuro se corresponde con su tabla y con la referencia: capucha con interior negro sin
  rasgos (negro desde la cámara del juego, también con zoom cerca), esclavina en picos, banda de runas, broche que
  brilla, bastón retorcido con llama violeta, y sin pies. · *Cómo se comprueba:* vistas y captura en el juego; lo valida Álvaro.
  → Pendiente de Álvaro: `arte/previews/hechicero_oscuro/` (vistas, `hoja_clips.png`, `juego/07_hechicero_oscuro.png`, de cerca).
- [ ] **CA5** — La tela se mueve como tela en los tres (faldones, mangas, capa, barba, ínfulas, punta de la capucha,
  lenguas de la llama): se mece en `reposo` y queda atrás en `caminar` y `correr`. · *Cómo se comprueba:* hojas de
  fotogramas de perfil y desde el juego; lo valida Álvaro.
  → Pendiente de Álvaro: hojas `hoja_clips.png` de los tres.
- [x] **CA6** — El hechicero oscuro flota: el bajo de la túnica nunca toca el suelo y el vaivén se ve. · *Cómo se
  comprueba:* holgura faldón–suelo ≥ 0 en los tres clips; hoja de fotogramas.
  → túnica–suelo 3,8 / 2,8 / 0,1 cm (validada rompiéndola: bajo a −0,25 y sin tope de suelo → negativa).
- [x] **CA7** — Todas las holguras de «Arte y sonido» ≥ 0 en `reposo`, `caminar` y `correr` de los tres. · *Cómo se
  comprueba:* `comprobar_choques.py`; tabla en cada ficha.
  → Todas ≥ 0: `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`.
- [x] **CA8** — Triángulos ≤ 7.500 por personaje (objetivo 7.000). · *Cómo se comprueba:* `kit.tri_count`, anotado en cada ficha.
  → 6.408 / 6.736 / 6.848.
- [x] **CA9** — Los tres pasean por la sala del trono sin salir de ella ni caerse, a su escala, con capa `NEUTRALES`,
  y el nodo `Corte` tiene 3 hijos. · *Cómo se comprueba:* guion `trono` ampliado.
  → `trono` en verde (validado rompiendo escala, capa y la lista de la corte).
- [x] **CA10** — La llama ilumina el entorno en violeta, parpadea y se detiene en pausa. · *Cómo se comprueba:* guion
  `trono` (existe la luz, sigue al nodo de la llama, su energía cambia con el tiempo y no cambia en pausa) + captura.
  → `trono` en verde, validado rompiendo cada parte (luz desplazada 1 m, sin variación, procesada en pausa, hueco con luz);
  captura `arte/previews/hechicero_oscuro/juego/07_hechicero_oscuro.png`.
- [x] **CA11** — `pruebas.bat` en verde, sin `ERROR` ni fugas al cerrar (también en `reinicio`). · *Cómo se comprueba:* `pruebas.bat`.
  → Batería completa en verde (0 fallos, 103 s).

## Pruebas

- **Guion `trono` ampliado** (y su documentación en la cabecera):
  - existe `Corte` con exactamente `Sacerdote`, `Curandero` y `HechiceroOscuro`, todos `Deambulante`;
  - cada uno, con su escala (1,10 / 1,00 / 1,12), de la zona `trono`, pasea (recorrido > 1,5 m y ≥ 2 tramos) y no sale
    de la sala ni se cae (el bucle actual ya lo hace para la realeza: extenderlo a `Corte`);
  - capa de colisión `NEUTRALES`;
  - el modelo de cada uno tiene los clips `reposo`, `caminar` y `correr`;
  - el hechicero oscuro tiene una `OmniLight3D` a menos de 5 cm del nodo `llama`, su energía varía en 1 s de juego y
    no varía con el árbol en pausa.
- **Romper a propósito** para validar cada comprobación nueva: quitar un hijo de `Corte`; poner mal una escala; cambiar
  la capa de colisión; desenganchar la luz de la llama; hacer que el parpadeo ignore la pausa. Ver fallar cada una,
  restaurar y ver el verde.
- **Hash de la realeza** (CA1): comparación antes y después en el paso 1. Para validarla, cambiar a propósito un
  parámetro de pliegues y ver que el hash cambia.

## Riesgos

- **Barba frondosa y barriga** con los brazos al andar: las manos pueden meterse en la barba o la barriga. Mitigación:
  brazos más separados del cuerpo en el curandero (en sus `MEDIDAS`) y holguras manos–barba y manos–tronco.
- **Interior negro de la capucha** visto desde arriba: la cámara isométrica mira desde arriba y podría ver la
  coronilla de la cara por la abertura. Mitigación: abertura orientada al frente y algo hacia abajo, y comprobar con
  captura en los tres niveles de zoom.
- **Runas y estrellas**: muchas piezas pequeñas suben los triángulos. Mitigación: prismas de 4 lados y glifos de 2–4
  trazos; si se pasa del tope, menos runas en la esclavina.
- **Pasar la tela al kit** puede cambiar sin querer la realeza: el hash lo caza (CA1).
- **Siete personajes con muelles en la sala**: coste nulo en el juego (todo va horneado), pero más tiempo de
  exportación en Blender.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye. Colores, posiciones y escalas son valores iniciales ajustables al ver las vistas.)

## Fuera de alcance: el mago v2 (tarea `mago-v2`, pendiente de refinar)

Lo ya decidido, para que no se pierda:
- **Se refina en su propia tarea, `mago-v2`** (decisión de Álvaro, 2026-12-08).
- **Lo suaviza que no tenga ojos**: la cara es un hueco negro como en la referencia, sin los ojos de brasa del v1. El
  rojo cálido y las formas redondeadas hacen el resto (decisión de Álvaro).
- **El mago v1 se conserva** (`hechicero_v1.py`) para reutilizarlo como enemigo. Hoy vive dentro de
  `caballero_v3_animado.glb`: si el v2 lo sustituye en el protagonista, el v1 tendrá que exportarse como `.glb` propio.
- Referencia: `recursos/mago_v2_ref.png` (copiarla a `juego/tasks/mago-v2/recursos/` al refinar). Qué se ve en ella:
  - sombrero granate de copa alta con la **punta doblada** y ala muy ancha, que deja la cara en sombra total, con
    cinta oscura;
  - **capa granate larga hasta el suelo**, abierta por delante, con **cuello alto** levantado;
  - túnica negra larga, cruzada en V, con mangas anchas;
  - cinturón negro con hebilla plateada, una caída larga del cinturón, zurrón a la izquierda y un colgante pequeño;
  - botas negras;
  - sin bastón.
- Problema técnico detectado, para decidir allí: **túnica y capa hasta el suelo con los 20 clips del protagonista**
  (voltereta, salto, carrera). Con pasos cortos, como la realeza, los pies patinarían; habrá que elegir entre túnica a
  media caña, abertura delantera o colisiones de tela con el suelo en todos los clips.

## Historial

- 2026-12-08 — creada. Dos rondas de preguntas con Álvaro; el mago v2 se separa en la tarea `mago-v2`.
- 2026-12-08 — aprobada por Álvaro.
- 2026-12-08 — implementada. Quedan para Álvaro CA2–CA5 (aspecto y movimiento de la tela, a ojo).
