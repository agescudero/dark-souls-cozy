# Devolver bolas de fuego con un bloqueo perfecto

- **Tarea:** `bloqueo-fuego`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> Mecánica de bloquear bola de fuego del personaje (aplicable a proyectil mágico rebotable), se redirige al enemigo más
> cercano frente al personaje si se realiza un bloqueo "perfecto" similar al aturdir de parry que ya tenemos, mismos
> tiempos. Si no hubiese ningun enemigo enfrente (ángulo abierto, no necesariamente línea recta), rebota en un ángulo
> de 45 grados (tipo arkanoid) y donde caiga.

(El nombre llegó como `BLOQUEO_FUEGO`; normalizado a `bloqueo-fuego`.)

## Resumen

Hoy, la bola de fuego del esqueleto mago (bola **hostil**, `BolaFuego.lanzar_hostil`) estalla contra el escudo alzado
sin hacer daño. Con esta tarea, si el escudo la para **con tiempo perfecto** (ventana de parry o de defensa perfecta,
los mismos tiempos que contra una espada), la bola no estalla: **sale devuelta**. Va recta hacia el enemigo fijado, si
está delante, o si no hacia el enemigo más cercano dentro de un cono amplio delante del caballero. Si no hay nadie
delante, rebota a **45° en horizontal, como en Arkanoid**, y estalla donde choque. La bola devuelta pasa a ser del
caballero: se comporta como la del bastón y cambia de aspecto. Solo rebotan los proyectiles marcados como
**rebotables** (hoy, las bolas hostiles). Las flechas no.

## Experiencia de juego buscada

- **Recompensa por precisión, sin castigo nuevo.** Bloquear tarde o con la guardia alzada desde antes sigue siendo
  un bloqueo normal: la bola estalla en el escudo sin daño, como hoy. Acertar el tiempo convierte el ataque del mago en
  un arma tuya. Devolvérsela a su mago lo mata de un golpe (tiene 2 de vida y la bola quita 2): es el «¡toma!» de la
  arena.
- **Se lee al instante.** En el impacto, el caballero ni se mueve. Se ve la reacción de la defensa perfecta (clip
  `bloquear`, destello azulado en el modelo, chispas), la acción se para un instante y suena un golpe de escudo con un
  rugido de fuego. La bola sale **blanco dorada y más rápida** (9 m/s en vez de 6): ya es tuya.
- **Control para el experto, ayuda para el novato.** Quien tenga un enemigo fijado delante decide a quién va. Quien no
  fije nada solo tiene que mirar más o menos hacia los enemigos: el cono es amplio.
- Teclado y mando: los mismos botones de siempre (*defender*, y *atacar* con la guardia alzada para el parry).

## Alcance

- **Incluye:**
  - propiedad `rebotable` en los proyectiles mágicos (`BolaFuego`), puesta a `true` en las bolas hostiles;
  - devolución con parry o defensa perfecta en `Jugador.recibir_golpe`;
  - elección del destino: fijado si está en el cono, si no el más cercano en el cono, si no un rebote a 45°;
  - conversión de la bola en bola del caballero (máscara, daño, velocidad y aspecto);
  - reacción del caballero, efectos y un sonido nuevo `fuego_devuelto`;
  - clase pura `Devolucion` con pruebas unitarias y un guion nuevo del piloto;
  - documentación (`juego/README.md`, `docs/esqueleto.md`, `CLAUDE.md`).
- **No incluye** (que nadie lo añada por su cuenta):
  - devolver **flechas** (no son mágicas: siguen solo bloqueándose);
  - que la bola devuelta **persiga** al objetivo (Álvaro no lo eligió: va recta al punto donde estaba al devolverla);
  - el contraataque con la espada del parry (el enemigo está lejos: no hay tajo);
  - un rebote vertical o en parábola (descartado: el rebote es horizontal);
  - cambios en la bola del bastón, en el mago o en las ventanas de parry y de defensa perfecta;
  - que las bolas devueltas vuelvan a rebotar (una bola del caballero nunca choca con él).

## Diseño

### Cuándo se devuelve

En `Jugador.recibir_golpe`, con `cubierto` (guardia alzada, golpe de frente dentro de `angulo_bloqueo` = 80° y no
imbloqueable) y `golpe.rebotable`:

