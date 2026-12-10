# Guardar las armas a la espalda

- **Tarea:** `guardar-armas`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-09 · **Última revisión:** 2026-12-09

## Petición original

> Guardar espada y escudo con botón abajo de la cruceta. Al entrar en zonas pobladas (como la aldea de la demo) la
> guardará directamente. Irán a la espalda, tanto el bastón de mago como la espada y el escudo (si lo lleva equipado).
> Espada cruzada a la espalda y por encima el escudo. Al pulsar abajo de nuevo o el botón de atacar en este modo,
> volverá a sacarlo (aunque sin llegar a atacar).

## Resumen

El caballero puede **guardar las armas a la espalda** con abajo en la cruceta (↓ en teclado) y sacarlas con abajo
otra vez, con atacar, con defender o con fijar, sin que esa pulsación ataque. Al entrar en una **zona poblada** (un
tipo de zona nuevo: donde hay NPC no hostiles; en la demo, la aldea y la sala del trono) las guarda solo. Guardadas,
la espada va en **cruz baja**, casi horizontal en los riñones, y el escudo encima, como un caparazón; con la túnica,
el bastón va igual de bajo. Llega con clips cortos de **guardar** y **sacar** y con una **marcha con los brazos
sueltos** (reposo, andar, correr y esprintar). En esos clips, la capa queda contenida por el escudo o el bastón y no
los atraviesa.

## Experiencia de juego buscada

- **Llegar a la aldea es un respiro.** Al cruzar a la aldea o a la sala del trono, el caballero se echa la espada a la
  espalda y el escudo encima, y pasea con los brazos sueltos: se lee «aquí no hay peligro». La ciudad deja de ser una
  zona de combate sin que nadie lo diga.
- **Sacar es un gesto, no un ataque.** Con las armas guardadas, la primera pulsación de atacar o defender solo las
  saca (≈ 0,3 s). Es un freno natural en la aldea: para pegar a un aldeano hay que querer hacerlo dos veces.
- **Defender también saca** y, si el botón sigue pulsado al terminar, alza el escudo. Nadie se come un golpe creyendo
  que se está cubriendo.
- **Se puede andar mientras se guarda o se saca:** solo cambian los brazos; las piernas siguen con la marcha.
- **Suena:** un roce de cuero y metal al guardar, y un «shiiing» corto al sacar.
- **Mando:** cruceta abajo. **Teclado:** flecha ↓.

## Alcance

- **Incluye:**
  - la acción `guardar_armas` (cruceta abajo, flecha ↓);
  - el componente `Funda` del jugador y su máquina de estados pura, con pruebas;
  - el tipo de zona **poblada**, declarado por cada nivel;
  - el guardado automático al entrar en una zona poblada;
  - copias de las armas en la espalda, en el modelo del caballero (Blender);
  - los clips `guardar`, `sacar`, `reposo_libre`, `caminar_libre`, `correr_libre` y `esprintar_libre`, válidos para
    la coraza y para la túnica, con la capa contenida;
  - la capa de animación de los brazos y la mezcla de la marcha con los brazos sueltos en `Animador`;
  - dos sonidos y la línea de ayuda de controles;
  - adaptar los guiones `aldea` y `carrera`, guiones y pruebas nuevos, capturas y docs.
- **No incluye:**
  - la reacción de los aldeanos al arma fuera o guardada (se deja para la futura tarea de la mecánica de poblados,
    que está en la lista de pendientes);
  - versiones «libres» de la voltereta, el salto, el golpe recibido, la caída, la cura o el paso lateral: esas
    acciones usan sus clips de siempre (ver Decisiones);
  - cambios de velocidad: con las armas guardadas, la velocidad es la del equipo;
  - guardar armas a otros personajes: capitán, aliado y enemigos no guardan nada;
  - una vaina o funda modelada: las armas se apoyan en la espalda tal cual.

## Diseño

### Estados

`FUERA` (por defecto) · `GUARDANDO` · `GUARDADAS` · `SACANDO`. Solo hay algo que guardar si el arma o la defensa no
están vacías (`Equipo.arma` o `Equipo.defensa` ≠ `NADA`). Sin nada equipado, `guardar_armas` no hace nada y el estado
es `FUERA`.

