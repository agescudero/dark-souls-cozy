# CLAUDE.md — Proyecto videojuego "dark souls cozy"

## Qué es esto

Un videojuego hecho desde cero por Álvaro con Claude: acción en 3D con vista isométrica,
low-poly y personajes cabezones (muy en la línea de *Tunic*), ambientación de fantasía oscura
tipo *Dark Souls* pero "cozy". Protagonista: un caballero con espada, escudo y un gran yelmo que
le tapa la cara. Objetivo inmediato: **una demo jugable pequeña**. Objetivo a largo plazo: poder
publicarlo en Steam. Todo el stack es gratuito.

## Cómo trabajamos

- **Idioma:** español en conversación, comentarios, nombres de archivos y de objetos.
- **Reparto:** Álvaro es el director de arte y de diseño. **No modela ni anima, y no quiere aprender a hacerlo.**
  Claude programa, modela y anima por código siguiendo sus descripciones e imágenes de referencia.
- **Álvaro es desarrollador Java** (Spring, Maven/Gradle). Domina la programación, no el desarrollo de
  juegos ni el 3D: explica las decisiones propias de juegos y de 3D, no las de programación general.
- **Sé directo.** Si una idea tiene un problema técnico, dilo y propón alternativas. Cuando se atasque
  (técnica o creativamente) quiere un compañero con quien pensar, no solo una solución cerrada.
- **Enseña siempre el resultado visual** (render, hoja de vistas o GIF) antes de dar algo por bueno.
  Él valida a ojo; tú validas también con medidas (ver «Control de calidad»).
- Las decisiones de diseño grandes (mecánicas, estilo, motor) se consultan. Los detalles técnicos los decides tú.

## Flujo de trabajo por tareas (comandos `/game-*`)

Toda tarea no trivial pasa por dos etapas separadas y después se guarda:

| Comando | Etapa | Qué hace | Qué NO hace |
|---|---|---|---|
| `/game-refine NOMBRE_TAREA <petición>` | 1. Refinar | Crea la rama `tarea/NOMBRE_TAREA` desde `main` (en su worktree), analiza la petición, pregunta lo ambiguo, detecta contradicciones con lo existente, propone mejoras de diseño y escribe `juego/tasks/NOMBRE_TAREA/SPEC.md` hasta que Álvaro lo aprueba | No toca código, arte ni escenas |
| `/game-implement NOMBRE_TAREA` | 2. Implementar | En la rama de la tarea, ejecuta el SPEC aprobado en bucle (prueba → código → romper la prueba a propósito → corregir → verificar) hasta cumplir todos los criterios de aceptación con `pruebas.bat` en verde | No cambia el diseño por su cuenta ni hace commit |
| `/game-commit [pista]` | 3. Guardar | Commit en español; trae lo nuevo de `main` a la rama (merge, resuelve choques, repite pruebas) y la sube; si la tarea está terminada, la fusiona en `main`, la sube y borra la rama y su worktree | No fuerza el push ni reescribe la historia |

- **Ramas:** la carpeta principal del repo está **siempre en `main`** (Álvaro tiene ahí abierto Godot para probar).
  Cada tarea se trabaja en la rama `tarea/<T>`, en el worktree `.claude/worktrees/<T>/` (ignorado; Godot no lo ve).
  Nunca se cambia de rama en la carpeta principal. Procedimiento: `.claude/skills/game-refine/rama_de_trabajo.md`.
- Definiciones: `.claude/skills/game-*/SKILL.md`. Plantilla del SPEC: `.claude/skills/game-refine/plantilla_spec.md`.
- `NOMBRE_TAREA` en kebab-case, sin tildes: `ataque-cargado`, `jefe-arena`.
- Cada tarea tiene su carpeta `juego/tasks/NOMBRE_TAREA/`:
  - `SPEC.md`: qué se construye y por qué;
  - `PROGRESO.md`: bitácora de la implementación, para reanudar si se corta la sesión;
  - `recursos/`: imágenes de referencia.
- `juego/tasks/` lleva un `.gdignore`: Godot no importa ni exporta nada de esa carpeta.
- Estados del SPEC: `borrador` → `aprobada` → `en curso` → `implementada`. `/game-implement` solo arranca con un SPEC
  `aprobada` (o `en curso`, para reanudar) y sin preguntas abiertas que cambien lo que se construye.
- **El SPEC tiene que bastar por sí solo:** lo ejecuta otra sesión sin memoria de la conversación en que se refinó.
- Los cambios pequeños y evidentes (un valor, un fallo claro) pueden hacerse sin este flujo, directamente en `main`.
- `juego/tareas/` es anterior a este flujo (tarea programada del 7-12-2026); no se usa para tareas nuevas.

## Estado actual (diciembre 2026)

