# Curarse con esperanza, tutorial sin cámara lenta y nuevos botones de menú

- **Tarea:** `curar-tutorial-esperanza-menus`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-09 · **Última revisión:** 2026-12-09
- **Rama:** `tarea/curar-tutorial-esperanza-menus` (worktree `.claude/worktrees/curar-tutorial-esperanza-menus/`)

(El nombre llegó como `CURAR_TUTORIAL_ESPERANZA_MENUS` y se normalizó a `curar-tutorial-esperanza-menus`.)

## Petición original

> - Vamos a modificar algunas cosas. La ralentización del tiempo durante el tutorial de parry, lo vamos a eliminar,
>   simplemente tras caer el otro caballero, nos enfrentamos al esqueleto de manera normal. El tutorial queda implícito
>   al ver al caballero hacer un parry, sin necesidad de evidenciarlo y facilitarlo al jugador.
> - La esperanza que encontramos a medio camino, oculta, ahora mismo da 2 esperanzas, debería dar solo una.
> - Vamos a cambiar la asignación de botones de menú. El menú de pausa irá al select (en lugar del start). El menú de
>   equipo irá al start (en lugar del Y).
> - El botón Y servirá para curar 4 puntos de salud (que serán mejorables más adelante). Curarse consume una
>   esperanza. Si se está al máximo de vida, no surtirá efecto.

## Resumen

Cuatro cambios pequeños y relacionados:

1. **Ruinas del tutorial:** desaparece la lección de bloqueo a cámara lenta. Cuando cae el aliado, el esqueleto B pelea
   como uno normal. El fogonazo de cámara lenta del parry del aliado se queda y dura más (0,5 s).
2. **Llamita oculta del árbol hueco:** vale 1 en vez de 2.
3. **Mando:** pausa en Select/Back, equipo en Start. Reiniciar sale del mando.
4. **Curar con Y:** un gesto breve que gasta 1 esperanza y cura 4 rombos (hoy, la vida entera). Con la vida llena o
   sin esperanza no hace nada.

## Experiencia de juego buscada

- **Ruinas:** el jugador ve al aliado hacer un parry (subrayado por el fogonazo de 0,5 s) y aprende mirando. Después,
  el combate con B es suyo, sin textos, sin congelar el tiempo y sin ayudas: el tutorial queda implícito.
- **Curarse:** la esperanza deja de ser solo un número: es lo que te mantiene en pie. Curarse es un gesto de recogimiento
  (≈ 0,7 s) que te deja expuesto: hay que buscar el momento, como con el frasco de Estus en *Dark Souls*. Si te golpean
  antes de que surta efecto, no pierdes la esperanza (castiga sin frustrar). Se ve un destello blanco (el blanco es el
  color de la esperanza, `docs/biblia_arte.md`) y se oye un sonido cálido.
- **Menús:** Start abre el equipo y Select la pausa, como en muchos juegos de acción recientes; Y queda libre para la
  acción más importante fuera del combate: curarse.

## Alcance

- **Incluye:**
  - quitar la lección de bloqueo (⑭ del tutorial) y todo lo que solo existe para ella;
  - alargar el fogonazo del parry del aliado a 0,5 s;
  - llamita del desvío a valor 1;
  - nuevo mapa de botones de menú (mando) y quitar reiniciar del mando;
  - curación con Y (mando) y F (teclado): reglas, componente del jugador, clip `curar`, sonido, destello, interfaz;
  - actualizar textos, chuleta de controles, iconos, pruebas y documentación afectadas.
- **No incluye** (que nadie lo añada por su cuenta):
  - mejoras de la curación (subir lo que cura, más usos, objetos): «mejorable más adelante» queda como un parámetro;
  - un aviso o lección de tutorial que enseñe a curarse (Álvaro prefiere el tutorial implícito; si hace falta, otra tarea);
  - pasar la vida a puntos (se descartó: ver «Decisiones»);
  - cambiar qué pasa con la esperanza al morir (sigue la decisión provisional de `tutorial-v1`: se conserva);
  - las fases F5 y F6 de `tutorial-v1`.

## Diseño

### 1. Ruinas: sin lección de bloqueo

En `SecuenciaRuinas` (`juego/scripts/escenario/secuencia_ruinas.gd`):

