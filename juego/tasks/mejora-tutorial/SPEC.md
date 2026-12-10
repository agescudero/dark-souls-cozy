# Mejora del acabado del tutorial «El campamento caído»

- **Tarea:** `mejora-tutorial`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> Cosas que he visto que se deberían mejorar en el tutorial, tal como está ahora:
>
> Troncos: Parecen cilindros vacíos o columnas, deberían tener textura de tronco cortado para que se entienda qué son.
> Tiendas de campaña: Solo hay un par arriba, muy pocas para un campamento, debería haber alguna más.
> Espadas y escudos rotos en la hoguera: No se ve bien qué son, deberían ser similares a la espada y escudo del
> personaje, pero fragmentados. Tomamos solo el que está completo, así el jugador entiende qué hacer.
> Texturas del suelo: El suelo es terriblemente plano, no se ve que sea tierra, habría que darle algo más de
> granularidad y tonos.
> Árboles: pasa lo mismo. Son verde plano, como plástico. Estaría bien hacerlos algo más texturizados.
> La hoguera y el banderín tirado los veo correctos.
> Carro: me gusta, pero pasa lo mismo. No se aprecia bien que sea madera. También podríamos añadir dos surcos en el
> suelo justo antes para dar a entender que ha derrapado.
> Pergamino: ya no lo veo necesario. Lo podemos eliminar.
> El puente: más de lo mismo. Es una tabla plana que cruza el río, estaría bien meter tablones de madera, algunas
> cuerdas atándolo.
> Área de pelea final: Está bien, pero añadiría algo de musgo y textura de piedra vieja, para dar sensación de lugar
> antiguo.

## Resumen

Pase de acabado visual del nivel tutorial (tarea `tutorial-v1`, ya en `main`) y una retirada:

- textura de verdad en la madera, el suelo, los árboles y la piedra de las ruinas;
- más tiendas;
- armas rotas que se reconozcan como la espada y el escudo del caballero partidos;
- surcos de derrape ante el carro;
- puente de tablones con cuerdas;
- se quita el pergamino de ⑦ y el aviso de atacar pasa al momento en que se alza el esqueleto.

**No cambia** la geometría transitable, las colisiones existentes, los beats (salvo ⑦), la iluminación ni la cámara.

## Experiencia de juego buscada

- De noche, cada cosa se entiende por lo que es sin acercarse:
  - un tronco es un tronco cortado, con corteza y anillos;
  - el carro y el puente son de tablas;
  - el suelo es tierra con piedrecitas y hojarasca;
  - el bosque es follaje y no plástico;
  - las ruinas son piedra vieja comida por el musgo.
- **En el campamento:**
  - un corro de tiendas cuenta que allí acampaba una compañía entera;
  - alrededor de los cuerpos hay espadas y escudos **iguales que los del caballero, pero partidos**;
  - solo un juego está entero y brilla (el de ②): el jugador entiende que ese es el suyo.
- **En el sendero:** dos surcos en la tierra cuentan que el carro derrapó antes de volcar.
- **Ante el esqueleto del claro** ya no hay que leer nada: cuando se alza, sale «{atacar} Atacar» justo cuando hace falta.
- La regla de color del nivel se mantiene: **lo blanco es la esperanza.** Ninguna textura nueva llega al blanco ni brilla.

## Alcance

- **Incluye:**
  1. **Madera con veta** en **toda** la madera del decorado (decisión de Álvaro):
     - troncos para sentarse, carro, puente y ruedas;
     - palos de las tiendas, cajas caídas, armero y postes de farol;
     - asta del estandarte y palo de la antorcha.
  2. **Troncos cortados:** corteza en el costado y anillos en las testas (las caras de los extremos), en los tres
     asientos. Los troncos de la hoguera también llevan corteza; están medio quemados, así que su testa se oscurece.
  3. **7 tiendas** en corro (hay 3; se añaden 4), unas en pie y otras caídas, sin cerrar la salida ni el paso.
  4. **Armas rotas nuevas:** fragmentos de la espada y el escudo reales del caballero, cortados por script en
     Blender, en un `.glb` nuevo. Sustituyen a las piezas de `DecoradoTutorial.armas_rotas()`. Las de ② siguen
     enteras y con su brillo.
  5. **Suelo:**
     - más grano, tonos y relieve en `suelo_tutorial.gdshader`;
     - **objetos pequeños esparcidos** con MultiMesh (decisión de Álvaro): piedrecitas, hojas secas y matas de
       hierba por el bosque y los bordes del camino, poco en el centro del camino y nada sobre losas ni agua.
  6. **Árboles texturizados:**
     - copas con relieve de follaje, degradado (más oscuras abajo, más claras arriba), grano y sin brillo de plástico;
     - troncos con corteza.
  7. **Carro** de madera con veta (ya tiene forma) y **dos surcos** de derrape en el suelo, justo antes de él.
  8. **Pergamino fuera:** se quitan el rollo, la piedra plana y su interacción.
     - **El poste con su farol se queda** (decisión de Álvaro): sigue siendo luz guía del sendero.
     - El aviso «{atacar} Atacar» sale **en cuanto el esqueleto del claro se alza** y se quita al primer ataque
       (decisión de Álvaro).
  9. **Puente de tablones:**
     - tablas sueltas con rendijas sobre dos vigas;
     - postes con cuerdas atadas (barandilla de cuerda combada) y nudos en los postes.
  10. **Ruinas antiguas:**
      - pilares y arco de piedra vieja con musgo (sillares, musgo que cuelga, manchas de humedad);
      - en el suelo de losas: **musgo en las juntas, grietas, y algunas losas hundidas o ausentes** que dejan ver
        tierra y hierba (decisión de Álvaro).
