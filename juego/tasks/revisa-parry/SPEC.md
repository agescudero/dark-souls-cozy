# Revisar el bloqueo del parry fallido

- **Tarea:** `revisa-parry`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-09 · **Última revisión:** 2026-12-10

## Petición original

> Revisar la congelación del parry si se falla. Ahora mismo, si estás cubierto y pulsas atacar antes de tiempo, el
> parry se anula (creo que dos segundos). Creo que es demasiado, y en ocasiones frustra porque directamente parece que
> el parry no funciona. Habría que recortar ese retraso de activación un poco, lo justo para que no funcione si se
> machaca atacar, pero no frustre si se ha fallado, que parezca que no funciona.

(El nombre llegó como `REVISA_PARRY`; normalizado a `revisa-parry`.)

## Resumen

Cuando el parry se falla, queda desactivado mucho menos tiempo: **0,75 s en vez de 2,0 s**. Machacar el botón sigue
sin servir, porque cada pulsación con el parry desactivado reinicia la cuenta. Además, cuando la ventana se cierra
sin que llegue ningún golpe, suena un «tac» discreto del escudo. Así el jugador sabe que se ha adelantado y no le
parece que el juego le ignora.

## Experiencia de juego buscada

- Si te adelantas, ese tajo solo se bloquea: te comprometiste antes de tiempo y lo pagas. Pero **el tajo siguiente ya
  se puede devolver**. Hoy, 2 s de bloqueo se comen el siguiente ataque y a veces el otro (los esqueletos atacan como
  mucho cada 1 s), y parece que el parry no funciona.
- Si machacas atacar con la guardia alzada, nunca hay parry: solo se bloquea (como hoy).
- Al fallar suena un «tac» seco y apagado (madera y metal amortiguados), más bajo que un bloqueo. No hay destello ni
  texto. Castigar sin frustrar: el fallo se entiende y no se siente como un error del juego.

## Alcance

- **Incluye:**
  - bajar `enfriamiento_parry` de 2,0 a 0,75 s;
  - un sonido nuevo cuando el parry falla, con su señal en `Jugador`;
  - ajustar el guion `ajustes`;
  - corregir `juego/README.md`, que decía 0,5 s.
- **No incluye** (que nadie lo cambie por su cuenta):
  - la ventana de parry (0,3 s);
  - la ventana de defensa perfecta (0,2 s);
  - el contraataque y el daño;
  - el parry del aliado del tutorial (es de guion, `Aliado`);
  - avisos visuales del fallo (destello o parpadeo: Álvaro eligió solo sonido).

## Diseño

Reglas (las de hoy, con el valor nuevo y el aviso):

1. Con la guardia alzada (estado `LIBRE` con `guardia_alta`, o `BLOQUEO` con *defender* pulsado), atacar no ataca:
   abre la ventana de parry de `ventana_parry` = 0,3 s (sin cambios).
2. Si un golpe cuerpo a cuerpo cubierto llega con la ventana abierta, hay parry (sin cambios).
3. **Parry fallido:** si la ventana se agota sin golpe, el parry queda desactivado `enfriamiento_parry` = **0,75 s**
   (antes 2,0). En ese momento se emite la señal nueva `parry_fallido` y suena el evento `parry_fallido`.
4. **Machacar** (sin cambios en la regla): si se pulsa atacar con la ventana abierta o con el parry desactivado, la
   ventana se cierra y la desactivación **vuelve a empezar desde cero** (0,75 s). **Esto no suena ni emite la señal**:
   machacando no se oiría una ráfaga de «tacs». El aviso es solo para el fallo honesto: la ventana se agota en vacío.
5. Durante la desactivación, un golpe cubierto se bloquea normal. La defensa perfecta sigue funcionando: depende de
   cuándo se alzó el escudo, no de la ventana de parry (sin cambios).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Desactivación tras fallar | 0,75 s (antes 2,0) | sí (`@export`) | `Jugador.enfriamiento_parry` |
