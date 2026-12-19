# El mago negro como jefe (suelto, en una escena de muestra)

- **Tarea:** `mago-negro-jefe`
- **Estado:** implementada
- **Creada:** 2026-12-18 · **Última revisión:** 2026-12-18

## Petición original

> El mago negro como enemigo jefe: vuela, lanza, se aturde y cae, con su barra de vida. Suelto en una escena de muestra, sin esqueletos ni cámara del templo. Lee docs/niveles/tutorial_03_prompt.md §5.1, §5.2, §5.3, §5.8 y §7, y docs/mago_negro.md entero; mira docs/niveles/tutorial_03_fases.png y docs/niveles/tutorial_03_vistas.png. Fichas: enemigos, proyectiles, defensa, interfaz_y_controles. El modelo y los 16 clips ya están en juego/arte/mago_negro/: no toques los .glb.
>
> Alcance: MagoNegro (extiende Enemigo) y mago_negro.tscn, con los métodos y señales de §5.2. Vuelo fluido con altura propia (Enemigo aplica gravedad siempre), clip según la dirección, y un aro naranja en el suelo debajo de él. FasesJefe (pura, con pruebas): 40 de vida, cuatro fases de 10, umbrales exactos, daño por tipo de golpe, tope de 5 por aturdimiento. Bola del jefe: alcance, daño y velocidad por bola; devuelta, persigue siempre a quien la lanzó y atraviesa a los esqueletos hiriéndolos. Las bolas del bastón y de los magos no cambian (arena y bloqueo_fuego en verde). Ráfaga de n bolas con 0,65 s de separación. Comprueba en un guion que las tres se pueden devolver seguidas (§7). Alcance de fijado por enemigo: 20 m para el jefe, 9 m para el resto. BarraJefe en Interfaz, genérica para futuros jefes. Clip de derrota con sus fotogramas de efectos y el cambio por sombrero_caido_v1.glb, que de momento no se puede inspeccionar. Escena de muestra (F6), como muestra_drazgo: una sala vacía de 16 × 16 m con cuatro braseros, donde el mago repite sin parar el ciclo de la fase 1 (a ras de suelo, se le puede pegar y aturdir), el de la 2 o el de la 3; una variable lo elige.
>
> Hecha cuando: en la muestra, el vuelo se ve suave y le sigo sin perderlo; le devuelvo una bola y le llega aunque ya se esté moviendo; la barra baja, marca los cambios de fase y al vaciarse el mago se esfuma en su sombrero. Enséñame un GIF del vuelo antes de cerrar los tiempos.

Referencias (copias en `recursos/`): `tutorial_03_fases.png` (las cuatro fases, ciclos y tiempos) y `tutorial_03_vistas.png`
(el encuadre y la **barra de vida del jefe**: 56 % del ancho, 18 px de alto, a 72 px del borde inferior sobre base
1600 × 900; nombre en serif sobre la barra, tres marcas en forma de rombo claro en el 25, 50 y 75 %, relleno rojo
anaranjado, lo recién perdido en dorado, marco fino dorado).

## Resumen

Se construye el jefe como pieza reutilizable y se prueba suelto: `MagoNegro` (vuelo, bolas, ráfagas, aturdimiento, cambio
de fase, derrota), la regla pura `FasesJefe`, las ampliaciones de `BolaFuego` (alcance, daño y velocidad por bola; devuelta
persigue a quien la lanzó y atraviesa a los esqueletos), el alcance de fijado por enemigo, `BarraJefe` y una escena de
muestra (`muestra_mago_negro`, F6). La pelea completa del tutorial 03 (esqueletos, resurrecciones, sellos, cámara de
duelo, sombrero inspeccionable, esperanza) es otra tarea que usará esto.

## Experiencia de juego buscada

- El mago **flota**: sale, vuela de esquina en esquina con aceleración y frenada suaves, mirando siempre al caballero, y
  el clip de vuelo cambia según hacia dónde se mueve respecto a su frente. Un **aro naranja en el suelo** debajo de él
  dice dónde está de verdad.
- Se le puede **fijar desde 20 m** y no se pierde al volar.
- Las bolas se ven venir (6–7 m/s). Se **devuelven con parry o defensa perfecta** y la devuelta **le persigue**: le llega
  aunque ya haya echado a volar. Las tres de una ráfaga se pueden devolver seguidas (0,65 s de separación).
- La **barra** baja al momento, deja un rastro dorado 0,4 s y late al llegar a cada marca. Al cruzar una marca, el mago
  se queda invulnerable 2,5 s y hace `conjuro_grande`.
- Al vaciarse, **se esfuma en su sombrero**: cuatro rayos, el cuerpo se traga en el sombrero, que cae y se vence.

## Alcance

