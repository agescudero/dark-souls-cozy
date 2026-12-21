# El cristal de la pila (final de la pelea del mago negro)

- **Tarea:** `t3-cristal-pila`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Cambia el final de la pelea del mago negro: los sellos ya no se apagan al mirar el sombrero, sino al romper con magia el
> cristal que resurge en la pila. Lee docs/niveles/tutorial_04_prompt.md, beats ①, ② y ③, §5.4, §5.7 y §9; mira
> docs/niveles/tutorial_04_camara.png. Para lo que ya existe, docs/niveles/tutorial_03_prompt.md ⑨ y ⑩. [...]
>
> Alcance: fotograma 54 (resurge el `CristalDrazgo` en lugar de la llama blanca; luz, resplandor y motas a cobalto; zumbido);
> al cerrar el panel del sombrero ya no se apagan los sellos y sale `t4_atuendo`; el cristal (antes del sombrero: bloqueo,
> giro y cámara al sombrero; después: `t4_cristal_examinar` / `t4_cristal_acero`; la bola lo rompe y la onda apaga los
> sellos); bloqueos suaves en z = 10,9 y z = 25,7 con las tres conductas de ③; pista de 30 s parada sobre un
> `ConjuntoArcano`; primer fuego con el clip `mirar_baston`; indicadores de §5.7 y recarga; punto «tras el mago» en
> `NivelTutorial.AVANCES`.
>
> Hecha cuando: venzo al mago, resurge el cristal, no salgo sin mirar el sombrero; con la espada no le hago nada; me pongo la
> túnica, le disparo y caen los dos sellos; si me quedo parado, a los 30 s me sale la pista que toca. Actualiza `t3_sombrero`
> y `t3_recarga`, y añade `t4_cristal_pila`. GIF del estallido y la onda.

Referencia visual: [`recursos/tutorial_04_camara.png`](recursos/tutorial_04_camara.png) (hoja 1/2, coordenadas del tramo 3).
Se ve la cámara de la llama tras la derrota: el cristal sobre la pila en (20, 16,5), el sombrero cerca de (16, 25), los
bloqueos suaves (líneas rojas discontinuas) en z = 10,9 y z = 25,7 de x = 18 a 22, los sellos de brasas en z = 9,9 y
z = 26,3, y a la derecha el puente y el oratorio arcanos (otra tarea).

## Resumen

La salida de la cámara de la llama deja de abrirse al inspeccionar el sombrero. En su lugar, en el fotograma 54 de la derrota
resurge sobre la pila un cristal drazgo (cobalto) que la espada no daña y que solo rompe la bola del bastón. El jugador
tiene que ir al sombrero (túnica y bastón), cambiar de atuendo (cruceta), y disparar al cristal; al estallar, una onda
cobalto corre por el suelo y apaga los dos sellos. Es el primer uso, en una sala segura, de «el acero no sirve contra la magia».
Incluye también el gesto del primer disparo de la partida (`mirar_baston`).

## Experiencia de juego buscada

- Sin texto largo, el jugador entiende que **el cristal le retiene**, que **el acero no sirve** y que **la túnica sí**.
- Sala segura (valle tras el pico del jefe): nada hiere al caballero; la tensión baja y sube la curiosidad.
- El cristal es cobalto (magia drazgo), grande para su sitio (×1,25) y zumba; la pila, antes blanca (esperanza), ahora es
  cobalto: la esperanza despierta la magia vieja del templo.
- El estallido es **suave**: tintineo cristalino y un soplo; sin explosión ni temblor de cámara. La onda de luz que corre
  por el suelo apaga los sellos, uno tras otro, como si el cristal los sostuviera.
- El primer disparo con el bastón se siente como un descubrimiento: el caballero se lleva el bastón ante el yelmo, el
  cristal se enciende y dispara.

## Alcance

- **Incluye:**
  1. El cristal de la pila: aparición en el fotograma 54, aspecto cobalto de la pila, zumbido, interacción, golpes y rotura.
  2. La onda y la apertura de los sellos (salida primero).
  3. `t4_atuendo` al cerrar el panel del sombrero (los sellos ya no se tocan).
  4. Los dos bloqueos suaves (z = 10,9 y z = 25,7) con las tres conductas de ③; la vuelta de cámara al sombrero.
  5. La pista de 30 s (`t4_atuendo` o `t4_fijar`).
  6. El gesto del primer fuego (`EstadoJuego.primer_fuego_visto`).
  7. Indicadores de §5.7 que tocan a esta tarea (`cristal_pila_roto`, `primer_fuego_visto`), recarga coherente, punto
     «tras el mago» en `NivelTutorial.AVANCES`.
  8. Textos nuevos y actualización de `t3_sombrero`, `t3_recarga` y la prueba nueva `t4_cristal_pila`. GIF del estallido y la onda.
