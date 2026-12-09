# Progreso — tutorial-v1

Se implementa **una fase por ejecución** de `/game-implement tutorial-v1`. Al acabar una fase, para; Álvaro la prueba,
guarda con `/game-commit` y relanza para la siguiente.

## Pasos
- [x] 1. **F1 Greybox** — archivos:
  - nuevos: `scripts/escenario/mapa_tutorial.gd` (datos y geometría pura), `scripts/escenario/nivel_tutorial.gd`
    (construye el nivel), `arte/shaders/suelo_tutorial.gdshader`, `arte/shaders/copa.gdshader`, `escenas/tutorial.tscn`,
    `pruebas/datos/ruta_tutorial.gd`, `pruebas/unitarias/prueba_mapa_tutorial.gd`, `pruebas/guiones/tutorial_recorrido.gd`,
    `pruebas/guiones/tutorial_limites.gd`;
  - cambiados: `project.godot` (escena principal = tutorial; `[shader_globals] jugador_pos`), `scripts/nucleo/arranque.gd`
    (`--demo`; guiones `tutorial_*` en el tutorial, los demás en la demo), `pruebas/ejecutar.gd` (pasa la escena a
    Godot), `pruebas/unitarias/prueba_proyecto.gd` (`escena_inicial`), `juego/README.md`, `pruebas/LEEME.md`, `CLAUDE.md`.
  - pruebas: `prueba_mapa_tutorial` (medidas, beats transitables, recorrido libre, arroyo solo por el puente, alturas),
    `prueba_proyecto · escena_inicial`, guiones `tutorial_recorrido` y `tutorial_limites`. Validadas rompiendo:
    sin límites → `tutorial_limites` falla; sin puente → `tutorial_recorrido` falla; sin corte del arroyo → la unitaria
    falla; roca que tapa el paso → la unitaria falla; sin buscar al jugador → falla «las copas saben dónde está»;
    `--demo` devolviendo el tutorial → `escena_inicial` falla.
  - fotos: `arte/previews/tutorial/` (vista cenital y cada beat con los tres zooms).
- [x] 2. **F2 Interacción, equipo, iconos y mensajes** — archivos:
  - nuevos: `scripts/nucleo/iconos_entrada.gd` (autoload), `utilidades/generar_iconos.gd` y `ui/iconos/xbox/*.svg`,
    `datos/textos.csv`, `scripts/escenario/interactuable.gd`, `scripts/escenario/brillo_usable.gd`,
    `scripts/escenario/tutorial_inicio.gd` (beats ① ② ③ ⑦), `scripts/personajes/interaccion.gd` (componente del jugador),
    `scripts/interfaz/mensajes.gd` (componente de Interfaz: aviso, narrativo, flotante, panel);
  - cambiados: `project.godot` (autoload, traducción, `locale/fallback=es`), `controles.gd` (`interactuar`: E y Y;
    `confirmar`: Espacio, Intro y A), `equipo.gd` (`obtenidas`, `tiene`, `obtener`, `empezar_sin_armas`, `armado`),
    `jugador.gd` (estado `GUION`, `tomar_control`, `tumbar`, `levantarse`, `obtener_y_equipar`, `Interaccion`),
    `interfaz.gd` (Y contextual, menú bloqueado durante las escenas, `mostrar_chuleta`, `poner_negro`, reglas del menú
    solo con túnica o bastón), `camara_iso.gd` (`toma_desde`, `cortar_toma`), `sonidos.gd` (`armas_recoger`),
    `arranque.gd` (un guion que no compila falla al momento), `nivel_tutorial.gd`, `tutorial.tscn`;
  - pruebas: `prueba_iconos`, `prueba_textos`, `prueba_equipo · obtenidas`, `prueba_escenario · elegir_interactuable`,
    `prueba_proyecto · controles` (interactuar y confirmar), guion `tutorial_inicio` (33 comprobaciones), `equipo`
    (en la demo Y abre el menú y se tienen las 5 piezas); `tutorial_recorrido` y `tutorial_limites` llaman a
    `inicio.omitir()`. Validadas rompiendo: texto a mano, clave inexistente, icono cambiado, menú que ofrece lo no
    obtenido, elegir lo de detrás, Y que siempre abre el menú, panel sin espera, salida que no para, no levantarse
    solo, anclas de `Mensajes` (el panel salía arriba a la izquierda: lo cazaron las fotos y ahora hay prueba).
  - fotos: `arte/previews/tutorial/f2/`.