- Hecho: el caballero (modelo v3) con 33 animaciones exportadas (20 + `esprintar`, `ataque_carrera`, `curar`, `sacar`, `guardar`, los cuatro `*_libre` y los cuatro del memorial, solo suyas) en `arte/exportados/caballero/caballero_v3_animado.glb`.
  Ver `docs/caballero.md`. El mismo .glb lleva las piezas del hechicero v2 (túnica negra, capa y sombrero granates,
  cara negra, bastón; `docs/hechicero.md`). La v1 es el mago enemigo, exportado aparte y aún fuera del juego
  (`docs/mago_enemigo.md`).
- Motor: **Godot 4.7** (GDScript con tipos). Proyecto en `juego/`; ver `juego/README.md`.
- Hecho: demo jugable (teclado y mando): cámara isométrica ortográfica, locomoción con mezcla continua,
  salto variable sobre un foso, pilares escalonados, voltereta, combo de 5, defensa, vasijas y cajas rompibles.
- Hecho: esqueletos (`arte/personajes/esqueleto/`, `docs/esqueleto.md`) que usan el mismo muñeco y las mismas
  animaciones: tres de espada que persiguen y atacan cada segundo, y un arquero con clip propio `disparar`.
  3 golpes de vida; daño, muerte bocabajo y reaparición; guardia andando al 50 %, parry (atacar con la guardia
  alzada justo antes del golpe; si se falla, 0,75 s sin parry y un «tac»: tarea `revisa-parry`), defensa perfecta (alzar el escudo justo antes, desde abajo del todo; al soltarlo baja en 0,25 s y machacar defender solo bloquea: tarea `parry-esqueleto`), fijar enemigo, flechas que se clavan y pausa. Los esqueletos se cubren con el escudo y esperan una brecha.
  Al empezar a atacar, los de escudo hacen **parry** a los espadazos de frente hasta su impacto (brilla el canto del
  escudo, sin sonido desde `parry-esqueleto`): el caballero queda **aturdido 1 s** (estado `ATURDIDO`, componente `Aturdimiento`) y le entra el
  tajo. Por la espalda, la estocada en carrera y el ataque en caída sí entran (tarea `mejora-esqueletos`; guion `contraparry`).
- Hecho: equipo (menú con Start / Options, I o Tab): vestimenta coraza o túnica, arma espada o bastón, defensa escudo. El aspecto
  cambia mostrando u ocultando piezas. Coraza +1 rombo; túnica 3 de maná; bastón lanza bolas de fuego (explosión de
  1,5 m, 2 de daño). Cada pieza frena según su `Pieza.mod_velocidad` sobre `Equipo.VELOCIDAD_BASE` (coraza −0,2,
  escudo −0,1). Sonidos por evento (autoload `Sonidos`): provisionales sintetizados hasta que se pongan los WAV del paquete
  Sonniss GDC 2026 en `juego/audio/<evento>/` (ver `juego/audio/LEEME.md`).
- Hecho: ataque en caída (armas cuerpo a cuerpo, `Pieza.cuerpo_a_cuerpo`): tras un salto propio y a ≥ 0,95 m del suelo, atacar
  en el aire alza la espada y al aterrizar asesta un mandoble vertical de 2 de daño, imbloqueable, con onda de radio 1
  (clip `ataque_caida`).
- Hecho: nivel en cuatro zonas unidas por pasillos (`Nivel.ZONAS`, `Nivel.zona_en()`):
  - **inicio**: tranquila, con objetos rompibles; aquí empieza el caballero;
  - **ruinas**: la zona original;
  - **aldea**: 4 casas, pozo y 5 aldeanos;
  - **arena**: 2 esqueletos magos sobre pilares y 5 esqueletos sin escudo abajo.

  Los enemigos solo actúan dentro de su zona: **nadie sigue al caballero por un pasillo**. Ver `juego/README.md`.
- Hecho: esqueleto sin escudo (no se cubre) y esqueleto mago (túnica morada; clip `conjurar`; bola de fuego que el escudo
  para y que, si impacta, quita 2; 2 de vida). Ver `docs/esqueleto.md`.
- Hecho: aldeanos (`arte/personajes/aldeano/`, `docs/aldeano.md`; variantes sombrero y bufanda).
  - Con la coraza en radio 3, hacen una reverencia con un «hum»; con la túnica, se asustan con un «uoooh».
  - Al primer golpe huyen (y los vecinos cercanos con ellos).
  - Con 2 golpes mueren y el cuerpo se queda.
  - Capa de colisión `NEUTRALES`.
- Hecho: la realeza (`arte/personajes/realeza/`, `docs/realeza.md`): rey y reina, cada uno antes y después de la
  corrupción, sobre el mismo muñeco. Caras sin ojos ni boca, perfiladas con pinceladas de sombra; pelo en tiras con
  muelles; ropa que se mueve como tela (faldón y mangas con pliegues y muelles) y pasos cortos. Pasean
  (`Deambulante`) por la **sala del trono**, anexa a la zona de inicio: el probador de personajes. Tronos de madera
  oscura, oro y terciopelo (`arte/escenario/trono/trono_v1.py`). Su cara es el **rostro estándar** (`kit.rostro`,
  `docs/biblia_arte.md`): las caras van tapadas salvo que haga falta enseñarlas, y entonces así.
