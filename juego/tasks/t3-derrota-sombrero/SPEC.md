# La derrota del mago negro y el sombrero (final del tutorial de combate)

- **Tarea:** `t3-derrota-sombrero`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> El final de la pelea y del tutorial de combate: cae el mago, su sombrero da el equipo de mago y se abre la salida.
> Lee docs/niveles/tutorial_03_prompt.md, beats ⑨ y ⑩, §5.5, §5.6, §5.9 y §9; mira docs/niveles/tutorial_03_mapa.png.
> Fichas: equipo, objetos_y_oro, curacion_y_esperanza, memorial (por los clips arrodillarse, hurgar e incorporarse).
>
> Alcance:
> - La derrota con su tabla de fotogramas: cámara lenta, todos los esqueletos a la vez y sin esperanza, deslizarse al punto de caída, rayos, y el farolillo que se rompe: dos llamitas al caballero y la tercera a la pila, que se enciende.
> - Sombrero interactuable con BrilloUsable: arrodillarse, hurgar, incorporarse, panel t3_tunica; túnica y bastón obtenidos, no equipados. Comprueba que el menú de equipo los ofrece y que la coraza, la espada y el escudo siguen puestos.
> - Los dos sellos se apagan al cerrar el panel. Antes, bloqueo suave en la salida con t3_bloqueo_salida.
> - Indicadores mago_negro_vencido y sombrero_inspeccionado; recargar la escena en cada punto deja lo que toca.
> - El «Continuará…» solo salta con la salida abierta.
>
> Hecha cuando: venzo al mago, veo volver la llama a la pila, no puedo irme sin mirar el sombrero, me llevo la túnica y el bastón y salgo. Guiones t3_derrota, t3_sombrero (no se sale sin inspeccionarlo) y t3_recarga. GIF de la derrota.

Respuestas de Álvaro en el refinado:
- **Cámara en la caída:** «Cuando el mago recibe el último golpe, la cámara se centra en él, se hace zoom hasta el más cercano y
  empieza la secuencia de desintegración. Luego vuelve suavemente al caballero en modo zoom medio.»
- **Bloqueo suave:** aviso y empujón atrás (sin muro; el muro real es el sello).

## Resumen

Se cierra el combate del tramo 3. Con el último golpe, cámara lenta, zoom cercano sobre el mago y la desintegración que ya
existe (rayos, caída del sombrero). Se añade lo que falta: el farolillo se rompe y suelta tres llamitas (dos al caballero, una
a la pila, que se enciende), el sombrero se puede inspeccionar (da la túnica y el bastón, sin equiparlos), al cerrar el
panel se apagan los sellos y solo entonces salta «Continuará…». Dos indicadores en `EstadoJuego` hacen que recargar la
escena deje cada punto como toca.

## Experiencia de juego buscada

- **Clímax con peso:** el golpe final frena el tiempo, la cámara se acerca al mago y se ve cómo se deshace. Después, calma:
  la llama vuelve a la pila (el mundo reacciona a lo que has hecho), la barra se va, los braseros recuperan su naranja.
- **Un solo camino claro:** el sombrero brilla («lo que brilla se puede usar»), el aviso flotante dice qué hacer y los
  sellos siguen ardiendo hasta que lo miras. Si intentas irte, un aviso narrativo te devuelve («Algo arde todavía bajo el sombrero.»).
- **Recompensa que se promete, no se impone:** te llevas la túnica y el bastón pero sigues con coraza, espada y escudo.
  Cambiar de equipo es la siguiente lección; el menú (Start) ya los ofrece.
- Con mando y teclado igual: Y / E interactúa, y el resto va por guion del caballero.

## Alcance