- [x] 3. **F3 Combate 1 y esperanza** — archivos:
  - nuevos: `scripts/nucleo/estado_juego.gd` (autoload `EstadoJuego`), `scripts/escenario/llama_esperanza.gd` +
    `escenas/llama_esperanza.tscn`, `scripts/interfaz/contador_esperanza.gd`, `scripts/escenario/tutorial_combate.gd`
    (⑥ ⑧ ⑨ ⑩), `pruebas/unitarias/prueba_estado_juego.gd`, `pruebas/guiones/tutorial_combate1.gd` (40 comprobaciones);
  - cambiados: `project.godot` (autoload), `enemigo.gd` (estados `DORMIDO` y `GUION`, `dormir`, `alzarse`, `guionizar`,
    señales `murio` y `alzado`, `rearmarse`; `esta_vivo()` falso dormido o en guion), `esqueleto.gd` (`ancla_correa`,
    `recupera_vida`, `avisa_con_sonido`, `brillo_aviso`), `camara_iso.gd` (`factor_zoom`, `ajustar_zoom`), `sonidos.gd`
    (`esperanza`, `aviso_ataque`, `huesos`; `audio/LEEME.md`), `interfaz.gd` (contador; «Reiniciar» llama a
    `EstadoJuego.reiniciar_partida()`), `controles.gd` (R igual), `mensajes.gd` (`narrativo_visible`),
    `mapa_tutorial.gd` (`ARBOLEDA_MUERTA`, `ARBOLEDA_HUECO`, `RUTA_PRESAGIO`, `en_arboleda_muerta`), `nivel_tutorial.gd`
    (crea `TutorialCombate`; variante de árbol muerto sin copa), `tutorial_recorrido.gd` y `tutorial_limites.gd`
    (apartan el combate), `prueba_mapa_tutorial.gd` (`ruta_del_presagio`).
  - validadas rompiendo: alzarse que pelea al subir, sin red de seguridad, contador a 40 px, desvío que vale 1, sin
    `recupera_vida`, mensaje repetido, zoom ignorado, sin sonido de aviso, señal de esperanza sin emitir, ruta del
    presagio que empieza en la arboleda. Todas fallaron como debían.
  - fotos: `arte/previews/tutorial/f3/` (presagio entre los troncos, alzándose, aviso, llamita, contador y mensaje).
  - cerrada: la llamita del desvío se ve desde el camino (`arte/previews/tutorial/f3/07_desvio_desde_el_camino.png`);
    batería completa en verde; CA11–CA13 marcados; CLAUDE.md y `pruebas/LEEME.md` al día.