- **No incluye (y por qué):**
  - `ConjuntoArcano`, el puente, el oratorio y el zumbido arcano: tarea `vista-arcana` (aún no está). Aquí solo se deja el
    **gancho** de la pista (ver «Diseño», pista).
  - Los cristales de la sala del sello, `HiloLuz`, la puerta grande (tarea `t4-sala-sello`).
  - El indicador `vista_arcana_vista`, `cristal_sello_*_roto`, `puerta_sello_abierta`, `panoramica_vista` y los puntos
    «sala del sello» y «mirador» de `AVANCES` (cada uno llega con su tarea).
  - Modelo definitivo del cristal (`kit-drazgo-sello`): se usa el provisional actual.
  - El zumbido arcano en (28,5, 18): es de la vista arcana.

## Diseño

### 1. El cristal resurge (fotograma 54, ①)
- `DerrotaMago._romper_farolillo` sigue lanzando las dos llamitas al caballero. La tercera **ya no enciende la llama blanca**:
  `CombateMagoNegro.llama_a_la_pila` vuela la llamita (como hoy, 1,8 s, con su onda y chispas al llegar) y, **al llegar**, hace
  resurgir un `CristalDrazgo` (escena `escenas/cristal_drazgo.tscn`, hijo del combate, en `MapaCamara.PILA` = (20, 16,5)).
  - ×1,25, `altura_centro` 1,3 m, `interactuable` con `texto_clave` `t4_examinar`, `alcance_fijado` 12 m, `periodo_pulso` 2,0 s,
    giro 20°/s (ya lo hace `CristalDrazgo`).
  - **Surge en 1,2 s:** sube desde dentro de la pila (0,8 m de alto) hasta su altura de centro, con la escala creciendo de
    ×0,2 a ×1,25. Interacción, golpe y fijado **activos desde que acaba de subir**.
  - La llama blanca (`_llama_pila`) no vuelve a encenderse tras la derrota. Antes de la derrota (ritual y pelea) todo
    sigue igual: la pila arde blanca y el mago la apaga con el hilo.
