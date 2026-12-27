# Respuesta del menú de inicio y pantalla de carga

- **Tarea:** `menu-inicio`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-27 · **Última revisión:** 2026-12-27

## Petición original

> En el menú de inicio, necesitamos respuesta ante la selección. Ahora mismo se queda congelado mostrando el menu hasta
> que inicia el juego. Queremos:
> Respuesta del botón (que parpadee o algo similar)
> Respuesta sonora. Similar al de los souls al inciar partida.
> Fundido a negro que dure entre 1 y 2 segundos. Pantalla en negro con un "Cargando..." abajo a la derecha
> ?Barra de progreso? Es factible?

## Resumen

Al elegir una opción que arranca partida, el botón parpadea, suena un golpe solemne y la pantalla funde a negro con
«Cargando...» y una barra abajo a la derecha, hasta que el nivel entra fundiendo desde negro. «Reiniciar» usa la misma
pantalla. Para que la barra avance, el tutorial se construye **tramo a tramo** en vez de todo en un fotograma.

## Experiencia de juego buscada

Que pulsar «empezar» se sienta como un momento: respuesta inmediata (imagen y sonido en el mismo fotograma), el menú se
apaga con calma y la espera se ve viva. Tono Souls: campana grave con cola, negro, texto discreto.

## Alcance

- **Incluye:**
  - Parpadeo dorado del botón elegido y desvanecido del resto.
  - Evento de sonido `empezar_partida` (provisional sintetizado; una grabación en `juego/audio/empezar_partida/` lo sustituye).
  - Fundido a negro, «Cargando...», barra de progreso y fundido de entrada.
  - Todos los botones del menú con destino: Tutorial, Demo y los ocho saltos de «Avanzar».
  - «Reiniciar» (botón de la pausa y tecla R): misma pantalla, fundido corto y sin sonido.
  - Construcción del tutorial por tramos durante la carga.
- **No incluye:**
  - Acortar la carga en sí (es la tarea `arranque-suelo`).
  - Barra más fina que un paso por tramo (no se parte la construcción por dentro de cada tramo).
  - Rediseño visual del menú, ni sonidos en los menús de pausa y equipo.
  - «Continuará…» → demo, muerte y memorial: quedan como están.

## Diseño

### Secuencia desde el menú

1. **t = 0:** se acepta la opción. Suena `empezar_partida`, el botón empieza a parpadear en dorado, los demás botones y
   el título se desvanecen y el menú deja de admitir entradas.
2. **t = 0,4 s:** empieza el fundido a negro (1,2 s). Negro completo a t = 1,6 s.
3. **En negro:** abajo a la derecha, «Cargando...» con la barra debajo, a 0 %. Se dibuja al menos un fotograma antes de
   empezar a cargar.
4. **Carga:** (a) lectura de recursos en segundo plano (`ResourceLoader.load_threaded_request`); (b) la escena entra con
   los tramos fuera y **parada** (`process_mode` desactivado: nadie cae, ninguna cinemática ni temporizador avanza,
   nada del nivel suena); (c) un tramo por fotograma, actualizando la barra entre uno y otro.
5. Barra al 100 %, el nivel arranca (se activa el procesado, se aplica «Avanzar») y la pantalla de carga funde en 0,5 s.
   El tutorial sigue después con su propio negro y despertar, como hoy.

La demo no tiene tramos: su barra pasa de la lectura al 100 %.

### Barra

Pasos **iguales**: la lectura de recursos es el primero (avanza de forma continua dentro de él con el progreso de
Godot) y cada tramo, otro. En el tutorial son 6. Con un tramo nuevo se ajusta sola. La barra nunca retrocede.

Medido el 27-12-2026 (headless, referencia): lectura 1,9 s; tramos 1–5: 1,7 · 2,8 · 1,9 · 3,3 · 2,2 s. La barra *(Al implementar, la carga de golpe midió 6,7 s en total: esta primera medida salió inflada.)*
avanzará, por tanto, a saltos de 2–3 s y entre salto y salto la pantalla no se mueve. Es lo aceptado.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Parpadeo | 4 destellos en 0,6 s, dorado `(0.92, 0.78, 0.5)` (el del título) | sí | constantes de `MenuInicio` |
| Inicio del fundido / duración | 0,4 s / 1,2 s | sí (total 1–2 s) | `Transicion` |
| Fundido de entrada | 0,5 s | sí | `Transicion` |
| Fundido de «Reiniciar» | 0,4 s | sí | `Transicion` |
| Mínimo en negro (para que «Cargando...» no sea un destello) | 0,6 s | sí | `Transicion` |
| Barra | ≈ 320 × 8 px a 1600×900, ámbar sobre fondo oscuro, a 40 px de los bordes | sí | `PantallaCarga` |
| Sonido `empezar_partida` | campana/gong grave (~55–110 Hz) con golpe sordo y cola ≈ 3,5 s, −5 dB | sí | `Sonidos.EVENTOS` |
| Texto | «Cargando...» (clave `cargando`) | sí | `datos/textos.csv` |

