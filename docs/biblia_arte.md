# Biblia de arte (v0)

Reglas para que todo lo que se modele por código sea coherente y barato de producir.

## Estilo

- Low-poly **suavizado**, vista isométrica, inspirado en *Tunic*. Desde diciembre de 2026 (petición de Álvaro: «se ven
  muy angulosos») las superficies curvas tienen sombreado suave y más lados. Las aristas de más de 40° se quedan
  marcadas: los cantos de cajas, placas y tapas siguen nítidos. Lo hace solo el kit (`kit.DETALLE`,
  `kit.ARISTA_VIVA`, `kit.lados()`); las piezas diminutas, como los remaches, no ganan lados porque ahí no se nota.
- Fantasía oscura "cozy": tono de *Dark Souls* (ruinas, armaduras, criaturas inquietantes) con personajes
  cabezones y entrañables.
- **Los personajes son muñecos de madera** (tarea `juguetes`, diciembre de 2026): el metal es metal y la tela es tela
  (con trama de tejido), pero la piel que se ve es **madera tallada y barnizada**, cada personaje de su especie, y los
  huesos de los esqueletos son **boj**. La ilusión es la de muñecos tallados, no la de modelos 3D de pocos polígonos.
  Ver «Maderas», abajo.
- **Sin texturas pintadas a mano:** colores de una paleta fija, con un **acabado** por código (ver abajo).
- La coherencia importa más que el número de polígonos.

## Acabado e iluminación (prueba del aspecto final, diciembre 2026)

Petición de Álvaro: personajes y escenarios «menos planos y limpios», jugar con la luz, con capturas de *Tunic* como
referencia del acabado (no de sus diseños). Todo se genera por código; nada se pinta a mano ni necesita UV:
- **Texturas de ruido** (`juego/utilidades/generar_texturas.gd` → `juego/arte/texturas/`): grano, poro (grano muy
  fino), relieve (mapa de normales) y cuatro ruidos para el escenario. Se repiten sin costuras. 1024 px (poro, 512),
  importadas **sin pérdida** (la compresión de vídeo dejaba bloques) y con filtrado anisótropo ×16: la cámara mira el
  suelo muy de lado y sin él se emborrona.
- **Personajes:** al importar cada `.glb`, `juego/arte/importar_personaje.gd` añade a sus materiales manchas suaves
  (de unos 10 cm), una segunda capa «de detalle» de poro (unos 2 cm: textura de cerca sin manchar de lejos),
  bultos en la luz a las dos escalas (más en el metal) y un poco de luz de contorno. Vasijas, cajas y árboles usan
  la misma receta (`Geometria.con_grano`). Proyectado desde los ejes de cada pieza (triplanar). Los materiales
  que brillan se quedan lisos.
- **Madera** (piel, sombras de la cara y huesos; tarea `juguetes`): al importar, esos materiales se sustituyen por
  `juego/arte/shaders/madera.gdshader`, una madera procedural en 3D calculada en el espacio de cada pieza (la veta va
  pegada a la pieza y no resbala al animar; sin UV). «La pieza se talló de un tronco»: anillos alrededor de un eje
  vertical que queda a un lado de la pieza y algo por detrás («cuarto aserrado»), así que en la cara las vetas salen casi
  verticales y algo arqueadas. Fibras finas que solo se ven de cerca. Cada capa se funde con su color medio cuando
  ocupa menos de unos 3 px: de lejos, un tono liso sin parpadeo. **Barniz satinado** (rugosidad 0,45 y capa de brillo
  0,3). Especies y colores, en `juego/arte/maderas.gd` (`Maderas`, por archivo `.glb` y material). Con la cámara
  normal la veta es una impresión; luce de cerca, en las cinemáticas y en la sala del trono.
- **Tejido** (tarea `juguetes`): las telas (`Maderas.TELAS`) llevan de capa de detalle una trama de tafetán
  (`tejido.png`, hilos cada ≈ 6 mm, con mipmaps) en vez del poro. De cerca se ve tejida; de lejos, igual que antes.
  Fuera, a propósito: terciopelo, encaje, armiño, pieles, plumas, cuero y cuerdas. Punto de cruz y pespuntes,
  descartados: miden menos de un píxel con esta cámara.