- **Fuera la lección (⑭):** las fases `PROTEGER`, `RESULTADO`, `CONTRAATACAR` y `SUPERADA`, el enum `Fase` entero si se
  queda vacío, `_al_atacar_b`, `_fin_camara_lenta`, `_al_resolver_golpe_b`, `_superar`, la lógica de lección en
  `_process` y en `_al_morir_jugador`, la señal `leccion_superada` y los parámetros del grupo «⑭ Lección y B» que solo
  sirven a la lección: `escala_proteger`, `t_max_proteger`, `escala_contraatacar`, `desaturado`, `repeticiones`, e
  `intentos`. Nunca se desatura ni se pone el tiempo a 0,1× o 0,5× tras la cinemática, ni salen «Protegerte» o
  «Contraatacar».
- **B tras la cinemática es un esqueleto de espada normal:** conserva lo que no es lección: `vida_b` (3),
  `paciencia_b`, `giro_guardia_b`, `vista`, `correa`, la aproximación lenta de 3 s (`lento_b`, `t_lento_b`: es margen
  para recuperar el control, no ayuda), `dist_activar_b` y la llamita que suelta al morir. El grupo del inspector pasa a
  llamarse «⑭ B».
- **Fogonazo del parry del aliado:** `camara_lenta_parry` pasa de `Vector2(0.3, 0.25)` a `Vector2(0.3, 0.5)` (escala y
  segundos **reales**). No cambia ningún otro tiempo de la cinemática: la tabla «⑬ Tiempos» está en tiempo de juego y la
  cámara lenta solo estira lo que se ve. Comprobar en la hoja de fotogramas que el traspié de A y el ataque de B siguen
  leyéndose bien; si el golpe de B empieza aún dentro de la cámara lenta, es aceptable (se ve más dramático).
- `EstadoJuego.leccion_bloqueo` desaparece (y su reinicio). Los comentarios de cabecera de `SecuenciaRuinas` y
  `EstadoJuego` se actualizan.
- Textos `tut_proteger` y `tut_contraatacar` fuera de `datos/textos.csv` (y de la lista `CLAVES` de
  `prueba_textos.gd`; pasan a `FUERA`).
- `Interfaz.menu_bloqueado` sigue usándose en la cinemática y en el final; ya no en la lección.

### 2. Llamita del desvío

`TutorialCombate.VALOR_DESVIO` pasa de 2 a 1. Su luz más grande (`LUZ_DESVIO`) se queda: es lo que invita a desviarse.
Actualizar el comentario de `LlamaEsperanza.valor` («la del desvío del árbol hueco, 2») y el de la cabecera de
`TutorialCombate` (⑩).

### 3. Botones de menú

| Acción | Mando antes | Mando ahora | Teclado (sin cambios salvo curar) |
|---|---|---|---|
| `pausa` | Start | **Back / Select** (Share / Create en PlayStation) | Esc, P |
| `equipo` | Y | **Start** (Options en PlayStation) | I, Tab |
| `interactuar` | Y | Y (sin cambios) | E |
| `curar` (nueva) | — | **Y** | **F** |
| `reiniciar` | Back | **ninguno** (queda en la opción «Reiniciar» del menú de pausa) | R |

- **Y es contextual, como hasta ahora:** si hay algo delante con su aviso de interacción, Y interactúa y no cura; si no,
  cura. Lo resuelve `Interfaz` igual que hoy resuelve «interactuar» frente a «equipo» (`_input`, ≈ línea 234).
- Con el menú de equipo abierto: Start lo cierra (alterna), B / Retroceso lo cierra, y el botón de pausa también lo cierra
  (comportamiento actual de `pausa` sobre el equipo, se conserva).
- Con la pausa abierta, Start (equipo) no hace nada (ya es así: `not _pausa.visible`).
- Ni Y ni F curan con un menú, panel o pausa abierto, ni con `menu_bloqueado`, ni sin control del jugador.

### 4. Curar

**Reglas** (en una clase pura con pruebas unitarias, p. ej. `Curacion` en `scripts/personajes/` o `scripts/combate/`;
el nombre lo decide quien implemente):

- Se puede curar si: vida < vida máxima **y** esperanza ≥ `COSTE` (1) **y** el jugador está en `LIBRE`, en el suelo,
  vivo y con control.
- Lo que cura: `CURA` = **4 rombos** (ajustable; «mejorable más adelante»). La vida resultante es `mini(vida + CURA,
  vida_max())`. Con la vida actual (3, o 4 con coraza), equivale a llenarla.