| Entrada | En `FUERA` | En `GUARDADAS` | En `GUARDANDO` / `SACANDO` |
|---|---|---|---|
| `guardar_armas` (abajo / ↓) | empieza a guardar¹ | empieza a sacar¹ | se ignora |
| `atacar` | ataque normal | empieza a sacar¹ y **no ataca** (ni bola de fuego) | se ignora (sin búfer) |
| `defender` | guardia normal | empieza a sacar¹; si al terminar sigue pulsado, alza la guardia | se ignora; si al terminar de sacar sigue pulsado, alza la guardia |
| `fijar` | fija | fija **y** empieza a sacar¹ | fija |
| `rodar` | voltereta | voltereta, con las armas guardadas | cancela: antes del fotograma de cambio, vuelve al estado de origen; después, al de destino |
| `saltar` | salta | salta con las armas guardadas | igual que la voltereta |
| golpe recibido | — | **siguen guardadas** | como la voltereta (se cancela y se resuelve por el fotograma de cambio) |

¹ Solo en el estado libre del jugador (`_estado_libre`), con control (`con_control()`) y **en el suelo**. En el aire,
atacando, rodando o en guion, `guardar_armas` se ignora, y atacar, defender o fijar con las armas guardadas no sacan
nada (fijar sí fija). Con la guardia alzada no se puede guardar.

- **Ataque en caída con las armas guardadas:** atacar en el aire no hace nada (ni saca ni ataca).
- **Cambiar de equipo:** el arma o el escudo que se pone va adonde estén las armas: a la mano si están fuera, a la
  espalda si están guardadas. Quitarlo todo deja el estado en `FUERA`.
- **Morir o reaparecer:** vuelve a `FUERA`. Si reaparece dentro de una zona poblada, las guarda **al instante**, sin
  clip. **Reiniciar:** `FUERA`, y la misma regla de la zona.
- **Pausa, menú de equipo y pergamino:** no se procesan entradas, como en el resto de acciones.
- **Recoger las armas** en el tutorial: van a la mano (`FUERA`).

### Zona poblada (tipo de zona nuevo)

- **Definición** (regla general del proyecto desde esta tarea): una zona **poblada** es la que tiene NPC no hostiles.
  En ellas se aplican reglas de convivencia; la primera es guardar las armas. Más adelante vendrán la reacción de los
  aldeanos, los guardias, etc.
- Cada nivel declara sus zonas pobladas. La demo: `Nivel.POBLADAS := [&"aldea", &"trono"]`. El tutorial no tiene
  ninguna.
- El jugador pregunta al **nivel activo** (un nodo en el grupo `nivel` con `zona_poblada_en(p: Vector3) -> bool`),
  **no** a `Nivel.zona_en()` directamente. `Nivel.zona_en()` es estático y mira los rectángulos de la demo aunque se
  esté en el tutorial: unas coordenadas del tutorial que cayeran en el rectángulo de la aldea guardarían las armas sin
  motivo.
- **Guardado automático:** al pasar de una zona no poblada (o de un pasillo) a una poblada, si el estado es `FUERA`,
  se guardan con el clip en cuanto el jugador esté en estado libre y en el suelo. Si en ese momento está atacando o
  en el aire, espera a que termine. Teletransportes (`_colocar` del piloto, reaparecer) que dejan al jugador dentro de
  una zona poblada: **al instante**, sin clip.
- **Al salir** de una zona poblada no se sacan solas: lo decide el jugador.
- Dentro de una zona poblada el jugador puede sacarlas y volver a guardarlas cuando quiera. Mientras no salga de la
  zona, no se le vuelven a guardar solas.

### Colocación en la espalda («cruz baja»)

Las proporciones no permiten la diagonal clásica de hombro a cadera:

| Pieza | Medida |
|---|---|
| Espada | ≈ 1,16 m (casi lo que el caballero) |
| Torso | 0,32 m de alto |
| Yelmo | ≈ 0,5 m de ancho, sobresale por detrás justo encima de la espalda |

