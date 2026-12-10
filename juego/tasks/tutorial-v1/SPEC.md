# Nivel tutorial 01, «El campamento caído» (primeras cinco secciones)

- **Tarea:** `tutorial-v1`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-09

## Petición original

> TUTORIAL_v1 — Tienes las instrucciones (prompt + mapa apoyo visual) en `juego/tasks/tutorial1`

(El nombre llegó como `TUTORIAL_v1` y se normalizó a `tutorial-v1`.)

La petición completa es un documento largo de Álvaro, copiado tal cual en
[`recursos/tutorial_01_prompt.md`](recursos/tutorial_01_prompt.md), con su mapa cenital en
[`recursos/tutorial_01_mapa.png`](recursos/tutorial_01_mapa.png). **Léelos los dos antes de empezar.** Ese documento
es la base de todo lo que hay aquí: coordenadas, beats ①–⑮, decorado, luces, textos y valores. **Este SPEC manda sobre
el prompt.** Donde no se contradicen, vale el prompt al pie de la letra. Donde sí, vale lo que dice este SPEC
(sobre todo «Decisiones» e «Impacto en lo existente»). El prompt se escribió como si el proyecto estuviera vacío,
y casi la mitad de lo que pide crear ya existe, de otra forma.

## Resumen

Un nivel nuevo, `tutorial.tscn`, que pasa a ser la escena principal del juego. Es un bosque nocturno de unos 93 × 50 m
con cinco zonas (campamento, sendero, claro, hondonada y ruinas) unidas por un camino y un arroyo con puente. Enseña,
en este orden y sin menús: **equiparse, atacar, recoger esperanza, y bloquear y contraatacar**. Reutiliza el combate,
los esqueletos, la cámara, la interfaz y los sonidos que ya existen. Añade interacción, iconos de botón, textos
centralizados, esperanza, checkpoints, una secuencia guionizada y una lección de bloqueo en cámara lenta. Al final,
«Continuará…» y se pasa a la demo actual.

## Experiencia de juego buscada

Ver el apartado 1 del prompt: derrota, frío y silencio; «dark souls cozy», melancólico y sin gore. Cada lección se
presenta en un espacio seguro antes de exigirse, y a cada pico de tensión le sigue un respiro (curva de intensidad en
el mapa). **Lo que brilla se puede usar.** **El blanco puro se reserva para la esperanza:** bosque frío (verdes oscuros
y azules) y fuego o faroles en naranja apagado.

## Alcance

- **Incluye:** los beats ①–⑮ del prompt, con los cambios de este SPEC. Los sistemas del apartado 5 del prompt,
  adaptados a lo que ya existe (ver «Impacto»). Las seis fases, F1–F6.
- **No incluye:**
  - el arte nuevo de esqueletos ni un clip `levantarse` (se usan los esqueletos actuales y `caer_bocabajo` al revés);
  - un multiplicador ×3 de contraataque;
  - el parry al estilo del prompt (LB y ventana al pulsar bloquear);
  - el panel congelado de ⑭;
  - detección automática de mando o teclado para los iconos (se fuerza `XBOX`);
  - descargar sonidos o iconos;
  - aguante, inventario o menús nuevos;
  - abrir el derrumbe del norte;
  - un uso de la esperanza (de momento solo se cuenta).

## Forma de trabajar (la pidió Álvaro en el prompt, apartado 0)

- **Por fases, con paradas:** `/game-implement tutorial-v1` hace **una fase** (F1…F6), la cierra con `pruebas.bat` en
  verde y sus criterios cumplidos, apunta en `PROGRESO.md` qué fase acabó y **se para**. Entonces le da a Álvaro un
  resumen breve y le explica cómo probarla: qué hacer en el juego y qué debería pasar. Álvaro la prueba, guarda con
  `/game-commit` y vuelve a lanzar `/game-implement tutorial-v1` para la siguiente. `/game-implement` **no hace commits**.
- Planifica cada fase antes de programarla (modo plan).
- **La primera vez que se use un concepto de Godot**, explícalo en 2–3 líneas, con su equivalente en Java si lo tiene.
  Por ejemplo: señales ≈ eventos u *observer*; autoload ≈ *bean* singleton; `Resource` ≈ objeto de datos serializable;
  `process_mode`; `Area3D`; `Tween`; `MultiMeshInstance3D`; `FogVolume`. Álvaro sabe Java y no sabe de juegos.
- Si al implementar cambia algo del diseño, actualiza este SPEC (en «Historial») y el documento del nivel en `docs/`.

## Diseño

### Sistema de coordenadas y escena

- Coordenadas del prompt (apartado 2): metros, X = este, Z = sur, Y = arriba, origen en la esquina superior izquierda
  del mapa. **La escena del tutorial usa esas coordenadas tal cual** (sin desplazar), y así se pueden comparar con
  el mapa.
- `juego/escenas/tutorial.tscn` es la nueva `run/main_scene`. `demo.tscn` sigue igual, como escena de pruebas:
  - **la batería de pruebas actual sigue usando la demo**;
  - `Arranque` acepta `-- --demo` para arrancar en la demo;
  - los guiones nuevos del tutorial cargan `tutorial.tscn`.
- El nivel lo construye por código un script `scripts/escenario/nivel_tutorial.gd`, desde listas de datos: polilíneas
  de camino, polígono de Z4, cauce, puente, rocas y objetos, como hace `Nivel`. Toda la geometría del apartado 3 del
  prompt va en esas constantes.

### Terreno (decisión técnica de Claude)

- **Malla de rejilla** de 0,5 m sobre todo el mapa, más un margen de bosque de fondo de 15 m por cada lado. La altura
  de cada vértice sale de las formas:
  - cauce del arroyo a Y = −1 (2,6 m de ancho), con orillas en talud de 0,6 m;
  - meseta de Z4 a Y = +0,5, con rampa desde x ≈ 72 hasta x = 75,5;
  - el resto a Y = 0;
  - el camino baja y sube suavemente hasta el puente.
- La colisión es `ConcavePolygonShape3D` de esa misma malla, en la capa `Capas.ESCENARIO`.
- **Caminos y claros pintados en el sombreador** según la distancia a las polilíneas (tierra en el camino, musgo y hojas
  fuera, con borde ruidoso). Se usa el estilo de `arte/shaders/escenario.gdshader` o un sombreador hermano: mismo
  ruido y misma paleta de `docs/biblia_arte.md`.
- **Agua** del arroyo: plano visual a Y = −0,8, con el aspecto del agua de `Decorado`.
- **No se puede bajar al cauce:** paredes invisibles a lo largo de ambas orillas, salvo en el puente. El puente es un
  `StaticBody3D` de 5,2 × 2,6 m con barandillas que no dejan saltar al agua.
- **Límites:** todo lo que no es transitable es bosque cerrado (apartado 2 del prompt):
  - troncos con colisión (cilindros) en el borde de lo transitable;
  - detrás, paredes invisibles continuas, para que no quede ningún hueco;
  - más allá, árboles de fondo con `MultiMeshInstance3D`, sin colisión, para que **nunca se vea el vacío** con ningún
    nivel de zoom de `CamaraIso`.

### Oclusión con la cámara isométrica (decisión de Álvaro tras probar la F1; vale para todo el juego)

La cámara mira desde un lado fijo (`CamaraIso.azimut`), así que los árboles del borde del camino que quedan del lado de
la cámara taparían al caballero.
- Todo lo que se interpone entre la cámara y el caballero (árboles, pilares, objetos, rocas; en la demo, muros, pilares
  y casas) se vuelve **casi transparente** con tramado (*dither*): queda visible un 12 %, en un círculo de 2,4 m en el
  plano de la pantalla alrededor del caballero. El suelo que pisa nunca se agujerea.
