# juego/ — demo jugable (Godot 4.7, GDScript con tipos)

## Jugar

- Abrir en el editor: `herramientas\godot\Godot_v4.7.2-stable_win64.exe --path juego -e` y pulsar **F5**.
- Jugar directamente: `herramientas\godot\Godot_v4.7.2-stable_win64.exe --path juego`
- **El juego arranca en un menú** (`escenas/menu_inicio.tscn`, `scripts/interfaz/menu_inicio.gd`) para elegir:
  - **Tutorial** (`escenas/tutorial.tscn`; tarea `tutorial-v1`: ver «El nivel tutorial»
    más abajo);
  - **Demo** (`escenas/demo.tscn`, la escena de pruebas con todo lo hecho).

  Para saltárselo: `... --path juego -- --tutorial` o `... --path juego -- --demo`. Los guiones del piloto van
  directos a su escena.

| Acción | Mando (Xbox / PlayStation) | Teclado y ratón |
|---|---|---|
| Mover (analógico: poco = andar; andar no hace ruido: sigilo) | stick izquierdo | WASD (Ctrl = andar) |
| Saltar (mantener = más alto) | A / ✕ | Espacio |
| Rodar (pulsar y soltar en menos de 0,25 s) · correr (mantener; 1,4 × la velocidad del equipo; la guardia lo corta) | B / ◯ | Shift (gana a Ctrl) |
| Estocada en carrera (atacar tras correr ≥ 0,3 s, solo con espada): embestida que empuja 1,5 m y rompe la guardia | B / ◯ mantenido + X / ▢ | Shift mantenido + J |
| Atacar (pulsar en ritmo = combo de 5) | X / ▢ o RB / R1 | J o clic izquierdo |
| Ataque en caída (saltar desde alto y atacar en el aire) | A / ✕ y luego X / ▢ | Espacio y luego J |
| Guardia (mantener; se anda a la mitad de velocidad) | RT / R2 | K o clic derecho |
| Parry: atacar con la guardia alzada justo antes del golpe (con la guardia alzada nunca se ataca; atacar fuera de tiempo desactiva el parry 2 s) | RT + X | K + J |
| Defensa perfecta: alzar la guardia justo antes del golpe | RT | K |
| Fijar enemigo · soltar | pulsar stick derecho (R3) | Q o clic central |
| Cambiar de enemigo fijado | cruceta ← → o stick derecho a un lado | flechas ← → |
| Acercar · alejar la cámara (3 niveles) | stick derecho arriba · abajo | rueda del ratón o Re Pág · Av Pág |
| Interactuar con lo que se tiene delante y tiene su aviso (recoger, leer) | Y / △ | E |
| Curarse: gasta 1 esperanza y cura 4 rombos (gesto de ≈ 0,7 s: anda despacio, sin atacar ni rodar; un golpe antes del fotograma 8 lo corta sin gastar). Con la vida llena o sin esperanza no hace nada. Con algo delante que interactuar, Y interactúa y no cura | Y / △ | F |
| Menú de equipo (pausa; solo ofrece las piezas obtenidas; ↑ ↓ ranura, ← → o atacar cambia, Start, ◯ / B, Esc o Retroceso cierran) | Start / Options | I o Tab |
| Cerrar un panel (no antes de 0,8 s) | A / ✕ | Espacio o Intro |
| Pausa (Continuar · Reiniciar · Salir; se elige con atacar o saltar, y pausa siempre reanuda) | Back / Select (Create) | Esc o P |
| Reiniciar (en el mando, desde la pausa) | — | R |

## Estructura, en clave Java

Godot no tiene clases de servicio y un `main`: tiene un **árbol de nodos**. Cada nodo es un objeto con un
tipo del motor (`CharacterBody3D`, `Camera3D`...) al que se le puede **adjuntar un script**: el script
*extiende* ese tipo, como una subclase. Una **escena** (`.tscn`) es un subárbol guardado en texto que se
puede instanciar dentro de otra, como una clase que se instancia con `new` (y se puede reutilizar).

