# Más mejoras del tutorial: caballeros sentados, carro a la vista, cajas con oro y muerte de A

- **Tarea:** `mas-mejoras-tutorial`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

(El nombre llegó como `MAS_MEJORAS_TUTORIAL`; normalizado a `mas-mejoras-tutorial`.)

## Petición original

> - Más cuerpos de caballeros caídos sentados, apoyados junto a los árboles, durante el camino, a la salida del
>   campamento, como el que ya hay.
> - Justo frente al carro hay un árbol frondoso. El carro solo se ve al volverlo transparente. Funcionaría mejor
>   despejando esa zona y que se vea desde el camino al acercarnos.
> - Algunos elementos destruibles, como cajas, en la zona del campamento. Darán un par de monedas de oro. El oro será un
>   indicador abajo a la derecha, similar a los de vida o esperanza.
> - En el tutorial de parry, el esqueleto tiene un retardo al morir. Debería morir tras recibir la estocada del
>   caballero, sin embargo, parece que se queda esperando a que muera el caballero para morir los dos al mismo tiempo.

## Resumen

Cuatro retoques del nivel tutorial «El campamento caído» (`escenas/tutorial.tscn`; ver `docs/niveles/tutorial_01.md`):
1. **Tres caballeros muertos más, sentados contra un árbol** a lo largo del sendero, como el de ④.
2. **El carro volcado (⑤) se ve desde el camino:** ninguna copa lo tapa.
3. **Oro:** cuatro cajas rompibles en el campamento sueltan 2 monedas cada una; se recogen pisándolas; el total va en
   `EstadoJuego` y lo enseña un **contador de oro abajo a la derecha** que aparece al cambiar y luego se esconde.
4. **La muerte de A en la cinemática de las ruinas:** después del parry del aliado, A hace un traspié corto y cae
   **antes** de que B mate al aliado (hoy cae 0,35 s después y parece que mueren a la vez).

## Experiencia de juego buscada

- **Sendero:** el camino está sembrado de los que no llegaron. Cada pocos pasos, otro caballero sentado al pie de un
  árbol, la cabeza gacha. Ninguno es igual a otro. Es luto, no gore: nada de sangre.
- **Carro:** al subir por el sendero hacia el norte se ve venir el carro volcado y sus surcos de derrape desde lejos.
  No aparece de golpe al pasar por debajo de una copa tramada.
- **Oro:** recién recogidas la espada y el escudo (②), el caballero puede probar la espada contra unas cajas del
  campamento sin ningún riesgo, antes de su primer combate. Al romperse, dos monedas saltan y quedan brillando en el
  suelo; al pisarlas, un tintineo y el contador sube desde el borde inferior. Es una recompensa pequeña por curiosear;
  el oro aún no sirve para nada (lo hará con los comerciantes).
- **Ruinas:** causa y efecto. El aliado desvía y hiere a A, A recula y se desmorona, y en ese instante de victoria B
  le mata por la espalda. La lección «después de atacar quedas vendido» se lee mejor si el aliado ha ganado de verdad
  su duelo antes de caer.

## Alcance

- **Incluye:**
  - 3 caballeros sentados nuevos con su árbol sin copa, en `MapaTutorial`, con variaciones de pose en `CuerpoCaido`;
  - despejar de copas los alrededores del carro, del lado de la cámara (y un poco por los demás lados);
  - campo `oro` en `Destructible` (monedas que suelta al romperse) y 4 cajas en el campamento del tutorial con 2 cada una;
  - moneda recogible (`MonedaOro`) y oro en `EstadoJuego`;
  - contador de oro (`ContadorOro`) con sus reglas de visibilidad, también en la demo;
  - el nuevo ritmo de la muerte de A en `SecuenciaRuinas`;
  - documentación (`docs/niveles/tutorial_01.md`, `CLAUDE.md`, `juego/README.md` si lista componentes de interfaz).
- **No incluye** (que nadie lo añada por su cuenta):
  - gastar oro (comerciantes, tiendas) ni perder oro al morir;
  - cajas con oro en la demo: sus vasijas y cajas siguen con `oro = 0`;
  - monedas que vuelen solas hacia el caballero (imán): Álvaro quiere que se pisen;
  - personajes nuevos, animaciones nuevas o cambios en Blender. Las poses de los sentados salen de girar los pivotes
    del muñeco en Godot, como ya hace `CuerpoCaido._sentar()`.

