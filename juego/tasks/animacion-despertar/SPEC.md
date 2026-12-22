# Animación del despertar (cinemática de apertura del tutorial)

- **Tarea:** `animacion-despertar`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Vamos a meterle una animación al caballero al comienzo del todo, cuando despierta en el campamento. Debe comenzar tirado en el suelo, como hasta ahora, la cámara cinemática se centra en él. Se despierta despacio, se levanta con dificultad, camina un par de pasos hacia la hoguera cojeando, con un brazo agarrándose el hombro, mira a sus amigos caídos, niega con la cabeza, adopta su pose normal, desaparece la cinemática y comienza el juego.

## Resumen

Se sustituye el despertar actual (el clip `caer_bocabajo` reproducido al revés en 2,1 s y el control devuelto al instante) por una
cinemática de ≈ 16 s con clips propios: despertar y levantarse con dificultad, marcha cojeando con la mano izquierda en
el hombro derecho, mirar a los caídos y negar con la cabeza. Termina en la pose normal del caballero sin armas y devuelve
el control; entonces sale el aviso «Moverse», como hoy.

## Experiencia de juego buscada

Lentitud, peso y dolor: el tono «dark souls cozy» empieza con un superviviente que apenas se tiene en pie y que lamenta a
los suyos sin una palabra. Sin diálogo ni texto en pantalla. Barras de cine durante toda la secuencia. Se oyen la respiración,
un quejido, el crujir de la armadura y pasos pesados. No se puede saltar (decisión de Álvaro).

## Alcance

- **Incluye:** 4 clips nuevos del caballero (Blender); la cinemática (guion, cámara, barras, sonido); una sola vez por partida;
  actualizar el guion `tutorial_inicio` y las fichas.
- **No incluye:** poder saltarla; cambiar los beats ② y ③ (recoger armas, salida); diálogos; cambiar el modelo del caballero;
  repetirla al morir y reaparecer.

## Diseño

### Línea de tiempo (≈ 16 s, todo ajustable)

| t (s) | Qué pasa | Cámara |
|---|---|---|
| 0–2 | Tendido bocabajo, inmóvil. Fundido desde negro (el actual, `t_fundido` 2 s). Respiración lenta. | Toma cercana desde la hoguera (la actual: `toma_alto` 4,5 m, inclinación 58°) |
| 2–6 | **`despertar`**: se mueve un dedo, respira hondo, levanta la cabeza, se apoya en los antebrazos. Quejido. | La toma se abre despacio hacia el encuadre normal (`t_toma`) |
| 6–10 | **`levantarse_dificil`**: de bruces a cuatro apoyos, de rodillas, un pie, de pie tambaleándose; la mano izquierda va al hombro derecho al final. Armadura. | Encuadre normal siguiéndole |
| 10–13 | **`cojear`** (bucle): dos o tres pasos hacia la hoguera (≈ 2 m, de (11, 40) hacia (12, 37), parando a ≈ 2 m de ella). Velocidad ≈ 0,6 m/s, mucho menos que `vel_caminar`. | Sigue al caballero |
| 13–16 | **`lamentar`**: se detiene, gira la cabeza hacia los caídos (`Cuerpo1` y `Cuerpo7`, al oeste), niega despacio con la cabeza, baja la mano del hombro y vuelve a su pose normal. | Sigue; las barras se retiran en los últimos 0,5 s |
| 16 | Control devuelto (`levantado`); sale el aviso «{mover} Moverse». | Cámara normal |

### Reglas

- **Pose final:** la normal sin armas (brazos sueltos): se enlaza con el reposo que use el caballero con `equipo.empezar_sin_armas()`; el
  implementador comprueba cuál es (`reposo_libre` o el de `Animador`).
- **Una sola vez por partida:** bandera `EstadoJuego.despertar_visto` (como `cinematica_foso_vista`, ver `estado_juego.gd`). Se
  pone a `true` al empezar la cinemática y se reinicia con el resto del estado de partida. Tras morir y reaparecer en el inicio no vuelve a salir.
- **Sin control mientras dura:** `tomar_control()` hasta el final. Ni se salta ni se corta por entrada.
- **Menú de pausa:** la pausa congela la cinemática sin romperla (la cinemática usa solo `_physics_process` y el tiempo del juego, como `SecuenciaRuinas`).
- **Beats ② y ③ no cambian.** `omitir()` sigue valiendo para los guiones del piloto que no prueban el principio.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Duración total | ≈ 16 s | sí | `@export` de `TutorialInicio` (grupo «① Despertar») |
| Velocidad al cojear | 0,6 m/s | sí | `GuionJugador.caminar_a(p, velocidad)` |
| Distancia andada | ≈ 2 m (hasta ≈ 2 m de la hoguera) | sí | `@export` |
| Fotogramas (24 fps) | `despertar` ≈ 96 · `levantarse_dificil` ≈ 96 · `cojear` ciclo ≈ 36 (bucle) · `lamentar` ≈ 72 | sí | `ANIMS` en `animaciones_v3.py` |