1. Si la **ventana de parry** está abierta (`_t_parry > 0`, se pulsó *atacar* con la guardia alzada hace ≤ 0,3 s), o
2. si es **defensa perfecta** (`_t_desde_guardia <= ventana_perfecta`, escudo alzado hace ≤ 0,2 s),

el resultado es `Golpe.PARRY` y se llama a `_devolver_proyectil(hacia)`. Con el parry, la ventana se cierra
(`_t_parry = 0`): es un éxito, así que **no** hay `parry_fallido` ni enfriamiento. En cualquier otro caso cubierto,
`BLOQUEADO` como hoy (sonido `bloqueo_flecha`, animación de bloqueo, sin daño).

El requisito actual «parry solo contra golpes cuerpo a cuerpo **con atacante** `Enemigo`» no cambia para lo demás.
La devolución es una rama aparte, que va **antes** y no necesita `atacante` (el mago puede haber muerto con la bola en
el aire).

`_devolver_proyectil(hacia)` hace lo mismo que la defensa perfecta, pero sin aturdir a nadie:
- `_cambiar(Estado.BLOQUEO)`, `guardia_alta = true`, `_empuje = Vector3.ZERO` (no retrocede);
- `anim.poner(&"bloquear", 0.0, 0.04)`;
- sonidos `bloqueo_espada` (+2 dB) y `fuego_devuelto`;
- `Efectos.chispas` en el escudo, `Efectos.destello(modelo, Color(0.7, 0.9, 1.0, 0.5))`, `Efectos.parada(0.12)` y
  `Efectos.sacudir(0.08)`;
- emite la señal nueva `proyectil_devuelto`, para las pruebas y por si la interfaz la quiere algún día.

### Adónde va (clase pura `Devolucion`, `juego/scripts/combate/devolucion.gd`)

Datos de entrada: posición y frente horizontal del caballero, dirección de llegada de la bola, candidatos (posición
del punto de fijado de cada enemigo vivo y si se le ve) y cuál es el fijado.

1. **Candidatos válidos:** enemigos vivos (`esta_vivo()`, grupo `enemigos`) a ≤ `ALCANCE_BUSQUEDA` en horizontal,
   dentro del cono de ±`ANGULO_CONO` respecto al frente del caballero (en horizontal) y **a la vista**: un rayo contra
   `Capas.ESCENARIO` desde la bola hasta su `punto_fijado()` no choca. El rayo lo lanza `Jugador` (necesita el motor) y
   le pasa a la clase pura solo el resultado.
2. Si el **enemigo fijado** es válido, va a por él (propuesta aceptada por Álvaro).
3. Si no, va a por el **más cercano** de los válidos (distancia horizontal).
4. Dirección: de la bola al `punto_fijado()` del elegido, **en 3D** (así alcanza a un mago subido a un pilar). La bola
   va recta, sin perseguir (`_objetivo = null`) y sin altura de crucero.
5. **Sin candidatos: rebote a 45° tipo Arkanoid**, en horizontal:
   - `f` = frente horizontal del caballero; `d` = dirección horizontal de llegada de la bola (hacia el caballero);
     `der` = derecha del caballero.
   - El reflejo especular de `d` sobre el escudo (normal `f`) sale hacia el lado `signo(d · der)`: sale por el lado
     contrario al que entró, como una pelota contra una pala.
   - Si `|d · der| < UMBRAL_FRONTAL` (llega casi de frente), el lado es al azar. El azar se inyecta: `randf()` en el
     juego y un valor fijo en las pruebas.
   - Salida: `(f + lado · der).normalized()`, es decir, 45° exactos del frente, a la altura de crucero `pies + 0,35 m`
     (la de la bola del bastón sin fijado, para que rompa vasijas y cajas).
   - Sigue recta hasta chocar con algo (escenario, enemigo, objeto o aldeano) o hasta agotar `BolaFuego.ALCANCE`
     (14 m), y entonces estalla.

### La bola devuelta (`BolaFuego.devolver(dir, altura)`)