- **Incluye:**
  - `MagoNegro` (`mago_negro.gd`, `mago_negro.tscn`) con los métodos y señales de §5.2 del prompt.
  - `FasesJefe` (clase pura) con prueba unitaria.
  - Ampliación de `BolaFuego`: alcance, daño y velocidad por bola; devuelta persigue a su lanzador original; atraviesa y
    hiere a los esqueletos (y a cualquier `Enemigo` que no sea su lanzador); id de ráfaga.
  - Ampliación de `Devolucion` / `DevolverProyectil`: la bola del jefe vuelve siempre al jefe.
  - Ampliación de `Golpe` (tipo de golpe) y de `Jugador` (marcar tajo / caída / parry).
  - Alcance de fijado por enemigo (`Enemigo.alcance_fijado`, 9 m por defecto; 20 m el jefe) en `Fijador`.
  - `BarraJefe` (componente de `Interfaz`) con `mostrar(nombre, maxima, marcas)`, `poner(vida)`, `ocultar()`.
  - Clip `derrota` con sus fotogramas de efectos (6, 14, 22, 32, 54, 66) y cambio por `sombrero_caido_v1.glb` en el 84.
  - Escena de muestra `muestra_mago_negro.tscn` + `muestra_mago_negro.gd`: sala vacía de 16 × 16 m, cuatro braseros.
  - Guiones del piloto y pruebas unitarias; texto `t3_jefe` en `textos.csv`.
- **No incluye (lo hará otra tarea):** esqueletos, resurrecciones, `CombateMagoNegro`, sellos, cámara de duelo (§5.7),
  cinemática de ④, aviso «Ve a por él», `EstadoJuego` (indicadores del jefe), muerte y reaparición del caballero en la
  cámara (§5.9), las tres llamitas del frame 54 y la inspección del sombrero (`Interactuable`, `BrilloUsable`, panel de
  túnica y bastón), fase 4 completa (lacayos), y cualquier cambio de `.glb`, de `tramo_camara` o de `docs/niveles/`.

## Diseño

### MagoNegro

- Escena `mago_negro.tscn` con el modelo `juego/arte/mago_negro/mago_negro_v1_animado.glb` (sin tocarlo). Cápsula de
  0,25 × 0,95 m (radio en personajes según `Medidas.radio()`, nunca cilindro). Extiende `Enemigo`:
  `vida_maxima = 40` (la vida real la lleva `FasesJefe`; `Enemigo.vida` se mantiene sincronizada para no romper
  fijado, marcador y `esta_vivo()`), `jefe = true`, `sigilo = false`, `rearmarse = false`, `reinicio_memorial = false`,
  `suelta_esperanza = false`, `alcance_fijado = 20.0`. **Sin rombos** sobre la cabeza (el marcador de `Enemigo` se
  oculta).
- **Altura propia:** `Enemigo._physics_process` aplica gravedad siempre. `MagoNegro` la sustituye en vuelo con su propio
  estado `VUELO` (mismo `Estado` de `Enemigo` o uno propio, decide Claude): fija `velocity.y = 0`, mueve cuerpo y
  colisión juntos a la altura del vuelo (la cápsula sube con él) y se posa (`posarse`) a ras de suelo cuando le toca.
  Hay que **comprobar que `esta_vivo()` sea cierto en vuelo y en aturdimiento** para que se le pueda fijar (en `GUION`
  daría falso: no usar `GUION` para el vuelo).
- **Métodos** (§5.2): `volar_a(punto, altura, segundos)`, `lanzar_bola()`, `lanzar_rafaga(n, separacion)`,
  `conjurar_grande()`, `aturdir_jefe()`, `retirarse_a(punto)`, `derrotar(punto_caida)`.
  **Señales:** `herido(dano)`, `recuperado`, `ha_llegado`, `bola_lanzada(bola)`, `rafaga_terminada`, `derrotado`
  (más `fase_cambiada(fase)` para la muestra y la barra).
- **Vuelo fluido:** *smootherstep* de posición (aceleración y frenada suaves), arco lateral de 1,2 m y subida de 0,4 m a
  mitad de camino. Mira siempre al caballero. El clip sale de la dirección de movimiento respecto a su frente:
  `flotar_avanzar`, `flotar_atras`, `flotar_der`, `flotar_izq`, y `flotar` parado. El cambio de clip usa la velocidad
  suavizada (no la instantánea) y un fundido corto para que no parpadee al invertir la dirección. Al despegar,
  `elevarse` (30 fotogramas, acaba en `flotar`); al posarse, `posarse` (24, acaba en `reposo`).