En diagonal, la empuñadura entraría en el yelmo y la punta tocaría el suelo. Por eso:

- **Espada:** casi horizontal (≈ 15–20° de inclinación, ajustable), en los riñones, pegada a la espalda por fuera de
  la capa. La **empuñadura queda junto a la cadera derecha**, algo por delante del costado, para que la mano la alcance
  sin subir por encima del hombro. La hoja cruza la espalda y la punta asoma por la izquierda, un poco más alta que la
  empuñadura. Ni la empuñadura ni la punta pueden entrar en las piernas, el faldón, el yelmo ni el suelo.
- **Escudo:** encima de la espada (más lejos del cuerpo), centrado en la espalda, con la punta de la lágrima hacia
  abajo y el campo mirando hacia atrás (se ve la estrella). Su borde de arriba queda por debajo del ala trasera del
  yelmo, con holgura ≥ 0 en todos los clips.
- **Bastón (túnica):** como la espada, casi horizontal en los riñones, con el cristal a la izquierda y algo más alto.
  No puede tocar el ala del sombrero ni la capa granate.
- Sin escudo equipado, la espada va igual, sola. Sin espada, el escudo va igual, solo.

### Animación

| Clip | Fotogramas (24 fps) | Bucle | Qué hace |
|---|---|---|---|
| `sacar` | 8 (0,33 s), **cambio en el 4** | no | la derecha baja a la cadera derecha y saca la espada hacia delante y fuera, hasta el reposo armado; la izquierda va a la espalda, a la altura de la cintura, coge el escudo por el borde de abajo y lo trae al costado. Nada por encima del hombro |
| `guardar` | 10 (0,42 s), **cambio en el 6** | no | lo mismo al revés, algo más pausado: espada a la cadera y la hoja hacia atrás; escudo a la espalda |
| `reposo_libre` | 48 (se estira a 2 s, como `reposo`) | sí | de pie, brazos sueltos a los costados, algo separados del cuerpo (manos fuera de faldón y piernas), respiración |
| `caminar_libre` | 24 | sí | la marcha de `caminar`, con los brazos balanceándose cortos (nunca por delante hacia la cara); empieza con la misma pierna que `caminar` |
| `correr_libre` | 16 | sí | la de `correr`, con los brazos sueltos que bracean cortos; capa contenida |
| `esprintar_libre` | 12 | sí | la de `esprintar` (inclinado 22°), brazos atrás sueltos; capa contenida |

- **Mismas duraciones y la misma pierna** que sus pares armados, para que la mezcla sincronizada no cruce los pies.
- **El cambio:** en el fotograma de cambio, las armas de la mano se ocultan y aparecen las de la espalda (al guardar),
  o al revés (al sacar). El código lo dispara al pasar por ese fotograma.
- **Capa contenida:** en los cuatro clips `_libre` y en `guardar` y `sacar`, la simulación horneada de la capa
  (`rig_capa`) y de la capa del mago (`mago_capa_*`) lleva un **tope**: no puede pasar por detrás del plano delantero
  del escudo (con la coraza) ni del bastón (con la túnica). Queda pegada debajo. En las acciones rápidas que se hacen
  con las armas guardadas (voltereta, salto, golpe recibido), la capa usa sus clips de siempre y **se acepta un cruce
  breve** con el escudo.
- **La túnica:** los mismos seis clips valen para las dos vestimentas, como el resto (mismo muñeco). Hay que medirlos
  con las dos.
- **Lecciones:** nada por encima del hombro; el escudo nunca hacia la cara; la punta de la espada, lejos del suelo.

### Mezcla en el motor (`Animador`)

- **Marcha libre:** una segunda locomoción, con `reposo_libre` + `caminar_libre` / `correr_libre` / `esprintar_libre`
  y los mismos puntos y sincronía que la armada, mezclada con la armada por un peso `libre` (0..1) que va hacia 1 con
  las armas guardadas y hacia 0 fuera, en **0,2 s**. El rombo lateral (fijado) solo existe en la armada: fijar saca
  las armas.