## Diseño

### 1. Caballeros sentados

Hoy hay uno (④): objeto `CaballeroSentado` de `MapaTutorial.OBJETOS`, en (24,3, 20,6), contra el árbol
`ARBOL_SENTADO` (24,95, 20,5), que se planta siempre, sin copa (variante 3), y con su `Farol1`. `CuerpoCaido` con
`sentado = true` y sin armas rotas.

Se añaden **tres más**, en el borde **norte u oeste** del camino. La cámara mira desde el sureste: un cuerpo en el
borde noroeste queda delante de los árboles y no detrás de ellos.

| Nombre | Dónde | Cuerpo ≈ | Árbol ≈ | Pose |
|---|---|---|---|---|
| `SentadoSalida` | salida del campamento, junto al rastro de luciérnagas (③) | (16,8, 29,2) | (15,9, 28,7) | cabeza ladeada a su derecha; armas rotas a su lado |
| `SentadoCurva` | tramo entre ④ y el carro, en el borde oeste | (18,3, 19,35) | (17,25, 19,65) | cabeza muy gacha; un brazo caído al suelo |
| `SentadoArboleda` | tras el carro, en el borde norte, al pie de la arboleda muerta (⑥) | (25,3, 7,6) | (24,9, 6,6) | cabeza ladeada a su izquierda y algo atrás, contra el tronco; armas rotas sobre las piernas |

- **Las coordenadas son orientativas.** Reglas que mandan sobre ellas, y que comprueba la prueba unitaria:
  - el cuerpo queda dentro de lo transitable, cerca del borde: `0,3 ≤ MapaTutorial.transitable(cuerpo) ≤ 1,0`;
  - el árbol queda fuera: `transitable(árbol) ≤ −0,4`;
  - el cuerpo mira hacia el camino, de espaldas al árbol: su giro sale de la dirección árbol → cuerpo;
  - cada cuerpo está a ≥ 4 m de los demás sentados, del carro y de `PosteSendero`, y a ≥ 2 m de la
    `RUTA_PRESAGIO` del esqueleto del presagio;
  - nada de lo anterior estrecha el paso: el sendero conserva ≥ 3 m libres al lado de cada cuerpo (su caja de
    colisión es de 0,5 × 0,5 m, como la de ④).
- **Datos:** generalizar `ARBOL_SENTADO` a una lista `SENTADOS` de entradas `[nombre, cuerpo, árbol, pose]`. ④ es la
  primera entrada, con sus valores actuales (su posición y su giro de −80° no cambian). `NivelTutorial._bosque()`
  planta siempre todos los árboles de la lista, todos sin copa (variante 3), y los deja fuera de la regla de
  separación. Los objetos `Sentado*` entran en `OBJETOS` (o se construyen desde `SENTADOS`; lo decide quien
  implemente, pero sin duplicar posiciones).
- **Poses:** `CuerpoCaido` gana `@export var pose: StringName` (`&""` = la de ④, `&"ladeado_der"`, `&"ladeado_izq"`,
  `&"gacho"`), que retoca los ángulos de la cabeza y de un hombro sobre `_sentar()`. Valores iniciales, ajustables
  y a juzgar en la foto:
  - ladeado: cabeza ±0,35 rad en Z más la inclinación de ④;
  - gacho: cabeza +0,7 rad en X en vez de 0,45;
  - brazo caído: el hombro de ese lado −0,1 rad en X (cuelga) y 0,25 hacia fuera.

  Las armas rotas de los sentados (`armas_rotas = true` en `SentadoSalida` y `SentadoArboleda`) van al lado o
  sobre las piernas: posición por pose, sin que atraviesen el cuerpo a ojo en la foto.
- **Que se vean:** los tres entran en `VISTAS` (ver la sección 2), igual que ④.
- **Luz:** no se añaden faroles; ④ conserva el suyo. Si alguno se pierde en la oscuridad, se acepta un haz de luna
  pequeño (`HACES`, radio 1,5 m) sobre él. Lo decide la foto.

### 2. El carro, a la vista

