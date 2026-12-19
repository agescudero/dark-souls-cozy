# El ritual interrumpido y la fase 1 del mago negro (tutorial 03, ③–⑤)

- **Tarea:** `t3-ritual-fase1`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

> El ritual interrumpido y la primera fase del mago negro, en la cámara del tramo 3. Lee `docs/niveles/tutorial_03_prompt.md`,
> beats ③, ④ y ⑤, §5.1, §5.4, §5.5, §5.6, §5.9, §7 y §9; mira `tutorial_03_mapa.png` y `tutorial_03_fases.png` (fase 1).
> Fichas: enemigos, vida_muerte_reaparicion, memorial, tutorial, escenario_tramos. SecuenciaFoso y TramoRuinasMagos te sirven de modelo.
>
> Alcance: el corro (mago de espaldas en (20, 19,7) y nueve esqueletos, en marcha antes de que llegue el caballero) · cinemática
> con la tabla de ④ (tiempos exportados), una sola vez (`EstadoJuego.cinematica_mago_vista`); tras morir, entrada corta de 1,0 s ·
> `SelloBrasas` (§5.6): el de salida encendido desde el principio, el de entrada arde al empezar y se apaga si muere el caballero ·
> `CombateMagoNegro` con la fase 1: tres puestos del mago, bola cada 8 s, papel de cada tipo de esqueleto, un solo tajo y un solo fuego
> a la vez · resurrecciones a los 10 s con el hilo violeta (cuentas en clase pura con pruebas; alzarse de los huesos donde cayeron;
> cancelables) · herir al mago: aturdido 3 s, tope de 5, cuentas a 7, hilos rotos y retirada al puesto más lejano con sus escoltas ·
> esperanza al azar encendida para los nueve · a 30 de vida el mago se queda invulnerable en el centro y ahí acaba (la fase 2 es
> `t3-fases-vuelo`) · muerte (§5.9): se reaparece en el memorial de K (o CP5), la cámara empieza de cero, se conservan esperanza y
> llamitas · aviso `t3_ve_a_por_el`.
>
> Hecha cuando: entiendo sin que nadie me lo diga que es él quien los levanta y que herirle lo corta; puedo ganar esperanza si lo
> necesito, pero la barra solo baja yendo a por él; nunca me llegan dos tajos o dos fuegos a la vez; al morir vuelvo al memorial de K,
> los magos del foso siguen muertos y la pelea empieza de cero sin cinemática. Guiones `t3_ritual`, `t3_fase1`, `t3_resurreccion` y
> `t3_muerte_jefe`. GIF de la cinemática y otro de una resurrección cortada.

## Resumen

Se puebla la cámara de la llama: el mago negro de espaldas rodeado de nueve esqueletos que ya están a lo suyo, una cinemática de 6,6 s
cuando el caballero cruza el umbral y la fase 1 del combate (100 → 75 %). El bucle: abrirse paso entre esqueletos hasta quien los
levanta, porque cada caído se alza a los 10 s por un hilo violeta del bastón del mago y herirle corta los hilos y reinicia las cuentas.
Se añade `SelloBrasas` (los dos sellos), la clase pura de cuentas de resurrección, el alzarse de los huesos y la vuelta a empezar
al morir. Al llegar a 30 de vida la pelea se detiene (provisional; la continúa `t3-fases-vuelo`).

## Experiencia de juego buscada

- Entrar en la sala y ver, sin texto, que **él es quien los levanta**: el hilo violeta que sale de su bastón hasta unos huesos que
  tiemblan, con un anillo que se llena en 10 s (propuesta aceptada), y que **herirle lo corta** (los hilos se rompen y el anillo se vacía).
- Un bucle claro: limpiar un hueco → cruzarlo antes de que se alcen → castigar al mago → volver. Quien va justo de vida puede
  quedarse ganando esperanza con los esqueletos, pero la barra del jefe solo baja yendo a por él.
- Ritmo legible: nunca dos tajos ni dos fuegos a la vez; la dificultad es de ritmo, no de montón.
- Cinemática (una vez): el cántico se corta, el mago se gira molesto, se eleva y manda a sus lacayos. Tono travieso y siniestro,
  sin gore. El blanco puro solo en la llama de la pila y el farolillo; el fuego del mago es naranja con halo violeta.
- Morir cuesta un paseo (~43 m desde el memorial de K) pero no pierde lo ganado (esperanza, llamitas); la sala vuelve a empezar y la
  segunda vez entra con la entrada corta de 1,0 s.

Referencias: `docs/niveles/tutorial_03_mapa.png` (corro y trigger), `docs/niveles/tutorial_03_fases.png` (fase 1: B1/B2/B3, L1–L9),
`docs/niveles/tutorial_03_prompt.md` (la fuente; las secciones están citadas abajo).

## Alcance

