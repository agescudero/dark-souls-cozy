# Que machacar defender no dé defensas perfectas (y fuera el «tin» del esqueleto)

- **Tarea:** `parry-esqueleto`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-11 · **Última revisión:** 2026-12-11

## Petición original

> Actualmente, si machaco el botón de bloquear, cuando un esqueleto ataca, siempre sufrirá un parry de bloqueo. Hay
> que diseñar una estrategia para evitar que esto ocurra.
> Una propuesta es jugar con los tiempos en los que se alza el escudo y se baja. Actualmente ambos son muy rápidos. El
> de alzar el escudo está bien que sea rápido, es satisfactorio y premia los reflejos. Sin embargo, quizá podamos
> retrasar ligeramente la animación cuando se suelta el botón de proteger, para que no tenga tanto sentido machacar el
> botón para automatizar el parry.
> También, Los esqueletos con escudo hacen un "tin" cuando están defendiendo y se proponen a atacar para marcar una
> ventana de parry en ellos. Esto hace que, irónicamente, hacerles parry a ellos sea extremadamente sencillo. Habría
> que eliminar ese "tin". Solo el "tin", el resto de referencias visuales se mantiene.

(El nombre llegó como `PARRY_ESQUELETO`; normalizado a `parry-esqueleto`.)

## Resumen

El «parry de bloqueo» de la petición es la **defensa perfecta** del caballero (alzar el escudo < 0,2 s antes del
golpe: el enemigo rebota aturdido 2 s). Hoy **cada pulsación de *defender*** abre esa ventana de 0,2 s
(`jugador.gd`, `_leer_botones`: `_t_desde_guardia = 0.0`), aunque el escudo no haya llegado a bajar, y el escudo baja
en 0,1 s. Machacando a 6–8 pulsaciones/s, siempre que el escudo está arriba está «recién alzado»: defensa perfecta
garantizada.

Se arregla con dos reglas juntas:
1. **Bajada lenta:** al soltar *defender*, el escudo tarda **0,25 s** en bajar (sigue cubriendo mientras baja).
   Alzarlo sigue siendo instantáneo.
2. **Sin renovar:** la ventana de defensa perfecta solo se abre si el escudo se alza **desde abajo del todo**. Volver a
   pulsar mientras baja (o mientras está en alto) no la abre.

Machacando, el escudo ya no llega a bajar nunca: se queda alzado y todo se bloquea normal. Además se quita el sonido
«tin» (`aviso_parry`) del esqueleto con escudo al empezar a atacar; el brillo del canto del escudo y los ojos siguen.

## Experiencia de juego buscada

- **Alzar el escudo, igual de rápido que hoy:** el reflejo se premia. Pulsar una vez, justo antes del tajo, con el
  escudo abajo del todo, sigue dando la defensa perfecta.
- **Machacar *defender* = tener la guardia alzada:** bloqueas, te empujan, no aturdes a nadie. No hay castigo extra
  (no te hieren), solo pierdes la recompensa.
- **El escudo pesa al bajarlo:** al soltar se ve bajar en 0,25 s, no de golpe. Es un compromiso pequeño que da lectura
  (se ve que aún cubre) y no se siente torpe, porque **atacar, rodar o echar a correr cortan la bajada al instante**: la
  bajada solo castiga la defensa perfecta, no la ofensiva ni la huida.
- **Contra el esqueleto con escudo**, su ataque ya no suena: hay que mirarle (el canto del escudo brilla y los ojos se
  encienden). Leerle exige atención visual, no reaccionar a un sonido.

## Alcance

- **Incluye:**
  - bajada lenta de la guardia del caballero (lógica y animación);
  - la regla «sin renovar» de la ventana de defensa perfecta;
  - atacar, rodar y correr cancelan la bajada;
  - quitar el sonido `aviso_parry` del esqueleto con escudo (y el evento de `Sonidos`);
  - guion de prueba nuevo y ajuste de `contraparry`; docs al día.