- **No incluye:**
  - hoguera y estandarte: Álvaro los ve bien; solo cambia la madera del asta (punto 1);
  - cambios en las luces, el entorno nocturno, la cámara, los textos de los demás beats o la mecánica;
  - el panel de pergamino de la interfaz (`Interfaz.mostrar_panel`): no se borra, puede servir en otros niveles;
    solo deja de usarse aquí;
  - modelos nuevos de personaje o animaciones;
  - texturas descargadas: todo se hace por código, como en la demo (`docs/biblia_arte.md`, «Acabado e iluminación»);
  - tocar la demo: sus materiales se reutilizan, no se cambian.

## Diseño

### 1–2. Madera y troncos cortados

- La madera usa el sombreador de escenario de la demo, `arte/shaders/escenario.gdshader`, **tipo 2 (madera: tablas
  con veta)**:
  - es *triplanar* (pinta desde la posición en el mundo, sin UV);
  - ya incluye `no_tapar` y tiene grano, manchas y relieve fino;
  - colores `color_a` y `color_b` a partir de `DecoradoTutorial.MADERA` y `MADERA_OSCURA` (ajustables).
- **Troncos (asientos y hoguera):** necesitan un tipo nuevo, porque las tablas no sirven para la corteza. Se añade
  **tipo 5, «tronco»**, a `escenario.gdshader`, en el espacio local del objeto (el eje del tronco es el Y local del
  cilindro):
  - **costado:** corteza, con surcos verticales profundos (ruido estirado a lo largo del eje), color `CORTEZA` con
    vetas más oscuras y relieve fuerte;
  - **testas** (caras cuya normal va a lo largo del eje): anillos concéntricos de madera clara (`MADERA`), algo
    deformados con ruido, un corazón más oscuro y un borde de corteza de 2–3 cm;
  - un uniforme `quemado` (0–1) oscurece hacia carbón: 0 en los asientos, 0,7 en los troncos de la hoguera.
- **Materiales compartidos:** vía `Recursos.obtener`. Lo que varía por pieza va en `instance uniform`, como en la demo.

### 3. Tiendas

- Se añaden 4 tiendas a `MapaTutorial.OBJETOS` (`Tienda4`…`Tienda7`), mismo tamaño y tipo que las tres que hay.
- **Puestos de partida** (ajustables por quien implemente):
  - O (4,6, 38);
  - S (12, 45,5);
  - N (9,5, 29,5);
  - E (19,8, 39).

  El campamento es `CAMPAMENTO = [(12, 37), 9,5 m]` y la salida va al noreste, hacia (17, 32,5).
- **Reglas que deben cumplir:**
  - a ≥ 1 m de cualquier otro objeto (ojo con `Cuerpo7` en (4,4, 37) y `Cuerpo3` en (12,6, 43,4)); se mueven las
    tiendas, no los cuerpos;
  - dentro de lo transitable, y a ≥ 1,5 m de la línea hoguera → salida (`RASTRO_SALIDA`);
  - que no cierren el paso: `tutorial_recorrido` sigue en verde.
- **Aspecto:** 2 de las nuevas en pie (cumbrera entera, faldones tensos) y 2 caídas como las de ahora.
  - `DecoradoTutorial.tienda()` gana un parámetro `en_pie: bool`.
  - Las de pie llevan dos palos verticales, uno en cada punta, y vientos (cuerdas) hasta estacas.
- **Orientación:** que mire más o menos a la hoguera.

### 4. Armas rotas (Blender + Godot)