- `_hostil = false`: vuela con la máscara de la bola del bastón (`ESCENARIO | GOLPEABLES`) y estalla con sus reglas:
  2 de daño (1 si la para el escudo de un esqueleto en guardia), radio 2,5 (1,5 m), rompe vasijas y cajas, **también
  hiere a aldeanos** y nunca al caballero (respuesta de Álvaro: «como la bola del bastón»).
- `rebotable = false`, `_objetivo = null`, `_recorrido = 0`, `_desde_rayo` = posición actual (la bola se recoloca a
  0,05 m fuera de la cápsula del caballero, hacia la nueva dirección).
- Velocidad `VEL` (9 m/s): `_velocidad()` ya la da al poner `_hostil = false`.
- Aspecto «devuelta»: núcleo, halo, luz y estela **blanco dorados**, con sus propias claves en `Recursos`
  (`bola_devuelta_nucleo`, `bola_devuelta_halo`…). La explosión puede quedarse igual (naranja).
- Sonido `fuego_devuelto` (lo reproduce el caballero; no repetir `fuego_lanzar`).
- Anota en `BolaFuego.registro` como la del bastón (`"MagoIzq:herido"`…), para el piloto.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ventanas de tiempo | parry 0,3 s · defensa perfecta 0,2 s | no (son las de siempre) | `Jugador.ventana_parry`, `Jugador.ventana_perfecta` |
| Medio ángulo del cono de búsqueda | 60° | sí | `Devolucion.ANGULO_CONO` |
| Alcance de la búsqueda | 12 m (horizontal) | sí | `Devolucion.ALCANCE_BUSQUEDA` |
| Ángulo del rebote | 45° del frente | no (lo pide el diseño) | `Devolucion.ANGULO_REBOTE` |
| Umbral «llega de frente» (lado al azar) | `|d·der|` < 0,1 (≈ 6°) | sí | `Devolucion.UMBRAL_FRONTAL` |
| Velocidad de la bola devuelta | 9 m/s | sí | `BolaFuego.VEL` (la del bastón) |
| Daño y radio de la devuelta | 2 (1 bloqueada), radio 2,5 | no (los del bastón) | `BolaFuego.DANO`, `DANO_BLOQUEADA`, `RADIO` |
| Volumen de `fuego_devuelto` | 0 dB | sí | `Sonidos.EVENTOS` |

### Casos límite

- **La bola llega por la espalda o por un flanco fuera de los 80°:** no está cubierta → hiere como hoy.
- **Rodando:** la esquiva, como hoy (`ESQUIVADO`); la bola sigue y estalla más allá (comportamiento actual).
- **Sin escudo (túnica con bastón, o sin defensa):** no hay guardia, así que no hay devolución.
- **Con escudo y bastón:** la devolución funciona igual: no depende del arma, porque no hay contraataque.
- **Durante el enfriamiento del parry fallido** (`_t_sin_parry > 0`): la ventana de parry no está abierta, pero la
  defensa perfecta sí puede valer (como contra una espada).
- **El mago muere con la bola en el aire:** no importa, la devolución no necesita `atacante`.
- **El objetivo muere o se mueve con la bola devuelta en el aire:** la bola sigue recta hacia el punto apuntado y estalla
  donde choque.
- **Dos bolas casi a la vez:** cada una se resuelve con su `recibir_golpe`. La primera con tiempo perfecto la devuelve
  y pone al caballero en `BLOQUEO`. La segunda solo es perfecta si sigue dentro de alguna ventana.
- **Rebote contra una pared pegada:** estalla en la pared a centímetros. La bola ya es del caballero, así que no le hace
  daño.
- **Enemigos fuera de la zona del caballero:** pueden ser blanco si están en el cono, a ≤ 12 m y a la vista (no hay
  filtro por zona). Ojo: los enemigos solo actúan en su zona, pero se les puede herir desde fuera (como con el bastón).
- **Aldeanos:** no son candidatos a blanco (no están en el grupo `enemigos`), pero una bola devuelta o rebotada que
  los alcance les hiere (decisión de Álvaro).
- **Pausa, menús, reinicio y muerte:** sin casos nuevos. El tiempo de física se para y la bola es un nodo del nivel
  que se libera con él.