| Ventana de parry | 0,3 s | sin cambios | `Jugador.ventana_parry` |
| Volumen del aviso | −8 dB (como `curar_no`) | sí | `Sonidos.EVENTOS[&"parry_fallido"]` |

Cálculo que respalda el valor:
- Un tajo de esqueleto tarda ≈ 0,58 s desde que empieza hasta el impacto: fotogramas 0–5 a ritmo 0,5 y 5–9 a ritmo 1,
  a 24 fps.
- Si pulsas en cuanto empieza el tajo, la ventana muere 0,28 s antes del impacto y la desactivación dura hasta
  ≈ 0,47 s después. Ese tajo se bloquea, y el siguiente (≥ 1 s después del anterior) ya admite parry.
- Machacando a 10 pulsaciones por segundo, la ventana está abierta ≈ 3 % del tiempo (la prueba exige < 15 %).

### Casos límite

- **Pulsación doble rápida** (dos toques en < 0,3 s): el segundo cierra la ventana y desactiva el parry 0,75 s, sin
  sonido. Es la regla antimachaque. Queda aceptada así.
- **La ventana se agota sin la guardia alzada:** por ejemplo, abres la ventana y ruedas, te hieren por la espalda o
  sueltas el escudo. La desactivación se aplica igual (como hoy), pero **sin sonido ni señal**: el «tac» solo suena si,
  al agotarse la ventana, el caballero sigue con la guardia alzada (`guardia_alta`, o estado `BLOQUEO`). Así no suena
  un «tac» de escudo en mitad de una voltereta o de un golpe recibido.
- **Parry con éxito:** la ventana se cierra por el golpe (`_parry` / `_defensa_perfecta`). No hay desactivación ni
  sonido (sin cambios).
- **Cambiar de equipo sin escudo:** `equipar` pone `_t_parry = 0` y la ventana no «se agota». No hay desactivación ni
  sonido (sin cambios).
- **Pausa y menús:** el tiempo de física se para; no cambia nada.
- **Reiniciar o morir:** la escena se recrea o el caballero no está vivo; no cambia nada. Si la ventana se agota ya
  muerto, no suena (no hay guardia alzada).
- **Teclado y mando:** las mismas acciones (*defender* + *atacar*). No depende del dispositivo.
- **Equipo:** solo con escudo hay guardia. Con bastón o sin arma, el «parry» es desviar y aturdir
  (`_defensa_perfecta`), y el fallo funciona igual.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Duración de la desactivación | 0,75 s | 2,0 s (se come el tajo siguiente, frustra); 0,5 s (Claude la recomendaba; Álvaro prefiere algo más severo); 1,0 s (a veces aún pierdes el tajo siguiente) | Álvaro |
| Pulsar durante la desactivación | Reinicia la cuenta (como hoy) | Dejarla correr: machacando se abrirían ventanas ≈ 1/6 del tiempo y el parry saldría por suerte | Álvaro |
| Aviso del fallo | Solo sonido discreto | Sonido y destello en el escudo (más ruido visual); nada (el fallo seguiría pareciendo un error del juego) | Álvaro |
| Cuándo suena | Solo cuando la ventana se agota en vacío y con la guardia alzada | Que suene en cada pulsación durante la desactivación: una ráfaga de «tacs» al machacar | Claude |
| Comunicación hacia arriba | Señal `parry_fallido` en `Jugador`, además del sonido | Solo el sonido: el guion no puede comprobar que suena (`Sonidos` no deja rastro) | Claude |

## Impacto en lo existente

- `juego/scripts/personajes/jugador.gd`:
  - `enfriamiento_parry := 0.75`, con el comentario al día;
  - `signal parry_fallido`;
  - en `_physics_process`, donde hoy se detecta que la ventana se ha agotado (`_t_parry > 0.0 and _t_parry - delta <= 0.0`),
    emitir la señal y reproducir el sonido si hay guardia alzada;
  - el comentario de `_intentar_parry` al día.