En la foto `arte/previews/tutorial/mejora/05_carro_surcos.png` (carpeta principal del repo) dos copas tramadas
tapan el carro y una caja: la del borde derecho de la imagen y la de arriba a la derecha. La regla «vista libre» de
`NivelTutorial._libre_para_arbol()` ya existe para ④ y el estandarte: no planta árboles a < 2 m del punto, ni a
< `RADIO_VISTA` (6 m) en el lado de la cámara (`dot > 0,35` con (1, 1)).

- `VISTAS` pasa a ser una lista de `[punto, radio_cerca, radio_camara]`:
  - ④, el estandarte y los sentados nuevos: `[p, 2,0, 6,0]` (lo de hoy);
  - **el carro**: `[(19,4, 13,8), 4,0, 9,0]` y la regla del lado de la cámara con `dot > 0,2` (más abierta). El
    carro mide 3 × 1,6 m y su copa vecina es ancha.
- Valores ajustables. Mandan las dos fotos de CA4: desde el sendero, al acercarse por el sur (de B04 hacia B05), el
  carro y los surcos se ven enteros, sin tramado de oclusión, con zoom normal y lejano.
- El borde del bosque junto al carro no debe quedar calvo: los árboles que la regla quita se reponen solos con el
  relleno de los alrededores. Si queda un hueco feo, se aceptan troncos sin copa (variante 3) en la zona despejada.

### 3. Cajas con oro y monedas

**Cajas.** `Destructible` gana `@export var oro := 0`: al romperse (`_romper`) suelta `oro` monedas. En el
campamento, 4 cajas (`Tipo.CAJA`, 2 golpes, como las de la demo) con `oro = 2`, en `MapaTutorial.CAJAS_ORO`:

| Caja | ≈ Posición | Junto a |
|---|---|---|
| 1 | (19,8, 39,4) | el armero |
| 2 | (7,6, 32,8) | entre Tienda1 y Tienda4 |
| 3 | (15,2, 43,6) | Tienda3 |
| 4 | (4,8, 39,8) | Cuerpo7 y Cuerpo4 |

- Coordenadas orientativas. Reglas (prueba unitaria):
  - dentro del campamento, con `transitable ≥ 1,0`;
  - a ≥ 1,2 m de cualquier objeto de `OBJETOS` y de la hoguera;
  - a ≥ 2 m de B01 (inicio) y de B02 (las armas de ②): ni el despertar ni la recogida se las encuentran encima.
- Son destructibles normales: capa `Capas.DESTRUCTIBLES`, el caballero choca con ellas. Las que estén cerca de un
  cuerpo no se apoyan en él.
- **Aspecto:** en el tutorial, la caja usa la madera con veta del decorado (`madera_decorado.gdshader`, tablas) para
  no desentonar con el carro y sus cajas caídas. En la demo no cambia nada. Cómo se pasa el material (un `@export`,
  un método o una variante del tipo) lo decide quien implemente.
- El caballero empieza desarmado, así que hasta recoger la espada en ② no puede romperlas. Es lo esperado: no hace
  falta aviso ni texto.
- Hoy, desarmado, no se ataca. No se cambia: las cajas no se rompen rodando ni chocando.

**Moneda (`MonedaOro`, `juego/scripts/escenario/moneda_oro.gd`).** Un `Node3D` con la misma estructura que
`LlamaEsperanza` (sin `Area3D`; distancia exacta al jugador cada fotograma de física):

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| monedas por caja del tutorial | 2 | sí | `MapaTutorial.CAJAS_ORO` / `Destructible.oro` |
| salto al soltarse | arco de 0,4–0,9 m en horizontal (dirección al azar, sesgada hacia fuera del golpe), 0,6 m de alto, 0,45 s | sí | `MonedaOro` |
| `t_sin_recoger` | 0,4 s (no se recoge en el aire ni recién caída) | sí | `MonedaOro` |
| `radio_recoger` | `Medidas.radio(0.5)` = 0,5 m en horizontal y < 0,8 m en vertical | sí | `MonedaOro` |
| valor | 1 de oro cada moneda | sí | `MonedaOro.valor` |
| tamaño | disco de 0,16 m de diámetro y 0,025 m de grueso, de canto al caer y luego tumbado | sí | `MonedaOro` |
| brillo | destello cálido cada 1,5–2,5 s (al azar por moneda), sin luz dinámica | sí | `MonedaOro` |