- Hecho: sombrero del hechicero v1.2: más grande, cabeza más pequeña; ala y copa flexibles con muelles (`docs/hechicero.md`).
- Hecho: todos los modelos suavizados (sombreado suave por ángulo y más lados, desde `kit.py`; ver `docs/biblia_arte.md`).
  Cambiar de enemigo fijado también con el stick derecho a los lados; arriba / abajo, zoom de la cámara en tres
  niveles (cerca, más a nivel · normal · lejos, más cenital; rueda o Re Pág / Av Pág; solo vista, `CamaraIso`). Pozo de la aldea con el interior como un agujero negro.
- Hecho: prueba del acabado final (`docs/biblia_arte.md`, «Acabado e iluminación»): texturas de ruido por código en
  personajes (al importar) y escenario (sombreador), agua con islotes y vegetación, iluminación nueva. Pluma y capa
  más blandas con viento relativo; faldones flexibles del hechicero (v1.3). Después: texturas a 1024 px sin
  pérdida con capa de detalle fino, y estilo más sombrío (paleta fría y apagada, atardecer, viñeta).

- Hecho: el capitán de la guardia (`arte/personajes/capitan/`, `docs/capitan.md`): el caballero v3 con capa de paño ocre
  y forro granate, pluma ocre mayor, laurel, charreteras, banda, medallas, cordón, borlas y escudo con torre. Los 20
  clips del caballero. Pasea por la sala del trono (nodo `Guardia/Capitan`, escala 1,08). El penacho del caballero es
  ahora `caballero_v3.penacho()`, que el capitán reutiliza más grande.

- Hecho: la corte (`docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`): alto sacerdote (sotana, tiara
  calada hasta las cejas, ínfulas), curandero (orondo, barba y herradura blancas, zurrón, frascos y hierbas) y hechicero
  oscuro (capucha con hueco negro sin luz, runas propias, flota, bastón con llama violeta que ilumina: `LuzLlama`).
  Pasean por la sala del trono (nodo `Corte`, `Deambulante`, clips `reposo`, `caminar`, `correr`). La tela y el pelo
  con muelles están ahora en el kit (`kit.faldon`, `kit.manga`, `kit.capa_larga`, `kit.cabellera`, `kit.tiras_pelo`);
  cada personaje de tela declara sus muelles en `MUELLES` y sus medidas en `medidas()` (ver `animaciones_v3.py`).
  `arte/kit/huella.py` saca una huella de un modelo para comprobar que una refactorización no lo cambia.

- Hecho: el **mago v2** (tarea `mago-v2`): la túnica del protagonista según la referencia de Álvaro; cada vestimenta
  trae su capa (`AparienciaJugador` ya no tiñe nada). Tela con muelles: ala, copa, capa (huesos por dentro de la tela),
  faldón con abertura, caída del cinturón, colgante y mangas.

- Hecho: **correr** (tarea `correr`): mantener el botón de esquivar corre a 1,4 × la velocidad del equipo (pulsarlo y
  soltarlo antes de 0,25 s sigue siendo la voltereta; `PulsacionEsquivar`, componente `Carrera`); la guardia lo corta,
  con fijado se corre mirando adonde se va y el salto mide lo mismo. Clip `esprintar` (tercer punto de la mezcla de
  marcha). **Estocada en carrera** (solo espada, tras ≥ 0,3 s corriendo; clip `ataque_carrera`): 1 de daño, empuje de
  1,5 m solo delante y, contra un escudo alzado, rompe la guardia (`Golpe.rompe_guardia`: aturde 1 s sin daño). No
  encadena ni se cancela antes del fotograma 16. Guion `carrera`.

- Hecho: **curarse con esperanza** (tarea `curar-tutorial-esperanza-menus`): Y (F en teclado; si hay algo delante, Y
  interactúa) gasta 1 esperanza y cura 4 rombos (`Curacion`, pura; hoy llena la vida). Gesto `curar` de 17 fotogramas
  (componente `Curarse`): anda al 30 %, no ataca ni rueda, cura en el fotograma 8 con luz blanca; un golpe antes lo corta
  sin gastar. Con la vida llena o sin esperanza, un «toc» (y sin esperanza el contador parpadea). Menús del mando:
  **Start equipo, Back / Select pausa**; reiniciar ya no está en el mando (pausa o R). Guion `curar`.

- Hecho: **devolver bolas de fuego** (tarea `bloqueo-fuego`): la bola del mago (`Golpe.rebotable`) parada con parry o
  defensa perfecta sale devuelta: al fijado si está en el cono, si no al enemigo más cercano en ±60° y ≤ 12 m, y si no
  rebota a 45° en horizontal (`Devolucion`, pura; componente `DevolverProyectil`). Ya es del caballero: 9 m/s, blanco
  dorada, 2 de daño (mata a su mago). Señales `Jugador.proyectil_devuelto` y `golpe_recibido`. Guion `bloqueo_fuego`.