### Casos límite

- **Doble pulsación o varias fuentes** (ratón, mando, teclado): solo cuenta la primera. `ui_cancel` se ignora.
- **Pulsaciones durante la carga:** se descartan; al aparecer el nivel no se salta, ataca ni cierra un panel solo. Se
  ignoran los botones un instante, como al cerrar la pausa.
- **Sonido:** lo lleva el autoload, así que la cola sigue durante los parones de la carga.
- **«Avanzar»:** `aplicar_avance()` se ejecuta **con todos los tramos ya construidos** (hoy lo lanza el `_ready` del nivel).
- **Cargas aplazadas de los tramos** (`_empezar`, `_buscar` con `call_deferred`): deben encontrar lo mismo que hoy.
  Ojo: con la carga por partes, jugador, cámara e interfaz están listos **antes** que los tramos, al revés que hoy.
- **«Reiniciar» con el juego en pausa:** la transición funciona en pausa y la escena nueva arranca sin pausa; la partida
  se pone a cero como hoy (`EstadoJuego.reiniciar_partida()`). R repetida durante la carga se ignora.
- **R en el menú de inicio:** sin pantalla de carga.
- **Lanzar con `--tutorial` / `--demo`, F6 sobre una escena y guiones del piloto:** carga directa, como hoy. Solo el
  guion que prueba la transición la activa.
- **Cerrar la ventana durante la carga:** sale limpio, sin `ERROR` ni fugas.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Barra | En esta tarea, avanzando por tramos | Dejarla para otra tarea; no ponerla | Álvaro |
| Respuesta del botón | Parpadeo dorado | Fogonazo que se expande; apagar solo los demás | Álvaro |
| Sonido | Sintetizado por Claude, sustituible | Que Álvaro aporte el archivo | Álvaro |
| «Reiniciar» | Misma pantalla | Solo el menú | Álvaro |
| Cómo partir la carga | La transición saca los tramos antes de meter la escena en el árbol y los añade uno a uno; el camino directo del nivel no cambia | Construir en otro hilo (la construcción toca el árbol y la física); partir cada tramo por dentro (más riesgo, no pedido) | Claude |
| Dónde vive | Autoload nuevo `Transicion` (sobrevive al cambio de escena) + `PantallaCarga` | Dentro de `MenuInicio` (desaparece al cambiar de escena) | Claude |

## Impacto en lo existente

- `docs/arquitectura.md` §7 (mundo continuo): no se contradice; menú → partida y «Reiniciar» ya son excepciones
  aprobadas. Entre zonas sigue sin haber pantallas de carga.
- Orden de `_ready` en la carga por partes: ver «Casos límite». Es el riesgo principal.
- `arranque-suelo` (borrador) toca `ConstructorTerreno`; no choca con esta.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/nucleo/transicion.gd` (nuevo) | Autoload: fundidos, lectura en segundo plano, carga por partes, bloqueo de entrada |
| `juego/scripts/nucleo/reglas_carga.gd` (nuevo) | Clase pura: pasos y progreso de la barra |
| `juego/scripts/interfaz/pantalla_carga.gd` (nuevo) | Negro, «Cargando...» y barra (`CanvasLayer` por encima de todo) |
| `juego/scripts/interfaz/menu_inicio.gd` | `_ir()`: parpadeo, sonido y transición; bloqueo de entrada |
| `juego/scripts/escenario/nivel_por_tramos.gd`, `nivel_tutorial.gd` | Lo necesario para diferir los tramos; `aplicar_avance` al completar |
| `juego/scripts/interfaz/interfaz.gd` | Botón «Reiniciar» de la pausa |
| `juego/scripts/nucleo/controles.gd` | Tecla R |
| `juego/scripts/nucleo/sonidos.gd` | Evento `empezar_partida` y su provisional |
| `juego/scripts/nucleo/arranque.gd` | Que el piloto se vuelva a añadir tras una carga por partes |
| `juego/project.godot`, `juego/datos/textos.csv`, `juego/audio/LEEME.md` | Autoload, texto `cargando`, evento |
| `juego/pruebas/…` | Unitaria, guion `tutorial_carga`, fila en `cobertura.txt` |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/interfaz_y_controles.md`, `sonido.md`, `mundo_continuo.md`;
  `ia/conocimiento/estructura/interfaz.md`, `nucleo.md`, `escenario_tramos.md`, `pruebas.md`.
- **Actualizar al terminar:** `mecanicas/interfaz_y_controles.md` (respuesta del menú y pantalla de carga; palabras
  clave «cargando», «barra de carga», «transición»), `mecanicas/sonido.md` (`empezar_partida`),
  `mecanicas/mundo_continuo.md` (carga por tramos), `estructura/interfaz.md`, `nucleo.md`, `escenario_tramos.md`,
  `pruebas.md`; `docs/arquitectura.md` (tabla de autoloads).