- **Se recogen pisándolas** (decisión de Álvaro): sin imán. Al llegar el caballero (vivo) a `radio_recoger`, suman su
  valor con `EstadoJuego.sumar_oro()`, suena `moneda` (evento nuevo, provisional sintetizado: tintineo metálico agudo
  y corto) y desaparecen con un destello y un encogido de 0,15 s (`queue_free`).
- Al caer rebotan una vez (pequeño, 0,1 m) y se quedan quietas en el suelo (`MapaTutorial.altura_pisable` en el
  tutorial; en general, un rayo hacia abajo contra `Capas.ESCENARIO`, para que sirvan en cualquier nivel). No tienen
  física de cuerpo rígido ni colisión: no estorban.
- **No caducan:** se quedan en el suelo hasta que se recogen.
- **Color:** oro cálido apagado (≈ `#C9A24A`, rugosidad media, algo metálico), más claro en el destello. **Nunca
  blanco puro** (es de la esperanza, `docs/biblia_arte.md`). Se tienen que distinguir de noche a zoom normal.
- Malla y material compartidos por `Recursos.obtener()`.

**Oro en `EstadoJuego`.**
- `var oro := 0` y `signal oro_cambiado(total: int, cambio: int)`.
- `sumar_oro(n)`: si n ≤ 0, no hace nada.
- `gastar_oro(n) -> bool`: como `gastar_esperanza`, nunca baja de 0. Se deja hecho y probado para los comerciantes,
  aunque hoy nadie lo llama.
- **Se conserva siempre** (decisión de Álvaro): al morir y reaparecer en un checkpoint, y al pasar del tutorial a la
  demo. Solo `reiniciar_partida()` lo pone a 0, y emite la señal si había oro.
- Al morir no se recargan las cajas ni las monedas del suelo (la escena no se recarga). «Reiniciar» recarga la escena
  y pone el oro a 0: todo coherente.

### 4. Contador de oro (`ContadorOro`, `juego/scripts/interfaz/contador_oro.gd`)

Componente de `Interfaz`, como `ContadorEsperanza`, y en espejo suyo: **abajo a la derecha**, al mismo margen del
borde (34 px al centro del icono). El icono es el marco oscuro en rombo con una moneda dorada dentro, y el número a
su izquierda, con la misma fuente, el mismo tamaño y la misma sombra que la esperanza. Escucha a `EstadoJuego`
(señales hacia arriba): nadie le llama para actualizar el número.

**Cuándo se ve** (decisión de Álvaro: no está siempre a la vista). Se ve si se cumple cualquiera de estas
condiciones; si no, se esconde:

| Motivo | Regla |
|---|---|
| cambio | el oro sube o baja: visible `t_visible` = 3,0 s desde el último cambio (cada cambio reinicia la cuenta) y el número late (escala 1,3 → 1,0, como la esperanza) |
| zona poblada | el caballero está en una zona poblada (aldea, sala del trono): `zona_poblada_en()` del nivel activo (grupo `nivel`, como hace `Funda`), consultado cada 0,25 s |
| menú de equipo | mientras está abierto, siempre. Si el panel del menú tapa la esquina, el contador se dibuja por encima |
| petición externa | `pedir_visible(motivo: StringName, si: bool)`: para los comerciantes futuros (hablar con un personaje con el que se comercia). Hoy no lo llama nadie, salvo el menú de equipo si conviene usarlo para eso |

- **Con 0 de oro** solo se ve en el menú de equipo; ni en zona poblada ni por petición. Así la demo no enseña un
  «0» en la aldea antes de tener nada. *(Decisión de Claude, ajustable.)*
- **Animación al aparecer** (Álvaro: que suba desde abajo, no un fundido): sube 40 px desde debajo de su sitio en
  0,35 s (ease-out, `TRANS_CUBIC`), con la opacidad de 0 a 1 en los primeros 0,15 s. **Al esconderse**, al revés:
  baja 40 px y se desvanece en 0,3 s (ease-in). Si cambia de idea a mitad (aparece mientras se esconde), sigue desde
  donde esté, sin saltos.