- `juego/scripts/nucleo/sonidos.gd`:
  - evento nuevo en `EVENTOS`: `&"parry_fallido": ["Parry fallido: tac seco y apagado del escudo, madera y metal amortiguados (shield tap, dull wood knock, muted)", -8.0]`;
  - su sonido provisional en `_provisional`: corto (≈ 0,08 s), algo más agudo y metálico que `curar_no` para que no se
    confundan, por ejemplo `_mezclar(_golpe_sordo(0.08, 230.0), _ruido_corto(0.02, 0.5, 0.3))`. El timbre exacto lo
    decide quien lo implemente.
- `juego/audio/LEEME.md` (y la carpeta `juego/audio/parry_fallido/` si las pruebas o el LEEME lo exigen; mira
  `prueba_proyecto.gd` y el guion `equipo`, que leen `EVENTOS`): añadir el evento con el mismo formato que los demás.
- `juego/pruebas/guiones/ajustes.gd`, paso 5: hoy espera 2,2 s antes del toque que vuelve a hacer parry. Pasa a
  comprobar la duración nueva (ver «Pruebas»).
- `juego/README.md`, apartado «Parry y defensa perfecta»: decía «0,5 s». Pasa a 0,75 s, más el aviso sonoro y la
  regla de que pulsar durante la desactivación la reinicia.
- `docs/esqueleto.md`: no cita la duración; sin cambios.
- **Otras specs:** `juego/tasks/tutorial-v1/SPEC.md` (en curso, en otra rama) cita «enfriamiento 0,5 s», un dato
  que ya era incorrecto, y «sin cambios» en `Jugador`. **No se toca desde esta tarea.** El tutorial no depende del
  valor: el parry funciona como en el resto del juego. Cuando se fusione, quien haga `/game-commit` puede corregir esa
  cifra.

## Arte y sonido

- No hay modelos ni animaciones.
- Sonido: evento nuevo `parry_fallido`, provisional sintetizado (ver arriba). Para cuando se pongan los WAV de Sonniss:
  «shield tap / dull wood knock», muy corto y apagado.

## Plan de implementación

1. **Prueba primero.** En `ajustes.gd`, paso 5, añade las comprobaciones nuevas (ver «Pruebas»). Con el código de hoy
   (2,0 s, sin señal) deben fallar.
2. En `jugador.gd`: `enfriamiento_parry := 0.75`, la señal `parry_fallido`, y la emisión y el sonido al agotarse la
   ventana con la guardia alzada. Comentarios al día.
3. En `sonidos.gd`: el evento y su sonido provisional. Luego `LEEME.md` de audio y la carpeta, si hace falta.
4. Rompe el código a propósito para validar cada comprobación (ver «Pruebas») y deshaz.
5. `juego/README.md` al día.
6. `pruebas.bat` en verde.
7. Álvaro lo prueba jugando (CA6).

## Criterios de aceptación

- [x] **CA1** — Al machacar atacar con la guardia alzada (10 por segundo, 3,2 s), nunca se ataca, la ventana está
  abierta < 15 % del tiempo y el tajo enemigo solo se bloquea · *Cómo se comprueba:* guion `ajustes` (comprobaciones de
  hoy, que siguen igual). ✓ en verde.
- [x] **CA2** — Tras un toque fallido (la ventana se agota en vacío), a los 0,6 s del cierre el parry sigue
  desactivado: **un toque y** un tajo cubierto devuelve `BLOQUEADO` · *Cómo se comprueba:* guion `ajustes`
  («0,6 s después del fallo el parry sigue desactivado»; con 0,3 s falla). Ver Historial: hace falta el toque.
- [x] **CA3** — Tras un toque fallido y ≥ 0,8 s sin pulsar, un solo toque justo antes del tajo vuelve a hacer
  `PARRY`. Con 2,0 s fallaría · *Cómo se comprueba:* guion `ajustes` («0,9 s sin pulsar tras el fallo…»; con 2,0 falla).
  Además: «pulsar con el parry desactivado reinicia la cuenta» (sin el reinicio falla).