- **Script nuevo** `arte/escenario/armas_rotas/armas_rotas_v1.py`, Arte como código:
  - importa la espada y el escudo del caballero v3 desde su script de modelo (`arte/personajes/caballero/`): la
    fuente de verdad son los scripts, no el `.glb`;
  - los corta con planos (`bmesh.ops.bisect_plane` con relleno del corte) en irregular, en dos cortes para que el
    borde quede quebrado;
  - exporta `arte/exportados/armas_rotas/armas_rotas_v1.glb`, con estos objetos con nombre:
    - `espada_empunadura`: empuñadura, guarda y 25–35 % de hoja;
    - `espada_punta`: la punta, 20–30 %;
    - `espada_trozo`: un trozo intermedio;
    - `escudo_mitad`: algo más de la mitad, borde astillado;
    - `escudo_trozo`: uno o dos trozos menores.
  - Saca también la hoja de vistas en `arte/previews/armas_rotas/`.
- **Materiales:** los del caballero (acero, madera y campo azul del escudo, borde).
- **Copia en el juego:** el `.glb` se copia a `juego/arte/armas_rotas/` y se importa con `arte/importar_personaje.gd`,
  como los personajes (acabado y grano).
- **Godot:** `DecoradoTutorial.armas_rotas(semilla)` instancia ese `.glb` y coloca, tumbados y con giro al azar
  (semilla), 2–3 fragmentos de espada y 1–2 de escudo junto a cada cuerpo de decorado.
  - Los materiales se apagan como los de los cuerpos (`CuerpoCaido.apagado`).
  - El juego de ② sigue entero, sin apagar y con `BrilloUsable`: el contraste es la pista.
- **Holguras:** no aplica (no hay animación). Basta con que los fragmentos queden apoyados sin atravesar el suelo más
  de 1 cm.

### 5. Suelo

- **Sombreador** (`suelo_tutorial.gdshader`):
  - **Grano fino** a 2–5 cm (la textura `grano.png` que ya existe) y una capa de **piedrecitas pintadas** (celdas de
    Voronoi del canal A de `ruido.png`, pequeñas, algo más claras y con sombra en un lado).
  - **Tonos:** la tierra del camino varía entre ocre, pardo y gris; aparecen manchas rojizas de hojarasca en el bosque
    y zonas húmedas más oscuras.
  - **Relieve:** `NORMAL_MAP` a partir de `relieve_n.png` y del ruido, para que la luna y las luces cálidas saquen
    bultos y huellas.
  - **Rodadas** del camino: dos franjas apenas más hundidas en la tierra clara del centro del sendero; sutiles.
- **Esparcido** (nodo `Esparcido` que crea `NivelTutorial`; un `MultiMeshInstance3D` por tipo):

  | Tipo | Malla | Densidad en el bosque | En el borde del camino (0–1 m de `transitable`) | Centro del camino |
  |---|---|---|---|---|
  | Piedrecitas | `Geometria.roca` a 4–12 cm | 1,5 /m² | 2 /m² | 0,3 /m² |
  | Hojas secas | quad doblado de 6–10 cm, ocre y rojizo apagados | 4 /m² | 3 /m² | 0,5 /m² |
  | Matas de hierba | `Geometria.mata` a 15–30 cm, verde frío oscuro | 1 /m² | 1,5 /m² | 0 |

  - Densidades ajustables; con una semilla fija.
  - Solo en el mapa más 3 m de margen: más allá, el bosque ya lo tapa.
  - Nunca sobre losas, agua, el puente ni a < 0,3 m de un objeto con colisión.
  - Todo con un sombreador que incluye `no_tapar`; sin sombras propias (`cast_shadow` apagado) para no pagar sombras
    por miles de piezas.
  - Sin colisión: es decorado.
- **Presupuesto:** ≥ 60 fps a 1080p (CA23 del tutorial); si cae, primero se baja la densidad del bosque.

### 6. Árboles

- **`copa.gdshader`:**
  - degradado por altura dentro de la copa (oscuro abajo, más claro arriba);
  - relieve de follaje: `NORMAL_MAP` con ruido a escala de «matas de hojas», de 15–25 cm;
  - grano y manchas de color (ya hay variación de brillo y de matiz por árbol: se conservan);
  - `SPECULAR` a 0,1 y `ROUGHNESS` a 1: quitan el brillo de plástico;
  - la cara de abajo de la copa algo más oscura (oclusión falsa).
- **Troncos:** corteza (el tipo 5 de arriba, o una versión equivalente en `copa.gdshader` con `parte = tronco`).
- **Geometría:** la misma (MultiMesh, 3 variantes y la muerta). Opcional, si no cuesta: desplazar un poco los vértices
  de la copa con ruido para romper su silueta lisa.