- **El caballero se ve tal cual: no hay silueta de rayos X** (se quitó de `AparienciaJugador` en todo el juego).
- Implementación: `arte/shaders/no_tapar.gdshaderinc`, incluido en `escenario`, `copa` y `liso`; `CamaraIso` actualiza
  los uniforms globales `jugador_pos` y `camara_dir`. Todo material de escenario nuevo (también el decorado de la F6)
  tiene que incluirlo.
- Se comprueba con capturas en todos los beats (CA de F1) y con la prueba de `tutorial_recorrido` (los sombreadores
  saben dónde está el caballero y él no tiene silueta).

### Recorrido, beat a beat (cambios sobre el prompt, apartado 4)

Lo que no se menciona aquí se hace tal como lo describe el prompt.

- **① Despertar**
  - Fundido desde negro de 2 s.
  - Cámara de despertar: 3 s con *ease-in-out*, desde cerca y alto sobre la hoguera (12, 37) hasta el encuadre normal.
  - El caballero empieza tendido en la pose del fotograma 39 de `caer_bocabajo`, en (11, 40), orientado hacia ②.
  - Se levanta con el primer movimiento o a los 4 s: `caer_bocabajo` al revés, del fotograma 39 al 0, a 0,8× (≈ 2,1 s).
    Control bloqueado hasta que termina.
  - **Empieza con la coraza puesta y sin arma ni escudo** (`Equipo`: arma y defensa vacías). Desarmado ya no hay
    ataque ni guardia: es una regla que ya existe.
  - Vida visible desde el principio; esperanza oculta.
  - Aviso «{mover} Moverse» al levantarse; dura 4 s o hasta que se haya movido 2 m.
- **② Cuerpo con armas**
  - La espada y el escudo del suelo son **copias de las mallas `espada` y `escudo` del `.glb`**, duplicadas en tiempo
    de ejecución; el `.glb` no se toca.
  - Haz de luna y destello emisivo cada 2,5 s.
  - `Interactuable` con «{interactuar} Recoger».
  - Al interactuar:
    - control bloqueado 1,2 s y giro hacia el cuerpo;
    - las armas del suelo desaparecen;
    - `Equipo` recibe la espada y el escudo, como piezas obtenidas y puestas;
    - destello y sonido metálico;
    - pose de **`guardia`** 0,4 s (el prompt dice `defender`, clip que el juego ya no usa);
    - aviso «Espada y escudo equipados».
- **③ Salida desarmado:** como en el prompt. Retrocede 1 m en 0,4 s, con un empuje suave de `Personaje`.
- **④ y ⑤:** como en el prompt.
- **⑥ Presagio**
  - La silueta es una instancia de `esqueleto_sin_escudo.tscn` en modo guionizado: anda por la ruta, sin IA, sin
    colisión con el jugador, y desaparece al final.
  - Comprueba que entra en el tercio superior del encuadre; si no, ajusta la ruta.
- **⑦ Pergamino y CP1:**
  - panel modal estilo `"pergamino"` con `perg_01_ambiente` (en cursiva), `perg_01` y `ui_cerrar`;
  - pausa el árbol; se cierra con `confirmar`, aceptado a partir de 0,8 s;
  - la red de seguridad de los 6 s («{atacar} Atacar» durante 4 s), como en el prompt.
- **⑧–⑨ Combate 1**
  - **Enemigo:** instancia de `esqueleto_sin_escudo.tscn` (el esqueleto actual, `con_escudo = false`), con los valores
    del tutorial de la tabla de abajo.
  - **Se alza:** sale del suelo de un montón de huesos en 1,5 s (sube desde Y = −0,9, con polvo y huesos) y se le
    encienden los ojos. No ataca hasta estar de pie.
  - Correa de 9 m alrededor de (42, 8): si el jugador se va, vuelve a su sitio y recupera la vida.
  - Mientras el combate está activo, encuadre abierto un 15 % (`ajustar_zoom(1.15, 0.6)`); al acabar, vuelta al normal.
  - El telegrafiado se lee bien:
    - preparación lenta (≈ 0,8 s);
    - ojos más brillantes (`_brillar`);
    - un sonido de aviso nuevo, `aviso_ataque`.
  - Al morir, la muerte actual del esqueleto y una **llamita**.
- **⑨ Primera llamita:** todo como en el prompt:
  - contador simétrico a la vida, arriba a la derecha;
  - pulso de 1,3 a 1,0;
  - mensaje narrativo `esperanza_01`, una sola vez;
  - tintineo, destello blanco de 0,5 s y vibración del mando.
- **⑩ Desvío:** como en el prompt.
- **⑪ Puente y llamada:** como en el prompt. El emisor de choques, entre el aliado y A, es un nodo que repite el sonido actual
  `bloqueo_espada` (más su metal) a intervalos de 0,6–1,4 s, con atenuación 3D y distancia máxima de 40 m. Se apaga cuando
  muere el aliado.
- **⑫ Trigger de la cinemática y CP2:** como en el prompt. El caballero camina solo hasta (79,3, 25,0) con
  `Controles.forzado`, la misma vía que usa el piloto.
- **⑬ Secuencia del aliado**
  - Guion y tiempos del prompt, en una tabla `@export` del secuenciador.
  - **Composición (corrección de Álvaro tras probar la F4):** el aliado en el centro de la plaza (83, 21,5) con un esqueleto
    a cada lado, los tres en línea de través en la pantalla (dirección (1, −1) del mundo con la cámara a 45°): A delante,
    a 1,5 m, le ataca; B a su espalda, a 1,6 m, acecha con el escudo alzado y se acerca despacio hasta 1,25 m. El jugador
    se para en la misma fila, a la izquierda.
    En la pelea en bucle el aliado bloquea sin retroceder (si no, se iba desplazando hasta B).
  - El aliado es el caballero (`jugador.tscn` no: una escena de actor con el mismo `.glb`) con la capa y el penacho
    en azul noche `#2E4A7A`, mediante *override* de material.
  - Equivalencias de clips: `defender` → `guardia` y `bloquear`; parry → `atacar_4_tajo_izq_der` (desde el fotograma 5);
    `caer` → `caer_bocabajo`.
  - **El parry del aliado es un parry de ataque, como el del protagonista** (corrección de Álvaro: con la defensa perfecta
    se veía al aliado quieto bloqueando y al esqueleto aturdirse de pronto). En guardia, cuando A descarga un golpe largo
    y visible, el aliado responde con el tajo 4 del combo, con el impacto a la vez que el de A (t = 2,2): «clang» fuerte,
    chispas, destello, congelado de impacto, sacudida y 0,25 s a `time_scale` 0,3. A sale despedido 1,1 m hacia atrás en
    0,7 s (el traspié del parry del juego, sin estrellas). Acto seguido (t = 2,35), con el brazo aún extendido y de
    espaldas, B le ataca y le alcanza a t = 2,85. A, malherido por el contraataque, se desmorona a t = 3,2 (así ⑭ es
    contra B solo). B mira al jugador a t = 4,4 y va a por él a t = 5,6.
  - A y B son instancias de `esqueleto.tscn` (con escudo) en modo guionizado. El cuerpo del aliado se queda en el suelo.