- En pausa no cuenta el tiempo (`t_visible` se congela con el árbol en pausa). El menú de equipo pausa el juego, y
  ahí se ve igualmente por su motivo.
- Con «Reiniciar», el oro pasa a 0 sin animación de cambio: la escena se recarga.
- Entra en la demo igual (allí, en la aldea y en la sala del trono, que son pobladas, se ve si hay oro).

### 5. Muerte de A en la cinemática de las ruinas

Hoy (`SecuenciaRuinas._cinematica()`): el parry del aliado cae en `t_parry` = 2,2 s y lanza
`a.guion_traspie(1,1 m, 0,7 s)`; B ataca en 2,35 y el aliado cae en 2,85; A llama a `morir_ya()` en
`t_a_cae` = **3,2** s. Con la cámara lenta del fogonazo (0,3× durante 0,5 s reales) se ve a A tambalearse un buen
rato y caer después del aliado: parece que «esperaba» a que muriese el caballero.

Nuevo ritmo (decisión de Álvaro: traspié corto y cae):

| Tiempo (s de juego desde que llega la cámara) | Qué pasa |
|---|---|
| 2,2 (`t_parry`) | impacto del tajo del aliado: fogonazo, A recula `traspie_a` = **0,8 m en 0,35 s** (antes 1,1 m en 0,7 s) |
| **2,5** (`t_a_cae`, antes 3,2) | A se desmorona (`morir_ya()`: `caer_bocabajo`, sonido `esqueleto_muere`) |
| 2,35 (`t_golpe_b`, sin cambio) | B ya ha empezado su tajo en ese momento… |
| 2,85 (`t_aliado_cae`, sin cambio) | …y el aliado cae **después** que A |

- El orden de la secuencia en código cambia: A muere antes que el aliado, así que la espera de `t_a_cae` va antes que
  la de `t_aliado_cae`. Los tiempos siguen en la tabla `@export` de `SecuenciaRuinas`.
- `morir_ya()` corta el tween del traspié o lo deja acabar (son 0,05 s de margen). Lo importante es que A no se
  deslice por el suelo después de caer.
- El fogonazo (0,3× durante 0,5 s reales ≈ 0,15 s de juego) sigue igual. A empieza a caer justo al terminar, ya a
  velocidad normal.

### Casos límite

- **Morir con monedas en el suelo:** se reaparece en el checkpoint y las monedas siguen ahí. El tutorial no tiene
  checkpoint en el campamento, así que solo sería tras volver andando.
- **Romper una caja junto a un muro o un árbol:** el salto de la moneda se acorta si su destino no es transitable
  (`MapaTutorial.transitable(destino) < 0,3`), probando la dirección contraria. En la demo, el rayo contra el suelo
  basta.
- **Monedas en el aire cuando el caballero las pisa:** no se recogen antes de `t_sin_recoger`.
- **Pausa o menú abiertos:** las monedas se congelan con el árbol (no saltan ni brillan) y no se recogen.
- **Muerto:** no recoge monedas.
- **Dos monedas a la vez:** cada una suma por su cuenta; el contador late dos veces y el sonido se repite (si molesta,
  el segundo, un poco más agudo; detalle de quien implemente).
- **Ataque en caída o estocada en carrera sobre una caja:** como hoy (`Golpe.ROMPE_DE_UNA`), la rompe de una vez y
  suelta sus monedas igual.