- [x] 4. **F4 Secuencia y lección** (sin brecha legible: la descartó Álvaro) — archivos:
  - nuevos: `scripts/interfaz/cine.gd` (barras y desaturado), `arte/shaders/desaturar.gdshader`,
    `scripts/personajes/aliado.gd` + `escenas/aliado.tscn`, `scripts/escenario/emisor_choques.gd`,
    `scripts/escenario/secuencia_ruinas.gd` (⑪–⑮), `pruebas/guiones/tutorial_ruinas.gd` (38 comprobaciones);
  - cambiados: `recursos.gd` (`escala_tiempo`), `efectos.gd` (`poner_escala`, `camara_lenta`; `parada` restaura la
    escala vigente), `enemigo.gd` (`guionizar(atravesar)`, `desguionizar`, `guion_aturdir`, `morir_ya`), `esqueleto.gd`
    (señales `ataque_empezado` y `golpe_resuelto`, `en_recuperacion`, `guion_atacar`), `tutorial_combate.gd`
    (`ritmo_aviso` 0,5), `camara_iso.gd` (`enfocar`, `volver_al_jugador`), `interfaz.gd` (`cine()`, `menu_bloqueado`),
    `mensajes.gd` (avisos en tiempo real), `jugador.gd` (`caminar_a`, `en_destino`), `nivel_tutorial.gd` (crea
    `SecuenciaRuinas`; colisión del tablero del puente 1 cm más baja), `escenas/jugador.tscn` (`floor_block_on_wall`
    falso), `tutorial_combate1.gd` (preparación ≈ 0,42 s), `tutorial_recorrido.gd` y `tutorial_limites.gd` (apagan las
    ruinas), `prueba_textos.gd`.
  - validadas rompiendo: `parada` que deja la escala en 1, cinemática que se repite, lección sin cámara lenta, ⑮ que
    carga otra escena, aviso que se desvanece en cámara lenta. Todas fallaron como debían.
  - fotos: `arte/previews/tutorial/f4/` (pelea desde la entrada, barras, parry del aliado, aliado caído, lección
    «Protegerte» y «Contraatacar», «Continuará…»).
  - batería completa en verde (salvo el cierre brusco ocasional del motor en `reinicio`/`combate`, ver problemas).
- [x] 5. **F5 Checkpoints y muerte** (rama `tarea/tutorial-v1`, worktree `.claude/worktrees/tutorial-v1`) — archivos:
  - nuevos: `scripts/personajes/guion_jugador.gd` (componente: tenderse, levantarse, andar solo; sale de `jugador.gd`,
    que baja de 1020 a ≈ 980 líneas), `scripts/escenario/checkpoint.gd`, `pruebas/guiones/tutorial_muerte.gd` (25
    comprobaciones), `pruebas/guiones/tutorial_reinicio.gd` (6);
  - cambiados: `jugador.gd` (`guion`, `_reaparecer` en el checkpoint, señal `reaparecio`), `personaje.gd`
    (`zona_en` del nivel activo, grupo `mapa`), `enemigo.gd` (`reiniciar`, `cambiar_puesto`; zona del mapa),
    `esqueleto.gd` (`reiniciar` suelta el turno y el contraataque), `aldeano.gd` y `deambulante.gd` (zona del mapa),
    `nivel.gd` (grupo `mapa`), `nivel_tutorial.gd` (grupo `mapa`, `zona_en`, `Checkpoint` en CP1/CP2, reinicio de la
    zona al reaparecer), `mapa_tutorial.gd` (`zona_en`, `ZONA_CLARO`, `CHECKPOINTS`, `RADIO_CHECKPOINT`),
    `secuencia_ruinas.gd` (puesto de B en `RONDA_B`, `b_esperando`, regla de Z4 al reaparecer, `VISTA_B`),
    `estado_juego.gd` (`checkpoint_orden`, `checkpoint_escena`, `checkpoint_en`), `tutorial_inicio.gd` y los guiones
    `tutorial_inicio`/`tutorial_ruinas` (llaman a `jugador.guion.*`), `prueba_estado_juego.gd` (`checkpoints`),
    `prueba_mapa_tutorial.gd` (`zonas_y_checkpoints`);
  - validadas rompiendo: reaparecer sin checkpoint, orden de checkpoints, `reiniciar_partida` sin borrar el checkpoint,
    sin reiniciar enemigos, `reiniciar` que resucita a los muertos (cazó un fallo del guion: la segunda muerte era fuera
    de la zona), esperanza a 0 al morir, B sin vista reducida, zonas vacías, R sin `reiniciar_partida`. Todas fallaron.
  - fotos: ninguna (no cambia nada que se vea, salvo dónde se reaparece: lo mide el guion).