- Las vistas de Blender siguen con la piel lisa de antes: la madera solo existe en Godot.
- **Escenario** (`juego/arte/shaders/escenario.gdshader`): sillares con juntas y cantos con luz cenital, musgo que
  cuelga del borde de arriba, churretes de humedad, hierba con losas que asoman y calvas de tierra, adobe con
  ladrillos al descubierto, tablas con veta, tejas con verdín. Hacia abajo la piedra se apaga y azulea (profundidad).
  Bloques con cantos biselados. Encima de todo, a la escala que se ve desde la cámara (1–2 cm por píxel): grano de
  1 y 2 cm, manchas grandes de suciedad (`mugre`) y bultos finos que inclinan la normal (`relieve`): la piedra coge
  la luz como si fuera rugosa, sin geometría.
- **Agua** alrededor de las ruinas (`agua.gdshader`), con espuma en las orillas. Islotes, árboles de otoño y secos,
  matas que se mecen, flores y piedras (`juego/scripts/escenario/decorado.gd`).
- **Luz (versión sombría, «más Dark Souls»):** atardecer; un sol cálido y bajo de intensidad es la única nota
  cálida. Luz ambiente gris azulada (sombras frías), relleno gris azul desde el lado contrario, oclusión ambiental
  (SSAO) fuerte, rebote de color (SSIL), poco resplandor. Saturación 0,8 y contraste 1,12. Viñeta suave en los bordes
  (`arte/shaders/vineta.gdshader`). Fondo casi negro.
- **Paleta sombría:** piedra fría y oscura, musgo oliva, tierra parda, tejas y adobe apagados, árboles de otoño
  óxido, flores desvaídas. Agua oscura y verdosa con espuma gris. Paleta del escenario: `Nivel.MATERIALES`, `MUSGO`,
  `MUSGO_CLARO`, `TIERRA`; del decorado, en `decorado.gd`; luz y ambiente, en `demo.tscn`.
- Vistas: `arte/previews/demo/capturas/sombrio/` y `sombrio_personajes/` (la versión anterior, más luminosa y
  saturada: `acabado/` y `acabado_personajes/`).

## Proporciones

- Cabeza ≈ 50 % de la altura del personaje; extremidades cortas. **Excepción:** las esculturas (la estatua de la diosa,
  `docs/estatua_diosa.md`) son esbeltas, con la cabeza a 1/5: obra de una civilización antigua, no un personaje.
  **Segunda excepción:** los Rumes (`docs/rumes.md`), la raza que las talló: más altos y anchos que los demás, con la cabeza
  al 35-40 %.
- **Caras siempre tapadas:** yelmos, máscaras, capuchas, calaveras. Ahorra animación facial y encaja con la estética.
  Cuando un personaje tenga que enseñar el rostro, se usa el **rostro estándar** (ver «Rostros», abajo).
- **Pelo en tiras:** finas, paralelas y pegadas, cada una con su muelle; nunca una lámina entera.
- Armas y escudos exagerados (la espada del caballero ≈ su altura).

## Rostros

Las caras van tapadas por defecto. Cuando un personaje necesite enseñar el rostro, se hace como la realeza
(`docs/realeza.md`), que es el estándar, con `kit.rostro(cabeza, centro, radio, escala, piel, sombra, ojo=None)`:

- **Cabeza en elipsoide**, no una bola: más estrecha que honda y más alta que ancha (la realeza usa
  `escala = (0,86, 0,92, 1,07)` sobre un radio de 0,18–0,19 m).
- **Sin ojos ni boca.** Los rasgos los sugieren pinceladas de sombra (`kit.pincelada`), gruesas (≈ 3,4 cm), finas
  al empezar y al acabar, con cuerpo:
  - una **L invertida** a cada lado: bajo la ceja, de la sien a la nariz, y baja por el lado de la nariz (la nariz
    es la piel que queda entre las dos);
  - una más baja, **casi recta**, que marca la barbilla (curvada parece una sonrisa).
- **Color de la sombra:** la piel oscurecida, ≈ ×0,7 en personajes sanos y ≈ ×0,4 en corrompidos o criaturas.
  Nunca negro: tiene que ser sutil. En el juego, la cara es de madera y la sombra es **la misma madera oscurecida**
  (×0,7 sanos, ×0,45 corrompidos; tabla `Maderas`): se lee como tinte pintado sobre la madera, con la veta debajo.