- **Incluye:**
  - **Secuencia de derrota completa (⑨):** cámara lenta 0,3× durante 0,6 s reales con el último golpe; cámara de duelo → zoom
    cercano centrado en el mago; devolución suave al caballero en zoom normal; farolillo y tres llamitas; braseros a naranja;
    fin de la invulnerabilidad del caballero.
  - **Sombrero interactuable** (`Interactuable` + `BrilloUsable`) y el ritual de inspección (componente nuevo).
  - **Panel `t3_tunica`**, y los textos `t3_inspeccionar` y `t3_bloqueo_salida` (§9 del prompt).
  - **Túnica y bastón obtenidos**, no equipados.
  - **Los sellos** se apagan al cerrar el panel (1,2 s, de los extremos al centro); **bloqueo suave** antes.
  - **Indicadores** `mago_negro_vencido` y `sombrero_inspeccionado` y recarga coherente.
  - **«Continuará…»** (`FinProvisional`) solo con la salida abierta.
  - Guiones `t3_derrota`, `t3_sombrero`, `t3_recarga` y GIF de la derrota.
- **No incluye:** enseñar a cambiar de equipo, fijar o usar el bastón (siguiente parte); música; que el mago vuelva a aparecer;
  esqueletos que suelten esperanza en la derrota (no sortean, §5.5); el modelo del sombrero (`sombrero_caido_v1.glb` ya existe y no se edita);
  guardar los indicadores en disco (`EstadoJuego` es memoria de la sesión, como el resto).

## Diseño

### Secuencia de derrota (24 fps; el clip `derrota` y sus efectos ya existen en `MagoNegro.derrotar()`)

| Fotograma | Qué pasa | Estado |
|---|---|---|
| golpe final (0) | `mago.derrotado` → `CombateMagoNegro._al_derrotar()`: `mago_negro_vencido = true`; cámara lenta 0,3× 0,6 s reales (`Efectos.camara_lenta`); caballero invulnerable; proyectiles borrados; esqueletos desmoronados a la vez sin esperanza (`desmoronar_todos()`); cámara: se suelta el bloqueo «lejos», zoom **cercano** y enfoque al punto de caída (0,5 s) | parte nueva (cámara) + ya existe |
| 0–40 | el mago se desliza al punto de caída (2 m hacia el centro desde la esquina más cercana) | ya existe |
| 6, 14, 22, 32 | rayo y explosión sobre el cuerpo, cada vez mayores | ya existe |
| 54 | última explosión. **El farolillo se rompe** (destello, fragmentos de luz): 3 llamitas. Dos van al caballero (`LlamaEsperanza.volar_a`, 1,8 s, arcos distintos y 0,15 s de diferencia), la tercera **vuelve a la pila** (el nodo `LlamaPila` recorre el camino inverso al de `llama_al_farolillo`: de la mano del mago a la pila, recuperando su posición y escala) y la enciende (destello y luz) | **nuevo** |
| 54–66 | el sombrero, ya solo, cae desde 2,2 m | ya existe |
| 66 | golpe en el suelo: polvo y «pof» sordo | ya existe |
| 66–84 | los braseros vuelven a naranja, **bajos** (`BraserosCamara.pintar(false, …)`/`reiniciar()`); la barra de vida se ha ido 1 s después del golpe final (ya lo hace `BarraJefe`) | braseros **nuevo** |
| 84 | el cuerpo se cambia por `sombrero_caido_v1.glb` (mismo sitio y giro) → `MagoNegro.sombrero_caido`: el combate le pone `Interactuable` (`t3_inspeccionar`) y `BrilloUsable`; la cámara **vuelve al caballero en 1,5 s y zoom normal** (zoom libre otra vez); el caballero deja de ser invulnerable | **nuevo** |

- Esperanza: las dos llamitas valen 1 cada una (+2). La tercera, la de la pila, no da esperanza. La derrota **no sortea**: `derrotar()`
  pone al mago en `MUERTO` sin pasar por `Enemigo._morir()`; así que no se toca `SorteoEsperanza` ni el contador del seguro.
- **Los sellos siguen ardiendo** durante toda la secuencia: son lo único que aún obedece al mago.
- Durante la derrota el caballero conserva el control y puede andar; el aviso del sombrero no sale hasta el fotograma 84.

### Inspeccionar el sombrero