- [x] **CA4** — Si la ventana se agota en vacío con la guardia alzada, se emite `parry_fallido` **una vez**. Pulsar
  durante la desactivación no la emite: machacando 3,2 s se emite como mucho una vez, cuando la primera ventana se
  agota, si llega a agotarse · *Cómo se comprueba:* guion `ajustes`, contando emisiones (emitirla al pulsar: 31 avisos,
  falla; no emitirla: 0, falla).
- [x] **CA5** — El evento `parry_fallido` existe en `Sonidos.EVENTOS` con su sonido provisional, y reproducirlo no da
  aviso de evento desconocido · *Cómo se comprueba:* `prueba_proyecto · sonidos` (23 eventos) y la batería sin `ERROR`.
- [ ] **CA6** — Jugando contra esqueletos, adelantarse una vez no deja sin parry el tajo siguiente; se oye el «tac» al
  fallar, y machacar no sirve · *Cómo se comprueba:* Álvaro jugando (demo, ruinas o arena).
- [x] **CA7** — `pruebas.bat` en verde y `juego/README.md` al día (0,75 s, aviso sonoro, la pulsación reinicia).
  ✓ 0 fallos (167 s); README, `juego/pruebas/LEEME.md` y `CLAUDE.md` al día.

## Pruebas

En el guion `juego/pruebas/guiones/ajustes.gd`, paso 5:

- Lo de hoy, sin cambios: machacar no ataca, la ventana se abre < 15 % y el tajo se bloquea (CA1).
- Nuevo (CA2, CA3, CA4), tras el machaque y una espera para que pase la desactivación:
  1. Conecta la señal `parry_fallido` a un contador.
  2. Un toque solo (pulsar y soltar), con la guardia alzada. Espera a que se agote la ventana (0,3 s y un margen).
     Comprueba que el contador sube a 1.
  3. Espera 0,6 s sin pulsar. Lanza un tajo cubierto con `recibir_golpe` y espera `BLOQUEADO`. Ojo: el bloqueo pone al
     caballero en `BLOQUEO`; espera a que vuelva a `LIBRE` si hace falta, sin pulsar atacar.
  4. Completa ≥ 0,8 s desde el cierre de la ventana. Un toque, y el tajo devuelve `PARRY`. Este paso sustituye a la
     espera de 2,2 s de hoy, y lo que viene detrás (un único contraataque) sigue igual.
  5. Durante el machaque del principio, cuenta también las emisiones: deben ser ≤ 1.

Romper a propósito, cada cosa por separado, y ver fallar su comprobación:
- poner `enfriamiento_parry` otra vez a 2,0 → falla CA3;
- ponerlo a 0,3 → falla CA2;
- quitar el reinicio al pulsar durante la desactivación (en `_intentar_parry`, no reasignar `_t_sin_parry` si ya
  era > 0) → falla CA1 (ventana abierta o parry al machacar);
- emitir la señal también en `_intentar_parry` → falla CA4;
- no emitir la señal → falla CA4.

## Riesgos

- **La fusión con `tarea/tutorial-v1`:** ambas ramas tocan `jugador.gd` y `README.md`. Son líneas distintas
  (constante y comentario) y el choque debería ser trivial.
- **Los tiempos del guion:** los tajos simulados con `recibir_golpe` no dependen de la animación, pero los estados
  `BLOQUEO` y `ATAQUE` del caballero sí. Deja márgenes de 1 a 2 fotogramas de física en las esperas.
- **El sonido provisional puede confundirse con `curar_no`:** dale un timbre distinto (más agudo y con algo de metal).

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-09 — Creada. Álvaro decide: 0,75 s, pulsar reinicia la cuenta y aviso solo sonoro.
- 2026-12-09 — Aprobada por Álvaro.
- 2026-12-10 — Implementada. CA1–CA5 y CA7 en verde; falta CA6 (Álvaro jugando). Desviación en la prueba: un tajo
  **sin pulsar** se bloquea siempre, haya desactivación o no, así que «a los 0,6 s aún desactivado» se mide con un
  toque y el tajo (`_toque_y_tajo`). Se añadió la comprobación de que pulsar con el parry desactivado reinicia la
  cuenta: la de CA1 no detectaba que se quitara el reinicio. El diseño no cambia.