- **Brazos:** `sacar` y `guardar` van en una capa filtrada (Blend2 / OneShot con filtro) que solo toma las pistas de
  `hombro_R/L`, `mano_R/L` y lo que cuelga de ellas: ni el torso (para no enderezar al caballero cuando corre) ni la
  capa. Va por encima de la locomoción y por debajo de la capa de acción, como la guardia. Mientras dura, el jugador
  se mueve con normalidad.
- Mientras un clip de acción (voltereta, salto…) tapa todo, la capa de brazos no se ve: por eso esas acciones
  cancelan la transición (tabla de estados).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Acción de entrada | `guardar_armas`: cruceta abajo (`JOY_BUTTON_DPAD_DOWN`), flecha ↓ (`KEY_DOWN`) | no | `Controles` |
| Zonas pobladas de la demo | `aldea`, `trono` | sí | `Nivel.POBLADAS` |
| Duración de `sacar` / fotograma de cambio | 8 / 4 | sí | `animaciones_v3.py`, `Funda.CAMBIO_SACAR` |
| Duración de `guardar` / fotograma de cambio | 10 / 6 | sí | `animaciones_v3.py`, `Funda.CAMBIO_GUARDAR` |
| Fundido de la marcha libre | 0,2 s | sí | `Animador` |
| Inclinación de la espada y el bastón en la espalda | ≈ 15–20° | sí | `caballero_v3.py` / `hechicero_v2.py` (pivotes `funda_*`) |
| Velocidad con las armas guardadas | la del equipo (sin cambio) | no | — |

### Casos límite

- **Pulsar abajo dos veces seguidas:** la segunda, durante `GUARDANDO`, se ignora (no hay búfer).
- **Atacar justo al terminar de sacar:** la pulsación que sacó no ataca; la siguiente, sí.
- **Machacar atacar con las armas guardadas** junto a un aldeano: la primera saca, las que caen dentro de `SACANDO` se
  ignoran y la primera que caiga después ataca. Un aldeano no recibe daño de la pulsación que sacó.
- **Entrar en la aldea corriendo:** guarda con el clip de brazos mientras sigue corriendo; la marcha pasa a
  `correr_libre` en 0,2 s.
- **Entrar en la aldea en mitad de un salto:** espera a aterrizar y entonces guarda.
- **Fijar a un enemigo dentro de una zona poblada** (hoy no hay ninguno): fija y saca.
- **El menú de equipo con las armas guardadas:** lo que se pone va a la espalda.
- **Tutorial:** no hay zonas pobladas, pero abajo funciona igual (se pueden guardar a mano).
- **El piloto:** `_colocar()` dentro de una zona poblada guarda al instante. Los guiones que pelean en la aldea o en la
  sala del trono tienen que sacarlas antes (ver Impacto).