- **Bola de fuego del bastón** (con la túnica): en el tutorial no se puede equipar. En la demo las cajas no llevan oro.
- **Cinemática ya vista** (`_ya_vista()`): A no existe. El cambio de ritmo no afecta.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Muerte de A | traspié corto (0,8 m / 0,35 s) y cae en 2,5 s, antes que el aliado | caer en el mismo impacto, sin traspié: se pierde el empujón del parry | Álvaro |
| Recoger el oro | pisando las monedas | imán como las llamitas; directo al contador, sin monedas visibles | Álvaro |
| Oro al morir | se conserva siempre; solo «Reiniciar» lo borra | perderlo al morir (estilo Souls): se decidirá cuando el oro sirva para algo | Álvaro |
| Contador de oro | abajo a la derecha; visible al cambiar (3 s), en zona poblada, en el menú de equipo y por petición; sube desde abajo | siempre visible; fundido simple | Álvaro |
| Con 0 de oro | solo se ve en el menú de equipo | enseñar «0» en la aldea: ruido antes de tener nada | Claude (ajustable) |
| Cuántos sentados | 3 nuevos (4 en total), en el borde noroeste del camino | más de 3: el camino se vuelve un cementerio y se pierde el peso de ④ | Claude |
| Variedad de los sentados | retoques de pivotes en Godot (`pose`) | poses nuevas en Blender: caro para un decorado quieto | Claude |
| Cajas del tutorial | 4 cajas × 2 monedas = 8 de oro | más: el oro aún no se gasta | Claude |
| Despejar el carro | `VISTAS` con radios por punto; el carro, 4 m alrededor y 9 m hacia la cámara | quitar a mano árboles concretos: el bosque es aleatorio con semilla y cualquier cambio los movería | Claude |
| Moneda sin física | arco calculado y suelo por consulta | `RigidBody3D`: caro y las monedas podrían quedarse en sitios donde no se pisan | Claude |

## Impacto en lo existente

- `juego/scripts/escenario/mapa_tutorial.gd`: `SENTADOS` (sustituye a `ARBOL_SENTADO`), `VISTAS` con radios y el
  carro, `CAJAS_ORO`.
- `juego/scripts/escenario/nivel_tutorial.gd`: plantar todos los árboles de `SENTADOS`; nueva regla de vista libre;
  crear las cajas de `CAJAS_ORO`; crear los sentados con su pose.
- `juego/scripts/escenario/cuerpo_caido.gd`: `pose` y armas rotas de los sentados.
- `juego/scripts/escenario/destructible.gd`: `oro` y soltar monedas; aspecto de madera del tutorial.
- Nuevos: `juego/scripts/escenario/moneda_oro.gd`, `juego/scripts/interfaz/contador_oro.gd`.
- `juego/scripts/nucleo/estado_juego.gd`: `oro`, `oro_cambiado`, `sumar_oro`, `gastar_oro`, `reiniciar_partida`.
- `juego/scripts/interfaz/interfaz.gd`: crea `ContadorOro`; avisa al abrir y cerrar el menú de equipo.
- `juego/scripts/nucleo/sonidos.gd` (o donde se sinteticen los provisionales): evento `moneda`;
  `juego/audio/LEEME.md`: añadir el evento.
- `juego/scripts/escenario/secuencia_ruinas.gd`: tiempos y orden de A.
- Pruebas: `juego/pruebas/guiones/tutorial_ruinas.gd`. Hoy exige `retroceso_a > 0,9 m`, que con 0,8 m ya no se
  cumple: pasa a `> 0,6 m`, y se añade que A muere antes que el aliado. `tutorial_decorado` (fotos y cuerpos) y la
  prueba unitaria de `MapaTutorial` (por `ARBOL_SENTADO` y `VISTAS`) se ajustan a los datos nuevos.
- Docs: `docs/niveles/tutorial_01.md` (beats ③ ④ ⑤, oro y la tabla de ⑬), `CLAUDE.md` («Estado actual»: oro y
  contador), `juego/README.md` si enumera componentes, `juego/pruebas/LEEME.md` si se añade un guion.
- **Sin contradicciones con otras specs abiertas.** `mecanica-memorial` está en curso en otro worktree. Si toca
  `EstadoJuego` o `Interfaz`, puede haber choques de merge sencillos (variables y señales nuevas una al lado de la
  otra).

## Arte y sonido

- Sin Blender ni `.glb` nuevos. Las poses de los sentados son giros de pivotes del muñeco en Godot (como ④). Sin
  holguras que medir en Blender, pero la cabeza no debe atravesar el tronco del árbol ni el suelo: se valida en la
  foto.
- Moneda: malla por código (cilindro de 12 lados, canto algo más oscuro), material compartido.
- Icono del contador: polígonos 2D como los de `ContadorEsperanza` (rombo oscuro y moneda: círculo dorado con aro
  más oscuro y un brillo).
- Sonido nuevo `moneda` (provisional sintetizado; anotarlo en `juego/audio/LEEME.md` y en
  `docs/niveles/tutorial_01_audio.md` como pendiente de grabar). Romper caja: el sonido actual de `Destructible`.