- **Tutorial:** no hay magos. Sin efecto.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Qué tiempo es «perfecto» | Los dos: ventana de parry (0,3 s) y defensa perfecta (0,2 s) | Solo uno de ellos: rompe la coherencia con el parry contra espadas | Álvaro |
| Plano del rebote sin blanco | Horizontal, 45° del frente, hacia el lado del reflejo (al azar si llega de frente) | Parábola hacia arriba: peor lectura con la cámara isométrica | Álvaro |
| Bando de la bola devuelta | Como la del bastón: enemigos, objetos y aldeanos; nunca el caballero | Solo enemigos: menos coherente con el resto del fuego | Álvaro |
| Prioridad del fijado | Sí, si está en el cono | Siempre el más cercano: quita control al experto | Álvaro (propuesta de Claude) |
| Aspecto de la devuelta | Blanco dorada y a 9 m/s | Igual que la hostil: no se lee el cambio de bando | Álvaro (propuesta de Claude) |
| Persecución del objetivo | No: recta al punto | Persecución suave: Álvaro no la eligió | Álvaro |
| Cono y alcance | ±60°, 12 m, con visibilidad | Sin rayo de visibilidad: la bola iría contra una pared intermedia | Claude |
| Dónde se decide el destino | Clase pura `Devolucion` (con pruebas), alimentada por `Jugador` | Dentro de `BolaFuego`: mezclaría geometría pura con motor | Claude |
| Resultado de la devolución | `Golpe.PARRY` (ya significa «devuelto») + señal `proyectil_devuelto` | Una constante nueva `DEVUELTO`: tocaría a todos los que leen resultados | Claude |
| Marcar proyectiles | `Golpe.rebotable` (dato del golpe) y `BolaFuego.rebotable` | Comprobar `is BolaFuego` en `Jugador`: acopla al tipo concreto | Claude |

## Impacto en lo existente

- `juego/scripts/combate/golpe.gd`: campo nuevo `var rebotable := false` (proyectil mágico que el caballero puede
  devolver con parry o defensa perfecta). Actualiza el comentario de `cuerpo_a_cuerpo` («solo estos **y los
  rebotables**…») y el de `PARRY`.
- `juego/scripts/combate/bola_fuego.gd`:
  - `var rebotable := false`, puesto a `true` en `lanzar_hostil`;
  - hoy la bola hostil, al chocar su rayo con el caballero, estalla (`_explotar_hostil`) y le entrega el golpe desde
    la explosión. Cambio: cuando el rayo choca con un `Jugador` y la bola es rebotable, **antes de estallar** le
    entrega el golpe (`rebotable = true`) con `recibir_golpe`. Si devuelve `PARRY`, pide la dirección al caballero
    (`jugador.direccion_devolucion(self)` → `Dictionary {dir, altura}`, o un método equivalente) y llama a
    `devolver()`; no estalla. Con cualquier otro resultado, estalla como hoy. **Ojo con no golpear dos veces:** en la
    explosión hostil, excluye al caballero que ya recibió el golpe por contacto (si no, cobraría el daño o el bloqueo
    dos veces);
  - `devolver(dir, altura)` y el aspecto «devuelta» (`_ready` construye el material según el estado, o `devolver`
    cambia los `material_override` y el color de la luz y la estela);
  - comentario de cabecera al día.
- `juego/scripts/combate/devolucion.gd` (nueva, pura, `class_name Devolucion`, `extends RefCounted`): constantes de la
  tabla y funciones estáticas, por ejemplo `elegir(origen, frente, candidatos, indice_fijado) -> int` (−1 = ninguno) y
  `rebote(frente, llegada, azar) -> Vector3`. La forma exacta la decide quien implemente.
- `juego/scripts/personajes/jugador.gd`:
  - en `recibir_golpe`, rama nueva para `cubierto and golpe.rebotable` con parry o defensa perfecta (ver «Diseño»),
    antes de la rama de cuerpo a cuerpo;
  - `_devolver_proyectil(hacia)`, `signal proyectil_devuelto` y `direccion_devolucion(bola)`, que reúne candidatos
    (grupo `enemigos`, `esta_vivo()`, rayo de visibilidad), usa `fijador.objetivo` y llama a `Devolucion`;
  - comentario de `recibir_golpe` al día. Si el archivo pasa de ~1.000 líneas con holgura, valora sacar la parte de
    devolución a un componente (`Fijador` y `Carrera` son el patrón), pero no es obligatorio.