- **Aliado y capitán** usan modelos con las copias de la espalda: tienen que salir ocultas (ver Arte).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Colocación | Cruz baja: espada casi horizontal en los riñones, empuñadura en la cadera derecha; escudo encima; bastón igual de bajo | Diagonal clásica hombro→cadera: la empuñadura entra en el yelmo y la punta toca el suelo, y sacarla rompe «nada por encima del hombro». Espada al cinto: se aleja de la petición | Álvaro |
| Alcance de la animación | Completo: `guardar`, `sacar` y marcha con brazos sueltos | Solo transiciones (andaría con los puños cerrados sujetando aire); instantáneo (se lee peor) | Álvaro |
| Defender con las armas guardadas | Saca y, si sigue pulsado, alza la guardia | Solo sacar; no hacer nada | Álvaro |
| Zonas pobladas | Tipo de zona nuevo («donde hay NPC no hostiles»), declarado por cada nivel; en la demo, aldea y sala del trono | Lista suelta en el jugador | Álvaro |
| Capa | Contenida por el escudo o el bastón en los clips nuevos; cruce breve aceptado en acciones rápidas | Ocultar la capa (pierde la silueta roja); aceptar el cruce siempre | Álvaro |
| Golpe recibido con las armas guardadas | Siguen guardadas | Sacarlas solas (menos predecible) | Álvaro |
| Velocidad con las armas guardadas | Igual | +10 % (optimización obligatoria, poco cozy) | Álvaro |
| Fijar con las armas guardadas | Fija y saca (intención de combate, como atacar y defender). Así la marcha lateral no necesita versión libre | Fijar sin sacar: haría falta `paso_der/izq` y `caminar_atras` libres | Claude (propuesta), confirmado por Álvaro |
| En el aire | Ni guardar ni sacar; atacar con las armas guardadas no hace nada | Sacar en el aire: la capa de brazos no se ve bajo el clip de salto | Claude |
| Acciones rápidas con las armas guardadas | Voltereta, salto, golpe recibido, caída, cura y paso lateral usan sus clips de siempre (manos vacías un instante) | Seis o más clips «libres» más: mucho arte para acciones de menos de 1 s | Claude |
| Cómo pasan las armas a la espalda | **Copias** de las armas, ya colocadas en pivotes `funda_espada`, `funda_escudo` y `funda_baston` bajo `torso` (Blender); el cambio es mostrar y ocultar | Mover los nodos de las armas entre padres en tiempo de juego: más frágil, y no se puede medir en Blender. Las copias no cuentan en el presupuesto porque nunca se ven a la vez que las de la mano | Claude |
| Dónde vive la lógica | Componente `Funda` (nodo o RefCounted del jugador) + máquina de estados pura `EstadoFunda` con pruebas | Meterlo en `jugador.gd` (ya pasa de 1.000 líneas) | Claude |
| Teclado | Flecha ↓ | Otra tecla: ← y → ya cambian de fijado; ↓ es su pareja natural | Claude |
| Reacción de los aldeanos | Fuera de esta tarea (futura mecánica de poblados) | Meterla ya: infla la tarea | Álvaro (propuesta de Claude) |

## Impacto en lo existente

- **Controles** (`controles.gd`): acción nueva `guardar_armas`; comentario de cabecera y la línea de ayuda del HUD
  («cruceta ↓ guardar armas» / «↓ guardar armas»). La prueba `prueba_proyecto · controles` la cubre sola (tecla y
  botón).
- **Jugador** (`jugador.gd`): crea `Funda` y le consulta antes de atacar, defender y fijar en `_estado_libre`. Las
  cancelaciones van a la voltereta, el salto y el golpe recibido; además, `_reaparecer` y la vida del equipo
  (`equipar`). Lo mínimo en `jugador.gd`; la lógica, en `Funda`.
- **Equipo:** sin cambios en las reglas (`armado()` sigue significando «tiene arma y escudo equipados», esté guardado o
  no; el tutorial no cambia).
- **AparienciaJugador:** clasifica las copias `funda_*` (no son coraza) y enseña unas u otras según la funda.
- **Animador:** marcha libre y capa de brazos (ver Diseño). Los otros personajes que usan `Animador` (esqueletos,
  aldeanos, realeza…) no cambian: lo nuevo solo se monta si el modelo trae los clips `_libre`.
- **Niveles:** `Nivel.POBLADAS` y `zona_poblada_en()`; `NivelTutorial.zona_poblada_en()` devuelve siempre `false`.
  Los dos niveles entran en el grupo `nivel` si no lo están ya.
- **`importar_personaje.gd`:** los nodos `funda_*` se importan **ocultos**: el aliado y el capitán nunca los enseñan,
  y solo `Funda` los muestra en el jugador.
- **Sonidos:** eventos `guardar_armas` y `sacar_armas` en el catálogo de `Sonidos`, con su provisional sintetizado y
  su línea en `juego/audio/LEEME.md`. La prueba `prueba_proyecto · sonidos` los cubre.
- **Guiones que cambian:**
  - `aldea` pega a aldeanos dentro de la aldea: ahora tiene que sacar las armas antes (o comprobar que la primera
    pulsación solo saca, lo que de paso prueba la regla);
  - `carrera` corre y hace la estocada en el pasillo de la sala del trono: tiene que sacar las armas al empezar (o
    hacerse fuera de la zona `trono`);
  - revisar si `trono` y `zonas` hacen algo con las armas dentro de esas zonas.