- **Con la vida llena:** no pasa nada (no gasta, no hay gesto). Suena un «toc» sordo (`curar_no`).
- **Sin esperanza:** no pasa nada. Suena el mismo «toc» y el `ContadorEsperanza` parpadea dos veces (si no se ve
  porque la esperanza es 0, aparece un momento mostrando «0» y vuelve a ocultarse), para que se entienda por qué.

**El gesto** (estado nuevo del jugador, p. ej. `Estado.CURAR`; la lógica en un **componente** `Curacion`/`Curarse`
como `Carrera`, porque `jugador.gd` ya pasa de 900 líneas):

| Parámetro | Valor | ¿Ajustable? | Dónde |
|---|---|---|---|
| Duración del gesto | 17 fotogramas a 24 fps (≈ 0,71 s) | sí | clip `curar` + constante del componente |
| Fotograma en que surte efecto | 8 (≈ 0,33 s) | sí | constante del componente |
| Velocidad al andar durante el gesto | 30 % de la del equipo | sí | constante del componente |
| Cura | 4 rombos | sí | `Curacion.CURA` |
| Coste | 1 esperanza | sí | `Curacion.COSTE` |

- Al empezar: se baja la guardia, se suelta la carrera (`Carrera`) y se sigue fijado al enemigo si lo había (mirando
  hacia él). Se puede andar despacio; no se puede atacar, rodar, saltar, correr ni alzar la guardia hasta el final del
  gesto. Sin búfer: Y solo cuenta pulsada en `LIBRE`.
- **En el fotograma 8:** se gasta la esperanza (`EstadoJuego.gastar_esperanza(1)`, nueva, devuelve `bool`), sube la
  vida, se emite `vida_cambiada`, destello blanco (reutilizar `LlamaEsperanza._destello_en` o sacarlo a `Efectos`),
  sonido `curar` y una vibración suave del mando.
- **Si recibe un golpe antes del fotograma 8:** el gesto se corta (pasa a `HERIDO` como siempre), no cura y no gasta.
  Después del fotograma 8, la cura ya está hecha; el golpe se recibe normal.
- Morir, caer al foso o una cinemática (`tomar_control`) durante el gesto lo cortan sin curar si aún no surtió efecto.
- Funciona igual con coraza o túnica, con espada, bastón o sin arma, con o sin escudo, en el tutorial y en la demo.

### Casos límite

- **Vida 3/4 con coraza:** cura 1 (hasta 4). **Vida 1/3:** cura hasta 3.
- **Pulsar Y junto a la espada del tutorial con la vida baja:** recoge la espada (interactuar manda) y no cura.
- **Pulsar Y repetidamente:** durante el gesto, Y no hace nada (no se encadenan curas ni se gasta doble).
- **Esperanza 0 en la demo** (se llega sin esperanza si no se recogió ninguna): curar nunca funciona; es correcto.
- **Pausa durante el gesto:** se congela con el árbol (temporizadores del componente con `await esperar(s)` o
  contando `delta`; nada de `create_timer` real).
- **Reiniciar** (desde la pausa o R): la esperanza vuelve a 0 como hoy; si se reinicia a mitad del gesto, no queda nada
  colgando.
- **Fogonazo del parry + pausa:** `Efectos.camara_lenta` usa un temporizador que no se para en pausa
  (`process_always`), como ahora; no se cambia.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Unidad de curación | 4 rombos (hoy = llenar) | 1 rombo (más tenso, Claude lo recomendaba); pasar la vida a puntos (refactor de todos los daños) | Álvaro |
| Forma de curar | Gesto breve de ≈ 0,7 s, cancelable por golpe sin gastar | Instantáneo (botón de «no morir» en combate) | Álvaro |
| Reiniciar en el mando | Solo desde el menú de pausa (y R en teclado) | Mantener Select 1 s (complejidad, reinicios sin querer) | Álvaro |
| Fogonazo del parry del aliado | Se queda y dura 0,5 s reales a 0,3× | Quitarlo | Álvaro |
| Tecla de curar | F (junto a WASD, libre) | E (ya es interactuar); R (reiniciar) | Claude |
| Feedback de curación imposible | «toc» sordo; sin esperanza, además, el contador parpadea | Silencio (no se entiende por qué no cura) | Claude |
| Aproximación lenta de B | Se mantiene (3 s al 60 %) | Quitarla (B llega antes de que el jugador recupere el control) | Claude |
| Dónde va la lógica | Clase pura de reglas + componente del jugador | Todo en `jugador.gd` (> 900 líneas, regla de componentes) | Claude |
| Golpe durante el gesto | Corta sin gastar | Gastar igualmente (castiga demasiado para el tono cozy) | Claude (dentro de lo aprobado) |