- **Aro naranja:** un disco plano emisivo sobre el suelo, justo debajo de él, mientras esté en el aire (> 0,3 m).
  Se proyecta con rayo al suelo (`Capas.SUELO`), crece/se apaga con la altura. Es un nodo hijo del jefe o del mundo
  que se libera solo (nada de `static var`). Material compartido vía `Recursos.obtener()`.
- **Lanzar bola** (`lanzar_bola()`): clip `lanzar` (28 fotogramas); la bola sale en el **fotograma 12** desde la mano
  izquierda, apuntada a donde esté el caballero **al soltar**. Bola del jefe: daño 1, 6 m/s (fases 1–2) o 7 m/s (3–4),
  alcance 24 m.
- **Ráfaga** (`lanzar_rafaga(n, separacion)`): n bolas con `separacion` (0,65 s por defecto) entre una y otra, cada una
  apuntando a donde está el caballero al salir; emite `bola_lanzada` por cada una y `rafaga_terminada` tras la última.
  Cada bola lleva un `id_rafaga` común.
- **Conjuro grande** (`conjurar_grande()`): clip `conjuro_grande` (60 fotogramas): carga en la brasa del bastón
  (fotogramas 16–34), suelta en el 36. En la muestra solo se usa para el cambio de fase.
- **Aturdimiento** (`aturdir_jefe()`, fase 1): clip `aturdido` en bucle, 3 s. Mientras dura le entra todo, hasta **5 de
  daño** (tope de `FasesJefe`); el golpe que completa los 5 le despide hacia atrás y corta el aturdimiento. Al
  recuperarse (`recuperado`), invulnerable, `retirarse_a(punto)`: vuela en 1,2 s al puesto más alejado del caballero.
- **Invulnerable** (cambio de fase, retirada, derrota): el golpe rebota con chispas violetas, sin quitar vida y sin
  mover la barra.
- **Qué daño recibe y de qué:** `recibir_golpe()` pide el tipo al `Golpe` (ver abajo) y se lo pasa a `FasesJefe`, que
  decide el daño. El jefe **no** usa `Enemigo.recibir_golpe` tal cual: lo sobrescribe (si no, `golpe.dano` entraría
  directo).
- **Derrota** (`derrotar(punto_caida)`): clip `derrota` (84 fotogramas). En los primeros 40 se desliza a `punto_caida`.
  Efectos: fotogramas **6, 14, 22, 32** rayo + explosión sobre el cuerpo, cada vez mayores; **54** última explosión
  (tapa que el cuerpo ya no está); **66** golpe del sombrero en el suelo (polvo y «pof» sordo); **84** se cambia el modelo
  por `sombrero_caido_v1.glb` en el mismo sitio y giro, **sin** `Interactuable` ni `BrilloUsable` (de momento no se
  inspecciona). Antes de reutilizar el muñeco tras `derrota`, `reset_physics_interpolation()` (aviso de
  `docs/mago_negro.md`). Se borran los proyectiles del jefe; la barra se oculta 1 s después de la muerte. Efectos con
  `Efectos.*` (solo él toca la escala de tiempo); sonidos reutilizados de los existentes (`fuego_explota`, `impacto`),
  sin audio nuevo.

### FasesJefe (clase pura, `RefCounted`)

- Lleva la vida (40, `@export`-able desde quien la cree) y las cuatro fases de 10. **Cada fase empieza justo en 30, 20 y
  10:** el daño que sobra en el golpe que cambia de fase **se pierde** (la vida se queda en el umbral), y hasta que
  termina el cambio de fase no entra más daño.
- Entrada: `FasesJefe.new(vida_maxima := 40, por_fase := 10, tope_aturdimiento := 5)`; `golpear(tipo, indice_en_rafaga)
  -> Resultado` con `{dano_aplicado, vida, fase, cambio_de_fase, derrotado}`; `fase()`, `vida()`, `en_cambio()`,
  `terminar_cambio()`, `empezar_aturdimiento()`, `terminar_aturdimiento()`, `dano_del_aturdimiento()`.
- Tipos de golpe (enumeración propia, sin depender del motor): `TAJO` (1), `CAIDA` (2), `BOLA_DEVUELTA` (2 la primera
  devuelta de la ráfaga, 1 las siguientes), otro (p. ej. golpe de parry): por defecto, `golpe.dano` limitado a 2.
  Cada ráfaga cuenta las devueltas (`devueltas_de_la_rafaga(id)`): la **primera que devuelves** vale 2 y las siguientes 1.
- **Tope de 5 por aturdimiento:** el golpe que lo completa se aplica con el daño que falte para llegar a 5 (no más) y
  devuelve `fin_aturdimiento = true`.
- Umbrales exactos: vida 40→31 es fase 1; llegar a 30 es fase 2; a 20, fase 3; a 10, fase 4; a 0, derrotado.
  Un golpe que cruza dos umbrales a la vez no se salta ninguno: se queda en el primero.