- **Docs:**
  - `docs/caballero.md` (clips nuevos y holguras), `docs/hechicero.md` (el bastón a la espalda);
  - `docs/arquitectura.md` o `juego/README.md` (el tipo de zona poblada como regla general);
  - `juego/pruebas/LEEME.md`, y `CLAUDE.md` (estado y número de clips: 22 → 28).
- **Capitán:** se genera desde `caballero_v3.py`, así que también tendrá las copias `funda_*`, ocultas. Hay que
  comprobar con `huella.py` que lo visible del capitán no cambia.

## Arte y sonido

- **Modelo** (`caballero_v3.py`, `hechicero_v2.py`):
  - un pivote `espada` bajo `mano_R` que agrupe las piezas de la espada, y otro `escudo` bajo `mano_L` que agrupe
    las del escudo, sin cambiar su posición;
  - bajo `torso`, los pivotes `funda_espada`, `funda_escudo` y `funda_baston` con la colocación de la cruz baja, y
    dentro de cada uno una copia de su arma con prefijo `funda_` (`funda_hoja`, `funda_escudo_borde`, `funda_baston_*`…).

  Vistas de espalda, de perfil y de tres cuartos de las dos vestimentas con las armas guardadas, para que Álvaro las
  valide **antes** de animar.
- **Clips:** los seis de la tabla, en `animaciones_v3.py`, para el caballero (coraza y túnica). Hay que hornear la
  capa con tope en los cuatro `_libre`, en `guardar` y en `sacar`. Exportar: 22 → 28 clips.
- **Holguras** (`comprobar_choques.py`, ampliado):
  - las copias de la espalda (espada, escudo, bastón) frente a la capa **deformada**, el yelmo, el faldón, las piernas
    y el suelo, en los seis clips nuevos y en `rodar`, `saltar` y `herido` con las armas guardadas (en estos tres solo
    se informa del cruce capa–escudo, que se acepta);
  - con la túnica, el bastón de la espalda frente al ala del sombrero, la capa granate y el faldón;
  - en `sacar` y `guardar`, las armas de la mano frente al yelmo, la cabeza y el cuerpo, como en el resto de clips;
  - en los `_libre`, las manos frente al faldón y las piernas.

  Todas las holguras ≥ 0, salvo los cruces breves aceptados en las acciones rápidas. Hay que medir lo que **añaden**
  sobre los cruces que ya existían (lección del capitán).
- **Presupuesto:** sin cambio visible (las copias y las armas de la mano nunca se ven a la vez); se comprueba con el
  recuento de triángulos visibles en los dos estados.
- **Sonidos:** `guardar_armas` (roce de cuero y un golpe sordo de metal, ≈ 0,3 s) y `sacar_armas` (raspado metálico
  corto y brillante, ≈ 0,25 s). Provisionales sintetizados hasta tener los WAV de Sonniss (`juego/audio/<evento>/`).

## Plan de implementación

1. **Zona poblada.** `Nivel.POBLADAS`, `zona_poblada_en()` en los dos niveles, el grupo `nivel` y su prueba unitaria.
   El juego no cambia.
2. **`EstadoFunda` puro** (máquina de estados de la tabla) con su prueba unitaria `prueba_funda.gd`. El juego no
   cambia.
3. **Modelo:** pivotes `espada` y `escudo`, `funda_*` y copias en Blender; vistas de espalda para que las valide
   Álvaro; reexportar; `importar_personaje.gd` oculta `funda_*`; copiar los `.glb` (caballero y capitán) y `--import`.
   Holguras estáticas en `reposo`. Huella del capitán.
4. **Mecánica sin clips:** acción `guardar_armas`, componente `Funda` con cambio **instantáneo** (sin animación
   todavía), atacar, defender o fijar que sacan, guardado automático en zonas pobladas, cancelaciones, reaparecer y
   equipo. Guion nuevo `funda` y adaptar `aldea` y `carrera`. El juego ya funciona entero, solo que sin transiciones.
5. **Clips `sacar` y `guardar`** y capa de brazos en `Animador`; el cambio de armas, en su fotograma. Holguras.
6. **Clips `_libre`** con la capa contenida y la marcha libre en `Animador`. Holguras con las dos vestimentas.
7. **Sonidos**, línea de ayuda, capturas y hojas de fotogramas, docs y `pruebas.bat` en verde.