```
demo.tscn (escena principal)
├─ Entorno           WorldEnvironment: luz ambiente gris azulada, niebla baja, SSAO, SSIL, poca saturación
├─ Sol               DirectionalLight3D cálida con sombras
├─ Relleno           DirectionalLight3D gris azulada y suave desde el lado contrario, sin sombras
├─ Nivel             escenario/nivel.gd: construye suelos, foso, pilares, muros, casas y pozo desde listas de datos
│  └─ Decorado       escenario/decorado.gd: agua, islotes, árboles, hierba, flores y piedras (no cambia el juego)
├─ Destructibles     vasijas y cajas (escenario/destructible.gd; se colocan y se elige el tipo en el editor)
├─ Reaparicion       Marker3D: puntos donde reaparecer tras caer al vacío o morir (uno por zona)
├─ Esqueleto, 2, 3   instancias de esqueleto.tscn: esqueletos de espada de las ruinas (personajes/esqueleto.gd)
├─ Arquero           instancia de arquero.tscn, en lo alto del pilar del fondo (personajes/arquero.gd; dispara flecha.tscn)
├─ Cripta            Quieto y Vigia (esqueleto.tscn; el vigía con conducta VISTAZOS): el anexo de sigilo, al oeste de las ruinas
├─ Aldeanos          21 vecinos de las doce escenas aldeano_<tipo>.tscn (personajes/aldeano.gd; docs/aldeano.md)
├─ Arena             SinEscudo1..5 (esqueleto_sin_escudo.tscn) y MagoIzq/MagoDer (esqueleto_mago.tscn) en sus pilares
├─ Realeza           Rey, Reina, ReyOscuro, ReinaOscura (rey.tscn...; personajes/deambulante.gd): pasean por la sala del trono
├─ Guardia           Capitan (capitan.tscn; personajes/deambulante.gd, escala 1,08): pasea junto a la entrada de la sala del trono
├─ Corte             Sacerdote (1,10), Curandero (1,00) y HechiceroOscuro (1,12; flota, con LuzLlama violeta en el bastón):
│                    sacerdote.tscn, curandero.tscn, hechicero_oscuro.tscn (personajes/deambulante.gd); pasean por la sala del trono
├─ Tronos            TronoRey y TronoReina (trono_rey.tscn, trono_reina.tscn): de madera, sobre el estrado; StaticBody3D
├─ Jugador           instancia de jugador.tscn (personajes/jugador.gd)
│  ├─ Colision       cilindro de 0,25 × 0,95 m
│  └─ Modelo/caballero   el .glb importado (+ AnimationTree creado por código)
├─ Camara            escenario/camara_iso.gd: ortográfica isométrica que sigue al jugador; zoom cerca · normal · lejos
├─ Vineta            CanvasLayer con un ColorRect (arte/shaders/vineta.gdshader): oscurece los bordes, bajo la interfaz
└─ Interfaz          interfaz/interfaz.gd: vida, maná, chuleta, «Has caído», fundido, menús de pausa y equipo
```

### El nivel tutorial «El campamento caído» (`tutorial.tscn`)

Diseño completo: `tasks/tutorial-v1/SPEC.md`; resumen de lo construido y mapa: `docs/niveles/tutorial_01.md`. Fases:
**fase 1, greybox**, **fase 2, interacción y textos** (beats ① despertar, ② recoger las armas, ③ no salir desarmado y
⑦ pergamino, quitado después en `mejora-tutorial`), **fase 3, combate 1 y esperanza** (⑥ ⑧ ⑨ ⑩) y **fase 4, las ruinas** (⑪ choques que guían, ⑫ ⑬
cinemática del aliado, ⑭ combate con B sin ayudas y memorial del aliado, ⑮ salida cerrada hasta formarlo, «Continuará…» y paso a la demo), **fase 5, checkpoints** y
**fase 6, noche y decorado** (6a atmósfera y sonido de ambiente; 6b decorado y cuerpos). El nivel usa las
coordenadas del mapa tal cual (metros; X = este, Z = sur, origen en la esquina de arriba a la izquierda del mapa).

```
tutorial.tscn
├─ Entorno, Luna    noche: ACES, niebla volumétrica, resplandor, desenfoque lejano; luna fría del noroeste con sombras
├─ Nivel            escenario/nivel_tutorial.gd: lo construye todo por código a partir de escenario/mapa_tutorial.gd
│  ├─ Terreno       rejilla de 0,5 m con el cauce del arroyo (Y −1), la meseta de las ruinas (Y +0,5) y su rampa;
│  │                el color de cada vértice dice al sombreador (suelo_tutorial.gdshader) dónde hay camino, losas o barro
│  ├─ Limites       paredes invisibles justo en el borde de lo transitable («marching squares»; paran por las dos caras)
│  ├─ Puente, Arroyo, Rocas, ArbolHueco
│  ├─ CajasOro      4 Destructible del campamento con 2 monedas de oro cada uno (MonedaOro; tarea mas-mejoras-tutorial)
│  ├─ Objetos       uno por objeto del mapa: su malla (DecoradoTutorial o un CuerpoCaido) y la caja de greybox, oculta,
│  │                que deja solo la colisión
│  ├─ Arboles*      bosque con MultiMesh (3 variantes); Troncos: colisión de los de la primera fila
│  ├─ Marcadores    Marker3D B01…B15 (los beats del mapa) e Inicio; CP1 y CP2 son Checkpoint
│  ├─ TutorialInicio escenario/tutorial_inicio.gd: beats ① ② ③ (despertar, armas del suelo, salida)
│  ├─ TutorialCombate escenario/tutorial_combate.gd: ⑥ ⑧ ⑨ ⑩ (presagio, esqueleto del claro, llamitas)
│  ├─ SecuenciaRuinas escenario/secuencia_ruinas.gd: ⑪–⑮ (EmisorChoques, Aliado, esqueletos A y B, fin)
│  └─ Atmosfera     escenario/atmosfera_tutorial.gd: haces de luna, luces cálidas (LuzParpadeo), fuego, luciérnagas,
│                   niebla del arroyo, ambientes en bucle y búho (los pasos, en el Jugador: PasosJugador)
├─ Jugador, Camara, Interfaz, Vineta   los mismos de la demo
```