- Hecho: **muñecos de madera** (tarea `juguetes`). La piel que se ve (realeza, corte, aldeanos) y las sombras de la cara
  son madera tallada y barnizada, cada personaje de su especie (arce, roble, cedro, haya, nogal; los corrompidos, madera
  blanqueada y gris envejecida). Los huesos de los esqueletos son boj y las telas llevan una trama de tejido. Todo se
  hace en Godot al importar (`arte/importar_personaje.gd`, `arte/shaders/madera.gdshader`, tabla `Maderas` en
  `arte/maderas.gd`), sin tocar Blender. Cambiar la tabla no reimporta los `.glb` por sí solo. Ver
  `docs/biblia_arte.md`, «Maderas».

- Hecho: **guardar las armas** (tarea `guardar-armas`): cruceta abajo / ↓ guarda a la espalda espada y escudo (o el
  bastón) en «cruz baja» y las saca; guardadas, atacar, defender o fijar las sacan sin atacar. Clips `sacar` y
  `guardar` (solo brazos: se anda mientras) y marcha con los brazos sueltos (`*_libre`, capa contenida). Copias
  `funda_*` en el modelo (`arte/personajes/caballero/fundas.py`), componente `Funda` + `EstadoFunda` (pura). Nuevo
  tipo de zona **poblada** (NPC no hostiles; la demo: aldea y sala del trono; `zona_poblada_en()` de cada nivel, grupo
  `nivel`): al entrar se guardan solas. Guion `funda`.

- Hecho: **nivel tutorial «El campamento caído»** (`juego/tasks/tutorial-v1/`, por fases; resumen en `docs/niveles/tutorial_01.md`).
  Hechas la fase 1 (greybox: `escenas/tutorial.tscn`). Al arrancar, un menú (`escenas/menu_inicio.tscn`, escena principal) deja elegir tutorial o demo; `-- --tutorial` / `-- --demo` se lo saltan y
  la fase 2 (despertar sin armas, recoger espada y escudo; `Interactuable`, Y contextual, `Equipo.obtenidas`,
  textos en `datos/textos.csv` con iconos de botón del autoload `IconosEntrada`).
  Hecha la fase 3 (`TutorialCombate`): presagio por una arboleda muerta, esqueleto del claro que se alza (`Enemigo`:
  estados `DORMIDO` y `GUION`) con correa y aviso sonoro, llamitas de esperanza (`LlamaEsperanza`), autoload
  `EstadoJuego` (esperanza e indicadores; «Reiniciar» lo pone a cero) y `ContadorEsperanza` arriba a la derecha.
  Datos y geometría del nivel en `MapaTutorial` (pura, con pruebas); lo construye `NivelTutorial`. Los guiones del
  piloto que empiezan por `tutorial_` juegan el tutorial; los demás, la demo.
  Hecha la fase 4 (`SecuenciaRuinas`): en las ruinas, cinemática del aliado azul (`Aliado`), entre dos esqueletos, que hace un parry de ataque a uno y
  cae por la espalda a manos de otro (barras de cine, desaturado, cámara `enfocar`, fogonazo de 0,3× durante 0,5 s en el parry);
  después, B pelea como un esqueleto normal (la lección de bloqueo a cámara lenta se quitó: el parry se aprende mirando),
  y salida norte con «Continuará…» que carga la demo. La escala
  de tiempo solo la tocan `Efectos.parada/poner_escala/camara_lenta`.
  Hecha la fase 5: checkpoints CP1 y CP2 (`Checkpoint`, en `EstadoJuego`, solo para su escena) donde se reaparece al
  morir (señal `Jugador.reaparecio`); los enemigos vivos de la zona donde se cayó vuelven a su puesto con la vida
  llena (`Enemigo.reiniciar`) y, tras la cinemática, B espera hasta tener al caballero a 6 m. Las zonas las da el nivel
  activo (grupo `mapa`, `Personaje.zona_en`). Lo que hace el caballero bajo un guion (tenderse, levantarse, andar
  solo) está en el componente `GuionJugador`.
  Hecha la F6a (atmósfera, `AtmosferaTutorial`): noche con niebla volumétrica, haces de luna, luces cálidas con
  parpadeo (`LuzParpadeo`), partículas, niebla del arroyo, ambientes en bucle (`Sonidos.reproducir_bucle`) y pasos
  según el suelo (hoy `PasosJugador`: ver la tarea `pasos`). Hecha la F6b (decorado): mallas low-poly por código (`DecoradoTutorial`; las cajas de
  greybox quedan como colisión) y cuerpos de la compañía (`CuerpoCaido`: el caballero parado en `caer_bocabajo` o
  sentado, con materiales apagados por override y armas rotas al lado). Falta que Álvaro valide CA4, CA19, CA22 y CA23.