- **Corregido durante el refinado:** `estructura/interfaz.md`, entrada de `menu_inicio.gd` (faltaban cinco botones de
  «Avanzar»).

## Arte y sonido

Sin modelos ni animaciones. Un sonido (`empezar_partida`), ver tabla. Sin imágenes de referencia.

## Coste de rendimiento

Sin arte ni niveles nuevos: no cambian órdenes de dibujo ni p99. **Arranque:** el tiempo de carga (sin contar fundidos)
no debe subir más de 0,3 s. Medir antes y después con el `print_verbose` de `NivelTutorial` y por tramo; si sube más
de 1 s, preguntar a Álvaro.

## Plan de implementación

1. `ReglasCarga` con su unitaria.
2. `Transicion` y `PantallaCarga` con fundidos y lectura en segundo plano (aún sin partir tramos); enganchar el menú.
3. Parpadeo, desvanecido, bloqueo de entrada y sonido `empezar_partida`.
4. Carga por tramos, `aplicar_avance` al completar y barra por pasos. Comprobar que el nivel queda igual que con la
   carga directa (nodos, despertar, «Avanzar»).
5. «Reiniciar» (pausa y R) por la transición.
6. Guion `tutorial_carga`, batería y capturas (menú parpadeando, pantalla de carga a media barra).
7. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Al elegir una opción con destino, en el mismo fotograma empiezan el parpadeo y el sonido; el resto del
  menú se desvanece y no admite más entradas. · *Cómo se comprueba:* guion `tutorial_carga` y captura.
- [x] **CA2** — El fundido acaba en negro entre 1 y 2 s después de pulsar. · guion.
- [x] **CA3** — En negro se ve «Cargando...» y la barra abajo a la derecha; la barra no retrocede y en el tutorial pasa
  por 6 pasos hasta el 100 %. · unitaria `prueba_carga`, guion y captura.
- [x] **CA4** — El nivel cargado por partes tiene los cinco tramos, el despertar arranca, el caballero no se mueve ni cae
  durante la carga y «Avanzar» aparece en su sitio. · guion `tutorial_carga`, `tutorial_avance`.
- [x] **CA5** — «Reiniciar» (pausa y R) muestra la pantalla de carga, sin sonido de empezar, y deja la partida a cero y
  sin pausa. · guion `tutorial_carga`, `reinicio`.
- [x] **CA6** — Las pulsaciones hechas durante la carga no actúan en el nivel. · guion.
- [x] **CA7** — La carga no tarda más de 0,3 s más que antes (sin contar fundidos). · medida. — headless, 2 tiradas: de golpe 6,69 y 6,64 s; por tramos 6,59 y 6,60 s (sin el fundido de entrada).
- [ ] **CA8** — El sonido, el ritmo del parpadeo y los fundidos gustan. · Álvaro jugando.

## Pruebas

**Bloques:** `pruebas.bat cambios mec.partida t1 demo` (el humo va siempre).

- Unitaria nueva `prueba_carga` (pasos y progreso). Romper: que un paso no sume.
- Guion nuevo `tutorial_carga`, con la transición real: menú → tutorial y «Reiniciar». Es un guion nuevo porque ninguno
  cambia de escena desde el menú hasta el tutorial (el piloto cuelga de la escena y hay que volver a ponerlo). Coste
  ≈ 30 s. Fila en `cobertura.txt` (bloque `t1`). Romper: no activar el procesado al acabar; aplicar «Avanzar» antes de
  construir.
- `prueba_salud`: el autoload y los archivos nuevos en sus fichas.

## Riesgos

- **Orden de arranque del tutorial** al partirlo: algún tramo o el jugador puede dar por hecho el orden actual. Se
  detecta con CA4; si obliga a tocar muchos tramos, parar y contarlo a Álvaro.
- **Barra a saltos:** entre paso y paso nada se mueve (hasta ≈ 3,3 s). Si al verlo no convence, el siguiente paso es
  partir los tramos por dentro (otra tarea).
- La carpeta principal tiene cambios sin commit en `juego/project.godot` y cuatro `.import`: resolverlos antes de
  fusionar, porque esta tarea también toca `project.godot`.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-27 — creada.
- 2026-12-27 — aprobada por Álvaro (lanza `/game-implement`); en curso.
- 2026-12-27 — implementada; `pruebas.bat cambios mec.partida t1 demo` en verde (171 s). CA1–CA7 con `tutorial_carga`,
  `prueba_carga` y la medida; CA8 pendiente de Álvaro. Además de lo previsto: `TutorialInicio` espera a que el nivel esté
  entero (el jadeo del despertar sonaba durante la carga) y cerrar a media carga ya no da fugas (lo caza `tutorial_carga`).
  Capturas y sonido en `recursos/`.
- 2026-12-27 — ampliación pedida por Álvaro: «tic» (`menu_mover`) al moverse entre opciones del menú de inicio.