- [ ] 6. F6 Atmósfera y decorado
  - [x] 6a. **Atmósfera** — archivos: `escenas/tutorial.tscn` (entorno nocturno, niebla volumétrica, DOF, luna del
    noroeste), `atmosfera_tutorial.gd` (nuevo: haces, luces cálidas, brasas, humo, luciérnagas, niebla del arroyo,
    ambientes, búho, silencio al morir B), `luz_parpadeo.gd` (nuevo), `pasos_tutorial.gd` (nuevo), `mapa_tutorial.gd`
    (`HACES`, `LUCES_CALIDAS`, `LUCIERNAGAS`, `BUHO`, `suelo_en`), `sonidos.gd` (`reproducir_bucle`, 8 eventos con
    provisional), `nivel_tutorial.gd` (crea `Atmosfera`), `tutorial_inicio.gd` (sin el haz provisional);
    `docs/niveles/tutorial_01_audio.md` (nuevo), `audio/LEEME.md`, `pruebas/LEEME.md` — pruebas: unitaria
    `prueba_mapa_tutorial · atmosfera` (21); guiones nuevos `tutorial_atmosfera` (21) y `tutorial_rendimiento`.
    Roturas a propósito: luz cálida blanca, haz sin niebla, pasos siempre de tierra, sin silencio tras B, umbral de fps
    imposible: todas cazadas. Capturas: `arte/previews/tutorial/f6a/`.
  - [x] 6b. Decorado — archivos: `decorado_tutorial.gd` (una función por objeto, armas rotas, árbol hueco), `cuerpo_caido.gd` (nuevo), `nivel_tutorial.gd` (cada objeto con su malla y la caja oculta; vista libre en el bosque; `copas`), `mapa_tutorial.gd` (`VISTAS`), `liso.gdshader` (`emision`), `copa.gdshader` (matiz) — pruebas: guion nuevo `tutorial_decorado` (14 comprobaciones) — capturas `arte/previews/tutorial/f6b/`
- [x] 7. Verificación final — `pruebas.bat` en verde (0 fallos, 169 s); CA24 marcado; CA4, CA19, CA22 y CA23 quedan para Álvaro con su evidencia en el SPEC; docs: `docs/niveles/tutorial_01.md` (+ copia del mapa), `docs/arquitectura.md`, `juego/README.md`, `pruebas/LEEME.md`, `CLAUDE.md`; SPEC `implementada`

## Decisiones técnicas tomadas al implementar
- **`Interactuable` es un Node3D, no un Area3D** (el SPEC decía Area3D): se elige por distancia exacta desde
  `Interaccion`, sin sumar el grosor de la cápsula del caballero. Radio `Medidas.radio(3)`, «delante» = producto
  escalar > 0,3.
- **Y contextual** lo resuelve `Interfaz._input`: si `jugador.interaccion` tiene algo elegido, interactúa y consume la
  pulsación; si no, sigue al menú. Con un panel abierto, `Interfaz` consume todas las pulsaciones y solo `confirmar`
  (a partir de 0,8 s reales) lo cierra; al cerrar se ignoran los botones 0,2 s (Espacio y A también saltan).
- **Levantarse:** estado `GUION` del jugador; cada fotograma lleva «caer_bocabajo» a mano del 39 al 0 a 0,8×.
- **Armas del suelo:** copias de las `MeshInstance3D` hijas de `mano_R` y `mano_L` de una instancia del `.glb`, tumbadas
  90°; del lado del cuerpo que da a la cámara (detrás del cuerpo no se veían). Haz de luna provisional (SpotLight).
- **Textos con marcado:** `TutorialInicio.texto_pergamino()` junta las dos claves con `[i]…[/i]`; `prueba_textos`
  permite BBCode, `%s` y saltos de línea en las llamadas que enseñan texto, nada más.
- **Locale:** `internationalization/locale/fallback = "es"`: con el sistema en otro idioma, los textos salen en español.
- **Terreno:** rejilla de 0,5 m sobre el mapa + 15 m de margen (≈ 42.000 vértices). Fuera del dibujo (+2 m) no se mide
  nada: es bosque llano. Colisión cóncava solo dentro del dibujo (+1 m). El nivel se construye en ≈ 0,6 s.