- Aviso flotante «{interactuar} Inspeccionar» (`t3_inspeccionar`) con `Interactuable` + `BrilloUsable`; con algo delante, Y interactúa en vez de curar.
- Ritual (componente nuevo `InspeccionSombrero`, patrón de `Memorial.usar()` sin túmulo ni fundido): toma el control, invulnerable,
  `menu_bloqueado`, guarda las armas si las llevaba fuera, anda a un puesto a 0,9 m del sombrero, se orienta hacia él, clip
  `arrodillarse` (1 s), `hurgar` (1,5 s, en ciclos de 1 s) e `incorporarse` (0,75 s) y sale el panel `t3_tunica` («Has obtenido la túnica y
  el bastón de mago.»). Al cerrarlo: `equipo.obtener(TUNICA)` y `obtener(BASTON)` (**no** `obtener_y_equipar`), las armas vuelven a como estaban,
  `sombrero_inspeccionado = true`, el sombrero se queda sin brillo ni interactuable y se devuelve el control.
- Las piezas se conceden al cerrar el panel (no antes): si algo se rompe a medias, no queda a medio dar.
- **Cuándo se obtienen:** con el panel visible ya se pueden ver en el menú tras cerrarlo; el panel dice «Has obtenido…» y es lo que lo anuncia.

### Salida

- **Al cerrar el panel:** los dos sellos se apagan en 1,2 s, de los extremos al centro, con un soplo (`SelloBrasas.apagar()` hoy funde por igual:
  se añade el modo «al centro»). Detrás del arco, luna y luciérnagas (ya está el haz de la salida; solo se enciende).
- **Bloqueo suave** (solo mientras `sombrero_inspeccionado` sea falso y el jefe esté vencido): en la línea z = 10,9, de x = 18 a x = 22, el aviso
  `t3_bloqueo_salida` («Algo arde todavía bajo el sombrero.», 3 s, sin repetirse antes de 3 s) y `Personaje.empujar()` hacia el sur 1 m. Sin muro:
  el muro real es el sello (z = 9,9).
- **«Continuará…»** (`FinProvisional`, línea z = 5): nuevo permiso opcional (`permitido: Callable` tipado, siempre verdadero por defecto); en
  `TramoCamara` es «el sello de salida no bloquea». Hoy el sello ya lo impide físicamente; la condición lo hace explícito y probable en un guion.

### Indicadores y recarga (`EstadoJuego`, a `false` en `reiniciar_partida()`)

- `mago_negro_vencido`: se pone a `true` al derrotarlo (en `_al_derrotar`, el primer fotograma).
- `sombrero_inspeccionado`: al cerrar el panel de la túnica.
- **Recargar la escena con la partida en memoria** (menú «Avanzar», «Continuará…» → demo y vuelta, guion):

| Indicadores | La cámara de la llama al cargar |
|---|---|
| ninguno | como hoy: el ritual y la pelea desde el principio |
| vencido, sin inspeccionar | sin mago ni esqueletos; pila encendida; braseros naranja; barra oculta; **sombrero en (20, 19,7)** con brillo e interactuable; sellos ardiendo; bloqueo suave activo |
| vencido e inspeccionado | sin mago ni esqueletos; sombrero en su sitio, sin brillo; sellos apagados; **túnica y bastón concedidos** de nuevo (el `Equipo` vive en el `Jugador`, no sobrevive a la escena); coraza, espada y escudo como estén |

- En la misma sesión (sin recargar), morir tras vencer: se reaparece en el memorial de K como siempre; la sala **no** vuelve a empezar
  (`_al_morir_caballero` ya ignora el estado `DERROTA`) y la cámara de la llama sigue como la dejó.

### Cámara (decisión de Álvaro)

- Con el último golpe: se suelta `forzar_lejos(ZONA)`, se fuerza el zoom `CERCA` (alto visible 6,5 m) y se enfoca el punto de caída (`enfocar(punto, 0,5)`). El duelo termina
  en ese momento (`terminar_duelo()`).
- En el fotograma 84: vuelve el encuadre al caballero (`volver_al_jugador(1.5)`) en zoom `NORMAL`; el zoom queda libre (la sala deja de forzar «lejos»).
- Si `CamaraIso` no tiene forma de fijar el nivel mientras dura la secuencia (el stick derecho cambia de nivel), se añade un bloqueo propio
  (`forzar_nivel(motivo, nivel)` o equivalente) y se documenta en `camara_y_fijado`.