- **No incluye** (que nadie lo cambie por su cuenta):
  - la velocidad de **alzar** el escudo (0,1 s de fundido, como hoy);
  - la ventana de defensa perfecta (0,2 s), la ventana de parry (0,3 s) ni su enfriamiento (0,75 s, tarea
    `revisa-parry`);
  - el brillo del canto del escudo y de los ojos del esqueleto (se quedan tal cual);
  - el sonido `aviso_ataque` (esqueleto del claro del tutorial, `avisa_con_sonido`) y el de la cinemática del aliado
    (`secuencia_ruinas.gd`): no son el «tin»;
  - la guardia de los enemigos (el `Animador` de los esqueletos sigue bajando su escudo en 0,1 s);
  - un enfriamiento de la defensa perfecta al estilo del parry (descartado: ver «Decisiones»).

## Diseño

### Reglas del caballero

1. **Escudo alzado.** `guardia_alta` es verdadera si se cumplen las condiciones de hoy (en el suelo, con escudo, armas
   sacadas: `funda.estado.permite_guardia()`) **y** además *defender* está pulsado **o** queda bajada
   (`_t_bajada > 0`).
2. **Bajada.** Al soltar *defender* con el escudo alzado en estado `LIBRE`, empieza la bajada: `_t_bajada =
   bajada_guardia` (0,25 s). Mientras dura:
   - el escudo **cubre** igual que alzado (bloqueo normal, mismo ángulo de 80°);
   - se avanza a `factor_guardia` (la mitad), coherente con lo que se ve;
   - **no** hay defensa perfecta nueva ni ventana de parry nueva (ver 3 y 5);
   - no se puede guardar las armas (como con la guardia alzada: `_puede_funda` ya lo impide).
3. **Ventana de defensa perfecta, sin renovar.** En `_leer_botones`, al pulsar *defender*, `_t_desde_guardia = 0.0`
   **solo si el escudo estaba abajo del todo** en ese momento: `not guardia_alta` (valor del fotograma anterior: con la
   bajada en curso o en `BLOQUEO`, `guardia_alta` es verdadera y la pulsación no renueva nada). El resto de lo que hace
   esa pulsación (pedir a la `Funda` que saque las armas) sigue igual.
4. **Volver a pulsar durante la bajada:** el escudo vuelve a estar alzado sin más (`_t_bajada = 0`, *defender*
   pulsado), sin ventana de defensa perfecta.
5. **Atacar durante la bajada** (*defender* ya suelto): ataque normal, **no** intento de parry. La bajada se corta
   (`_t_bajada = 0`, `guardia_alta = false`) y sale el ataque como si no hubiera guardia (espada: combo o estocada;
   bastón: bola). El intento de parry exige *defender* pulsado: en `_estado_libre`, la rama de `_intentar_parry` pasa
   a exigir `Input.is_action_pressed(&"defender")` (en `_estado_bloqueo` ya lo exige).
6. **Rodar durante la bajada:** rueda al instante (ya pasa: `_cambiar(RODAR)` pone `guardia_alta = false`); además
   `_t_bajada = 0`.
7. **Correr durante la bajada** (esquivar mantenido con dirección): corta la bajada y corre. Hoy `Carrera` no corre
   con `guardia_alta`; hay que hacer que la bajada no lo impida (cortarla cuando se cumplan las demás condiciones de
   correr). La estocada en carrera sigue exigiendo ≥ 0,3 s corriendo.
8. **Cualquier cambio de estado** que hoy baja la guardia (`_cambiar` a un estado que no es `LIBRE` ni `BLOQUEO`,
   saltar, quedarse sin suelo, aturdido, herido, muerto, guion, reaparecer, `equipar` sin escudo) pone `_t_bajada = 0`.
9. **Estado `BLOQUEO`** (tras parar un golpe): sin cambios. Si al volver a `LIBRE` *defender* ya no está pulsado, la
   bajada **no** empieza (el escudo baja como hoy, a 0,1 s): la bajada solo nace de soltar el botón en `LIBRE` con la
   guardia alzada. *Decisión de Claude:* así no se alarga el bloqueo ni se cuela un caso raro; machacando, el siguiente
   fotograma con *defender* pulsado ya está alzado y, como estaba en `BLOQUEO` (alzado), no renueva la ventana.
   Si quien implemente ve que esto deja un hueco explotable (escudo abajo un fotograma tras `BLOQUEO` y pulsación que
   renueva), que haga que el final de `BLOQUEO` sin *defender* pulsado arranque también la bajada, y lo anote.