### Bola del jefe (`BolaFuego`)

- **Por bola:** `alcance` (14 m por defecto, igual que ahora; 24 m el jefe), `dano_hostil` y `vel_hostil` (ya existen
  los dos últimos). Las constantes de las bolas del bastón y de los magos **no cambian**.
- **Devuelta:** hoy `devolver()` pone `_objetivo = null`. Se guarda el lanzador original (`_lanzador_inicial`; ahora
  `_lanzador` se pisa con el caballero en `_tocar_jugador`) y, si la bola es de un jefe (`persigue_a_origen = true`),
  la devuelta **persigue siempre** a ese jefe: velocidad 9 m/s, giro 6 (`GIRO_PERSECUCION` por bola; hoy 3 y no cambia
  para las demás), sin perderlo aunque haya echado a volar. Si el origen ya no existe o ha muerto, sigue recta y
  explota al alcance, sin errores.
- **Atraviesa a los esqueletos:** la devuelta de un jefe, al tocar un `Enemigo` que no es su origen, le **hiere (2)** y
  **sigue** (no explota); solo explota contra el escenario, al alcance o al llegar al jefe. Si da al jefe: golpe de tipo
  `BOLA_DEVUELTA` con el `id_rafaga` y su explosión normal; al jefe invulnerable rebota sin daño.
- **Las bolas del bastón y de los magos no cambian** (`arena` y `bloqueo_fuego` en verde). Las de L8 y L9 (otra tarea)
  seguirán la regla de hoy y, si dan al mago, le herirán.
- **Elección de dirección:** `Devolucion` / `DevolverProyectil.direccion()` no se toca; `BolaFuego._tocar_jugador` pregunta
  primero a la bola si `persigue_a_origen`; en ese caso la dirección es `punto_fijado()` del origen y no se llama al
  cono ni al rebote.

### Ampliación de Golpe y de Jugador

- `Golpe.tipo: StringName` (`TAJO`, `CAIDA`, `BOLA_DEVUELTA`, `OTRO`) y `Golpe.id_rafaga: int` (−1 si no aplica). Quien
  construye el golpe lo pone: `Jugador._golpe_espada()` (tajo, o caída según llegue), `Jugador.onda de caída`
  (`CAIDA`), y `BolaFuego._explotar()` / el contacto de la devuelta (`BOLA_DEVUELTA`).
- El resto de golpeables ignoran el campo: sin cambios para esqueletos, vasijas ni `Jugador`.

### Alcance de fijado por enemigo

- `Enemigo.alcance_fijado := 9.0` (`@export`; 20 m en el mago). `Fijador.a_tiro()` y el soltado automático
  (hoy `alcance * 1.4`) usan el del enemigo en lugar del único `alcance_fijar` de `Jugador`. Para el resto, igual que
  hoy. `Jugador.alcance_fijar` se mantiene como el valor por defecto.

### BarraJefe (componente de Interfaz)

- Control hijo de `Interfaz`, como `ContadorEsperanza`. `mostrar(nombre: String, maxima: int, marcas: Array[float])`
  (llena la barra en 0,8 s), `poner(vida: int)` (baja al momento; lo perdido queda en dorado 0,4 s y se vacía; cuando la
  vida cruza una marca, **late una vez**), `ocultar()`. **Escucha señales** (no la pinta nadie a mano): el
  `MagoNegro` emite `vida_cambiada(vida, maxima)` y la escena de muestra (o quien conecte) la enlaza a `BarraJefe`.
- Medidas y aspecto: ver «Referencias». Centrada abajo, 56 % del ancho, 18 px de alto, a 72 px del borde inferior (base
  1600 × 900, escala con el tamaño de la ventana como el resto de la interfaz). Los avisos (130–220 px sobre el borde)
  siguen justo encima, **sin moverse**. Sin números. Texto: clave `t3_jefe` = «El mago negro» (provisional, en
  `juego/datos/textos.csv`; rehacer la traducción compilada si el proyecto lo exige).
- Genérica: marcas en tantos por uno (para este jefe, 0,25 / 0,5 / 0,75), nombre por parámetro, máxima por parámetro.

### Escena de muestra `muestra_mago_negro.tscn`

- Como `muestra_drazgo`: se abre suelta con F6, `Arranque.se_queda()`, raíz con `Entorno`, `Luna`/luz, `Jugador`,
  `Camara`, `Interfaz`. Sala vacía de 16 × 16 m (suelo y cuatro muros bajos; esquinas dentro: P1 (−4,−4), P2 (4,−4),
  P3 (4,4), P4 (−4,4) respecto al centro) con **cuatro braseros** (los de `muestra_drazgo._fuego()`, reutilizados o
  extraídos a un componente), uno en cada esquina; naranja, y violeta desde la fase 3.