### 7. Carro y surcos

- El carro (`DecoradoTutorial.carro()`) pasa a madera con veta (punto 1); los herrajes, a hierro.
- **Surcos:** dos huellas paralelas de rueda, separadas 1,3 m (el ancho del carro).
  - Empiezan 5 m antes del carro, viniendo del campamento (sentido de `SENDERO` hacia ⑤), y acaban en él.
  - Al final se curvan un poco hacia donde volcó (derrape).
  - **Forma:** franjas de 18–22 cm de ancho, de tierra más oscura y húmeda, con un borde levantado más claro. Se
    hacen con `Decal` (texturas generadas por código, una de color y otra de normales), o en el sombreador del suelo
    con un canal de vértice libre; lo decide quien implemente.
  - No cambian la altura del terreno ni la colisión.

### 8. Pergamino fuera, aviso de atacar al alzarse

- Se quitan:
  - de `MapaTutorial.OBJETOS`: `PiedraPergamino`; `PostePergamino` **se queda**;
  - de `TutorialInicio`: `_pergamino()`, `PERGAMINO`, `ALTO_PIEDRA_PERGAMINO`, `pergamino_leido`, la señal
    `leyo_pergamino` y `texto_pergamino()`;
  - de `textos.csv`: `tut_leer`, `perg_01_ambiente` y `perg_01`, si nada más las usa (`prueba_textos` lo vigila).
- `FarolPergamino` (en `MapaTutorial.LUCES_CALIDAS`) pasa a llamarse `FarolSendero`. Mismo sitio y valores.
- **En `TutorialCombate`:**
  - cuando el esqueleto del claro termina de alzarse (cuando puede empezar a atacar), sale el aviso `tut_atacar` con
    el texto «{atacar} Atacar»: la clave `tut_atacar_recordatorio` se reutiliza o se renombra;
  - se quita al primer ataque del caballero, sea cual sea su resultado;
  - si se aleja del claro y el esqueleto vuelve a su sitio, el aviso se quita; no vuelve a salir si ya atacó alguna vez;
  - la red de seguridad de 6 s (`t_sin_atacar`) se elimina: queda cubierta por este aviso.
- `NivelTutorial` deja de pasar `inicio` a `TutorialCombate` si solo servía para el pergamino.

### 9. Puente

- `NivelTutorial._puente()`: la colisión (`TableroColision` y sus barandillas) **no cambia**. Solo cambia lo que se ve,
  que pasa a ser una pieza nueva, `DecoradoTutorial.puente(tam)`:
  - **dos vigas** longitudinales, debajo, a lo largo del puente;
  - **tablones** transversales de 22–28 cm de ancho y 5 cm de grueso, con rendijas de 2–4 cm: cada uno algo
    girado, desnivelado (±1,5 cm) y de largo distinto; 1–2 con una punta rota;
  - la cara de arriba de los tablones queda a la altura de la colisión de ahora (±1 cm), para que no se vea flotar ni
    hundirse al caballero;
  - **postes** en los mismos sitios que ahora (3 por lado), un poco torcidos, con **nudos de cuerda** (anillos de
    cuerda alrededor del poste, arriba);
  - **barandilla de cuerda:** entre postes, cuerdas combadas (catenaria, por código, 6–8 tramos por vano) en vez de
    la baranda de madera; cuerda de 3 cm, color cáñamo apagado;
  - **cuerdas que atan** los tablones a las vigas, cada 3–4 tablones, en los dos lados.
- Todo con madera con veta y la cuerda con un material de tejido (o liso con grano); siempre con `no_tapar`.

### 10. Ruinas

- **Pilares y arco** (`DecoradoTutorial.pilar()`): material `escenario.gdshader` **tipo 0 (piedra)**,
  `cubierta` 0 (piedra con musgo arriba), como los muros de las ruinas de la demo; `tope` y `base` de cada tambor
  por `instance uniform` (`Geometria.marcar`). El tambor caído, piedra con musgo por arriba.