- **Incluye:**
  1. **Corro** (④): el mago en (20, 19,7) y L1–L9 en los sitios de la tabla, en marcha antes de que llegue el caballero.
  2. **Cinemática** de ④ (tabla de tiempos, todo exportado), una sola vez (`EstadoJuego.cinematica_mago_vista`); entrada corta de 1,0 s tras morir.
  3. **`SelloBrasas`** (§5.6) y su uso: salida encendida siempre; entrada arde al empezar el combate y se apaga si muere el caballero.
  4. **`CombateMagoNegro`** con la fase 1 (⑤): puestos B1–B3, bola cada 8 s, papeles de los esqueletos, un tajo y un fuego a la vez, zoom «lejos» forzado.
  5. **Resurrecciones**: clase pura `CuentasResurreccion` con pruebas, hilo violeta, montón de huesos + anillo de cuenta, `Enemigo.alzarse_de_huesos()` y su cancelación.
  6. **Herir al mago** (aturdido 3 s, tope 5, cuentas a 7, hilos rotos, retirada al puesto más lejano con sus escoltas).
  7. **Esperanza al azar** para los nueve (`suelta_esperanza`).
  8. **Tope a 30 de vida**: el mago, invulnerable en el centro; los esqueletos en pie se desmoronan (sin sorteo); cuentas y hilos parados; sellos y barra siguen; el jugador queda encerrado (decisión de Álvaro: se sale con Reiniciar o muriendo).
  9. **Muerte** (§5.9): reinicio completo de la cámara; se conservan esperanza y llamitas; los magos del foso siguen muertos.
  10. **Aviso** `t3_ve_a_por_el` (3 resurrecciones o 25 s sin tocarle; dura 5 s). Textos en `juego/datos/textos.csv`.
  11. Guiones `t3_ritual`, `t3_fase1`, `t3_resurreccion`, `t3_muerte_jefe`; GIF de la cinemática y de una resurrección cortada.
- **No incluye (a propósito):** fases 2–4, cambios de fase animados (el de 30 es el mínimo de §Diseño, sin los 2,5 s completos ni braseros violeta), vuelo del jefe (todo a ras de suelo salvo el despegue de la cinemática), cámara de duelo 40/40/20 (§5.7, `t3-fases-vuelo`), derrota y sombrero (`t3-derrota-sombrero`), atmósfera, grabados, sonidos nuevos (usar los existentes; no se descarga nada), clip `fastidio` (si no se lee el giro con los ojos ×3, se anota como pendiente de arte), reaparición alternativa en CP5 más allá de lo que ya hace el mecanismo de checkpoints.

## Diseño

### Mapa de coordenadas
Locales del tramo 3 (mundo = local + (188, 0, −71)); la altura de la cámara es `MapaCamara.ALTURA_CAMARA` (10 m). `CombateMagoNegro` y la cinemática trabajan en locales y convierten con `to_global`, como `SecuenciaFoso`.

### Corro (④) — todo en `MapaCamara` (datos puros, nuevas constantes)

| | Tipo | Corro | Puesto de combate |
|---|---|---|---|
| Mago | `mago_negro.tscn` | (20, 19,7), de espaldas al caballero (mira al norte), `reposo` | B1 (20, 12,3), B2 (15, 14,4), B3 (25, 14,4) |
| L1–L3 | espada sin escudo (`esqueleto_sin_escudo.tscn`)* | (17, 17,5), (23, 17,5), (20, 13,3) | libres |
| L4, L5 | espada y escudo (`esqueleto.tscn`) | (18,1, 19,1), (21,9, 19,1) | escolta: 1,4 m a su izquierda/derecha y 1,7 m por delante del mago |
| L6, L7 | arquero | (17, 15,5), (23, 15,5) | (16,2, 11,6), (23,8, 11,6) |
| L8, L9 | mago | (18,1, 13,9), (21,9, 13,9) | (13,2, 16,6), (26,8, 16,6) |

\* El prompt dice «espada» para L1–L3 y «espada y escudo» para L4–L5: se usa la escena sin escudo para L1–L3 (`con_escudo = false`). **Decisión de Claude**; si Álvaro los quiere con escudo, es una línea.

Antes de la cinemática los nueve están en `GUION` (sin IA, sin fijar, sin colisión con el caballero), mirando a la pila, con los ojos al 40 % latiendo a la vez; el mago, `reposo`. No reaccionan al caballero. `Enemigo.cambiar_puesto()` lleva su puesto (`_casa`) al corro hasta que empiece el combate.

### Cinemática (④) — todos los tiempos exportados en `CombateMagoNegro` (grupo «④ Tiempos»)

Dispara un trigger en la línea z = 25 de x = 18 a 22 con el caballero vivo y con control (`MapaCamara`: `UMBRAL_A/B`). Solo la primera vez (`EstadoJuego.cinematica_mago_vista`); después, entrada corta.

| t (s) | Qué pasa |
|---|---|
| 0,0 | Barras de cine (`Cine.barras(true)`). Caballero sin control e invulnerable (`invulnerable_guion`, `menu_bloqueado`) anda hasta (20, 24). Cámara: `enfocar` centro (19,5, 16,5), `ajustar_zoom` ×1,3 en 1,2 s |
| 1,4 | La llama de la pila tiembla, se estira en un hilo blanco y entra en el farolillo del mago (1,0 s). La pila se queda a oscuras y el cántico (si hay emisor) se corta en seco |
| 2,6 | El mago levanta la cabeza. Un segundo de silencio |
| 3,4 | Se da la vuelta hacia el caballero (0,8 s); al encararle, ojos ×3 |
| 4,4 | `elevarse` (1,25 s). Los nueve giran la cabeza a la vez con un solo chasquido |
| 5,7 | `lanzar` sin bola (manotazo hacia el caballero). La barra de vida se llena (0,8 s) y arde el sello de entrada |
| 6,6 | Fuera barras, vuelve el control, empieza la fase 1 |

Al acabar: el mago vuela por encima del corro hasta B1 y cada esqueleto va a su puesto andando a 2,4 m/s (`desguionizar()` al llegar; L1–L5 empiezan a pelear nada más desguionizarse).

La llama de la pila es el nodo `LlamaPila` de `DecoradoCamara`; la cinemática la apaga/enciende y el reinicio la vuelve a encender. El «farolillo» es una luz/malla pequeña en la mano o el bastón de `MagoNegro` (se crea en `CombateMagoNegro`, no se toca el `.glb`).

**Entrada corta (1,0 s)**, tras morir: sin barras ni control quitado más allá de 1 s; el mago se gira, la barra se llena, arde el sello y empieza la fase 1. El caballero es invulnerable ese segundo (`invulnerable_guion`). **Decisión de Claude.**