- `MapaTutorial` (`scripts/escenario/mapa_tutorial.gd`) son **datos puros** con su geometría: zonas, caminos, arroyo,
  puente, rocas y objetos, más `transitable(p)` (distancia con signo al borde: > 0 dentro) y `altura(p)`. Se prueba
  sin motor (`pruebas/unitarias/prueba_mapa_tutorial.gd`).
- **Árboles que no tapan:** la cámara mira desde el sureste, así que los árboles de ese lado taparían al caballero.
  Árboles, objetos y rocas se vuelven casi transparentes donde lo tapan (ver «Legibilidad en isométrica», más abajo).
- **Textos:** todos en `datos/textos.csv` (formato de traducciones de Godot: `keys,es`), leídos con `tr()`. Las marcas
  `{mover}`, `{atacar}`, `{bloquear}`, `{interactuar}`, `{confirmar}` salen como iconos de botón (`IconosEntrada`).
  Ningún texto del tutorial se escribe a mano en scripts o escenas (lo vigila `pruebas/unitarias/prueba_interfaz.gd`).
- **Interactuar:** un `Interactuable` (`scripts/escenario/interactuable.gd`) tiene la clave de su aviso y la señal
  `interactuado`; el caballero elige el más cercano a radio 3 que tenga delante. Lo que brilla se puede usar:
  `BrilloUsable` da un destello cada 2,5 s.
- **Empieza sin armas:** `Equipo.obtenidas` dice qué piezas se tienen; el tutorial empieza solo con la coraza y recoge
  espada y escudo en ②. La chuleta de controles se oculta en el tutorial (`Interfaz.mostrar_chuleta`).
- **Cinemática y cámara lenta:** (fogonazo de 0,3× durante 0,5 s en el parry del aliado; ya no hay lección a cámara
  lenta) `SecuenciaRuinas` es un guion con esperas sobre temporizadores propios (se congelan
  con la pausa); sus tiempos son `@export`. La cámara se desplaza con `CamaraIso.enfocar()` / `volver_al_jugador()`;
  barras de cine y desaturado, en el componente `Cine` de la interfaz. **La escala de tiempo solo la cambia `Efectos`**
  (`poner_escala`, `camara_lenta`, `parada`): la parada de impacto vuelve a la cámara lenta vigente, no a 1.
- **Checkpoints y muerte:** al pasar por CP1 (entrada del claro) o CP2 (pie de la rampa de las ruinas), un `Checkpoint`
  (`scripts/escenario/checkpoint.gd`) guarda en `EstadoJuego` dónde reaparecer, solo para esa escena y sin volver a uno
  anterior. Al morir, el caballero reaparece en él (`Jugador._reaparecer`, señal `reaparecio`); con la pantalla aún en
  negro, `NivelTutorial` devuelve a su puesto, con la vida llena, a los enemigos que siguen en pie en la zona donde cayó.
  Los muertos siguen muertos y las llamitas, donde cayeron. En las ruinas, tras la cinemática, B espera en su puesto
  hasta tener al caballero a 6 m. Las **zonas** de enemigos las da el nivel activo (grupo `mapa`: `Nivel` en la demo,
  `NivelTutorial` en el tutorial, con el claro y la meseta de las ruinas; ver `Personaje.zona_en`).
- **Noche (fase 6a):** el entorno y la luna están en la escena; lo demás lo crea `AtmosferaTutorial` con los datos de
  `MapaTutorial` (`HACES`, `LUCES_CALIDAS`, `LUCIERNAGAS`, `RASTRO_SALIDA`, `BUHO`). Regla de color del nivel: **lo
  blanco es la esperanza** (las llamitas); las demás luces son cálidas o frías y apagadas. Los ambientes suenan con
  `Sonidos.reproducir_bucle()` (emisores 3D) y los pasos dependen del suelo (`NivelTutorial.suelo_en` →
  `MapaTutorial.suelo_en`; ver «Pasos» más abajo). Al morir B, el
  ambiente calla 2,5 s. Sonidos pendientes de CC0: `docs/niveles/tutorial_01_audio.md`.
- **Decorado (fase 6b):** cada objeto de `MapaTutorial.OBJETOS` tiene su malla low-poly hecha por código en
  `DecoradoTutorial` (todas con el sombreador `liso`, que deja ver al caballero); la caja de *greybox* se queda,
  oculta, como colisión. Los cuerpos de la compañía son `CuerpoCaido`: el modelo del caballero parado en el fotograma 39
  de `caer_bocabajo` (o sentado contra un árbol: ④ y tres más por el sendero, `MapaTutorial.SENTADOS`, cada uno con su
  `pose`), sin espada ni escudo y con los materiales oscurecidos por *override* (el
  `.glb` no se toca); a su lado, armas rotas. El bosque deja una vista libre hacia la cámara en lo que tiene que verse
  de lejos (`MapaTutorial.VISTAS`: el estandarte, los sentados y el carro, este con más radio).