- **⑭ Lección de bloqueo, en el momento del golpe** — **QUITADA** en la tarea `curar-tutorial-esperanza-menus` (B pelea
  normal; ver Historial). Se conserva el texto como registro. (Sustituía al panel congelado del prompt; decisión de Álvaro):
  1. Cuando vuelve la cámara, B pasa a IA: se acerca al 60 % de su velocidad durante los primeros 3 s.
  2. **En el primer ataque de B**, al empezar su preparación: `Engine.time_scale = 0.1`, mundo desaturado un 50 % y
     aviso `tut_proteger` («{bloquear} Protegerte»).
  3. La cámara lenta acaba en cuanto el jugador alza la guardia, o a los 4 s de tiempo real. Entonces vuelve
     `time_scale` 1 en 0,15 s.
  4. **Tras el primer bloqueo con éxito** contra B, durante la brecha (ver «Brecha legible»): `time_scale` 0,5 y aviso
     `tut_contraatacar` («{atacar} Contraatacar»), hasta que acaba la brecha o el jugador golpea.
  5. Si al jugador le dan sin haber bloqueado, la lección se repite en el siguiente ataque de B, hasta 2 veces más.
  6. Superada (indicador `leccion_bloqueo` en `EstadoJuego`), no vuelve a salir, ni siquiera tras morir.
  7. El parry y la defensa perfecta funcionan como en el resto del juego: son el premio de quien los clave.

  Al morir B: llamita, emisor de choques apagado (si seguía) y 2,5 s de silencio de ambiente antes de que vuelva.
  Sin mensajes.
- **⑮ Fin:** al cruzar el trigger, aviso «Continuará…» 3 s, fundido a negro de 1 s y `change_scene_to_file` a
  `demo.tscn`.

### Brecha legible — DESCARTADA por Álvaro (2026-12-09): los esqueletos se quedan como en la demo

- Hoy, tras cada tajo, el esqueleto se queda `t_recuperacion = 0,5` s sin guardia y sin aviso visible. Pasa a **0,8 s**
  (`@export`, ajustable).
- **Si el jugador le bloqueó el tajo** (`recibir_golpe` devolvió `BLOQUEADO`, `PARRY` o defensa perfecta), en esa
  recuperación:
  - se tambalea (empuje de 0,3 m, que ya existe);
  - deja el **escudo visiblemente bajado** durante toda la brecha. Basta con una pose que ya exista (reposo sin capa
    de guardia), o una rotación de `mano_L` por código; no se toca el `.glb`;
  - suena un **«clonc» hueco**: evento nuevo `brecha` en `Sonidos`, provisional sintetizado;
  - los ojos se apagan un poco.
- Golpearle en la brecha hace el daño normal (1). **No hay multiplicador ×3.** B tiene 3 de vida, así que hacen falta
  1–2 brechas, según cuántos golpes del combo quepan en 0,8 s. Es repetición a propósito: la lección se practica.

### Interacción, equipo e iconos

- **`Interactuable`** (`scripts/escenario/interactuable.gd`, `Area3D`):
  - `texto_clave` (la clave del texto, no el texto) y la señal `interactuado`;
  - radio `Medidas.radio(3)` = 1,75 m (el prompt dice 1,8 m; se usa la convención de radios);
  - el jugador elige el más cercano **que tenga delante** (producto escalar con su frente > 0,3);
  - un único aviso a la vez, flotando sobre el objeto (`Label3D` o un control proyectado), con el icono.
- **Botón Y contextual:** si hay un `Interactuable` elegido, `interactuar` lo activa; si no, Y abre el menú de equipo
  como hoy. En teclado, **E** interactúa e I o Tab siguen abriendo el menú. `interactuar` es una acción nueva en
  `Controles`, con Y y E. El conflicto con `equipo` (Y) se resuelve así: el menú solo se abre si no había nada que
  activar.
- **Piezas obtenidas:**
  - `Equipo` gana un conjunto `obtenidas` y `obtener(pieza)`;
  - el menú de equipo solo ofrece las obtenidas (más «nada» en arma y defensa);
  - la demo empieza con todo obtenido, que es lo que pasa hoy: no cambia nada para ella;
  - el tutorial empieza solo con la coraza;
  - `armado` del prompt = «lleva arma y escudo». Se deduce de `Equipo`, no es un `bool` aparte;
  - la señal `equipo_cambiado` se añade si no existe.
- **Acciones del prompt → acciones existentes** (no se renombra nada):

  | Prompt | Acción | Mando Xbox | Teclado |
  |---|---|---|---|
  | `mover` | `mover_*` | stick izquierdo | WASD |
  | `atacar` | `atacar` | X | J o clic izquierdo |
  | `bloquear` | `defender` | **RT** (no LB) | K o clic derecho |
  | `interactuar` | `interactuar` (nueva) | Y | E |
  | `confirmar` | `confirmar` (nueva; solo en paneles con el árbol en pausa) | A | Espacio o Intro |

- **`IconosEntrada`** (autoload nuevo), como en el prompt, apartado 5.1:
  - familias `XBOX`, `PLAYSTATION` y `TECLADO`; se fuerza `XBOX`;
  - `familia_actual` y la señal `familia_cambiada` quedan preparadas;
  - `formatear(texto) -> String` cambia `{accion}` por BBCode `[img]`;
  - SVG neutros generados por script en `juego/ui/iconos/xbox/` (A, B, X, Y, LB, RB, **RT**, stick), sin logotipos;
  - tablas de PlayStation y teclado rellenas, aunque todavía sin iconos.
- **Textos:** `juego/datos/textos.csv`, el formato de traducciones de Godot (columnas `keys,es`). Se leen con `tr()` y
  pasan por `formatear()`. Claves: las del apartado 8 del prompt, con estos cambios:
  - **fuera** `tut_bloqueo` y `ui_continuar` (ya no hay panel congelado);
  - **nuevas** `tut_proteger` = «{bloquear} Protegerte» y `tut_contraatacar` = «{atacar} Contraatacar».

  Ningún texto del tutorial se escribe a mano en escenas o scripts. Los textos que ya existen en la demo se quedan como
  están: migrarlos no entra en esta tarea.

### Interfaz (se amplía `Interfaz`; no se crea otra)

- `mostrar_aviso(texto, segundos)`: abajo en el centro, no bloquea. Puede reutilizar o sustituir `Interfaz.mensaje()`.
- `mostrar_mensaje_narrativo(texto)`: centrado en el tercio superior, serif si la hay (si no, la fuente por defecto con
  más tamaño). Entra en 0,6 s, se queda 3,5 s y sale en 0,8 s. No bloquea.
- `mostrar_panel(texto, estilo)`: modal; pausa el árbol y espera `confirmar` (aceptado a partir de 0,8 s). Estilo
  `"pergamino"` (fondo de papel envejecido hecho con `StyleBox`); el estilo `"tutorial"` queda preparado.
- **Barras de cine** (*letterbox*): entran y salen en 0,4 s.
- **`ContadorEsperanza`**: arriba a la derecha, simétrico a los rombos de vida, que están en (34, 34) desde la esquina
  superior izquierda. Mismo margen, altura y escala. Icono de llama y número. Oculto hasta la primera llamita (o visible
  si `EstadoJuego.esperanza > 0`, por ejemplo al llegar a la demo).
- **En el tutorial se oculta la chuleta de controles** (la ayuda de abajo a la izquierda): contradice enseñar paso a
  paso. En la demo sigue.
- La interfaz ya va en `PROCESS_MODE_ALWAYS`.

### Esperanza

- **Autoload `EstadoJuego`** (nuevo; un autoload no es `static var`, así que cumple la regla de memoria):
  - `esperanza: int`, `sumar_esperanza(n)` y la señal `esperanza_cambiada(total: int)`;
  - `checkpoint` (posición y giro);
  - indicadores `cinematica_ruinas_vista`, `leccion_bloqueo` y `esperanza_vista` (si ya salió el mensaje);
  - `reiniciar_partida()`, que lo pone todo a cero. Lo llama «Reiniciar», desde la pausa o con R.