### `SelloBrasas` (§5.6) — `scripts/escenario/sello_brasas.gd`

Muro de fuego bajo y ancho: lenguas naranjas con corazón violeta, brasas que suben y una luz. Exporta `ancho`, `alto_visible` (1 m el de entrada, 2,4 m el de salida) y `color`. Colisión de 3 m de alto, solo capa de personajes; **no quema**, empuja 0,3 m (no hace daño). `encender(segundos)`, `apagar(segundos)`, señal `apagado`.
- Sello de salida: de (18, 9,9) a (22, 9,9), 2,4 m a la vista, encendido desde que existe el tramo y hasta `t3-derrota-sombrero`. (En esta tarea no se apaga nunca.)
- Sello de entrada: de (18, 26,3) a (22, 26,3), 1 m a la vista; `encender` en 5,7 s de la cinemática (o al empezar la entrada corta), `apagar` cuando muere el caballero.
- Los dos son hijos del tramo (`TramoCamara`), los controla `CombateMagoNegro`. Todo lo que se cree es `queue_free` al salir; mallas y materiales por `Recursos.obtener()`.
- Visual: partículas/mallas de llama con material propio (sin blanco puro). Detalle de aspecto libre (decisión de Claude); Álvaro lo ve en las capturas y en el GIF.

### `CombateMagoNegro` (fase 1) — `scripts/escenario/combate_mago_negro.gd` (nodo hijo de `TramoCamara`)

Gobierna al jefe, los nueve, los sellos, la barra, la cámara y las cuentas. **Si pasa de 600 líneas se reparte en componentes** (lacayos y resurrecciones, cinemática, avisos): se prevé desde el principio `LacayosMago` y `CinematicaMago` como nodos/clases hijas.

Estados: `ESPERA` (corro, hasta el trigger) → `CINEMATICA` / `ENTRADA` → `FASE1` → `TOPE` (a 30 de vida) → vuelta a `ESPERA` al morir el caballero.

**Fase 1 (⑤).**
- Mago: `MagoNegro` con `aturdible = true`, flotando a ras de suelo. Mira siempre al caballero. Puestos B1, B2, B3.
- **Bola:** una cada 8 s, la primera a los 4 s tras empezar la fase (`mago.lanzar_bola()`), 6 m/s, 1 de daño, 24 m de alcance (los valores ya están en `MagoNegro`). El reloj se para mientras el mago está aturdido, en retirada o invulnerable (igual que `muestra_mago_negro`).
- **Papeles:**
  - **L1–L3 acosan:** vista y correa de 20 m (toda la sala), `ancla_correa` en el centro de la sala (20, 18). Persiguen y acechan; `grupo_ataque = &"t3_tajo"`, `cadencia_grupo = 0.9` (compartido con L4 y L5).
  - **L4, L5 escoltan:** no se separan del mago (puesto móvil: ±1,4 m laterales, +1,7 m por delante, respecto del mago); solo pelean (acecho y ataque normales, con la correa en torno al mago) si el caballero está a menos de 4,5 m de él. Componente `EscoltaMago` + clase pura `PlanEscolta` (pruebas unitarias) que da el punto y si «pelea». Cuando el mago se retira, van con él.
  - **L6–L9 tiran:** desde sus puestos. `DirectorDisparos` en `TURNOS`, 3,0 s con 3–4 vivos y 3,5 s con ≤ 2 (`intervalos_por_vivos`), `adelanto` = 0 por defecto (se ajusta jugando). Los arqueros y magos de pie van andando (guion, 2,4 m/s) a su puesto al empezar la fase.
- **Un solo tajo a la vez:** ya lo garantiza `Esqueleto._turno` (estático); L1–L5 comparten `grupo_ataque` (0,9 s). Se verifica en el guion, no se reimplementa.
- **Un solo fuego a la vez:** el director reparte L6–L9; cuando el jefe va a lanzar, el director espera (`retrasar(2,0)`). Además el mago **espera a lanzar** hasta que ningún tirador esté `tirando()` y no quede ninguna bola en vuelo del grupo `proyectiles` ni flecha en vuelo propia de L6–L9. Si espera más de 3 s, lanza igualmente (nunca se bloquea el ciclo) — valor ajustable.
- **Cámara:** `forzar_lejos(&"t3_camara", true)` mientras haya combate; se suelta al morir el caballero (en `TOPE` se mantiene). (Sin mezcla 40/40/20: es de `t3-fases-vuelo`.)
- **Barra:** `interfaz.barra_jefe().vincular(mago, tr(&"t3_jefe"), MARCAS)` al aparecer (5,7 s de la cinemática o entrada corta); se oculta al morir el caballero.

**Resurrecciones** (⑤).
- Clase pura `CuentasResurreccion` (`scripts/personajes/cuentas_resurreccion.gd`; pruebas unitarias): lleva por esqueleto el tiempo desde que cayó. Constantes exportadas en `CombateMagoNegro`: `t_en_pie = 7.0`, `t_hilo = 5.5`.
  - `alta(id, t)` al morir; `avanzar(delta)` devuelve los que **empiezan a alzarse** (cruzan 8,5 s, o con la cuenta a 8,5 mientras hilo activo) y los que **están en pie** (10 s);
  - `herir_jefe()` (cualquier golpe que entre al mago) devuelve todas las cuentas a 0 y marca los hilos rotos (los que se estuvieran alzando vuelven a caer);
  - `pausar()`/`reanudar()` (cambio de fase, tope) y `vaciar()` (muerte del caballero);
  - `progreso(id) -> float` (0…1) para el anillo.