- **Oro (tarea `mas-mejoras-tutorial`):** las cajas del campamento sueltan monedas (`MonedaOro`) que se recogen
  pisándolas; el total va en `EstadoJuego.oro` (se conserva al morir y al pasar a la demo; «Reiniciar» lo borra) y lo
  enseña `ContadorOro`, abajo a la derecha, solo al cambiar (3 s), en zonas pobladas, con el menú de equipo abierto o
  si alguien lo pide (`pedir_visible`). Fotos en `arte/previews/tutorial/mas_mejoras/`.
- Fotos: fase 2 en `arte/previews/tutorial/f2/` (`tutorial_inicio`), fase 3 en `f3/` (`tutorial_combate1`), fase 4 en
  `f4/` (`tutorial_ruinas`), fase 6 en `f6a/` y `f6b/` (`tutorial_recorrido`), siempre con `--capturas`.
- Fotos de cada beat con los tres zooms y una vista cenital: `arte/previews/tutorial/` (las saca el guion
  `tutorial_recorrido` con `--capturas`; ver `pruebas/LEEME.md`).

### El nivel de la demo: cuatro zonas unidas por pasillos, y la sala del trono

De la entrada al fondo (−Z), el nivel tiene cuatro zonas:
1. **inicio**: tranquila, sin enemigos, con vasijas y cajas. El caballero empieza aquí, en (0, 0, 13).
2. **ruinas**: la zona original, con el foso, los pilares, tres esqueletos y el arquero.
3. **aldea**: cuatro casas, un pozo, vallas y cinco aldeanos.
4. **arena**: dos esqueletos magos sobre pilares y cinco esqueletos sin escudo abajo.

Al oeste de las ruinas está la **cripta** (zona `cripta`, tarea `sigilo`): el anexo para probar el sigilo. Se entra
por una abertura en el muro oeste del pasillo inicio → ruinas, que lleva a un pasillo lateral corto. Dentro, tres
columnas (tapan la vista), el esqueleto `Quieto`, de espaldas a la entrada, y el `Vigia`, que alterna la mirada
entre el rincón y la entrada (avisa con un crujido antes de girarse). Ver «Sigilo» en `docs/esqueleto.md`: los
esqueletos de toda la demo empiezan desprevenidos; andando despacio (stick poco inclinado o Ctrl) no te oyen, y el
primer golpe a un desprevenido hace el doble.

Aparte, junto a la zona de inicio y con un pasillo en su muro derecho (+X), está la **sala del trono** (zona `trono`):
larga, con columnas, alfombra, estandartes, braseros y un estrado con dos tronos al fondo. Es el «probador» de
personajes nuevos: en ella pasean el rey y la reina, en sus dos versiones, y el capitán de la guardia, junto a la
entrada (`Deambulante`: anda o corre a un punto al azar de su zona, se para un rato y vuelve a empezar; ni ataca
ni recibe golpes).

Al otro lado, por un túnel en el muro izquierdo de la zona de inicio, está el **poblado Rume** (zona `poblado_rume`): una plaza
subterránea entre raíces, con dos casas, un árbol-raíz, una pasarela y los tres Rumes. Al entrar, la luz se apaga (`PenumbraRume`).

Entre zona y zona hay un pasillo corto. Las zonas son rectángulos en el plano XZ (`Nivel.ZONAS`) y
`Nivel.zona_en(p)` dice en cuál está un punto. Los pasillos no pertenecen a ninguna zona. Cada enemigo y cada
aldeano pertenece a la zona donde empieza, y ni persigue ni dispara ni camina fuera de ella. Por eso **nadie
sigue al caballero por un pasillo**.

La aldea, la sala del trono y el poblado Rume son **zonas pobladas** (`Nivel.POBLADAS`; ver `docs/arquitectura.md`): al entrar, el
caballero guarda las armas a la espalda.

**Aspecto:** los bloques son cajas biseladas (`Geometria.caja_biselada`) pintadas por `arte/shaders/escenario.gdshader`
(sillares, musgo, hierba, tierra, adobe, madera, tejas). Lo que cambia de un bloque a otro (dónde está su borde de
arriba, qué lo cubre, su tono) va en «instance uniforms» (`Geometria.marcar`): un solo material para muchos bloques.
Alrededor hay agua (su altura, `Decorado.AGUA_Y`, es solo visual: se sigue cayendo al vacío por debajo de −6 m).
Ver `docs/biblia_arte.md`, «Acabado e iluminación».

**Arquitectura, jerarquía de clases, memoria, tipado y pruebas: `docs/arquitectura.md`.** Resumen:

- **Carpetas** (`scripts/`): `nucleo/` (autoloads y utilidades), `personajes/`, `combate/`, `equipo/`, `escenario/`,
  `interfaz/`. Las pruebas, en `pruebas/` (el piloto ya no está en la escena: lo añade el autoload `Arranque`).