- `juego/scripts/nucleo/sonidos.gd`: evento `&"fuego_devuelto": ["Bola de fuego devuelta: golpe de escudo y rugido de
  fuego que se aleja (fire whoosh, shield deflect)", 0.0]` y su provisional en `_provisional`: por ejemplo la mezcla
  de un golpe metálico corto y el soplo de `fuego_lanzar`. El timbre lo decide quien implemente.
- `juego/audio/LEEME.md` (y la carpeta `juego/audio/fuego_devuelto/` si `prueba_proyecto` o el guion `equipo` lo
  exigen; mira cómo se hizo `parry_fallido`): el evento nuevo.
- `juego/pruebas/unitarias/prueba_proyecto.gd`: si cuenta los eventos de `Sonidos` (hoy 23), pasa a 24.
- Guion `arena` (`juego/pruebas/guiones/arena.gd`, paso 3): comprueba la bola bloqueada sin daño. **Tiene que seguir
  pasando**: la guardia se alza bastante antes que la bola (> 0,2 s) y no se pulsa atacar, así que es un bloqueo normal.
  Si no lo es, ajusta el guion para alzar antes la guardia (y anótalo). Debe seguir viendo la bola **estallar**.
- `juego/README.md`, apartado «Parry y defensa perfecta»: añadir que las bolas de fuego de los magos se devuelven con
  cualquiera de los dos tiempos (fijado → más cercano en ±60° → rebote a 45°). Corregir «solo contra espadas» y
  añadir el guion nuevo a la lista de guiones.
- `docs/esqueleto.md` (esqueleto mago): su bola se puede devolver.
- `CLAUDE.md`, «Estado actual»: una línea con la mecánica.
- **Otras specs:** `tutorial-v1` (sin magos) y `guardar-armas` (otra rama: el bastón no lanza mientras se saca el
  arma) no chocan. `guardar-armas` toca `jugador.gd`: el choque en la fusión debería ser de líneas distintas.

## Arte y sonido

- Sin modelos ni animaciones nuevos: se reutiliza el clip `bloquear` del caballero (el de la defensa perfecta).
- Aspecto de la bola devuelta, por código en `BolaFuego` (valores orientativos, ajustables a ojo):
  - núcleo `Color(1.0, 0.97, 0.85)`;
  - halo `Color(1.0, 0.85, 0.5, 0.6)`;
  - luz `Color(1.0, 0.9, 0.65)`, energía 2,0;
  - estela `Color(1.0, 0.9, 0.6, 0.8)`.
- Sonido nuevo `fuego_devuelto` (provisional sintetizado). Para el paquete Sonniss: «fire whoosh + shield deflect».
- Captura del guion en el instante de la devolución y con la bola devuelta en vuelo, para enseñársela a Álvaro.

## Plan de implementación

1. **`Devolucion` y sus pruebas unitarias** (`prueba_devolucion.gd`, ver «Pruebas»). No toca el juego.
2. **`Golpe.rebotable` y `BolaFuego.rebotable`**, sin comportamiento todavía. El juego sigue igual y la batería sigue
   en verde.
3. **El guion nuevo `bloqueo_fuego`** con sus comprobaciones: deben fallar con el código de hoy.
4. **`Jugador`**: rama de devolución en `recibir_golpe`, `_devolver_proyectil`, señal y `direccion_devolucion`.
5. **`BolaFuego`**: golpe por contacto antes de estallar en las rebotables, `devolver()`, sin doble golpe y con el
   aspecto «devuelta».
6. **Sonido** `fuego_devuelto` (evento, provisional, LEEME y carpeta si hace falta).
7. Romper a propósito cada comprobación (ver «Pruebas») y deshacer.
8. Documentación: `README`, `docs/esqueleto.md`, `CLAUDE.md`.
9. `pruebas.bat` en verde. Capturas a Álvaro y CA10 jugando.

## Criterios de aceptación