### Animación

- La capa de guardia del `Animador` sube como hoy (fundido de 0,1 s) y **baja en `bajada_guardia`** (0,25 s) solo en el
  caballero: parámetro nuevo en `Animador`, p. ej. `var t_bajar_guardia := 0.1` (por defecto, el de hoy; los enemigos
  no cambian), y el `Jugador` lo pone a `bajada_guardia`.
- El `Jugador` manda `guardia_obj = 1` solo con *defender* pulsado y guardia posible; en la bajada, `guardia_obj = 0`
  y el `Animador` baja despacio. Así la animación llega abajo a la vez que acaba la lógica (± 1 fotograma).
- Si la bajada se corta (atacar, rodar, correr), la acción tapa la capa; para correr, que la capa baje a la velocidad
  de hoy (0,1 s) para no correr con el escudo medio alzado. El detalle lo decide quien implemente.

### Esqueleto con escudo

- `Esqueleto._avisar_parry()` deja de reproducir `aviso_parry`; el brillo `Efectos.brillo(_canto_escudo, ...)` se
  queda, también al repetirse tras el gesto de parry. Comentarios al día («brillo del canto del escudo», sin «tin»).
- El evento `aviso_parry` se **borra** de `Sonidos.EVENTOS` y de `_provisional` (no lo usa nadie más) y de
  `juego/audio/LEEME.md`. No existe carpeta `juego/audio/aviso_parry/`.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Bajada de la guardia | 0,25 s (6 fotogramas a 24 fps) | sí (`@export`) | `Jugador.bajada_guardia` |
| Subida de la guardia (fundido) | 0,1 s | sin cambios | `Animador` (hoy `delta / 0.1`) |
| Bajada visual (fundido) | = `bajada_guardia` en el caballero; 0,1 s en los demás | sí | `Animador.t_bajar_guardia` (nuevo) |
| Ventana de defensa perfecta | 0,2 s, solo desde escudo abajo | valor sin cambios | `Jugador.ventana_perfecta` |
| Velocidad durante la bajada | `factor_guardia` (0,5) | sin cambios | `Jugador` |

Cálculo de respaldo: machacando a ≥ 4 pulsaciones/s, entre soltar y volver a pulsar pasan < 0,25 s y el escudo no
baja nunca: 0 defensas perfectas. Para «colar» una hay que soltar, esperar ≥ 0,25 s con el escudo bajando y estar
desprotegido después; eso ya no es machacar, es jugar a acertar el tiempo, y fallar significa recibir el tajo.

### Casos límite

- **Pulsar una vez, con el escudo abajo, justo antes del tajo:** defensa perfecta, como hoy.
- **Mantener pulsado:** igual que hoy (ventana al alzar; luego bloqueo normal).
- **Soltar y recibir el golpe a los 0,1–0,2 s:** `BLOQUEADO` (antes, `HERIDO`). Es una mejora menor de
  defensa, aceptada: lo paga la velocidad reducida y la falta de defensa perfecta.
- **Bola de fuego del mago:** usa la misma ventana (`_t_desde_guardia <= ventana_perfecta`), así que machacando
  tampoco se devuelve; se bloquea. La devolución con parry (atacar con el escudo alzado) no cambia.
- **Flechas:** se bloquean durante la bajada como con el escudo alzado.
- **Golpe por la espalda durante la bajada:** no cubre (ángulo), como hoy.
- **Aturdido (`Aturdimiento`):** sigue poniendo `_t_desde_guardia = 99` al acabar; la bajada se cancela al entrar.
- **Armas guardadas:** no hay guardia ni bajada; pulsar *defender* las saca como hoy, y esa pulsación sigue contando
  como «escudo abajo», así que si se mantiene, al terminar de sacarlas el escudo sube con la ventana de esa pulsación
  (igual que hoy).