- **Límites invisibles** con *marching squares* sobre la distancia con signo de cada vértice, con paredes de la altura
  del suelo −1 m a +4 m, que paran por las dos caras (`backface_collision`). El arroyo es «no transitable» salvo el
  tablero del puente, así que las orillas y los lados del puente salen solos.
- **Bosque:** primera fila con separación de 1,5 m en la franja de 0,6–1,4 m fuera del borde; relleno con 1,7 m.
  Los árboles a menos de 2,5 m del borde llevan tronco con colisión (cilindro de 0,25 m). Tres variantes (abeto, abeto
  alto y copa redonda) en 6 `MultiMeshInstance3D`.
- **Lo que tapa no tapa** (cambio pedido por Álvaro tras probar la F1, para todo el juego): `arte/shaders/no_tapar.gdshaderinc`
  (tramado de Bayer 4 × 4, círculo de 2,4 m en el plano de la pantalla, deja ver un 12 %, nunca por debajo de los pies
  + 0,25 m) incluido en `escenario.gdshader` (demo y rocas), `copa.gdshader` (árboles) y el nuevo `liso.gdshader`
  (objetos de greybox, puente, árbol hueco). Se calcula en coordenadas del mundo con `jugador_pos` y `camara_dir`, que
  pone `CamaraIso` cada fotograma (vale igual en el pase de sombras). Fuera la silueta de rayos X de
  `AparienciaJugador` (se conserva la copia de materiales: la necesita el tinte de la capa con la túnica). Prueba en
  `tutorial_recorrido`: los sombreadores reciben la posición y el caballero no tiene materiales con *stencil*.
- **Escena de cada guion:** `Arranque.escena_inicial(args)` es la única regla. La batería pasa la escena como argumento
  posicional de Godot para no construir el tutorial y tirarlo en cada guion de la demo.
- **El derrumbe** lo forman 4 rocas con colisión; la salida norte (rectángulo transitable) acaba en z = 9,6, detrás de
  ellas. El trigger ⑮ (z = 13 desde la F4) queda delante y se puede cruzar.
- `ruta_tutorial.gd` (recorrido de referencia y bordes) vive en `pruebas/datos/`: lo comparten la unitaria y los guiones.
- Iluminación y entorno de F1: una copia provisional del entorno de la demo, más oscuro y con una «Luna» fría. La noche
  de verdad es la fase 6.

- **F3:** `LlamaEsperanza` es un Node3D (recogida por distancia, como `Interactuable`), no un Area3D. El imán espera
  0,8 s tras aparecer (si no, al matar cuerpo a cuerpo se recogía al instante y no se veía).
- **F3, presagio:** la ruta del prompt iba bajo copas y no se veía. Se cambió la ruta y se plantó una arboleda muerta
  (troncos sin copa) al norte del sendero. Se ve unos 3 s en el tercio superior (lo mide el guion). **Pendiente de que
  Álvaro dé el visto bueno.** Dura 6,5 s en vez de 6.
- **F3:** sonido de aviso y ojos ×6 solo en el esqueleto del claro (`avisa_con_sonido`, `brillo_aviso`), no en la demo.
  Al morir, los ojos de todos los esqueletos se apagan.
- **F3:** «Reiniciar» y R ya ponen `EstadoJuego` a cero (adelanta parte de la F5).

- **F4, escala de tiempo:** un solo sitio la toca (`Efectos`): `Recursos.escala_tiempo` es la escala vigente; la parada
  congela a `min(0,05, escala)` y al acabar vuelve a ella, no a 1. `SecuenciaRuinas` la devuelve a 1 al salir del árbol.
- **F4:** los avisos y narrativos de `Mensajes` usan tweens que ignoran el `time_scale`: a 0,1× se desvanecían en medio
  segundo real.
- **F4:** el caballero anda solo en ⑫ con `Jugador.caminar_a()` (estado `GUION`), no con `Controles.forzado` (es la
  vía del piloto y se pisarían).