- [x] **CA1** — Con un mago delante y la guardia alzada **≤ 0,2 s** antes del impacto (defensa perfecta), la bola no
  estalla en el escudo: sale hacia el mago, le alcanza y lo mata (2 de vida). El caballero no pierde vida ni retrocede ·
  *Cómo se comprueba:* guion `bloqueo_fuego` (señal `proyectil_devuelto`, `BolaFuego.registro` con
  `"<mago>:herido"`, vida del mago 0 y del caballero igual).
- [x] **CA2** — Con la guardia alzada desde hace mucho y *atacar* pulsado ≤ 0,3 s antes del impacto (ventana de
  parry), la bola también se devuelve; no hay contraataque con la espada ni `parry_fallido` · *Cómo se comprueba:* guion
  `bloqueo_fuego` (señal emitida, estado del caballero ≠ `ATAQUE`, contador de `parry_fallido` a 0).
- [x] **CA3** — Con la guardia alzada desde hace > 0,2 s y sin pulsar *atacar*, la bola se bloquea como hoy: estalla en
  el escudo, sin daño y sin devolución · *Cómo se comprueba:* guion `arena` (sin cambios de intención) y
  `bloqueo_fuego` (señal no emitida, bola estallada cerca del caballero).
- [x] **CA4** — Sin ningún enemigo en ±60° y a ≤ 12 m, la bola devuelta sale a 45° ± 2° del frente del caballero, en
  horizontal, hacia el lado del reflejo, y estalla al chocar · *Cómo se comprueba:* `prueba_devolucion` (lados, frontal
  al azar inyectado) y guion `bloqueo_fuego` (ángulo medido de la bola en vuelo).
- [x] **CA5** — Con dos enemigos en el cono, va al más cercano; si el más lejano está fijado, va al fijado; uno fuera del
  cono, más allá de 12 m o tapado por un muro no cuenta · *Cómo se comprueba:* `prueba_devolucion` (cono, alcance, fijado,
  visibilidad pasada como dato) y, para el fijado, guion `bloqueo_fuego`.
- [x] **CA6** — La bola devuelta va a 9 m/s, es blanco dorada, no hiere nunca al caballero, rompe vasijas y hiere a
  aldeanos y enemigos con las reglas de la bola del bastón · *Cómo se comprueba:* guion `bloqueo_fuego` (velocidad
  medida, rebote que rompe una vasija colocada a 45°, vida del caballero intacta) y captura para Álvaro.
- [x] **CA7** — Una bola por la espalda o rodando no se devuelve (hiere o se esquiva como hoy); con la túnica (sin
  escudo) no hay devolución · *Cómo se comprueba:* guion `bloqueo_fuego` (por la espalda: `HERIDO`; sin escudo: daño).
- [x] **CA8** — Una bola devuelta cobra **un solo** golpe al caballero: nada de bloqueo + explosión, ni dos «tacs» ni
  doble daño en una bola no perfecta · *Cómo se comprueba:* guion `bloqueo_fuego`, con un contador de llamadas a
  `recibir_golpe` del caballero por bola (o la vida y los resultados de cada caso).
- [x] **CA9** — El evento `fuego_devuelto` existe con su provisional; la batería no da `ERROR` ni fugas ·
  *Cómo se comprueba:* `prueba_proyecto` y `pruebas.bat` en verde.
- [x] **CA10** — Jugando en la arena, devolver bolas se siente justo y legible: se entiende cuándo se ha hecho bien y
  adónde va la bola · *Cómo se comprueba:* Álvaro jugando.

## Pruebas

**Unitarias, `juego/pruebas/unitarias/prueba_devolucion.gd`** (pura, sin escena):
- cono: candidato a 59° vale, a 61° no; a 11,9 m vale, a 12,1 m no; uno marcado como no visible no vale;
- prioridad: dos válidos → el más cercano; el lejano fijado → el fijado; fijado fuera del cono → el más cercano;
- rebote: llegada desde la izquierda del caballero → sale a la derecha a 45° (y al revés); de frente exacto → lado
  según el azar inyectado (0,2 → un lado, 0,8 → el otro); el resultado es horizontal y forma 45° con el frente.