- Ajustables: tiempos de enfoque (0,5 s) y de vuelta (1,5 s).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cámara lenta | 0,3× durante 0,6 s reales | sí | `CombateMagoNegro` (`@export`) |
| Enfoque / vuelta de cámara | 0,5 s / 1,5 s | sí | `CombateMagoNegro` |
| Llamitas al caballero | 2 × valor 1; vuelo 1,8 s; arcos 1,2 y 2,0 m; desfase 0,15 s | sí | `CombateMagoNegro` / `LlamaEsperanza.volar_a` |
| Llama a la pila | 1,8 s | sí | `CombateMagoNegro.llama_a_la_pila()` |
| Puesto del caballero ante el sombrero | 0,9 m | sí | `InspeccionSombrero` |
| Clips | `arrodillarse` 1 s, `hurgar` 1,5 s, `incorporarse` 0,75 s | sí | `InspeccionSombrero` (como `Memorial.t_*`) |
| Sombrero tras recargar | (20, 19,7) local | no | `MapaCamara.SOMBRERO_RECARGA` |
| Línea del bloqueo suave | z = 10,9, x de 18 a 22; paso atrás guionizado de 1,2 m (`paso_bloqueo`); aviso 3 s | sí | `MapaCamara.BLOQUEO_SALIDA_A/_B`, `DerrotaMago` |
| Apagado de los sellos | 1,2 s, de los extremos al centro | sí | `SelloBrasas`, `CombateMagoNegro` |

### Casos límite

- **Muere el caballero** mientras cae el mago: no puede, es invulnerable hasta el fotograma 84; después no hay enemigos ni proyectiles. Si cae al vacío (foso), reaparece en K y la sala se queda como estaba.
- **Pausa o menú de equipo abierto** durante la secuencia: `MagoNegro.derrotar()` y los clips ya se congelan con la pausa; la cámara lenta usa el reloj real y la rampa de la escala, ya protegida por `Efectos`.
- **El jugador interactúa antes del fotograma 84:** no hay sombrero interactuable aún; el aviso no sale.
- **Inspección interrumpida** (pausa, desvanecimiento): el componente guarda `en_ritual` y no se puede relanzar; nada se concede hasta cerrar el panel.
- **Armas:** igual que el memorial: si estaban fuera, vuelven a sacarse (no en zona poblada); si estaban guardadas, siguen guardadas.
- **«Reiniciar»** (pausa o R): los dos indicadores a `false`; `Equipo` se rehace como hoy (solo coraza en el tutorial).
- **Muestra del mago** (`muestra_mago_negro.tscn`): sigue como está (sombrero sin interacción); el interactuable lo pone el combate, no `MagoNegro`.
- **Avanzar a «camara»** con los indicadores activos: manda lo de la tabla de recarga.
- **Demo:** al pasar a la demo (`FinProvisional`) no cambia nada: ya empieza con todo el equipo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cámara en la caída | Zoom cercano centrado en el mago desde el último golpe; vuelta suave al caballero en zoom normal | Mantener el duelo ×1,35 (propuesta de Claude): Álvaro prefiere más cercanía y dramatismo | Álvaro |
| Bloqueo suave | Aviso y empujón atrás de 1 m | Solo aviso: se queda sin respuesta física antes del sello | Álvaro |
| Farolillo | Dos llamitas al caballero, la tercera a la pila (pendiente de visto bueno en §11 del prompt; la petición lo confirma) | Las tres al caballero | Álvaro |
| Esperanza de la derrota | 2 llamitas de valor 1 (+2), sin sorteo | Llamitas grandes de valor 3 y sorteo seguro: el mago no pasa por `_morir()` y el tutorial no necesita más | Claude |
| Equipo tras recargar | Conceder túnica y bastón al cargar si `sombrero_inspeccionado` | Mover `Equipo.obtenidas` a `EstadoJuego`: cambio grande sin otra necesidad | Claude |
| Ritual del sombrero | Componente nuevo `InspeccionSombrero` con el patrón del memorial | Reutilizar `Memorial` (túmulo, fundido, punto de reaparición: no aplica) | Claude |
| Dónde se pone `mago_negro_vencido` | En el primer fotograma de la derrota | Al terminar la caída: una recarga a media caída lo perdería | Claude |
| Cuándo se conceden las piezas | Al cerrar el panel | Al hurgar: queda a medias si se interrumpe | Claude |