- **F4:** `EmisorChoques` avisa `adelanto` s antes de cada choque y A golpea el escudo del aliado a tiempo: la pelea en
  bucle suena y se ve a la vez.
- **F4:** el azul noche del aliado (`#2E4A7A`) se adelanta de la F6.
- **F4:** el silencio de 2,5 s del ambiente al morir B queda enganchado a la señal `b_murio` para la F6 (aún no hay
  ambiente).
- **F4:** trigger ⑮ a z = 13 (no 12,4): ahí empiezan las rocas y el cuerpo del caballero apenas llegaba.
- **F4, composición** (corrección de Álvaro tras probarla): aliado en el centro de la plaza entre A y B, en línea de
  través en la pantalla (`EJE_PELEA`); el caballero se para en la misma fila. En el bucle el aliado bloquea sin
  retroceder (antes se iba desplazando 0,2 m por choque hasta quedar encima de B). Emisor entre el aliado y A, oído
  hasta 40 m (a 45 m ya llegaba al claro). Lo comprueba `tutorial_ruinas` («el aliado pelea en medio…»).
- **F4, parry de ataque** (corrección de Álvaro): `Aliado.contraatacar()` (tajo 4 del combo desde el fotograma 5,
  impacto 4 fotogramas después, a la vez que el de A) sustituye a `parry()` + `estocada()`; A hace
  `Enemigo.guion_traspie(1,1 m, 0,7 s)` (sin estrellas; fuera `guion_aturdir`). B ataca a t = 2,35 y A se desmorona a
  t = 3,2. Lo comprueban tres puntos de `tutorial_ruinas` (tajo, retroceso de A, muerte del aliado < 1 s tras el
  parry), validados rompiendo. Hoja: `arte/previews/tutorial/f4/parry_secuencia.png`.
- **F4, ventana de «Contraatacar»:** el margen de 0,25 s reales se lo comía la parada del bloqueo y la lección se
  daba por superada sin dejar contraatacar (pasaba de casualidad). Ahora espera a ver a B en su recuperación
  (`_b_se_recupera`), con un tope de 3 s.
- **F4, atascos del caballero** (salieron al poner más cosas en el nivel; dependían del punto exacto que se pisaba):
  la colisión del tablero del puente iba a ras del terreno de las orillas y su arista paraba como una pared → 1 cm más
  baja. En la rampa de las ruinas, una cara del terreno cóncavo lo frenaba en seco → `floor_block_on_wall = false` en el
  jugador (sube pendientes suaves sin quedarse clavado en la unión de dos caras).

- **F5, checkpoints:** `Checkpoint` es un Node3D que mide la distancia (radio 3 m: cubre el ancho del sendero y de la
  hondonada), no un Area3D. Van en orden (volver a CP1 desde CP2 no lo sustituye) y se guardan con la ruta de su
  escena: sin eso, tras «Continuará…» el checkpoint del tutorial seguía en el autoload y en la demo se reaparecía en
  sus coordenadas. Solo se usa al morir (`_reaparecer(true)`); caer al vacío sigue yendo al último sitio pisado.
- **F5, reaparición:** el caballero mira hacia el frente del checkpoint (CP1, al claro; CP2, a la plaza). La señal
  `Jugador.reaparecio` sale con la pantalla aún en negro: así los enemigos se recolocan sin verse.
- **F5, zonas:** `Personaje.zona_en(p)` pregunta al nodo del grupo `mapa` (cacheado). En el tutorial antes caían en los
  rectángulos de la demo (por suerte, todos en `&""`). Claro = círculo de la correa (9 m), para no recortar lo que ya
  probaba `tutorial_combate1`; ruinas = la meseta sin la rampa (B no baja a la hondonada). CP2 queda dentro de las
  ruinas.
- **F5, B:** su puesto pasa a `RONDA_B` al soltarlo tras la cinemática (y en `_ya_vista`). Mientras espera tiene la
  vista a 6 m; al entrar el caballero en ellos, vuelve a 14 m (si no, lo perdía al apartarse un paso).