- **Suelo de losas** (`suelo_tutorial.gdshader`, donde `COLOR.g` > 0):
  - **musgo en las juntas:** la junta oscura se vuelve verde musgo apagado en el 60 % de las juntas (ruido), y el
    musgo invade el borde de algunas losas;
  - **grietas:** líneas finas y quebradas dentro del 25 % de las losas;
  - **losas hundidas o ausentes:** el 8 % de las losas (por su `id`) se oscurecen y dan relieve hundido; otro 6 %
    no está, y se ve tierra con hierba en su hueco (en el sombreador; la colisión y la altura no cambian). Matas de
    hierba del esparcido en esos huecos;
  - variación de tono por losa más marcada y desgaste (más claras en el camino central, que se pisa más).

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Tiendas | 7 (4 nuevas: 2 en pie, 2 caídas) | puestos sí | `MapaTutorial.OBJETOS` |
| Fragmentos por cuerpo | 2–3 de espada, 1–2 de escudo | sí | `DecoradoTutorial.armas_rotas` |
| Densidades del esparcido | tabla del punto 5 | sí | `const` en el script del esparcido |
| Surcos | 2 de 0,2 m, a 1,3 m, 5 m de largo | sí | `MapaTutorial.SURCOS` (polilíneas) |
| `quemado` de la hoguera | 0,7 | sí | material de troncos de la hoguera |
| Losas con grieta / hundidas / ausentes | 25 % / 8 % / 6 % | sí | uniformes de `suelo_tutorial.gdshader` |
| Juntas con musgo | 60 % | sí | uniforme de `suelo_tutorial.gdshader` |
| Ancho de tablón / rendija | 0,22–0,28 m / 0,02–0,04 m | sí | `DecoradoTutorial.puente` |

### Casos límite

- **Al morir y reaparecer** (CP1, CP2): el aviso de atacar sigue la regla normal; si ya se atacó, no vuelve.
- **Al reiniciar (R):** todo vuelve a empezar; el aviso vuelve a salir al alzarse el esqueleto.
- **En pausa o con el menú de equipo:** el aviso queda congelado como los demás avisos.
- **Con mando y con teclado:** el icono de {atacar} sale del autoload `IconosEntrada`, como ahora.
- **Oclusión:** las tiendas nuevas y las piezas del puente usan `no_tapar`; el esparcido también, aunque es tan bajo
  que casi nunca tapará.
- **Los surcos** no pasan por encima de la caja de colisión del carro ni de las cajas caídas.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cómo se enseña a atacar sin pergamino | Aviso al alzarse el esqueleto | Solo la red de 6 s (el novato recibe golpes sin saber qué hacer); mensaje narrativo además (más texto) | Álvaro |
| Poste del pergamino | Se queda con su farol | Quitarlo (el sendero pierde una luz guía) | Álvaro |
| Armas rotas | Cortes en Blender de la espada y el escudo reales | Cortar en Godot al cargar (cortes toscos, sin relleno) | Álvaro |
| Suelo | Sombreador y esparcido con MultiMesh | Solo sombreador (de noche, lo plano sigue leyéndose plano) | Álvaro |
| Alcance de la madera | Toda la madera del decorado | Solo carro, troncos y puente (desentonaría) | Álvaro |
| Tiendas | 7 en corro | 5 (poco campamento); 9+ (aprieta el claro) | Álvaro |
| Suelo de las ruinas | Musgo en juntas, grietas y losas hundidas o ausentes | Solo pilares y arco | Álvaro |
| Material de madera y piedra | El `escenario.gdshader` de la demo (tipos 0 y 2) y un tipo 5 «tronco» nuevo | Un sombreador nuevo desde cero (duplicaría el de la demo) | Claude |
| Surcos | `Decal` o canal de vértice, lo elige quien implemente | Modificar la malla del terreno (cambiaría alturas y colisión) | Claude |
| Panel de pergamino | Se conserva en `Interfaz` sin usarse | Borrarlo (puede servir en otros niveles) | Claude |

## Impacto en lo existente

- **Código:**
  - `scripts/escenario/decorado_tutorial.gd`: madera con veta, troncos, tiendas en pie, armas rotas del `.glb`,
    puente, pilares de piedra con musgo;
  - `scripts/escenario/nivel_tutorial.gd`: esparcido, surcos, puente visual nuevo (la colisión no cambia), copas;
  - `scripts/escenario/mapa_tutorial.gd`: tiendas nuevas, sin `PiedraPergamino`, `FarolSendero`, `SURCOS`;
  - `scripts/escenario/tutorial_inicio.gd`: sin pergamino;
  - `scripts/escenario/tutorial_combate.gd`: aviso al alzarse, sin red de 6 s.
- **Sombreadores:**
  - `arte/shaders/escenario.gdshader`: tipo 5 «tronco», sin cambiar los tipos 0–4 (la demo los usa);
  - `arte/shaders/suelo_tutorial.gdshader`, `arte/shaders/copa.gdshader`.