## Impacto en lo existente

- `scripts/escenario/secuencia_ruinas.gd`: quitar ⑭, fogonazo a 0,5 s.
- `scripts/nucleo/estado_juego.gd`: fuera `leccion_bloqueo`; nueva `gastar_esperanza(n) -> bool` (emite
  `esperanza_cambiada`).
- `scripts/escenario/tutorial_combate.gd`: `VALOR_DESVIO = 1`. `scripts/escenario/llama_esperanza.gd`: comentario.
- `scripts/nucleo/controles.gd`: mapa nuevo (tabla del apartado 3) y comentario de cabecera.
- `scripts/interfaz/interfaz.gd`: Y contextual interactuar / curar; Start = equipo; chuleta de controles (líneas
  40–41): «Y / △ curar · Start equipo · Back pausa», teclado «F curar», sin «Back reiniciar».
- `scripts/interfaz/contador_esperanza.gd`: parpadeo de «sin esperanza».
- `scripts/nucleo/iconos_entrada.gd`: marcas nuevas `curar` (y / △ / F), `pausa` (back / Share / Esc) y `equipo`
  pasa a start / Options / I. Si alguna marca nueva usa un icono que no existe en `ui/iconos/xbox/` (`start.svg`,
  `back.svg`), generarlo con `utilidades/generar_iconos.gd`.
- `scripts/personajes/jugador.gd` (+ componente nuevo, + clase de reglas nueva), `scripts/personajes/animador.gd` si
  hace falta registrar el clip.
- `scripts/nucleo/sonidos.gd`: eventos `curar` y `curar_no` (provisionales sintetizados, como los demás) y carpetas
  `juego/audio/curar/`, `juego/audio/curar_no/` en `juego/audio/LEEME.md`.
- `datos/textos.csv`: fuera `tut_proteger`, `tut_contraatacar`.
- **Pruebas que dejan de valer y hay que cambiar:**
  - `pruebas/guiones/tutorial_ruinas.gd`: quitar `_leccion_y_combate` en su parte de lección (fotos
    `leccion_proteger` / `leccion_contraatacar`, fases, escalas); el fogonazo pasa a comprobarse con 0,5 s; el piloto
    sigue ganando a B bloqueando y contraatacando, ya a velocidad normal.
  - `pruebas/guiones/tutorial_combate1.gd:287`: tras el desvío la esperanza es **2**, no 3.
  - `pruebas/guiones/equipo.gd:65-68` y `tutorial_inicio.gd:103`: el equipo se abre con `JOY_BUTTON_START`, no Y.
  - `pruebas/guiones/reinicio.gd`: ya reinicia con la opción de la pausa y con R (no usa Back); añadirle que Back
    abre la pausa y no reinicia.
  - `pruebas/unitarias/prueba_estado_juego.gd` y `prueba_textos.gd`.
- **Documentación:** `CLAUDE.md` (estado: tutorial F4 sin lección de cámara lenta; curación; botones),
  `juego/README.md` (controles), `docs/caballero.md` (clip 23 `curar`), tabla de guiones de `juego/pruebas/LEEME.md`
  y el **historial de `juego/tasks/tutorial-v1/SPEC.md`** (la lección ⑭ y el valor 2 del desvío quedan sustituidos por
  esta tarea; en su apartado de la lección, una nota que remita aquí).

## Arte y sonido

- **Clip `curar`** en `arte/personajes/caballero/animaciones_v3.py` (solo para el caballero / hechicero: el mismo `.glb`;
  los enemigos no lo necesitan). 17 fotogramas a 24 fps, en el sitio:
  - f0–6: recogimiento: torso algo inclinado hacia delante, cabeza un poco gacha, brazos que bajan y se abren
    ligeramente hacia fuera (las manos llevan espada/bastón y escudo: la hoja apuntando hacia abajo y atrás, **sin
    tocar el suelo**; el escudo al costado, paralelo al cuerpo, **nunca hacia la cara**);
  - f7–9: pico: el pecho se abre un poco y el cuerpo sube unos centímetros (f8 = momento de la cura);
  - f10–16: vuelta suave a la pose de reposo, para enlazar con la locomoción.
  - Nada por encima del hombro (lección de la cabeza enorme).