- **Sin escudo** (equipo): no hay guardia ni bajada.
- **En el aire:** no hay guardia (como hoy); saltar corta la bajada.
- **Pausa y menús:** el tiempo de física se para; la bajada también. Al volver, `ignorar_entrada` no toca la bajada.
- **Morir / reaparecer / reiniciar:** la bajada se pone a 0.
- **Guion del tutorial (`tutorial_inicio.gd` pone `guardia_alta` a mano):** no usa la bajada; no debe cambiar nada.
  Comprobar que la lógica nueva no pisa esa asignación (si `guardia_alta` se recalcula en `_estado_libre`, ese guion
  ya lo tiene en cuenta hoy).
- **Mando y teclado:** las mismas acciones; no depende del dispositivo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Estrategia antimachaque | Bajada lenta + la ventana solo se abre desde escudo abajo | Solo bajada lenta: si re-alzar durante la bajada renovara la ventana, machacar seguiría dando perfectas siempre. Enfriamiento como el parry: castiga sin que se vea, y sería otra regla oculta más | Álvaro |
| Duración de la bajada | 0,25 s (6 f) | 0,2 s: machacando lento (≈ 3/s) aún se colaría alguna. 0,35 s: pesado al pasar de defender a moverse | Álvaro |
| Atacar / rodar / correr durante la bajada | Cortan la bajada al instante; atacar es ataque normal | Atacar = intento de parry (el escudo aún se ve alzado): soltar defender y atacar rápido no atacaría | Álvaro |
| ¿Cubre durante la bajada? | Sí, bloqueo normal | No cubrir: la animación diría una cosa y la lógica otra | Claude |
| Velocidad durante la bajada | La de guardia (0,5) | Normal: correr con el escudo aún arriba se ve raro; son 0,25 s y se cortan moviéndose con correr o rodar | Claude |
| Fin de `BLOQUEO` sin defender pulsado | Baja a 0,1 s, sin bajada lenta | Bajada lenta también ahí: alarga el bloqueo sin necesidad (ver regla 9, con salida si resulta explotable) | Claude |
| El «tin» | Se borra el sonido y el evento `aviso_parry` | Dejar el evento sin uso: código muerto | Claude (Álvaro pidió quitar el sonido) |

## Impacto en lo existente

- `juego/scripts/personajes/jugador.gd`:
  - `@export var bajada_guardia := 0.25`, `var _t_bajada := 0.0`, y que baje con `delta` en `_physics_process`;
  - `_leer_botones`: `_t_desde_guardia = 0.0` solo si `not guardia_alta`;
  - `_estado_libre`: cálculo de `guardia_alta` con la bajada; detectar el soltar (`is_action_just_released` o
    comparar con el fotograma anterior) para arrancar la bajada; parry solo con *defender* pulsado; ataque y correr
    cortan la bajada;
  - `_cambiar`, reaparecer, `equipar`, aturdir: `_t_bajada = 0` donde hoy se pone `guardia_alta = false`;
  - `anim.guardia_obj` con *defender* pulsado (no con `guardia_alta`), y `anim.t_bajar_guardia = bajada_guardia` al
    preparar el animador;
  - comentarios al día (cabecera de la guardia, `_estado_libre`, `recibir_golpe`).
- `juego/scripts/personajes/animador.gd`: `t_bajar_guardia` (por defecto 0,1) en la mezcla de la capa de guardia.
- `juego/scripts/personajes/carrera.gd`: que la bajada no impida correr (regla 7).
- `juego/scripts/personajes/esqueleto.gd`: `_avisar_parry` sin sonido; comentarios (cabecera, líneas 14–17, 277, 414).
- `juego/scripts/nucleo/sonidos.gd`: fuera `aviso_parry` de `EVENTOS` y de `_provisional`.
- `juego/audio/LEEME.md`: fuera la fila de `aviso_parry`.
- `juego/pruebas/guiones/contraparry.gd`: CA9 pasa a comprobar que **no** suena `aviso_parry` y que brilla el canto.
- `juego/pruebas/LEEME.md`: fila de `contraparry` (sin «suenan `aviso_parry`») y fila del guion nuevo.
- `juego/README.md`: apartado «Parry y defensa perfecta» (bajada de 0,25 s, la ventana solo desde escudo abajo,
  machacar = bloqueo normal) y la línea 256 (sin «suena `aviso_parry`»).