- **Cámara:** zoom «lejos» desde el principio (`CamaraIso.forzar_lejos` o fijando `ZOOM_LEJOS`) y el fijado a 20 m pesando
  en la cámara como siempre. **Sin** foco 40/40/20 (eso es la tarea de la cámara de duelo).
- **Variable de ciclo:** `@export_enum("fase_1", "fase_2", "fase_3", "fase_4") var ciclo` en `muestra_mago_negro.gd`
  (por defecto fase_2). **El ciclo elegido no cambia solo:** se repite sin parar pase lo que pase con la vida. La barra y
  `FasesJefe` siguen la vida real.
  - **fase_1:** flota a ras de suelo en B1/B2/B3 (relativos a la sala); bola cada 8 s, la primera a los 4 s; se le puede
    pegar y aturdir; al recuperarse se retira a otro puesto en 1,2 s.
  - **fase_2:** P1→P2→P3→P4, la primera esquina la más alejada del caballero y se salta la que esté a < 4 m; ciclo de
    3,6 s: vuelo 1,7, apunta 0,5, quieto 1,4; una bola por esquina a 6 m/s; a 2,2 m.
  - **fase_3:** esquina al azar sin repetir, 1,1 s por los lados y 1,5 s en diagonal, ráfaga de tres a 7 m/s con 0,65 s
    entre bolas, 1,0 s quieto, 2,2 m.
  - **fase_4:** igual que la 3 con vuelos de 1,3 s (1,7 en diagonal) y 2,0 s quieto (sin lacayos ni resurrecciones). Es
    una propuesta de Claude: coste casi nulo.
- **Cambio de fase en la muestra (versión mínima):** al cruzar 30, 20 o 10 de vida: la barra late, el jefe queda
  invulnerable 2,5 s, sin bolas, va al centro, `conjurar_grande()` y, pasados los 2,5 s, retoma el ciclo elegido. En el
  cambio a la fase 3 (a 20) los cuatro braseros pasan de naranja a violeta (fundido corto); no vuelven a naranja. Sin
  temblor de cámara, sin desmoronar nada.
- **Derrota:** a 0 de vida, `derrotar()` hacia el punto de caída (2 m hacia el centro desde la esquina más cercana).
  Después el sombrero queda donde cayó, sin brillo ni interacción. Para repetir, se vuelve a abrir la escena.
- **Muerte del caballero en la muestra:** reaparece donde empezó con el mecanismo de siempre; el jefe, la barra y las
  bolas se reinician (decisión de Claude; es una muestra).

### Casos límite

- Daño que sobra al cruzar un umbral: se pierde. Dos golpes en el mismo fotograma: el segundo ve la fase y el cambio.
- Golpe durante el cambio de fase, la retirada o la derrota: rebota, sin daño.
- Fase 1: aturdirse con la barra cruzando un umbral en mitad del aturdimiento: el golpe cuenta como cambio de fase y corta
  el aturdimiento (prima el cambio de fase).
- Bola devuelta cuando el jefe ya está derrotado o invulnerable: no hay persecución errática; se desvanece al llegar.
- Devolver una bola de otro tirador (mago normal) no cambia: sigue `Devolucion`.
- Fijado: el jefe sale de los 20 m: se suelta a 28 m (×1,4), no a 12,6.
- Con mando y con teclado: nada nuevo en los controles.
- Pausa y menú abierto: `FasesJefe` y el mago usan `delta` de física y `await esperar(s)`, así que se paran solos.
- Memoria: bolas, aro y efectos se borran solos; al cerrar la escena no quedan nodos huérfanos (la batería falla si hay
  fuga).
- Reiniciar partida o salir al menú: `Sonidos.salir()` y todo lo creado se libera.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Variable de ciclo vs fase real en la muestra | El ciclo elegido no cambia solo; la barra sigue la vida | Modo «auto» y solo 1–3: el auto cambia el ciclo sin que lo pidas; limitar a 1–3 deja el 4 sin probar | Álvaro |
| Cambio de fase en la muestra | Versión mínima: invulnerable 2,5 s, `conjuro_grande`, latido y braseros violeta en la 3 | Solo barra (no prueba el cambio); completa con temblor (roza la cámara de duelo) | Álvaro |
| Cámara de la muestra | Zoom «lejos» existente | Foco 40/40/20 anticipa otra tarea | Álvaro |
| Ciclo 4 en la muestra | Se añade como cuarto valor | No hacerlo: nadie lo probaría hasta la pelea | Claude (propuesta) |
| Colisión del jefe al volar | Sube con el cuerpo (§5.2) | `docs/mago_negro.md`: «no sube al flotar» (anterior; se corrige) | Claude |
| Tipo de golpe | Campo `tipo` en `Golpe` | Deducir del daño (el parry también hace 2) | Claude |
| Llamitas del jefe | Fuera: `suelta_esperanza = false` | Dejar que el sorteo de `Enemigo._morir` dé 3 llamitas de una vez en la muestra | Claude |
| Sombrero inspeccionable | Fuera, sin `Interactuable` | Hacerlo ahora (pide panel y clips de memorial) | Claude, según la petición |
| Valores de ajuste | Variables exportadas o `Resource` | Constantes: no se podría ajustar jugando | Claude (§7) |