- Hecho: **acabado del tutorial** (tarea `mejora-tutorial`): sin pergamino (el aviso de atacar sale al alzarse el
  esqueleto de ⑧ y se va al primer ataque); madera con veta y troncos cortados (`madera_decorado.gdshader`); 7 tiendas
  (2 en pie); armas rotas que son trozos de la espada y el escudo del caballero (`arte/escenario/armas_rotas/`,
  cortadas en Blender); suelo con grano, tonos y relieve, piedrecitas, hojas y matas esparcidas (`EsparcidoTutorial`)
  y surcos de derrape ante el carro; copas sin brillo de plástico; puente de tablones y cuerdas; ruinas de piedra vieja
  con losas que tienen musgo, grietas, hundidas y huecos (misma cuenta en `MapaTutorial.azar_losa` y en
  `suelo_tutorial.gdshader`). `Sonidos.salir` espera a que se suelten los bucles de ambiente (fuga intermitente).

- Hecho: **memorial**, la «hoguera» del juego (tarea `mecanica-memorial`). Sobre el cadáver de un caballero, Y / E
  (solo con su zona sin enemigos vivos) lanza el ritual: guarda las armas, anda al puesto, `respetos`, `arrodillarse`,
  `hurgar`, fundido a negro y queda un **túmulo** (piedras, la espada clavada, el escudo, una cinta del color de su capa que
  ondea (`cinta.gdshader`) y un candil con luz cálida; `arte/escenario/memorial/memorial_v1.py`), con el escudo hacia
  el lado desde el que se presentaron respetos pero siempre hacia la mitad de abajo de la pantalla
  (`ReglasMemorial.frente_tumulo`; el giro se guarda en `EstadoJuego`); `incorporarse` y panel «Un recuerdo a los
  caídos.». Formarlo o descansar después llena la vida (no toca la esperanza), es el punto de reaparición (checkpoint de
  orden 100) y, fuera del tutorial, reinicia a los enemigos (`Memorial.reiniciar_enemigos`: `Enemigo.revivir()`, salvo
  `jefe` y `reinicio_memorial = false`) y borra los proyectiles. Componente `Memorial`, reglas puras `ReglasMemorial`,
  `EstadoJuego.memoriales`. **Los esqueletos ya no se rearman solos** (`rearmarse = false` por defecto); en la demo,
  morir los reinicia siempre. En el tutorial va sobre el aliado (cinta azul noche; cura y guarda el punto, no reinicia)
  y la salida queda cerrada hasta formarlo (escena «Presenta tus respetos a los caídos»); en la demo, un caído en la
  zona de inicio. Todos los cadáveres de caballero son sólidos (`CuerpoCaido.caja_silueta`). Guiones `memorial`,
  `tutorial_memorial` y `tutorial_cuerpos_solidos`.

- Hecho: **sigilo** (tarea `sigilo`): los esqueletos de la demo empiezan **desprevenidos** (ojos al 25 %) y se alertan
  si ven al caballero (cono de ±60°, columnas y muros tapan), si le oyen (`Jugador.ruido_radio()`: andar no suena;
  trotar, rodar y aterrizar, radio 8; correr, 12; la explosión de su bola, 8) o si les golpea; al alertarse uno, «!» y
  chasquido, y su zona entera 0,3 s después. El primer golpe a un desprevenido hace **el doble** (`golpe_furtivo`) y
  siempre alerta al grupo. Vuelven a la calma (y a su orientación) sin el caballero en su zona. Conducta de
  desprevenido por enemigo: `ESTATICO` o `VISTAZOS` (deambular, más adelante). Componente `Vigilancia` de `Enemigo`;
  reglas puras en `Percepcion` y `ConductaVistazos`. Anexo de prueba: la **cripta**, al oeste de las ruinas (entrada
  por el pasillo inicio → ruinas): `Cripta/Quieto` y `Cripta/Vigia`. El tutorial no lo usa (`sigilo = false`).
  Guion `sigilo`; ver `docs/esqueleto.md`, «Sigilo».

- Hecho: **pasos con los pies** (tarea `pasos`): los pasos del caballero suenan cuando apoya un pie en la animación, no
  cada 0,62 m (antes, al correr y esprintar sonaban casi el doble). El `Animador` lee la fase real de la marcha del
  `AnimationTree` y emite `pisada(fuerte)` en los apoyos (0 y 0,5; de lado, 4 por ciclo); componente `PasosJugador`
  (sustituye a `PasosTutorial`), también en la demo (tierra en la aldea, piedra en lo demás; `suelo_en()` de cada
  nivel). Nada durante las acciones ni en el aire; aterrizaje `aterrizaje_<suelo>` tras ≥ 0,2 s en el aire. Guion `pasos`.