- `docs/esqueleto.md` (línea 46: sin el «tin») y `docs/caballero.md` si describe la guardia.
- `CLAUDE.md`, «Estado actual»: «brilla el canto del escudo con un «tin»» → sin el «tin»; mencionar la bajada lenta
  en la línea de defensa perfecta.
- **Pruebas que pueden cambiar:** guiones que suelten y vuelvan a pulsar *defender* en < 0,25 s esperando una defensa
  perfecta (`combate`, `bloqueo_fuego`, `ajustes`, `contraparry`, `estrategia`, `tutorial_*`). Si alguno falla por
  eso, se ajusta su espera (escudo abajo del todo ≥ 0,3 s antes de pulsar), **no** la regla.
- Sin contradicciones con otras specs abiertas. `revisa-parry` (implementada) no se toca: la ventana de parry y su
  enfriamiento siguen igual.

## Arte y sonido

- Sin cambios en Blender ni en los `.glb`. La bajada es la capa de guardia existente con otro fundido.
- Sonido: se borra `aviso_parry`. No hay sonidos nuevos.

## Plan de implementación

1. **Pruebas primero:** guion nuevo `guardia_bajada` (ver «Pruebas») y cambio de CA9 en `contraparry`. Con el código
   de hoy deben fallar.
2. **Quitar el «tin»:** `esqueleto.gd`, `sonidos.gd`, `audio/LEEME.md`. `contraparry` en verde.
3. **Regla «sin renovar»** en `_leer_botones`. (Sola ya rompe el machaque a medias: se comprueba con el guion.)
4. **Bajada lógica** en `jugador.gd` (`_t_bajada`, cubrir, velocidad, cortes por atacar / rodar / correr / estados) y
   `carrera.gd`.
5. **Bajada visual** en `animador.gd` (`t_bajar_guardia`) y su conexión desde `Jugador`. Hoja de contactos de soltar
   la guardia (parado y andando) para enseñar a Álvaro.
6. Romper a propósito cada comprobación (ver «Pruebas») y deshacer.
7. Docs (`README`, `pruebas/LEEME`, `docs/esqueleto.md`, `docs/caballero.md`, `CLAUDE.md`).
8. `pruebas.bat` en verde; ajustar esperas de guiones viejos si hiciera falta (ver «Impacto»).
9. Álvaro lo prueba jugando (CA9).

## Criterios de aceptación

- [x] **CA1** — Machacando *defender* a 8 pulsaciones/s durante 3 s con tajos cuerpo a cuerpo de frente cada 0,5 s
  (`recibir_golpe` con un `Enemigo` atacante): **ninguno** devuelve `PARRY` y **ninguno** `HERIDO`; todos
  `BLOQUEADO`. · *Cómo se comprueba:* guion `guardia_bajada`.
- [x] **CA2** — Con el escudo abajo del todo (≥ 0,3 s sin pulsar), una sola pulsación y un tajo 0,1 s después →
  `PARRY` (defensa perfecta, enemigo aturdido). · *Cómo se comprueba:* guion `guardia_bajada`; `combate` sigue en verde.
- [x] **CA3** — Al soltar *defender*, `guardia_alta` sigue verdadera a los 0,2 s y es falsa a los 0,3 s; un tajo de
  frente a los 0,15 s del soltar → `BLOQUEADO`. · *Cómo se comprueba:* guion `guardia_bajada`.
- [x] **CA4** — Soltar, volver a pulsar a los 0,1 s y recibir un tajo 0,05 s después → `BLOQUEADO`, no `PARRY`.
  · *Cómo se comprueba:* guion `guardia_bajada`.
- [x] **CA5** — Soltar *defender* y pulsar atacar a los 0,05 s → el caballero pasa a `ATAQUE` (no abre ventana de
  parry) y `guardia_alta` es falsa; soltar y rodar → `RODAR` al instante; soltar y mantener esquivar con dirección →
  corre antes de 0,1 s. · *Cómo se comprueba:* guion `guardia_bajada`.
