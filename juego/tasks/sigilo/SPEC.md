# Sigilo: enemigos desprevenidos y golpe furtivo

- **Tarea:** `sigilo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> Mecánica de sigilo. Ciertos enemigos (todos los esqueletos hasta ahora), si están de espaldas y no han visto al
> personaje, si nos acercamos caminando despacio a ellos, no nos detectarán y podremos atacarles por la espalda, lo que
> causará doble de daño. Si hay varios enemigos, bastará con que uno nos vea para que todos nos detecten.
> Crea un anexo en la demo junto a la primera sala de combate para probar esto.

## Resumen

Los esqueletos (de espada con o sin escudo, arquero y mago) empiezan **desprevenidos**: no reaccionan hasta que **ven**
al caballero (cono de visión con línea directa) o lo **oyen** (ruido de trotar, rodar, aterrizar o correr; andar
despacio no hace ruido). El primer golpe del caballero a un desprevenido hace **doble daño** (golpe furtivo) y lo alerta.
Cuando uno se alerta, se alerta **toda su zona**. Cada enemigo tiene una **conducta** de desprevenido configurable
(hoy: estático o vistazos). Para probarlo, un anexo nuevo en la demo, la **cripta**, junto a las ruinas, con un
esqueleto quieto de espaldas a la entrada y un vigía que alterna la mirada, con columnas para cubrirse.

## Experiencia de juego buscada

- **Tensión tranquila:** acercarse por detrás andando (Ctrl o el stick poco inclinado), leyendo hacia dónde mira cada
  esqueleto, y asestar un golpe que se nota: parada de impacto larga, sacudida y un sonido propio.
- **Lectura clara en isométrica:** un esqueleto desprevenido tiene los **ojos casi apagados** (brasas dormidas); al
  detectarte se encienden de golpe, sale un **«!»** sobre su cabeza y suena un chasquido de huesos. El vigía **avisa
  antes de girarse** hacia la entrada: se juega leyendo, no adivinando.
- **Castiga sin frustrar:** si te ven, simplemente empieza la pelea de siempre. Si sales de la zona, vuelven a su
  puesto, retoman su conducta y se puede volver a intentar.

## Alcance

- **Incluye:**
  - Percepción de los enemigos: vista (cono + alcance + línea de visión que tapa el escenario) y oído (ruido del
    caballero por radios en personajes).
  - Estado «desprevenido» y alerta, con alerta de grupo por zona y vuelta a la calma.
  - Golpe furtivo (×2 de daño) con su respuesta visual y sonora.
  - Conductas de desprevenido: `ESTATICO` y `VISTAZOS` (con aviso antes de girarse).
  - Indicadores: ojos atenuados, «!», sonidos nuevos (provisionales sintetizados).
  - Aplicado a **todos los esqueletos de la demo** (ruinas, arena, arquero, magos y los dos de la cripta).
  - La cripta: zona nueva de la demo con pasillo desde el pasillo inicio → ruinas, columnas, dos esqueletos y su punto
    de reaparición.
  - Guion del piloto `sigilo`, prueba unitaria `prueba_percepcion.gd` y documentación.
- **No incluye** (a propósito; que nadie lo añada por su cuenta):
  - Conducta **deambular** (patrullar). La enumeración la deja prevista, pero se implementará cuando una zona la use.
  - Fase de **sospecha** («?»): Álvaro eligió **detección instantánea**.
  - Doble daño **por la espalda en plena pelea**: solo cuenta contra desprevenidos.
  - Remates o ejecuciones con animación propia, animación de andar agachado o indicador de ruido del caballero en la
    interfaz.
  - Distracciones (romper vasijas para atraer) y ruido de romper objetos.
  - Cambios en el **tutorial**: allí los esqueletos siguen como hoy (siempre alerta, ver «Decisiones»).

## Diseño

### Estados de percepción

Cada `Enemigo` con `sigilo = true` tiene `desprevenido: bool`:

- **Desprevenido** (al empezar, al rearmarse sin compañeros alertados y tras calmarse): está en `Estado.REPOSO` en su
  puesto, ejecuta su conducta (`ESTATICO` / `VISTAZOS`), **no persigue, no ataca, no dispara y no conjura**, con la
  guardia bajada (su escudo no para nada) y los ojos al 25 % del brillo normal. Cada paso de física comprueba si
  detecta al caballero.
- **Alerta:** se comporta exactamente como hoy (persecución por `vista`, acecho, ataques, arquero por `zona_z_max`,
  mago en cuanto el caballero está en su zona). **El combate alertado no cambia.**
- Con `sigilo = false` el enemigo nunca está desprevenido: es el comportamiento de hoy, tal cual.

### Detección (instantánea)

Solo si el caballero está vivo **y dentro de la zona del enemigo** (`en_mi_zona`; en los pasillos no se le detecta,
igual que hoy no se le persigue). Detecta si se cumple **cualquiera** de estas condiciones:

1. **Vista:** distancia horizontal ≤ `alcance_vista`, dirección dentro del cono (`cubre(p, semiangulo_vista)`, con el
   frente visual actual, que gira con los vistazos) **y** línea de visión libre: un rayo contra `Capas.ESCENARIO` desde
   los ojos del enemigo (su posición + 0,7 m) hasta el pecho del caballero (+0,6 m). Las columnas y los muros tapan;
   vasijas, cajas y otros personajes no. La altura no importa: el arquero y los magos ven hacia abajo desde su pilar.
2. **Oído:** el caballero hace ruido de radio R > 0 (en personajes, ver tabla) y la distancia horizontal es
   ≤ `Medidas.radio(R)`. El ruido atraviesa columnas y no depende de hacia dónde mire el enemigo.
3. **Golpe:** recibe cualquier golpe del caballero (furtivo o no) o le llega una explosión de su bola de fuego.
4. **Grupo:** otro enemigo de su misma zona se ha alertado.

**Importante:** `ruido = 0` significa **sin ruido**, no «radio 0» (que serían 0,25 m). Así, andar pegado a la espalda
de un esqueleto no lo alerta (es lo que pide la petición).

### Ruido del caballero (`Jugador.ruido_radio() -> int`, en personajes)

| Qué hace el caballero | Radio de ruido | Metros |
|---|---|---|
| Andar despacio: en el suelo, velocidad horizontal ≤ `UMBRAL_SIGILO` × `vel_caminar` (incluye andar con la guardia alzada, con el gesto de curarse, sacar o guardar armas) | 0 (sin ruido) | — |
| Quieto, o atacando con la espada (los tajos no hacen ruido por sí mismos: el impacto ya alerta a la víctima) | 0 | — |
| Trotar (más rápido que el umbral) | 8 | 4,25 m |
| Rodar (todo el estado `RODAR`) | 8 | 4,25 m |
| Aterrizar de un salto o de una caída (pulso de 0,2 s al tocar suelo tras ≥ 0,2 s en el aire), también el ataque en caída | 8 | 4,25 m |
| Correr (botón de esquivar mantenido, `carrera.corriendo`) y estocada en carrera | 12 | 6,25 m |
| Explosión de su bola de fuego (en el punto de la explosión, no donde está el caballero) | 8 | 4,25 m |

`UMBRAL_SIGILO = 1,3`: con la coraza y el escudo (factor 0,7), `vel_caminar` ≈ 1,06 m/s, así que el umbral ronda
1,4 m/s. La guardia (0,5 × `vel_correr`) queda por debajo del umbral (0,52 × `vel_correr`): andar con el escudo alzado
es sigiloso. En el aire (saltando) no hay ruido hasta aterrizar.

La explosión de la bola de fuego avisa con `Percepcion`/el grupo `enemigos`: cada enemigo desprevenido a menos de
`Medidas.radio(8)` del punto de la explosión se alerta (motivo `ruido`).

### Alerta de grupo y vuelta a la calma

- **Alertarse** (`Enemigo.alertar(motivo: StringName)`, motivos `&"vista"`, `&"ruido"`, `&"golpe"`, `&"grupo"`):
  - pone `desprevenido = false`, enciende los ojos (`_brillar(1.0, 0.1)`), muestra el «!» y emite la señal
    `alertado(motivo)`;
  - si el motivo no es `grupo`, suena `esqueleto_alerta` y avisa a **todos los enemigos vivos de su misma zona**
    (grupo `enemigos`, mismo `zona`), que se alertan con motivo `grupo` **0,3 s después** (con su «!», sin sonido);
  - el desprevenido que se alerta por la vista o el oído se gira hacia el caballero (a la velocidad normal de su IA).
- **Vuelta a la calma** (de alerta a desprevenido), solo con `sigilo = true`:
  - esqueleto de espada: cuando está de vuelta en su puesto (`a_casa` ≤ 0,3 m, como hoy) y el caballero no está en su
    zona o no está vivo;
  - arquero y mago (no se mueven): cuando el caballero lleva ≥ 1,0 s fuera de su zona o muerto;
  - al calmarse, gira hasta su **orientación inicial** (la de la escena, guardada en `_ready()`; hoy no se guarda),
    apaga los ojos al 25 %, reinicia el ciclo de su conducta y vuelve a detectar.
- **Rearmarse tras morir:** vuelve **alerta** si algún compañero vivo de su zona está alerta; si no, desprevenido.
- `Enemigo.reiniciar()` (lo usa el tutorial al reaparecer) lo deja desprevenido si `sigilo = true`.

### Golpe furtivo

- Lo es todo golpe del caballero (`golpe.atacante` es el `Jugador`: espada, ataque en caída, estocada y bola de fuego,
  también la devuelta) que llega a un enemigo **desprevenido**.
- **Daño × 2** (el combo, 1 → 2; el golpe 4, 2 → 4; el ataque en caída, 2 → 4; la bola, 2 → 4). Se aplica en
  `Enemigo.recibir_golpe` antes de restar vida; un desprevenido no tiene la guardia alzada, así que el escudo no lo para.
- **Siempre alerta** a la víctima y a su grupo (decisión de Álvaro), **muera o no** de ese golpe.
- Respuesta: `Efectos.parada(0,14 s)`, `Efectos.sacudir(0,12)`, destello más intenso que el normal y el sonido
  `golpe_furtivo` (además del `impacto` de siempre). Señal `golpe_furtivo` en `Enemigo` (para el piloto).
- El resto de la reacción, la de siempre: retroceso, `HERIDO`, giro hacia el caballero.

### Conductas de desprevenido (`@export var conducta: Conducta` en `Enemigo`)

`enum Conducta { ESTATICO, VISTAZOS }` (deambular se añadirá a la enumeración cuando se implemente).

- **ESTATICO:** mira siempre hacia su orientación inicial.
- **VISTAZOS:** alterna entre dos orientaciones absolutas: la **base** (la de la escena) y la **alterna**
  (`@export var mirada_alterna_grados`, rotación Y en grados). Ciclo:

  | Fase | Duración | Qué hace |
  |---|---|---|
  | Base | `t_vistazo_base` = 4,0 s | mira a la orientación base |
  | Aviso | `t_vistazo_aviso` = 0,6 s | gira ~20° hacia el lado del giro y suena `esqueleto_vigia` (crujido suave) |
  | Giro | ≈ 0,5 s (a `giro_vistazo` = 6 rad/s) | gira hasta la alterna |
  | Alterna | `t_vistazo_alterno` = 2,5 s | mira a la orientación alterna |
  | Vuelta | ≈ 0,5 s | vuelve a la base (sin aviso) |

  El aviso solo va antes de girar hacia la **alterna** (en la cripta, la entrada: el giro peligroso). El cono de visión
  usa el frente visual real en cada instante, también durante los giros. La lógica temporal va en una clase pura
  (`ConductaVistazos`, ver «Decisiones»), con pruebas.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| `sigilo` | `true` | sí, por enemigo | `@export` en `Enemigo` |
| `semiangulo_vista` | 60° (cono de 120°) | sí | `@export` en `Enemigo` |
| `alcance_vista` esqueleto de espada / sin escudo | 7 m (= su `vista` actual) | sí | `@export` en `Enemigo`; el esqueleto lo iguala a `vista` si no se toca |
| `alcance_vista` arquero y mago | 12 m | sí | `@export` (valor en sus escenas o subclases) |
| Altura de los ojos / pecho para la línea de visión | +0,7 m / +0,6 m | no | `Enemigo` |
| `UMBRAL_SIGILO` | 1,3 × `vel_caminar` | sí | constante en `Percepcion` |
| Ruido trotar · rodar · aterrizar · explosión | radio 8 | sí | constantes en `Percepcion` |
| Ruido correr | radio 12 | sí | constante en `Percepcion` |
| Pulso de aterrizaje | 0,2 s tras ≥ 0,2 s en el aire | sí | `Jugador` |
| Retraso de la alerta de grupo | 0,3 s | sí | `Enemigo` |
| Calma de arquero y mago | 1,0 s con el caballero fuera de su zona | sí | `Enemigo` |
| Ojos desprevenido | 25 % del brillo base | sí | `Enemigo` |
| Daño furtivo | × 2 | sí | constante en `Percepcion` |
| Parada · sacudida furtivas | 0,14 s · 0,12 | sí | `Enemigo` |
| «!» | Label3D ámbar `Color(1.0, 0.75, 0.3)`, 64 px, a +1,4 m; aparece con un pequeño salto de escala y se va en 0,8 s | sí | `Efectos.etiqueta` + `queue_free` |
| Vistazos: base · aviso · alterna · giro | 4,0 s · 0,6 s · 2,5 s · 6 rad/s | sí | `@export` en `Enemigo` |

### La cripta (anexo de sigilo de la demo)

Zona nueva `&"cripta"` en `Nivel.ZONAS`: `Rect2(-11, 1, 6.6, 9)` (x −11 → −4,4; z 1 → 10). Queda al oeste de la zona
A de las ruinas y de la boca del pasillo inicio → ruinas, en el lado lejano de la cámara (que mira desde +X +Z).

- **Acceso:** abertura en el muro oeste del pasillo inicio → ruinas (`muro_pasillo_1_izq`, x −1,3 → −0,9, z 6 → 9,5),
  partida en dos para dejar libre z 7,2 → 8,6. Desde ahí, un pasillo lateral corto hacia el oeste (suelo x −4,4 → −1,3,
  z 6,8 → 9,0, con muretes de 0,5 m en z 6,8 → 7,2 y 8,6 → 9,0) que entra en la cripta por su muro este. El pasillo no
  es de ninguna zona: ni los de las ruinas ni los de la cripta detectan al caballero ahí.
- **Muros:** oeste (x −11 → −10,6) y norte (z 1 → 1,4), altos (2,0 m), porque no tapan nada desde la cámara; sur
  (z 9,6 → 10) y este (x −4,8 → −4,4, con la abertura en z 7,2 → 8,6), bajos (0,5 m), como los demás muros del lado
  de la cámara. Suelo de piedra con musgo, como las ruinas. Acabado: el de las ruinas (piedra clara); que se lea como
  un rincón más oscuro y viejo si sale fácil con los materiales que hay, pero sin trabajo de arte nuevo.
- **Columnas de cobertura:** 3 columnas de 0,6 × 0,6 m y 1,4 m de alto (más altas que el caballero, para que tapen la
  línea de visión) entre la entrada y el vigía. Posición orientativa: (−7,6; 5,6), (−8,9; 6,9) y (−6,6; 3,6). Se
  ajustan con capturas para que cumplan CA14.
- **Esqueleto «Quieto»** (de espada con escudo, `conducta = ESTATICO`): en ≈ (−6,4; 0; 7,9), 2 m dentro de la entrada,
  **de espaldas a ella** (mira al oeste, −X).
- **Esqueleto «Vigía»** (de espada con escudo, `conducta = VISTAZOS`): en ≈ (−9,4; 0; 3,0). Orientación base: hacia el
  rincón noroeste («el otro lado»); alterna: hacia la entrada de la cripta. Mirando a la entrada, su cono cubre el
  tramo de la entrada al Quieto, salvo lo que tapan las columnas.
- **Reaparición:** un `Marker3D` nuevo `Cripta` (grupo `reaparicion`) en el pasillo lateral, ≈ (−2,8; 0; 7,9).
- **Decorado:** los islotes de `Decorado.ISLOTES` que caen dentro o pegados a la cripta (los de (−7,4; 1,5) y
  (−8,6; 9,5)) se mueven fuera, más al oeste. `Nivel.zona_en()` reconoce la cripta. No es zona poblada.
- Ruta de prueba prevista: entrar andando, asestar el golpe furtivo al Quieto mientras el Vigía mira al otro lado (el
  golpe alerta a los dos: pelea), o rodear por el norte de columna en columna hasta la espalda del Vigía.

### Casos límite

- **Pausa o menú de equipo:** la física se congela; la detección y los ciclos de vistazos también (usan `delta` de
  física y `esperar()`).
- **El caballero muere** con enemigos alertados: los de la demo se calman cuando el caballero no está vivo o no está en
  su zona (reaparece en un marcador, normalmente fuera de la zona).
- **Reiniciar** la escena: todos vuelven desprevenidos (estado inicial).
- **Fijar** a un enemigo desprevenido se puede y no lo alerta. Andar fijado es igual de silencioso.
- **Armas guardadas:** sacarlas no hace ruido; atacar con ellas guardadas solo las saca (no hay golpe).
- **Túnica y bastón:** la bola contra un desprevenido hace 4 (furtiva); su explosión hace ruido de radio 8 en el punto
  de impacto. El maná y las reglas de equipo no cambian.
- **Estocada en carrera** por la espalda: correr se oye a radio 12, así que lo normal es que lo alerte antes de llegar.
  Si llega sin alertarlo (desde fuera de su oído y de su vista), cuenta como furtiva.
- **Ataque en caída** desde arriba sobre un desprevenido: 4 de daño (mata a uno de 3) y alerta al grupo igualmente.
- **Varios golpes en el mismo instante** (la onda del ataque en caída a dos desprevenidos): cada uno recibe el suyo
  furtivo, porque se evalúa por víctima antes de alertarse.
- **Enemigo aturdido, herido o muerto:** no está desprevenido (lo estará solo tras calmarse o rearmarse).
- **Zona vacía de otros:** el grupo es solo él.
- **Esqueleto desprevenido empujado** (por un golpe que no es del caballero, que hoy no existe): no aplica.
- **El caballero dentro de la zona pero a otra altura** (sobre un pilar): la vista no mira la altura. La persecución
  alertada sigue exigiendo el mismo nivel, como hoy.
- **Mando y teclado:** andar despacio es el stick poco inclinado o Ctrl, sin botón nuevo. La chuleta y el README
  explican que andar es sigiloso.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuándo hay doble daño | Solo contra desprevenidos (golpe de apertura) | Siempre por la espalda: rodar a la espalda ya abre la guardia, y desequilibraría el combate. Remate instantáneo: pide un gesto propio | Álvaro |
| Detección | Instantánea | Sospecha con «?»: más legible, pero Álvaro prefiere la versión directa | Álvaro |
| Conducta de desprevenido | Configurable por enemigo: `ESTATICO`, `VISTAZOS`; deambular después | Deambular ahora: ninguna zona lo usa todavía | Álvaro |
| Alcance | Todos los esqueletos de la demo | Solo los del anexo | Álvaro |
| Indicadores | Ojos atenuados + «!» + chasquido | — | Álvaro (propuesta de Claude) |
| Ruido | Por radios: andar 0, trotar, rodar y aterrizar 8, correr 12 | Solo por velocidad, sin oído | Álvaro (propuesta de Claude) |
| Golpe furtivo con peso | Parada, sacudida, destello y sonido propio | — | Álvaro (propuesta de Claude) |
| Vigía | Avisa 0,6 s antes de girarse hacia la entrada; ritmo 4 s / 2,5 s | Sin aviso con ritmo fijo o variable: más adivinar que leer | Álvaro |
| Cobertura en el anexo | 3 columnas que tapan la visión | Sala vacía | Álvaro |
| Víctima del golpe furtivo | **Siempre alerta** a su grupo, muera o no | Solo si sobrevive (eliminar en silencio): descartado por Álvaro | Álvaro |
| Entrada al anexo | Desde el pasillo inicio → ruinas | Desde dentro de las ruinas: obliga a pasar junto a sus esqueletos | Álvaro |
| Tutorial | Sus enemigos llevan `sigilo = false` (como hoy) | Activarlo: los guiones los alzan o los meten en escena ya enfrentados; no aporta y arriesga el tutorial | Claude |
| Dónde vive la lógica | Clases puras con pruebas: `Percepcion` (cono, oído, ruido del jugador, constantes; funciones estáticas sin estado) y `ConductaVistazos` (fases del ciclo en función del tiempo; instancia por enemigo). El estado (`desprevenido`, temporizadores) en `Enemigo` | Un componente nodo aparte: `Enemigo` tiene 380 líneas; si al integrarlo pasa de ~600, se saca a un componente `Vigilancia` | Claude |
| Alerta de grupo | Recorriendo el grupo `enemigos` y filtrando por `zona` | Estado de alerta por zona en un `static var`: prohibido (estado mutable estático); en el nivel: acopla el enemigo al nivel concreto | Claude |
| Desprevenido como estado | Bandera `desprevenido` dentro de `Estado.REPOSO` | Un `Estado.DESPREVENIDO` nuevo: obligaría a tocar cada `match` y cada comprobación de `REPOSO` de las subclases | Claude |
| Ruido = 0 es silencio | Sí | Radio 0 (0,25 m): alertaría al tocarle la espalda, contra la petición | Claude |
| La línea de visión la tapan | Solo `Capas.ESCENARIO` | También cajas, vasijas y personajes: más caro y raro de leer | Claude |
| Nombre de la zona | `cripta` | `anexo`: no dice nada en el mundo del juego | Claude |

## Impacto en lo existente

- `scripts/personajes/enemigo.gd`: `sigilo`, `desprevenido`, `conducta` y sus parámetros, `alertar()`, detección,
  calma, orientación inicial, ojos, «!», señales `alertado` y `golpe_furtivo`, ×2 en `recibir_golpe`, rearme y
  `reiniciar()`.
- `scripts/personajes/esqueleto.gd`: `_moverse` no persigue si está desprevenido; calma al volver a su puesto;
  `alcance_vista` = `vista` por defecto.
- `scripts/personajes/arquero.gd`, `esqueleto_mago.gd`: `a_tiro()` exige estar alerta; calma tras 1 s sin el caballero
  en su zona; `alcance_vista` 12 m.
- `scripts/personajes/jugador.gd`: `ruido_radio()` y el pulso de aterrizaje. Si pasa de tamaño, el cálculo se delega
  en `Percepcion.ruido_jugador(...)` (pura).
- `scripts/combate/bola_fuego.gd`: la bola del caballero lleva `atacante = jugador` (comprobarlo: hoy solo se ve
  asignado en la hostil); la explosión hace ruido.
- Nuevos: `scripts/combate/percepcion.gd`, `scripts/personajes/conducta_vistazos.gd` (o en `combate/`, a criterio).
- `scripts/escenario/nivel.gd`: zona `cripta`, bloques (pasillo lateral, muros, columnas) y comentario de cabecera.
  `scripts/escenario/decorado.gd`: islotes movidos.
- `escenas/demo.tscn`: esqueletos `Quieto` y `Vigia` (nodo `Cripta`), marcador `Reaparicion/Cripta`.
- Tutorial (`nivel_tutorial.gd`, `tutorial_combate.gd`, `secuencia_ruinas.gd` o sus escenas): `sigilo = false` en sus
  enemigos. **Su comportamiento no debe cambiar** (las pruebas `tutorial_*` lo vigilan).
- `scripts/nucleo/sonidos.gd` + `audio/LEEME.md` + carpetas `audio/<evento>/`: eventos `esqueleto_alerta`,
  `esqueleto_vigia` y `golpe_furtivo`.
- `pruebas/unitarias/prueba_escenario.gd`: recorre `Nivel.ZONAS`, así que la cripta debe cumplir lo mismo que las demás
  zonas (muros en su borde, etc.).
- **Guiones existentes de combate** (`combate`, `estrategia`, `acoso`, `lateral`, `arena`, `arquero`, `bloqueo_fuego`,
  `carrera`, `caida`, `recorrido`, `zonas`, `reinicio`…): los esqueletos de la demo miran hacia la entrada de su zona,
  así que lo normal es que sigan funcionando. Si alguno falla solo porque el enemigo ya no detecta sin ver (por
  ejemplo, el guion teletransporta al caballero a su espalda), se corrige el guion para que juegue de forma realista
  (entrar por donde le vean, o alertar al enemigo explícitamente en la preparación si la prueba no trata de la
  detección) y se anota en `PROGRESO.md`. **No se debilitan las comprobaciones.**
- Docs: `docs/esqueleto.md` (percepción y conductas), `juego/README.md` (cripta en el árbol y en las zonas; nota
  «andar = sigilo» en la tabla de controles; ruido), `docs/arquitectura.md` (clases puras nuevas), `CLAUDE.md` (estado).

## Arte y sonido

- **Sin modelos ni animaciones nuevas.** Los giros del vigía son rotaciones del modelo en reposo (como hoy al
  encararse). El «!» es un `Label3D`.
- **Sonidos nuevos** (provisionales sintetizados en `sonidos.gd` hasta que haya WAV):
  - `esqueleto_alerta`: «Un esqueleto te descubre: chasquido seco de huesos y silbido corto que sube (bone snap,
    alert sting, rattle)», −3 dB.
  - `esqueleto_vigia`: «El vigía va a girarse: crujido suave de huesos (bone creak soft, neck crack)», −8 dB.
  - `golpe_furtivo`: «Golpe por sorpresa: impacto grave y seco con crujido (heavy hit, bone crunch, backstab)», −1 dB.
- Holguras de Blender: no aplica (no se toca ningún clip).

## Plan de implementación

1. **Clases puras y pruebas unitarias:** `Percepcion` (cono, oído con ruido 0 = silencio, tabla de ruido del jugador,
   constantes) y `ConductaVistazos` (fase y orientación objetivo según el tiempo, aviso solo antes de la alterna).
   `prueba_percepcion.gd`. Juego intacto.
2. **Ruido del caballero:** `Jugador.ruido_radio()` + pulso de aterrizaje + ruido de la explosión de la bola (aún sin
   oyentes). Juego intacto.
3. **Desprevenido y alerta en `Enemigo`** con `sigilo` (por defecto `true`), detección por vista, oído y golpe, alerta
   de grupo, calma, orientación inicial, ojos y «!»; integración en `Esqueleto`, `Arquero` y `EsqueletoMago`;
   `sigilo = false` en el tutorial. `pruebas.bat` en verde (corrigiendo guiones solo como se dice en «Impacto»).
4. **Golpe furtivo:** ×2, respuesta (parada, sacudida, destello, sonido), señal; sonidos nuevos en `Sonidos` y
   `audio/LEEME.md`.
5. **Conducta `VISTAZOS`** con aviso.
6. **La cripta:** zona, bloques, columnas, pasillo lateral, islotes movidos, marcador de reaparición, esqueletos
   `Quieto` y `Vigia` en `demo.tscn`. Capturas desde la cámara con los tres zooms.
7. **Guion `sigilo`** (ver «Pruebas») y validación rompiendo el código a propósito.
8. **Docs** y `pruebas.bat` final en verde.

## Criterios de aceptación

- [x] **CA1** — Al empezar la demo, todos los esqueletos (ruinas, arena, arquero, magos, cripta) están desprevenidos,
  con los ojos al 25 %. · *Cómo se comprueba:* guion `sigilo` (lee `desprevenido` y la energía de emisión de los ojos).
- [x] **CA2** — Andando despacio por la espalda del Quieto hasta tocarle (≤ 0,6 m), no se alerta. · *Guion `sigilo`*.
- [x] **CA3** — El primer golpe de espada al Quieto desprevenido le quita 2 (queda con 1), emite `golpe_furtivo` y lo
  alerta; el siguiente golpe ya quita 1. · *Guion `sigilo`*.
- [x] **CA4** — Tras alertarse el Quieto, el Vigía se alerta (motivo `grupo`) entre 0,25 y 0,5 s después, mire hacia
  donde mire; ningún enemigo de otra zona se alerta. · *Guion `sigilo`*.
- [x] **CA5** — Trotando por la espalda de un desprevenido, se alerta (motivo `ruido`) al entrar en 4,25 m, y no a
  5 m; corriendo, a 6,25 m y no a 7 m; rodando, a 4,25 m. · *`prueba_percepcion.gd` (tabla) + guion `sigilo` (trotar y
  correr)*.
- [x] **CA6** — Andando de frente hacia un desprevenido, se alerta (motivo `vista`) al entrar en `alcance_vista`
  dentro del cono; a 61° del frente, no. · *`prueba_percepcion.gd` + guion `sigilo`*.
- [x] **CA7** — Una columna entre el Vigía (mirando a la entrada) y el caballero impide que lo vea; al salir de detrás,
  lo ve. · *Guion `sigilo`*.
- [x] **CA8** — El Vigía alterna base 4,0 s → aviso 0,6 s (suena `esqueleto_vigia`) → alterna 2,5 s → base, con
  ±0,1 s de tolerancia; el aviso solo antes de girar hacia la alterna. · *`prueba_percepcion.gd` (`ConductaVistazos`) +
  guion `sigilo` (mide la orientación del modelo)*.
- [x] **CA9** — Desde el pasillo lateral y desde el pasillo inicio → ruinas no se alerta nadie, ni trotando ni a la
  vista. · *Guion `sigilo`*.
- [x] **CA10** — Con la cripta alertada, si el caballero sale al pasillo, los dos vuelven a su puesto, recuperan su
  orientación inicial (±5°), ojos al 25 % y `desprevenido = true`, y el Vigía retoma sus vistazos. · *Guion `sigilo`*.
- [x] **CA11** — El ataque en caída sobre un desprevenido hace 4 (lo mata) y alerta a su grupo igualmente; la bola de
  fuego furtiva hace 4 y su explosión alerta por ruido a los desprevenidos en 4,25 m. · *Guion `sigilo` (o `caida` /
  `equipo` ampliados)*.
- [x] **CA12** — Alertado, el combate es el de siempre: todos los guiones de combate existentes pasan sin debilitar
  ninguna comprobación. · *`pruebas.bat`*.
- [x] **CA13** — El tutorial se comporta igual que antes (sus enemigos con `sigilo = false`). · *Guiones `tutorial_*`
  en verde*.
- [ ] **CA14** — La cripta se ve y se juega bien desde la cámara: entrada clara desde el pasillo, columnas que no
  tapan al caballero de forma molesta y los dos esqueletos visibles en los tres zooms. · *Capturas
  (`arte/previews/sigilo/`) + Álvaro jugando*.
- [ ] **CA15** — Al detectar sale el «!» y suena `esqueleto_alerta` (una vez por grupo); el golpe furtivo se siente
  claramente más fuerte que uno normal. · *Guion `sigilo` (eventos de sonido y nodos) + Álvaro jugando*.
- [x] **CA16** — Sin fugas de memoria ni `ERROR` de Godot (el «!» y los temporizadores se liberan solos);
  `pruebas.bat` en verde. · *`pruebas.bat`*.

**Evidencia (2026-12-10):** CA1–CA11 y la parte medible de CA15, guion `sigilo` (38 comprobaciones, validado
rompiéndolo de cinco maneras); CA5, CA6 y CA8 también en `prueba_percepcion.gd`; CA12, CA13 y CA16, `pruebas.bat`
entero en verde (33 guiones). CA14: fotos en `arte/previews/sigilo/` (boca y espalda del quieto, tres zooms); falta
que Álvaro lo valide jugando, igual que la sensación del golpe furtivo (CA15).

## Pruebas

- **Unitaria nueva `pruebas/unitarias/prueba_percepcion.gd`:**
  - cono: dentro a 59°, fuera a 61°, fuera más allá del alcance;
  - oído: ruido 0 nunca se oye (ni a 0,1 m); radio 8 se oye a 4,24 m y no a 4,26 m; radio 12, igual a 6,25 m;
  - ruido del jugador: quieto, andar, guardia, trotar, rodar, aterrizar y correr dan 0, 0, 0, 8, 8, 8 y 12;
  - `ConductaVistazos`: fases y tiempos del ciclo, aviso solo antes de la alterna, reinicio del ciclo.
  - *Romper a propósito:* invertir el signo del coseno del cono; tratar ruido 0 como radio 0; poner el aviso también en
    la vuelta.
- **Guion nuevo `pruebas/guiones/sigilo.gd`** (demo): CA1–CA11 y CA15, por fases y con `Reiniciar` o reposicionando
  entre fases. Con `--capturas` saca las fotos de CA14 en `arte/previews/sigilo/`.
  - *Romper a propósito:* quitar el ×2 (falla CA3); quitar la propagación al grupo (CA4); ignorar la línea de visión
    (CA7); no guardar la orientación inicial (CA10); no filtrar por zona (CA9).
- **Existentes:** toda la batería (`pruebas.bat`), en especial combate, arena, arquero, tutorial y `memoria`.

## Riesgos

- **Guiones de combate que dependían de la detección por distancia** desde cualquier lado: hay que adaptarlos sin
  debilitarlos (ver «Impacto»).
- **`Enemigo` crece:** si pasa de ~600 líneas, se extrae el componente `Vigilancia` (ver «Decisiones»).
- **Los giros del vigía con el modelo en reposo** pueden verse rígidos (los pies no se mueven). Se acepta para la
  prueba; si a Álvaro no le convence, una tarea aparte para el gesto de girarse.
- **Equilibrio:** la bola de fuego furtiva (4 de daño desde lejos por la espalda) puede ser muy fuerte. Se observa
  jugando; `Percepcion` tiene el multiplicador como constante.
- **Rendimiento:** un rayo de línea de visión por enemigo desprevenido y paso de física, solo cuando el caballero está
  en su zona y dentro del cono y el alcance (el rayo va al final, tras las comprobaciones baratas). Despreciable con la
  cantidad de enemigos de la demo.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — creada (dos rondas de preguntas con Álvaro; ver «Decisiones»).
- 2026-12-10 — aprobada por Álvaro (lanzó `/game-implement`); en curso.
- 2026-12-10 — implementada (ver `PROGRESO.md`). Falta que Álvaro valide CA14 y CA15 jugando.
- 2026-12-10 — Álvaro ve escasa la respuesta del golpe furtivo: sonido más potente (+4 dB y más capas: golpe grave,
  crujido y «shing» metálico), sacudida 0,2, halo de crítico y retroceso de una posición (0,5 m) en la dirección del
  golpe. Guion `sigilo`: +2 comprobaciones (halo y retroceso), validadas rompiéndolas.