- La esperanza se conserva al morir (provisional, como dice el prompt) y al pasar a la demo.
- **`LlamaEsperanza`** (`escenas/llama_esperanza.tscn`, `Area3D`):
  - llama blanca pequeña a 0,8 m de altura, con vaivén;
  - `OmniLight3D` blanca tenue y partículas;
  - se mueve hacia el jugador cuando está a menos de `Medidas.radio(4.5)` = 2,5 m, y se recoge a `Medidas.radio(0.7)`
    = 0,6 m;
  - la llamita del desvío **vale 1**, como las demás (antes 2; cambiado en `curar-tutorial-esperanza-menus`).

### Checkpoints y muerte

- Puntos de reaparición: Inicio (11, 40), CP1 (30,3, 8) y CP2 (76, 26). Los CP son `Area3D` invisibles que se activan
  al pasar y guardan su punto en `EstadoJuego`.
- `Jugador._reaparecer()`: si hay checkpoint en `EstadoJuego`, va a él. Si no, sigue el comportamiento actual (el
  marcador `reaparicion` más cercano), que es el que usa la demo.
- La muerte sigue como hoy:
  - `caer_bocabajo` y «Has caído»;
  - fundido;
  - en el tutorial, reaparición en el checkpoint.
- Al reaparecer:
  - se reinician los enemigos **vivos** de la zona donde murió: vuelven a su puesto con la vida llena;
  - los muertos siguen muertos;
  - las llamitas recogidas se conservan y las que no se recogieron siguen donde cayeron.
- **Muerte en Z4 tras la cinemática:**
  - reaparece en CP2 sin cinemática;
  - B espera en su puesto tras la espalda del aliado (`SecuenciaRuinas.RONDA_B` ≈ (82,1, 22,4)) y se activa cuando
    el jugador está a menos de 6 m;
  - la lección de ⑭ solo vuelve a salir si no estaba superada.
- **Zonas de enemigos en el tutorial:** `Enemigo.en_mi_zona()` hoy usa `Nivel.ZONAS`. Se generaliza para que el nivel
  activo responda `zona_en(p)` (por ejemplo, un nodo del grupo `mapa` que implementan `Nivel` y `NivelTutorial`).
  En el tutorial, las zonas Z2 y Z4 son círculos o polígonos. Los esqueletos usan además su `correa`.

### Cámara (se amplía `CamaraIso`; no cambia el encuadre base)

- `enfocar(punto, duracion)`, `volver_al_jugador(duracion)` y `ajustar_zoom(factor, duracion)`, con *ease-in-out*.
  `ajustar_zoom` multiplica el nivel de zoom actual y se combina con los tres niveles que ya existen.
- Encuadres especiales:
  - despertar (①);
  - combate de Z2 (+15 %);
  - cinemática: objetivo, el aliado (83, 21,5), con un ligero acercamiento, el mismo ángulo y 1,2 s.

### Atmósfera (F6)

Como en el prompt, apartado 5.12, en un `WorldEnvironment` propio del tutorial. El estilo «atardecer sombrío» de la
demo no se toca.
- **Noche:** ambiente azul profundo y bajo, niebla volumétrica tenue (el renderizador es Forward+, el de serie), ACES,
  *glow* suave, viñeta (la de la demo) y desenfoque de profundidad lejano moderado.
- **Luna:** `DirectionalLight3D` fría desde el noroeste, con sombras.
- **Haces de luna** en los cuatro puntos del prompt. Luces cálidas con parpadeo por ruido.
- **Partículas:** luciérnagas en los cinco puntos del prompt, y brasas y humo en la hoguera. `FogVolume` en el arroyo.
- **Vegetación:** 2–3 variantes de árbol low-poly hechas por código en Godot, como `Decorado`. Los del fondo con
  `MultiMeshInstance3D`.
- **Cuerpos:**
  - 8 instancias del caballero en el fotograma 39 de `caer_bocabajo`, con materiales oscurecidos y desaturados por
    *override*;
  - en los 7 de decorado se ocultan la espada y el escudo, y al lado van **piezas rotas hechas por código en Godot**
    (hoja corta con guarda y medio escudo astillado), apagadas.
- **Decorado** del campamento, carro, armero, árbol hueco, faroles, brasero y antorcha: mallas low-poly por código en
  Godot, con la paleta de la biblia. En F1 son cajas de *greybox* y en F6 se cambian.
- **Audio:** se usa el autoload `Sonidos`, con eventos nuevos y provisionales sintetizados (grillos, viento, brasas,
  búho, arroyo, huesos, `aviso_ataque`, `brecha`, `esperanza`, pasos en tierra, madera y piedra). Además, una lista en
  `docs/niveles/tutorial_01_audio.md` con lo que hace falta en CC0 y su carpeta `juego/audio/<evento>/`, como en
  `juego/audio/LEEME.md`. **No se descarga nada.** Los ambientes en bucle (grillos, viento, arroyo, brasas) necesitan
  emisores 3D en bucle: si `Sonidos` no los tiene, se le añade `reproducir_bucle(evento, nodo)`.

### Valores de ajuste (todos `@export` en el script que los usa; ajustables)

| Parámetro | Valor | Dónde |
|---|---|---|
| Radio de interacción | `Medidas.radio(3)` = 1,75 m | `Interactuable` |
| Ventanas de parry y defensa perfecta | las actuales (0,3 s y 0,2 s; enfriamiento 0,75 s desde la tarea `revisa-parry`) | `Jugador` (sin cambios) |
| Recuperación tras un tajo del esqueleto | 0,5 s (la de la demo; la brecha de 0,8 s se descartó) | `Esqueleto.t_recuperacion` |
| Aturdimiento tras la defensa perfecta | el actual (2 s) | sin cambios |
| *Hitstop* | el actual (`Efectos.parada`) | sin cambios |
| Daño del jugador | 1 por golpe (lo actual) | sin cambios |
| Esqueleto de Z2: vida | 3 | instancia |
| Esqueleto de Z2: velocidad | 1,6 m/s (el caballero armado corre a 2,66) | `vel_persecucion` de la instancia |
| Esqueleto de Z2: preparación del tajo | ≈ 0,4 s, como en la demo (`ritmo_aviso` 0,5; antes 0,26) | instancia |
| Esqueleto de Z2: cadencia | 2,0 s | instancia |
| Daño de los esqueletos | 1 rombo (de 4 con coraza) | lo actual |
| B: vida | 3 | instancia |
| B: cadencia | 2–3 s (`paciencia` 2,0–3,0) | instancia |
| B: giro con guardia | 180°/s = 3,14 rad/s (`giro_guardia`) | instancia |
| B: aproximación inicial | 60 % de su velocidad durante 3 s | secuenciador |
| Lección de ⑭: cámara lenta / brecha | 0,1× (máx. 4 s reales) / 0,5× | secuenciador |
| Llamita: imán / recogida / altura | 2,5 m / 0,6 m / 0,8 m | `LlamaEsperanza` |
| Correa del esqueleto de Z2 | 9 m | instancia |
| Activación de B tras reaparecer | 6 m | `NivelTutorial` |

### Casos límite

- **Pausa** durante el despertar, la cinemática o la lección: la pausa congela el árbol; los `Tween` de cámara y del
  secuenciador también se pausan. La interfaz sigue.