## Criterios de aceptación

- [x] **CA1** — Abajo en la cruceta y ↓ en el teclado guardan las armas puestas en la espalda, y otra pulsación las
  saca. Sin nada equipado no hace nada. · *Cómo se comprueba:* guion `funda` (eventos reales de mando y teclado con
  `_restaurar_eventos`) y `prueba_funda.gd`.
- [x] **CA2** — Con las armas guardadas, la primera pulsación de atacar las saca y no golpea (un aldeano al lado no
  pierde vida; con el bastón no sale bola ni se gasta maná). La siguiente pulsación, ya fuera, ataca. · *Cómo se
  comprueba:* guion `funda` (en la aldea) y `prueba_funda.gd`.
- [x] **CA3** — Con las armas guardadas, defender las saca y, si sigue pulsado al terminar, alza la guardia; fijar fija
  y las saca. · *Cómo se comprueba:* guion `funda` y `prueba_funda.gd`.
- [x] **CA4** — Al entrar en la aldea y en la sala del trono las armas se guardan solas (con el clip si se entra
  andando; al instante si se aparece dentro). Al salir no se sacan solas. En el tutorial no se guardan solas en ningún
  sitio. · *Cómo se comprueba:* guion `funda`, prueba unitaria de las zonas pobladas y guion `tutorial_recorrido` en
  verde.
- [x] **CA5** — En el aire, atacando o rodando, abajo se ignora. La voltereta, el salto y un golpe recibido durante la
  transición la cancelan y la resuelven por el fotograma de cambio. Un golpe recibido con las armas guardadas no las
  saca. · *Cómo se comprueba:* `prueba_funda.gd` y guion `funda`.
- [x] **CA6** — Con las armas guardadas solo se ven las copias de la espalda; fuera, solo las de la mano (en ningún
  momento las dos ni ninguna). Al cambiar de equipo, lo nuevo va adonde estén las armas. Con la túnica, el bastón va a
  la espalda. El aliado y el capitán no enseñan las copias. · *Cómo se comprueba:* guion `funda` (visibilidad de las
  mallas) y guion `trono` o unitaria del aliado y el capitán.
- [ ] **CA7** — Las armas en la espalda siguen la cruz baja descrita, y los clips `sacar`, `guardar` y `_libre` se leen
  bien con las dos vestimentas. · *Cómo se comprueba:* vistas de espalda y de perfil y hojas de fotogramas. Lo valida
  Álvaro.
- [~] **CA8** — Holguras ≥ 0 en los seis clips nuevos con las dos vestimentas (armas de la espalda contra capa
  deformada, yelmo, sombrero, cuerpo y suelo; manos contra el cuerpo). En `rodar`, `saltar` y `herido` solo se acepta el
  cruce capa–escudo. · *Cómo se comprueba:* `comprobar_choques.py` (informe en `arte/previews/caballero/`).
- [x] **CA9** — Andar, correr y esprintar con las armas guardadas usan la marcha libre sin cruzar los pies, y la
  transición de marcha armada a libre dura ≈ 0,2 s. Se puede andar mientras se saca o se guarda. · *Cómo se comprueba:*
  guion `funda` (peso `libre` y clips activos) y `hoja_contactos.gd`.
- [x] **CA10** — Suenan `guardar_armas` y `sacar_armas`. · *Cómo se comprueba:* `prueba_proyecto · sonidos` y guion
  `funda` (evento emitido).
- [x] **CA11** — `pruebas.bat` en verde, con `aldea` y `carrera` adaptados. · *Cómo se comprueba:* `pruebas.bat`.
- [x] **CA12** — Lo visible del capitán no cambia y el presupuesto de triángulos visibles del caballero tampoco. ·
  *Cómo se comprueba:* `huella.py` del capitán y recuento de triángulos.

### Evidencias (2026-12-10)

- CA1–CA6, CA9, CA10: guion `funda` (45 comprobaciones, con roturas validadas) y `prueba_funda.gd` (12 casos);
  zonas pobladas en `prueba_escenario · zonas_pobladas`; `tutorial_recorrido` en verde.