- **Ojos que brillan** (rendijas dentro de la sombra, parámetro `ojo`): solo corrompidos o criaturas.
- El pelo que enmarque la cara, en tiras (ver «Pelo en tiras», arriba).

## Qué se modela bien por código (y qué no)

- Bien: formas geométricas y de superficie dura — armaduras, yelmos, armas, esqueletos, gólems, construcciones,
  cristales, setas, criaturas blandas, ruinas, arquitectura, objetos, piezas modulares de escenario.
- Mal: formas orgánicas — caras, pelaje, pliegues de tela, pelo, anatomía muscular. Si hace falta algo así, se
  reinterpreta en clave geométrica (un dragón de placas o de huesos).

## Construcción

- Personajes como **muñeco articulado**: piezas rígidas colgadas de pivotes, que serán los huesos.
- Elementos flexibles (capas, penachos, colas) como mallas con esqueleto y pesos calculados por código,
  con movimiento simulado y horneado.
- Esqueletos compartidos entre personajes del mismo tipo para reutilizar animaciones.
- Escenario por piezas modulares sobre una cuadrícula fija.
- **Presupuesto de triángulos (directriz permanente, `juego/arte/presupuesto_triangulos.gd`):** tope duro y suelo del
  85 % por categoría; la prueba `prueba_presupuesto_triangulos` lo hace cumplir.

  | Categoría | Tope | Suelo | Quién |
  |---|---|---|---|
  | Protagonista | 20.000 | 17.000 | El caballero y sus variantes (cada vestimenta con sus armas: coraza, túnica) |
  | Jefe | 18.000 | 15.300 | Mago negro (y los jefes futuros) |
  | Realeza e importantes | 16.000 | 13.600 | Reyes y sus variantes, capitán, sacerdote, curandero y todo personaje importante nuevo |
  | Común | 12.000 | 10.200 | Enemigos comunes, aldeanos y Rumes |

  Los triángulos extra se gastan en silueta y volumen, accesorios y utensilios y suavidad de curvas. Manos con dedos solo
  los Rumes; el resto, «muñón». Un modelo que no llegue al suelo o supere el tope no se da por bueno.

## Maderas (tarea `juguetes`; fuente: `juego/arte/maderas.gd`)

Colores sRGB de la madera temprana (clara) y de la tardía (veta). Espaciado entre anillos 4 cm y contraste 0,45,
salvo donde se indica. Las sombras de la cara: la misma especie ×0,7 (sanos), ×0,45 (corrompidos) y ×0,3 (aldeanos).

| Personaje | Especie | Claro | Veta |
|---|---|---|---|
| reina | arce | `#E6C9A1` | `#B98E62` |
| rey | roble | `#C9A273` | `#8A6239` |
| reina oscura | madera blanqueada | `#CFCBC6` | `#8F8A86` |
| rey oscuro | madera gris envejecida (contraste 0,6) | `#8C8780` | `#4F4A45` |
| sacerdote | cedro | `#C98E68` | `#8E5538` |
| curandero | haya | `#D9AE8A` | `#A97A58` |
| aldeanos | nogal | `#8A5E3E` | `#4E3220` |
| mago negro | ébano (espaciado 2,6 cm, contraste 0,85) | `#2B2829` | `#080708` |
| Rume anciano | olivo viejo (espaciado 3,5 cm, contraste 0,75) | `#B59A63` | `#5F4A2A` |
| Rume mujer | olivo (espaciado 3,5 cm, contraste 0,5) | `#CDB582` | `#8A6C3F` |
| Rume artesano | tejo (espaciado 3,5 cm, contraste 0,5) | `#B9784A` | `#6E3B22` |
| esqueletos (`hueso`) | boj (espaciado 2,2 cm, contraste 0,32) | `#E2CD98` | `#BFA56E` |
| esqueletos (`hueso_oscuro`) | boj sombreado | `#A88E5E` | `#7A6440` |