## Impacto en lo existente

- **`jefe_mago_negro.md`** dice «Lo demás (…) llega con `t3-derrota-sombrero`: hasta entonces la sala queda cerrada (Reiniciar)»: deja de valer. Se actualiza.
- **`CombateMagoNegro._al_derrotar()`** llama hoy a `camara.terminar_duelo()` sin más y `jugador.invulnerable_guion = true` nunca se baja: se corrigen. Archivo de 477 líneas, a punto de pasar de 600 con lo nuevo: **la derrota va a un componente nuevo** (`FinMagoNegro` o `DerrotaMago`, hijo de `CombateMagoNegro`) y el combate solo le pasa el control.
- **Guiones que dan por buena la sala cerrada:** `t3_muerte_jefe`, `t3_fase4`, `t3_pelea`, `t3_recorrido`, `t2_foso_devolver`, `tutorial_memorial` comprueban `Estado.DERROTA` o recorren la sala: se revisan (la lista exacta, por `grep` de `DERROTA` y `FinProvisional` en `juego/pruebas/`).
- **`FinProvisional`** gana un permiso opcional: sin tocar `puerta`, que sigue como está.
- **`SelloBrasas.apagar()`** gana un modo «de los extremos al centro» sin cambiar el actual.
- **`CamaraIso`**: puede necesitar un forzado de nivel de zoom (ver «Cámara»).
- Sin conflicto con otras tareas abiertas: `t3-fases-vuelo` y `t3-ritual-fase1` están `implementada`; `t2-atmosfera` y `t2-sala-foso` tienen rama, pero no tocan la cámara de la llama.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/combate_mago_negro.gd` | `_al_derrotar()` delega en el componente; `_reiniciar_todo()` y `_buscar()` respetan `mago_negro_vencido`; `_al_morir_caballero` ya ignora `DERROTA` |
| `juego/scripts/escenario/derrota_mago.gd` (nuevo) | La secuencia de ⑨: cámara, farolillo, llamitas, pila, braseros, sombrero interactuable, bloqueo suave, sellos, indicadores |
| `juego/scripts/escenario/inspeccion_sombrero.gd` (nuevo) | El ritual de inspección (clips, panel, obtener, devolver el control) |
| `juego/scripts/escenario/tramo_camara.gd` | `fin.permitido`; el estado inicial según los indicadores (tabla de recarga) |
| `juego/scripts/escenario/fin_provisional.gd` | `permitido: Callable` |
| `juego/scripts/escenario/sello_brasas.gd` | `apagar_al_centro(segundos)` o parámetro |
| `juego/scripts/escenario/camara_iso.gd` | Forzar nivel de zoom durante la secuencia, si hace falta |
| `juego/scripts/escenario/mapa_camara.gd` | `SOMBRERO_RECARGA`, `BLOQUEO_SALIDA_A/B` |
| `juego/scripts/escenario/braseros_camara.gd` | Volver a naranja desde fuera del reinicio (si `pintar(false, …)` no basta) |
| `juego/scripts/nucleo/estado_juego.gd` | `mago_negro_vencido`, `sombrero_inspeccionado` y su reinicio |
| `juego/datos/textos.csv` | `t3_inspeccionar`, `t3_tunica`, `t3_bloqueo_salida` (textos exactos del §9 del prompt) |
| `juego/pruebas/guiones/t3_derrota.gd`, `t3_sombrero.gd`, `t3_recarga.gd` (nuevos) y `cobertura.txt` | Los tres guiones y su cobertura |
| `juego/pruebas/guiones/t3_muerte_jefe.gd`, `t3_fase4.gd`, `t3_pelea.gd`… | Se adaptan si dependían de la sala cerrada |
| `ia/conocimiento/…` | Ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:**
  - Mecánicas: `jefe_mago_negro.md`, `equipo.md`, `objetos_y_oro.md`, `curacion_y_esperanza.md`, `memorial.md`, `camara_y_fijado.md`.
  - Estructura: `escenario_tramos.md` (`CombateMagoNegro`, `TramoCamara`), `escenario_objetos.md` (`Interactuable`, `BrilloUsable`, `LlamaEsperanza`, `SelloBrasas`, `Memorial`), `personajes.md` (`MagoNegro`), `escenario_niveles.md` (`CamaraIso`), `nucleo.md` (`EstadoJuego`, `Efectos`), `pruebas.md`.
  - Prompt de nivel: `docs/niveles/tutorial_03_prompt.md` §4 ⑨–⑩, §5.5, §5.6, §5.9, §9. Mapa: `docs/niveles/tutorial_03_mapa.png`.
  - Código por tramos: `combate_mago_negro.gd` (`_al_derrotar`, `punto_de_caida`, `llama_al_farolillo`, `_crear_farolillo`, `_reiniciar_todo`), `mago_negro.gd` (`derrotar`, `_efecto_derrota`, `_cambiar_por_sombrero`), `memorial.gd` (`usar`), `camara_iso.gd` (`enfocar`, `volver_al_jugador`, `forzar_lejos`), `lacayos_mago.gd` (`desmoronar_todos`), `fin_provisional.gd`, `sello_brasas.gd` (`apagar`).
- **Actualizar o crear al terminar:**
  - `jefe_mago_negro.md`: la derrota completa, el sombrero, la recarga y la tabla de pruebas; quita la frase «la sala queda cerrada».
  - `equipo.md`: túnica y bastón se obtienen en la cámara de la llama sin equiparse.
  - `objetos_y_oro.md`: el sombrero como interactuable. `curacion_y_esperanza.md`: las 2 + 1 llamitas del farolillo (sin sorteo).
  - `memorial.md`: nota de «relacionadas» (el ritual de inspección usa el mismo patrón).
  - `camara_y_fijado.md`: la secuencia de zoom cercano y vuelta (y el forzado de nivel si se añade). `mundo_continuo.md`: «Continuará…» solo con la salida abierta.
  - Estructura: `escenario_tramos.md` y `escenario_objetos.md` (archivos nuevos), `nucleo.md` (indicadores), `pruebas.md` (guiones) y los índices que citen los términos «sombrero», «inspeccionar», «derrota». `prueba_conocimiento` exige que cada archivo nuevo esté en su ficha.
  - Prompt de nivel `docs/niveles/tutorial_03_prompt.md`: §11, pasar el farolillo a decidido y anotar la cámara de la caída.
- **Corregido durante el refinado:** nada (las fichas encajan con el código).

## Arte y sonido

- **Arte:** ninguno nuevo. `sombrero_caido_v1.glb` y los clips `arrodillarse`, `hurgar`, `incorporarse` ya existen. Fragmentos del farolillo y destello con
  partículas y mallas de `Efectos` (sin descargar nada). Las llamitas, las del tutorial (`LlamaEsperanza`).
- **Sonido:** reutilizar los existentes; el soplo de los sellos y el «tintineo» de la llama de la pila son los más parecidos que haya en el catálogo (`Sonidos`).
  Si no hay uno adecuado, se anota en «Preguntas abiertas» de `PROGRESO.md`: no se descarga ni se genera audio nuevo sin avisar.

## Plan de implementación

1. **Textos e indicadores:** `textos.csv` (tres claves) y `EstadoJuego` (dos indicadores y su reinicio). Prueba unitaria de `prueba_estado_juego` ampliada.
2. **Cámara y cámara lenta:** `_al_derrotar()` delega en `DerrotaMago`; zoom cercano y enfoque; cámara lenta; vuelta suave al caballero en el 84; invulnerabilidad hasta el 84.
3. **Farolillo, llamitas y pila:** fotograma 54 de la derrota; braseros a naranja.
4. **Sombrero interactuable y `InspeccionSombrero`:** `Interactuable` + `BrilloUsable`, ritual con clips y panel `t3_tunica`, `equipo.obtener`.
5. **Sellos, bloqueo suave y salida:** `SelloBrasas.apagar_al_centro`, `FinProvisional.permitido`, línea del bloqueo.
6. **Recarga:** `TramoCamara` y `CombateMagoNegro` montan la sala según los indicadores (tabla de recarga) y vuelven a conceder túnica y bastón.
7. **Guiones:** `t3_derrota`, `t3_sombrero`, `t3_recarga`; adaptar los guiones que dependían de la sala cerrada; `cobertura.txt`. Validar cada guion **rompiendo el código a propósito**.
8. **GIF de la derrota** (cámara lenta, zoom, farolillo, vuelta de la llama y sombrero) con el procedimiento que usaron `t3-ritual-fase1` y `t3-fases-vuelo`.
9. **Actualizar el conocimiento** (fichas e índices de «Conocimiento») y pasar `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Con el último golpe, el tiempo va a 0,3× durante 0,6 s reales, el caballero deja de poder ser herido, los proyectiles se borran y los nueve esqueletos se desmoronan a la vez **sin soltar esperanza** · *guion `t3_derrota`* (escala de tiempo, estados, ninguna `LlamaEsperanza` nacida de los esqueletos)
- [x] **CA2** — La cámara se centra en el mago, pasa a zoom `CERCA` y, en el fotograma 84, vuelve al caballero en zoom `NORMAL` con el zoom libre · *guion `t3_derrota`* (`nivel`, `peso_enfoque`) y *GIF*
- [x] **CA3** — Rayos y explosiones en 6, 14, 22 y 32, última en 54, golpe del sombrero en 66 y cambio por el sombrero en 84 · *guion `t3_derrota`* (cronometra con tolerancia de ±2 fotogramas)
- [x] **CA4** — En el 54 nacen tres llamitas: dos llegan al caballero (+2 de esperanza en ≈ 1,8 s) y la tercera vuelve a la pila, que se enciende (la llama visible, en su posición y escala) · *guion `t3_derrota`* y *GIF*
- [x] **CA5** — Tras la derrota: braseros naranja, barra de vida oculta 1 s después, **sellos ardiendo** · *guion `t3_derrota`*
- [x] **CA6** — El sombrero solo es interactuable desde el fotograma 84; tiene `BrilloUsable` y su aviso usa `t3_inspeccionar` · *guion `t3_sombrero`*
- [x] **CA7** — Intentar salir sin inspeccionar: en z < 10,9 (x de 18 a 22) sale `t3_bloqueo_salida`, el caballero retrocede ≈ 1 m, el aviso no se repite antes de 3 s y no se llega a «Continuará…» (el sello bloquea y `FinProvisional.permitido` da falso) · *guion `t3_sombrero`*
- [x] **CA8** — Inspeccionar reproduce `arrodillarse`, `hurgar` e `incorporarse`, muestra el panel con el texto `t3_tunica` y, al cerrarlo, `equipo.tiene(TUNICA)` y `tiene(BASTON)`; **siguen puestos** coraza, espada y escudo; el menú de equipo ofrece túnica y bastón (y el bastón solo con túnica, como siempre) · *guion `t3_sombrero`* (`equipo.equipada(...)`, opciones del menú)
- [x] **CA9** — Al cerrar el panel se apagan los dos sellos en ≈ 1,2 s, `sombrero_inspeccionado` es verdadero, el sombrero queda sin brillo y sin aviso, y desaparece el bloqueo suave · *guion `t3_sombrero`*
- [x] **CA10** — «Continuará…» salta solo con la salida abierta (línea z = 5) y conserva esperanza y oro · *guion `t3_sombrero`* (antes de inspeccionar no salta; después, sí)
- [x] **CA11** — `mago_negro_vencido` se pone al derrotarlo y `sombrero_inspeccionado` al cerrar el panel; ambos a `false` con `reiniciar_partida()` · *prueba unitaria `prueba_estado_juego`*
- [x] **CA12** — Recargar con (vencido, sin inspeccionar): sombrero en (20, 19,7) interactuable, sin mago ni esqueletos, pila encendida, sellos ardiendo. Recargar con (vencido, inspeccionado): sombrero sin brillo, sellos apagados, túnica y bastón concedidos. Sin indicadores: pelea normal · *guion `t3_recarga`*
- [x] **CA13** — Morir tras vencer no reinicia la sala: se reaparece en K y, al volver, el estado es el que tocaba · *guion `t3_recarga`*
- [x] **CA14** — Ningún `ERROR` de Godot ni fuga de memoria; los guiones que dependían de la sala cerrada siguen en verde · *`pruebas.bat cambios`* (y `pruebas.bat` completa al fusionar)
- [ ] **CA15** — «Venzo al mago, veo volver la llama a la pila, no puedo irme sin mirar el sombrero, me llevo la túnica y el bastón y salgo» · *lo valida Álvaro jugando* (con el GIF)