- **Menú de equipo** durante la cinemática, la lección o el panel: no se abre. Durante el combate sí, como en la demo.
- **Quitarse el arma o el escudo en el menú después de recogerlos:** está permitido. El trigger ③ ya está desactivado
  (se desactiva al recoger por primera vez, no se mira `armado`). Sin escudo no se puede superar la lección de ⑭,
  así que la lección espera: el aviso cambia a `tut_proteger` igualmente y no hay castigo especial.
- **Túnica y bastón:** no se obtienen en el tutorial y el menú no los ofrece.
- **Morir durante la secuencia ⑬:** no puede pasar; el jugador está bloqueado y nadie le ataca.
- **Morir durante la lección de ⑭:** `time_scale` vuelve a 1 **antes** del fundido. Reaparece en CP2 y se aplica la regla
  de Z4.
- **`Efectos.parada()` pone `time_scale` a 1 al acabar:** con cámara lenta activa, se rompería. Que el *hitstop*
  restaure el valor anterior, no 1. Hay prueba (ver «Pruebas»).
- **Reiniciar** (R, Back o la pausa): recarga `tutorial.tscn` y `EstadoJuego.reiniciar_partida()`.
- **Interactuar con dos objetos cerca:** gana el más cercano que tenga delante; nunca salen dos avisos.
- **Intentar salir del mapa, rodar o saltar contra los límites o el cauce:** las paredes invisibles lo impiden.
  `punto_seguro` sigue funcionando por si acaso (caer por debajo de −6 m).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Bloqueo, parry y contraataque | Se reutiliza el sistema actual: guardia en RT; parry = atacar con la guardia; defensa perfecta = alzar la guardia 0,2 s antes. El tutorial enseña bloquear y contraatacar en la brecha | El modelo del prompt (LB, parry al pulsar, ×3): obligaba a reescribir el combate y sus pruebas. Reglas solo para el tutorial: enseñarían controles que luego no valen | Álvaro |
| Enemigos | Los esqueletos actuales con arte (sin escudo en Z2; con escudo A y B), con valores del tutorial | Sustitutos con primitivas: peores y más trabajo | Álvaro |
| Interactuar y menú de equipo | Y contextual (interactúa si hay aviso; si no, menú) + piezas obtenidas | Desactivar el menú en el tutorial; usar LB para interactuar | Álvaro |
| Escena | `tutorial.tscn` nueva y principal; la demo queda como escena de pruebas (`-- --demo`) | Meterlo dentro de la demo: su geometría orgánica no encaja con las zonas rectangulares de `Nivel` | Álvaro |
| Lección de ⑭ | Cámara lenta en el primer ataque de B con «{bloquear} Protegerte», y en la brecha «{atacar} Contraatacar» | El panel congelado del prompt: enseña sin el peligro delante | Álvaro (propuesta de Claude) |
| Brecha | 0,8 s legible (escudo bajado, «clonc», ojos apagados) en todos los esqueletos con escudo | Solo en el tutorial; dejarlo como estaba | Álvaro (propuesta de Claude) |
| Fases | Un SPEC; `/game-implement` hace una fase y para; Álvaro guarda con `/game-commit` | Una tarea por fase; todo seguido | Álvaro |
| Final ⑮ | «Continuará…» 3 s, fundido y se carga la demo | Solo el aviso; volver a empezar | Álvaro |
| Daño en rombos | 1 rombo por golpe | 15 % o 20 % de la vida: la vida son rombos enteros | Claude |
| Sin ×3 de contraataque | Daño normal en la brecha; B necesita 1–2 brechas | ×3: viene del modelo de combate descartado | Claude |
| Valores de ajuste | `@export` en cada script | `ajustes_combate.tres`: el proyecto ya usa `@export` | Claude |
| Terreno | Malla de rejilla con alturas desde las formas y colisión cóncava; caminos pintados en el sombreador | `Nivel` con cajas: no da caminos curvos ni un cauce | Claude |
| Oclusión | Todo lo que tapa al caballero se vuelve casi transparente (12 %), en todo el juego; sin silueta de rayos X | Árboles bajos en el lado de la cámara: rompen el bosque cerrado. Translúcido al 25 % con silueta amarilla: a Álvaro no le gustó | Álvaro (tras probar la F1) |
| Decorado | Mallas por código en Godot, como `Decorado` | Scripts de Blender: demasiado coste para piezas de escenario sencillas | Claude |
| Clips del prompt | `defender` → `guardia` / `bloquear`; `ataque1` → `atacar_1_estocada`; `caer` → `caer_bocabajo` | | Claude |
| Chuleta de controles | Oculta en el tutorial | | Claude |

## Impacto en lo existente

- **Cambian:**
  - `project.godot`: escena principal y autoloads `EstadoJuego` e `IconosEntrada`; la traducción `textos.csv`.
  - `Controles`: acciones `interactuar` y `confirmar`.
  - `Arranque`: `--demo`.
  - `Equipo`: `obtenidas` y `obtener()`.
  - `Interfaz`: aviso, mensaje narrativo, panel, barras de cine, contador de esperanza, ocultar la chuleta y menú solo
    con piezas obtenidas.
  - `CamaraIso`: `enfocar`, `volver_al_jugador` y `ajustar_zoom`.
  - `Jugador`: reaparecer en el checkpoint, Y contextual, señal `equipo_cambiado` y estado bloqueado o guionizado.
  - `Enemigo` y `Esqueleto`: `en_mi_zona` generalizada, brecha de 0,8 s legible, alzarse, modo guionizado y reinicio.
  - `Efectos.parada`: restaura el `time_scale` anterior.
  - `Sonidos`: eventos nuevos y bucles.
- **Nuevos:**
  - `escenas/tutorial.tscn` y `escenas/llama_esperanza.tscn`;
  - `scripts/escenario/nivel_tutorial.gd`, `interactuable.gd` y `checkpoint.gd`;
  - el secuenciador `scripts/escenario/secuencia_ruinas.gd`;
  - `scripts/nucleo/estado_juego.gd` e `iconos_entrada.gd`;
  - `scripts/interfaz/contador_esperanza.gd`;
  - `juego/datos/textos.csv` y `juego/ui/iconos/xbox/*.svg`, más el script que los genera, en `utilidades/`.
- **Pruebas que pueden dejar de valer:**
  - `estrategia` y `acoso` (recuperación del esqueleto de 0,5 a 0,8 s);
  - `equipo` (menú con piezas obtenidas: en la demo todo está obtenido, así que no debería cambiar);
  - `prueba_proyecto` (escena principal y autoloads);
  - cualquier guion que dé por hecho que la escena principal es la demo.

  Revísalas y ajústalas.
- **Documentación:**
  - `docs/niveles/tutorial_01.md`: documento del nivel, actualizado con lo construido;
  - `docs/niveles/tutorial_01_mapa.png`: copia del mapa;
  - `docs/niveles/tutorial_01_audio.md`;
  - `juego/README.md`: escena principal, controles con E / Y para interactuar, árbol de `tutorial.tscn`;
  - `CLAUDE.md`, «Estado actual»;
  - `docs/arquitectura.md`: los autoloads nuevos;
  - `docs/esqueleto.md`: la brecha.

## Arte y sonido

- **Sin modelos nuevos en Blender ni clips nuevos.** Se reutilizan:
  - `caballero_v3_animado.glb`: jugador, aliado y cuerpos;
  - `esqueleto_v1_animado.glb` y `esqueleto_sin_escudo`.
- Variantes por *override* de material en Godot: aliado azul noche `#2E4A7A` en la capa y el penacho; cuerpos
  oscurecidos y desaturados. **El `.glb` no se edita.**