### Casos límite

- **Morir:** imposible durante la cinemática (no hay enemigos). Si se reaparece luego, no se repite.
- **Pausa o menú:** ver arriba. Con mando o teclado no hay nada que pulsar (no se salta).
- **Reiniciar la partida / elegir otra vez el tutorial desde el menú:** es una partida nueva, así que se vuelve a ver.
- **Guiones del piloto y `-- --tutorial` con atajos (`inicio`, `combate`, …):** `omitir()` apaga la cinemática; los que prueban el principio (`tutorial_inicio`) la esperan.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Repetición | Una vez por partida, no saltable | Saltable al mantener un botón: Álvaro prefiere la cinemática entera | Álvaro |
| Duración | ≈ 16 s, lenta | Ágil (10 s) y larga (22 s) | Álvaro |
| Troceado | Una tarea con punto de control tras los clips | Dos tareas | Álvaro |
| Lado | Mano izquierda al hombro derecho; cojea de la pierna izquierda | El lado contrario | Álvaro |
| Clips en Blender, no proceduralmente en Godot | Python/Blender (`animaciones_v3.py`) | Mover huesos a mano desde GDScript: viola «arte como código» | Claude |
| Barras de cine toda la secuencia | `Cine.barras(true)` | Sin barras: no se lee como cinemática | Claude |
| Sonido | Con los WAV que haya; si falta uno, se genera con las utilidades de audio y se lo señala a Álvaro | Texto o voz | Claude |

## Impacto en lo existente

- `GuionJugador.tumbar()/levantarse()` y su `FOTOGRAMA_TENDIDO` siguen valiendo para la muerte y otras escenas; el despertar nuevo es otro
  camino (`despertar_cinematico()`), no cambia el viejo.