- **Datos:** `datos/textos.csv`, sin las claves del pergamino.
- **Arte nuevo:**
  - `arte/escenario/armas_rotas/armas_rotas_v1.py`;
  - `arte/exportados/armas_rotas/armas_rotas_v1.glb` y su copia en `juego/arte/armas_rotas/`, con su `.import` y
    `import_script/path` = `arte/importar_personaje.gd`;
  - `arte/previews/armas_rotas/`.
- **Pruebas que cambian:**
  - `pruebas/guiones/tutorial_inicio.gd`: quitar el bloque 8, el del pergamino (CA10 de `tutorial-v1` deja de
    aplicar);
  - `pruebas/guiones/tutorial_combate1.gd`: la red de 6 s pasa a ser «aviso al alzarse, fuera al primer ataque»
    (CA13 de `tutorial-v1` queda sustituido);
  - `pruebas/guiones/tutorial_decorado.gd`: armas rotas del `.glb`, 7 tiendas;
  - `pruebas/unitarias/prueba_mapa_tutorial.gd`: tiendas y surcos;
  - `prueba_textos`.
- **Docs:**
  - `docs/niveles/tutorial_01.md` (⑦ ya no tiene pergamino);
  - `juego/README.md`, `juego/pruebas/LEEME.md`, `CLAUDE.md`;
  - una línea en el Historial de `juego/tasks/tutorial-v1/SPEC.md` con lo que este SPEC sustituye (CA10, CA13, ⑦).
- **Contradicciones:** la del pergamino (⑦, CA10, CA13 de `tutorial-v1`) queda resuelta por las decisiones de arriba.
  La regla de `tutorial-v1` «sin modelos nuevos en Blender» era de esa tarea; aquí Álvaro pide expresamente las armas
  cortadas en Blender.

## Arte y sonido

- **Modelo nuevo:** `armas_rotas_v1.glb` (punto 4).
  - Presupuesto < 1.500 triángulos en total.
  - Comprobar en la hoja de vistas que la silueta de cada trozo se reconoce (guarda y empuñadura en uno; campo con el
    emblema en el escudo).
- **Sin animaciones.**
- **Sonido:** no cambia; los pasos de madera del puente siguen igual.
- **Paleta:** `docs/biblia_arte.md`. Nada nuevo llega al blanco: el máximo de albedo del decorado es ≤ 0,75 por canal
  (lo blanco es la esperanza).

## Plan de implementación

1. **Pergamino fuera y aviso al alzarse.**
   - Cambios en `TutorialInicio`, `TutorialCombate`, `MapaTutorial`, textos y las pruebas `tutorial_inicio` y
     `tutorial_combate1`.
   - Primero la prueba: el aviso sale al alzarse y se va al primer ataque; no hay pergamino.
2. **Madera y troncos.**
   - Tipo 5 en `escenario.gdshader` y madera con veta en toda la madera de `DecoradoTutorial`, carro incluido.
   - `tutorial_decorado` comprueba que toda pieza de madera usa `escenario.gdshader` (tipo 2 o 5).
   - Capturas.
3. **Tiendas.** 4 nuevas en `OBJETOS`; tiendas en pie.
   - Prueba unitaria: separación y dentro de lo transitable.
   - `tutorial_recorrido` en verde.
4. **Armas rotas.**
   - Script de Blender, `.glb`, hoja de vistas, copia e importación; `DecoradoTutorial.armas_rotas` con los
     fragmentos.
   - `tutorial_decorado` comprueba que salen del `.glb` y que el juego de ② está entero.
5. **Suelo y surcos.** Sombreador del suelo, esparcido y surcos.
   - `tutorial_rendimiento` ≥ 60 fps con ventana.
6. **Árboles.** `copa.gdshader` y corteza en los troncos.
7. **Puente.** Pieza visual nueva; la colisión no cambia (`tutorial_limites` y `tutorial_recorrido` en verde).
8. **Ruinas.** Pilares y arco de piedra con musgo; losas con musgo, grietas y huecos.
9. **Verificación final.**
   - Capturas por beat (`tutorial_recorrido --capturas` en `arte/previews/tutorial/mejora/`) y fps.
   - Docs, `pruebas.bat` en verde y SPEC `implementada`.

## Criterios de aceptación

- [x] **CA1** — No hay pergamino. Al alzarse el esqueleto del claro sale «{atacar} Atacar», que se va al primer
  ataque y no vuelve a salir tras reaparecer. · *Cómo se comprueba:* guiones `tutorial_combate1` y `tutorial_inicio`.
  · ✔ `tutorial_combate1` (sale en cuanto está de pie, no antes; se va al primer golpe; no vuelve) + `tutorial_inicio`