- Hecho: **más mejoras del tutorial** (tarea `mas-mejoras-tutorial`): tres caballeros sentados más contra un árbol por el
  sendero (`MapaTutorial.SENTADOS`, `CuerpoCaido.pose`), el carro sin copas que lo tapen (`MapaTutorial.VISTAS` con
  radios) y A cae en la cinemática tras un traspié corto, antes que el aliado. **Oro:** 4 cajas del campamento
  (`Destructible.oro`) sueltan 2 monedas (`MonedaOro`) que se recogen pisándolas; `EstadoJuego.oro` se conserva al morir
  y al pasar a la demo. `ContadorOro`, abajo a la derecha, sale al cambiar (3 s), en zonas pobladas, con el menú de
  equipo y por `pedir_visible()` (para los comerciantes). Guion `tutorial_oro`.

- Hecho: **atasco tras el puente** (tarea `error-puente`): los 16 personajes chocan con `CapsuleShape3D` (mismo radio y
  alto) en vez de cilindro, que en Godot Physics se enganchaba en las aristas del terreno (la cresta del talud asoma a
  ras del tablero); fuera el parche de 1 cm del tablero. Guion `tutorial_puente` (barrido de las dos orillas y la rampa).

## Convención: radios en «personajes»

Cualquier radio de efecto se da en personajes alrededor del nuestro, no en metros: radio 0 = nuestro cuerpo,
radio 1 = cabe un personaje pegado, radio 2 = dos más allá… (`juego/scripts/nucleo/medidas.gd`: radio N = 0,25 + 0,5·N m).

## Arquitectura y buenas prácticas del código (obligatorio; el porqué, en `docs/arquitectura.md`)

- **Arquitectura de Godot, no hexagonal:** árbol de nodos y escenas, autoloads como servicios, «llamar hacia abajo,
  señales hacia arriba». Las reglas que no necesitan el motor van en clases puras con pruebas unitarias
  (`Equipo`, `Pieza`, `Medidas`, `Golpe`).
- **Carpetas por dominio** en `juego/scripts/`: `nucleo/`, `personajes/`, `combate/`, `equipo/`, `escenario/`,
  `interfaz/`. El código de pruebas, solo en `juego/pruebas/` y nunca en las escenas del juego.
- **Herencia solo para comportamiento compartido**, máximo 3 niveles: `Personaje` → `Jugador` / `Enemigo` →
  `Esqueleto` / `Arquero`. Para repartir una clase grande (> ~600 líneas o dos temas), **componentes**
  (`Fijador`, `AparienciaJugador`).
- **Equipo = datos:** una pieza es un `Pieza` en el catálogo de `Equipo`. Subclases (`Arma extends Pieza`) solo
  cuando una pieza traiga comportamiento propio.
- **Contrato «golpeable»:** todo lo que recibe golpes implementa `recibir_golpe(golpe: Golpe) -> StringName`.
  Las áreas se consultan con `Golpe.golpeables_en()`.
- **Sin duplicar:**
  - capas con `Capas.*` (nunca números);
  - radios con `Medidas.radio()`;
  - efectos con `Efectos.*`;
  - empujes y orientación en `Personaje`.
- **Memoria:**
  - todo lo creado en juego se borra solo (`queue_free`);
  - mallas, materiales y formas repetidas van a `Recursos.obtener()`;
  - **nada de estado mutable en `static var`** (salvo las excepciones comentadas en `docs/arquitectura.md`);
  - las esperas se hacen con `await esperar(s)`, no con `get_tree().create_timer()`;
  - para cerrar, `Sonidos.salir()`.
- **Tipado obligatorio:** declarar sin tipo es error de compilación (`project.godot`).

## Estructura

```
Gaming_Develop/
├─ CLAUDE.md                 este archivo
├─ README.md                 visión general y arranque rápido
├─ docs/                     arquitectura.md, stack.md, biblia_arte.md, caballero.md, esqueleto.md, hechicero.md, mago_enemigo.md, aldeano.md,
│                            realeza.md, capitan.md, sacerdote.md, curandero.md, hechicero_oscuro.md
├─ arte/
│  ├─ kit/                   kit.py (biblioteca de modelado por código), gif.py (vistas previas)
│  ├─ personajes/<nombre>/   scripts de cada personaje: modelo, animaciones, comprobaciones
│  ├─ exportados/<nombre>/   .glb generados (resultado, no fuente)
│  └─ previews/<nombre>/     hojas de vistas, GIFs, informes; fotogramas/ se ignora en git
├─ juego/                    proyecto Godot (escenas, scripts, copia del .glb); ver juego/README.md
│  └─ tasks/<tarea>/         SPEC.md, PROGRESO.md y recursos/ de cada tarea (flujo /game-*)
├─ herramientas/             programas portátiles (no se versiona)
└─ referencias/              imágenes de referencia de Álvaro (solo consulta, NO van al juego)
```

## Herramientas en este PC (Windows)