- **Holguras** con `comprobar_choques.py -- curar` (coraza y túnica): todas ≥ 0 en escudo–yelmo, hoja–cabeza/coraza,
  hoja–suelo; con la túnica, bastón/mangas–rostro/sombrero, bastón–suelo. Lo que se mida sobre cruces ya existentes,
  como exceso (ver `docs/capitan.md`).
- Regenerar `arte/exportados/caballero/caballero_v3_animado.glb`, copiarlo a `juego/arte/caballero/` y `--import`
  (en el worktree, Godot de la carpeta principal; ver `.claude/skills/game-refine/rama_de_trabajo.md`).
- Hoja de fotogramas del clip con coraza y con túnica, para que Álvaro la valide.
- **Efecto:** destello blanco sobre el caballero (como al recoger esperanza, 0,5 s) y, opcional, unas chispas blancas
  que suben del pecho durante f6–10 (reutilizar las de `LlamaEsperanza`).
- **Sonidos:** `curar` (cálido, suave, campanilla grave + soplo; provisional sintetizado), `curar_no` (toc sordo y corto).

## Plan de implementación

1. **Llamita del desvío a 1** y prueba `tutorial_combate1` ajustada (esperanza 2 tras el desvío).
2. **Ruinas sin lección:** quitar ⑭ de `SecuenciaRuinas`, `EstadoJuego.leccion_bloqueo` y los textos; fogonazo a 0,5 s;
   adaptar `tutorial_ruinas`, `prueba_estado_juego`, `prueba_textos`. Hoja de fotogramas de la cinemática alrededor
   del parry.
3. **Botones de menú:** `Controles`, `Interfaz` (Start = equipo; Back = pausa; reiniciar fuera del mando), chuleta,
   `IconosEntrada`; adaptar los guiones `equipo`, `tutorial_inicio`, `reinicio`. Aquí Y aún solo interactúa.
4. **Reglas de curación** (clase pura) y `EstadoJuego.gastar_esperanza`, con pruebas unitarias.
5. **Clip `curar`** en Blender, holguras ≥ 0, `.glb` regenerado e importado, hoja de fotogramas.
6. **Componente de curación en el jugador:** estado, gesto, cancelación por golpe, cura en f8, destello, sonidos,
   parpadeo del contador, Y/F contextual en `Interfaz`. Guion nuevo `curar`.
7. **Verificación final:** `pruebas.bat` completo, criterios de aceptación, capturas y documentación.

## Criterios de aceptación

- [x] **CA1** — La llamita del desvío suma 1 (esperanza 2 tras el desvío en el recorrido del guion). · *Cómo:* guion `tutorial_combate1`.
- [x] **CA2** — Tras la cinemática de las ruinas no cambia nunca la escala de tiempo, no hay desaturado ni avisos
  «Protegerte» / «Contraatacar», y el piloto vence a B bloqueando y contraatacando. · *Cómo:* guion `tutorial_ruinas`
  (mide `Engine.time_scale` y `Recursos.escala_tiempo` en cada fotograma desde que se devuelve el control).
- [x] **CA3** — El parry del aliado pone 0,3× durante 0,5 s reales (±0,05) y luego vuelve a 1. · *Cómo:* guion `tutorial_ruinas`.
- [x] **CA4** — No queda rastro de la lección: ni `leccion_bloqueo`, ni `tut_proteger`/`tut_contraatacar`, ni las fases.
  · *Cómo:* `prueba_textos` (en `FUERA`), `prueba_estado_juego`, búsqueda en el código.
- [x] **CA5** — Mando: Back/Select abre y cierra la pausa; Start abre y cierra el equipo; Back ya no reinicia; R sigue
  reiniciando y la opción «Reiniciar» de la pausa también. · *Cómo:* guiones `equipo`, `ajustes`/`reinicio` (pulsando
  `JOY_BUTTON_BACK` / `JOY_BUTTON_START`) y una unitaria que inspeccione el `InputMap`.
- [x] **CA6** — Reglas de curación: cura `mini(vida + 4, max)`; no cura con vida llena ni sin esperanza; gasta 1 solo
  cuando cura; `gastar_esperanza` no baja de 0. · *Cómo:* unitaria `prueba_curacion.gd` y `prueba_estado_juego.gd`.
- [x] **CA7** — En juego, con vida 1/3 y 2 esperanzas, Y → gesto `curar`, en f8 la vida pasa a 3 y la esperanza a 1;
  durante el gesto no ataca ni rueda y anda al 30 %. · *Cómo:* guion nuevo `curar`.
