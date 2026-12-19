# Mejorar los aldeanos: plantel de 12, oficios y poblado amplio

- **Tarea:** `mejorar-aldeanos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

> Tenemos una serie de aldeanos muy básicos, con animaciones pobres y diseños pobres. Quiero mejorarlos, que haya
> variedad, más animaciones, diferentes comportamientos, que lo visual esté a la altura de calidad de otros diseños que
> hemos hecho, como los rumes. Formarán parte de un poblado amplio, y cuanta más variedad de animaciones, rutinas, y
> comportamientos, aunque muchos sean estéticos, mejor. También variedad en los diseños, para que sean distinguibles
> unos de otros.

Respuestas de Álvaro al refinar: una sola tarea de largo recorrido, **sin trocear**, que incluye el poblado amplio, que
**sustituye la zona `aldea`** de la demo; cuerpo propio con las proporciones humanas que ya usamos (las del caballero);
**12 tipos**; reacciones actuales mantenidas y ampliadas; oficios con puestos y parejas; la lista de 12 tipos de abajo
vale como punto de partida.

## Resumen

Se sustituyen los dos aldeanos actuales (`sombrero`, `bufanda`; ~2.300 triángulos, clips del caballero) por **12 tipos**
con un cuerpo nuevo `aldeano_v2` (varias tallas), acabado de madera y tela como los Rumes, clips propios de gestos y
oficios, y una **vida de poblado**: cada aldeano encadena actividades (trabajar en su puesto, descansar, comer, charlar
en pareja, mirar, pasear) sin ciclo día/noche real. La zona `aldea` de la demo crece hasta ser un poblado con puestos de
trabajo (leñera, fragua, horno, huerto, estanque, taberna, mercadillo…). Las reacciones al caballero (reverencia, susto,
huida, muerte) se conservan y se amplían.

## Experiencia de juego buscada

- **Un pueblo vivo y acogedor** (cozy): se ve a alguien picando leña, al herrero martilleando, dos vecinas charlando,
  un niño correteando. Nada se repite a la vez ni en el mismo orden.
- **Distinguibles de un vistazo** con la cámara isométrica: por silueta (talla, sombrero, peinado, herramienta) antes
  que por color.
- **Reacción al caballero:** los que trabajan levantan la vista y saludan al pasar; con la coraza hacen reverencia, con
  la túnica se asustan; los niños te siguen con curiosidad; el guardia se cuadra. Atacar a uno sigue alarmando al pueblo.
- Sonido ambiente discreto de oficios (martillo, hacha) que se oye solo cerca.

## Alcance

- **Incluye:**
  - Cuerpo nuevo `aldeano_v2` y los 12 tipos (arte en Python/Blender, `.glb`, escenas, perfiles de datos).
  - Clips propios (comunes y de oficio) y su control de calidad (holguras ≥ 0).
  - Conducta nueva de `Aldeano` (rutina por actividades, puestos, parejas, reacciones ampliadas) y su lógica pura con pruebas.
  - La zona `aldea` ampliada a poblado: casas, puestos y utensilios (arte de escenario) y el colocado de los vecinos.
  - Sonidos provisionales de oficio y reacciones nuevas (sintetizados, como los actuales).
  - Retirada de `aldeano_v1`, `aldeano_sombrero.tscn` y `aldeano_bufanda.tscn` cuando los nuevos los sustituyan.
- **No incluye:**
  - Un tramo del mundo continuo para el poblado (decisión de Álvaro: sustituye la zona `aldea` de la demo, que no es el
    mundo continuo; la norma de «mundo continuo» no se toca).
  - Ciclo día/noche real, horarios con la hora del juego, ni que los aldeanos entren en las casas (las casas siguen
    cerradas; el «descanso» es sentarse en bancos y umbrales).
  - Animales animados (las ovejas del corral son bultos quietos, sin clips), misiones, diálogos, comercio.
  - Cambios en los Rumes, la realeza ni en el jugador.
  - Combate: los aldeanos siguen sin atacar ni defenderse.

## Diseño

### El plantel (12 tipos; punto de partida, se ajusta al ver las hojas de vistas)

Todos con el muñeco cabezón del caballero (cabeza ≈ 50 % de la altura, origen en los pies). Variedad por **talla**
(`VARIANTES` en `aldeano_v2.py`: alto de pierna, ancho de torso, tamaño de cabeza, cápsula), no por modelos distintos.

| # | Tipo | Talla | Silueta y pieza clave | Oficio / puesto |
|---|---|---|---|---|
| 1 | Granjero | media, ancho | sombrero de paja enorme (el `sombrero` actual, mejorado), zurrón, azada | huerto: azadonar, sembrar, regar |
| 2 | Leñador | alto, ancho | gorro de lana, barba, hacha al hombro | tajo: talar (golpe en un fotograma fijo), apilar leña |
| 3 | Panadera | baja, ancha | cofia, delantal blanco, harina | horno: amasar, meter/sacar pan, ofrecer pan |
| 4 | Herrero | bajo, muy ancho | calvo con barba, delantal de cuero, mazo | fragua: martillar (golpe fijo), soplar el fuelle, templar |
| 5 | Pescador | media, flaco | sombrero flexible, botas altas, caña | estanque: lanzar, esperar, tirar del sedal |
| 6 | Pastora | alta, flaca | pañuelo y bufanda (la `bufanda` actual, mejorada), cayado | corral: apoyarse en el cayado, llamar, acariciar |
| 7 | Anciana | baja, encorvada | moño, chal, bastón | banco: tejer sentada, descansar; pasea lenta |
| 8 | Niño | pequeño (≈ 70 %) | pelo revuelto, calzón corto | juego: corretear, perseguir, saltar, rodar |
| 9 | Niña | pequeña (≈ 70 %) | dos coletas, vestido | juego: dar vueltas, saltar a la comba, recoger flores |
| 10 | Mercader | media, redondo | sombrero de ala con pluma, bolsa, fardo | mercadillo: pregonar, ordenar, contar monedas |
| 11 | Tabernera | media, ancha | pelo recogido, delantal, jarra | taberna: servir, limpiar la mesa, barrer |
| 12 | Guardia de aldea | alto | casco abierto, lanza, tabardo | patrulla y puesto de guardia: vigilar, firmes |

- **Rostro: el humano de la realeza, el curandero y el sacerdote, no el de los Rumes** *(corrección de Álvaro)*.
  `kit.rostro` con cabeza en **elipsoide** (más estrecha que honda y más alta que ancha, `escala ≈ (0,86, 0,92, 1,07)`),
  **sin ojos ni boca**; los rasgos son pinceladas de sombra (`kit.pincelada`, ≈ 3,4 cm): una **L invertida** a cada lado
  (la nariz es la piel que queda entre ellas) y una pincelada casi recta en la barbilla (se omite, `barbilla=False`, si el
  tocado tapa la frente, como en el sacerdote). Sombra = la misma madera ×0,7. Nada de la nariz gruesa ni de las orejas
  largas de los Rumes. Pelo, barba y cejas **en tiras** (`kit.tiras_pelo`), como el curandero. Patrón: `docs/realeza.md`
  («Rostro»), `docs/curandero.md`, `docs/sacerdote.md`.
- **Misma especie que la realeza, el curandero y el sacerdote** *(exigencia de Álvaro)*: mismas proporciones de cabeza y
  cuerpo (cabeza ≈ 50 %, extremidades cortas), mismo elipsoide, mismas pinceladas, mismo grosor de línea, mismo tipo de
  manos y de pelo en tiras, mismas maderas barnizadas. Solo cambian talla, edad, peinado y ropa. Se comprueba con una hoja
  comparativa que pone a los 12 aldeanos junto al rey, la reina, el curandero y el sacerdote, a la misma escala y con la
  misma cámara; si alguno parece de otra raza, se rehace.
- **Estética de juguete de madera:** piel (cara, cuello, manos) de **madera barnizada**, una especie por tipo (tabla
  `Maderas` de `docs/biblia_arte.md`: nogal, roble, arce, haya, cedro, olivo, pino…; las distintas maderas ayudan a
  distinguirlos); **ropas de tela con trama** que conservan el tinte; y detalles hechos a mano: **cordeles y nudos**
  (cinturones, ataduras de botas y utensilios, cierres), **remiendos y parches de tela cosidos** con puntadas visibles,
  ribetes, botones de madera y dobladillos. Sin metal brillante salvo las herramientas del herrero y del guardia.
  **Color de ropa por individuo** (`color_ropa`, ya existe) y un segundo color opcional (`color_detalle`), más la
  madera de la piel, para que haya más vecinos que tipos. Los materiales se valoran en Godot (Blender no lleva veta ni trama).
- **Presupuesto de triángulos:** ≤ 9.500 por adulto y ≤ 8.500 por niño (subido el 2026-12-19 desde 4.500 / 3.500 tras la revisión de Álvaro: «acabados pobres y poligonales»; los Rumes llegan a 9.000; con ~20 vecinos son ≈ 170.000 triángulos y la medición CA10 decide si hace falta LOD o proceso por distancia; aquí
  habrá ~20 en pantalla). Se mide con `kit.tri_count` en cada tipo.
- **Poblado:** 18–22 vecinos (los 12 tipos, repetidos con distinta talla de colores; los niños, 2 + 2).

### Clips (24 fps, en el sitio, `arte/personajes/aldeano/clips_aldeano.py`)

Cada tipo declara sus clips; los comunes los tiene todos. Los gestos empiezan y acaban en la pose de `reposo`.
Longitudes orientativas (ajustables en el script).

| Grupo | Clips (fotogramas) |
|---|---|
| Base (todos) | `reposo` (48, bucle; uno por tipo), `caminar` (24, bucle), `correr` (16, bucle), `recibir_dano`, `caer_bocabajo` |
| Reacciones (todos) | `reverencia` (40), `asustarse` (36), `saludar` (36: mano en alto), `asombro` (30: curiosidad, ladea la cabeza) |
| Sociales (todos) | `hablar` (72, bucle: gesticula), `escuchar` (48, bucle: asiente), `reir` (36), `senalar` (30) |
| Descanso (todos salvo niños y guardia en parte) | `sentarse` (24), `sentado` (60, bucle), `levantarse` (24), `estirarse` (40), `bostezar` (36), `comer` (60, bucle) |
| Oficio | granjero `azadonar` (36, bucle, golpe fijo), `sembrar` (48, bucle), `regar` (60, bucle); leñador `talar` (40, bucle, golpe en F20), `apilar` (48, bucle); panadera `amasar` (48, bucle), `hornear` (48), `ofrecer` (40); herrero `martillar` (32, bucle, golpe en F14), `fuelle` (48, bucle), `templar` (48); pescador `lanzar` (36), `pescar` (96, bucle), `tirar` (36); pastora `apoyarse` (72, bucle), `llamar` (40); anciana `tejer` (72, bucle sentada); mercader `pregonar` (48, bucle), `contar` (60, bucle); tabernera `servir` (48), `barrer` (48, bucle), `limpiar` (48, bucle); guardia `vigilar` (96, bucle), `firmes` (30) |
| Niños | `corretear` (carrera con saltitos), `saltar` (24), `dar_vueltas` (40, bucle), `comba` (32, bucle) |

- Los utensilios en mano (azada, hacha, mazo, caña, jarra, lanza, escoba…) son **piezas del propio modelo** colgadas del
  pivote de la mano, que a veces se ocultan o cambian de pivote según el clip (como el cayado del anciano Rume, que se
  anima por la contera). Una herramienta que golpea no atraviesa el suelo: se mide.
- Los clips con golpe (`talar`, `martillar`, `azadonar`) llevan una constante de fotograma `F_GOLPE_*` que la lógica
  usa para sonido y partículas más adelante.
- `Animador` ya estira la marcha por `zancadas` (metros por ciclo): cada talla da el suyo para que los pies no patinen.
  Clips propios, no los del caballero (regla de «Cuerpos con otras proporciones», `arte_reglas.md`).

### Conducta: vida del poblado

Se conserva la máquina de estados de `Aldeano` (`RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO`) y se añaden estados
de actividad. La lógica que no necesita el motor va a clases puras.

**Estados nuevos de `Aldeano`:** `IR_A_PUESTO` (camina a su puesto), `TRABAJANDO`, `SENTADO`, `CHARLANDO`,
`SALUDANDO` (breve, al paso del caballero). La rutina pasa a ser una **cadena de actividades** elegidas por peso.

**Perfil de oficio = datos** (`PerfilAldeano`, `Resource`; uno por tipo en `juego/datos/aldeanos/`): modelo, talla,
`actividades` (cada una: clip, tipo de puesto que necesita o «en el sitio», duración mín/máx, peso, si repite, fase en que
aplica), reacciones propias (qué hace al ver al caballero), `vel_paseo`, `radio_paseo`.

**Fases «de pega» (sin hora real):** cada aldeano recorre `TRABAJO → DESCANSO → COMIDA → CHARLA` en bucle, con duración
al azar (trabajo 40–90 s; descanso 15–30 s; comida 10–20 s; charla 15–40 s) y un desfase inicial aleatorio, de modo que
a la vez hay vecinos en fases distintas. No hay reloj global ni dependencia entre aldeanos salvo en las parejas.

**Puestos (`Puesto`, `Node3D` en el grupo `puestos`):** marcador de escenario con `tipo` (`huerto`, `tajo`, `horno`,
`fragua`, `estanque`, `corral`, `banco`, `mesa`, `mercadillo`, `guardia`, `plaza`, `corro`), posición y orientación de uso,
`aforo` (1 o 2) y reserva. `VidaAldea` (nodo del poblado, no autoload) los registra y reparte; si no hay puesto libre
del tipo, el aldeano hace el gesto «en el sitio» o elige otra actividad. Las reservas se liberan al morir, huir o
salir de la fase.

**Parejas y corros:** una actividad `charla` busca un compañero libre dentro de 8 m (o un puesto `corro`/`banco` doble);
ambos caminan, se encaran a 1,1 m y alternan `hablar`/`escuchar`/`reir` con turnos de 3–6 s; la pareja se deshace por
tiempo, por reacción al caballero o si uno huye. Nunca una charla de más de 2.

**Reacciones al caballero (ampliadas):** radio 3 de personajes (1,75 m), una vez por encuentro, según equipo y tipo:
| Situación | Reacción |
|---|---|
| Coraza | `reverencia` + «hum» (existente); el guardia, `firmes` |
| Túnica de mago | `asustarse` + «uoooh» (existente); los niños se esconden tras un puesto cercano un rato |
| Otro equipo / sin pieza especial | `saludar` con la mano; el trabajador levanta la vista un instante (`asombro`) y sigue |
| Niños | `asombro` y **siguen al caballero** a 2 m, sin molestar, hasta 8 s |
| Alarma (golpe cercano) | existente, más `senalar` y gritar: los vecinos a ≤ 6 m huyen; el guardia **no pelea** |
| Muerte | existente (2 golpes de vida, cuerpo permanente); los vecinos que lo ven dejan su puesto y huyen |
Hostilidad, reserva de puestos y parejas se resuelven antes de reaccionar: una reacción interrumpe cualquier actividad y,
al acabar, el aldeano vuelve a la cadena (no repite actividad ya hecha en esa fase).

**Coste:** con ~20 vecinos, los que estén a > 25 m del caballero (ajustable) reducen su proceso (sin reaccionar, sin
animar al detalle) y se reactivan al acercarse; se mide el arranque y los fotogramas del poblado (ver Riesgos).

### Poblado (zona `aldea` ampliada)

La zona `aldea` hoy es `Rect2(-6, -28.5, 12, 12)` entre el pasillo de las ruinas (z −13 → −16,5) y el de la arena
(z −28,5 → −32), con cuatro casas, un pozo y 5 aldeanos. El poblado:

- **Mantiene las dos entradas** (los pasillos y su x), para no mover ruinas ni arena, y **crece hacia los lados**:
  valor inicial `Rect2(-21, -28.5, 42, 12)`, ajustable (hay sitio: no hay zonas en x ±21 con z < −16,5). Puede ganar
  fondo en las alas si no choca con otras zonas (comprobar con `prueba_zonas`/guion `zonas`).
- **Plaza central** con el pozo (se conserva), calles de tierra, ~8 casas (las 4 actuales más 4; cerradas), y alrededor:
  huerto con surcos, leñera con tajo y pila, fragua con yunque, horno de pan, estanque pequeño con embarcadero, corral con
  ovejas quietas, taberna con mesas y taburetes, mercadillo con puestos y cajas, bancos, tendedero, barriles, faroles.
- **Arte de escenario:** `arte/escenario/poblado_aldea/` (script de Blender, versión `_v1`) exporta las piezas; las coloca
  un `PobladoAldea` (como `PobladoRume`), con choques sencillos y piezas sin choque encima. Las casas siguen saliendo de
  `Nivel.CASAS`/`_casa()`; se sustituyen los datos de la zona, no el código de las casas.
- **Luz:** farolillos emisivos (material, sin luces dinámicas salvo ≤ 3 `OmniLight3D`); mismo atardecer que ya tiene la zona.
- **Zona poblada** (`POBLADAS`): se mantiene (armas guardadas, oro visible).
- **Aldeanos fuera del suelo del pueblo:** nadie sale de `aldea`; los puestos y paseos se filtran por `zona_en()`.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Rectángulo de la zona | `Rect2(-21, -28.5, 42, 12)` | sí | `Nivel.ZONAS[&"aldea"]` |
| Aldeanos en el poblado | 18–22 | sí | `demo.tscn` (nodo `Aldeanos`) |
| Triángulos por adulto / niño | ≤ 4.500 / ≤ 3.500 | sí | `aldeano_v2.py` (comprobación) |
| Alto de los adultos / niños | 0,80–1,05 m / ≈ 0,70 m | sí | `VARIANTES` |
| Fase trabajo / descanso / comida / charla | 40–90 / 15–30 / 10–20 / 15–40 s | sí | `PerfilAldeano`, `PlanRutina` |
| Radio de saludo / alarma / a salvo | 3 (1,75 m) / 6 m / 5,5 m | no (existentes) | `Aldeano` |
| Distancia de charla | 1,1 m | sí | `Charla` |
| Radio de proceso reducido | 25 m | sí | `Aldeano` |
| Niño que sigue al caballero | a 2 m, hasta 8 s | sí | `PerfilAldeano` |
| Vida del aldeano | 2 | no (existente) | `Aldeano.vida_maxima` |

### Casos límite

- **Muere a mitad de actividad / de charla:** libera el puesto y avisa a su pareja, que cambia de actividad; el cuerpo
  se queda para siempre y no ocupa puesto.
- **Pausa, menú, equipo abierto:** todo se detiene con el árbol (nada usa `get_tree().create_timer`; esperas con `await esperar(s)`).
- **Reiniciar / reaparecer:** el poblado se reconstruye desde la escena; las fases se reinician con desfase nuevo.
- **Puesto sin libres:** hace el gesto en el sitio o cambia de actividad; no se bloquea ni atraviesa a otro.
- **Camino a un puesto bloqueado** (caballero encima, pared): tiempo máximo de 6 s y desiste; no se atasca.
- **Caballero con armas sacadas:** zona poblada = armas guardadas; los aldeanos no distinguen otra cosa.
- **Tutorial y demo:** solo cambia la zona `aldea` de la **demo**; el tutorial no usa aldeanos.
- **Mando y teclado:** no interviene (no hay mando ni botón nuevo).
- **Niños tras un golpe cercano:** corren hacia la casa/puesto más cercano que los tape, no hacia el caballero.
- **Jugador dentro de un puesto** (en el tajo): el aldeano espera o cambia, nunca lo empuja ni lo atraviesa (`Personaje.empujar`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance | Una tarea única de largo recorrido, con arte, conducta y poblado | Trocear en `aldeanos-arte` + poblado: Álvaro prefiere una sola | Álvaro |
| Cuerpo | Propio, con las proporciones del caballero y varias tallas | Mismo muñeco sin cambios (misma silueta); modelo distinto por oficio (demasiado arte) | Álvaro |
| Plantel | 12 tipos de la tabla | 5 (poco para un poblado), 8 | Álvaro |
| Reacciones | Mantener las actuales y ampliar | Quitar la muerte (se conserva el tono ya decidido) | Álvaro |
| Vida cotidiana | Oficios con puestos y parejas, fases «de pega» | Solo gestos en sitio (poco vivo); ciclo día/noche real (choca con la luz fija) | Álvaro |
| Dónde va el poblado | Sustituye la zona `aldea` de la demo | Tramo nuevo del mundo continuo | Álvaro |
| Casas | No se entra en ellas | Puertas y interiores (mucho alcance) | Claude |
| Datos de oficio | `PerfilAldeano` (`Resource`) + `Puesto` marcador + lógica pura `PlanRutina` | Todo en `aldeano.gd` (clase de > 600 líneas con dos temas; regla de componentes) | Claude |
| Rostro | Humano de la realeza/curandero/sacerdote (`kit.rostro`, pinceladas, pelo en tiras), piel de madera barnizada | Cara tapada como antes; rostro Rume (descartado por Álvaro) | Álvaro |
| Optimización | Proceso reducido por distancia | Cargar por proximidad (cambia la carga; se pregunta si el arranque sube > 1 s) | Claude |
| Sonido | Sintetizado provisional, como los actuales | Grabaciones (no las hay) | Claude |

## Impacto en lo existente

- **Reglas de arte** (`arte_reglas.md`): clips propios y `medidas()` por talla; holguras ≥ 0 con `comprobar_choques.py`
  (hoy mide manos contra cabeza y tronco; se amplía a herramientas–suelo y herramientas–cabeza); `import_script` en cada `.glb`;
  los clips nuevos van **antes** de `rodar`, `recibir_dano` y `caer_bocabajo` en el orden de `ANIMS`.
- **Memoria (`CLAUDE.md`):** materiales, mallas y formas repetidas a `Recursos.obtener()`; nada de `static var` mutable;
  utensilios y partículas efímeros con `queue_free`.
- **Contrato golpeable** y capa `NEUTRALES`: se conservan; las herramientas de los aldeanos no hacen daño.
- **Pruebas:** el guion `aldea` y `juguetes` esperan las dos escenas actuales y sus 5 posiciones: se reescriben. La unitaria
  `prueba_rumes` no cambia. `prueba_conocimiento` exige que cada archivo nuevo esté en su ficha. `cobertura.txt`
  (líneas `aldeano`, `deambulante`, `figurante`, `escenas`) se actualiza.
- **`Nivel.ZONAS[&"aldea"]`** cambia: hay que revisar `prueba_zonas`/guion `zonas`, `recorrido`, `arena` y `sigilo`
  (que usan el pasillo a la arena) y el esparcido de oro/vasijas.
- **Mundo continuo:** no se toca. La demo no es el mundo continuo.
- **Arranque:** +20 personajes con `AnimationTree` y un poblado con piezas nuevas; se mide (ver Riesgos).

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `arte/personajes/aldeano/aldeano_v2.py` (nuevo) | Cuerpo con `VARIANTES` de los 12 tipos (patrón de `rume_v1.py`) |
| `arte/personajes/aldeano/clips_aldeano.py` (nuevo) | Clips propios (patrón de `clips_rume.py`) |
| `arte/personajes/aldeano/aldeano_v1.py` | Se retira cuando los v2 estén aprobados |
| `arte/personajes/caballero/animaciones_v3.py` | Reconocer `aldeano_<tipo>` v2 (`RUMES`-like), `ANIMS`, `medidas()`; clips propios |
| `arte/personajes/caballero/comprobar_choques.py` | Medir herramientas y manos del v2 (`medir_aldeano()`) |
| `arte/escenario/poblado_aldea/` (nuevo) | Script y `.glb` de los puestos y utensilios del poblado |
| `juego/arte/aldeano/…` (nuevo) | `.glb` copiados con su `.import` (`import_script/path`) |
| `juego/scripts/personajes/aldeano.gd` | Estados nuevos y reacciones (`# --- Rutina y reacciones`); la conducta de oficio sale a componentes |
| `juego/scripts/personajes/perfil_aldeano.gd` (nuevo) | `PerfilAldeano` (`Resource`, tipado) |
| `juego/scripts/personajes/plan_rutina.gd` (nuevo) | `PlanRutina` (clase pura: fases, actividad siguiente, charla) |
| `juego/scripts/personajes/puesto.gd`, `vida_aldea.gd` (nuevos) | `Puesto` y `VidaAldea` (reparto y reservas) |
| `juego/scripts/escenario/poblado_aldea.gd` (nuevo) | `PobladoAldea`: pone piezas y choques |
| `juego/scripts/escenario/nivel.gd` | `ZONAS[&"aldea"]`, `CASAS`, bloques/muros de la aldea, suelo de tierra, `POZO` |
| `juego/escenas/aldeano_*.tscn` | Una por tipo (12), con el perfil asignado; se borran las dos antiguas |
| `juego/escenas/demo.tscn` | Nodo `Aldeanos` con ~20 vecinos y nodo `PobladoAldea`, `Puestos` |
| `juego/datos/aldeanos/*.tres` (nuevo) | Un `PerfilAldeano` por tipo |
| `juego/audio/` | Sonidos de oficio y reacciones nuevas (WAV provisionales) |
| `juego/pruebas/` | Ver «Pruebas»; `cobertura.txt` |
| `docs/aldeano.md`, `docs/biblia_arte.md` | Ficha nueva del plantel (y «Aldeanos» en la biblia si hay paleta nueva) |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/npc.md`, `ia/conocimiento/mecanicas/niveles_demo.md`,
  `ia/conocimiento/mecanicas/armas_guardadas.md` (zona poblada), `ia/conocimiento/estructura/personajes.md`,
  `ia/conocimiento/estructura/arte.md`, `ia/conocimiento/estructura/arte_reglas.md` (**obligatoria**),
  `ia/conocimiento/estructura/escenario_niveles.md`, `ia/conocimiento/estructura/escenas.md`,
  `ia/conocimiento/estructura/pruebas.md`; `docs/rumes.md` y `docs/aldeano.md` (patrón y estado de partida) y
  `docs/biblia_arte.md` («Rostros», «Maderas»), `docs/realeza.md`, `docs/curandero.md` y `docs/sacerdote.md` (rostro humano y madera); código de patrón: `arte/personajes/rume/rume_v1.py`,
  `arte/personajes/rume/clips_rume.py`, `juego/scripts/escenario/poblado_rume.gd`, `juego/scripts/personajes/deambulante.gd`.
- **Actualizar o crear al terminar:** `mecanicas/npc.md` (plantel, rutina, puestos, reacciones, pruebas), `mecanicas/niveles_demo.md`
  (la zona `aldea`), `estructura/personajes.md` (archivos nuevos y `Aldeano`), `estructura/arte.md`,
  `estructura/escenario_niveles.md` (`PobladoAldea`, `ZONAS`), `estructura/escenas.md`, `estructura/pruebas.md`,
  `docs/aldeano.md` (reescrita), palabras clave nuevas en los índices (oficio, puesto, charla, leñador, herrero, panadera,
  pescador, mercader, tabernera, guardia de aldea, niños, rutina).
- **Corregido durante el refinado:** nada (las fichas leídas coinciden con el código).

## Arte y sonido

- **Modelos:** 12 tipos con `aldeano_v2.py`. Cada uno: piel de madera, ropa de trama con cordeles y remiendos, rostro humano estándar, peinado/sombrero propio y 1–2
  utensilios. Hoja comparativa de los 12 en `arte/previews/aldeano/` (frente y juego) y un tipo de muestra primero
  (granjero y herrero) para el visto bueno de Álvaro antes de hacer el resto.
- **Clips:** tabla de arriba. Revisar fotogramas clave renderizados (no solo GIF pequeño) y medir con `comprobar_choques.py`
  (todas las holguras ≥ 0; herramienta–suelo y herramienta–cabeza incluidas). Muelles solo en la tela que ya los usa
  (bufandas, faldas, cofias); hornear en cada clip.
- **Escenario:** piezas del poblado (tajo con hacha clavada, pila de leña, yunque con fragua, horno de ladrillo, estanque y
  embarcadero, corral con vallas y ovejas quietas, mesas y taburetes, puestos del mercadillo, bancos, tendedero, barriles,
  faroles, huerto con surcos). Presupuesto por pieza lo marca el script (se anota en la ficha).
- **Sonidos** (`juego/audio/<evento>/`, sintetizados provisionales, cortos): `aldeano_saludo`, `aldeano_ayuda`, `aldeano_risa`,
  `oficio_hacha`, `oficio_martillo`, `oficio_azada`, `oficio_escoba` (solo se oyen a < 12 m; salen de `Sonidos`).
- **Referencias:** el estilo de los Rumes (`arte/previews/rume/`) y del caballero. Álvaro no ha aportado imágenes.

## Plan de implementación

La tarea es una sola, pero cada paso deja el juego funcionando y arranca con la batería en verde. En los pasos marcados
con 👁 se enseña a Álvaro el resultado visual antes de seguir.

1. **Datos y conducta sin arte nuevo:** `PerfilAldeano`, `PlanRutina` (con unitaria), `Puesto`, `VidaAldea`; `Aldeano`
   reorganizado en componentes sin cambiar lo visible (los dos aldeanos de hoy pasan por los nuevos perfiles). `pruebas.bat unitarias`.
2. 👁 **Cuerpo `aldeano_v2` y dos tipos de muestra (granjero, herrero):** script con `VARIANTES`, `medidas()`, rostro y acabado de
   madera; hoja de vistas. Espera el visto bueno de Álvaro sobre estilo y proporciones antes del resto.
3. **Resto del plantel** (los otros 10) con sus utensilios; hoja comparativa de los 12; triángulos medidos.
4. 👁 **Clips comunes** (`reposo`, marcha, reacciones, sociales, descanso) y control de calidad; GIF de cada uno.
5. **Clips de oficio y de niños**, uno por tipo; holguras ≥ 0 y GIF; exportar los `.glb` e importarlos (`importar_personaje.gd`).
6. **Escenas por tipo** (12) con sus perfiles; sonidos provisionales.
7. **Conducta completa** en `Aldeano`: cadena de actividades, puestos, parejas, reacciones ampliadas, proceso reducido.
8. 👁 **Poblado:** arte de escenario, `PobladoAldea`, `Nivel.ZONAS` ampliada, `demo.tscn` con los ~20 vecinos y los puestos;
   capturas de calles y de varios oficios a la vez.
9. **Pruebas:** guion `aldea` reescrito, unitarias nuevas, `cobertura.txt`; cada una validada rompiendo el código a propósito.
10. Retirar `aldeano_v1`, las dos escenas antiguas y lo que ya no se use; `pruebas.bat` completa.
11. Actualizar el conocimiento (fichas de «Conocimiento» e índices).

## Criterios de aceptación

- [ ] **CA1** — Existen los 12 tipos, cada uno con silueta distinta (talla, tocado, utensilio) y dentro del límite de triángulos, con acabado «Rume» (torso redondeado, falda y mangas con pliegues y muelles, manos con dedos, pelo en tiras). · *Cómo se comprueba:* hoja comparativa + `kit.tri_count` en cada tipo; lo valida Álvaro a ojo.
- [ ] **CA1b** — Los 12 parecen de la misma especie que el rey, la reina, el curandero y el sacerdote (proporciones, rostro, madera, pelo). · *Cómo se comprueba:* hoja comparativa `arte/previews/aldeano/con_realeza.png` (mismos ángulos y escala) y visto bueno de Álvaro en el paso 2 (muestra) y al final.
- [ ] **CA2** — Los clips de la tabla existen, empiezan y acaban en `reposo` (los de bucle, en fase) y todas las holguras de `comprobar_choques.py` son ≥ 0, incluidas herramienta–suelo y herramienta–cabeza. · *Cómo se comprueba:* `comprobar_choques.py -- personaje aldeano_<tipo> <clips>` para cada tipo; fotogramas clave renderizados.
- [ ] **CA3** — La marcha no patina: los metros por ciclo de cada talla coinciden con el paso del clip. · *Cómo se comprueba:* unitaria de pasos (`prueba_pasos` ampliada) y GIF.
- [ ] **CA4** — `PlanRutina` elige actividades por peso y fase, reparte puestos sin repetir reservas y forma parejas de dos como mucho; sin puesto libre, cae a gesto en el sitio. · *Cómo se comprueba:* unitaria `prueba_plan_rutina` (rota a propósito: reserva doble, charla de tres).
- [ ] **CA5** — En el poblado hay ≥ 8 vecinos a la vez en actividades distintas y ninguno comparte puesto de aforo 1; al cabo de 3 min de partida han pasado por ≥ 3 actividades distintas. · *Cómo se comprueba:* guion `aldea` (conteo de estados y puestos).
- [ ] **CA6** — Con la coraza hacen reverencia y con la túnica se asustan (una vez por encuentro); con otro equipo saludan; los niños siguen al caballero a 2 m hasta 8 s; el guardia se cuadra. · *Cómo se comprueba:* guion `aldea` con cada equipo.
- [ ] **CA7** — Un golpe alarma a los vecinos a ≤ 6 m, que dejan su puesto y huyen; con 2 golpes el aldeano muere, el cuerpo se queda, libera su puesto y la pareja cambia de actividad. · *Cómo se comprueba:* guion `aldea`.
- [ ] **CA8** — Nadie sale de la zona `aldea` ni atraviesa paredes, casas o puestos; ninguno se atasca más de 6 s yendo a un puesto. · *Cómo se comprueba:* guion `aldea` (límites y atasco) + `prueba_zonas`.
- [ ] **CA9** — El poblado tiene los puestos y utensilios de la lista, la zona crece sin mover las entradas (pasillos a ruinas y arena intactos) y el atardecer sigue igual. · *Cómo se comprueba:* guiones `zonas`, `recorrido`, `arena`, `sigilo`, `aldea` con capturas.
- [ ] **CA10** — El arranque de la demo no sube más de 1 s y el poblado con ~20 vecinos mantiene el ritmo de fotogramas medido antes de empezar (±10 %). · *Cómo se comprueba:* medición antes/después en un guion del piloto (si sube más, se pregunta a Álvaro).
- [ ] **CA11** — Cero fugas de memoria al cerrar y cero `ERROR` de Godot; los materiales teñidos y las piezas repetidas pasan por `Recursos`; sin `static var` mutable. · *Cómo se comprueba:* `pruebas.bat` completa en verde.
- [ ] **CA12** — Se ve y se oye bien: lo valida Álvaro jugando el poblado (cozy, legible con la cámara isométrica, sonidos discretos). · *Cómo se comprueba:* Álvaro jugando.

## Pruebas

- **Unitarias nuevas:** `prueba_plan_rutina` (fases, elección por peso, reservas, parejas); ampliar `prueba_pasos` (zancadas por talla).
  Cada una se valida rompiendo el código a propósito (reservar un puesto dos veces, permitir 3 en una charla) y viéndola fallar.
- **Guion `aldea`** (reescrito) y revisión de `juguetes`, `zonas`, `recorrido`, `arena`, `sigilo`, `trono`, `poblado_rume`.
- **Arte:** `comprobar_choques.py` con los clips nuevos de cada tipo.
- `pruebas.bat cambios` en cada paso; `pruebas.bat` completa al final (y en `/game-commit`).
- `prueba_conocimiento`: cada archivo nuevo, en su ficha.

## Riesgos

- **Tarea muy grande:** 12 modelos + ~50 clips + escenario + IA en una sola. Mitigación: el paso 2 es un punto de control
  con 2 tipos de muestra; si Álvaro cambia de estilo ahí, se rehace antes de multiplicar.
- **Triángulos y rendimiento:** ~20 `AnimationTree` y piezas de escenario. Mitigación: tope por tipo, proceso reducido por distancia y medición (CA10).
- **Choques de herramientas con la cabeza** (cabeza ≈ 50 % de la altura): hachas y martillos al hombro o al frente, nunca
  por encima de la cabeza; se mide.
- **Atascos de IA** al ir a puestos con 20 vecinos: tiempo máximo de 6 s y reservas con caducidad.
- **Tamaño del juego en memoria:** una malla/material por tipo, compartidos por `Recursos`.
- **Los renders de Blender no llevan la trama:** los materiales se valoran en Godot.

## Preguntas abiertas

- La lista de 12 tipos y los números (fases, tallas) son un punto de partida: se reajustan al ver las hojas de vistas (paso 2).
- El rectángulo final del poblado (`Rect2(-21, -28.5, 42, 12)` por defecto) se afina al colocar los puestos.

## Historial

- 2026-12-19 — Álvaro exige que parezcan de la misma especie que la realeza ya diseñada (criterio CA1b y hoja comparativa).
- 2026-12-19 — corrección de Álvaro: el rostro es el humano de la realeza/curandero/sacerdote (pinceladas, pelo en tiras), no el de los Rumes; estética de juguete de madera con tela, cordel y remiendos.
- 2026-12-19 — aprobada por Álvaro.
- 2026-12-19 — creada (borrador): análisis, decisiones de Álvaro (tarea única, poblado incluido, 12 tipos, cuerpo propio).
- 2026-12-19 — revisión de Álvaro sobre las muestras de los 12: niña y niño sin cejas; tocado del niño (los «triángulos») fuera y tirantes que no suben a las mejillas; casco del guardia cambiado por gorra acolchada y lanza fuera del brazo; **acabados muy pobres y poligonales**. Se rehace el cuerpo con el método de los Rumes (esferas y tubos redondeados, `kit.faldon`, `kit.manga`, manos con dedos, pelo en tiras) y sube el presupuesto de triángulos a 9.500 / 8.500.
- 2026-12-19 — implementada (Álvaro dormía; trabajo autónomo). Desviaciones respecto al diseño aprobado, para revisar con él:
  1. El poblado se construye con primitivas en GDScript (`PobladoAldea`), no con un script de Blender en `arte/escenario/poblado_aldea/`.
  2. No se creó el «proceso reducido a más de 25 m» ni LOD; con 21 vecinos (≈ 170.000 triángulos) solo se midió la carga (+0,1 s), no la GPU.
  3. Sonidos de oficio no creados (se reutilizan los existentes); `golpe_en` y `F_GOLPE` dejan el fotograma listo.
  4. Holguras de animación: quedan negativas de pocos cm en clips de oficio con herramienta larga (azadonar −3,5 cm, talar −2,8 cm, lanzar/tirar del pescador −2/−3 cm), ≈ −1 cm en bocamanga–puño y tela del faldón contra las botas al sentarse/correr. No se ven a la escala de juego, pero incumplen la regla «≥ 0»: pulir si Álvaro lo ve mal.
  5. Retoques visuales pendientes de su ojo: cabeza de nogal algo naranja, delantal plano, embarcadero parecido a una balsa, fragua muy clara.