- Pieza nueva por código en Godot: armas rotas, terreno, árboles, rocas, tiendas, carro, armero, troncos, árbol hueco,
  faroles, antorcha, brasero, puente, pilares en ruinas y arco roto. Low-poly suavizado y paleta de
  `docs/biblia_arte.md`, con la regla de color del nivel (blanco solo en la esperanza).
- Holguras: no aplica (no se tocan animaciones).
- Sonidos: eventos nuevos provisionales en `Sonidos` (ver «Atmósfera») y su lista para CC0.
- Referencias: [`recursos/tutorial_01_mapa.png`](recursos/tutorial_01_mapa.png) y el prompt.

## Plan de implementación (una fase por ejecución de `/game-implement`)

1. **F1 Greybox.**
   - `tutorial.tscn` como escena principal y `--demo`.
   - `NivelTutorial`: terreno con cauce, meseta y rampa; caminos pintados; puente; paredes del cauce; troncos de borde
     y paredes invisibles; árboles de fondo provisionales; rocas, pilares y objetos como cajas.
   - `Marker3D` `B01`…`B15`, `CP1`, `CP2` e `Inicio`.
   - Jugador con la coraza y armado (de momento), y cámara.
   - Tramado de copas.
   - Guion `tutorial_recorrido`.
2. **F2 Interacción, equipo, iconos y mensajes.**
   - `IconosEntrada`, iconos SVG, `textos.csv` y las acciones `interactuar` y `confirmar`.
   - `Equipo.obtenidas` y el menú filtrado.
   - `Interactuable`; aviso, mensaje narrativo y panel.
   - Beats ① (despertar, levantarse, desarmado), ② (recoger), ③ (no salir desarmado) y ⑦ (pergamino, CP1 solo como
     marca).
   - Chuleta oculta.
3. **F3 Combate 1 y esperanza.**
   - `EstadoJuego` y `LlamaEsperanza`; `ContadorEsperanza`, mensaje de la primera vez y tintineo.
   - Esqueleto de Z2 con alzarse, correa y valores del tutorial; `aviso_ataque`.
   - Beats ⑥, ⑧, ⑨ y ⑩. `ajustar_zoom` +15 %. Red de seguridad «{atacar} Atacar».
4. **F4 Brecha, secuencia y lección.**
   - Brecha legible en `Esqueleto`; ajustar `estrategia` y `acoso`.
   - `Efectos.parada` respetando el `time_scale`.
   - `enfocar` y `volver_al_jugador`; barras de cine.
   - Aliado y modo guionizado de A y B; secuenciador ⑬; lección ⑭; emisor de choques ⑪; fin ⑮ con paso a la demo.
5. **F5 Checkpoints y muerte.** CP1 y CP2 en `EstadoJuego`; reaparición en el checkpoint; reinicio de los enemigos
   vivos de la zona; `en_mi_zona` generalizada; regla de Z4 tras la cinemática; Reiniciar = `reiniciar_partida()`.
6. **F6 Atmósfera y decorado.**
   - `WorldEnvironment` nocturno, luna, haces, luces cálidas, partículas y `FogVolume`.
   - Árboles definitivos; decorado del campamento, cuerpos y armas rotas; aliado azul.
   - Emisores de ambiente; `docs/niveles/tutorial_01_audio.md`.
   - Actualizar la documentación.

## Criterios de aceptación

**F1**
- [x] **CA1** — `tutorial.tscn` arranca al lanzar el juego, y `-- --demo` arranca la demo. · *Cómo se comprueba:* `prueba_proyecto` + Álvaro. · ✔ `prueba_proyecto · escena_inicial`; `reinicio` lanzado sin escena arranca en la demo (F1)
- [x] **CA2** — El piloto recorre B01→B15 por el camino sin atascarse en menos de 3 min de juego. · *Cómo se comprueba:* guion `tutorial_recorrido`. · ✔ `tutorial_recorrido`: ① → ⑮ en ≈ 50 s, sin atascos (F1)
- [x] **CA3** — No se puede salir de lo transitable: el piloto empuja contra 8 puntos del borde y contra las dos orillas del cauce, y el caballero no cruza ninguno ni baja de Y = −0,2 fuera del puente. · *Cómo se comprueba:* guion `tutorial_limites`. · ✔ `tutorial_limites` (10 bordes, con saltos y volteretas) (F1)
- [ ] **CA4** — En los 15 beats y en los tres niveles de zoom no se ve vacío detrás de los límites, y el caballero no queda tapado por copas. · *Cómo se comprueba:* capturas por beat con el piloto (`arte/previews/tutorial/`) revisadas + Álvaro. · Fotos en `arte/previews/tutorial/` (vista cenital + 15 beats × 3 zooms), revisadas por Claude; **falta que las vea Álvaro**

**F2**
- [x] **CA5** — `IconosEntrada.formatear("Pulsa {atacar}")` produce el `[img]` del icono X de Xbox, y una marca desconocida se deja tal cual y avisa. · *Cómo se comprueba:* prueba unitaria `prueba_iconos.gd`. · ✔ `prueba_iconos · formatear` (y tablas completas, cambio de familia) (F2)
- [x] **CA6** — Todas las claves usadas por el tutorial existen en `textos.csv`, y ningún script ni escena del tutorial lleva texto visible escrito a mano. · *Cómo se comprueba:* prueba unitaria `prueba_textos.gd` (busca `tr("…")` y claves). · ✔ `prueba_textos` (13 claves, sin texto a mano; validada metiendo un texto a mano y una clave inexistente) (F2)
- [x] **CA7** — Empieza tendido, se levanta (con un movimiento o a los 4 s) y sale el aviso de mover. Desarmado, atacar y defender no hacen nada. · *Cómo se comprueba:* guion `tutorial_inicio`. · ✔ `tutorial_inicio` (levantarse con movimiento y solo a los 4 s; aviso con el icono del stick) (F2)
- [x] **CA8** — Recoger en ② equipa espada y escudo (visibles en el modelo, `Equipo` con las dos obtenidas) y desactiva ③. Antes de recogerlas, cruzar ③ hace retroceder y avisa. · *Cómo se comprueba:* guion `tutorial_inicio`. · ✔ `tutorial_inicio` (F2)
- [x] **CA9** — Y con un objeto delante interactúa y no abre el menú; sin objeto, abre el menú, que solo ofrece piezas obtenidas. En la demo, el menú ofrece todo como antes. · *Cómo se comprueba:* guiones `tutorial_inicio` y `equipo`. · ✔ `tutorial_inicio` y `equipo` (en la demo, Y abre el menú y se tienen las 5 piezas) (F2)
- [x] **CA10** — El pergamino pausa el juego, enseña el icono de X y no se cierra antes de 0,8 s. · *Cómo se comprueba:* guion `tutorial_inicio` + captura. · ✔ `tutorial_inicio` + `arte/previews/tutorial/f2/09_09_pergamino.png` (F2)

**F3**
- [x] **CA11** — Cruzar ⑧ alza al esqueleto en 1,5 s; no ataca antes. Si el jugador se aleja más de la correa, vuelve a su sitio con la vida llena. · *Cómo se comprueba:* guion `tutorial_combate1`. · ✔ `tutorial_combate1` (se alza en 1,5 s pegado a él sin atacar; fuera de la correa vuelve a su sitio con la vida llena) (F3)
- [x] **CA12** — Al matarlo suelta una llamita. Recogerla pone `esperanza = 1`, muestra el contador (arriba a la derecha, con el mismo margen que la vida) y el mensaje una sola vez. La llamita del desvío suma 2 (total 3) y no repite el mensaje. · *Cómo se comprueba:* prueba unitaria de `EstadoJuego` + guion `tutorial_combate1` + captura. · ✔ `prueba_estado_juego` + `tutorial_combate1` (contador simétrico medido, mensaje una vez, desvío = 3) + `arte/previews/tutorial/f3/05_contador_y_mensaje.png` (F3)
- [x] **CA13** — Sin haber leído el pergamino, 6 s sin atacar con el esqueleto activo hacen salir «{atacar} Atacar». · *Cómo se comprueba:* guion `tutorial_combate1`. · ✔ `tutorial_combate1` (a los 5,5 s no, a los 6 s sí) (F3)