## Pruebas

- **Unitaria:** `prueba_estado_juego` (CA11).
- **Guiones nuevos:** `t3_derrota` (CA1–CA5), `t3_sombrero` (CA6–CA10), `t3_recarga` (CA12–CA13). Se prueban con el piloto y la escena del tutorial en el avance «camara» ya existente
  (`NivelTutorial.AVANCES`), forzando `mago.vida` a 1 como hacen `t3_muerte_jefe` y `t3_fase4`.
- **Romper a propósito** para validarlos: quitar `mago_negro_vencido = true`; no llamar a `volver_al_jugador`; que la tercera llamita no vuelva a la pila; no poner `BrilloUsable`; conceder con `obtener_y_equipar` en vez de `obtener`; quitar la condición `permitido` y el sello; no reponer el equipo al recargar. Cada uno tiene que hacer fallar su guion.
- Con las claves nuevas de `textos.csv` se comprueba que `tr()` devuelve el texto y no la clave.

## Riesgos

- **`CombateMagoNegro` (477 líneas)** pasaría de 600 con la derrota: por eso va a un componente. Si aun así crece, se reparte.
- **Cámara:** el zoom `CERCA` sobre el mago a 2,2 m de altura puede dejar al caballero fuera de plano; es lo que pide Álvaro y se vuelve a él en el 84. Si la vuelta se nota brusca, se alarga.
- **Recarga con sombrero «teletransportado»:** tras recargar, el sombrero está en (20, 19,7), no donde cayó. Si la caída fue en una esquina, el jugador lo verá en otro sitio: es lo que fija el prompt (§5.9) y se acepta.
- **Guiones antiguos** que asumen la sala cerrada o el combate sin fin pueden fallar: se localizan por `grep` y se adaptan, no se desactivan.
- **Audio:** puede no haber un buen «soplo» en el catálogo; se reutiliza el más cercano y se avisa.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valores por defecto aceptados: cámara lenta 0,3× × 0,6 s, enfoque 0,5 s, vuelta 1,5 s, 2 llamitas de valor 1.

## Historial

- 2026-12-20 — creada. Cámara de la caída y bloqueo suave decididos por Álvaro.
- 2026-12-20 — aprobada por Álvaro.
- 2026-12-20 — implementada. Desviaciones respecto al texto del SPEC (detalle en `PROGRESO.md`): (1) el «empujón» del bloqueo suave es un paso atrás guionizado de 1,2 m, porque un empuje físico se suma a la marcha y no devolvía a quien mantiene el stick al norte; (2) en la recarga con el jefe vencido solo arde la salida: la entrada queda abierta (y se abre al morir tras vencer), porque con ella cerrada no se podría volver al sombrero desde el memorial de K; (3) los braseros vuelven a naranja en el fotograma 84, con 1 s de fundido. Pendiente: CA15, «lo valida Álvaro jugando» (GIF: `recursos/derrota.gif`). Los guiones `tutorial_ruinas` y `tutorial_memorial` apagan ahora el combate del jefe para probar el «Continuará…» del tramo 3.