| Herramienta | Ruta | Estado |
|---|---|---|
| Godot 4.7.2 (portátil) | `herramientas\godot\Godot_v4.7.2-stable_win64.exe` (editor) y `Godot_v4.7.2-stable_win64_console.exe` (consola, `--headless`) | instalado |
| Blender 5.3 | `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` | instalado |
| Git for Windows | `C:\Program Files\Git` | instalado; Git LFS activo (`.gitattributes`) |

Cuando salga Godot 4.8 estable, sustituir la carpeta `herramientas\godot` antes de avanzar mucho en `juego/`.

## Arte como código — reglas

1. **La fuente de verdad son los scripts de Python**, no los `.glb`. Nunca edites un `.glb` a mano ni en
   la interfaz de Blender: cambia el script y regenera.
2. Los scripts se ejecutan con Blender en modo consola:
   ```bash
   blender --background --python arte/personajes/caballero/caballero_v3.py          # modelo + 2 vistas
   blender --background --python arte/personajes/caballero/animaciones_v3.py        # .glb con 33 clips (caballero + hechicero)
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- render mago lanzar   # fotogramas con la túnica
   blender --background --python arte/personajes/caballero/hechicero_v2.py          # vistas del hechicero (v2)
   blender --background --python arte/personajes/caballero/fundas.py              # vistas con las armas a la espalda
   blender --background --python arte/personajes/caballero/hechicero_v1.py -- enemigo   # vistas del mago enemigo (v1)
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje mago_enemigo   # .glb (20 clips)
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- render combo defender
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- defender rodar
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto   # .glb del esqueleto
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje esqueleto reposo
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje arquero     # .glb del arquero
   blender --background --python arte/personajes/esqueleto/esqueleto_v1.py -- arquero                # vistas del arquero
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto_sin_escudo
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto_mago   # + clip conjurar
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje aldeano_sombrero # o aldeano_bufanda
   blender --background --python arte/personajes/aldeano/aldeano_v1.py -- bufanda                    # vistas del aldeano
   blender --background --python arte/personajes/realeza/realeza_v1.py [rey rey_oscuro reina reina_oscura]   # vistas
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje reina_oscura   # .glb (3 clips)
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje rey reposo caminar correr
   blender --background --python arte/escenario/trono/trono_v1.py                       # vistas y .glb de los dos tronos
   blender --background --python arte/escenario/memorial/memorial_v1.py                 # vistas y .glb del túmulo del memorial
   blender --background --python arte/personajes/capitan/capitan_v1.py                    # vistas del capitán
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje capitan   # .glb (20 clips)
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje capitan guardia rodar
   blender --background --python arte/personajes/sacerdote/sacerdote_v1.py                # vistas (también curandero/curandero_v1.py,
                                                                                          # hechicero_oscuro/hechicero_oscuro_v1.py)
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje hechicero_oscuro   # .glb (3 clips; o sacerdote, curandero)
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje hechicero_oscuro reposo caminar correr
   blender --background --python arte/kit/huella.py -- realeza/realeza_v1 rey reina           # huella (¿cambió el modelo?)
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje aldeano_bufanda reverencia asustarse
   ```
   Si `blender` no está en el PATH, búscalo en `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`
   y anota aquí la ruta real.
3. Para un personaje nuevo: crea `arte/personajes/<nombre>/` y reutiliza `arte/kit/kit.py`.
   Si una pieza nueva sirve para más de un personaje, va al kit.
4. Texturas de ruido: `godot --headless --path juego --script utilidades/generar_texturas.gd` (o solo algunas:
   `... -- tejido`). Los `.glb` de
   personajes se importan con `arte/importar_personaje.gd` (en su `.import`: `import_script/path`); un `.glb` nuevo
   también tiene que llevarlo. Para ver un clip desde otro lado: `AZIMUT=190 blender ... -- render mago correr`.
5. Los GIFs necesitan Pillow (`python -m pip install pillow`): `python arte/kit/gif.py --help`. Sin Python ni Pillow,
   las hojas de fotogramas se montan con Godot: `--script utilidades/hoja_fotogramas.gd -- <salida.png> <lado> <carpeta>:<f1,f2...>`.
6. Versiona: si un cambio es grande, crea `_v4` y deja la versión anterior hasta que Álvaro la apruebe.

## Convenciones técnicas

- Escala 1 unidad = 1 m. Caballero ≈ 0,95 m sin penacho. Origen en los pies.
- En Blender: frente del personaje = -Y, su derecha = -X, arriba = +Z (el glTF lo convierte a +Y arriba).
- Cuerpo: **muñeco articulado** de piezas rígidas colgadas de pivotes vacíos
  (`Caballero` raíz, `torso`, `cabeza`, `pierna_R/L`, `hombro_R/L`, `mano_R/L`, `capa`). Sin rodillas ni codos aún.