- CA7: colocación validada por Álvaro (2026-12-09, «las alturas y posiciones están bien»). Falta su visto bueno a los
  clips: `arte/previews/caballero/fundas/sacar_guardar_hoja.png`, `marcha_libre_hoja.png` y capturas en
  `arte/previews/funda/`.
- CA8: holguras ≥ 0 en los seis clips nuevos (copias de la espalda: peor 1,1 cm con la capa; armas de la mano cuando
  se ven: escudo–yelmo 1,1 cm, hoja–suelo 4,0 cm). **Desviación:** en `rodar` y `recibir_dano` las copias atraviesan
  también el suelo (hasta 12,9 cm), no solo la capa. Pendiente de que Álvaro lo acepte.
- CA11: `pruebas.bat` completo en verde (171 s).
- CA12: el capitán no se regenera (las copias solo se añaden al protagonista); las copias (720 triángulos) nunca se
  ven a la vez que las armas de la mano.

## Pruebas

- **`prueba_funda.gd`** (unitaria, `EstadoFunda`): cada fila de la tabla de estados. Roturas a propósito:
  - que atacar con las armas guardadas también ataque;
  - que abajo funcione en el aire;
  - que la voltereta no cancele;
  - que sin armas se pueda guardar.
- **Prueba de zonas pobladas** (unitaria; en `prueba_escenario.gd` o una propia): `aldea` y `trono` son pobladas;
  `inicio`, `ruinas`, `arena` y los pasillos, no; el tutorial, ninguna. Rotura: quitar `trono`.
- **Guion `funda`** (nuevo, en la demo):
  - entra andando en la aldea y se guardan solas (copias visibles y armas de la mano ocultas);
  - atacar junto a un aldeano no le quita vida y las saca; la siguiente pulsación le pega;
  - abajo y ↓ las guardan y las sacan (eventos reales);
  - defender saca y alza la guardia;
  - fijar saca;
  - en el aire no hace nada;
  - con la túnica, el bastón va a la espalda y atacar no gasta maná;
  - al salir de la aldea siguen guardadas;
  - reaparecer y reiniciar;
  - el sonido de cada evento.

  Roturas: quitar el guardado automático; dejar que la pulsación que saca ataque.
- **Guiones adaptados:** `aldea` y `carrera`.
- **Holguras y huella:** ver Arte.

## Riesgos

- **El coste de arte** es el grueso de la tarea: seis clips con dos vestimentas, la capa con tope y holguras nuevas.
  Si se alarga, el plan deja el juego funcionando tras el paso 4 (cambio instantáneo).
- **El tope de la capa** puede necesitar retocar el simulador de muelles (`animaciones_v3.py`, `hornear_secundario`).
  Si no da, el plan B es reducir el vuelo de la capa en los `_libre` (menos viento) hasta que no cruce.
- **La empuñadura en la cadera** puede rozar el faldón o la pierna al andar: se ajusta la inclinación y la altura
  midiendo.
- **El escudo a la espalda tapa más al caballero visto desde detrás.** Con la cámara isométrica se le ve a menudo de
  espaldas: se juzga en las vistas del paso 3.
- **Mezcla de la marcha:** los `_libre` deben empezar con la misma pierna y durar lo mismo que sus pares, o los pies se
  cruzan al mezclar.
- **Guiones antiguos:** cualquier guion que pelee en la aldea o en la sala del trono se rompe si no saca antes. Se
  repasan todos con la batería en el paso 4.

## Preguntas abiertas

- (Ninguna. «Fijar también saca las armas» lo confirmó Álvaro al aprobar.)

## Historial

- 2026-12-09 — creada (refinada con Álvaro: cruz baja, animación completa, defender saca y alza guardia, zona poblada
  como tipo de zona, capa contenida, golpe sin sacar, velocidad igual).
- 2026-12-09 — aprobada por Álvaro, con «fijar también saca» confirmado.
- 2026-12-10 — implementada (pendiente: visto bueno de Álvaro a los clips, CA7, y a la desviación de CA8).