- `LuzPila`, `ResplandorPila` y `MotasPila` (en `AtmosferaCamara`) **pasan a cobalto** con una transición de 1,2 s, y laten con el
  cristal (periodo del cristal). Método nuevo `AtmosferaCamara.pila_cobalto(segundos)`; `pila_apagada(segundos)` para cuando
  se rompe (apaga las tres, «la pila se queda vacía y a oscuras»). Colores en `MapaCamaraAtmosfera` (`COLOR_PILA_COBALTO`,
  derivado de #2A55FF y #8FB0FF; **nada blanco**).
- **Zumbido del cristal:** ya lo emite `CristalDrazgo` (10 m, +3 dB al fijarlo). Empieza al terminar de resurgir; nunca antes
  de la derrota.

### 2. Al cerrar el panel del sombrero (②)
- `DerrotaMago._al_cerrar_panel` **ya no apaga los sellos** ni emite `sellos_apagados`. Hace: quitar el bloqueo de «sin sombrero»
  (la conducta pasa a «sombrero hecho, cristal entero»), y mostrar el aviso fijo `t4_atuendo` («{atuendo} Cambiar de atuendo»).
- El aviso `t4_atuendo` se queda **hasta el primer cambio de atuendo** (`Jugador.atuendo_cambiado`). Si otro aviso lo tapa
  (el bloqueo, `t4_cristal_acero`…), se recupera al desaparecer el otro (patrón de `aviso_visible()` que ya usan los tutoriales).
  Cuenta el primer cambio **de esta partida** en la cámara: una variable local del director (no en `EstadoJuego`: las cuentas
  de pistas no se guardan, §5.7).
- La túnica y el bastón se **obtienen** (como hoy), no se equipan: el jugador tiene que cambiar con la cruceta
  (tarea `atuendo-rapido`, ya en `main`).

### 3. El cristal se resiste (③)
Un nuevo director, `CristalPila` (Node, hijo de `DerrotaMago`; ver «Archivos»), gobierna al cristal:

| Situación | Examinar (`Interactuable`) | Golpe de espada (cualquier golpe cuerpo a cuerpo, también el de caída) |
|---|---|---|
| **Antes del sombrero** (`not sombrero_inspeccionado`) | Giro-y-cámara (abajo) | Giro-y-cámara (abajo), además del rebote que ya hace `CristalDrazgo` |
| **Después del sombrero, cristal entero** | Mensaje narrativo `t4_cristal_examinar` | Rebote con chispas cobalto (ya lo hace) y aviso `t4_cristal_acero`, máx. 1 vez cada 4 s |
| **Cristal roto** | (ya no existe) | — |

- **Giro-y-cámara** (antes del sombrero): mensaje narrativo `t3_bloqueo_salida`; el caballero se gira hacia el sombrero (0,4 s);
  la cámara va al sombrero y vuelve (`CamaraIso.enfocar`: 0,6 s ida, 1,0 s quieta, 0,6 s vuelta), y durante todo el momento el
  jugador **no tiene control** (`guion`; patrón de `_paso_atras`, que ya quita y devuelve el control). Si se repite antes de 6 s
  desde el inicio de la anterior, **solo sale el mensaje**.
- Si el caballero está en el ritual del sombrero (`inspeccion.en_ritual`) o sin control, se ignora.
- **Con una bola del bastón estalla** (impacto o explosión, ya implementado en `CristalDrazgo.recibir_golpe` / `romper`):
  - fogonazo cobalto 0,25 s, pausa de golpe 0,1 s, esquirlas 0,8 s, sin restos, tintineo y soplo (ya hecho en `romper`).
  - **La onda** (nueva): un anillo de luz cobalto nace en la pila y corre por el suelo a **8 m/s** (`OndaCristal`, Node3D visual
    sin colisión). Cada sello **se apaga cuando le toca la onda** con `apagar_al_centro(1,2)`: primero el de salida
    (z = 9,9, a ≈ 6,6 m de la pila: ≈ 0,8 s) y luego el de entrada (z = 26,3, ≈ 9,8 m: ≈ 1,2 s). El desfase real sale de la
    geometría (≈ 0,4 s); **corrijo `§7` («0,5 s»)** en el documento de diseño en el mismo cambio.
  - Se enciende el haz de luna de la salida (ya existe), `AtmosferaCamara.pila_apagada(0.8)`, `EstadoJuego.cristal_pila_roto = true`.
  - Cuando el de salida acaba de apagarse se emite `sellos_apagados` (lo usa el piloto; la salida ya está abierta).
- **Orden de eventos con el cristal roto antes de acabar de resurgir:** no se puede (no es golpeable ni fijable hasta que acaba de subir).

### 4. Bloqueos suaves (③)
Los dos bloqueos son líneas de x = 18 a 22: salida z = 10,9 (`MapaCamara.BLOQUEO_SALIDA_*`, ya existe) y entrada z = 25,7
(`BLOQUEO_ENTRADA_*`, nueva). Los lleva un componente `BloqueosCamara` (se saca de `DerrotaMago._physics_process` y `_paso_atras`,
que dejan de tenerlos). Misma geometría que hoy: franja de 1,5 m junto a la línea **por el lado de la sala**, y el paso atrás
guionizado de 1,2 m (no es un empuje físico: ver `t3-derrota-sombrero`).

| Estado | Conducta |
|---|---|
| Antes del sombrero (`mago_negro_vencido` y no `sombrero_inspeccionado`) | Aviso `t3_bloqueo_salida` 3 s (mínimo entre dos) y paso atrás (lo de hoy, ahora **en las dos líneas**) |
| Sombrero hecho y cristal entero | Paso atrás **sin texto**. El cristal late dos veces más fuerte (`CristalDrazgo.intensificar()` un par de latidos y vuelve a normal; **método nuevo `latir_fuerte(veces)`** si hace falta) y el zumbido crece (+3 dB, el mismo que al fijarlo, ≈ 1 s). Como mucho una vez cada 5 s |
| Cristal roto | Desactivado |

- Solo actúa si el jugador está vivo y con control, y no está en el ritual del sombrero.
- **El sello de entrada y el bloqueo de entrada se complementan:** el sello de entrada arde en el duelo (se cierra tras la
  cinemática); al morir tras vencer se abre (como hoy, `al_morir_caballero`), y en la recarga con el cristal entero queda
  **abierto** (así se puede volver desde el memorial de K); el bloqueo de z = 25,7 solo impide **salir** por ahí (franja por el lado de la sala).

### 5. Pista de 30 s (③)
- Cuenta de **30 s desde que se cierra el panel del sombrero** (también se empieza a contar al cruzar el umbral z = 25 si se ha
  recargado con el sombrero ya hecho y el cristal entero: las cuentas no se guardan).
- **Solo avanza con el caballero dentro de la cámara** (la forma «cámara» de `MapaCamara`, sin el pasillo ni la escalinata) **y**
  sin pisar un `ConjuntoArcano`. El segundo criterio es un **gancho**: el director pregunta a los nodos del grupo `&"arcanos"`
  con el método `pisa(jugador: Node3D) -> bool`; si el grupo está vacío (hoy no existe `ConjuntoArcano`) no para nunca.
  `vista-arcana` solo tendrá que implementar `pisa()` en su clase. La prueba lo cubre con un nodo falso en el grupo.
- Al llegar a 30 s, si el cristal sigue entero, **una sola vez**:
  - si nunca ha cambiado de atuendo → vuelve a salir `t4_atuendo` (se vuelve a mostrar con prioridad, aunque otro aviso lo tapara);
  - si ya lo ha hecho → `t4_fijar` («Puedes fijar objetivos con {fijar}.») durante 8 s.
- Si el jugador cambia de atuendo antes de los 30 s, la cuenta sigue (a los 30 s sale `t4_fijar`, porque ya cambió).
- Si el cristal se rompe antes, se cancela.

### 6. Primer fuego (③)
- **Primera vez en la partida** que el caballero lanza una bola con el bastón (`EstadoJuego.primer_fuego_visto` es falso y
  tiene maná): en lugar de soltarla de inmediato, reproduce el clip `mirar_baston` (22 fotogramas a 24 fps ≈ 0,92 s; la spec
  de `clip-mirar-baston` y `docs/hechicero.md` §74) **sin que el jugador se mueva** (estado propio dentro de `LANZAR`):
  - **Fotograma 8:** el cristal del bastón (`AparienciaJugador.cristal`, `baston_cristal`) **se enciende** (emisión y una luz
    pequeña del color de la bola; se apaga 0,4 s después de soltar). El motor lee el número desde una constante
    `PrimerFuego.FOTOGRAMA_ENCENDIDO = 8` (el mismo del script de Blender, `F_MIRAR_BASTON`).
  - El clip acaba en la pose «recoge» de `lanzar` (su fotograma 6): al terminar se continúa con `lanzar` desde ahí y la bola sale
    en el fotograma 9 (≈ 0,1 s después), **como siempre** (maná, puntería, fijado y velocidad no cambian).
  - Marca `primer_fuego_visto = true` **al empezar el gesto** (así si lo interrumpe una cinemática, no se repite).
- **Con maná 0**, sin gesto: chisporroteo, como hoy (no cuenta como primer fuego).
- Es **de toda la partida** (la demo también): `EstadoJuego` se pone a cero en `reiniciar_partida()`; no se guarda al cerrar el juego.
  Los guiones de pruebas que disparan fijan `primer_fuego_visto = true` salvo `t4_cristal_pila` y la prueba del gesto, para no
  alargar sus tiempos.
- El gesto **no es cancelable** (dura 0,9 s). En la demo, con enemigos, es un riesgo menor: pasa una vez por partida.
- Sin armas guardadas ni escudo en alto: si tiene el escudo en alto o la guardia, no se puede lanzar (como hoy).

### 7. Estado, recarga y `AVANCES` (§5.7)
- `EstadoJuego` gana `cristal_pila_roto` y `primer_fuego_visto`, ambos a falso en `reiniciar_partida()` (y en `restaurar()` si
  la partida se serializa; ver ficha de `EstadoJuego` en `nucleo`).
- **`DerrotaMago.al_recargar()`** monta la sala según los indicadores (todos con `mago_negro_vencido`):

| `sombrero_inspeccionado` | `cristal_pila_roto` | Sala |
|---|---|---|
| no | no | Sombrero con aviso y brillo; cristal flotando (ya surgido, sin la animación) y pila cobalto; sello de salida ardiendo y el de entrada abierto; bloqueos «antes del sombrero» |
| sí | no | Sin sombrero a la vista (ya inspeccionado); túnica y bastón concedidos; cristal flotando; sello de salida ardiendo y entrada abierta; bloqueos «sombrero hecho, cristal entero»; cuenta de pista desde el umbral |
| (cualquiera) | sí | Pila vacía y a oscuras; los dos sellos apagados; sin bloqueos. Si no se inspeccionó el sombrero, sigue inspeccionable |

- `t4_atuendo` no se repite al recargar (la cuenta de pistas empieza otra vez, pero el aviso solo sale tras cerrar el panel).
  Si recarga con el sombrero hecho y sin haber cambiado de atuendo en esta sesión, la pista de 30 s lo mostrará.
- **Muerte tras vencer:** como hoy no reinicia la sala y abre la entrada; el cristal entero y el sombrero se conservan.
- **`NivelTutorial.AVANCES`:** punto nuevo **«tras el mago»**: jefe vencido, sombrero sin inspeccionar, cristal ya surgido
  (equivale a recargar en el estado primera fila de la tabla), con espada y escudo, reaparición en ese punto. Mismo patrón que
  «cámara de la llama» (ficha `jefe_mago_negro`, «Menú Avanzar»).

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cristal: escala / centro / giro / pulso | ×1,25 / 1,3 m / 20°/s / 2,0 s | sí (`@export`) | `CristalDrazgo` (ya existe) |
| Subida al resurgir | 1,2 s, escala ×0,2 → ×1,25 | sí | `CristalPila.t_surgir` |
| Alcance de fijado / radio de examinar | 12 m / 1,8 m | sí | `CristalDrazgo.alcance_fijado`, `Interactuable` |
| Pila a cobalto / a oscuras | 1,2 s / 0,8 s | sí | `AtmosferaCamara.pila_cobalto`, `pila_apagada` |
| Giro del caballero / cámara ida, quieta, vuelta / enfriamiento | 0,4 / 0,6, 1,0, 0,6 / 6 s | sí | `CristalPila` (`@export`) |
| Aviso del acero: enfriamiento | 4 s | sí | `CristalPila.t_acero` |
| Bloqueo con cristal pendiente: enfriamiento | 5 s | sí | `BloqueosCamara.t_pendiente` |
| Onda: velocidad | 8 m/s | sí | `OndaCristal.velocidad` |
| Apagado de cada sello | 1,2 s | sí | `CristalPila.t_sellos` (hoy `DerrotaMago.t_sellos`) |
| Pista de fijar | 30 s; `t4_fijar` 8 s | sí | `CristalPila.t_pista`, `t_aviso_fijar` |
| Primer fuego: clip / fotograma de encendido | `mirar_baston`, 22 fotogramas / 8 | no (viene del clip) | `PrimerFuego` |
| Luz del cristal del bastón | encendida del 8 hasta 0,4 s tras soltar | sí | `PrimerFuego` |

### Casos límite
- **Muerte del caballero** durante el giro-y-cámara o la onda: se cancelan los `Tween` y `await` ligados al nodo (se borra con
  la sala al reiniciar; `esperar()` con `create_tween` del propio nodo, nunca `get_tree().create_timer()`); la recarga monta la sala según los indicadores.
- **Pausa y menús:** los tiempos son `Tween`/`esperar` del nodo, así que se congelan con la pausa. El gesto del primer fuego avanza con el reloj físico, como los demás estados del jugador.
- **Cristal roto con el menú de equipo antes de inspeccionar el sombrero** (depuración): se permite; sellos abiertos, bloqueos
  desactivados y el sombrero sigue inspeccionable (la túnica se obtiene entonces).
- **Bola enemiga o devuelta** que alcance al cristal: la contempla `CristalDrazgo.recibir_golpe` (`TIPO_BOLA`/`TIPO_BOLA_DEVUELTA`).
  Tras la derrota no hay enemigos ni bolas.
- **Golpe de espada y examinar simultáneos:** el giro-y-cámara se dispara una vez; el segundo evento cae en el enfriamiento de 6 s.
- **Mando y teclado:** el aviso `t4_atuendo` usa la marca `{atuendo}` (cruceta ◀ ▶ / ← →, ya existe); `t4_fijar` usa `{fijar}`.
- **Sin túnica obtenida** (jugador que dispara con la túnica sin haberla obtenido): imposible; el bastón es de la túnica.
- **Primer fuego durante el ritual del sombrero, rodando, etc.:** no aplica; solo se dispara el gesto desde `_empezar_lanzar`.
- **Primer fuego con el cristal fijado:** el jugador se gira hacia el fijado durante el gesto (`_mirar_fijado`), y la puntería de la bola se calcula al soltar, como hoy.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance del gesto del primer fuego | Incluido en esta tarea (el clip ya está en `main`, `a109787`) | Trocearlo: ya no hace falta | Álvaro |
| `ConjuntoArcano` | Gancho por grupo `&"arcanos"` y método `pisa()`; sin dependencia | Esperar a `vista-arcana`: bloquea esta tarea | Claude |
| Fotograma de encendido del cristal | 8 (el que marca `docs/hechicero.md`) | — | Claude (dato del clip) |
| Onda y sellos | La onda real a 8 m/s apaga cada sello al tocarlo (≈ 0,8 s y ≈ 1,2 s) | Desfase fijo de 0,5 s de §7: no cuadra con la geometría (≈ 0,4 s) | Claude |
| `t4_atuendo` | Fijo hasta el primer cambio, reaparece si lo tapa otro aviso y a los 30 s | Aviso de 8 s: ② dice «se queda hasta…» | Claude |
| Recarga con el cristal entero | Entrada abierta, salida ardiendo | Sello de entrada ardiendo: no se podría volver desde el memorial de K | Claude |
| Cristal roto sin sombrero (depuración) | Permitido; sombrero sigue inspeccionable | Impedirlo: código solo para un caso de menú | Claude |
| Dónde vive la lógica | Clases nuevas `CristalPila`, `BloqueosCamara`, `OndaCristal`, `PrimerFuego` | Seguir en `DerrotaMago` (189 líneas, se iría a >400) y en `Jugador` (ya enorme) | Claude |
| Primer fuego en la demo | Sí (es «de la partida»); los guiones lo ponen a verdadero | Solo en el tutorial: se pierde la regla simple | Claude, según §3 «de toda la partida» |

## Impacto en lo existente

- **Cambia lo que describía la ficha `jefe_mago_negro`:** «al cerrarlo… los dos sellos se apagan en 1,2 s» y «`Continuará…` salta
  solo con el sello de salida apagado»: ahora el sello de salida solo se apaga al romper el cristal. La ficha, `t3_sombrero` y
  `t3_recarga` se actualizan.
- **`DerrotaMago.t_sellos`, `_al_cerrar_panel`, `_physics_process`, `_paso_atras`, `bloqueo_activo`, `bloqueos`** se mueven o se
  cambian; las pruebas que las leen (`t3_derrota`, `t3_sombrero`, `t3_recarga`) se actualizan.
- **`CombateMagoNegro.llama_a_la_pila`/`llama_encendida`:** la señal sigue existiendo (la lee `t3_derrota`) pero ahora marca «el
  cristal ya surgió» (se renombra `cristal_listo` y se actualizan las lecturas).
- **`AtmosferaCamara`:** `LuzPila`, `ResplandorPila` y `MotasPila` dejan de ser siempre naranja/blanco tras la derrota; `t3_atmosfera`
  no debería verse afectada (la pelea y el ritual no cambian), se comprueba.
- **`Jugador`/`_empezar_lanzar`:** el gesto añade tiempo al primer disparo de la partida; los guiones que disparan (`combate`,
  `lateral`, `zoom`, `fijar_cristal`, `tutorial_*`…) lo ponen a verdadero para no cambiar sus tiempos. Se busca con `grep -ln "BASTON\|lanzar" juego/pruebas/guiones`.
- **Doc de diseño:** `tutorial_04_prompt.md` §7 (desfase de la onda: «0,5 s» → «por geometría, ≈ 0,4 s») y la nota de la hoja 1/2 se corrigen; `tutorial_04_tareas.md`: nada.
- **`tutorial_03_prompt.md` ⑩** («el sello se apaga al cerrar el panel»): queda superado; no se toca, se anota en el historial.
- **Reglas de código:** radios en personajes (el radio de examinar 1,8 m es de `Interactuable`, ya existente); capas con `Capas.*`;
  la onda es visual, sin capa; sin `static var` mutable; `await esperar()`; materiales/mallas de la onda en `Recursos.obtener()`.
- **Presupuesto de triángulos:** no cambia (no se toca ningún modelo).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/derrota_mago.gd` | `_romper_farolillo` (la tercera llamita → cristal), `_al_cerrar_panel` (aviso, no sellos), quita bloqueo suave y `_paso_atras` (pasan a `BloqueosCamara`), `al_recargar()` por la tabla de §7 |
| `juego/scripts/escenario/cristal_pila.gd` (nuevo) | `CristalPila`: resurge, examinar/golpe por estado, giro-y-cámara, estallido→onda→sellos, `t4_atuendo`, pista de 30 s |
| `juego/scripts/escenario/bloqueos_camara.gd` (nuevo) | `BloqueosCamara`: las dos líneas y sus tres conductas |
| `juego/scripts/escenario/onda_cristal.gd` (nuevo) | `OndaCristal`: anillo de luz cobalto en el suelo, 8 m/s, señal por radio alcanzado |
| `juego/scripts/escenario/combate_mago_negro.gd` | `llama_a_la_pila` (cristal en lugar de llama), señal renombrada, `reiniciar_mundo` sin cambios, `cristal`/`pila` expuestos |
| `juego/scripts/escenario/atmosfera_camara.gd` | `pila_cobalto(s)` y `pila_apagada(s)` (luz, resplandor, motas) |
| `juego/scripts/escenario/mapa_camara.gd` y `MapaCamaraAtmosfera` | `BLOQUEO_ENTRADA_A/B`, `COLOR_PILA_COBALTO` |
| `juego/scripts/escenario/cristal_drazgo.gd` | `latir_fuerte(veces)` si hace falta; nada más (el resto ya está) |
| `juego/scripts/escenario/sello_brasas.gd` | solo si `apagar_al_centro` necesita aviso de «ya apagado» (se lee `arde`) |
| `juego/scripts/escenario/nivel_tutorial.gd` | `AVANCES`: «tras el mago» |
| `juego/scripts/nucleo/estado_juego.gd` | `cristal_pila_roto`, `primer_fuego_visto`; reinicio |
| `juego/scripts/personajes/primer_fuego.gd` (nuevo) | `PrimerFuego`: regla pura (¿toca el gesto?, fotograma de encendido) + el encendido del cristal del bastón |
| `juego/scripts/personajes/jugador.gd` | `_empezar_lanzar` / `_estado_lanzar`: gesto previo con `mirar_baston` (usa `PrimerFuego`); lista de clips con `mirar_baston` |
| `juego/scripts/personajes/apariencia_jugador.gd` | `encender_cristal(bool)` (emisión y luz del cristal del bastón) |
| `juego/datos/textos.csv` | `t4_atuendo`, `t4_examinar`, `t4_cristal_examinar`, `t4_cristal_acero`, `t4_fijar` (los cinco de §9) |
| `juego/pruebas/guiones/t3_sombrero.gd`, `t3_recarga.gd`, `t3_derrota.gd` | Se actualizan al nuevo flujo |
| `juego/pruebas/guiones/t4_cristal_pila.gd` (nuevo) y su `.uid` | Guion del piloto de este final |
| `juego/pruebas/unitarias/prueba_primer_fuego.gd`, `prueba_pista_cristal.gd` (nuevos) | Reglas puras (ver «Pruebas») |
| `juego/pruebas/cobertura.txt` y `ia/conocimiento/estructura/pruebas.md` | Líneas de las clases nuevas |
| `docs/niveles/tutorial_04_prompt.md` | Corrección de §7 y de la nota de la hoja |

(Las rutas exactas de `nivel_tutorial.gd` y de las unitarias se confirman con `grep -n` al implementar.)

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/jefe_mago_negro.md` («Derrota», «El sombrero», «Recarga»), `cristal_drazgo.md`,
  `equipo.md`, `interfaz_y_controles.md`; estructura: `escenario_tramos.md` (`DerrotaMago`, `InspeccionSombrero`, `CombateMagoNegro`,
  `AtmosferaCamara`, `SelloBrasas`), `escenario_objetos.md` (`CristalDrazgo`), `jugador.md` (estados de lanzar), `nucleo.md`
  (`EstadoJuego`), `pruebas.md`. Código por tramos: `combate_mago_negro.gd` `llama_a_la_pila`/`reiniciar_mundo`;
  `jugador.gd` `_empezar_lanzar`…`_soltar_bola` (líneas ≈ 1207–1260); `interfaz.gd` `mostrar_aviso`/`aviso_visible`.
  Diseño: `docs/niveles/tutorial_04_prompt.md` ①–③, §5.4, §5.7, §7, §9; `docs/hechicero.md` §`mirar_baston`.
- **Actualizar o crear al terminar:** `jefe_mago_negro.md` (derrota, sombrero, recarga, número de sellos, `AVANCES`),
  `cristal_drazgo.md` (el de la pila: examinar, acero, onda), `equipo.md` y `interfaz_y_controles.md` (`t4_atuendo`, pista, primer
  fuego), `escenario_tramos.md` (clases nuevas y `DerrotaMago`), `jugador.md` (gesto del primer fuego), `nucleo.md` (`EstadoJuego`),
  `pruebas.md` (`t4_cristal_pila` y unitarias), `estructura/INDICE.md` si hace falta, e `INDICE.md` de mecánicas (palabras clave:
  «cristal de la pila», «onda», «primer fuego»).
- **Corregido durante el refinado:** nada (las fichas coinciden con el código leído).

## Arte y sonido

- **Modelo:** el provisional de `CristalDrazgo`; el definitivo llega con `kit-drazgo-sello`.
- **Sonido:** `cristal_rompe` (ya existe) y el zumbido del cristal (ya existe). Nuevos con emisor con nombre y **sin grabación si
  no la hay** (como `atuendo_cambio`): `cristal_surge` (al resurgir, un acorde suave) y `onda_cristal` (soplo al nacer la onda).
- **Visual de la onda:** anillo plano de 0,3 m de ancho, cobalto (#2A55FF núcleo, #8FB0FF borde), aditivo, sin blanco; se
  desvanece en los últimos 3 m. Material en `Recursos.obtener()`.
- **Clip:** `mirar_baston` (ya en el `.glb`; su nombre se añade a `CLIPS_ACCION` si aún no está).

## Plan de implementación

1. `EstadoJuego`: `cristal_pila_roto`, `primer_fuego_visto` + su reinicio; textos nuevos. (Juego igual que antes.)
2. `AtmosferaCamara.pila_cobalto` / `pila_apagada` y constantes de color, con prueba rápida en `t3_atmosfera`.
3. `CristalPila` mínimo: la tercera llamita resurge el cristal (sin la llama blanca), cobalto y zumbido; actualizar `t3_derrota`.
4. Examinar y golpe por estado (antes/después del sombrero), giro-y-cámara con enfriamiento y `t4_cristal_*`.
5. Estallido → `OndaCristal` → apagado de los sellos (salida primero); `cristal_pila_roto`; `DerrotaMago._al_cerrar_panel` pasa a
   `t4_atuendo` sin sellos.
6. `BloqueosCamara` (las dos líneas y tres conductas); se quita el bloqueo de `DerrotaMago`.
7. Pista de 30 s con el gancho de `&"arcanos"`.
8. `al_recargar()` por la tabla de §7 y `AVANCES` «tras el mago».
9. `PrimerFuego` (gesto) + `AparienciaJugador.encender_cristal`; guiones que disparan ponen el indicador.
10. Pruebas: actualizar `t3_sombrero`, `t3_recarga`, `t3_derrota`; crear `t4_cristal_pila` y unitarias; romperlas a propósito.
11. GIF del estallido y la onda (captura del piloto); `docs/niveles/tutorial_04_prompt.md`.
12. Actualizar el conocimiento (fichas e índices de «Conocimiento»).
13. `pruebas.bat cambios` en verde (y, antes de fusionar, `pruebas.bat` completa en `/game-commit`).

## Criterios de aceptación

- [x] **CA1** — En el fotograma 54 la tercera llamita llega a la pila y resurge el cristal (×1,25, centro 1,3 m, 1,2 s); no hay llama blanca; `LuzPila`, `ResplandorPila` y `MotasPila` son cobalto · *guion `t4_cristal_pila` (escala, posición, colores, ausencia de `_llama_pila`) + captura de Álvaro*
- [x] **CA2** — El cristal es interactuable (aviso `t4_examinar`) y fijable a 12 m, pero no antes de acabar de surgir · *guion*
- [x] **CA3** — Al cerrar el panel del sombrero no se apaga ningún sello; sale `t4_atuendo` hasta el primer cambio de atuendo y reaparece tras otro aviso · *guion `t3_sombrero` actualizado*
- [x] **CA4** — Antes del sombrero, examinar o golpear el cristal: `t3_bloqueo_salida`, giro 0,4 s, cámara al sombrero y vuelta (0,6 + 1,0 + 0,6 s) sin control; si se repite en < 6 s solo sale el mensaje · *guion*
- [x] **CA5** — Tras el sombrero: examinar da `t4_cristal_examinar`; golpear con la espada (cualquier golpe, también el de caída) no daña, rebota con chispas y saca `t4_cristal_acero` como mucho cada 4 s · *guion*
- [x] **CA6** — Una bola sin fijar y una fijada rompen el cristal; en ambos casos, con la onda a 8 m/s, el sello de salida se apaga antes que el de entrada, `cristal_pila_roto` queda verdadero, la pila queda a oscuras y el haz de luna de la salida se enciende · *guion (instantes de apagado ≈ 0,8 s y ≈ 1,2 s con tolerancia ±0,25 s)*
- [x] **CA7** — Bloqueos de z = 10,9 y z = 25,7: antes del sombrero, aviso y paso atrás; con sombrero y cristal entero, paso atrás sin texto con el cristal latiendo fuerte (máx. una vez cada 5 s); con el cristal roto, se sale · *guion*
- [x] **CA8** — Pista: quieto en la cámara, a los 30 s sale `t4_atuendo` (sin cambio previo) o `t4_fijar` 8 s (con cambio), una sola vez; no avanza fuera de la cámara ni sobre un nodo del grupo `&"arcanos"` que diga `pisa()` verdadero; se cancela si el cristal se rompe · *unitaria `prueba_pista_cristal` + guion*
- [x] **CA9** — Primer fuego: el primer disparo de la partida reproduce `mirar_baston` (≈ 0,92 s), el cristal del bastón se enciende en el fotograma 8, y la bola sale al acabar el clip; el segundo disparo es el de siempre; con maná 0 no hay gesto · *unitaria `prueba_primer_fuego` + guion*
- [x] **CA10** — Recarga: las tres filas de la tabla de §7 · *guion `t3_recarga` actualizado*
- [x] **CA11** — «Tras el mago» del menú Avanzar monta el estado correcto · *guion (el de `tutorial_avance`)*
- [ ] **CA12** — Recorrido completo que pide el «Hecha cuando»: venzo al mago, resurge el cristal, no salgo sin sombrero; la espada no le hace nada; con la túnica le disparo y caen los dos sellos; parado, a los 30 s sale la pista · *lo valida Álvaro jugando + GIF del estallido y la onda*
- [ ] **CA13** — La batería (`pruebas.bat cambios`) en verde, sin `ERROR` de Godot ni fugas · *`juego/pruebas/resultado.txt`*

## Pruebas

- **Unitarias nuevas:**
  - `prueba_primer_fuego`: `PrimerFuego.debe_hacerse(visto, mana)` (con maná y sin visto: sí; visto: no; maná 0: no) y el fotograma de encendido = 8.
  - `prueba_pista_cristal`: la cuenta de 30 s (avanza solo dentro y sin arcano; una vez; se cancela al romper; tipo de pista según cambio de atuendo).
- **Guion `t4_cristal_pila`** (piloto): vence al mago por la vía rápida de los guiones de t3, comprueba CA1–CA7, CA9 y CA10 con el
  sombrero hecho/sin hacer; usa `Efectos`/tiempos reales (nada de `create_timer`).
- **Guiones actualizados:** `t3_sombrero` (los sellos **no** se apagan al cerrar el panel; «Continuará…» no salta hasta romper el
  cristal), `t3_recarga` (tabla de §7), `t3_derrota` (la tercera llamita resurge el cristal en lugar de encender la llama).
- **Validación rompiendo a propósito** (cada prueba nueva): (1) volver a apagar los sellos al cerrar el panel → falla
  `t3_sombrero`; (2) hacer que la espada rompa el cristal → falla CA5; (3) quitar el desfase de la onda (sellos a la vez) → falla CA6;
  (4) quitar el enfriamiento de 6 s → falla CA4; (5) quitar la condición «dentro de la cámara» de la pista → falla `prueba_pista_cristal`;
  (6) hacer que el gesto salga siempre → falla `prueba_primer_fuego`.

## Riesgos

- **Primer fuego toca `Jugador`** (estado crítico): se mantiene en un componente pequeño y se cubre con las pruebas de combate
  existentes. Si algún guion cambia de tiempos, se arregla poniendo `primer_fuego_visto = true` al empezar.
- **Cámara + guion sin control:** reutiliza `enfocar`/`guion`, que ya usa el bloqueo suave; riesgo de dejar al jugador sin control si
  muere a mitad: el componente siempre `soltar()`/`devolver_control()` en `_exit_tree` y en `murio`.
- **`esperanza` y sombrero tras la recarga:** el sombrero se mueve de sitio; se cubre con `t3_recarga`.
- **`ConjuntoArcano` no existe:** el gancho es solo una convención (`&"arcanos"` + `pisa()`); si `vista-arcana` elige otra,
  se ajusta allí (una línea).

## Preguntas abiertas

- (Ninguna. Valores por defecto de Claude ya anotados en «Decisiones».)

## Historial

- 2026-12-20 — creada. `clip-mirar-baston` ya estaba fusionado en `main`; el primer fuego queda dentro de la tarea.
- 2026-12-20 — aprobada por Álvaro.
- 2026-12-21 — implementada: pruebas nuevas validadas rompiendo el código; avisos `t4_atuendo` fijo hasta el primer cambio, bloqueos al cruzar la línea hacia fuera, onda con desfase por geometría (≈ 0,4 s), el piloto marca `primer_fuego_visto` salvo en `t4_cristal_pila`. CA12 (recorrido a mano) lo valida Álvaro.