Cambiar la tabla o `importar_personaje.gd` **no reimporta** los `.glb` por sí solo: hay que forzarlo (borrar sus
entradas de `juego/.godot/imported/` o tocar sus `.import`) y lanzar `--import`.

## Paleta actual (caballero)

| Nombre | Color | Uso |
|---|---|---|
| acero | `#6A717C` | yelmo, hombreras, peto |
| acero_oscuro | `#3B4049` | coraza, faldón, escarpes |
| acero_negro | `#26292F` | brazos, muslos |
| oro | `#C8962E` | ribetes, guarda, borde y estrella del escudo |
| rojo | `#A3211C` | capa, penacho |
| rojo_oscuro | `#6E1512` | mechones del penacho |
| azul_escudo | `#2C5B91` | campo del escudo |
| cuero | `#6A4122` | cinturón |
| cuero_oscuro | `#33221A` | empuñadura |
| hoja | `#C9CED4` | hoja de la espada |
| acanaladura | `#8A919A` | acanaladura de la hoja |
| rendija | `#0E0F11` | rendija y respiraderos |

## Paleta del capitán de la guardia (añade a la del caballero; `docs/capitan.md`)

| Nombre | Color | Uso |
|---|---|---|
| capitan_ocre | `#A88437` (rugosidad 0,85, sin metal) | capa, pluma: **paño** dorado mate, para que no se funda con el oro metálico de los adornos |
| capitan_ocre_oscuro | `#6E5424` | mechones de la pluma |
| capitan_granate | `#5C1A1F` | forro de la capa, banda, cintas de las medallas, gemas de los broches, campo del escudo |

## Paleta de la corte (sacerdote, curandero y hechicero oscuro; `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`)

| Nombre | Color | Uso |
|---|---|---|
| sacerdote_rojo | `#3E0A10` | sotana, mangas (la v1, `#5E1418`, salía rojo ladrillo en el juego) |
| sacerdote_granate | `#22060A` | faja y sus caídas |
| sacerdote_vino | `#561019` | esclavina, ínfulas |
| sacerdote_terciopelo | `#4A0C14` | cuerpo de la tiara |
| perla_sacerdote | `#EDE6D6` | perlas de las coronas |
| sacerdote_guante | `#E8E4DA` | guantes |
| oro (el del caballero) | `#C8962E` (metal) | sacerdote: estola, coronas, rombo del reino, botones, ribetes |
| curandero_pardo | `#5A4632` | capa |
| curandero_gris | `#3E3D3A` | cuello envolvente |
| curandero_tunica | `#6B5E4E` | túnica, barriga, mangas (pardo claro) |
| curandero_cuero | `#6A4A2E` | cinturón, zurrón, botas |
| curandero_barba | `#E9E6DF` | barba, herradura, cejas, bigote |
| curandero_hierba | `#6E6A3A` / `#9A7E45` | ramilletes (verde seco, paja) |
| oscuro_noche | `#141B33` | túnica, capucha, esclavina, mangas: se lee casi negro en el juego, a propósito |
| oscuro_banda | `#1E2747` | banda central de la túnica, runas pequeñas del ribete |
| oscuro_oro | `#B8923A` (metal) | ribetes, runas, estrellas, emblemas, garras del bastón |
| oscuro_guante | `#1A2140` | guantes |
| oscuro_vacio | `#000000`, **sin luz** | el hueco de la capucha (todo material `*_vacio` se importa sin luz) |
| oscuro_llama | `#9B4DFF` / núcleo `#EBDDFF` (brillan) | llama del bastón; la luz `LuzLlama` usa el mismo violeta |
| oscuro_gema | `#CFE6FF` (brilla) | gema del broche |

## Paleta del hechicero v2 (túnica del protagonista; `docs/hechicero.md`)

| Nombre | Color | Uso |
|---|---|---|
| mago_granate | `#7E1C27` | sombrero, capa, cuello alto |
| mago_granate_forro | `#4A1018` | forro de la capa |
| mago_negro | `#1C1B20` | túnica, faldón, mangas, pantalón |
| mago_ribete | `#2E2C33` | solapas y ribetes |
| mago_cinta / mago_cuero | `#2A1F22` / `#221E1E` | cinta del sombrero; cinturón, zurrón, botas |
| mago_guante | `#18171B` | guantes |
| mago_plata | `#A9ADB3` (algo metálico) | hebillas, colgante |
| mago_vacio | `#000000`, **sin luz** | la cara: un hueco negro sin ojos |
| madera_baston / laton / cristal_fuego | `#4E3220` / `#B98A3A` / `#FF6A2A` (brilla) | el bastón (el de la v1) |