- **Ciclo de vida:** `_ready()` ≈ `@PostConstruct`. `_physics_process(delta)` se llama 60 veces por segundo
  a paso fijo (lógica y colisiones); `_process(delta)` una vez por fotograma de pantalla (cámara).
  La **interpolación física** (activada en `project.godot`) pinta posiciones intermedias entre pasos de
  física: así el movimiento es suave también en monitores de 120/144 Hz.
- **Autoloads** (≈ beans singleton): `Controles` (botones de teclado y mando, por código), `Sonidos` (sonidos por
  evento, ver `audio/LEEME.md`; `Sonidos.salir()` cierra el juego), `Recursos` (caché de mallas, materiales y
  formas compartidas), `Arranque` (opciones de línea de comandos: el piloto automático) e `IconosEntrada` (cambia las
  marcas `{atacar}` de los textos por el icono del botón; iconos en `ui/iconos/`, generados con `utilidades/generar_iconos.gd`).
- **Jerarquía:** `Personaje` (base: modelo, Animador, orientación, empujes, `esperar()`, pasear por su zona) →
  `Jugador`, `Enemigo`, `Aldeano` y `Deambulante`; `Enemigo` → `Esqueleto` (con o sin escudo: `con_escudo`), `Arquero` y `EsqueletoMago`, que sobrescriben
  `_comportamiento()` (≈ clase abstracta).
  El Jugador delega en tres componentes: `Fijador` (fijar enemigo), `AparienciaJugador` (piezas visibles y
  sombra) e `Interaccion` (qué `Interactuable` tiene delante). La Interfaz delega sus textos en `Mensajes`.
- **Comunicación:** llamar hacia abajo, señales hacia arriba (`vida_cambiada`, `murio`, `sin_mana` → Interfaz).
  Referencias exportadas con tipo (`@export var camara: CamaraIso`, ≈ inyección asignada en la escena).
- **Capas de colisión:** `Capas.ESCENARIO` (1) · `JUGADOR` (2) · `DESTRUCTIBLES` (3) · `ESCOMBROS` (4) ·
  `ENEMIGOS` (5) · `NEUTRALES` (6, los aldeanos); con nombre también en `project.godot`.
- **Golpes (contrato «golpeable»):** quien golpea crea un `Golpe` (origen, fuerza, daño, imbloqueable, daño a
  través del escudo, atacante...), busca objetivos con `Golpe.golpeables_en()` (la flecha, con un rayo) y llama a
  `recibir_golpe(golpe)`, que devuelve `Golpe.HERIDO`, `BLOQUEADO`, `PARRY` o `ESQUIVADO`. Lo implementan el
  caballero, los enemigos, los aldeanos y los objetos rompibles.
- **Equipo:** `Equipo` (`scripts/equipo/equipo.gd`) guarda la pieza de cada ranura y las reglas; cada pieza es un
  `Pieza` (datos: nombre, descripción, velocidad, vida, maná, requisito, cuerpo a cuerpo) en su catálogo.
  `Jugador.equipar()` aplica los efectos. El modelo del protagonista lleva TODAS las piezas (coraza y túnica, espada
  y bastón, escudo) y se ocultan las que no se llevan.
  Reglas: espada y escudo solo con la coraza; bastón solo con la túnica; sin arma, atacar no hace nada; sin escudo no
  hay guardia, bloqueo, parry ni defensa perfecta; con escudo pero sin espada, el parry aturde sin contraataque.
  Coraza: +1 rombo (4); solo cura si la vida estaba llena; al quitarla, la vida se recorta. Túnica: 3 de maná, +1
  cada 3 s mientras se lleve. Bastón: `BolaFuego` (`scripts/combate/bola_fuego.gd`), 1 de maná, va al fijado
  (persiguiéndolo con suavidad) o recta a ras de suelo; explota con radio 2,5 (1,5 m): 2 de daño por enemigo, rompe
  vasijas y cajas, nunca hiere al jugador; el escudo de un esqueleto en guardia la para si le llega de frente, pero
  aun así le quita 1. La del esqueleto mago es la misma clase en modo hostil (`lanzar_hostil()`): ver `docs/esqueleto.md`.

### El memorial (`scripts/escenario/memorial.gd`, tarea `mecanica-memorial`)

La «hoguera» del juego: un caído en la zona de inicio de la demo (a la derecha, ante la salida a las ruinas) y el
aliado en las ruinas del tutorial. Con la zona sin enemigos vivos, Y / E sobre el cuerpo lanza el ritual (`respetos`,
`arrodillarse`, `hurgar`, fundido a negro) y queda el túmulo (`arte/memorial/memorial_v1.glb`) con la espada, el
escudo, una cinta del color de la capa del caído que ondea (`arte/shaders/cinta.gdshader`) y un candil. El escudo mira
hacia el lado desde el que se presentaron respetos, pero siempre hacia la mitad de abajo de la pantalla (desde arriba a
la izquierda, abajo a la izquierda: `ReglasMemorial.frente_tumulo`); el giro se guarda en `EstadoJuego.memoriales`. Formarlo o descansar después (Y otra vez: rodilla, negro
breve y el panel «Un recuerdo a los caídos.», que se cierra con A) llena la vida, guarda el punto de reaparición y, en
la demo, reinicia a todos los enemigos (`Enemigo.revivir()`, salvo `jefe` o `reinicio_memorial = false`) y borra los
proyectiles. **Los enemigos ya no se rearman solos** (`rearmarse = false`): solo vuelven al descansar o, en la demo,
al morir el caballero. Las reglas sin motor (puesto ante el cuerpo, quién se reinicia) están en `ReglasMemorial`.