## Impacto en lo existente

- **`Enemigo` gravedad y `GUION`:** el jefe no usa `GUION` para volar y sobrescribe `_physics_process`/`_comportamiento`
  sin romper a los demás.
- **`BolaFuego`:** `_lanzador` se pisa al devolver: se guarda el original aparte. La devuelta de un jefe no explota con el
  primer `Enemigo`. Cambios aditivos con valores por defecto iguales a los de hoy; `arena` y `bloqueo_fuego` deben seguir
  en verde sin tocar.
- **`Fijador`:** hoy un solo alcance de `Jugador` (`alcance_fijar`, 9 m; suelta a ×1,4). Pasa a leerse del enemigo.
- **`Golpe`:** campo nuevo con valor por defecto: el resto no se entera.
- **`docs/mago_negro.md`:** corrige «La colisión no sube al flotar» (§5.2 del prompt manda). Se actualiza al terminar.
- **`docs/niveles/tutorial_03_prompt.md` §5.5** dice que ningún enemigo sortea esperanza: ya no es cierto (tarea
  `esperanza-enemigos`, en `main`). No se toca aquí; lo anoto para quien implemente la pelea.
- **Presupuesto:** 7.194 triángulos del mago (límite 8.000), sin cambios.
- **Arranque:** una escena aparte, sin coste en el arranque normal.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/mago_negro.gd` (nuevo) + `juego/escenas/mago_negro.tscn` (nuevo) | El jefe |
| `juego/scripts/personajes/fases_jefe.gd` (nuevo) | Regla pura de vida y fases |
| `juego/scripts/combate/bola_fuego.gd` | Alcance, giro y velocidad por bola; devuelta persigue; atraviesa; `id_rafaga` |
| `juego/scripts/combate/golpe.gd` | `tipo`, `id_rafaga` |
| `juego/scripts/personajes/jugador.gd` | Marcar `tipo` en `_golpe_espada()` y en la onda de caída |
| `juego/scripts/personajes/devolver_proyectil.gd` | No se toca la regla; solo se consulta a la bola antes (o se hace en `BolaFuego._tocar_jugador`) |
| `juego/scripts/personajes/enemigo.gd` | `alcance_fijado`, `vida` sincronizable, ocultar marcador |
| `juego/scripts/personajes/fijador.gd` | Alcance por enemigo (`a_tiro`, soltado a ×1,4) |
| `juego/scripts/interfaz/barra_jefe.gd` (nuevo) + `interfaz.gd` | El componente y su accesor `barra_jefe()` |
| `juego/scripts/escenario/muestra_mago_negro.gd` (nuevo) + `juego/escenas/muestra_mago_negro.tscn` (nuevo) | Escena de muestra |
| `juego/datos/textos.csv` | Clave `t3_jefe` |
| `juego/pruebas/unitarias/prueba_fases_jefe.gd` (nuevo) + guiones `mago_negro_vuelo.gd`, `mago_negro_devolver.gd` (nuevos) + `cobertura.txt` | Pruebas |
| `ia/conocimiento/…` y `docs/mago_negro.md` | Ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/enemigos.md`, `proyectiles.md`, `defensa.md`,
  `interfaz_y_controles.md`, `camara_y_fijado.md` (fijado y zoom); `ia/conocimiento/estructura/personajes.md`,
  `combate.md`, `interfaz.md`, `escenas.md`, `escenario_objetos.md` (`muestra_drazgo`), `pruebas.md` y `arte.md` (mago
  negro). Del prompt `docs/niveles/tutorial_03_prompt.md` solo §5.1, 5.2, 5.3, 5.8 y 7, y `docs/mago_negro.md` entero.