- **Hilo violeta:** al llegar a 8,5 s sale del bastón (`MagoNegro.punto_conjuro()`) a los huesos; malla fina con emisión violeta, `queue_free` al romperse o al levantarse. Un montón de huesos (`DecoradoTutorial.huesos`) aparece bajo el cuerpo ya hundido (~4,1 s tras morir) y tiembla desde los 8,5 s.
- **Anillo de cuenta** (aceptado por Álvaro): aro violeta en el suelo bajo el montón; su ángulo/escala sube de 0 a 1 en 10 s (`progreso`) y se vacía al herir al mago. `queue_free` al levantarse.
- **Alzarse:** `Enemigo.alzarse_de_huesos(donde: Vector3)` (nuevo, ver «Archivos»): pone al esqueleto en `DORMIDO` en `donde` con el modelo hundido y llama a `alzarse()` (1,5 s, polvo, huesos). Es **cancelable**: `Enemigo.cancelar_alzarse()` detiene el tween, lo vuelve a hundir (0,3 s) y lo deja `MUERTO`/oculto otra vez. Vida llena al levantarse.
- **Dónde:** L1–L5 en el punto donde cayeron; L6–L9 en su puesto de combate (es donde caen casi siempre; si cayeron en otro, se alzan en el puesto).
- **Ojo:** `Enemigo.revivir()` sale sin hacer nada en `DORMIDO`; el reinicio por muerte del caballero debe cancelar antes cualquier alzado en curso.
- **Esperanza:** los nueve con `suelta_esperanza = true`, `prob_esperanza` según tipo (espada 0,25; escudo 0,30; arquero 0,30; mago 0,50), también tras revivir. Las muertes de guion (`morir_ya()`: tope a 30, reinicio) no sortean. **Observación de diseño:** nada limita cuánta esperanza se puede cultivar con las resurrecciones (es la economía que diseñó Álvaro: «quien va justo de vida puede quedarse»); se mide en jugando y, si hace falta, se añade un tope en otra tarea.

**Herir al mago.**
- Un golpe que le entra (`MagoNegro.herido`) aturde 3 s (ya lo hace `MagoNegro` con `aturdible`); mientras dura le entra todo hasta 5 de daño (`FasesJefe`); el 5.º lo despide 3 m y corta el aturdimiento.
- `CombateMagoNegro` escucha `herido`: `CuentasResurreccion.herir_jefe()` + romper hilos y cancelar alzados en curso + reiniciar el contador del aviso `t3_ve_a_por_el`.
- Al `recuperado` (fin del aturdimiento, invulnerable): `retirarse_a()` al puesto B más lejano al caballero (1,2 s) y los escoltas van con él (el punto móvil de `PlanEscolta` lo sigue solo).

**Tope a 30 (decisión de Álvaro).** Al emitir `fase_cambiada` con la vida a 30: el mago `cancelar()`, invulnerable, vuela al centro (20, 18) a ras de suelo y hace `conjurar_grande()`; `CuentasResurreccion.pausar()` y vaciar, hilos y anillos fuera; los esqueletos en pie y los alzándose se desmoronan con `morir_ya()` (sin sortear); el director se `pausar()`. Sellos y barra siguen; no ocurre nada más. Se sale con Reiniciar o muriendo (que reinicia la sala).

**Aviso `t3_ve_a_por_el`.** Texto «El mago negro los levanta. Ve a por él.» (provisional). Sale 5 s abajo (como `t2_devolver_recordatorio`) cuando el caballero lleva 3 resurrecciones **o** 25 s sin herir al mago desde el último golpe (o desde que empezó la fase). Tras mostrarse, el reloj y la cuenta se reinician y no repite hasta que se cumpla otra vez o hiera al mago. Se quita al herirle.

### Muerte (§5.9)

- Se reaparece con el mecanismo de siempre: memorial de K (orden 7) o, si no se formó, CP5 (orden 6). No se toca. Con «Avanzar» del menú el checkpoint es lo alto de la escalinata (orden 7); es para probar.
- Con la pantalla en negro (`Jugador.reaparecio(revivido)` si el caballero murió en `t3_camara`; el nivel ya guarda `_zona_muerte`), `CombateMagoNegro` hace un reinicio **absoluto**: cancela alzados, hilos y anillos; `CuentasResurreccion.vaciar()`; los nueve a su sitio del corro con `cambiar_puesto()` + `revivir()` (muertos y vivos), en `GUION` otra vez (corro); el jefe con `reiniciar_jefe((20, 19,7))` y de espaldas; la llama de la pila encendida; sello de entrada apagado (el de salida sigue); barra oculta; `proyectiles` borrados; zoom normal; contadores a cero. `Enemigo.reiniciar()` de `NivelTutorial._al_reaparecer` puede correr antes o después: es idempotente.
- La entrada se queda **abierta** hasta volver a cruzar el umbral; al cruzarlo, entrada corta (sin cinemática: `cinematica_mago_vista` ya es `true`).
- Se conservan la esperanza, el oro y las llamitas sin recoger. Los magos del foso siguen muertos (otra zona). Descansar en el memorial de K no cambia nada en la cámara (los nueve tienen `reinicio_memorial = false`; el jefe es `jefe`).
- `EstadoJuego`: `cinematica_mago_vista` (nuevo) a `false` en `reiniciar_partida()`. (`mago_negro_vencido` y `sombrero_inspeccionado` son de `t3-derrota-sombrero`; no se crean aquí.)

### Valores (todos exportados o constantes con nombre; ajustables jugando)