## Cómo está hecho el movimiento suave (`scripts/personajes/jugador.gd`)

- **La lógica manda, la animación obedece:** una máquina de estados (`LIBRE`, `RODAR`, `ATAQUE`, `BLOQUEO`, `HERIDO`, `MUERTO`)
  con su propio reloj en fotogramas de 24 fps. Las ventanas del combo de `docs/caballero.md` se comprueban ahí.
- **Locomoción continua:** `caminar` y `correr` se estiran a la misma duración y avanzan sincronizados, así se
  mezclan en cualquier proporción según la velocidad real; el ritmo del ciclo se ajusta a la velocidad para
  que los pies patinen poco. Reposo ↔ marcha también es un fundido continuo.
- **Guardia en movimiento:** no es un estado sino un modificador de `LIBRE`. Una mezcla con filtro toma el torso
  (brazos, escudo, espada, cabeza) del clip `guardia` y deja las piernas en el ciclo de marcha; parado, toda la pose.
  El clip `bloquear` solo suena al parar un golpe de frente (±80°). Rodando o recién golpeado no se recibe daño.
- **Parry y defensa perfecta** (solo contra espadas; las flechas solo se bloquean): con la guardia alzada, *atacar* no
  ataca, abre 0,3 s de parry; si el tajo llega en ese margen, el caballero contraataca (golpe 4 del combo, 2 de daño,
  el enemigo da un traspié de 1,1 m). Si la ventana se cierra sin golpe que parar, el parry queda desactivado 0,75 s
  (`enfriamiento_parry`; adelantarse pierde ese tajo, no el siguiente) y, con la guardia aún alzada, suena un «tac»
  seco del escudo (evento `parry_fallido`, señal `Jugador.parry_fallido`). Pulsar atacar con la ventana abierta o con
  el parry desactivado reinicia esos 0,75 s, sin sonido: machacar el botón con la guardia alzada no funciona. Si el
  escudo se alzó **desde abajo del todo** menos de 0,2 s antes del impacto, es defensa perfecta: el enemigo
  da un traspié de 0,7 m y queda aturdido 2 s sin daño. Ambas ventanas son `@export` en `jugador.gd` para ajustarlas.
- **Bajada de la guardia** (tarea `parry-esqueleto`): al soltar *defender*, el escudo tarda `bajada_guardia` = 0,25 s
  en bajar (se ve bajar, cubre y se anda a la mitad); alzarlo sigue siendo inmediato. Volver a pulsar mientras baja o
  en alto **no** abre la defensa perfecta: machacando *defender* el escudo no llega a bajar y todo se bloquea normal.
  Atacar (ataque normal, no intento de parry), rodar o pedir correr cortan la bajada al instante. Tras parar un golpe
  (`BLOQUEO`) sin el botón pulsado, también baja despacio.
- **Devolver bolas de fuego** (tarea `bloqueo-fuego`; excepción a «solo contra espadas»): la bola de un mago
  (`Golpe.rebotable`) parada de frente con cualquiera de los dos tiempos (ventana de parry o defensa perfecta) no
  estalla: sale devuelta. Va recta al enemigo fijado si está en el cono; si no, al más cercano en ±60° del frente, a
  ≤ 12 m y a la vista; sin nadie, rebota a 45° del frente en horizontal, hacia el lado contrario al que llegó (al azar
  si llega de frente), y estalla donde choque (`Devolucion`, pura; la usa el componente `DevolverProyectil`). Desde
  ese momento es una bola del caballero (`BolaFuego.devolver`): 9 m/s, blanco dorada, quita 2, rompe objetos y hiere
  a aldeanos, nunca al caballero. El caballero reacciona como en la defensa perfecta, sin contraataque; suena
  `fuego_devuelto` y se emite `Jugador.proyectil_devuelto`. Fuera de las ventanas, la bola se bloquea como siempre.
- **Ataque en caída** (armas cuerpo a cuerpo, `Equipo.MELE`; hoy la espada): en el aire, atacar solo vale si se saltó
  (caer por un borde no cuenta) y los pies están a ≥ 0,95 m (`ALTURA_PERSONAJE`) del suelo que hay debajo. Un salto en
  llano sube 0,94 m: solo se puede desde pilares y plataformas. Corta la subida, cae un 40 % más rápido con la espada
  alzada (clip congelado en el fotograma 8) y al tocar suelo da un mandoble de 2 de daño delante (impacto en el 12).
  Es **imbloqueable** (ningún escudo lo para) y además suelta una **onda de radio 1** alrededor del caballero (también
  detrás): 2 de daño a quien esté pegado. Agachado después del golpe es vulnerable (`en_recuperacion()`).