- **Actualizar o crear al terminar:**
  - `mecanicas/enemigos.md` (el jefe: vuelo, aturdimiento, fases) y, si crece, una ficha nueva `mago_negro_jefe.md`
    añadida a `mecanicas/INDICE.md`; `mecanicas/proyectiles.md` (bola del jefe, devuelta persigue y atraviesa);
    `mecanicas/defensa.md` (tres bolas devolubles); `mecanicas/interfaz_y_controles.md` (barra del jefe);
    `mecanicas/camara_y_fijado.md` (alcance de fijado por enemigo).
  - `estructura/personajes.md` (`MagoNegro`, `FasesJefe`, `alcance_fijado`, `Fijador`), `combate.md` (`BolaFuego`, `Golpe`),
    `interfaz.md` (`BarraJefe`), `escenas.md` (`muestra_mago_negro.tscn`, `mago_negro.tscn`), `pruebas.md` (guiones nuevos),
    `escenario_objetos.md` o `escenarios` (muestra), índices con palabras clave: jefe, mago negro, barra de vida,
    fases, aturdimiento, ráfaga, aro. Todo archivo nuevo debe estar en su ficha (`prueba_conocimiento`).
  - `docs/mago_negro.md`: la colisión sí sube al volar; quitar «Aún no está en el juego».
- **Corregido durante el refinado:** nada en `ia/`; las discrepancias (colisión al flotar, §5.5 del prompt) quedan
  anotadas arriba.

## Arte y sonido

- No se tocan `.glb`. Clips usados: `reposo`, `caminar`, `flotar*` (5), `elevarse`, `posarse`, `lanzar`,
  `conjuro_grande`, `aturdido`, `recibir_dano`, `derrota`. Fotogramas de disparo: `lanzar` 12; `conjuro_grande` 16–34 y 36;
  `derrota` 6, 14, 22, 32, 54, 66 y 84. **Si un clip no existe con el nombre esperado en el `.glb`, se para y se avisa**
  (no se inventa). `sombrero_caido_v1.glb` se instancia como modelo rígido; **no se puede inspeccionar** su interior:
  se coloca con el mismo sitio y giro que el último fotograma de `derrota` y se comprueba a ojo en captura.
- Aro naranja y llamas de los braseros: procedurales (sin arte nuevo). Sonido: reutilizar los existentes.

## Plan de implementación

1. **`FasesJefe` y su prueba unitaria** (tipos de golpe, umbrales, daño sobrante, tope 5, ráfaga). Romper a propósito.
2. **`Golpe.tipo` / `id_rafaga` y marcado en `Jugador`.** Batería `cambios` en verde.
3. **`BolaFuego`:** alcance, giro y velocidad por bola; lanzador original; devuelta que persigue y atraviesa. `arena` y
   `bloqueo_fuego` en verde.
4. **Alcance de fijado por enemigo** (`Enemigo.alcance_fijado`, `Fijador`). Guion que fija a 15 m un enemigo con 20 y no a un
   esqueleto.
5. **`BarraJefe`** en `Interfaz` + `t3_jefe`. Prueba de la lógica (`poner`, marcas, rastro).
6. **`MagoNegro` básico en `mago_negro.tscn`:** modelo, cápsula, `volar_a` fluido con clip por dirección y aro; aún sin
   ataques.
7. **Escena de muestra con la sala, los cuatro braseros y el ciclo 2.** Sacar capturas y un **GIF del vuelo** (con ventana,
   `--capturas`) y **enseñárselo a Álvaro; los tiempos de vuelo no se dan por cerrados hasta que él los valide.**
8. **Bolas, ráfaga, aturdimiento y retirada** (ciclos 1, 3 y 4). Guion `mago_negro_devolver`: devolver las tres de una ráfaga
   seguidas (§7) y comprobar que la devuelta le llega aunque ya se mueva. Si no se pueden devolver, subir la separación
   antes de bajar la velocidad.
9. **Cambio de fase (versión mínima), braseros violeta y derrota** con sus efectos y el cambio al sombrero.
10. **Actualizar el conocimiento** y `cobertura.txt`.
11. **Verificación:** `pruebas.bat cambios` en verde; antes de fusionar, `pruebas.bat` completa (`/game-commit`).

## Criterios de aceptación

- [x] **CA1** — `FasesJefe`: 40 de vida, fases en 30/20/10/0 exactas, daño sobrante perdido, tipos 1/2/2/1, tope 5 por
  aturdimiento · *Cómo:* unitaria `prueba_fases_jefe`, rota a propósito.
- [x] **CA2** — El vuelo es suave (sin tirones ni cambios de clip nerviosos) y mira siempre al caballero · *Cómo:* GIF
  y capturas; mide velocidad máxima de giro y comprueba que no hay saltos de posición > un umbral en un guion; lo valida Álvaro.
- [x] **CA3** — El jefe se puede fijar a 15–20 m y no se suelta al volar; un esqueleto sigue a 9 m · *Cómo:* guion.
- [x] **CA4** — La bola devuelta del jefe vuelve siempre al jefe, aunque se esté moviendo, y llega · *Cómo:* guion
  `mago_negro_devolver`.
- [x] **CA5** — Las tres bolas de una ráfaga (0,65 s) se pueden devolver seguidas; la primera devuelta quita 2 y las
  siguientes 1 · *Cómo:* guion.