| Parámetro | Valor inicial | ¿Ajustable? | Dónde |
|---|---|---|---|
| Cinemática: tiempos de la tabla | 0 / 1,4 / 2,6 / 3,4 / 4,4 / 5,7 / 6,6 s | sí | `CombateMagoNegro` (grupo «④ Tiempos») |
| Encuadre de la cinemática: centro, factor, duración | (19,5, 16,5), ×1,3, 1,2 s | sí | `CombateMagoNegro` |
| Entrada corta | 1,0 s | sí | `CombateMagoNegro.t_entrada_corta` |
| Marcha a los puestos | 2,4 m/s | sí | `CombateMagoNegro.vel_puestos` |
| Bola: cadencia / primera | 8 s / 4 s | sí | `CombateMagoNegro` |
| Espera máxima de la bola del jefe por «un solo fuego» | 3,0 s | sí | `CombateMagoNegro.espera_fuego_max` |
| Aturdido / tope / retirada | 3 s / 5 / 1,2 s | sí | `MagoNegro` (ya existe) |
| Resurrección: en pie / hilo | 10,0 / 8,5 s | sí | `LacayosMago.t_en_pie`, `t_hilo` |
| Alzarse | 1,5 s | sí | `Enemigo.t_alzarse` |
| Vista y correa de L1–L3 | 20 m | sí | `CombateMagoNegro` |
| Escoltas: desplazamiento / distancia a la que pelean | 1,4 m lateral + 1,7 m delante / 4,5 m | sí | `PlanEscolta` (constantes), `EscoltaMago` |
| Cadencia de grupo de los cinco | 0,9 s | sí | `Esqueleto.cadencia_grupo` |
| Tiros por turnos L6–L9 | 3,0 s (3–4 vivos) / 3,5 s (≤ 2) | sí | `DirectorDisparos.intervalos_por_vivos` |
| Aviso: resurrecciones / segundos sin herirle / duración | 3 / 25 s / 5 s | sí | `CombateMagoNegro` |
| Sello de entrada / salida: alto a la vista, colisión | 1 m / 2,4 m, 3 m | sí / no | `SelloBrasas` |
| Empuje del sello | 0,3 m | sí | `SelloBrasas` |

### Casos límite

- **Muere el caballero a mitad de cualquier cosa** (alzándose uno, hilo activo, bola en el aire, aturdido el mago, 1 s de entrada corta): reinicio absoluto de arriba; cancelar alzados antes de `revivir()`. Cubierto en `t3_muerte_jefe`.
- **Muere durante la cinemática:** no puede (invulnerable). **Cae al vacío:** no hay foso en la sala; el comportamiento general de caída al vacío ya existe.
- **Pausa, menú de equipo o de pausa abiertos:** el combate corre con tweens y esperas que siguen la pausa (como `SecuenciaFoso`); `menu_bloqueado` solo en la cinemática.
- **Esqueleto muerto por una bola devuelta del jefe, por caída o por el director:** igual que un tajo: cuenta de 10 s, sortea esperanza.
- **Mueren dos esqueletos a la vez:** cada uno tiene su cuenta y su hilo; los hilos son uno por esqueleto, de modo que a los 8,5 s pueden verse varios.
- **El mago aturdido recibe el golpe que mata a un esqueleto en ese mismo fotograma:** `herir_jefe()` vence; el esqueleto que acaba de caer empieza su cuenta de 7 s después del golpe.
- **Quedan 0 esqueletos en pie:** el director (`grupo_derrotado`) se desactiva solo; se reactiva al alzarse uno de los cuatro tiradores.
- **Teclado/mando:** nada nuevo (sin entradas nuevas).
- **El caballero se queda en el pasillo sin cruzar el umbral:** el corro sigue «en marcha» (ojos latiendo, quietos); nadie le ataca. Si sale del trigger (retrocede) antes de que dispare, no pasa nada.
- **Vuelve a cruzar el umbral con el combate en curso** (no puede: el sello de entrada arde y la colisión de 3 m lo impide).
- **Tras `Reiniciar partida`:** `cinematica_mago_vista = false`; la escena se recarga y el corro vuelve a estar en marcha.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Dependencia de `mago-negro-jefe` | Se refinó e implementó antes; esta tarea parte de `main` (fusionada) | Unir ambas o trocear en `t3-jefe-base`: demasiado grande | Álvaro |
| Qué pasa a 30 de vida | Los esqueletos en pie se desmoronan (sin sorteo), cuentas y hilos paran, el mago conjura en el centro y se queda; el jugador queda encerrado (Reiniciar o morir) | Abrir la entrada (añade lógica que se tira luego) y dejarlo todo en marcha (sin cierre limpio) | Álvaro |
| Anillo de cuenta bajo cada montón de huesos | Sí | Solo hilo y huesos: el jugador adivina el tiempo | Álvaro |
| Tipo de L1–L3 | Esqueleto sin escudo | Con escudo: el prompt dice «espada»; los de escudo son L4/L5 | Claude |
| Resurrección | Nuevo `alzarse_de_huesos()` + `cancelar_alzarse()`; `revivir()` no se toca | Reutilizar `revivir()`: devuelve al puesto de golpe | Claude |
| Reinicio al morir | Absoluto en `CombateMagoNegro` | Confiar en `NivelTutorial._al_reaparecer` (solo reinicia a los vivos) | Claude |
| Cámara en la fase 1 | `forzar_lejos` solamente | Mezcla 40/40/20 aquí: es de `t3-fases-vuelo` | Claude |
| «Un solo fuego a la vez» | Director en turnos para L6–L9 + el mago espera a que nadie esté tirando ni haya proyectil en vuelo (máx. 3 s) | Solo `retrasar(2,0)`: no cubre que el director suelte justo antes del jefe | Claude |
| Escoltas | Componente `EscoltaMago` + `PlanEscolta` pura | Añadir un modo a `Esqueleto` (542 líneas; reparto en componentes por regla) | Claude |
| Entrada corta | Con control, invulnerable 1 s | Sin invulnerabilidad: la barra se llena y el mago podría lanzar enseguida | Claude |
| Tope de esperanza cultivable | Ninguno en esta tarea (se mide jugando) | Tope por sala: cambia la economía que diseñó Álvaro | Claude |