**F4**
- [~] **CA14** — ~~Tras un tajo bloqueado, el esqueleto con escudo queda 0,8 s sin guardia, con el escudo bajado y el sonido `brecha`; un golpe en ese tiempo le hiere.~~ · **Descartado por Álvaro (2026-12-09):** el ataque y la recuperación de los esqueletos se quedan como en la demo (0,5 s); la ventana de «Contraatacar» de ⑭ es esa recuperación. `estrategia` ya prueba el castigo en ella.
- [x] **CA15** — Un *hitstop* durante la cámara lenta no devuelve `time_scale` a 1. · *Cómo se comprueba:* prueba unitaria o guion. · ✔ `tutorial_ruinas` (parada durante 0,5× deja `Recursos.escala_tiempo` y `Engine.time_scale` en 0,5; validada poniendo 1 en `Efectos.parada`) (F4)
- [x] **CA16** — La secuencia ⑬ se reproduce entera: A muere, el aliado cae, la cámara vuelve, B pasa a IA. Al repetir tras morir, no se reproduce. · *Cómo se comprueba:* guion `tutorial_ruinas`. · ✔ `tutorial_ruinas` (A muere, el aliado tendido, cámara de vuelta, B en IA, emisor apagado; volver a cruzar no la repite, validada rompiendo) + `arte/previews/tutorial/f4/01–04` (F4)
- [x] **CA17** — En el primer ataque de B, `time_scale` = 0,1 con el aviso `tut_proteger` hasta alzar la guardia. Tras el primer bloqueo, aviso `tut_contraatacar` en la brecha. El piloto gana a B bloqueando y contraatacando. · *Cómo se comprueba:* guion `tutorial_ruinas`. · ✔ `tutorial_ruinas` (0,1× + aviso en tiempo real hasta la guardia; bloqueo → 0,5× + «Contraatacar»; el piloto mata a B) + `f4/05_leccion_proteger.png`, `f4/06_leccion_contraatacar.png` (F4)
- [x] **CA18** — Cruzar ⑮ muestra «Continuará…» y carga la demo con la esperanza conservada. · *Cómo se comprueba:* guion `tutorial_ruinas`. · ✔ `tutorial_ruinas` (sigue en la demo: escena `demo.tscn` y esperanza igual) + `f4/07_continuara.png` (F4)
- [ ] **CA19** — La cinemática se entiende sin texto. · *Cómo se comprueba:* Álvaro jugando.

**F5**
- [x] **CA20** — Morir en Z2 tras CP1 reaparece en CP1 con el esqueleto de Z2 reiniciado si seguía vivo. Morir en Z4 reaparece en CP2 sin cinemática, y B espera en su puesto tras la espalda del aliado (`RONDA_B` ≈ (82,1, 22,4); antes decía (83,5, 20,4), de la composición anterior a la F4) hasta que el jugador está a 6 m. La esperanza se conserva. · *Cómo se comprueba:* guion `tutorial_muerte`. · ✔ `tutorial_muerte` (25 comprobaciones: CP1 y CP2 se guardan; reaparece en el checkpoint con la vida llena y mirando hacia delante; el esqueleto vivo vuelve sano a su puesto y el muerto sigue muerto; la llamita sin recoger sigue en su sitio; esperanza conservada; morir en la lección devuelve el tiempo a 1; B espera y a 6 m ataca). Validada rompiendo: sin checkpoint, sin reiniciar enemigos, reiniciando también a los muertos, esperanza a 0 al morir, B sin vista reducida, zonas vacías (F5)
- [x] **CA21** — Reiniciar pone `EstadoJuego` a cero y vuelve a ①. · *Cómo se comprueba:* guion `tutorial_reinicio` (nuevo; `reinicio` se queda en la demo). · ✔ `tutorial_reinicio` (R con CP2, esperanza 3 y todo visto → `EstadoJuego` a cero, tendido en ① y desarmado); validada quitando `reiniciar_partida()` de R. Unitaria `prueba_estado_juego · reiniciar_partida` (checkpoint incluido) (F5)

**F6**
- [ ] **CA22** — El nivel se lee de noche sin forzar la vista; las luces cálidas y blancas guían a cada objetivo; la única luz blanca pura es la de las llamitas. · *Cómo se comprueba:* capturas por beat + Álvaro. · `tutorial_atmosfera` (ninguna luz blanca salvo las llamitas; luces cálidas que parpadean; rastro de luciérnagas a la salida) y `tutorial_decorado` (solo brillan las brasas, en naranja; los cuerpos, apagados) + capturas `arte/previews/tutorial/f6a/` y `f6b/` (15 beats × 3 zooms), revisadas por Claude; **falta que lo vea Álvaro jugando**
- [ ] **CA23** — Rendimiento: ≥ 60 fps a 1080p en el PC de Álvaro en los puntos más cargados (campamento y Z4). · *Cómo se comprueba:* contador de fps + Álvaro. · `tutorial_rendimiento` con ventana a 1920×1080 en el PC de desarrollo (RTX 4060): 179 fps en el campamento y 180 en Z4, con el decorado completo (F6b); **falta medirlo en el PC de Álvaro**

**Siempre**
- [x] **CA24** — `pruebas.bat` en verde al cerrar cada fase, sin `ERROR` de Godot ni fugas al cerrar. · *Cómo se comprueba:* `pruebas.bat`. · ✔ en verde al cerrar cada fase; la última, tras la F6b: 0 fallos en 169 s, sin `ERROR` ni fugas

## Pruebas

- **Unitarias nuevas:**
  - `prueba_iconos.gd`: `formatear`, marcas desconocidas, tablas de las tres familias completas;
  - `prueba_textos.gd`: claves que existen y nada escrito a mano;
  - `prueba_estado_juego.gd`: esperanza, señal, `reiniciar_partida`;
  - en `prueba_equipo.gd`: `obtenidas` y el menú que filtra.
- **Guiones nuevos** (cargan `tutorial.tscn`): `tutorial_recorrido`, `tutorial_limites`, `tutorial_inicio`,
  `tutorial_combate1`, `tutorial_ruinas` y `tutorial_muerte`.
- **Ajustados:** `estrategia` y `acoso` (brecha), `equipo`, `reinicio` y `prueba_proyecto`.
- **Romper a propósito para validar cada prueba.** Por ejemplo:
  - quitar una pared invisible: `tutorial_limites` debe fallar;
  - dejar atacar desarmado;
  - no desactivar ③;
  - poner `time_scale = 1` en `Efectos.parada`;
  - reproducir la cinemática siempre;
  - poner a 0 la esperanza al morir;
  - borrar una clave del CSV;
  - escribir un texto a mano en una escena.

## Riesgos

- **Tamaño:** es la tarea más grande hasta ahora. Las paradas por fase lo contienen; si una fase se alarga, se puede
  partir en dos (F1a terreno, F1b límites y oclusión) anotándolo en `PROGRESO.md`.
- **Oclusión** de copas con la cámara isométrica en un bosque cerrado: lo más arriesgado de F1. Se valida con capturas.
- **Rendimiento** de la niebla volumétrica, los haces y los cientos de árboles: `MultiMesh` y sombras solo en la luna;
  si no llega a 60 fps, se baja la calidad de la niebla.