- **F5, CA21:** guion nuevo `tutorial_reinicio` en vez de ampliar `reinicio`: este juega la demo y el CA pide volver a ①.
- **F5, `GuionJugador`:** tomar y devolver el control siguen en `Jugador` (tocan sus búferes y su estado); el
  componente lleva lo que pasa mientras tanto. Los llamantes usan `jugador.guion.tumbar()` y demás.
- **F6, reparto:** la F6 va en dos tandas con parada entre ellas (aprobado en el plan): F6a atmósfera, F6b decorado.
- **F6a, haces:** `SpotLight3D` a 10 m sobre el suelo con `spot_attenuation = 0` (si no, a 10 m apenas llegaba luz) y
  ángulo `atan(radio / 10)`. El de ② sustituye al provisional de `TutorialInicio`. Sin sombras.
- **F6a, luces cálidas:** `LuzParpadeo` sin sombras (cinco omni con sombra cuestan mucho y con esta cámara apenas se
  notan); color (1, 0,55, 0,24). La prueba de «nada blanco» mira la saturación (< 0,15 = blanca) de toda `Light3D`
  visible fuera de una `LlamaEsperanza`.
- **F6a, entorno:** el de la escena del tutorial (la demo no se toca): ACES, ambiente azul 0,6, luna (0,62, 0,72, 1)
  1,25 desde el noroeste (norte = −Z), niebla volumétrica 0,012 con 50 m de alcance (la cámara está a 30 m), DOF lejano
  suave. La primera prueba (ambiente 0,42, luna 0,75) quedaba demasiado oscura en las capturas.
- **F6a, partículas:** `GPUParticles3D` con un cuadradito que mira a la cámara y una mancha radial generada
  (`GradientTexture2D`): con el cuadrado liso el humo se veía en bloques.
- **F6a, sonido:** `Sonidos.reproducir_bucle(evento, padre, db, distancia)` crea un `AudioStreamPlayer3D` hijo de
  `padre` con una copia del sonido en bucle; `callar()` también los corta (para salir sin fugas). Pasos por distancia
  recorrida (`PasosTutorial`, 0,62 m) y no por fotogramas de los clips: no toca `Jugador`. La prueba de piedra la cubre
  la unitaria (`suelo_en`): en el guion, entrar en las ruinas dispara la cinemática. La lista de bucles vivos se limpia
  con un bucle y no con `filter`: tras recargar la escena tiene nodos liberados, que no pasan un parámetro tipado
  (lo cazó `tutorial_reinicio` en la batería completa).
- **F6a, revisión de Álvaro (2026-12-09):** «demasiado oscuro», «no se ve la salida del primer claro», «la hoguera parece
  una brasita». Cambios:
  - foco pálido de luna que sigue al caballero (`LunaJugador`, `SpotLight3D` a 14 m desde el noroeste, círculo de
    7 m de borde muy suave, con sombras, sin rayo en la niebla);
  - `MapaTutorial.RASTRO_SALIDA`: seis nubecitas de luciérnagas (más grandes) desde dentro del campamento hasta la
    nube del sendero;
  - hoguera: llamas de partículas con mezcla aditiva y rampa amarillo-naranja → rojo (la primera prueba, con muchas
    partículas y brillo 2,2, se quemaba a una bola blanca, y el blanco es de las llamitas), luz más rojiza
    (1, 0,36, 0,12), 4,0 de energía, 12 m de alcance, con sombras, a 1,2 m (dentro de la caja de greybox se tapaba). El
    brasero sube a 4,5 para seguir siendo la luz cálida más fuerte, como pide el prompt.
- **F6a, «colisión invisible» tras el campamento (Álvaro):** era el carro volcado de ⑤, que por diseño invade la
  mitad oeste del sendero (prompt), pero de noche su caja de greybox oscura no se distinguía. Una sonda temporal
  (consulta de formas por toda la zona transitable entre el campamento y el carro) confirmó que no hay ninguna
  colisión oculta: solo carro, caja caída y armero. Se adelanta su malla definitiva (`DecoradoTutorial.carro()`,
  nuevo: caja de tablas bocabajo en madera clara, rueda en su eje, otra caída, varas); la caja queda solo como
  colisión. El resto del decorado sigue en la F6b.