## Impacto en lo existente

- **`Enemigo`**: dos métodos nuevos (`alzarse_de_huesos`, `cancelar_alzarse`). No se cambia `revivir()` ni `alzarse()` salvo extraer lo común si hace falta. `enemigos.md`: «rearme» y «revivir» ganan la entrada.
- **`NivelTutorial._al_reaparecer`** reinicia a los vivos de `t3_camara` por su cuenta; es compatible (idempotente) con el reinicio absoluto, pero `MagoNegro` es `Enemigo` y su `reiniciar()` heredado se salta en favor de `reiniciar_jefe()`. Se comprueba que el `reiniciar()` genérico no mueve al jefe a su `_casa` equivocada (su `_casa` se fija al corro al crearlo).
- **Esperanza:** `esperanza-enemigos` ya existe; se activa en esta sala. El piloto la apaga en todos los guiones (`fijar_semilla`); los guiones de esta tarea la encienden o usan semilla fija.
- **`TramoCamara`** dice «sin jefe, enemigos ni sellos todavía»: se corrige al terminar. `FinProvisional` sigue; el sello de salida arde, así que no se llega hasta `t3-derrota-sombrero`.
- **`MuestraMagoNegro`** (escena de muestra) y sus guiones `muestra_mago_*` no se tocan.
- **Presupuesto:** diez enemigos con colisión y luces en una sala; `tutorial_rendimiento` debe seguir verde (F6 pide ≥ 60 fps con los diez en pie; se mide en esta tarea con el corro completo y se anota).
- **Reglas de código:** radios en personajes (`Medidas.radio()`), `Capas.*`, tipado, `queue_free`, `Recursos.obtener()` para mallas/materiales, esperas con `await esperar(s)`, nada de estado mutable en `static var` (ojo: `Esqueleto._turno` ya es la excepción documentada). El anillo y el hilo son mallas simples; el sello usa partículas con `Recursos.obtener()`.
- **Contradicción menor del prompt, resuelta:** «L1–L3 espada» vs «L4–L5 espada y escudo» → sin escudo / con escudo.
- **Ficha `escenario_tramos`**: dice que el combate de `TramoRuinasMagos` es hijo de `SecuenciaFoso`; aquí el patrón se replica (nodo hijo de `TramoCamara`). Sin corrección necesaria.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/combate_mago_negro.gd` (nuevo) | `CombateMagoNegro`: máquina de estados, cinemática, fase 1, tope, reinicio. Si pasa de ~500 líneas: `cinematica_mago.gd`, `lacayos_mago.gd` |
| `juego/scripts/escenario/sello_brasas.gd` (nuevo) + escena/malla por código | `SelloBrasas` |
| `juego/scripts/personajes/cuentas_resurreccion.gd` (nuevo, pura) | Cuentas de 10 s, hilo a 8,5, vuelta a 0 al herir |
| `juego/scripts/personajes/plan_escolta.gd` (nuevo, pura) y `escolta_mago.gd` (componente) | Punto móvil de los escoltas y cuándo pelean |
| `juego/scripts/escenario/hilo_resurreccion.gd` (nuevo) | Hilo violeta + montón de huesos + anillo de cuenta |
| `juego/scripts/personajes/enemigo.gd` | `alzarse_de_huesos()`, `cancelar_alzarse()` |
| `juego/scripts/escenario/tramo_camara.gd` | Crea los sellos y `CombateMagoNegro`; `apagar()` también los apaga (guiones que cruzan el tramo) |
| `juego/scripts/escenario/mapa_camara.gd` | Corro, puestos, umbral, sellos, tiempos de la marcha (datos puros) |
| `juego/scripts/nucleo/estado_juego.gd` | `cinematica_mago_vista`, a cero en `reiniciar_partida()` |
| `juego/scripts/escenario/nivel_tutorial.gd` | Solo si el reinicio de zona necesita saltarse al jefe |
| `juego/datos/textos.csv` | `t3_ve_a_por_el` (`t3_jefe` ya existe) |
| `juego/pruebas/unitarias/prueba_cuentas_resurreccion.gd`, `prueba_plan_escolta.gd`, `prueba_mapa_camara.gd` | Nuevas / ampliadas |
| `juego/pruebas/guiones/t3_ritual.gd`, `t3_fase1.gd`, `t3_resurreccion.gd`, `t3_muerte_jefe.gd` | Guiones nuevos |
| `juego/pruebas/cobertura.txt`, `juego/pruebas/pruebas.bat`/lista de guiones si procede | Registrar los guiones nuevos |
| `ia/conocimiento/...` | Ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:** `mecanicas/{enemigos,jefe_mago_negro,vida_muerte_reaparicion,memorial,tutorial,curacion_y_esperanza,camara_y_fijado}.md`;
  `estructura/{escenario_tramos,personajes,escenario_objetos,combate,interfaz,pruebas}.md`. Código por tramos: `SecuenciaFoso._cinematica`/`_guion`/`_esperar`/`_hasta`,
  `TramoRuinasMagos.preparar`/`_al_morir`/`_al_reaparecer`, `MuestraMagoNegro._ciclo_1`/`_al_recuperarse`/`_al_reaparecer_caballero`,
  `Enemigo.alzarse`/`revivir`/`_morir`/`reiniciar`, `Esqueleto._puede_atacar`/`_grupo_permite`, `DirectorDisparos`,
  `NivelTutorial._al_reaparecer`, `MagoNegro.*` (en especial `reiniciar_jefe`, `retirarse_a`, `herido`, `punto_conjuro`).
  Imágenes: `docs/niveles/tutorial_03_mapa.png`, `tutorial_03_fases.png`. Diseño: `docs/niveles/tutorial_03_prompt.md` ④, ⑤, §5.4–§5.6, §5.9, §7, §9.
- **Actualizar o crear al terminar:**
  - `mecanicas/jefe_mago_negro.md` (la fase 1 en el tramo 3, resurrecciones, tope a 30; «Muestra» sigue), `enemigos.md` (alzarse de huesos, escoltas, papeles), `vida_muerte_reaparicion.md` (muerte en la cámara), `tutorial.md` (el tramo 3 ya no está vacío; `cinematica_mago_vista`), `curacion_y_esperanza.md` (activo en la cámara), `mundo_continuo.md` (cámara de la llama con jefe).
  - `estructura/escenario_tramos.md` (`CombateMagoNegro`, `SelloBrasas`, `HiloResurreccion`, `MapaCamara` ampliado, `TramoCamara`), `personajes.md` (`Enemigo`, `CuentasResurreccion`, `PlanEscolta`, `EscoltaMago`), `escenario_objetos.md` (`SelloBrasas`), `pruebas.md` (guiones y unitarias nuevos), `nucleo.md` (`EstadoJuego.cinematica_mago_vista`).
  - `INDICE.md` de mecánicas y estructura: palabras clave nuevas (ritual, corro, sello, brasas, resurrección, escolta, hilo, anillo).
  - `docs/niveles/tutorial_03_prompt.md`: anotar L1–L3 sin escudo si Álvaro lo confirma.
- **Corregido durante el refinado:** nada (las fichas leídas coinciden con el código).

## Arte y sonido

- **Arte:** todo por código (sin Blender): `SelloBrasas` (llamas con corazón violeta, brasas, luz), hilo violeta (malla fina emisiva), anillo de cuenta, farolillo del mago, luz de la llama de la pila. Se reusa el modelo del mago negro y sus 16 clips sin tocar los `.glb` (`reposo`, `elevarse`, `lanzar`, `flotar`, `aturdido`, `conjuro_grande`). Si el giro con los ojos ×3 no se lee como «molesto», se anota como pendiente de arte el clip `fastidio` (§4 ④).
- **Sonido:** reusar los existentes (`huesos`, `impacto`, `bloqueo_espada`, etc.); cántico y chasquido: solo si ya hay un sonido equivalente; si no, se anota en `tutorial_03_audio.md` y no se descarga nada.
- Capturas/GIF de verificación: cinemática, el hilo y el anillo, una resurrección cortada, los sellos.

## Plan de implementación

1. `MapaCamara`: constantes del corro, puestos, umbral y sellos; `prueba_mapa_camara` ampliada; `EstadoJuego.cinematica_mago_vista`.
2. `CuentasResurreccion` (pura) + `prueba_cuentas_resurreccion` (validada rompiendo el umbral de 5,5 y el reinicio a 0).
3. `PlanEscolta` (pura) + `prueba_plan_escolta`; `EscoltaMago`.
4. `SelloBrasas` suelto (con guion mínimo: arde, apaga, empuja 0,3 m, no hace daño).
5. `Enemigo.alzarse_de_huesos()` + `cancelar_alzarse()` + el montón de huesos, el anillo y el hilo (`HiloResurreccion`); comprobado en un guion con un esqueleto.
6. `CombateMagoNegro`: corro y nueve esqueletos en `GUION` en el tramo 3; `TramoCamara` los crea (con `apagar()` para los guiones de recorrido: `t3_recorrido`/`t3_limites` deben seguir verdes). Guion `t3_ritual` (parte del corro).
7. Cinemática y entrada corta; guion `t3_ritual` completo. **PARADA 1:** GIF de la cinemática a Álvaro.
8. Fase 1: papeles, bola cada 8 s, un solo fuego, herir al mago (aturdido, tope, retirada, hilos rotos). Guion `t3_fase1`.
9. Resurrecciones con el hilo y el anillo, cancelables; aviso `t3_ve_a_por_el`. Guion `t3_resurreccion`. **PARADA 2:** GIF de una resurrección cortada.
10. Tope a 30; muerte y reinicio absoluto. Guion `t3_muerte_jefe`.
11. `pruebas.bat cambios` en verde; `tutorial_rendimiento` con el corro (≥ 60 fps).
12. Actualizar el conocimiento (fichas de «Conocimiento» e índices).

## Criterios de aceptación

- [x] **CA1** — Antes del trigger el mago está de espaldas en (20, 19,7) y los nueve en los sitios de la tabla, quietos y mirando a la pila, sin reaccionar al caballero. · *Cómo:* guion `t3_ritual` (posiciones y estado `GUION`).
- [x] **CA2** — La cinemática dura 6,6 s con los tiempos de la tabla (todos exportados), deja control e invulnerabilidad como estaban, no se repite (`cinematica_mago_vista`) y tras morir la entrada dura 1,0 s sin barras. · *Cómo:* guion `t3_ritual` (instantes de cada hito) y `t3_muerte_jefe`; GIF para Álvaro.
- [x] **CA3** — `SelloBrasas`: el de salida arde siempre; el de entrada arde al empezar el combate y se apaga al morir el caballero; empujan 0,3 m y no hacen daño; la colisión mide 3 m. · *Cómo:* guion `t3_ritual`/`t3_muerte_jefe`.
- [x] **CA4** — Fase 1: el mago está en B1/B2/B3, lanza una bola cada 8 s (la primera a los 4 s) de 6 m/s y 1 de daño, y la bola se puede devolver. · *Cómo:* guion `t3_fase1`.
- [x] **CA5** — L1–L3 persiguen por toda la sala; L4 y L5 siguen al mago y solo pelean a < 4,5 m de él; L6–L9 tiran de uno en uno cada 3,0 s (3,5 s con ≤ 2 vivos). · *Cómo:* guion `t3_fase1` + `prueba_plan_escolta`.
- [x] **CA6** — Nunca hay dos tajos ni dos fuegos a la vez (muestreando cada fotograma durante una fase 1 de ≥ 60 s con los nueve). · *Cómo:* guion `t3_fase1`.
- [x] **CA7** — Un esqueleto caído sale del suelo a los 10 s con vida llena, con hilo a los 8,5 s y anillo; herir al mago devuelve todas las cuentas a 0, rompe los hilos y vuelve a hundir al que se estuviera alzando. · *Cómo:* `prueba_cuentas_resurreccion` + guion `t3_resurreccion`; GIF.
- [x] **CA8** — Herir al mago: aturdido 3 s, tope de 5 de daño, el 5.º lo despide y corta el aturdimiento; al recuperarse se retira a B de más lejos del caballero en 1,2 s con sus dos escoltas. · *Cómo:* guion `t3_fase1`.
- [x] **CA9** — Los nueve sortean esperanza (también tras revivir); el aviso `t3_ve_a_por_el` sale tras 3 resurrecciones o 25 s sin herirle y se quita al herirle. · *Cómo:* guion `t3_resurreccion` (semilla fija).
- [x] **CA10** — A 30 de vida: mago invulnerable en el centro, esqueletos en pie desmoronados sin sortear, cuentas e hilos parados, sellos y barra en pantalla. · *Cómo:* guion `t3_fase1`.
- [x] **CA11** — Morir en la cámara: se reaparece en el memorial de K (o CP5), la sala vuelve al corro con los nueve en pie y el jefe de espaldas con la vida llena, sello de entrada apagado, barra y proyectiles fuera; los magos del foso siguen muertos; esperanza y llamitas conservadas; al cruzar el umbral, entrada corta sin cinemática. · *Cómo:* guion `t3_muerte_jefe`.
- [x] **CA12** — `pruebas.bat cambios` sin fallos, sin `ERROR` de Godot ni fugas; `prueba_conocimiento` en verde (archivos nuevos en su ficha); `t3_recorrido` y `t3_limites` siguen verdes con la sala poblada (`apagar()`). · *Cómo:* `pruebas.bat cambios`.
- [x] **CA13** — Se entiende sin texto que es él quien los levanta y que herirle lo corta; la pelea se siente justa. · *Cómo:* lo valida Álvaro jugando.

## Pruebas

- **Unitarias nuevas:** `prueba_cuentas_resurreccion` (alta, hilo a 5,5, en pie a 7, `herir_jefe`, `pausar`/`vaciar`, varias cuentas a la vez), `prueba_plan_escolta` (punto, cuándo pelea), ampliar `prueba_mapa_camara` (corro y puestos dentro de lo transitable, trigger y sellos).
- **Guiones nuevos:** `t3_ritual`, `t3_fase1`, `t3_resurreccion`, `t3_muerte_jefe`.
- **Se rompe a propósito para validar cada una:** el umbral de 8,5 s del hilo y el reinicio a 0 al herir (unitaria); la cadencia del tajo y el chequeo de un solo fuego (quitar `retrasar`/espera y ver caer el guion); el reinicio de la sala al morir (dejar un esqueleto sin `revivir`); el trigger de la cinemática (saltar el flag).
- **No debe romperse:** `muestra_mago_*`, `t2_foso_*`, `arena`, `bloqueo_fuego`, `tutorial_rendimiento`, `esperanza_enemigos`.

## Riesgos

- **Tamaño (L).** Es la tarea más grande del tutorial 03: dos paradas (GIFs) para validar a medio camino; si el paso 8–9 se hace demasiado largo, se parte en implementada «ritual» e «fase 1» dejando el estado en `PROGRESO.md`.
- **Coste de CPU:** diez enemigos con luces, hilos y anillos; se mide en el paso 11.
- **Fluidez de las escoltas** (que no atasquen a L1–L3 ni corten el paso al caballero): `separacion` de `Esqueleto` y la capa de enemigos ya lo resuelven en grupo; se ajusta en jugando.
- **Interacción de la bola del jefe con los esqueletos** (atraviesa y hiere): ya está en `mago-negro-jefe`; aquí puede matar esqueletos propios con la devuelta, lo que alimenta las resurrecciones; es el efecto buscado y se mide.
- **Encierro del jugador a 30 de vida:** aceptado por Álvaro; si en pruebas jugando confunde, es una línea mover el aviso a Reiniciar.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valores por defecto aceptados: L1–L3 sin escudo; entrada corta con 1 s de invulnerabilidad; espera máxima de 3 s del mago por «un solo fuego».

## Historial

- 2026-12-19 — creada tras una primera sesión (2026-12-18) que se detuvo por falta de `mago-negro-jefe`, ya fusionada en `main`. Álvaro eligió: a 30 de vida se desmoronan los vivos y se queda encerrado; sí al anillo de cuenta.
- 2026-12-19 — implementada: ritual (④), fase 1 (⑤), resurrecciones, tope a 30 y muerte con reinicio; guiones `t3_ritual`, `t3_fase1`, `t3_resurreccion`, `t3_muerte_jefe`. Álvaro aprobó los tiempos de la cinemática, pidió el hilo como rayo fino e inestable y subió la resurrección de 7 a 10 s (huesos a 6 s, hilo a 8,5 s). `pruebas.bat cambios` en verde.