- **Radios en «personajes»** (`scripts/nucleo/medidas.gd`): radio 0 = nuestro cuerpo, 1 = cabe un personaje pegado, 2 = dos
  más allá… Con cuerpos de 0,25 m: radio N = 0,25 + 0,5·N m (1 = 0,75 m, 2 = 1,25 m). Se usa `Medidas.radio(n)`
  para cualquier efecto de área; la bola de fuego es radio 2,5 (los mismos 1,5 m de antes).
- **Golpear un escudo:** si el enemigo para el golpe, el combo rebota: el caballero retrocede 0,4 m, el brazo se frena y
  no se puede encadenar. Es la brecha que espera el esqueleto (`Jugador.en_recuperacion()`).
- **Parry del esqueleto al atacar** (tarea `mejora-esqueletos`): mientras un esqueleto con escudo prepara su tajo
  (`Esqueleto.en_ventana_parry()`, hasta su impacto; brilla el canto del escudo, sin sonido), un espadazo de
  frente devuelve `Golpe.PARRY`: el caballero queda aturdido 1 s (`Jugador.aturdir`, estado `ATURDIDO`, componente
  `Aturdimiento`) y el esqueleto repite el tajo. Por la espalda, la estocada en carrera y el ataque en caída le entran.
- **Pausa:** `get_tree().paused` congela el árbol; la interfaz tiene `process_mode = ALWAYS` para seguir respondiendo.
- **Fijar enemigo:** el más cercano (prefiere el que está delante), hasta 9 m. Si el fijado muere, el foco salta al enemigo
  vivo más cercano dentro de la mitad del campo visual (la mitad del alto que abarca la cámara: 4,25 m); si no hay
  ninguno, se suelta. Al caer el caballero se suelta siempre. La cámara se desplaza para encuadrar a
  los dos. El caballero queda siempre de cara al fijado y la locomoción pasa a un espacio de mezcla 2D (un rombo:
  marcha normal delante, `caminar_atras` detrás, `paso_izq` y `paso_der` a los lados; las diagonales mezclan dos).
  De lado o hacia atrás va a la misma velocidad que de frente; solo la guardia la reduce (a la mitad).
- **Velocidad y equipo:** la velocidad de carrera es `Equipo.VELOCIDAD_BASE` (3,8 m/s; es la constante que hay que
  tocar para probar) × (1 + la suma de `Equipo.MOD_VELOCIDAD` de lo que se lleva): coraza −0,2, escudo −0,1, túnica,
  espada y bastón 0. Coraza + escudo = 2,66 m/s; solo coraza = 3,04; túnica = 3,8. Andar es el 40 % de correr.
  Una pieza nueva solo tiene que añadir su valor a `MOD_VELOCIDAD`. No afecta a la voltereta, y en el aire se va a la velocidad base: al despegar, la velocidad horizontal sube
  en proporción, así que el salto mide lo mismo con cualquier equipo (el foso se salta igual con coraza).
  El paso lateral es un chassé (abre una pierna y junta la otra con un saltito): sin rodillas, un paso normal
  apenas avanza.
- **Acciones:** se superponen a la locomoción con fundidos de 0,06–0,2 s. Para encadenar el combo se entra en el
  golpe siguiente por su fotograma de preparación (nodo `TimeSeek`).
- **Salto:** el despegue es inmediato (el clip entra por el fotograma 7, justo antes de despegar), la pose de
  vuelo se congela mientras dure la caída y el aterrizaje salta al aplastamiento del clip. Salto variable
  (soltar pronto = más bajo), *coyote time* y búfer de pulsación: perdona pulsar un pelín tarde o pronto.
- **Guardar las armas** (componente `Funda` + reglas puras `EstadoFunda`, tarea `guardar-armas`): cruceta abajo / ↓
  las guarda a la espalda y las saca (clips `guardar` y `sacar`, solo los brazos: se anda mientras). Guardadas,
  atacar, defender o fijar las sacan sin atacar (defender alza la guardia si sigue pulsado); en el aire no se guardan
  ni se sacan; la voltereta, el salto o un golpe cortan la transición (la resuelve el fotograma de cambio). Al entrar
  en una zona poblada se guardan solas; aparecer dentro las guarda al instante. Con ellas guardadas, la marcha es la de
  brazos sueltos (`*_libre`, `Animador.libre_obj`). Las copias de la espalda (`funda_*`) las enseña
  `AparienciaJugador.poner_en_espalda()`.
- **Correr** (componente `Carrera`, tarea `correr`): el botón de esquivar se lee con `PulsacionEsquivar` (pura): soltarlo
  antes de 0,25 s es voltereta (sale al soltar); mantenido, se corre a `Carrera.FACTOR_CARRERA` (1,4) × la velocidad
  del equipo (coraza + escudo 3,72 m/s; túnica 5,32), sin aguante. La guardia lo corta; con enemigo fijado se corre
  mirando hacia donde se va. El salto en carrera mide lo mismo que trotando (al despegar se baja a la velocidad base).
  Polvo cada 0,25 s. La locomoción tiene un tercer punto, `esprintar`, más allá de `correr`.