- [x] **CA8** — Un golpe antes de f8 corta el gesto sin curar ni gastar; uno después no deshace la cura. · *Cómo:* guion `curar`.
- [x] **CA9** — Con la vida llena o sin esperanza, Y no hace nada salvo el «toc» (y, sin esperanza, el parpadeo del
  contador). · *Cómo:* guion `curar` (comprueba vida, esperanza, estado y que el contador se hace visible).
- [x] **CA10** — Junto a un interactuable (espada del tutorial), Y interactúa y no cura. F (teclado) cura igual que Y.
  · *Cómo:* guion `tutorial_inicio` y guion `curar`.
- [x] **CA11** — Clip `curar`: todas las holguras ≥ 0 (o sin exceso sobre cruces previos) con coraza y túnica. · *Cómo:* `comprobar_choques.py -- curar` y `-- render mago curar`.
- [x] **CA12** — `pruebas.bat` completo en verde, sin `ERROR` ni fugas. · *Cómo:* `pruebas.bat`.
- [ ] **CA13** — Se ve y se siente bien: la cinemática con el fogonazo más largo, el gesto de curar y el combate con B
  sin ayudas. · *Cómo:* hoja de fotogramas del clip y de la cinemática + **lo valida Álvaro jugando**.

## Pruebas

- **Unitarias nuevas o cambiadas:** `prueba_curacion.gd` (reglas; romper: que cure con vida llena o sin esperanza, que
  no recorte al máximo); `prueba_estado_juego.gd` (`gastar_esperanza`; romper: que deje la esperanza negativa); una de
  controles (romper: dejar `JOY_BUTTON_Y` en `equipo` o `JOY_BUTTON_BACK` en `reiniciar`); `prueba_textos.gd`.
- **Guion nuevo `curar`** (en la demo): CA7–CA10. Romper: quitar la cancelación por golpe; gastar antes de f8; dejar
  que cure con la vida llena.
- **Guiones cambiados:** `tutorial_ruinas` (romper: dejar `escala_proteger` activa o el fogonazo en 0,25 s),
  `tutorial_combate1` (romper: `VALOR_DESVIO` en 2), `equipo`, `tutorial_inicio`, `reinicio` / `ajustes`.

## Riesgos

- **Y contextual:** con algo interactuable cerca, el jugador que quiere curarse interactúa. Hoy pasa lo mismo con el
  equipo y se aceptó; en el tutorial, los interactuables están lejos de los combates.
- **Curar 4 rombos = vida llena:** con la vida actual, cada esperanza es una vida completa y puede hacer el juego muy
  fácil si hay mucha esperanza. Es un valor ajustable: revisar cuando haya más llamitas o más vida máxima.
- **Pose del clip con armas en las manos:** el gesto tiene que leerse con espada y escudo, que ocupan las dos manos,
  sin que la hoja toque el suelo ni el escudo vaya hacia la cara. Medir siempre.
- **Fogonazo de 0,5 s:** puede solaparse con el inicio del tajo de B; aceptable, pero revisar en la hoja de fotogramas.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye.)

## Historial

- 2026-12-09 — creada.
- 2026-12-09 — aprobada por Álvaro.
- 2026-12-09 — implementada (ver `PROGRESO.md`). Evidencias: CA1 `tutorial_combate1`; CA2–CA3 `tutorial_ruinas` (fogonazo
  0,5 s medido sin capturas; con `--capturas` solo se informa); CA4 `prueba_textos`, `prueba_estado_juego` y búsqueda en
  el código; CA5 `prueba_controles`, `equipo`, `tutorial_inicio`, `reinicio`; CA6 `prueba_curacion`,
  `prueba_estado_juego`; CA7–CA10 `curar` y `tutorial_inicio`; CA11 `comprobar_choques.py -- curar` (escudo–yelmo 2,6 cm,
  hoja–suelo 8,7 cm, túnica ≥ 1,7 cm; hojas `arte/previews/caballero/curar_hoja.png`, `curar_mago_hoja.png`); CA12
  `pruebas.bat` en verde (150 s). CA13 pendiente de Álvaro. Desviaciones: la hoja del clip va hacia fuera (no hacia
  atrás: atravesaba el suelo) y curarse cuenta como brecha para los enemigos. En CA7 la demo empieza con coraza (máx. 4):
  la cura llena la vida.