- **F6a, CA23:** `tutorial_rendimiento` con ventana a 1920×1080 en este PC: ≈ 180 fps en campamento y ruinas
  (fotograma más lento 16,8 ms al empezar). Falta medirlo en el PC de Álvaro si es distinto.

- **F6b, cuerpos:** no hay clip de sentarse; el de ④ es `reposo` parado, con las piernas giradas 90° al frente (el
  muñeco no tiene rodillas), la cabeza gacha, los brazos caídos y el modelo bajado hasta la cadera. Los tendidos están
  en el fotograma 39 de `caer_bocabajo`, desplazados 0,45 m atrás para quedar centrados en su sitio. Los materiales se
  copian una vez por material original (`Recursos`, clave `cuerpo_<id>`): 50 % de luz y 60 % hacia el gris; la madera
  (ShaderMaterial) se apaga en sus dos colores. Son 9 `CuerpoCaido`: los 8 tendidos del SPEC y el sentado.
- **F6b, vista libre:** desde la cámara (azimut 45°, al sureste) las copas tapaban al sentado y al estandarte, incluso
  a 4–5 m (una copa alta tapa el suelo que tiene detrás). El árbol del sentado pasa a ser un tronco muerto y no se
  planta ningún árbol a menos de 2 m de `MapaTutorial.VISTAS` ni a menos de 6 m en un cono hacia la cámara.
  Sin ventana, el renderizador vacío devuelve las posiciones del MultiMesh a cero: la prueba lee `NivelTutorial.copas`.
- **F6b, decorado:** `liso.gdshader` gana un `emision` (por defecto negro) para las brasas de la hoguera, el brasero y
  la antorcha (naranja). Las lonas y prismas usan caras planas (`set_smooth_group(-1)`): con doble cara, el suavizado
  las anulaba. Las copas varían también de matiz hacia oliva (`copa.gdshader`: `tinte`, `mezcla_tinte`).
- **F6b, rendimiento:** con el decorado y los 9 cuerpos, 179 fps en el campamento y 180 en Z4 (1920×1080). Los cuerpos
  tienen la animación en pausa: no cuestan nada por fotograma.
## Problemas abiertos
- `jugador.gd` sigue grande (≈ 980 líneas, también por la carrera) aunque `GuionJugador` ya salió en la F5. Lo
  siguiente a sacar serían la defensa (guardia, parry, defensa perfecta) o el ataque en caída.
- F5: con la zona del tutorial rota a propósito (todo `&""`), salieron ~100 `ERROR: Parameter "material" is null` del
  renderizador vacío (`material_get_instance_shader_parameters`), ligados a mallas con `instance uniform`
  (`Geometria.marcar`: las rocas). En ninguna ejecución sana aparecen. Si vuelven a salir, mirar qué lee los
  parámetros por instancia de las rocas.
- (Resuelto en la F6b) Decorado definitivo: ya no quedan cajas de greybox a la vista.
- El zoom «lejos» enseña poco más que el normal (11 m de alto frente a 8,5): es el de la tarea `zoom`, no se toca.
- El motor se cierra de golpe al salir (código -1073741819) ≈ 1 de cada 15 veces en `reinicio`; la batería lo repite y
  suele pasar. Igual con y sin la interfaz de cine (medido 15 + 15): no lo trae la F4.
- CA19 (la cinemática se entiende sin texto) lo valida Álvaro jugando.

## Última sesión
2026-12-09 — F6b (decorado) y verificación final hechas en la rama `tarea/tutorial-v1`, sin commit. SPEC
`implementada`. Falta que Álvaro valide jugando CA4, CA19, CA22 y CA23, y guardar con `/game-commit tutorial-v1`
(que la fusionará en `main`).