- [x] **CA6** — La bola devuelta del jefe atraviesa a los esqueletos hiriéndolos (2) y sigue · *Cómo:* guion con dos
  esqueletos delante del jefe.
- [x] **CA7** — Las bolas del bastón y de los magos no cambian · *Cómo:* guiones `arena` y `bloqueo_fuego` sin tocar, en verde.
- [x] **CA8** — La barra se llena en 0,8 s, baja al momento con rastro dorado de 0,4 s, late al cruzar las marcas 25/50/75 %
  y se oculta 1 s tras la muerte · *Cómo:* prueba de componente y captura; lo valida Álvaro jugando.
- [x] **CA9** — Fase 1: aturdido 3 s, tope de 5, el quinto golpe lo despide, retirada de 1,2 s al puesto más lejano ·
  *Cómo:* guion.
- [x] **CA10** — Cambio de fase: invulnerable 2,5 s, `conjuro_grande`, braseros violeta en la 3 · *Cómo:* guion y captura.
- [x] **CA11** — Derrota: efectos en los fotogramas 6, 14, 22, 32, 54 y 66 y cambio por el sombrero en el 84 · *Cómo:*
  guion que lee el fotograma, y GIF.
- [x] **CA12** — La muestra se abre con F6, no salta al menú, sin errores de Godot ni fugas de memoria · *Cómo:* guion.
- [x] **CA13** — La batería `cambios` (y la completa al fusionar) en verde · *Cómo:* `pruebas.bat`.

## Pruebas

- **Unitaria nueva:** `prueba_fases_jefe` (rómpela cambiando un umbral o el tope).
- **Guiones nuevos:** `mago_negro_vuelo` (vuelo, fijado, clips, aro), `mago_negro_devolver` (persecución, tres seguidas,
  atraviesa), `mago_negro_fases` (aturdir, retirada, cambio de fase, derrota). Cada uno se valida rompiendo a propósito
  (p. ej. dejar `_objetivo = null`, subir `alcance`, quitar la invulnerabilidad).
- **Existentes que deben seguir en verde:** `arena`, `bloqueo_fuego`, `memoria`, `combate`, `prueba_devolucion`.
- Añadir los guiones nuevos a `juego/pruebas/cobertura.txt` (los lee `prueba_cobertura`).

## Riesgos

- **Colisión y fijado al subir:** cápsula a 2,2 m y capas de `Capas` pueden hacer que el tajo no le llegue donde sí debe
  (fase 1, a ras de suelo) o sí donde no (a 2,2 m). Se mide con guion, y el ataque en caída a 2,2 m se decide al probarlo.
- **Atravesar a los esqueletos** con un rayo de bola que hoy se detiene en el primer golpeable: hay que repetir el rayo
  sin el collider ya herido y evitar herir a un esqueleto dos veces.
- **Las tres devueltas seguidas:** si 0,65 s no basta, subir la separación (no la velocidad). Es un punto de ajuste.
- **Interpolación al cambiar de clip tras `derrota`:** escala del cuerpo ×0,08 y del sombrero ×12,5 (aviso de la ficha).
- **Tamaño:** `MagoNegro` + muestra puede pasar de ~600 líneas: repartir en componentes (vuelo, ciclos de la muestra).
- **GIF:** requiere ventana (no `--headless`); si no se puede sacar, se avisa y se enseñan capturas encadenadas.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye. Valores por defecto aceptados: ciclo 2 como valor inicial de la variable de
  la muestra; el ciclo 4 se añade como propuesta de Claude y se puede quitar.)

## Historial

- 2026-12-18 — creada. Rama `tarea/mago-negro-jefe`. Decisiones de Álvaro: ciclo fijo con barra real, cambio de fase
  mínimo, cámara «lejos» existente.
- 2026-12-18 — aprobada por Álvaro.
- 2026-12-18 — implementada. Evidencia: CA1 `prueba_fases_jefe`; CA2 y CA3 `muestra_mago_vuelo` (10/10) y `recursos/vuelo_ciclo_2.gif`; CA4–CA6 `muestra_mago_devolver` (7/7); CA7 `arena` y `bloqueo_fuego`; CA8 `prueba_barra_jefe`; CA9 `muestra_mago_aturdir` (11/11); CA10–CA12 `muestra_mago_fases` (18/18) y `recursos/derrota.gif`; CA13 `pruebas.bat cambios` (cayó a la completa): 0 fallos, 676 s. Álvaro aprobó los tiempos de vuelo y el encuadre tal cual. Añadido a petición suya: opción «Avanzar» del menú (`tutorial_avance`). Pendiente: el sombrero caído no se ha inspeccionado a mano.