- [x] **CA2** — El poste con su farol sigue en su sitio, con su luz. · *Cómo se comprueba:* `tutorial_atmosfera`
  (5 luces cálidas) + `tutorial_decorado`. · ✔ `tutorial_atmosfera` (5 luces cálidas, `FarolSendero`) + `tutorial_decorado`
- [x] **CA3** — Toda la madera del decorado (carro, troncos, puente, tiendas, cajas, armero, postes, asta, antorcha)
  usa el sombreador de escenario en madera o tronco, y ninguna pieza de madera usa `liso`. · *Cómo se comprueba:*
  `tutorial_decorado`. · ✔ `tutorial_decorado · _madera` (≥ 20 piezas, ninguna lisa); con el sombreador de madera propio
  (`madera_decorado.gdshader`), no `escenario.gdshader`: ver «Historial»
- [x] **CA4** — Los asientos tienen corteza en el costado y anillos en las testas. · *Cómo se comprueba:* captura de
  cerca + Álvaro. · Lo automático ✔ (`tutorial_decorado · _madera`: modo tronco); captura `arte/previews/tutorial/mejora/03_hoguera_troncos.png`; ✔ validado por Álvaro (2026-12-10)
- [x] **CA5** — Hay 7 tiendas, todas a ≥ 1 m de otros objetos y dentro de lo transitable, y el recorrido sigue
  pasando. · *Cómo se comprueba:* `prueba_mapa_tutorial` + `tutorial_recorrido`. · ✔ `prueba_mapa_tutorial · tiendas`
  (centro a ≤ 0,6 m fuera del borde: ver «Historial») + `tutorial_recorrido` + `tutorial_decorado` (2 en pie)
- [x] **CA6** — Las armas rotas son fragmentos de la espada y el escudo del caballero (del `.glb` nuevo), 7 grupos
  apagados. El juego de ② está entero y brilla. · *Cómo se comprueba:* `tutorial_decorado` + hoja de vistas
  `arte/previews/armas_rotas/` + Álvaro. · Lo automático ✔ (`tutorial_decorado · _fragmentos`, `tutorial_inicio`); vistas
  `arte/previews/armas_rotas/armas_rotas_arriba.png` y captura `mejora/04_armas_rotas.png`; ✔ validado por Álvaro (2026-12-10)
- [x] **CA7** — El suelo tiene grano, tonos y relieve, y hay piedrecitas, hojas y matas esparcidas; ninguna sobre
  losas, agua o puente, ni a < 0,3 m de un objeto con colisión. · *Cómo se comprueba:* `tutorial_decorado` (posiciones
  del esparcido, que `NivelTutorial` guarda aparte como hace con `copas`: sin ventana, el MultiMesh no se lee) +
  capturas + Álvaro. · Lo automático ✔ (`tutorial_decorado · _esparcido`); capturas `mejora/01`, `06`, `07`; ✔ validado por Álvaro (2026-12-10)
- [x] **CA8** — Los árboles dejan de verse como plástico: relieve de follaje, degradado y sin brillo. · *Cómo se
  comprueba:* capturas + Álvaro. · Captura `mejora/07_bosque.png` (+ `tutorial_decorado · _arboles`); ✔ validado por Álvaro (2026-12-10)
- [x] **CA9** — Ante el carro hay dos surcos de derrape que acaban en él. · *Cómo se comprueba:* `tutorial_decorado`
  (existen y acaban a < 0,5 m de la caja del carro) + captura. · ✔ `prueba_mapa_tutorial · surcos` + `tutorial_decorado`
  + `arte/previews/tutorial/mejora/05_carro_surcos.png`
- [x] **CA10** — El puente se ve de tablones con rendijas, vigas, postes y cuerdas, y el caballero lo cruza igual que
  antes. · *Cómo se comprueba:* `tutorial_limites` + `tutorial_recorrido` + `tutorial_atmosfera` (pasos de madera) +
  captura. · ✔ `tutorial_limites`, `tutorial_recorrido`, `tutorial_atmosfera` + `tutorial_decorado · _puente` (cara de
  arriba a ±1 cm) + `arte/previews/tutorial/mejora/08_puente.png`
- [x] **CA11** — Pilares y arco con piedra vieja y musgo; losas con musgo en las juntas, grietas y huecos. · *Cómo se
  comprueba:* captura + Álvaro. · Capturas `mejora/09_ruinas_suelo.png` y `10_ruinas_pilares.png` (+ `prueba_mapa_tutorial ·
  losas`, `tutorial_decorado · _ruinas`); ✔ validado por Álvaro (2026-12-10)
- [x] **CA12** — Nada nuevo llega al blanco ni brilla: albedo ≤ 0,75 por canal y sin emisión en lo nuevo. · *Cómo se
  comprueba:* `tutorial_decorado`. · ✔ `tutorial_decorado · _sin_blanco` + `_materiales` (solo brillan las brasas)