## Plan de implementación

1. **Muerte de A:** tiempos y orden en `SecuenciaRuinas`; ajustar y endurecer `tutorial_ruinas` (A muere antes que el
   aliado, y a ≤ 0,4 s de juego del parry). Romperlo a propósito (volver a 3,2 s) y verlo fallar.
2. **Oro en `EstadoJuego`** con prueba unitaria (sumar, gastar sin bajar de 0, reiniciar emite la señal).
3. **`ContadorOro`** con sus motivos de visibilidad y su animación, creado por `Interfaz`, también en la demo.
4. **`MonedaOro`** y `Destructible.oro`; guion nuevo `tutorial_oro` (ver Pruebas).
5. **Cajas del tutorial** (`CAJAS_ORO`, aspecto de madera), con prueba unitaria de sus reglas.
6. **Sentados** (`SENTADOS`, `pose`, armas rotas), con prueba unitaria de sus reglas; fotos.
7. **Carro despejado** (`VISTAS` con radios); fotos desde el sendero a dos zooms.
8. Docs, `pruebas.bat` en verde y fotos para Álvaro en `arte/previews/tutorial/mas_mejoras/`.

## Criterios de aceptación

- [x] **CA1** — En la cinemática, A muere (estado `MUERTO`) entre 0,2 y 0,4 s de juego después del parry y **antes**
  de que caiga el aliado; A recula > 0,6 m; el aliado sigue cayendo < 1 s tras el parry. · *Cómo se comprueba:* guion
  `tutorial_ruinas`.
- [ ] **CA2** — Se entiende que el tajo del aliado mata a A y que luego B le mata a él. · *Cómo se comprueba:*
  Álvaro jugando.
- [x] **CA3** — Hay 4 caballeros sentados, cada uno contra su árbol sin copa, y cumplen las reglas de la sección 1
  (transitable, distancias, mirando al camino, paso libre ≥ 3 m). · *Cómo se comprueba:* prueba unitaria de
  `MapaTutorial` y guion `tutorial_decorado` (cuenta los `CuerpoCaido` sentados en el grupo `cuerpos`).
- [ ] **CA4** — Fotos de cada sentado desde el camino (zoom normal) y del carro al acercarse por el sur (zooms normal
  y lejano): los sentados se ven y son distintos entre sí; el carro y los surcos se ven sin copas tramadas por encima.
  · *Cómo se comprueba:* capturas en `arte/previews/tutorial/mas_mejoras/`, validadas por Álvaro.
- [x] **CA5** — Ninguna copa (variantes 0–2) a < 4 m del carro ni a < 9 m en su lado de la cámara (`dot > 0,2`).
  · *Cómo se comprueba:* guion `tutorial_decorado`, leyendo las instancias de los `MultiMesh` de copas.
- [x] **CA6** — `EstadoJuego`: `sumar_oro` suma y emite `oro_cambiado(total, cambio)`; `gastar_oro` no baja de 0 y
  devuelve false sin cambiar nada; `reiniciar_partida` lo pone a 0 y emite si había oro. · *Cómo se comprueba:*
  prueba unitaria.
- [x] **CA7** — En el campamento hay 4 cajas que cumplen las reglas de la sección 3. Rota una (2 golpes), salen
  2 monedas que no se recogen antes de 0,4 s; al pisarlas, el oro sube en 2 y desaparecen; sin pisarlas, siguen ahí
  pasados 10 s. · *Cómo se comprueba:* prueba unitaria de `MapaTutorial` y guion nuevo `tutorial_oro`.
- [x] **CA8** — El oro se conserva al morir y reaparecer, y «Reiniciar» lo pone a 0. · *Cómo se comprueba:* guion
  `tutorial_oro` (o los existentes `tutorial_muerte` / `tutorial_reinicio`, ampliados).
- [x] **CA9** — El contador de oro está oculto al empezar. Al recoger una moneda aparece subiendo desde abajo y se
  esconde ~3 s después del último cambio. Con el menú de equipo abierto se ve siempre (también con 0). En una zona
  poblada de la demo se ve si hay oro y no se ve con 0. · *Cómo se comprueba:* guion `tutorial_oro` (visibilidad y
  posición en cada momento) y un caso en un guion de la demo (aldea), con `EstadoJuego.oro` puesto a mano.