La v1 (sombrero gris, abrigo granate, pantalón cobalto) es ahora el mago enemigo: `docs/mago_enemigo.md`.

## Paleta del mago negro (`docs/mago_negro.md`)

| Nombre | Color | Uso |
|---|---|---|
| negro_carbon / negro_carbon_osc | `#33313A` / `#211F26` | sombrero, túnica y mangas (trama basta, hilos a 11 mm) |
| negro_granate | `#6A1C26` | bufanda, forro, cinta, remiendos (trama basta, 14 mm) |
| negro_ebano | madera ébano (ver «Maderas») | la cara |
| negro_brasa | `#FF6A1E` (brilla 2,2) | ojos y brasa del bastón |
| negro_esperanza | `#FFFFFF` (brilla 4) | el farolillo |
| negro_hueso / negro_hilo | `#D8C79C` / `#A8977A` | uñas y amuletos / puntadas |
| negro_guante / negro_cuero | `#1B181A` / `#3A2A1E` | manos / cinturón y botas |
| negro_laton / negro_raiz | `#9A7434` (metal) / `#3B2A20` | hebillas y farolillo / madera del bastón |

**Telas bastas:** la trama normal (6 mm) no se ve a la distancia del juego y la ropa parecía goma eva. Las de
`Maderas.TELAS_BASTAS` llevan hilos más gordos y más relieve.

## Paleta de los Rumes (`docs/rumes.md`)

| Nombre | Color | Uso |
|---|---|---|
| rume_musgo / rume_musgo_osc | `#4C5A34` / `#3D4B2D` | túnica / sobretúnica (trama a 8 mm; el oscuro, aclarado: `#2F3A24` salía negro en el juego) |
| rume_crema / rume_liquen | `#CFC3A0` / `#7C8A63` | estola, vestido, camisa / capelina, faja, túnica del artesano (trama a 8 mm) |
| rume_hilo_cobre / rume_hilo_crema | `#B0703C` / `#E6DCBC` | ribetes y raíces / la llama (no brilla) |
| rume_cobre / rume_cuero | `#A8622F` (metal) / `#4A3424` | diadema, anillos, hebillas / botas, delantal, cinturones |
| rume_pelo_viejo / rume_pelo | `#C9CDB8` / `#5B3F2A` | pelo y barba |
| rume_raiz / rume_seta | `#54402C` / `#E9D9B4` | cayado, cesta / pie y sombrero |
| rume_seta_luz | `#5FE0B8` (brilla 2) | láminas y motas de las setas |

## Paleta de la estatua de la diosa (`docs/estatua_diosa.md`)

| Nombre | Color | Uso |
|---|---|---|
| piedra oscura / clara | `#3A3B40` / `#55565B` | toda la escultura (manchas entre las dos) |
| sombra | la piedra × 0,42 | rasgos del rostro: con ×0,7 no se leían a la distancia del juego |
| llama | `#FFFFFF` | antorchas encendidas: el blanco puro, reservado a la esperanza |
| variantes `musgo` y `rota` | la piedra × 0,8 | las Elandas abandonadas del santuario |
| hiedra / hiedra clara | `#344A26` / `#52692E` | hojas y tallos de `musgo` |
| raíz | `#4A3A28` | raíces del pedestal |
| bulto / bulto claro / maleza | `#46592A` / `#606D2E` / `#4A5E2A` | cojines de musgo y hierbas al pie |

## Paleta drazga (`docs/drazgos.md`)

Piedra verdosa y ocre con remates claros; la tabla, en `drazgos.md` («Color»).

## Animación

- 24 fps, clips en el sitio, empiezan y acaban en reposo salvo bucles y caídas.
- La cabeza enorme manda: nada de armas por encima del hombro ni por detrás de la cabeza; el escudo nunca hacia la cara.
- Medir cruces con `comprobar_choques.py` antes de dar una animación por buena.