- [x] **CA13** — ≥ 60 fps a 1080p en el campamento y en Z4. · *Cómo se comprueba:* `tutorial_rendimiento` con ventana
  (en este PC) + Álvaro en el suyo. · Medido aquí: 168 fps en el campamento y 180 en las ruinas a 1920×1080; ✔ Álvaro en su PC (2026-12-10)
- [x] **CA14** — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo se comprueba:* `pruebas.bat`. · ✔ 0 fallos (163 s)

## Pruebas

- **`tutorial_combate1`:** al alzarse, el aviso de atacar sale; al primer ataque se va; tras salir del claro y volver,
  no vuelve si ya se atacó.
  - Se rompe: no dar el aviso; no quitarlo al atacar.
- **`tutorial_inicio`:** sin el bloque del pergamino; comprueba que no existe ningún nodo `Pergamino` ni el
  interactuable `tut_leer`.
  - Se rompe: volver a crear el rollo.
- **`tutorial_decorado`** (se amplía):
  - madera con el sombreador de escenario (tipo 2 o 5); 7 tiendas;
  - fragmentos del `.glb`, con el juego de ② entero;
  - esparcido fuera de losas, agua, puente y objetos; surcos junto al carro;
  - albedo ≤ 0,75 y nada nuevo con emisión.
  - Se rompe: una pieza de madera con `liso`; armas rotas por código; una piedrecita sobre el puente; un surco lejos;
    un color blanco.
- **`prueba_mapa_tutorial`:** separación de las tiendas y dentro de lo transitable; `SURCOS` sobre lo transitable y
  acabando en el carro.
  - Se rompe: poner una tienda encima de un cuerpo.
- **`prueba_textos`:** sin claves del pergamino colgando.
- **`tutorial_rendimiento`:** con ventana, ≥ 60 fps.

## Riesgos

- **El esparcido y el relieve pueden costar fps.** Mitigación: sin sombras propias, densidades ajustables y medida en
  el paso 5.
- **El tipo 5 en `escenario.gdshader` podría alterar la demo** si se toca código común. Mitigación: rama aparte en el
  sombreador; capturas de la demo (`reinicio` con capturas) antes y después.
- **Cortar en Blender la espada y el escudo** depende de poder importar sus piezas desde el script del caballero sin
  construir todo el muñeco. Si no se puede limpiamente, se construye el caballero y se extraen esas mallas.
- **El tablero visual del puente** debe coincidir con la colisión al centímetro. Si no, el caballero parece flotar o
  hundirse.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — **implementada**. Batería en verde; 168 / 180 fps a 1080p (campamento / ruinas). Desviaciones:
  - madera con un sombreador propio, `madera_decorado.gdshader` (veta por pieza; tablas o tronco con corteza y
    anillos), no los tipos 2 y 5 de `escenario.gdshader`: la veta del tipo 2 va en horizontal del mundo y se rompía en
    piezas tumbadas, y así el sombreador de la demo no se toca (CA3 se lee «sombreador de madera»);
  - tiendas: el centro a ≤ 0,6 m fuera de lo transitable, no dentro (las del borde se meten en el bosque a propósito);
  - tablones desnivelados ±0,9 cm, no ±1,5: así la cara de arriba cumple el ±1 cm de la colisión;
  - surcos en el sombreador del suelo (10 tramos como uniform), no con `Decal`;
  - relieve del suelo torciendo la normal en el mundo (la malla del terreno no trae tangentes para `NORMAL_MAP`);
  - en el esparcido, el centro del camino empieza a 0,9 m (no a 1,0), por el error de la distancia interpolada;
    matas también en los huecos de las losas que faltan;
  - el carro gana herrajes de hierro (bujes y cantoneras), que pedía el punto 7;
  - de paso: `Sonidos.salir` espera a que el hilo de audio suelte los bucles de ambiente (fuga intermitente de 20
    objetos al cerrar) y `tutorial_atmosfera` lee el color nuevo del carro.
  Álvaro validó CA4, CA6, CA7, CA8, CA11 y CA13 (en su PC) el 2026-12-10: todos los criterios cumplidos.
- 2026-12-10 — aprobada por Álvaro.

- 2026-12-10 — creada a partir de la revisión de Álvaro del tutorial terminado (`tutorial-v1`). Decisiones de Álvaro:
  aviso de atacar al alzarse, poste con farol conservado, armas rotas cortadas en Blender, esparcido en el suelo,
  madera en todo el decorado, 7 tiendas, ruinas con losas dañadas.