- [ ] **CA10** — Las monedas se distinguen de noche y el contador queda en espejo del de esperanza. · *Cómo se
  comprueba:* capturas, validadas por Álvaro.
- [x] **CA11** — `pruebas.bat` en verde, sin `ERROR` ni fugas al cerrar; `tutorial_rendimiento` sin empeorar de forma
  apreciable. · *Cómo se comprueba:* batería.

## Pruebas

- **Unitarias:**
  - `EstadoJuego` (oro). Romper: que `gastar_oro` reste aunque no llegue, o que `reiniciar_partida` no lo borre.
  - `MapaTutorial`: `SENTADOS` y `CAJAS_ORO` con sus reglas. Romper: mover un sentado al centro del camino, o una
    caja encima de B02.
- **Guion nuevo `tutorial_oro`:** coge las armas, rompe la caja más cercana, comprueba que las monedas no se recogen
  antes de 0,4 s, las pisa y comprueba el oro y el contador (visible, luego oculto); abre y cierra el menú de equipo;
  muere (o reaparece) y comprueba que el oro sigue; Reiniciar y comprueba 0. Romper: `radio_recoger = 0`, o que el
  contador no se esconda nunca.
- **`tutorial_ruinas`:** A muere antes que el aliado y a ≤ 0,4 s del parry; retroceso > 0,6 m. Romper: `t_a_cae = 3,2`.
- **`tutorial_decorado`:** 4 sentados; ninguna copa en la zona del carro. Romper: quitar el carro de `VISTAS`.
- **Demo:** un caso con oro > 0 en la aldea (contador visible) y con 0 (oculto). Romper: quitar el motivo «zona
  poblada».

## Riesgos

- **El bosque es aleatorio con semilla:** quitar y añadir árboles cambia la colocación de los demás y puede tapar
  otra cosa (el estandarte, ④, la arboleda del presagio). Revisar las fotos de los beats B03–B07, no solo las del
  carro.
- **Las poses retocadas pueden meter la cabeza en el tronco:** validar en la foto y, si hace falta, separar el cuerpo
  unos cm del árbol.
- **Choque de merge** con `mecanica-memorial` en `EstadoJuego` o `Interfaz`.
- **Monedas pequeñas e invisibles de noche:** si no se leen, subir el tamaño (hasta 0,2 m) o la frecuencia del
  destello antes que poner luz dinámica.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye. Los valores marcados como ajustables se afinan con las fotos.)

## Historial

- 2026-12-11 — implementada. Desviaciones: las cajas, a la mitad noroeste del campamento (en el borde sureste las
  tapaban los árboles; nueva regla: ≥ 5 m de claro hacia la cámara); sentado de la salida en (17,81, 27,69); dos haces de
  luna (radio 1,5) sobre los sentados de la salida y de la curva, que quedaban en sombra; las reglas de borde y de
  paso libre no se aplican a ④ (fuera del camino desde tutorial-v1); «Reiniciar» pone el oro a 0 probado en la
  unitaria, no en el guion (recargar la escena favorece el cierre brusco del renderizado ficticio). Evidencias: CA1
  `tutorial_ruinas`; CA3 `prueba_mapa_tutorial · sentados` y `tutorial_decorado`; CA5 `tutorial_decorado`; CA6
  `prueba_estado_juego · oro`; CA7 `prueba_mapa_tutorial · cajas_oro` y `tutorial_oro`; CA8 `tutorial_oro` y
  `prueba_estado_juego`; CA9 `tutorial_oro` y `aldea`; CA11 batería completa en verde (37 guiones). CA2, CA4 y CA10:
  fotos en `arte/previews/tutorial/mas_mejoras/`, pendientes de Álvaro.
- 2026-12-10 — aprobada (Álvaro lanzó /game-implement) y en curso.
- 2026-12-10 — creada (refinada con Álvaro: muerte de A con traspié corto, monedas que se pisan, oro que se conserva,
  contador que aparece al cambiar, en zona poblada, en el menú de equipo y por petición, subiendo desde abajo).