- [x] **CA6** — La capa de guardia del animador del caballero vale 0 a los 0,25 s (+ 1 fotograma) del soltar y está
  entre 0,2 y 0,8 a los 0,12 s; la de un esqueleto sigue bajando en 0,1 s. · *Cómo se comprueba:* guion
  `guardia_bajada` (leyendo el blend de la capa o el valor interno del `Animador`) y hoja de contactos para Álvaro.
- [x] **CA7** — Al empezar a atacar un esqueleto con escudo **no** suena `aviso_parry` y **sí** brilla el canto del
  escudo; `aviso_parry` ya no está en `Sonidos.EVENTOS`. · *Cómo se comprueba:* guion `contraparry` (CA9 cambiado) y
  `prueba_proyecto · sonidos`.
- [x] **CA8** — `pruebas.bat` en verde y docs al día. · *Cómo se comprueba:* batería.
- [ ] **CA9** — Jugando contra esqueletos con escudo, machacar defender ya no da defensas perfectas; una pulsación a
  tiempo sí; la bajada no se siente torpe. · *Cómo se comprueba:* Álvaro jugando (demo, ruinas y arena).

## Pruebas

Guion nuevo `juego/pruebas/guiones/guardia_bajada.gd` (demo, apartando enemigos como hace `ajustes`; tajos simulados con
`recibir_golpe` y un `Golpe` cuerpo a cuerpo cuyo atacante es un esqueleto apartado, como en `ajustes` paso 5), con
CA1–CA6. Dejar márgenes de 1–2 fotogramas de física en las esperas. Entre comprobaciones, esperar a que el caballero
vuelva a `LIBRE` y el enemigo aturdido se recupere o reiniciarlo.

Romper a propósito, cada cosa por separado, y ver fallar su comprobación:
- volver a poner `_t_desde_guardia = 0.0` en cada pulsación → fallan CA1 y CA4;
- `bajada_guardia = 0.0` → fallan CA1 (habría `HERIDO` o `PARRY`) y CA3;
- intento de parry durante la bajada (quitar la exigencia de *defender* pulsado) → falla CA5;
- no cortar la bajada al correr → falla CA5;
- `t_bajar_guardia` del caballero a 0,1 → falla CA6;
- dejar el `Sonidos.reproducir(&"aviso_parry", ...)` → falla CA7.

## Riesgos

- **Guiones viejos con pulsaciones rápidas de *defender*** pueden dejar de obtener la defensa perfecta. Se arreglan
  sus esperas, no la regla (ver «Impacto»).
- **El piloto simula botones con `Input.action_press/release`:** detectar el soltar con `is_action_just_released` puede
  no verse si se pulsa y suelta en el mismo fotograma; más robusto comparar con el estado del fotograma anterior.
- **Sensación de pesadez:** si al jugar se nota torpe, el ajuste es `bajada_guardia` (exportado), no quitar la regla
  «sin renovar» (que es la que de verdad corta el machaque).

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-11 — Creada. Álvaro decide: bajada lenta + la ventana de defensa perfecta solo desde escudo abajo; 0,25 s;
  atacar, rodar y correr cortan la bajada. Quitar solo el «tin» del esqueleto.
- 2026-12-11 — Aprobada por Álvaro (lanzó `/game-implement`). En curso.
- 2026-12-11 — Implementada. CA1–CA8 en verde (guion `guardia_bajada`, 11 comprobaciones; `contraparry` CA9;
  batería completa 0 fallos en 228 s). Hoja de la bajada: `arte/previews/guardia_bajada/hoja_bajada.png`. Falta CA9
  (Álvaro jugando). Desviaciones: (1) regla 9 — se tomó la salida prevista: al acabar `BLOQUEO` sin *defender*
  pulsado, el escudo **también** baja despacio, porque con la bajada rápida quedaba un fotograma con el escudo abajo
  tras cada bloqueo y la siguiente pulsación del machaque reabría la defensa perfecta; (2) el inicio de la defensa
  perfecta se detecta por flanco contra el fotograma anterior (no con «recién pulsado»), ver PROGRESO; (3) CA5
  «correr»: como la pulsación de esquivar solo cuenta como mantenida a los 0,25 s, se prueba con esquivar ya mantenido
  al soltar *defender* (corre en el mismo fotograma). El diseño no cambia.