- **`time_scale` compartido** entre *hitstop*, cámara lenta del aliado y lección: un único punto que lo gestione
  (por ejemplo `Efectos`, con una pila de valores) evita que uno pise al otro.
- **Las pruebas actuales dan por hecho la demo:** hay que revisarlas al cambiar la escena principal.
- **Ruta del presagio (⑥)** fuera de cámara: se ajusta con capturas.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. La línea `perg_01_ambiente` es PROVISIONAL: la reescribirá Álvaro.

## Historial

- 2026-12-10 — Tarea `mejora-tutorial` (`juego/tasks/mejora-tutorial/SPEC.md`): se quita el pergamino de ⑦, así que **CA10** deja de
  aplicarse y **CA13** queda sustituido (el aviso «{atacar} Atacar» sale en cuanto el esqueleto de ⑧ está de pie y se va
  al primer ataque, sin la espera de 6 s); `PostePergamino` y `FarolPergamino` pasan a `PosteSendero` y `FarolSendero`.
  Además, el acabado del decorado (madera, tiendas, armas rotas, suelo, árboles, puente y ruinas).
- 2026-12-09 — F6b implementada y tarea **implementada**: decorado low-poly por código (`DecoradoTutorial`: tiendas
  rasgadas, troncos, armero roto, estandarte con la estrella, hoguera, carro, cajas, faroles, antorcha, brasero, huesos,
  arbustos, árbol hueco, pilares y arco); las cajas de *greybox* quedan solo como colisión. Cuerpos (`CuerpoCaido`):
  8 tendidos en el fotograma 39 de `caer_bocabajo`, más el sentado de ④, con materiales apagados por *override* y armas
  rotas al lado de los 7 de decorado. Decisiones técnicas: no hay clip de sentarse, así que el de ④ es la pose de reposo
  con las piernas giradas al frente, la cabeza gacha y la espalda contra un tronco **muerto** (una copa lo tapaba); el
  bosque deja una «vista libre» sin copas hacia la cámara en el sentado y el estandarte (`MapaTutorial.VISTAS`); las
  copas varían también de matiz (hacia oliva). Guion nuevo `tutorial_decorado`. Quedan para Álvaro CA4, CA19, CA22 y
  CA23.
- 2026-12-09 — F6 partida en dos tandas con parada (F6a atmósfera, F6b decorado), aprobado en el plan. F6a
  implementada: noche (ACES, niebla volumétrica, luna del noroeste), 4 haces, 5 luces cálidas con parpadeo, brasas,
  humo, luciérnagas, niebla del arroyo, ambientes en bucle, búho, pasos por suelo y silencio de 2,5 s al morir B.
  Guiones `tutorial_atmosfera` y `tutorial_rendimiento` (≈ 180 fps a 1080p en el PC de desarrollo).
  Tras la primera revisión de Álvaro: foco pálido de luna que sigue al caballero, rastro de luciérnagas que marca la
  salida del campamento (`RASTRO_SALIDA`) y hoguera con llamas de verdad y luz rojiza fuerte con sombras.
- 2026-12-09 — F5 implementada (checkpoints, reaparición, reinicio de los enemigos vivos de la zona, regla de Z4,
  zonas del nivel activo). CA20 y CA21 cumplidos. Decisiones técnicas: los checkpoints miden por distancia (Node3D,
  como `Interactuable`), van en orden y solo valen en su escena (si no, pasarían a la demo); B espera en `RONDA_B`, no
  en (82,3, 22,2) ni (83,5, 20,4); zonas del tutorial: el claro (círculo de la correa, 9 m) y la meseta de las ruinas;
  guion nuevo `tutorial_reinicio` en vez de ampliar `reinicio` (que juega la demo). Además, `GuionJugador` saca de
  `Jugador` lo de tenderse, levantarse y andar solo.

- 2026-12-09 — Tarea `curar-tutorial-esperanza-menus` (Álvaro): **se quita la lección ⑭** (sin cámara lenta, desaturado
  ni avisos; B pelea como un esqueleto normal tras la cinemática: el parry se aprende mirando), el fogonazo del parry
  del aliado pasa a 0,5 s, la llamita del desvío **vale 1** y el equipo pasa a Start (Y cura). Lo que dicen ⑭ y el
  valor 2 del desvío queda sustituido por esa tarea (ver `juego/tasks/curar-tutorial-esperanza-menus/SPEC.md`).
- 2026-12-09 — F4, segunda corrección de Álvaro: el parry del aliado pasa de defensa perfecta (se le veía quieto y A se
  aturdía de pronto) a **parry de ataque**: responde al golpe de A con un tajo que lo manda 1,1 m atrás, y acto seguido B
  lo mata por la espalda; A se desmorona después. También: la ventana de «Contraatacar» de ⑭ ya no se da por cerrada
  antes de haber visto a B en su recuperación (con la parada del bloqueo, a veces se cerraba sin dejar contraatacar).

- 2026-12-09 — F4, corrección de Álvaro al probarla: la escena no se entendía (el aliado acababa junto a los árboles y
  B entraba de lejos). Ahora el aliado pelea en el centro de la plaza entre los dos esqueletos, en línea de través en la
  pantalla, y el caballero se para más cerca, en la misma fila (ver «⑬ Secuencia del aliado»). Emisor a 40 m.

- 2026-12-09 — F4 implementada (escala de tiempo única, cámara `enfocar`/`volver_al_jugador`, barras de cine,
  desaturado, aliado azul, emisor de choques, secuencia ⑬, lección ⑭, fin ⑮ con paso a la demo). Cambios de Álvaro al
  aprobar el plan: **fuera la «Brecha legible»** (CA14 descartado; el apartado queda sin efecto) y el esqueleto del claro
  ataca al ritmo de la demo (`ritmo_aviso` 0,5, preparación ≈ 0,4 s, en vez de ≈ 0,8 s: tan lento, el parry costaba
  más). Desviación técnica: el caballero anda solo en ⑫ con `Jugador.caminar_a()` (estado `GUION`), no con
  `Controles.forzado`, que es la vía del piloto. El azul del aliado se adelanta de la F6. El trigger ⑮ pasa de z = 12,4 a
  z = 13: a 12,4 empiezan las rocas del derrumbe y el cuerpo del caballero apenas llegaba. CA19 queda para Álvaro.

- 2026-12-09 — F3 implementada (presagio, esqueleto que se alza, combate 1, esperanza, desvío). CA11–CA13 cumplidos. Cambio: la
  ruta del presagio va por una arboleda muerta (troncos sin copa) al norte del sendero, porque bajo las copas no se veía; otra
  arboleda muerta junto al árbol hueco deja ver la llamita del desvío desde el camino. Pendiente del visto bueno de Álvaro.

- 2026-12-08 — F2 implementada (interacción, equipo obtenido, iconos, textos; beats ① ② ③ ⑦). CA5–CA10 cumplidos.
- 2026-12-08 — F1 probada por Álvaro: transparencia mayor de lo que tapa al caballero y sin silueta de rayos X, en todo el juego
  (ver «Oclusión»).
- 2026-12-08 — aprobada por Álvaro.
- 2026-12-08 — creada a partir de `tutorial1/tutorial_01_prompt.md` y del mapa. Decisiones de Álvaro: combate actual,
  esqueletos existentes, Y contextual con piezas obtenidas, escena nueva y principal, lección en el momento del golpe,
  brecha legible en todo el juego, fases con paradas y paso a la demo al final.