- `t_levantarse_solo`, `ritmo_levantarse` y el aviso `{mover}`: el primero deja de usarse en el despertar nuevo (se queda para `omitir`/depuración si algo lo usa; si no, se borra).
- Pruebas: el guion `tutorial_inicio` espera hoy a levantarse a los 4 s; hay que cambiarlo para esperar al final de la cinemática (o a `levantado`).
- El caballero crece en clips: vigilar el presupuesto de `.glb` (no afecta a triángulos) y el orden de `ANIMS`.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/personajes/caballero/animaciones_v3.py` | 4 clips nuevos antes de `rodar`: `despertar`, `levantarse_dificil`, `cojear`, `lamentar` |
| `arte/personajes/caballero/comprobar_choques.py` | Medir los clips nuevos (mano–yelmo, escudo ausente) |
| `juego/arte/caballero/caballero_v3_animado.glb` | Regenerado (no a mano) |
| `juego/scripts/escenario/tutorial_inicio.gd` | `_empezar()`, `_physics_process()`, nuevo `_cinematica()` por fases |
| `juego/scripts/personajes/guion_jugador.gd` | Reproducir clips por nombre y andar cojeando (usa `caminar_a`) |
| `juego/scripts/personajes/animador.gd` | Que los clips nuevos puedan fijarse con el control tomado |
| `juego/scripts/nucleo/estado_juego.gd` | `despertar_visto` (y su reinicio) |
| `juego/pruebas/` guion `tutorial_inicio` | Esperar al final de la cinemática |

## Conocimiento

- **Leer para implementar:** `mecanicas/tutorial.md` (beat ①), `mecanicas/camara_y_fijado.md`, `estructura/escenario_niveles.md` (`TutorialInicio`), `estructura/arte_reglas.md` (obligatoria), `estructura/arte.md`, `estructura/jugador.md` (`GuionJugador`), `estructura/pruebas.md`.
- **Actualizar o crear al terminar:** `mecanicas/tutorial.md` (beat ① nuevo), `estructura/escenario_niveles.md` (`TutorialInicio`), `estructura/jugador.md`, `estructura/arte.md` (clips nuevos), `estructura/pruebas.md`, `mecanicas/INDICE.md` (palabras clave: cojear, despertar cinemático).
- **Corregido durante el refinado:** nada.

## Arte y sonido

- **Clips** (24 fps, en el sitio, todos antes de `rodar` en `ANIMS`; parten de la pose final de `caer_bocabajo`): `despertar`, `levantarse_dificil`, `cojear` (bucle, mano izquierda al hombro derecho, cuerpo escorado, paso corto), `lamentar` (cabeza hacia el oeste, negar dos veces, soltar el hombro, terminar en el reposo sin armas).
- Mide con `comprobar_choques.py`: mano izquierda–hombrera/yelmo, antebrazo–yelmo al llevar la mano al hombro (la cabeza es el 50 %: lo más probable es que el brazo corte el yelmo), cuerpo–suelo al levantarse (ya hay un cruce de ~7 cm en `caer_bocabajo`: mide el exceso).
- **Punto de control:** GIF y fotogramas clave de los 4 clips; Álvaro los aprueba antes de integrarlos.
- **Sonido:** respiración, quejido (×2), crujir de armadura al levantarse, pasos pesados (ya hay pasos por pies; usar los de menor volumen o un tono cojo), un suspiro al negar.

## Plan de implementación

1. Leer `arte_reglas.md` y `arte.md`; crear los 4 clips en `animaciones_v3.py`, medir choques y regenerar el `.glb` (importación con `importar_personaje.gd`).
2. **Punto de control:** enseñar a Álvaro los clips en GIF y fotogramas clave y esperar su visto bueno (si hay retoques, iterar aquí).
3. `EstadoJuego.despertar_visto` y su reinicio, con prueba unitaria.
4. `TutorialInicio`: la cinemática por fases (tiempos, cámara, barras, andar a la hoguera, mirar a los caídos, devolver control).
5. Sonido de la cinemática.
6. Adaptar `tutorial_inicio` y las pruebas que dependan del despertar; romper la cinemática a propósito para validarlas.
7. Capturas/GIF del conjunto en el juego para Álvaro.
8. Actualizar el conocimiento (fichas de «Conocimiento»).

## Criterios de aceptación

- [x] **CA1** — Los 4 clips existen y encadenan sin saltos desde la pose tendida hasta el reposo · *Cómo se comprueba:* GIF y fotogramas clave que ve Álvaro — evidencia: hojas en `recursos/`; Álvaro aprobó los clips
- [x] **CA2** — Todas las holguras de `comprobar_choques.py` en los clips nuevos son ≥ 0, o sin exceso sobre las preexistentes · *Cómo se comprueba:* `comprobar_choques.py` — evidencia: manos–cabeza ≥ 0,2 cm y cuerpo–suelo ≥ −0,0 cm (ver PROGRESO)
- [x] **CA3** — La cinemática dura 16 s ± 1 y no se puede saltar · *Cómo se comprueba:* guion `tutorial_inicio` — evidencia: guion `tutorial_inicio` (40 bien)
- [x] **CA4** — El control se devuelve solo al final y el aviso «Moverse» sale entonces · *Cómo se comprueba:* guion `tutorial_inicio` — evidencia: guion `tutorial_inicio` (40 bien)
- [x] **CA5** — Tras morir y reaparecer, no se repite; en una partida nueva, sí · *Cómo se comprueba:* guion del piloto + unitaria de `EstadoJuego` — evidencia: guion `tutorial_inicio` (40 bien)
- [x] **CA6** — Las barras de cine entran al empezar y salen al terminar · *Cómo se comprueba:* guion del piloto — evidencia: guion `tutorial_inicio` (40 bien)
- [ ] **CA7** — Se ve bien a ojo (lentitud, cojera, mirada a los caídos, negar) · *Cómo se comprueba:* lo valida Álvaro jugando
- [x] **CA8** — `pruebas.bat cambios` en verde, sin fugas ni `ERROR` · *Cómo se comprueba:* `juego/pruebas/resultado.txt` — evidencia: `pruebas.bat cambios` TODO BIEN, 0 fallos (702 s)

## Pruebas

- Guion `tutorial_inicio` modificado (espera la cinemática); se rompe a propósito dejando la cinemática sin devolver el control y comprobando que falla.
- Unitaria de `EstadoJuego` (o la existente del estado): `despertar_visto` se reinicia con la partida.
- Sin guion nuevo: las comprobaciones de la cinemática van en `tutorial_inicio`.

## Riesgos

- **Arte, lo caro:** la mano al hombro con esta cabeza puede cruzar el yelmo; puede hacer falta iterar varias veces.
- Añadir clips cambia el reposo del `.glb` si se pone mal el orden en `ANIMS` (lección aprendida en `arte_reglas.md`).
- El tiempo del tutorial al arrancar: 16 s sin jugar al empezar pueden cansar a quien reinicie mucho; se asume (decisión de Álvaro).

## Preguntas abiertas

- Ninguna. Valores por defecto: los de la tabla; el lado de la cojera se confirmó con Álvaro.

## Historial

- 2026-12-21 — creada.
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementada (CA7 pendiente de Álvaro). Cambios sobre el SPEC: la mano va al pecho/hombro derecho por delante (la cabeza gigante se metía en la gola); `t_toma` 6 s en vez de 3.