- **Estocada en carrera:** tras ≥ 0,3 s corriendo con espada, atacar lanza `ataque_carrera` (estado `ESTOCADA`):
  conserva la velocidad hasta el impacto (fotograma 6) y se frena hasta el 10; golpe del 5 al 8 en una esfera de radio 1
  (`Medidas.radio(1)`) a radio 1 por delante: 1 de daño y empuje de 1,5 m en 0,5 s. Contra un escudo alzado
  (`Golpe.rompe_guardia`): sin daño, el esqueleto queda aturdido 1 s y retrocede 1,5 m, y el caballero no rebota.
  No encadena con el combo ni se cancela antes del fotograma 16.
- **Pasos** (componente `PasosJugador`, tarea `pasos`): suenan con los pies, no por distancia. El `Animador` lee la
  fase real del ciclo de marcha del `AnimationTree` (`parameters/marcha/current_position`; todos los clips de marcha
  duran 1 s estirados y van sincronizados) y emite `pisada(fuerte)` al cruzar un apoyo (`Animador.APOYOS_FRENTE`: 0 y
  0,5; de lado, `APOYOS_LADO`, con la junta del chassé suave a −4 dB), en el suelo, con la marcha visible y sin una
  acción encima. Lo que se pisa lo dice el nivel activo (grupo `mapa`, `suelo_en(p)`): en la demo tierra en la aldea y
  piedra en lo demás. Tras ≥ 0,2 s en el aire suena `aterrizaje_<suelo>`, más fuerte cuanto más larga la caída;
  reaparecer no cuenta. Solo el caballero emite pisadas (`Animador.con_pisadas`).
- **Voltereta:** impulso con velocidad decreciente (2,5 m), invulnerable entre 0,03 y 0,5 s, se puede guiar un
  poco y cancelar al final moviéndose, saltando o atacando.
- **Golpes:** consulta de esfera delante del caballero en los fotogramas de impacto; al acertar, *hitstop*
  (congelar el juego unas centésimas) y una sacudida mínima de cámara.
- **Legibilidad en isométrica:** sombra de mancha justo debajo (dice dónde vas a caer). Lo que tapa al caballero
  (pilares, muros, casas, árboles) se vuelve casi transparente con tramado y él se ve tal cual, sin silueta: lo hacen
  los sombreadores del escenario con `arte/shaders/no_tapar.gdshaderinc` (radio 2,4 m en pantalla; deja ver un 12 %;
  el suelo que pisa nunca se agujerea), y `CamaraIso` les pasa cada fotograma dónde está el caballero y hacia dónde
  mira (uniforms globales `jugador_pos` y `camara_dir`, en `project.godot`). Un material de escenario nuevo tiene que
  incluirlo para no tapar (como `escenario`, `copa` y `liso`).

## Mantenimiento

- Los `.glb` son copia de `arte/exportados/` (Godot solo importa lo que hay dentro del proyecto). Tras regenerarlos:
  `cp arte/exportados/caballero/caballero_v3_animado.glb juego/arte/caballero/` y
  `cp arte/exportados/esqueleto/esqueleto_v1_animado.glb juego/arte/esqueleto/` y
  `cp arte/exportados/arquero/arquero_v1_animado.glb juego/arte/arquero/` (y así con los demás, p. ej.
  `cp arte/exportados/capitan/capitan_v2_animado.glb juego/arte/capitan/`; también `sacerdote`, `curandero` y
  `hechicero_oscuro`)
- Vídeo de prueba con el piloto automático (escribe un AVI; no se versiona):
  `Godot_v4.7.2-stable_win64_console.exe --path juego --resolution 1280x720 --write-movie ../arte/previews/demo/demo_piloto.avi --fixed-fps 30 -- --piloto`
  Guiones: `--guion=combate` (fijar, parry, defensa perfecta), `--guion=arquero` (flechas clavadas y bloqueadas),
  `--guion=acoso` (dos esqueletos contra la guardia), `--guion=lateral` (rodear a un fijado; `--frente`: de cara a
  cámara), `--guion=estrategia` (escudo del esqueleto, rebote, contraataque, castigo por la espalda y pausa),
  `--guion=ajustes` (menú de pausa con teclas, salto de foco, foco al caer, machacar parry), `--guion=equipo` (menú de
  equipo con teclas, reglas de vida y escudo, maná, bolas de fuego: daño, radio, fijado, guardia, escenario), `--guion=foso` (saltar el foso con cada equipo),
  `--guion=reinicio` (reiniciar desde la pausa y con R), `--guion=bloqueo_fuego` (devolver bolas de fuego). El recorrido aparta a los enemigos. Cada guion anota
  `✓/✗` y sale con código 1 si algo falla: juntos forman la **batería de pruebas** (`pruebas.bat`,
  `pruebas/LEEME.md`). En modo piloto se ignoran
  teclado y mando reales.
- `utilidades/inspeccionar.gd` lista nodos y clips del caballero; `utilidades/hoja_contactos.gd` monta hojas de
  fotogramas para revisar movimiento.