- Capa y penacho: mallas con esqueleto (`rig_capa`, `rig_penacho`), pesos calculados por código.
  Su movimiento **no se anima a mano**: se simula con muelles y se hornea en cada clip.
- Animaciones a 24 fps y **en el sitio**: el motor desplaza al personaje.
- Poses por dirección: brazos, hoja y escudo se colocan con vectores (`br`, `esp`, `esc` en `animaciones_v3.py`),
  en marco del personaje o del mundo.
- Estilo y paleta: `docs/biblia_arte.md` (low-poly suavizado: lo hace `kit.py`). Presupuesto: protagonista < 6.000 triángulos.

## Control de calidad (obligatorio antes de enseñar animaciones)

- Ejecuta `comprobar_choques.py` sobre los clips tocados: **todas las holguras deben ser ≥ 0**.
  Mide escudo–yelmo y hoja–cabeza/coraza; con el hechicero, bastón/mangas–rostro/sombrero, bastón–suelo y
  sombrero–suelo; en personajes sin armas (aldeanos, esqueleto mago), manos frente a las mallas reales de cabeza y
  tronco. Las mallas con esqueleto (ala, capa) se miden ya deformadas. No cubre aún otros pares.
- Revisa fotogramas clave renderizados, no solo el GIF a tamaño pequeño.

## Batería de pruebas (obligatoria antes de dar por terminado cualquier cambio en `juego/`)

- Lanza `pruebas.bat` (raíz del repo; ≈ 60 s) y no des nada por terminado hasta verla en verde, o hasta explicar
  a Álvaro cada fallo que quede. Ver `juego/pruebas/LEEME.md`.
- Cada mecánica nueva llega con su comprobación (unitaria o en un guion de `juego/pruebas/guiones/`), y cada error
  encontrado con la prueba que lo habría cazado.
- Toda prueba nueva se valida **rompiendo el código a propósito** y viéndola fallar.
- La batería también falla con cualquier `ERROR` de Godot y con cualquier aviso de fuga de memoria al cerrar.

## Lecciones aprendidas (no repetir)

- La cabeza es enorme (≈50 % de la altura): **nada de preparaciones por encima del hombro ni molinetes por
  detrás**; los brazos levantados rectos acaban dentro del yelmo. Los tajos van a la altura del pecho y por delante.
- **El escudo nunca va hacia la cara.** La defensa es lateral (cuerpo ladeado, escudo en el flanco).
- Durante los ataques, el escudo se abre al costado y paralelo al cuerpo.
- Revisar solo a ojo dejó pasar cruces de escudo y espada con la cabeza: mide siempre.
- La espada mide casi lo que el caballero: vigila que la punta no atraviese el suelo (al correr, saltar, golpear).
- El caballero ya tiene cruces ocultos (pomo ~2 cm en la coraza, hombreras 3,5–5,7 cm en la gola y el cráneo, cuerpo
  ~7 cm bajo el suelo en `caer_bocabajo`). Al añadir piezas sobre su muñeco, mide lo que **añaden** (exceso sobre el
  cruce que ya existía), no «≥ 0» a secas: ver `docs/capitan.md`.
- **El orden de `ANIMS` importa.** La pose en que queda la escena tras el último clip horneado es el reposo del `.glb`, y
  Godot rellena con él las pistas que un clip no anima (la mano derecha en `lanzar`). Añadir clips al final de la lista
  sacaba la bola de fuego del suelo: los clips nuevos van **antes** de `rodar`, `recibir_dano` y `caer_bocabajo`.
- Con piernas rígidas, interpolar de pie a de rodillas mete los pies bajo el suelo: claves cada 3–4 fotogramas, todas
  pegadas al suelo (`arrodillarse`, `incorporarse`).
- **Los personajes chocan con cápsula, nunca con cilindro**: en Godot Physics (el motor del proyecto) el cilindro se
  engancha en las aristas de las mallas de triángulos; el caballero se quedaba clavado al bajar del puente del tutorial
  y un parche de 1 cm lo había tapado solo a medias. Un atasco «al milímetro» se caza con un barrido del piloto
  (`tutorial_puente`), no a ojo.

## Motor

- **Godot:** importar el `.glb` en `juego/`; las animaciones (33 en el caballero) llegan como clips con nombre. GDScript con tipos.
  El combo se encadena con la tabla de `docs/caballero.md` (preparación, impacto, ventana de encadenado).
- Tras regenerar un `.glb`, copiarlo a `juego/arte/<personaje>/` (`caballero`, `esqueleto`, `arquero`, `esqueleto_sin_escudo`,
  `esqueleto_mago`, `aldeano`, `realeza`, `trono`, `capitan`, `sacerdote`, `curandero`, `hechicero_oscuro`, `memorial`) y lanzar `--import`: Godot solo importa lo que hay dentro del proyecto.
- Validar movimiento con el piloto automático (`-- --piloto --guion=<nombre>`) y `juego/utilidades/hoja_contactos.gd`,
  no solo a ojo.