**Guion nuevo `juego/pruebas/guiones/bloqueo_fuego.gd`** (demo, en la arena; regístralo como los demás según
`juego/pruebas/LEEME.md`). Para controlar los tiempos, en vez de esperar a la IA del mago, se pueden crear bolas
hostiles por código con `lanzar_hostil` desde el mago (con el mago quieto, `PROCESS_MODE_DISABLED`, como hace
`arena`) o desde un punto sin enemigos, calculando cuándo llegará cada una. Casos: CA1, CA2, CA3, CA4 (con una vasija
en la línea de 45° para CA6), CA5 (fijado), CA7 y CA8.

**Romper a propósito** (cada cosa por separado, y ver fallar su comprobación):
- quitar la rama de devolución en `recibir_golpe` → fallan CA1 y CA2;
- aceptar solo la defensa perfecta (sin la ventana de parry) → falla CA2;
- devolver siempre que esté cubierto → falla CA3;
- invertir el lado del rebote, o usar 30° → falla CA4 (unitaria);
- ignorar el fijado → falla CA5;
- no excluir al caballero en la explosión hostil tras el golpe por contacto → falla CA8;
- dejar `_hostil = true` en la devuelta → falla CA6 (no rompe la vasija, va a 6 m/s);
- no poner `rebotable` en `lanzar_hostil` → fallan CA1 y CA2.

## Riesgos

- **Doble golpe al caballero** al pasar de «golpe por la explosión» a «golpe por contacto»: CA8 lo vigila. Además,
  hoy la explosión hostil (0,75 m) hiere aunque la bola estalle a los pies sin tocar la cápsula. Ese caso se mantiene:
  si la bola estalla contra el escenario cerca del caballero, golpea por la explosión como siempre (y no es rebotable,
  porque no llegó al escudo).
- **Tiempos del guion:** la bola hostil va a 6 m/s y un fotograma de física son 0,1 m. Deja márgenes de 1 a 2
  fotogramas en las ventanas, como en `ajustes`.
- **Mago en pilar:** la devolución apunta en 3D al `punto_fijado()`. Si el borde del pilar tapa el rayo de
  visibilidad, el mago no será candidato y la bola rebotará. Si eso pasa mucho en la arena, sube el punto de mira o el
  origen del rayo (ajuste fino al implementar, anotándolo en PROGRESO).
- **Equilibrio:** devolver mata al mago de un golpe. Es intencionado (ver «Experiencia»). Si resulta demasiado fácil,
  se ajusta la ventana más adelante, no en esta tarea.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-10 — Creada. Álvaro decide: valen los dos tiempos (parry y defensa perfecta), rebote horizontal a 45°, la
  bola devuelta es como la del bastón, prioridad al fijado y aspecto blanco dorado. Sin persecución.
- 2026-12-10 — Aprobada por Álvaro.
- 2026-12-10 — Implementada. CA1–CA9 en verde: guion `bloqueo_fuego` (16 comprobaciones), `prueba_devolucion`
  (24), `arena` sin cambios y la batería completa (0 fallos). Falta CA10 (Álvaro jugando). El diseño no cambia;
  desviaciones técnicas:
  - la elección del destino vive en un componente nuevo `DevolverProyectil` (`jugador.gd` ya pasaba de 1.000 líneas);
    `Jugador.devolver_proyectil(desde, llegada)` lo delega;
  - señal nueva `Jugador.golpe_recibido(resultado)`: `recibir_golpe` envuelve a `_resolver_golpe` y la emite, para
    contar los golpes por bola (CA8) sin trucos en la prueba;
  - rodando, la bola hostil estalla en el caballero sin daño (`ESQUIVADO`), como ya pasaba. El caso límite de este
    SPEC decía «sigue y estalla más allá», pero eso no era así ni antes. La rama de devolución va después de la
    comprobación de rodar e invulnerable, así que rodando no se devuelve. El guion no lo prueba aparte.
  - en el guion, los enemigos quietos llevan `disable_mode = KEEP_ACTIVE`: desactivados, Godot les quita la colisión
    y la bola los atravesaba.
- 2026-12-10 — CA10 validado: Álvaro lo ha probado jugando y funciona. Todos los criterios cumplidos.
